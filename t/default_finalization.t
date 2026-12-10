use strict;
use warnings;
use open qw(:std :encoding(UTF-8));
use Test::More;
use LinkedSpec ();

my $sequence = 0;

sub parser_routes {
    my ($source, $context) = @_;
    my $native = LinkedSpec::Get(\$source, runtime_ctx_ref => $context);
    ok(ref($native) eq 'CODE', 'native parser compiles') or diag($context->{last_error});
    return unless ref($native) eq 'CODE';

    my $generated = LinkedSpec::emit_generated_source(
        \$source, source_identity => 'default-finalization.spec',
    );
    my $package = 'LinkedSpec::DefaultFinalizationTest' . ++$sequence;
    my $loaded = eval "package $package; $generated; 1";
    ok($loaded, 'fresh generated parser loads') or diag($@);
    return unless $loaded;
    no strict 'refs';
    return (['native', $native], ['fresh', *{"${package}::Execute"}{CODE}]);
}

sub check_finalization {
    my ($name, $source, $cases) = @_;
    subtest $name => sub {
        my %context;
        my @routes = parser_routes($source, \%context);
        return unless @routes;
        for my $route (@routes) {
            for my $case (@$cases) {
                my ($input, $expected, $cursor, $expected_slots) = @$case;
                my $text = $input;
                my @slots;
                my $value = eval {
                    $route->[1]->(\$text, {semantic_observation_sink => sub {
                        my ($event) = @_;
                        push @slots, [@{$event}{qw(rule_label target_rule regex_index position)}]
                            if $event->{event_kind} eq 'regex_slot_selected';
                    }});
                };
                is($@, '', "$route->[0] $input executes");
                is_deeply($value, $expected, "$route->[0] $input returns the expected value");
                is(pos($text), $cursor, "$route->[0] $input stops at the expected cursor");
                is_deeply(\@slots, $expected_slots, "$route->[0] $input selects the expected slots")
                    if defined $expected_slots;
            }
        }
        is($context{last_error}, undef, 'native parser reports no error');
    };
}

my $end = <<'SPEC';
Top::
 I { seen = [] }
 /x/ -> Top[0] { push(seen, match_text()) }
 E { return([copy(seen), match_text(), cursor_pos()]) }
SPEC
check_finalization('default end sees the last match and empty completion', $end,
    [['xx', [['x', 'x'], 'x', 2], 2], ['y', [[], undef, 0], 0]]);

my $lx_return = <<'SPEC';
Top::
 /x/ -> Top[0] { set(out, match_text()) }
 LX { return("LX_VALUE") }
 E { return("END_VALUE") }
SPEC
check_finalization('an LX return exits before the end block', $lx_return,
    [['x', 'LX_VALUE', 1], ['y', 'LX_VALUE', 0]]);

my $lx_tail = <<'SPEC';
Top::
 I { ending = [] }
 @capture_gaps
 -> Part { set(out, match_text()) }
 LX { ending = [gap_kind(), gap_text(), gap_span()] }
 E { return([out, copy(ending), cursor_pos()]) }
Part: /H/
SPEC
my $tail_span = {source_id => 'input', start => 1, end => 5, provenance => 'gap'};
check_finalization('LX fallthrough delivers its captured tail to the end block', $lx_tail,
    [['Htail', ['H', ['tail', 'tail', $tail_span], 1], 1]]);

my $action_return = <<'SPEC';
Top::
 /x/ -> Top[0] { return("ACTION_VALUE") }
 E { return("END_VALUE") }
SPEC
check_finalization('an action return exits before the end block', $action_return,
    [['x', 'ACTION_VALUE', 1], ['y', 'END_VALUE', 0]]);

my $empty_end = <<'SPEC';
Top::
 E { return(["END_VALUE", match_text(), cursor_pos()]) }
SPEC
check_finalization('a Default rule with no regexes can return through E', $empty_end,
    [['', ['END_VALUE', undef, 0], 0], ['x', ['END_VALUE', undef, 0], 0]]);

my $empty_phases = <<'SPEC';
Top::
 I { seen = [] }
 LS { push(seen, "LS") }
 LE { push(seen, "LE") }
 IT { push(seen, "IT") }
 EX { push(seen, "EX") }
 LX { push(seen, "LX") }
 E { return([copy(seen), match_text(), cursor_pos()]) }
SPEC
check_finalization('empty Default runs the attempt and exit phases in order', $empty_phases,
    [['x', [['LS', 'EX', 'LX'], undef, 0], 0]]);

for my $phase (qw(I LS EX LX)) {
    my $source = "Top::\n $phase { return(\"EARLY_VALUE\") }\n";
    check_finalization("empty Default exits through $phase before E",
        $source . " E { return(\"END_VALUE\") }\n",
        [['x', 'EARLY_VALUE', 0]]);
    next if $phase eq 'I';
    check_finalization("empty Default can return through $phase alone", $source,
        [['x', 'EARLY_VALUE', 0]]);
}

my $empty_fallthrough = <<'SPEC';
Top::
 I { set(out, "INITIAL_VALUE") }
 E { set(out, "END_VALUE") }
SPEC
check_finalization('a non-returning empty Default finalizer yields null', $empty_fallthrough,
    [['x', undef, 0]]);

my $entry_only = <<'SPEC';
Top::
 I { set(out, "INITIAL_VALUE") }
SPEC
check_finalization('entry-only assignment falls through to null', $entry_only,
    [['x', undef, 0, []], ['', undef, 0, []]]);

my $entry_only_explicit = <<'SPEC';
Top::
 I { set(out, "ignored"); return(0) }
SPEC
check_finalization('entry-only return retains an explicit zero', $entry_only_explicit,
    [['x', 0, 0, []]]);

my $entry_only_child = <<'SPEC';
Top::
 I { value = call(Child); return([value, cursor_pos()]) }

Child:
 I { set(out, "CHILD_VALUE") }
