use strict;
use warnings;
use utf8;
use Test::More;
use File::Basename qw(dirname);
use File::Spec;
BEGIN {
 my $root = File::Spec->rel2abs(File::Spec->catdir(dirname(__FILE__), '..'));
 unshift @INC, File::Spec->catdir($root, 'perl');
}
use LinkedSpec;
use LinkedSpec::BootstrapSpec ();
use LinkedSpec::BootstrapSpec::Core ();
use JSON::PP ();

my $json = JSON::PP->new->canonical->ascii->allow_nonref;
my $sequence = 0;
my $check = sub {
 my ($name, $source, $expected) = @_;
 subtest $name => sub {
  my %ctx;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%ctx);
  ok(ref($parser) eq 'CODE', 'normal parser compiles');
  my $input = 'xy';
  my $value = eval { $parser->(\$input) };
  is($@, '', 'normal invocation does not throw');
  ok(!defined($ctx{last_error}), 'normal invocation has no handler error');
  is($json->encode($value), $json->encode($expected), 'normal value is exact');
  my $emitted = LinkedSpec::emit_generated_source(\$source,
   source_identity => 'compact-fluent-literals.spec');
  ok(defined($emitted) && length($emitted), 'public emitter returns source');
  my $package;
  do { $package = 'LinkedSpec::CompactLiteralGenerated'.++$sequence }
   while $package->can('Execute');
  my $loaded = defined($emitted) && eval "package $package;\n$emitted\n1;";
  ok($loaded, 'independently emitted source compiles') or diag($@);
  if ($loaded) {
   no strict 'refs';
   for (1..2) {
    my $text = 'xy';
    my $fresh = eval { &{"${package}::Execute"}(\$text) };
    is($@, '', 'emitted invocation does not throw');
    is($json->encode($fresh), $json->encode($expected), 'emitted value is exact on reuse');
   }
  }
 };
};

my @arguments = (
 [q{matches(")", /\)/)}, 1],
 [q{matches("(", /[(]/)}, 1],
 [q{matches(")", /(\))/)}, 1],
 [q{cat(")", "(")}, ')('],
 [q{"escaped \" )"}, 'escaped " )'],
);
for my $row (@arguments) {
 my ($args, $expected) = @$row;
 my $calls = LinkedSpec::BootstrapSpec::Core::_parse_method_call_chain(".return($args)");
 is_deeply($calls, [{method=>'return',args=>$args}], 'chain parser preserves authored argument bytes');
 my $source = "Top::\n I.return($args)\n /x/ -> Child\nChild: /y/\n";
 my ($ok, $parsed, $error) = LinkedSpec::BootstrapSpec::run_bootstrap_parse(\$source);
 ok($ok, 'public bootstrap parse succeeds') or diag($error);
 my ($top) = grep { $_->[0][1] eq 'Top' } @{$parsed || []};
 my ($icode) = grep { $_->[0] eq 'ICODE' } @{$top || []};
 is($icode && $icode->[1], "return($args)", 'captured lifecycle expression is complete');
 $check->("lifecycle $args", $source, $expected);
}
my $argument = q{matches(")", /\)/)};
for my $row (
 ['action', "Top::\n /x/ -> Child .return($argument)\nChild: /y/\n"],
 ['blind', "Top::AND\n => Child .return($argument)\nChild: /xy/\n"],
 ['bare', "Top::AND\n Child.return($argument)\nChild: /xy/\n"],
) { $check->($row->[0], $row->[1], 1) }
$check->('division calls retain their own parentheses',
 "Top::\n I.set(a, /(8, 2)).set(b, /(9, 3)).return([a,b])\n /x/\n", [4,3]);
for my $row (
 ['closing regex condition', q{matches(")", /\)/)}, 'yes'],
 ['opening regex condition', q{matches("(", /[(]/)}, 'yes'],
 ['false regex condition', q{matches("x", /\)/)}, 'no'],
) {
 my ($name, $condition, $expected) = @$row;
 $check->($name,
  "Top::\n I.when($condition) { return(\"yes\") }.otherwise { return(\"no\") }\n /x/\n", $expected);
}
$check->('elseif regex condition',
 "Top::\n I.when(false) { return(\"wrong\") }.elseif($argument) { return(\"yes\") }.otherwise { return(\"no\") }\n /x/\n", 'yes');
$check->('operand effects retain order and execute once',
 q{Top::
 I.set(order, "").return(cat({order = cat(order, ")"); ")"}, {order = cat(order, "("); "("}, order))
 /x/
}, ')()(');
my $example = File::Spec->catfile(dirname(__FILE__), '..', 'examples', 'compact-fluent-literals.spec');
open my $fh, '<:encoding(UTF-8)', $example or die "cannot read $example: $!";
my $source = do {local $/; <$fh>};
close $fh or die "cannot close $example: $!";
$check->('public multiline Unicode example', $source, [')', '(', ')(', 'é🦀)(', ')(', 1, 1]);

for my $chain ('.return("unfinished)', '.return(matches(")", /\)/)') {
 ok(!defined(LinkedSpec::BootstrapSpec::Core::_parse_method_call_chain($chain)),
  'malformed chain remains rejected');
}
my $invalid = "Top::\n I.return(matches(\")\", /\\)/)\n /x/\n";
my ($accepted, undef, $error) = LinkedSpec::BootstrapSpec::run_bootstrap_parse(\$invalid);
ok(!$accepted, 'public bootstrap refuses an unfinished compact argument list');
like($error, qr/Unterminated compact fluent argument list at line 2/, 'malformed diagnostic retains the source line');
done_testing() unless caller;
1;
