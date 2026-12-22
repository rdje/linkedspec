use strict;
use warnings;
use Test::More;
use LinkedSpec ();
use LinkedSpec::BindingRuntime ();

my $sequence = 0;

sub observe {
    my ($body) = @_;
    my $source = "Top::\n I { $body }\n /x/ -> Done\nDone:\n /[a-z]+/\n";
    my %context;
    my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context);
    my $descriptor = LinkedSpec::Get(\$source, return_descriptor => 1);
    my $emitted = LinkedSpec::emit_generated_source(\$source, source_identity => 'statement-substitution.spec');
    my $package = 'StatementSubstitution' . ++$sequence;
    my $loaded = defined($emitted) && eval "package $package; $emitted; 1";
    my $input = 'xhello';
    my $native = $parser ? $parser->(\$input) : undef;
    my $native_error = $context{last_error};
    $input = 'xhello';
    my $fresh = $loaded ? eval { $package->can('Execute')->(\$input) } : undef;
    my $fresh_error = $@;
    return ($native, $fresh, $native_error, $fresh_error, $loaded,
        $descriptor->{spec}{Top}{meta}{action_rewriter});
}

for my $helper (qw(regex_subst substr)) {
    for my $flags ('g', '"g"', "'g'") {
        subtest "$helper $flags in an ordinary action and a callback" => sub {
            my @cases = (
                [qq{text = "AA"; $helper(text, /A/, "X", $flags); return(text)}, 'XX'],
                [qq{text = "AA"; tree = ["A"]; result = tree.map_leaves!() {
                      $helper(text, /A/, "X", $flags); return(text)
                  }; return([text, tree, result])}, ['XX', ['XX'], ['XX']]],
            );
            for my $case (@cases) {
                my ($native, $fresh, $error, $fresh_error, $loaded, $meta) = observe($case->[0]);
                ok($loaded, 'standalone source loads');
                is_deeply($native, $case->[1], 'native value');
                is_deeply($fresh, $case->[1], 'emitted value');
                is($error, undef, 'native succeeds');
                is($fresh_error, '', 'emitted execution succeeds');
                is_deeply($meta->{unresolved_helpers}, [], 'no unresolved helper');
                ok($meta->{language_agnostic_action_ir_ready}, 'descriptor is ready');
            }
        };
    }

    subtest "$helper protects the active target with the authored target span" => sub {
        my $body = qq{tree = ["A"]; result = tree.map_leaves!() {
                         $helper(tree, /A/, "changed", "g"); return("changed")
                     }; return(tree)};
        my ($native, $fresh, $error, $fresh_error, $loaded, $meta) = observe($body);
        ok($loaded, 'standalone source loads');
        is($native, undef, 'native does not publish a result');
        is($fresh, undef, 'emitted parser does not publish a result');
        for my $detail ($error && $error->{detail}, ref($fresh_error) eq 'HASH' && $fresh_error->{detail}) {
            ok(LinkedSpec::BindingRuntime::is_receiver_mutation_error($detail), 'public parser retains typed receiver mutation');
        }
        is($meta->{unresolved_helper_count}, 0, 'guarded substitution is a resolved helper');

        my $lowered = LinkedSpec::call_spec_handler_subst('Top', $body);
        my $handler = eval "sub { my (\$tree, \$result); my %__ls_binding_presence; $lowered }";
        ok($handler, 'public lowering compiles independently');
        eval { $handler->() } if $handler;
        my $guard = $@;
        ok(LinkedSpec::BindingRuntime::is_receiver_mutation_error($guard), 'lowered handler raises the typed guard');
        if (ref($guard)) {
            my $start = index($body, "$helper(tree") + length($helper) + 1;
            is_deeply($guard->{source_span}, {
                source_id => 'action:Top', start => $start, end => $start + length('tree'),
                unit => 'unicode_scalar', provenance => 'authored',
            }, 'guard selects the target, with coordinates in the containing action');
        }
    };

    subtest "$helper rejects host-only flags before emitting a substitution" => sub {
        my $body = qq{text = "AA"; $helper(text, /A/, "X", e); return(text)};
        my ($native, $fresh, $error, $fresh_error, $loaded, $meta) = observe($body);
        ok($loaded, 'standalone source loads');
        is($native, 'AA', 'native leaves value alone');
        is($fresh, 'AA', 'emitted parser leaves value alone');
        is_deeply($meta->{unresolved_helpers}, [$helper], 'descriptor names the rejected spelling');
        my $lowered = LinkedSpec::call_spec_handler_subst('Top', $body);
        unlike($lowered, qr/\b\Q$helper\E\s*\(|=~\s*s\{/, 'neither a host call nor host substitution is emitted');
    };
}

subtest 'literal replacement expansion, regex flags and pure character slicing' => sub {
    my $body = q{text = "Aa"; regex_subst(text, /(a)/i, "$0/$1", "g");
        return([text, substr("abcd", 1, 2)])};
    my ($native, $fresh, $error, $fresh_error, $loaded, $meta) = observe($body);
    ok($loaded, 'standalone source loads');
    is_deeply($native, ['A/Aa/a', 'bc'], 'native expands match references and leaves slicing pure');
    is_deeply($fresh, ['A/Aa/a', 'bc'], 'emitted parser keeps the same boundary');
    is_deeply($meta->{unresolved_helpers}, [], 'literal substitution and pure slice are both resolved');
};

subtest 'scoped calls preserve literal braces, escaped slashes and empty replacement' => sub {
    my $body = q~text = "a}b/c"; regex_subst(Top, text, /[}]/, "{", "");
        tree = ["A"]; tree.map_leaves!() { substr(Top, text, /b\//, //, g); return(text) };
        return([text, tree])~;
    my ($native, $fresh, $error, $fresh_error, $loaded, $meta) = observe($body);
    ok($loaded, 'standalone source loads');
    is_deeply($native, ['a{c', ['a{c']], 'ordinary and callback literals survive native lowering');
    is_deeply($fresh, ['a{c', ['a{c']], 'ordinary and callback literals survive emitted lowering');
    is_deeply($meta->{unresolved_helpers}, [], 'both scoped helpers resolve');
};

subtest 'invalid statement operands are diagnosed before any operand effect' => sub {
    my $body = q{text = "A"; regex_subst(text, /A/, { text = "effect"; "X" }, g);
        result = regex_subst(text, /A/, "X", "g"); return([text, result])};
    my ($native, $fresh, $error, $fresh_error, $loaded, $meta) = observe($body);
    ok($loaded, 'standalone source loads');
    is_deeply($native, ['A', undef], 'invalid statement and value use skip mutation');
    is_deeply($fresh, ['A', undef], 'emitted code skips the same operands');
    is_deeply($meta->{unresolved_helpers}, ['regex_subst'], 'descriptor names the rejected calls');
};

subtest 'final callback statements still run through the receiver guard' => sub {
    my $body = q{tree = ["A"]; return(tree.map_leaves!() {
        if(false) { return("skip") }; regex_subst(tree, /A/, "X", "g")
    })};
    my ($native, $fresh, $error, $fresh_error, $loaded, $meta) = observe($body);
    ok($loaded, 'standalone source loads');
    is($native, undef, 'native final statement fails instead of publishing');
    is($fresh, undef, 'emitted final statement fails instead of publishing');
    ok(LinkedSpec::BindingRuntime::is_receiver_mutation_error($error && $error->{detail}),
        'final statement retains the native receiver guard');
    ok(LinkedSpec::BindingRuntime::is_receiver_mutation_error(ref($fresh_error) eq 'HASH' && $fresh_error->{detail}),
        'final statement retains the emitted receiver guard');
    is($meta->{unresolved_helper_count}, 0, 'final statement is a resolved helper');
};

done_testing;