SPEC
check_finalization('a caller receives null from an entry-only child', $entry_only_child,
    [['x', [undef, 0], 0, []]]);

subtest 'entry-only fallthrough retains effects and its handler family' => sub {
    my $source = <<'SPEC';
Top::
 I { print("entry effect"); set(out, "INITIAL_VALUE") }
SPEC
    my $descriptor = LinkedSpec::Get(\$source, return_descriptor => 1);
    ok(ref($descriptor) eq 'HASH', 'descriptor compiles');
    if (ref($descriptor) eq 'HASH') {
        is($descriptor->{spec}{Top}{meta}{selected_handler_variant}, '<none>',
            'entry-only rule retains its selected-handler metadata');
    }
    my %context;
    for my $route (parser_routes($source, \%context)) {
        my $input = 'x';
        my @messages;
        my $value = $route->[1]->(\$input, {diagnostic_sink => sub { push @messages, $_[0]{message} }});
        is($value, undef, "$route->[0] entry rule yields null");
        is_deeply(\@messages, ['entry effect'], "$route->[0] publishes one entry effect");
    }
};

my $local_lifecycle = <<'SPEC';
Top::
 I { seen = [] }
 LS { push(seen, ["LS", match_text(), cursor_pos()]) }
 LE { push(seen, ["LE", match_text(), cursor_pos()]) }
 IT { push(seen, ["IT", match_text(), cursor_pos()]) }
 EX { push(seen, ["EX", match_text(), cursor_pos()]) }
 LX { push(seen, ["LX", match_text(), cursor_pos()]) }
 /x/
 E { return([copy(seen), match_text(), cursor_pos()]) }
SPEC
my $two_matches = [
    ['LS', undef, 0], ['LE', 'x', 1], ['IT', 'x', 1],
    ['LS', 'x', 1], ['LE', 'x', 2], ['IT', 'x', 2],
    ['LS', 'x', 2], ['EX', 'x', 2], ['LX', 'x', 2],
];
my $no_match = [['LS', undef, 0], ['EX', undef, 0], ['LX', undef, 0]];
check_finalization('a local Default matcher runs the scan and exit phases', $local_lifecycle, [
    ['xx', [$two_matches, 'x', 2], 2, [['Top', 'Top', 0, 1], ['Top', 'Top', 0, 2]]],
    ['y', [$no_match, undef, 0], 0, []],
]);

my $local_choice = <<'SPEC';
Top::
 /(?<letter>x)/
 /x/
 /a/
 E { return([match_text(), match_group(0), cursor_pos()]) }
SPEC
check_finalization('local choice retains earliest match, authored ties and captures', $local_choice, [
    ['axy', ['x', 'x', 2], 2, [['Top', 'Top', 2, 1], ['Top', 'Top', 0, 2]]],
]);

my $bare_local = "Top::\n /x/\n";
check_finalization('local Default regexes scan without an end hook', $bare_local, [
    ['xx', undef, 2, [['Top', 'Top', 0, 1], ['Top', 'Top', 0, 2]]],
    ['yxx', undef, 3, [['Top', 'Top', 0, 2], ['Top', 'Top', 0, 3]]],
    ['y', undef, 0, []],
]);

my $bare_part = "Part:\n /a/\n /b/\n";
my $selected_entry = [['Top', 'Part', 1, 1]];
my $selector_action = ' -> Part[1] { return([match_text(),cursor_pos()]) }';
check_finalization('an action edge selects the declared slot without calling its rule',
    "Top::\n$selector_action\n$bare_part", [
        ['bab', ['b', 1], 1, $selected_entry],
        ['a', undef, 0, []],
    ]);

for my $edge ('-> Part[1]', 'Part[1]') {
    check_finalization("$edge without a block selects only its declared slot",
        "Top::\n $edge\n$bare_part", [
        ['bab', undef, 3, [@$selected_entry, ['Top', 'Part', 1, 3]]],
        ['a', undef, 0, []],
    ]);
}

subtest 'a plain edge preserves the target entry preamble' => sub {
    my $source = <<'SPEC';
Top::
 -> Part[1]
Part:
 I { print(entry_text()) }
 /a/
 /b/
SPEC
    my %context;
    for my $route (parser_routes($source, \%context)) {
        my $input = 'bab';
        my @messages;
        $route->[1]->(\$input, {diagnostic_sink => sub { push @messages, $_[0]{message} }});
        is_deeply(\@messages, ['b', 'b'], "$route->[0] runs I for each selected slot");
    }
};

my $call_selected_child = ' -> Part[1] { result = call(Part); return([result,cursor_pos()]) }';
check_finalization('calling a Default child scans its local regexes after entry',
    "Top::\n$call_selected_child\n$bare_part", [
        ['bab', [undef, 3], 3, [@$selected_entry, ['Part', 'Part', 0, 2], ['Part', 'Part', 1, 3]]],
        ['b', [undef, 1], 1, $selected_entry],
    ]);

my $quoted_text = "\x{3b1}'";
my $quoted_local = "Top::\n /$quoted_text/\n E { return(match_text()) }\n";
check_finalization('local regex source preserves quotes and Unicode', $quoted_local, [
    ["z$quoted_text", $quoted_text, 3, [['Top', 'Top', 0, 3]]],
]);

my $local_bindings = <<'SPEC';
Top::
 I {
  set(__ls_local_regex, "author_regex");
  set(__ls_before_attempt, "author_position");
  set(__ls_before_attempt_1, "author_suffix");
  set(minfo, "author_match");
  seen = [];
 }
 LE { push(seen, minfo) }
 /x/
 E { return([__ls_local_regex, __ls_before_attempt, __ls_before_attempt_1, copy(seen)]) }
SPEC
check_finalization('local scan temporaries preserve authored bindings', $local_bindings, [
    ['x', ['author_regex', 'author_position', 'author_suffix', ['author_match']], 1, [['Top', 'Top', 0, 1]]],
]);

