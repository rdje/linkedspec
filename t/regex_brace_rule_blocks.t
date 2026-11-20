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
use JSON::PP ();

my $json = JSON::PP->new->canonical->ascii->allow_nonref;
my $sequence = 0;
my $check = sub {
 my ($name, $source, $expression, $expected) = @_;
 subtest $name => sub {
  my ($ok, $ast, $error) = LinkedSpec::BootstrapSpec::run_bootstrap_parse(\$source);
  ok($ok, 'public bootstrap accepts the complete block') or diag($error);
  like($json->encode($ast), qr/\Q@{[substr($json->encode($expression),1,-1)]}\E/,
   'captured bootstrap payload retains the complete authored expression');
  my %ctx;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%ctx);
  ok(ref($parser) eq 'CODE', 'normal Get compiles');
  my $input = 'xy';
  my $value = eval { $parser->(\$input) };
  is($@, '', 'normal execution does not throw');
  ok(!defined($ctx{last_error}), 'normal execution has no handler error');
  is($json->encode($value), $json->encode($expected), 'normal value is exact');
  my $emitted = eval { LinkedSpec::emit_generated_source(\$source, source_identity => 'regex-brace-blocks.spec') };
  ok(defined($emitted) && length($emitted), 'public emitter returns source') or diag("$@");
  my $package;
  do { $package = 'LinkedSpec::RegexBraceGenerated'.++$sequence } while $package->can('Execute');
  my $loaded = defined($emitted) && eval "package $package;\n$emitted\n1;";
  ok($loaded, 'independently loaded emitted source compiles') or diag($@);
  if ($loaded) {
   no strict 'refs';
   for (1..2) {
    my $text = 'xy';
    my $fresh = eval { &{"${package}::Execute"}(\$text) };
    is($@, '', 'emitted execution does not throw');
    is($json->encode($fresh), $json->encode($expected), 'emitted result remains exact on reuse');
   }
  }
 };
};

my @expressions = (
 [q!matches("}", /}/)!, 1],
 [q!matches("{", /[{]/)!, 1],
 [q!matches("}", /\}/)!, 1],
 [q!matches("}", /(?:}){1}/)!, 1],
 [q!matches("}", /(})/)!, 1],
 [q!matches("/", /[\/{}]/)!, 1],
 [q!matches("x", /}/)!, 0],
 [q!matches("}", "}")!, 1],
 [q!matches("x", /x/)!, 1],
);
for my $row (@expressions) {
 my ($expression, $expected) = @$row;
 $check->("lifecycle $expression", "Top::\n I { return($expression) }\n /x/\n", $expression, $expected);
}
my $expression = q!matches("}", /}/)!;
for my $row (
 ['standalone', "Top::\n { return($expression) }\n /x/\n"],
 ['action', "Top::\n /x/ -> Child { return($expression) }\nChild: /y/\n"],
 ['blind', "Top::AND\n => Child { return($expression) }\nChild: /xy/\n"],
 ['bare edge', "Top::AND\n Child { return($expression) }\nChild: /xy/\n"],
 ['nested', "Top::\n I { when(true) { return($expression) } }\n /x/\n"],
) { $check->($row->[0], $row->[1], $expression, 1) }
$check->('regex-valued binding', qq!Top::\n I { pattern = /}/; return(matches("}", pattern)) }\n /x/\n!, q!pattern = /}/!, 1);
$check->('division calls retain block boundaries',
 qq!Top::\n I { a = /(8, 2); b = /(9, 3); return([a,b,$expression]) }\n /x/\n!, q!/(8, 2)!, [4,3,1]);

for my $name (qw(m qr)) {
 for my $pattern (q!/}/!, q!"}"!) {
  my $source = q!Top::
 I { my $__NAME__ = 8; my $a = $__NAME__ / 2; return(matches("}", __PATTERN__)) }
 /x/
!;
  $source =~ s/__NAME__/$name/g;
  $source =~ s/__PATTERN__/$pattern/g;
  $check->("host division $name before pattern $pattern", $source,
   qq!matches("}", $pattern)!, 1);
 }
}

my $source = "# é🦀\r\nTop::\r\n I {\r\n  return($expression)\r\n }\r\n /x/\r\n";
my ($ok, $ast, $error) = LinkedSpec::BootstrapSpec::run_bootstrap_parse(\$source);
ok($ok, 'multiline CRLF bootstrap accepts the block') or diag($error);
my ($icode) = grep { $_->[0] eq 'ICODE' } @{$ast->[0] || []};
is($icode && $icode->[1], "\r\n  return($expression)\r\n ", 'multiline payload bytes remain exact');
is($icode && $icode->[2]{source}, "I {\r\n  return($expression)\r\n }", 'multiline source remains exact');
is($icode && $icode->[2]{line}, 3, 'opening line remains exact after Unicode prefix');
$check->('multiline CRLF execution', $source, $expression, 1);


