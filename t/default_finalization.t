use strict;
use warnings;
use Test::More;
use LinkedSpec ();

my $sequence = 0;

sub check_finalization {
    my ($name, $source, $cases) = @_;
    subtest $name => sub {
        my %context;
        my $native = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context);
        ok(ref($native) eq 'CODE', 'native parser compiles') or diag($context{last_error});
        return unless ref($native) eq 'CODE';

        my $generated = LinkedSpec::emit_generated_source(
            \$source, source_identity => 'default-finalization.spec',
        );
        my $package = 'LinkedSpec::DefaultFinalizationTest' . ++$sequence;
        my $loaded = eval "package $package; $generated; 1";
        ok($loaded, 'fresh generated parser loads') or diag($@);
        return unless $loaded;
        no strict 'refs';
        my $fresh = *{"${package}::Execute"}{CODE};

        for my $route (['native', $native], ['fresh', $fresh]) {
            for my $case (@$cases) {
                my ($input, $expected, $cursor) = @$case;
                my $text = $input;
                my $value = eval { $route->[1]->(\$text) };
                is($@, '', "$route->[0] $input executes");
                is_deeply($value, $expected, "$route->[0] $input returns the expected value");
                is(pos($text), $cursor, "$route->[0] $input stops at the expected cursor");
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

done_testing();