my $local_child = <<'SPEC';
Top::
 -> Part[1] { return(call(Part)) }

Part:
 I { entry = entry_text(); seen = [] }
 LE { push(seen, match_text()) }
 /a/
 /b/
 E { return([entry, copy(seen), match_text(), cursor_pos()]) }
SPEC
check_finalization('a dispatched local matcher starts after the indexed entry', $local_child, [
    ['bab', ['b', ['a', 'b'], 'b', 3], 3, [['Top', 'Part', 1, 1], ['Part', 'Part', 0, 2], ['Part', 'Part', 1, 3]]],
    ['b', ['b', [], undef, 1], 1, [['Top', 'Part', 1, 1]]],
]);

my $repeated_choice_child = <<'SPEC';
Top::|
 -> Child[1] { return(call(Child)) }
Child:OR
 /a/
 /b/
 -> Child[0] { return("edge") }
 E { return("exit") }
SPEC
my $child_entry_slots = [['Top', 'Child', 1, 1], ['Child', 'Child', 1, 2]];
check_finalization('repeated Perl choice uses its selected child slot only on the first attempt',
    $repeated_choice_child, [
        ['bb', 'exit', 2, $child_entry_slots],
        ['bbba', 'exit', 4, [@$child_entry_slots, ['Child', 'Child', 0, 4]]],
        ['ba', undef, 1, [['Top', 'Child', 1, 1]]],
    ]);

(my $named_choice_child = $repeated_choice_child) =~ s/Child\[1\]/Child[second]/;
$named_choice_child =~ s{ /b/}{ second=/b/};
check_finalization('named repeated choice entry resolves to the same slot', $named_choice_child,
    [['bb', 'exit', 2, $child_entry_slots]]);

(my $local_choice_child = $repeated_choice_child) =~ s/^ -> Child\[0\][^\n]*\n//m;
check_finalization('an action-free repeated choice pins the first child match', $local_choice_child,
    [['bab', 'exit', 3, [['Top', 'Child', 1, 1], ['Child', 'Child', 1, 3]]]]);

(my $bare_choice_child = $repeated_choice_child) =~ s/ \{ return\(call\(Child\)\) \}//;
check_finalization('an empty choice edge consumes its selected child and returns null', $bare_choice_child,
    [['bb', undef, 2, $child_entry_slots], ['ba', undef, 1, [['Top', 'Child', 1, 1]]]]);

(my $zero_index_bare_child = $bare_choice_child) =~ s/-> Child\[1\]/-> Child[0]/;
my $zero_index_slots = [['Top', 'Child', 0, 1], ['Child', 'Child', 0, 2]];
check_finalization('an explicit slot zero empty edge returns null after consuming the child',
    $zero_index_bare_child, [['aa', undef, 2, $zero_index_slots]]);

(my $unindexed_bare_child = $zero_index_bare_child) =~ s/-> Child\[0\]/-> Child/;
check_finalization('an unindexed empty edge follows the same result rule',
    $unindexed_bare_child, [['aa', undef, 2, $zero_index_slots]]);

(my $named_bare_child = $bare_choice_child) =~ s/Child\[1\]/Child[second]/;
$named_bare_child =~ s{ /b/}{ second=/b/};
check_finalization('a named empty edge preserves the resolved child slot and returns null',
    $named_bare_child, [['bb', undef, 2, $child_entry_slots]]);

(my $empty_choice_with_end = $bare_choice_child) =~ s/( -> Child\[1\]\n)/$1 E { return("parent") }\n/;
check_finalization('a parent E supplies the result after empty child dispatch',
    $empty_choice_with_end, [['bb', 'parent', 2, $child_entry_slots]]);

(my $empty_choice_result_in_end = $empty_choice_with_end)
    =~ s/return\("parent"\)/return(cat("parent-", retv))/;
check_finalization('parent E reads the empty edge child result for this invocation',
    $empty_choice_result_in_end, [
        ['bb', 'parent-exit', 2, $child_entry_slots],
        ['aa', undef, 0, []],
        ['bb', 'parent-exit', 2, $child_entry_slots],
        ['ba', undef, 1, [['Top', 'Child', 1, 1]]],
    ]);

(my $empty_choice_initialized_result = $empty_choice_result_in_end)
    =~ s/(Top::\|\n)/$1 I { my \$retv = "initial" }\n/;
check_finalization('an authored parent retv initializer remains visible to E',
    $empty_choice_initialized_result, [
        ['aa', 'parent-initial', 0, []],
        ['bb', 'parent-exit', 2, $child_entry_slots],
        ['aa', 'parent-initial', 0, []],
    ]);

(my $repeated_choice_caller = $repeated_choice_child) =~ s/Top::\|/Top::OR{1}/;
check_finalization('a repeated caller forwards its selected edge to a repeated child', $repeated_choice_caller,
    [['bb', ['exit'], 2, $child_entry_slots]]);

(my $repeated_plain_child = $bare_choice_child) =~ s/Top::\|/Top::OR{1}/;
check_finalization('an empty repeated edge consumes its child without contributing a value',
    $repeated_plain_child, [['bb', [], 2, $child_entry_slots]]);

my $mixed_repeated_child = <<'SPEC';
Top::OR{3}
 -> Child[1]
 /z/ -> Top[0] { return(0) }
 /n/ -> Top[1] { return(undef) }
Child:OR{1}
 /a/
 /b/
 E { return("ignored") }
SPEC
check_finalization('repeated choice collects explicit zero and null around empty edges',
    $mixed_repeated_child, [
        ['bbzn', [0, undef], 4, [@$child_entry_slots, ['Top', 'Top', 0, 3], ['Top', 'Top', 1, 4]]],
        ['zbbn', [0, undef], 4, [['Top', 'Top', 0, 1], ['Top', 'Child', 1, 2],
            ['Child', 'Child', 1, 3], ['Top', 'Top', 1, 4]]],
    ]);