$check->('escaped quote and literal braces',
 qq!Top::\n I { return(cat("a\\\"}", '{')) }\n /x/\n!, q!cat("a\"}", '{')!, q!a"}{!);
$check->('multiline quoted brace',
 "Top::\n I { return(\"left\n}right\") }\n /x/\n", "left\n}right", "left\n}right");
$check->('comment braces stay outside structural depth',
 "Top::\n I {\n # } { / ignored\n return($expression)\n }\n /x/\n", $expression, 1);
subtest 'every explicit lifecycle marker retains source and opening line' => sub {
 for my $marker (qw(I LS LE LX E EX IT)) {
  my $source = "Top::\n $marker { return($expression) }\n /x/\n";
  my ($ok, $ast, $error) = LinkedSpec::BootstrapSpec::run_bootstrap_parse(\$source);
  ok($ok, "$marker bootstrap accepts the block") or diag($error);
  my ($row) = grep { $_->[0] eq "${marker}CODE" } @{$ast->[0] || []};
  is($row && $row->[1], " return($expression) ", "$marker payload is exact");
  is($row && $row->[2]{source}, "$marker { return($expression) }", "$marker source is exact");
  is($row && $row->[2]{line}, 2, "$marker opening line is exact");
 }
};
my $example = File::Spec->catfile(dirname(__FILE__), '..', 'examples', 'regex-brace-blocks.spec');
open my $fh, '<:encoding(UTF-8)', $example or die "cannot read $example: $!";
my $example_source = do { local $/; <$fh> };
close $fh or die "cannot close $example: $!";
my $expected = [1,1,1,1,0,4,'é🦀}'];
$check->('public regex-brace example', $example_source, q!matches("}", /}/)!, $expected);
subtest 'public emitted example executes in a fresh Perl process' => sub {
 require IPC::Open3;
 require Symbol;
 my $emitted = LinkedSpec::emit_generated_source(\$example_source,
  source_identity => 'examples/regex-brace-blocks.spec');
 my $driver = <<'DRIVER';
use strict;
use warnings;
use JSON::PP ();
binmode STDIN, ':encoding(UTF-8)';
my $source = do { local $/; <STDIN> };
eval $source;
die $@ if $@;
for (1..2) {
 my $text = 'xy';
 print JSON::PP->new->canonical->ascii->encode(Execute(\$text)), "\n";
}
DRIVER
 my ($input, $output, $error) = (Symbol::gensym(), Symbol::gensym(), Symbol::gensym());
 my $root = File::Spec->rel2abs(File::Spec->catdir(dirname(__FILE__), '..'));
 my $pid = IPC::Open3::open3($input, $output, $error, $^X,
  '-I'.File::Spec->catdir($root, 'perl'), '-e', $driver);
 binmode $input, ':encoding(UTF-8)';
 print {$input} $emitted;
 close $input or die "cannot close emitted child input: $!";
 my $stdout = do { local $/; <$output> };
 my $stderr = do { local $/; <$error> };
 close $output;
 close $error;
 waitpid($pid, 0);
 is($?, 0, 'fresh emitted child exits successfully') or diag($stderr);
 is($stderr, '', 'fresh emitted child has no warning/error');
 is_deeply([map { $json->decode($_) } grep { length } split /\n/, $stdout],
  [$expected, $expected], 'fresh emitted execution and reuse match authored values');
};


subtest 'malformed rule blocks retain structured rejection' => sub {
 my @sources = (
  "Top::\n I { return($expression)\n /x/\n",
  qq!Top::\n I { return(matches("}", /[}/)) }\n /x/\n!,
  "Top::\n I { return(\"unfinished }\n /x/\n",
  "Top::AND\n Child { return($expression)\nChild: /xy/\n",
 );
 for my $source (@sources) {
  my %ctx;
  my $parser = eval { LinkedSpec::Get(\$source, runtime_ctx_ref => \%ctx) };
  my $exception = "$@";
  if (ref($parser) eq 'CODE') {
   my $input = 'xy';
   eval { $parser->(\$input) };
   $exception .= "$@";
  }
  ok(ref($parser) ne 'CODE' || defined($ctx{last_error}) || length($exception),
   'malformed block cannot execute silently');
  is(ref($ctx{last_error}), 'HASH', 'failure retains structured runtime context');
  ok(length($ctx{last_error}{stage} // ''), 'failure identifies its stage');
  ok(length($ctx{last_error}{summary} // ''), 'failure retains its diagnostic summary');
 }
};

done_testing() unless caller;
1;
