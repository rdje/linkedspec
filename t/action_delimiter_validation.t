use strict;
use warnings;
use Test::More;
use LinkedSpec ();
use LinkedSpec::Validation ();

sub check_mismatch {
 my ($name, $spec, $line, $found, $expected) = @_;
 my $original = $spec;
 my @errors;
 my $ok = LinkedSpec::Validation::validate_dsl_syntax(\$spec, {
  on_failure => sub { push @errors, { @_ } },
 });
 ok(!$ok, "$name rejects");
 is(scalar @errors, 1, "$name reports once");
 is($errors[0]{summary}, "Mismatched closing delimiter '$found' in rule paragraph, expected '$expected'",
  "$name identifies both delimiters");
 is($errors[0]{rule_label}, 'Top', "$name names the owning rule");
 my $source_line = (split /\n/, $original)[$line - 1];
 like($errors[0]{detail}, qr/DSL Error at line $line:\n.*\n  Line: \Q$source_line\E\n/,
  "$name points to the original line");
 is($spec, $original, "$name preserves source");
}

my $broken = "Top:: I {\n return(1))\n";
check_mismatch('missing brace', $broken, 2, ')', '}');
check_mismatch('real brace follows', $broken . "}\n", 2, ')', '}');
check_mismatch('same line', "Top:: I { return(1] }\n", 1, ']', ')');
check_mismatch('after comment', "Top:: I {\n # ]\r return(1))\n", 2, ')', '}');
check_mismatch('crossed pair', "Top::\n /x/ -> Top { return([1)] }\n", 2, ')', ']');
check_mismatch('nested mixed lines', "Top::\r\n /x/ -> Top {\r\n return(\r\n [1, # ]\r\n 2}\r\n )\r\n }\r\n",
 5, '}', ']');
check_mismatch('nested block', "Top:: I { if(true) {\n return(1) ]\n }\n", 2, ']', '}');
check_mismatch('open call', "Top:: I { return(\n 1 }\n }\n", 2, '}', ')');
check_mismatch('callable signature', "Top:: I { cb={|x,q| return([1)] }; other={|x| return(x) } }\n",
 1, ')', ']');
check_mismatch('after raw quote', "Top:: I { note=q<([)]>; return([1)] }\n", 1, ')', ']');

for my $body (
 "return(\n [1, # )\n 2]\n )",
 'return("([)]")',
 "return(\"(\n]\")",
 'return(matches(")", /[)]/))',
 'return(q<([)]>)',
 "return(q<\n([)]>)",
 'return(`([)]`)',
 'return(q#[)#)',
 'return(q|[)|)',
 'cb={|x,q| return(x) }; return(cb(1,2))',
) {
 my $source = "Top:: I {\n $body\n }\n /x/\n";
 ok(LinkedSpec::Validation::validate_dsl_syntax(\$source, {}), "accepts $body");
}

my %context;
ok(!LinkedSpec::Get(\$broken, runtime_ctx_ref => \%context), 'Get refuses the mismatched block');
is($context{last_error}{stage}, 'validate_dsl_syntax', 'Get rejects before bootstrap');
like($context{last_error}{detail}, qr/DSL Error at line 2:/, 'Get preserves the diagnostic line');
done_testing;