(my $repeated_plain_it = $repeated_plain_child) =~ s/( -> Child\[1\]\n)/$1 IT { return("iteration") }\n/;
check_finalization('an empty repeated edge still reaches custom IT',
    $repeated_plain_it, [['bb', 'iteration', 2, $child_entry_slots]]);

(my $child_without_exit = $repeated_choice_child) =~ s/^ E [^\n]*\n//m;
check_finalization('a structural entry creates no implicit action value', $child_without_exit, [
    ['bb', [], 2, $child_entry_slots],
    ['bbba', ['edge'], 4, [@$child_entry_slots, ['Child', 'Child', 0, 4]]],
]);

(my $other_choice_target = $repeated_choice_child) =~ s/-> Child\[1\]/-> Other[1]/;
$other_choice_target .= "Other:\n /z/\n /b/\n";
check_finalization('a child call to a different rule starts from its ordinary choice', $other_choice_target,
    [['bab', 'exit', 2, [['Top', 'Other', 1, 1], ['Child', 'Child', 0, 2]]]]);

my $selected_choice_action = <<'SPEC';
Top::|
 -> Child[1] { return(call(Child)) }
Child:OR{1}
 /a/
 /b/
 -> Child[0] { return("earlier") }
 -> Child[1] { return("selected") }
SPEC
check_finalization('a selected repeated choice action belongs to its actual slot', $selected_choice_action,
    [['bab', ['selected'], 3, [['Top', 'Child', 1, 1], ['Child', 'Child', 1, 3]]]]);

(my $zero_choice_child = $repeated_choice_child) =~ s/Child:OR/Child:OR{0,0}/;
check_finalization('a zero child maximum skips the pinned choice match', $zero_choice_child,
    [['bb', 'exit', 1, [['Top', 'Child', 1, 1]]]]);

my $sparse_child_choice = <<'SPEC';
Top::|
 -> Child[2] { return(call(Child)) }
Child:OR{2}
 /a/
 second=/b/
 /c/
 -> Child[second] { return("selected") }
SPEC
check_finalization('the later sparse choice keeps the selected logical slot', $sparse_child_choice, [
    ['ccb', ['selected'], 3, [['Top', 'Child', 2, 1], ['Child', 'Child', 2, 2], ['Child', 'Child', 1, 3]]],
]);

for my $mode ('', '|', 'OR{1}') {
    my $source = "Top::$mode\n /a/ second=/b/\n -> Top[second] { return(\"selected\") }\n";
    my $expected = $mode eq 'OR{1}' ? ['selected'] : 'selected';
    check_finalization('sparse action choice preserves its slot in ' . ($mode || 'Default'), $source,
        [['b', $expected, 1, [['Top', 'Top', 1, 1]]]]);
}

my $sparse_gap_choice = <<'SPEC';
Top::OR{1}
 @capture_gaps
 /a/
 second=/b/
 -> Top[second] { return([match_text(), gap_text()]) }
SPEC
check_finalization('sparse gap-enabled choice selects the same slot and prefix', $sparse_gap_choice,
    [['-b', [['b', '-']], 2, [['Top', 'Top', 1, 2]]]]);

my $gap_choice_child = <<'SPEC';
Top::|
 -> Child[second] { return(call(Child)) }
Child:OR{1}
 @capture_gaps
 I { seen = [] }
 LS { push(seen, [gap_kind(), gap_text(), gap_span()]) }
 /a/
 second=/b/
 -> Child[0] { push(seen, "action") }
 EX { return("unexpected-ex") }
 E { return([copy(seen), gap_kind(), gap_text(), gap_span()]) }
SPEC
my $gap_span = sub { +{source_id => 'input', start => $_[0], end => $_[1], provenance => 'gap'} };
check_finalization('a gap-enabled child accepts and commits its structural entry', $gap_choice_child, [
    ['bb!', [[['prefix', '', $gap_span->(1, 1)]], 'tail', '!', $gap_span->(2, 3)], 2, $child_entry_slots],
    ['bzb!', [[['prefix', 'z', $gap_span->(1, 2)]], 'tail', '!', $gap_span->(3, 4)], 3,
        [['Top', 'Child', 1, 1], ['Child', 'Child', 1, 3]]],
    ['ba!', undef, 1, [['Top', 'Child', 1, 1]]],
]);

(my $later_gap_choice = $gap_choice_child) =~ s/Child:OR\{1\}/Child:OR{2}/;
check_finalization('a later choice retains the gap after a structural entry', $later_gap_choice, [
    ['bzb?a!', [[['prefix', 'z', $gap_span->(1, 2)], ['interstitial', '?', $gap_span->(3, 4)], 'action'],
        'tail', '!', $gap_span->(5, 6)], 5,
        [['Top', 'Child', 1, 1], ['Child', 'Child', 1, 3], ['Child', 'Child', 0, 5]]],
]);

(my $selected_gap_choice = $gap_choice_child) =~ s/-> Child\[0\]/-> Child[second]/;
check_finalization('a pinned gap-enabled action runs only for its own slot', $selected_gap_choice, [
    ['bzb!', [[['prefix', 'z', $gap_span->(1, 2)], 'action'], 'tail', '!', $gap_span->(3, 4)], 3,
        [['Top', 'Child', 1, 1], ['Child', 'Child', 1, 3]]],
]);

(my $zero_gap_choice = $gap_choice_child) =~ s/Child:OR\{1\}/Child:OR{0,0}/;
check_finalization('a zero child maximum leaves a complete gap tail', $zero_gap_choice, [
    ['bb!', [[], 'tail', 'b!', $gap_span->(1, 3)], 1, [['Top', 'Child', 1, 1]]],
]);

(my $single_choice_child = $repeated_choice_child) =~ s/Child:OR/Child:|/;
check_finalization('a single choice matches its incoming slot before finalization', $single_choice_child, [
    ['bb', 'exit', 2, $child_entry_slots],
    ['bbba', 'exit', 2, $child_entry_slots],
    ['ba', 'exit', 1, [['Top', 'Child', 1, 1]]],
]);

