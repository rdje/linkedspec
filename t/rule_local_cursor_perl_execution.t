use strict;
use warnings;

use File::Temp qw(tempdir tempfile);
use FindBin qw($Bin);
use JSON::PP ();
use Test::More;

use lib "$Bin/../perl";
use LinkedSpec;
use LinkedSpec::BootstrapSpec ();

my $contract_path = "$Bin/../capability_conformance/rule_local_cursor_contract.json";
open my $contract_fh, '<', $contract_path or die "cannot open $contract_path: $!";
my $contract = JSON::PP->new->decode(do { local $/; <$contract_fh> });
close $contract_fh or die "cannot close $contract_path: $!";

sub run_live {
 my ($source, $input, %option) = @_;
 my %runtime_ctx;
 my $parser_source = '';
 my $parser = LinkedSpec::Get(
  \$source,
  runtime_ctx_ref => \%runtime_ctx,
  dump_parser_source => 1,
  parser_source_ref => \$parser_source,
  %option,
 );
 return ($parser, undef, \%runtime_ctx, $parser_source) unless ref($parser) eq 'CODE';
 my $result = $parser->(\$input);
 return ($parser, $result, \%runtime_ctx, $parser_source)
}

sub assert_live_case {
 my ($case) = @_;
 my ($parser, $result, $ctx) = run_live(
  $case->{source},
  $case->{input},
 );
 ok(ref($parser) eq 'CODE', "$case->{id} compiles")
  or diag(JSON::PP->new->canonical->encode($ctx->{last_error} // {}));
 if ($case->{expected_defined}) {
  is_deeply($result, $case->{expected}, "$case->{id} spends parent and child policies independently");
 } else {
  ok(!defined($result), "$case->{id} rejects when the child-owned consume boundary is not contiguous");
 }
 my %descriptor_ctx;
 my $descriptor_source = $case->{source};
 my $descriptor = LinkedSpec::Get(\$descriptor_source, return_descriptor => 1, runtime_ctx_ref => \%descriptor_ctx);
 ok(ref($descriptor) eq 'HASH', "$case->{id} descriptor compiles beside live execution")
  or diag(JSON::PP->new->canonical->encode($descriptor_ctx{last_error} // {}));
 return unless ref($descriptor) eq 'HASH';
 is(
  $descriptor->{meta}{cursor_contract},
  $contract->{descriptor_contract}{meta}{cursor_contract},
  "$case->{id} descriptor identifies the rule-local cursor contract",
 );
 is(
  $descriptor->{spec}{Top}{meta}{cursor_policy},
  $case->{descriptor_parent_cursor},
  "$case->{id} descriptor agrees with the live parent policy",
 );
 for my $child_label (@{$case->{descriptor_child_labels} || ['Child']}) {
  is(
   $descriptor->{spec}{$child_label}{meta}{cursor_policy},
   $case->{descriptor_child_cursor},
   "$case->{id} descriptor agrees with the live $child_label policy",
  );
 }
}

my %parent_child_case = (
 and_to_or_blind => {
  input => 'prefix x',
  expected_defined => 1,
  expected => ['hit'],
  source => <<'SPEC',
Top::AND
 => Child
Child:
 /x/
 -> Child { return("hit") }
SPEC
 },
 or_to_and_blind => {
  input => 'prefix x',
  expected_defined => 0,
  source => <<'SPEC',
Top::|
 => Child
Child:AND
 /x/
 -> Child { return("hit") }
SPEC
 },
 and_to_or_action => {
  input => 'x junk x',
  expected_defined => 1,
  expected => 'hit',
  source => <<'SPEC',
Top::AND
 -> Child { return(call(Child)) }
Child:
 /x/
 -> Child { return("hit") }
SPEC
 },
 or_to_and_action => {
  input => 'prefix x junk x',
  expected_defined => 0,
  source => <<'SPEC',
Top::|
 -> Child { return(call(Child)) }
Child:AND
 /x/
 -> Child { return("hit") }
SPEC
 },
 and_to_or_call => {
  input => 'p junk x',
  expected_defined => 1,
  expected => 'hit',
  source => <<'SPEC',
Top::AND
 /p/
 -> Top { return(call(Child)) }
Child:
 /x/
 -> Child { return("hit") }
SPEC
 },
 or_to_and_call => {
  input => 'prefix p junk x',
  expected_defined => 0,
  source => <<'SPEC',
Top::|
 /p/
 -> Top { return(call(Child)) }
Child:AND
 /x/
 -> Child { return("hit") }
SPEC
 },
 and_to_or_recursion => {
  input => 'p junk xp junk z',
  expected_defined => 1,
  expected => [['done']],
  source => <<'SPEC',
Top::AND
 /p/
 -> Top { return(call(Child)) }
Child:OR
 /x/ -> Child[0] { return(call(Top)) }
 /z/ -> Child[1] { return("done") }
SPEC
 },
 or_to_and_recursion => {
  input => 'junk p junk x z',
  expected_defined => 0,
  source => <<'SPEC',
Top::|
 /p/ -> Top[0] { return(call(Child)) }
 /z/ -> Top[1] { return("done") }
Child:AND
 /x/ -> Child { return(call(Top)) }
SPEC
 },
);

is_deeply(
 [sort keys %parent_child_case],
 [sort map { $_->{id} } @{$contract->{parent_child_cases}}],
 'focused live cases cover every neutral parent/child mechanism row',
);
for my $contract_case (@{$contract->{parent_child_cases}}) {
 my $case = $parent_child_case{$contract_case->{id}};
 $case->{id} = $contract_case->{id};
 $case->{descriptor_parent_cursor} = $contract_case->{expected}{parent_cursor};
 $case->{descriptor_child_cursor} = $contract_case->{expected}{child_cursor};
 assert_live_case($case);
}

my $and_source = <<'SPEC';
Top::AND
 /x/
 -> Top { return("hit") }
SPEC
my ($and_parser, $and_result, $and_ctx, $and_parser_source) = run_live(
 $and_source,
 'prefix x',
);
ok(ref($and_parser) eq 'CODE', 'AND top rule compiles without a global cursor option')
 or diag(JSON::PP->new->canonical->encode($and_ctx->{last_error} // {}));
ok(!defined($and_result), 'AND top rule consumes at the current cursor from its family');
like(
 $and_parser_source,
 qr/LinkedRE::match_slot\(\$STRING,[^\n]+, 'consume', \$info\)/,
 'captured generated-source v2 derives required-slot consume policy from live AND execution',
);

my $or_source = <<'SPEC';
Top::
 /x/
 -> Top { return("hit") }
SPEC
my ($or_parser, $or_result, $or_ctx, $or_parser_source) = run_live(
 $or_source,
 'prefix x',
);
ok(ref($or_parser) eq 'CODE', 'default/OR top rule compiles without a global cursor option')
 or diag(JSON::PP->new->canonical->encode($or_ctx->{last_error} // {}));
is($or_result, 'hit', 'default/OR top rule seeks from its family');
unlike(
 $or_parser_source,
 qr/LinkedRE::or\(\$STRING, \$\$descr\{dependency_regex_map\}\{Top\}, 'consume', \$info\)/,
 'captured generated-source v2 derives the same seek policy as live default/OR execution',
);

my %structural_case = (
 ordered_landmarks => {
  input => 'junk h junk b',
  expected_defined => 1,
  expected => ['header', 'body'],
  source => <<'SPEC',
Top::AND
 => Header
 => Body
Header:
 /h/
 -> Header { return("header") }
Body:
 /b/
 -> Body { return("body") }
SPEC
 },
 anchored_choice => {
  input => 'prefix x',
  expected_defined => 0,
  source => <<'SPEC',
Top::|
 => X
 => Y
X:AND
 /x/
 -> X { return("x") }
Y:AND
 /y/
 -> Y { return("y") }
SPEC
 },
);
is_deeply(
 [sort keys %structural_case],
 [sort map { $_->{id} } @{$contract->{structural_replacements}}],
 'focused live cases cover both neutral structural replacements',
);
for my $contract_case (@{$contract->{structural_replacements}}) {
 my $case = $structural_case{$contract_case->{id}};
 $case->{id} = $contract_case->{id};
 $case->{descriptor_parent_cursor} = $contract_case->{expected_parent_cursor};
 $case->{descriptor_child_cursor} = $contract_case->{expected_child_cursor};
 $case->{descriptor_child_labels} = $contract_case->{id} eq 'ordered_landmarks'
  ? ['Header', 'Body']
  : ['X', 'Y'];
 assert_live_case($case);
}

my ($loaded_fh, $loaded_path) = tempfile(SUFFIX => '.spec');
print {$loaded_fh} $and_source or die "cannot write $loaded_path: $!";
close $loaded_fh or die "cannot close $loaded_path: $!";
my $loaded_parser = LinkedSpec::get_parser($loaded_path);
ok(ref($loaded_parser) eq 'CODE', 'file-oriented parser factory compiles a rule-local cursor spec');
my $loaded_leading = 'prefix x';
ok(!defined($loaded_parser->(\$loaded_leading)), 'loaded AND rule rejects leading junk with its own consume policy');
my $loaded_exact = 'x';
is($loaded_parser->(\$loaded_exact), 'hit', 'loaded AND rule still accepts a contiguous match');

my %removed_factory_ctx;
my $removed_factory_parser = LinkedSpec::get_parser(
 $loaded_path,
 parse_mode => 'seek',
 runtime_ctx_ref => \%removed_factory_ctx,
);
ok(!defined($removed_factory_parser), 'file-oriented parser factory rejects the removed cursor override');
is($removed_factory_ctx{last_error}{stage}, 'prepare_options', 'parser factory rejection reaches option preparation');
is($removed_factory_ctx{last_error}{code}, 'parse_mode_override_removed', 'parser factory exposes the portable removal code');
is($removed_factory_ctx{last_error}{option_name}, 'parse_mode', 'parser factory exposes the normalized option name');

my $trace_dir = tempdir(CLEANUP => 1);
my $trace_path = "$trace_dir/rule-local-cursor.log";
LinkedSpec::configure_trace(
 trace_level => 'debug',
 trace_log_file => $trace_path,
 trace_log_mode => 'route',
 trace_reset_log => 1,
 trace_topic_spacing => 0,
);
my $trace_source = $parent_child_case{and_to_or_call}{source};
my ($trace_parser, $trace_result) = run_live($trace_source, 'p junk x');
is($trace_result, 'hit', 'traced mixed-family execution preserves the live result');
open my $trace_fh, '<', $trace_path or die "cannot open $trace_path: $!";
my $trace = do { local $/; <$trace_fh> };
close $trace_fh or die "cannot close $trace_path: $!";
like($trace, qr/generated_handler_branch:and_single_acode:Top:/, 'trace attributes the consuming parent handler');
like($trace, qr/generated_handler_branch:default:Child:/, 'trace attributes the seeking child handler');
like(
 $trace,
 qr/ENTER LinkedSpec::rule_handler:Top.*?Context: \{[^\n]*'cursor_policy' => 'consume'/s,
 'trace records the parent rule-owned consume policy',
);
like(
 $trace,
 qr/ENTER LinkedSpec::rule_handler:Child.*?Context: \{[^\n]*'cursor_policy' => 'seek'/s,
 'trace records the child rule-owned seek policy',
);
LinkedSpec::configure_trace(trace_level => 'none', trace_log_file => '', trace_log_mode => 'stdout');

my $generated_v2 = LinkedSpec::emit_generated_source(
 \$or_source,
 source_identity => 'rule-local-cursor-v2-boundary.spec',
);
unlike(
 $generated_v2,
 qr/LinkedRE::or\(\$STRING, \$\$descr\{dependency_regex_map\}\{Top\}, 'consume', \$info\)/,
 'generated-source v2 does not serialize the transitional caller-global mode',
);
like($generated_v2, qr/linkedspec-generated-source-v2/, 'generated-source contract identity advances to v2');
unlike($generated_v2, qr/linkedspec-generated-source-v1/, 'fresh generated source does not retain the v1 identity');

subtest 'indexed bare action bodies retain the written target slot' => sub {
 my $child = "\nChild:\n /a/\n second=/b/\n";
 my @cases = (
  ['numeric block', '', '1', 'numeric', 1, ' { return(match_text()) }', 'b'],
  ['named block', '', 'second', 'named', 'second', ' { return(match_text()) }', 'b'],
  ['numeric fluent', '', '1', 'numeric', 1, '.return(match_text())', 'b'],
  ['named fluent in OR', 'OR', 'second', 'named', 'second', '.return(match_text())', ['b']],
 );
 for my $case (@cases) {
  my ($label, $mode, $selector, $kind, $authored, $suffix, $expected) = @$case;
  my $member = "Child[$selector]$suffix";
  my $source = "Top::$mode\n $member$child";
  my $explicit = "Top::$mode\n -> $member$child";
  my ($parser, $value) = run_live($source, 'b');
  my ($explicit_parser, $explicit_value) = run_live($explicit, 'b');
  ok(ref($parser) eq 'CODE' && ref($explicit_parser) eq 'CODE', "$label and its explicit twin compile");
  is_deeply($value, $expected, "$label matches the selected slot");
  is_deeply($explicit_value, $expected, "$label agrees with its explicit twin");
  if (ref($parser) eq 'CODE') {
   my $other_slot = 'a';
   is($parser->(\$other_slot), undef, "$label misses the other slot");
  }

  my $descriptor = LinkedSpec::Get(\$source, return_descriptor => 1);
  my $meta = $descriptor && $descriptor->{spec}{Top}{meta};
  is($meta && $meta->{edge_ownership}, 'action', "$label derives action ownership");
  is_deeply($meta && $meta->{resolved_slot_edges}, [{
   target_rule => 'Child', regex_index => 1, target_slot_id => 'second',
   selector_kind => $kind, authored_selector => $authored,
  }], "$label retains typed selector provenance");
 }

 for my $case (
  ['1', ' { return(match_text()) }', 'regex_index', 1],
  ['second', '.return(match_text())', 'authored_selector', 'second'],
  ['second', '', 'authored_selector', 'second'],
 ) {
  my ($selector, $suffix, $field, $value) = @$case;
  my $source = "Top::AND\n Child[$selector]$suffix$child";
  my %context;
  ok(!defined(LinkedSpec::Get(\$source, runtime_ctx_ref => \%context)),
   "$selector$suffix cannot select a slot on a bare blind edge");
  is($context{last_error}{code}, 'bare_edge_index_requires_action', "$selector$suffix reports the ownership error");
  is($context{last_error}{$field}, $value, "$selector$suffix reports the written selector");
 }

 for my $member (
  'Child[missing] { return(match_text()) }',
  'Child[] { return(match_text()) }',
  'Child[1] { return(match_text()) } leftover',
  'first=/x/ Child[1] { return(match_text()) }',
 ) {
  my $source = "Top::\n $member$child";
  ok(!defined(LinkedSpec::Get(\$source)), "$member is rejected");
 }
};

subtest 'attached with on fluent edges reports a DSL diagnostic before emission' => sub {
 my $child = "\nChild:\n /a/\n second=/b/\n";
 for my $case (
  ['bare action', "Top::\n Child[1].with() { return(value) }", 2],
  ['explicit action', "Top::\n -> Child[second].set(seen, 1).with() { return(value) }", 2],
  ['header-rest action', 'Top:: Child[1] . with ( ) { return(value) }', 1],
  ['bare blind', "Top::AND\n Child.with() { return(value) }", 2],
  ['explicit blind', "Top::AND\n => Child.with() { return(value) }", 2],
 ) {
  my ($name, $start, $line) = @$case;
  my ($parser, undef, $context) = run_live($start.$child, 'b');
  ok(!defined($parser), "$name rejects the contextual fluent form");
  my $error = $context->{last_error} // {};
  is_deeply(
   [@{$error}{qw(type code stage rule_label target line)}],
   ['compiler_pipeline', 'unsupported_contextual_edge_helper', 'normalize_edges', 'Top', 'Child', $line],
   "$name reports the authored edge before handler compilation",
  );
  like($error->{detail} // '', qr/with\(match_text\(\)\)/, "$name points to the structured value form");
 }

 for my $prefix ('', '-> ') {
  my $fluent = "Top::\n ${prefix}Child[1].if(1) { return(match_text()) }$child";
  my (undef, $result) = run_live($fluent, 'b');
  is($result, 'b', "${prefix}attached conditional retains its edge and selector");
  my $structured = "Top::\n ${prefix}Child[1] { return(with(match_text()) { return(cat(value, \"!\")) }) }$child";
  my (undef, $scoped) = run_live($structured, 'b');
  is($scoped, 'b!', "${prefix}structured edge still reads the scoped value");
 }
};

subtest 'header-rest bare members preserve the body edge and source line' => sub {
 my $rules = "\r\nChild:\r\n /a/\r\n second=/b/\r\nOther: /c/\r\n";
 for my $case (
  ['', 'Child', 'a', undef],
  ['', 'Child { return(match_text()) }', 'a', 'a'],
  ['', 'Child.return(match_text())', 'a', 'a'],
  ['', 'Child[1]', 'b', undef],
  ['', 'Child[1] { return(match_text()) }', 'b', 'b'],
  ['', 'Child[second].return(match_text())', 'b', 'b'],
  ['OR', 'Child[1] | Other { return(match_text()) }', 'cb', ['c', 'b']],
 ) {
  my ($mode, $member, $input, $expected) = @$case;
  my $header = "# source position control\r\nTop::$mode\t$member$rules";
  my $body = "# source position control\r\nTop::$mode\r\n\t$member$rules";
  my ($header_parser, $header_value) = run_live($header, $input);
  my ($body_parser, $body_value) = run_live($body, $input);
  ok(ref($header_parser) eq 'CODE' && ref($body_parser) eq 'CODE', "$member compiles at both legal starts");
  is_deeply($header_value, $expected, "$member executes from the header");
  is_deeply($body_value, $expected, "$member agrees with the body form");

  my ($ok, $parsed) = LinkedSpec::BootstrapSpec::run_bootstrap_parse(\$header);
  my $entry = $ok && $parsed->[0][1];
  is($entry && $entry->[0], 'BARE_EDGE', "$member retains its typed owner");
  if ($entry && $entry->[0] eq 'BARE_EDGE') {
   my $targets = $entry->[1]{targets};
   is_deeply([map { $_->{line} } @$targets], [(2) x @$targets],
    "$member retains the header's physical line for each target");
  }
 }

 for my $member ('I { return("setup") }', 'I.return("setup")') {
  my $source = "Top:: $member$rules";
  my (undef, $result) = run_live($source, 'b');
  is($result, 'setup', "$member retains lifecycle priority");
 }

 my $explicit = "Top:: -> Child[1] { return(match_text()) }$rules";
 my (undef, $explicit_result) = run_live($explicit, 'b');
 is($explicit_result, 'b', 'explicit header edge keeps its target');

 for my $member ('Child[1]', 'Child[second].return(match_text())') {
  my $source = "Top::AND $member$rules";
  my %context;
  ok(!defined(LinkedSpec::Get(\$source, runtime_ctx_ref => \%context)), "$member cannot select a blind slot");
  is($context{last_error}{code}, 'bare_edge_index_requires_action', "$member keeps the AND ownership error");
 }

 for my $member ('/x/ Child[1] { return(match_text()) }',
  'Child[1] { return(match_text()) } extra',
  'Child[second] { return(match_text())') {
  my $source = "Top:: $member$rules";
  ok(!defined(LinkedSpec::Get(\$source)), "$member is rejected");
 }
};

subtest 'trailing comments preserve complete-line bare members' => sub {
 my @cases = (
  ['plain header', "Top::|\tChild # -> Missing", 1, undef, 'parent-exit'],
  ['named body', "Top::|\n Child[needed]#=/z/ ) -> Missing", 2, 'needed', 'parent-exit'],
  ['numeric header', "Top::| Child[1]#=/z/", 1, 1, 'parent-exit'],
  ['block header', 'Top::| Child[1] { return("block #") } # -> Missing', 1, 1, 'block #'],
  ['fluent body', "Top::|\n" . ' Child[needed].return("fluent #")# -> Missing', 2, 'needed', 'fluent #'],
  ['unindexed tight body', "Top::|\n Child#=/z/", 2, undef, 'parent-exit'],
 );
 my $generated = 0;
 for my $newline ("\n", "\r\n") {
  for my $case (@cases) {
   my ($name, $start, $line, $selector, $expected) = @$case;
   my $source = "$start\n E { return(cat(\"parent-\", retv)) }\nChild:OR\n /b/\n needed=/x/\n E { return(\"exit\") }\n";
   $source =~ s/\n/$newline/g;
   my $label = "$name " . ($newline eq "\n" ? 'LF' : 'CRLF');

   my $input = defined($selector) ? 'xx' : 'bb';
   my (undef, $result, $context) = run_live($source, $input);
   is($result, $expected, "$label dispatches the child");
   is($context->{last_error}, undef, "$label has no syntax error");

   my ($parsed, $paragraphs) = LinkedSpec::BootstrapSpec::run_bootstrap_parse(\$source);
   my $entry = $parsed && $paragraphs->[0][1];
   my $target = $entry && $entry->[0] eq 'BARE_EDGE' && $entry->[1]{targets}[0];
   is_deeply($target && [@{$target}{qw(label line authored_selector)}], ['Child', $line, $selector],
    "$label retains the target, authored line and selector");

   next unless $name eq 'plain header' || $name eq 'block header' || $name eq 'fluent body';
   my $emitted = eval { LinkedSpec::emit_generated_source(\$source, source_identity => 'bare-edge-comment.spec') };
   my $package = 'BareCommentGenerated' . ++$generated;
   my $loaded = defined($emitted) ? eval "package $package; $emitted; 1" : undef;
   ok($loaded, "$label emits and loads") or diag($@);
   my $execute = $loaded && $package->can('Execute');
   is($execute ? $execute->(\$input) : undef, $expected, "$label emitted result");
  }
 }

 my $after_regex = "Top:: /x/ Child # -> Missing\nChild: /x/\n";
 ok(!defined(LinkedSpec::Get(\$after_regex)), 'a comment does not admit a bare edge after a header regex');

 my $and = $parent_child_case{and_to_or_blind}{source};
 $and =~ s/=> Child/Child # -> Missing/;
 my (undef, $and_result) = run_live($and, 'prefix x');
 is_deeply($and_result, ['hit'], 'a commented bare member retains AND blind ownership');
};

subtest 'self-hosted grammar retains header-rest bare edges' => sub {
 open my $grammar_file, '<:encoding(UTF-8)', "$Bin/../specs/spec.spec" or die $!;
 my $grammar = do { local $/; <$grammar_file> };
 close $grammar_file or die $!;
 my $parser = LinkedSpec::Get(\$grammar);
 ok(ref($parser) eq 'CODE', 'authored grammar compiles') or return;

 my $tail = "\r\nChild:\r\n /a/\r\n second=/b/\r\nOther: /c/\r\n";
 my @members = (
  ['Child', {target => 'Child', index => undef}],
  ['Child[1]', {target => 'Child', index => '1'}],
  ['Child { return(match_text()) }', {targets => 'Child', code => '{ return(match_text()) }'}],
  ['Child[1] { return(match_text()) }', {targets => 'Child[1]', code => '{ return(match_text()) }'}],
  ['Child.return(match_text())', {target => 'Child', index => undef, fluent => '.return(match_text())'}],
  ['Child[second].return(match_text())', {target => 'Child', index => 'second', fluent => '.return(match_text())'}],
  ['Child[1] | Other { return(match_text()) }',
   {targets => 'Child[1] | Other', code => '{ return(match_text()) }'}],
 );
 for my $case (@members) {
  my ($member, $fields) = @$case;
  my $expected = {type => 'bare_edge', source_form => 'bare', %$fields};
  for my $separator ("\t", "\r\n\t") {
   for my $suffix ('', '#=/z/ -> Missing') {
    my $source = "Top::$separator$member$suffix$tail";
    my $paragraphs = $parser->(\$source);
    my $placement = $separator eq "\t" ? 'header' : 'body';
    my $comment = length($suffix) ? ' with a trailing comment' : '';
    is_deeply([@{$paragraphs->[0]}[1 .. $#{$paragraphs->[0]}]], [$expected],
     "$member retains only the authored fields for $placement$comment");
   }
  }
  for my $suffix ('', ' # -> Missing') {
   my $source_after_regex = "Top:: /x/ $member$suffix$tail";
   my $paragraphs_after_regex = $parser->(\$source_after_regex);
   is_deeply([map { $_->{type} } @{$paragraphs_after_regex->[0]}], ['rule', 'regex'],
    "$member after a regex cannot start a bare edge$suffix");
  }
 }

 my $source_on_later_line = "Top:: /x/\r\n Child[1] { return(match_text()) }$tail";
 my $later_paragraphs = $parser->(\$source_on_later_line);
 is_deeply([map { $_->{type} } @{$later_paragraphs->[0]}], ['rule', 'regex', 'bare_edge'],
  'a later body line starts its own bare member');
 my $lifecycle = "Top:: I { return(\"entry\") }$tail";
 my $lifecycle_paragraphs = $parser->(\$lifecycle);
 is($lifecycle_paragraphs->[0][1]{type}, 'lifecycle', 'lifecycle placement keeps its grammar owner');
 my $commented_lifecycle = "Top::\r\n I { return(\"entry\") } # -> Missing$tail";
 my $commented_paragraphs = $parser->(\$commented_lifecycle);
 is_deeply([map { $_->{type} } @{$commented_paragraphs->[0]}], ['rule', 'lifecycle'],
  'an indented commented lifecycle block keeps priority over bare edges');
};

done_testing;
