use strict;
use warnings;
use Test::More;
use LinkedSpec ();
use LinkedSpec::Validation ();

my $sequence = 0;
sub check_execution {
 my ($kind, $action, $expected) = @_;
 my $spec = "Top::\n /x/ -> Top {\n$action\n }\n";
 my $original = $spec;
 my %context;
 my $parser = LinkedSpec::Get(\$spec, runtime_ctx_ref => \%context);
 my $input = 'x';
 is($parser ? $parser->(\$input) : undef, $expected, "$kind live result");
 is($context{last_error}, undef, "$kind no deferred compilation error");
 my $emitted = eval { LinkedSpec::emit_generated_source(\$spec, source_identity => 'cr-comment.spec') };
 my $package = 'CrCommentGenerated' . ++$sequence;
 my $loaded = defined($emitted) ? eval "package $package; $emitted; 1" : undef;
 ok($loaded, "$kind loads emitted parser") or diag($@);
 my $execute = $loaded && $package->can('Execute');
 $input = 'x';
 is($execute ? $execute->(\$input) : undef, $expected, "$kind emitted result");
 is($spec, $original, "$kind retains physical source");
}

for my $case (
 ['implicit', 'name="ok" # note', '$name = "ok"; # note'],
 ['explicit', 'name="ok"; # note', '$name = "ok"; # note'],
 ['standalone', "name=\"ok\"\r# note", "\$name = \"ok\";\r# note"],
 ['helper', 'set(name, "ok") # note', '$name = "ok"; # note'],
) {
 my ($kind, $authored, $lowered) = @$case;
 my $action = $authored . "\rreturn(name)";
 is(LinkedSpec::call_spec_handler_subst('Top', $action), $lowered . "\nreturn \$name",
  "$kind only the host comment needs LF");
 check_execution($kind, $action, 'ok');
}

check_execution('nested', "if(1) {\r name=\"ok\" # note; )\r return(name)\r}", 'ok');
check_execution('quoted', "name=\"a#\rb\" # note\rreturn(name)", "a#\rb");
# The quoted DSL operand preserves a written backslash-r as two characters.
check_execution('written escape with physical CR pattern', "name=matches(\"a#\\rb\", /a#\rb/) # note\rreturn(name)", 0);
check_execution('physical CR pattern', "name=matches(\"a#\rb\", /a#\rb/) # note\rreturn(name)", 1);
check_execution('case-insensitive physical CR pattern', "name=matches(\"A#\rB\", /a#\rb/i) # note\rreturn(name)", 1);
is(LinkedSpec::call_spec_handler_subst('Top', "name=q#a\rb# # note\rreturn(name)"),
 "\$name = q#a\rb#; # note\nreturn \$name", 'a host hash quote retains its CR');
is(LinkedSpec::call_spec_handler_subst('Top', 'return("ok") # eof'),
 'return "ok" # eof', 'no newline added to an EOF comment');
my $invalid = "Top:: I {\n # note\r return(1) })\n";
my %failure;
ok(!LinkedSpec::Validation::validate_dsl_syntax(\$invalid, {on_failure => sub { %failure = @_ }}),
 'a comment does not hide a real unmatched closer after CR');
is($failure{summary}, "Unexpected closing delimiter ')' in rule paragraph",
 'the real unmatched delimiter remains visible');
like($failure{detail}, qr/DSL Error at line 2:/, 'diagnostic retains the original LF-based line');
done_testing;