(my $single_named_choice = $named_choice_child) =~ s/Child:OR/Child:|/;
check_finalization('a named single-choice entry resolves its logical slot', $single_named_choice,
    [['bb', 'exit', 2, $child_entry_slots]]);

(my $single_local_choice = $local_choice_child) =~ s/Child:OR/Child:|/;
check_finalization('an action-free single choice matches its incoming slot', $single_local_choice,
    [['bab', 'exit', 3, [['Top', 'Child', 1, 1], ['Child', 'Child', 1, 3]]]]);

(my $single_selected_choice = $selected_choice_action) =~ s/Child:OR\{1\}/Child:|/;
check_finalization('a selected single-choice action belongs to the pinned slot', $single_selected_choice,
    [['bab', 'selected', 3, [['Top', 'Child', 1, 1], ['Child', 'Child', 1, 3]]]]);

(my $single_choice_lx = $single_choice_child) =~ s/^ E [^\n]*\n/ LX { set(missed, true) }\n/m;
check_finalization('a missed positive entry skips the legacy single-choice fallback action', $single_choice_lx,
    [['b', undef, 1, [['Top', 'Child', 1, 1]]]]);
(my $unpinned_choice_lx = $single_choice_lx) =~ s/-> Child\[1\]/-> Child[0]/;
check_finalization('an ordinary single-choice LX can still fall through to action zero', $unpinned_choice_lx,
    [['a', 'edge', 1, [['Top', 'Child', 0, 1]]]]);

my $local_zero_width = <<'SPEC';
Top::
 /x?/
 E { return([match_text(), cursor_pos()]) }
SPEC
check_finalization('a zero-width local choice reaches finalization once', $local_zero_width, [
    ['z', ['', 0], 0, [['Top', 'Top', 0, 0]]],
    ['', ['', 0], 0, [['Top', 'Top', 0, 0]]],
]);

subtest 'recognition rejects a zero-progress local iteration' => sub {
    my $source = <<'SPEC';
Top::
 I {
  tx = recognition_checkpoint();
  matched = recognize_once(tx, call(Child));
  recognition_rollback(tx);
  return(matched);
 }
Child:
 /x?/
 E { return("VALUE") }
SPEC
    my %context;
    for my $route (parser_routes($source, \%context)) {
        my $input = 'z';
        eval { $route->[1]->(\$input) };
        my $error = $@;
        isa_ok($error, 'LinkedSpec::RecognitionTransaction::Error', "$route->[0] error");
        next unless ref($error) eq 'LinkedSpec::RecognitionTransaction::Error';
        is_deeply([@{$error}{qw(code start_offset end_offset)}],
            ['recognition_zero_progress_repetition', 0, 0], "$route->[0] reports no progress");
    }
};

my $single_choice_local = <<'SPEC';
Top::|
 I { seen = [] }
 LS { push(seen, "LS") }
 LE { push(seen, "LE") }
 LX { push(seen, "LX") }
 /x/
 E { return([copy(seen),match_text(),cursor_pos()]) }
SPEC
check_finalization('single-choice local E follows the selected slot or miss', $single_choice_local, [
    ['xx', [['LE'],'x',1], 1, [['Top','Top',0,1]]],
    ['yx', [['LE'],'x',2], 2, [['Top','Top',0,2]]],
    ['y', [['LX'],undef,0], 0, []],
]);

my $legacy_choice = <<'SPEC';
Top::| I { seen = 0 }
 /x/
 -> Top[0] { set(seen, 2); return(seen) }
 LX { set(seen, 1) }
SPEC
check_finalization('legacy single-choice fallback retains its action without a slot', $legacy_choice, [
    ['y', 2, 0, []],
    ['x', 2, 1, [['Top', 'Top', 0, 1]]],
]);

my $recognize_legacy_choice = <<'SPEC';
Top:: I {
  tx = recognition_checkpoint();
  matched = recognize_once(tx, call(Child));
  recognition_rollback(tx);
  return([matched, cursor_pos()]);
}
Child:|
 -> Part { return(2) }
 LX { length(input_text()) }
Part: /x/
SPEC
check_finalization('recognition distinguishes a fallback value from a child match', $recognize_legacy_choice, [
    ['y', [0, 0], 0, []],
    ['x', [1, 0], 0, [['Child', 'Part', 0, 1]]],
]);

my $single_choice_prefix = <<'SPEC';
Top::|
 E { return([match_text(),cursor_pos()]) }
 /x/
SPEC
check_finalization('single-choice E can precede its local regex', $single_choice_prefix, [
    ['x', ['x',1], 1, [['Top','Top',0,1]]],
    ['y', [undef,0], 0, []],
]);

my $single_choice_action_return = <<'SPEC';
Top::|
 /x/
 E { return("END_VALUE") }
 -> Top[0] { return("ACTION_VALUE") }
SPEC
check_finalization('single-choice action return bypasses rule E', $single_choice_action_return, [
    ['x', 'ACTION_VALUE', 1, [['Top','Top',0,1]]],
    ['y', 'END_VALUE', 0, []],
]);

my $single_choice_action = <<'SPEC';
Top::|
 I { seen = []; set(minfo, "author_binding") }
 LE { push(seen, "LE") }
 /x/
 E { return([copy(seen),match_text(),cursor_pos()]) }
 -> Top[0] { push(seen, minfo) }
SPEC
check_finalization('single-choice E follows action and LE', $single_choice_action, [
    ['x', [['author_binding','LE'],'x',1], 1, [['Top','Top',0,1]]],
    ['y', [[],undef,0], 0, []],
]);

my $single_choice_lx_return = <<'SPEC';
Top::|
 LX { return("LX_VALUE") }
 /x/
 E { return("END_VALUE") }
SPEC
check_finalization('single-choice LX return bypasses rule E', $single_choice_lx_return, [
    ['x', 'END_VALUE', 1, [['Top','Top',0,1]]],
    ['y', 'LX_VALUE', 0, []],
]);

