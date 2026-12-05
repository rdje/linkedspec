use strict;
use warnings;
use Test::More;
use JSON::PP ();
use LinkedSpec ();
use LinkedSpec::ActionIR::AST ();
use LinkedSpec::CodeblockRuntime ();

my $body = <<'BODY';
 chosen = [[1]]; out = (( chosen[0][0] = 2 )); chosen[0][0] = 3;
 entries = [1]; appended = (entries += 2); entries[0] = 9;
 meta = {}; stored = (meta["key"] = 7); meta["key"] = 8;
 scalar = (created = 9);
 argument = count((chosen[0][0] = 4));
 receiver = (chosen[0][0] = 5).count();
 effects = ""; ordered = [[0]];
 ordered_value = (ordered[{ effects = cat(effects,"a"); 0 }][{ effects = cat(effects,"b"); 0 }] = { effects = cat(effects,"c"); 7 });
 return([out,chosen,appended,entries,stored,meta,scalar,created,argument,receiver,ordered_value,effects,grouped_case()]);
BODY
my $source = "fn grouped_case() { saved = (fresh[0][0] = 2); return([saved,fresh]) }\nTop:: I { $body }";
my $expected = [[[2]],[[5]],[1,2],[9,2],{key=>7},{key=>8},9,9,1,1,[[7]],'abc',[[[2]],[[2]]]];
my $json = JSON::PP->new->canonical;
my %context;
my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context);
my $input = 'x';
my $actual = $parser->(\$input);
is($context{last_error}, undef, 'grouped assignment handler compiles and executes');
is($json->encode($actual), $json->encode($expected), 'stored, argument, receiver and function values keep effects and detached roots');

my $emitted = LinkedSpec::emit_generated_source(\$source, source_identity => 'grouped-assignment.spec');
my $loaded = eval "package LinkedSpec::GroupedAssignmentGenerated; $emitted; 1";
ok($loaded, 'fresh emitted grouped assignment parser compiles') or diag($@);
if ($loaded) {
    my $fresh_input = 'x';
    is($json->encode(LinkedSpec::GroupedAssignmentGenerated::Execute(\$fresh_input)),
        $json->encode($expected), 'fresh parser preserves grouped assignment values');
}

my $group = LinkedSpec::ActionIR::AST::parse_action_expr('(chosen[0][0]=2)');
is($group->{kind}, 'raw_perl', 'public AST grouping boundary is unchanged');
my $callback = LinkedSpec::ActionIR::AST::parse_action_expr('{|| chosen=[[1]]; return((chosen[0][0]=2)) }');
my $error;
eval { LinkedSpec::CodeblockRuntime::invoke($callback, [], {}, 'deferred-group', undef, {}, {}); 1 }
    or $error = $@;
like("$error", qr/LINKEDSPEC_CODEBLOCK_RUNTIME_ERROR:unsupported_codeblock_actionir/,
    'deferred raw grouped assignment retains its specific rejection');

subtest 'ordinary grouped numeric calls use the typed value path' => sub {
    my $number_source = <<'SPEC';
fn half(value) { result = (div(value,2)); return(result) }
fn read_outer() { return((div(caller_value,2))) }
Top:: I {
    caller_value = 14;
    values = [14,2];
    named = (div(values[0],values[1]));
    symbol = ((/(14,2)));
    canonical = (num_div(14,2));
    aggregate = (sum(values));
    legacy = ($values->[0]);
    return([named,symbol,canonical,aggregate,half(14),legacy,add((div(14,2)),3),read_outer()]);
}
SPEC
    my $expected = '[7,7,7,16,7,14,10,null]';
    my %context;
    my $parser = LinkedSpec::Get(\$number_source, runtime_ctx_ref => \%context);
    my $input = 'x';
    my $actual;
    $actual = $parser->(\$input) if ref($parser) eq 'CODE';
    is($context{last_error}, undef, 'native assignment groups compile and run');
    is($json->encode($actual), $expected, 'typed groups and raw host control retain their values');

    my $fresh = eval {
        my $emitted = LinkedSpec::emit_generated_source(\$number_source, source_identity => 'grouped-number.spec');
        eval "package LinkedSpec::GroupedNumericGenerated; $emitted; 1" or die $@;
        my $fresh_input = 'x';
        LinkedSpec::GroupedNumericGenerated::Execute(\$fresh_input);
    };
    is("$@", '', 'fresh grouped numeric source executes');
    is($json->encode($fresh), $expected, 'fresh and native grouped values agree');
    is(LinkedSpec::ActionIR::AST::parse_action_expr('(div(14,2))')->{kind}, 'raw_perl',
        'public AST grouping boundary is unchanged');
};

subtest 'parentheses around a bare selector receiver yield a migration diagnostic' => sub {
    my @cases = (
        ['Stored', 'items = ["a"]; out = (items)[0]; return(out)', 'items'],
        ['HashKey', 'keys = ["a"]; return({((keys))[0]:7})', 'keys'],
    );
    for my $case (@cases) {
        my ($name, $action, $binding) = @$case;
        my $source = "Top:: I { $action }\n";
        my (%context, $output, $actual);
        {
            open my $capture, '>', \$output or die "Cannot capture diagnostics: $!";
            local *STDOUT = $capture;
            my $parse = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context);
            my $input = 'x';
            $actual = $parse->(\$input) if ref($parse) eq 'CODE';
        }
        my $message = "LINKEDSPEC_GROUPED_BINDING_ACCESS: use ${binding}[...] without parentheses";
        is($actual, undef, "$name grouped index cannot silently produce a value");
        is($context{last_error}{stage}, 'rule_handler_eval', "$name fails through the normal action boundary");
        like($output, qr/\Q$message\E/, "$name native diagnostic explains the supported spelling");

        my $ok = eval {
            my $emitted = LinkedSpec::emit_generated_source(\$source, source_identity => "grouped-index-$name.spec");
            my $package = 'LinkedSpec::GroupedIndexGenerated' . $name;
            eval "package $package; $emitted; 1" or die $@;
            my $execute = $package->can('Execute') or die 'missing generated Execute';
            my $input = 'x';
            $execute->(\$input);
            1;
        };
        my $failure = $@;
        ok(!$ok, "$name generated parser rejects the grouped selector");
        is(ref($failure) eq 'HASH' ? $failure->{code} : undef, 'generated_execution_failed',
            "$name remains a generated execution error");
        like(ref($failure) eq 'HASH' ? "$failure->{detail}" : "$failure", qr/\Q$message\E/,
            "$name generated diagnostic explains the supported spelling");
    }
};

done_testing() unless caller;
1;
