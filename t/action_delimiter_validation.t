use strict;
use warnings;
use utf8;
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

subtest 'validation detail preserves adjacent physical lines' => sub {
 my @cases = (
  ['first', "first\nmiddle\nlast", 0, [1, '', 'first', 'middle']],
  ['middle', "first\nmiddle\nlast", 6, [2, 'first', 'middle', 'last']],
  ['last', "first\nmiddle\nlast", 13, [3, 'middle', 'last', '']],
  ['zero', "before\n0\nafter", 7, [2, 'before', '0', 'after']],
  ['empty source', '', 0, [1, '', '', '']],
  ['blank line', "before\n\nafter", 7, [2, 'before', '', 'after']],
  ['trailing line', "text\n", 5, [2, 'text', '', '']],
  ['Unicode and CRLF', "é\r\nmiddle\r\nlast", 3, [2, "é\r", "middle\r", 'last']],
 );
 for my $case (@cases) {
  my ($name, $source, $position, $lines) = @$case;
  my $context = LinkedSpec::Validation::get_dsl_context(\$source, $position);
  is_deeply([@$context{qw(line_number prev_line current_line next_line)}], $lines, $name);
  is($context->{position}, $position, "$name preserves the position");
 }

 my $source = "Top:: I {\n0\n return(1))\n0\n}\n";
 my (%callback, %runtime);
 ok(!LinkedSpec::Validation::validate_dsl_syntax(\$source, {
  on_failure => sub { %callback = @_ },
 }), 'the validation callback reports the mismatched delimiter');
 ok(!LinkedSpec::Get(\$source, trace_level => -1, runtime_ctx_ref => \%runtime),
  'Get also rejects the mismatched delimiter');
 is($runtime{last_error}{stage}, 'validate_dsl_syntax', 'the validation stage is preserved');
 is($runtime{last_error}{detail}, $callback{detail}, 'Get preserves the callback detail');
 like($callback{detail}, qr/DSL Error at line 3:\n/, 'the diagnostic points to the mismatched delimiter');
 like($callback{detail}, qr/^  Previous: 0$/m, 'the previous zero line is shown');
 like($callback{detail}, qr/^  Next: 0$/m, 'the next zero line is shown');
};

done_testing;