my $single_choice_ties = <<'SPEC';
Top::|
 /(?<letter>x)/
 /x/
 /a/
 E { return([match_text(),match_group(0),cursor_pos()]) }
SPEC
check_finalization('single-choice local alternatives keep seek and tie order', $single_choice_ties, [
    ['ax', ['a',undef,1], 1, [['Top','Top',2,1]]],
    ['yx', ['x','x',2], 2, [['Top','Top',0,2]]],
    ['z', [undef,undef,0], 0, []],
]);

my $repeated_choice_end = ' E { return([match_text(),cursor_pos()]) }';
my @bounded_choice_cases = (
    ['x', undef, 1, [['Top','Top',0,1]]],
    ['xx', ['x',2], 2, [['Top','Top',0,1], ['Top','Top',0,2]]],
    ['xxx', ['x',3], 3, [['Top','Top',0,1], ['Top','Top',0,2], ['Top','Top',0,3]]],
    ['y', undef, 0, []],
);
check_finalization('repeated local E can follow the regex',
    "Top::OR{2,3}\n /x/\n$repeated_choice_end\n", \@bounded_choice_cases);
check_finalization('repeated local E can precede the regex',
    "Top::OR{2,3}\n$repeated_choice_end\n /x/\n", \@bounded_choice_cases);
check_finalization('word OR finalizes once after consuming its choices',
    "Top::OR\n /x/\n$repeated_choice_end\n", [$bounded_choice_cases[1], $bounded_choice_cases[3]]);
check_finalization('optional repetition finalizes even with zero choices',
    "Top::?\n /x/\n$repeated_choice_end\n", [['y', [undef,0], 0, []], ['xx', ['x',1], 1, [['Top','Top',0,1]]]]);
check_finalization('zero repetition bound finalizes without trying a choice',
    "Top::OR{0,0}\n /x/\n$repeated_choice_end\n", [['x', [undef,0], 0, []]]);
check_finalization('repeated local E stops after a zero-width choice',
    "Top::OR{1,2}\n /x?/\n$repeated_choice_end\n", [['y', ['',0], 0, [['Top','Top',0,0]]]]);

my $repeat_action_end = <<'SPEC';
Top::OR{2,3}
 I { seen = [] }
 /x/
 E { return([copy(seen),match_text(),cursor_pos()]) }
 -> Top[0] { push(seen,match_text()) }
 EX { push(seen,"EX") }
SPEC
check_finalization('repeated action E follows actual iterations and EX fallthrough', $repeat_action_end, [
    $bounded_choice_cases[0],
    ['xx', [['x','x','EX'],'x',2], 2, $bounded_choice_cases[1][3]],
    ['xxx', [['x','x','x'],'x',3], 3, $bounded_choice_cases[2][3]],
]);

my $repeat_action_implicit_end = <<'SPEC';
Top::OR{2,3}
 /x/ -> Top[0] { return("A") }
 E { set(out,9) }
SPEC
check_finalization('a side-effect-only repeated E leaves the action collection', $repeat_action_implicit_end, [
    ['xx', ['A','A'], 2, $bounded_choice_cases[1][3]],
    ['xxx', ['A','A','A'], 3, $bounded_choice_cases[2][3]],
]);
check_finalization('a side-effect-only local repeated E returns null',
    "Top::OR{2,3}\n E { set(out,9) }\n /x/\n", [['xx', undef, 2, $bounded_choice_cases[1][3]]]);

my $recognize_repetition_minimum = <<'SPEC';
Top:: I {
  tx = recognition_checkpoint();
  matched = recognize_once(tx, call(Child));
  recognition_rollback(tx);
  return([matched,cursor_pos()]);
}
Child:OR{2,3}
 -> Part { return(7) }
 E { return(9) }
Part: /x/
SPEC
check_finalization('recognition rejects a partial repeated choice', $recognize_repetition_minimum, [
    ['x', [0,0], 0, [['Child','Part',0,1]]],
    ['xx', [1,0], 0, [['Child','Part',0,1], ['Child','Part',0,2]]],
    ['y', [0,0], 0, []],
]);

my $repeat_ex_only = <<'SPEC';
Top::OR{1,2}
 I { marker = "ACTION" }
 /x/ -> Top[0] { return(marker) }
 EX { set(marker,"EXIT") }
SPEC
check_finalization('repeated EX fallthrough collects only real slots without E', $repeat_ex_only, [
    ['x', ['ACTION'], 1, [['Top','Top',0,1]]],
    ['xx', ['ACTION','ACTION'], 2, $bounded_choice_cases[1][3]],
    ['y', undef, 0, []],
]);

my $repeat_explicit_ex_only = <<'SPEC';
Top::OR{1,2}
 /x/ -> Top[0] { return("ACTION") }
 EX { return("EXIT") }
SPEC
check_finalization('explicit repeated EX returns on a satisfied exhaustion', $repeat_explicit_ex_only, [
    ['x', 'EXIT', 1, [['Top','Top',0,1]]],
    ['y', undef, 0, []],
]);

my $repeat_zero_bound = <<'SPEC';
Top::OR{0,0}
 /x/ -> Top[0] { return("ACTION") }
SPEC
check_finalization('zero repetition bound returns the empty collection without E',
    $repeat_zero_bound, [['x', [], 0, []]]);

my $repeat_zero_width = <<'SPEC';
Top::OR{1,2}
 /x?/ -> Top[0] { return("ACTION") }
SPEC
check_finalization('repeated choice stops at an ordinary zero-width match without E',
    $repeat_zero_width, [['y', ['ACTION'], 0, [['Top','Top',0,0]]]]);
$repeat_zero_width =~ s/\{1,2\}/\{2,3\}/;
check_finalization('zero progress below a repeated minimum stays a miss without E',
    $repeat_zero_width, [['y', undef, 0, [['Top','Top',0,0]]]]);

my $bare_repeated_local_choice = "Top::OR{2}\n /x/\n /y/\n";
check_finalization('edge-less repeated choices consume local slots', $bare_repeated_local_choice, [
    ['xyx', undef, 2, [['Top','Top',0,1], ['Top','Top',1,2]]],
    ['y', undef, 1, [['Top','Top',1,1]]],
    ['z', undef, 0, []],
]);
my $bare_repeated_local_zero = "Top::OR{0,0}\n /x/\n /y/\n";
check_finalization('edge-less repeated choices stop before a zero maximum',
    $bare_repeated_local_zero, [['xy', undef, 0, []]]);
my $bare_local_descriptor = LinkedSpec::Get(\$bare_repeated_local_choice, return_descriptor => 1);
is($bare_local_descriptor->{spec}{Top}{meta}{selected_handler_variant}, 'REP_ACODE',
    'edge-less repeated choices select the repeated plan family');

my $repeated_and_end = ' E { return([match_text(),cursor_pos()]) }';
my $and_local_slots = " /x/\n /y/\n";
my @and_once = (['Top','Top',0,1], ['Top','Top',1,2]);
my @and_twice = (@and_once, ['Top','Top',0,3], ['Top','Top',1,4]);
my @and_partial = (@and_once, ['Top','Top',0,3]);
my @and_local_cases = (
    ['xy', ['y',2], 2, \@and_once],
    ['xyxy', ['y',4], 4, \@and_twice],
    ['x', undef, 1, [['Top','Top',0,1]]],
    ['xyx', ['x',3], 3, \@and_partial],
    ['y', undef, 0, []],
);
check_finalization('repeated local AND E can follow both required slots',
    "Top::AND{1,2}\n$and_local_slots$repeated_and_end\n", \@and_local_cases);
check_finalization('repeated local AND E can precede both required slots',
    "Top::AND{1,2}\n$repeated_and_end\n$and_local_slots", \@and_local_cases);
check_finalization('repeated AND can finalize with one local slot',
    "Top::AND{1,2}\n /x/\n$repeated_and_end\n", [['x', ['x',1], 1, [['Top','Top',0,1]]]]);
check_finalization('repeated AND E stops after a stationary group',
    "Top::AND{1,2}\n /x?/\n$repeated_and_end\n", [['y', ['',0], 0, [['Top','Top',0,0]]]]);
check_finalization('side-effect-only local repeated AND E returns null',
    "Top::AND{1,2}\n$and_local_slots E { set(out,9) }\n", [['xy', undef, 2, \@and_once]]);

my $and_setup = "Top::AND{1,2}\n I { seen = [] }\n";
my $and_edge_actions = <<'SPEC';
 -> Top[0] { push(seen,"X") }
 -> Top[1] { push(seen,"Y") }
SPEC
my $and_action_end = ' E { return([copy(seen),match_text(),cursor_pos()]) }';
my @and_action_cases = (
    ['xy', [['X','Y'],'y',2], 2, \@and_once],
    ['xyxy', [['X','Y','X','Y'],'y',4], 4, \@and_twice],
    ['xyx', [['X','Y','X'],'x',3], 3, \@and_partial],
    ['x', undef, 1, [['Top','Top',0,1]]],
);
check_finalization('adjacent repeated AND E leaves actions on their own slots',
    "$and_setup$and_local_slots$and_action_end\n$and_edge_actions", \@and_action_cases);
check_finalization('prefix repeated AND E leaves actions on their own slots',
    "$and_setup$and_action_end\n$and_local_slots$and_edge_actions", \@and_action_cases);

my $and_ex_fallthrough = $and_setup . $and_local_slots . $and_edge_actions
    . ' EX { push(seen,"EX") }' . "\n$and_action_end\n";
check_finalization('repeated AND E follows a satisfied EX fallthrough', $and_ex_fallthrough, [
    ['xy', [['X','Y','EX'],'y',2], 2, \@and_once],
    ['xyx', [['X','Y','X','EX'],'x',3], 3, \@and_partial],
    $and_action_cases[1],
]);
check_finalization('a repeated AND EX return supplies the rule value before E',
    "$and_setup LX { return(\"UNEXPECTED_LX\") }\n$and_local_slots$and_edge_actions EX { return(\"EXIT\") }\n$and_action_end\n",
    [['xy', 'EXIT', 2, \@and_once], $and_action_cases[1]]);

my $ordered_miss_return = <<'SPEC';
Top::AND{1,2}
 I { seen = [] }
 LX { push(seen, "LX"); return([copy(seen), cursor_pos()]) }
 /x/ -> Top[0] { set(flag, true) }
 /y/ -> Top[1] { return("action") }
 EX { push(seen, "EX") }
 E { push(seen, "E"); return([copy(seen), cursor_pos()]) }
SPEC
check_finalization('repeated AND LX returns at rule scope after a miss', $ordered_miss_return, [
    ['x', [['LX'], 1], 1, [['Top','Top',0,1]]],
    ['y', [['LX'], 0], 0, []],
    ['xy', [['EX','LX'], 2], 2, \@and_once],
    ['xyx', [['EX','LX'], 3], 3, \@and_partial],
    ['xyxy', [['E'], 4], 4, \@and_twice],
]);
(my $ordered_zero_miss = $ordered_miss_return) =~ s/AND\{1,2\}/AND{0,0}/;
check_finalization('repeated AND at maximum zero enters E before trying a slot',
    $ordered_zero_miss, [['xy', [['E'], 0], 0, []]]);
(my $ordered_miss_fallthrough = $ordered_miss_return) =~ s/^ LX \{[^\n]+/ LX { push(seen, "LX") }/m;
check_finalization('a repeated AND LX falls through to E after a satisfied miss',
    $ordered_miss_fallthrough, [
        ['x', undef, 1, [['Top','Top',0,1]]],
        ['xyx', [['EX','LX','E'], 3], 3, \@and_partial],
    ]);

subtest 'a repeated AND LX fallthrough keeps minimum and collection results' => sub {
    my $source = <<'SPEC';
Top::AND{1,2}
 LX { print("miss-hook") }
 /x/ -> Top[0] { set(flag, true) }
 /y/ -> Top[1] { return("action") }
SPEC
    my %context;
    for my $route (parser_routes($source, \%context)) {
        for my $case (['x', undef, 1, 1], ['xyx', ['action'], 3, 1], ['xyxy', ['action','action'], 4, 0]) {
            my ($input, $expected, $cursor, $miss_count) = @$case;
            my @messages;
            my $value = $route->[1]->(\$input, {diagnostic_sink => sub { push @messages, $_[0]{message} }});
            is_deeply($value, $expected, "$route->[0] $input keeps the result");
            is(pos($input), $cursor, "$route->[0] $input keeps the cursor");
            is_deeply(\@messages, [('miss-hook') x $miss_count], "$route->[0] $input reports LX once on a miss");
        }
    }
};

my $recognize_repeated_and = <<'SPEC';
Top:: I {
  tx = recognition_checkpoint();
  matched = recognize_once(tx, call(Child));
  recognition_rollback(tx);
  return([matched,cursor_pos()]);
}
Child:AND{1,2}
 -> Left { length(input_text()) }
 -> Right { length(input_text()) }
 E { return(9) }
Left: /x/
Right: /y/
SPEC
my @child_group = (['Child','Left',0,1], ['Child','Right',0,2]);
check_finalization('repeated AND recognizes a completed group after exhaustion', $recognize_repeated_and, [
    ['xy', [1,0], 0, \@child_group],
    ['xyx', [1,0], 0, [@child_group, ['Child','Left',0,3]]],
    ['x', [0,0], 0, [['Child','Left',0,1]]],
    ['y', [0,0], 0, []],
]);

my $ordered_phases = <<'SPEC';
Top::AND{1,2}
 I { seen = [] }
 LS { push(seen,["LS",match_text(),cursor_pos()]) }
 LE { push(seen,["LE",match_text(),cursor_pos()]) }
 /x/
 /y/
 -> Top[0] { push(seen,["X",match_text(),cursor_pos()]) }
 -> Top[1] { push(seen,["Y",match_text(),cursor_pos()]) }
 IT { push(seen,["IT",match_text(),cursor_pos()]) }
 E { return(copy(seen)) }
SPEC
my @first_ordered_group = (
    ['LS',undef,0], ['X','x',1], ['LE','x',1], ['Y','y',2], ['LE','y',2], ['IT','y',2],
);
my @next_ordered_attempt = (@first_ordered_group, ['LS','y',2]);
check_finalization('repeated AND starts each attempt and ends each accepted slot', $ordered_phases, [
    ['xy', \@next_ordered_attempt, 2, \@and_once],
    ['xyx', [@next_ordered_attempt, ['X','x',3], ['LE','x',3]], 3, \@and_partial],
    ['xyxy', [@next_ordered_attempt, ['X','x',3], ['LE','x',3], ['Y','y',4], ['LE','y',4], ['IT','y',4]], 4, \@and_twice],
]);

check_finalization('repeated AND LS can exit before the first match',
    "Top::AND{1,2}\n LS { return([\"LS\",match_text(),cursor_pos()]) }\n$and_local_slots E { return(\"E\") }\n",
    [['xy', ['LS',undef,0], 0, []], ['y', ['LS',undef,0], 0, []]]);
check_finalization('repeated AND LE can return a falsey whole-rule value before later slots',
    "Top::AND{1,2}\n LE { return(0) }\n$and_local_slots E { return(\"E\") }\n",
    [['xy', 0, 1, [['Top','Top',0,1]]], ['y', undef, 0, []]]);
check_finalization('repeated AND LS cannot skip the progress check with next',
    "Top::AND{1,2}\n LS { next() }\n$and_local_slots E { return(\"E\") }\n",
    [['xy', undef, 0, []]]);

my $ordered_iteration = ' IT { push(seen,["IT",match_text(),cursor_pos()]) }' . "\n";
my $ordered_iteration_end = ' E { return(copy(seen)) }' . "\n";
my @ordered_iteration_cases = (
    ['xy', [['IT','y',2]], 2, \@and_once],
    ['xyx', [['IT','y',2]], 3, \@and_partial],
    ['xyxy', [['IT','y',2], ['IT','y',4]], 4, \@and_twice],
    ['x', undef, 1, [['Top','Top',0,1]]],
);
check_finalization('prefix IT runs after a complete local AND group',
    $and_setup . $ordered_iteration . $and_local_slots . $ordered_iteration_end,
    \@ordered_iteration_cases);
check_finalization('adjacent IT runs after a complete local AND group',
    $and_setup . $and_local_slots . $ordered_iteration . $ordered_iteration_end,
    \@ordered_iteration_cases);
check_finalization('adjacent IT retains authored ordered actions and ignores partial groups',
    $and_setup . $and_local_slots . $ordered_iteration . $and_edge_actions . $ordered_iteration_end, [
        ['xy', ['X','Y',['IT','y',2]], 2, \@and_once],
        ['xyx', ['X','Y',['IT','y',2],'X'], 3, \@and_partial],
        ['x', undef, 1, [['Top','Top',0,1]]],
    ]);

my $return_from_iteration = ' IT { return([match_text(),cursor_pos()]) }' . "\n";
my @iteration_only_cases = (
    ['xyxy', ['y',2], 2, \@and_once],
    ['x', undef, 1, [['Top','Top',0,1]]],
);
check_finalization('prefix IT can finalize a local repeated AND without E',
    "Top::AND{1,2}\n" . $return_from_iteration . $and_local_slots, \@iteration_only_cases);
check_finalization('adjacent IT can finalize a local repeated AND without E',
    "Top::AND{1,2}\n" . $and_local_slots . $return_from_iteration, \@iteration_only_cases);

done_testing();
