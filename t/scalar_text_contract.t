#!/usr/bin/env perl
use strict;
use warnings;
use utf8;
use Test::More;

use File::Basename qw(dirname);
use File::Spec;
use JSON::PP ();
use POSIX ();

BEGIN {
 my $repo_root = File::Spec->rel2abs(File::Spec->catdir(dirname(__FILE__), '..'));
 unshift @INC, File::Spec->catdir($repo_root, 'perl');
}

use LinkedSpec;
use LinkedSpec::ScalarText ();

my $repo_root = File::Spec->rel2abs(File::Spec->catdir(dirname(__FILE__), '..'));
my $contract_path = File::Spec->catfile(
 $repo_root,
 qw(capability_conformance scalar_text_contract.json),
);
open my $contract_fh, '<:encoding(UTF-8)', $contract_path
 or die "cannot read $contract_path: $!";
my $json = JSON::PP->new->canonical(1)->allow_nonref(1);
my $contract = $json->decode(do { local $/; <$contract_fh> });
close $contract_fh or die "cannot close $contract_path: $!";

is($contract->{format}, 1, 'scalar-text contract format is pinned');
is($contract->{contract_id}, 'linkedspec-scalar-text-v1', 'scalar-text contract id is pinned');
is_deeply($contract->{retired_names}, ['concat'], 'retired concat is not restored by coercion parity');
ok(!defined($contract->{policy}{codeblock}), 'codeblock is explicitly non-text');

my $spec = $contract->{spec_source};
my $parser = LinkedSpec::Get(\$spec);
ok(ref($parser) eq 'CODE', 'Perl reference compiles the neutral scalar-text fixture');
my $input = 'xx';
is_deeply($parser->(\$input), $contract->{expected}, 'Perl reference matches the neutral scalar-text fixture');

my $retired = LinkedSpec::call_spec_handler_subst('Top', 'return(concat("a", "b"))');
like($retired, qr/LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER:concat/, 'retired concat remains unsupported');

my $arity_path = File::Spec->catfile($repo_root, 'examples', 'cat-arity.spec');
open my $arity_fh, '<:encoding(UTF-8)', $arity_path or die "cannot read $arity_path: $!";
my $arity_source = do { local $/; <$arity_fh> };
close $arity_fh or die "cannot close $arity_path: $!";
my %cat_ctx;
my $cat_parser = LinkedSpec::Get(\$arity_source, runtime_ctx_ref => \%cat_ctx);
ok(ref($cat_parser) eq 'CODE', 'reference compiles the public cat arity example');
my $cat_input = 'xy';
my $cat_value = eval { $cat_parser->(\$cat_input) };
is($@, '', 'invalid cat arities do not throw');
is_deeply($cat_value, [undef, undef, 'ab', 'é🦀12', '', undef, undef, undef, undef,
 [undef, 0], ['ab', 'LR'], [undef, 'LR'], undef],
 'cat arity, typed fragments, operand effects and variable shadowing follow the contract');
ok(!defined($cat_ctx{last_error}), 'invalid cat arities add no runtime diagnostic');

my $collision = 'fn cat(value) { return(value) }' . "\nTop:: I { return(cat(\"a\")) }\n";
my %collision_ctx;
my $collision_parser = LinkedSpec::Get(\$collision, runtime_ctx_ref => \%collision_ctx);
ok(ref($collision_parser) ne 'CODE', 'user functions cannot replace the builtin cat helper');
like($collision_ctx{last_error}{detail}, qr/collides with built-in helper\/control name 'cat'/,
 'cat function collision retains its registry diagnostic');

subtest 'finite numeric fragments use shortest plain decimal on every Perl route' => sub {
 my $source = <<'SPEC';
Top::
 /x/ -> Done {
   small = 0.0000001;
   deferred = {|| return(cat(0.0000001, "!")) };
   return([
     cat(100000000000000000000.0, ""),
     cat(-100000000000000000000.0, ""),
     small.cat("!"),
     cat(1.0000000000000002, ""),
     cat(num_div(1, 16777216), ""),
     cat(1000000000000000100.0, ""),
     cat(-0.0, ""),
     cat("-0", "", "-0.0", "1e+20"),
     deferred()
   ])
 }
Done::
 /x/
SPEC
 my $expected = [
  '100000000000000000000', '-100000000000000000000', '0.0000001!',
  '1.0000000000000002', '0.00000005960464477539063', '1000000000000000100',
  '0', '-0-0.01e+20', '0.0000001!',
 ];
 my $native = LinkedSpec::Get(\$source);
 ok(ref($native) eq 'CODE', 'native source compiles');
 my $native_input = 'xx';
 is_deeply(ref($native) eq 'CODE' ? $native->(\$native_input) : undef, $expected,
  'native free, receiver and deferred text');
 my $emitted = LinkedSpec::emit_generated_source(\$source, source_identity => 'finite-decimal-cat.spec');
 my $loaded = eval "package ScalarTextDecimalProbe; $emitted; 1;";
 ok($loaded, 'standalone source loads') or diag($@);
 my $emitted_input = 'xx';
 is_deeply($loaded ? ScalarTextDecimalProbe::Execute(\$emitted_input) : undef, $expected,
  'standalone free, receiver and deferred text');

 my $smallest = POSIX::strtod('5e-324');
 my $largest = POSIX::strtod('1.7976931348623157e308');
 is(LinkedSpec::ScalarText::concatenate($smallest, ''), '0.' . ('0' x 323) . '5',
  'the smallest positive binary64 has a plain-decimal spelling');
 is(LinkedSpec::ScalarText::concatenate($largest, ''), '17976931348623157' . ('0' x 292),
  'the largest finite binary64 has a plain-decimal spelling');
 is(LinkedSpec::ScalarText::concatenate(9007199254740993, ''), '9007199254740993',
  'an exact native integer keeps digits beyond binary64 integer precision');
};

subtest 'long decimal source literals keep their numeric value' => sub {
 my $smallest = '0.' . ('0' x 323) . '5';
 my $below_perl_limit = '0.' . ('0' x 247) . '5';
 my $above_perl_limit = '0.' . ('0' x 248) . '5';
 my $largest = '17976931348623157' . ('0' x 292);
 my @cases = (
  ['minimum', $smallest, $smallest, scalar POSIX::strtod('5e-324')],
  ['negative_minimum', "-$smallest", "-$smallest", scalar POSIX::strtod('-5e-324')],
  ['maximum', "$largest.0", $largest, scalar POSIX::strtod('1.7976931348623157e308')],
  ['integer_spelling', $largest, $largest, scalar POSIX::strtod('1.7976931348623157e308')],
  ['below_limit', $below_perl_limit, $below_perl_limit, scalar POSIX::strtod('5e-248')],
  ['above_limit', $above_perl_limit, $above_perl_limit, scalar POSIX::strtod('5e-249')],
 );
 foreach my $case (@cases) {
  my ($name, $literal, $text, $number) = @$case;
  my $source = <<"SPEC";
Top::
 /x/ -> Done {
   number = $literal;
   deferred = {|| return(cat($literal, "!")) };
   return([number, cat($literal, ""), number.cat("!"), deferred(), cat("$literal", "")])
 }
Done::
 /x/
SPEC
  my $expected = [$number, $text, "$text!", "$text!", $literal];
  my %context;
  my $native = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context);
  ok(ref($native) eq 'CODE', "$name native source compiles")
   or diag(explain $context{last_error});
  my $native_input = 'xx';
  is($json->encode(ref($native) eq 'CODE' ? $native->(\$native_input) : undef),
   $json->encode($expected), "$name native preserves numeric and quoted values");

  my $emitted = eval {
   LinkedSpec::emit_generated_source(\$source, source_identity => "$name-decimal-cat.spec")
  };
  ok(defined($emitted), "$name standalone source emits") or diag($@);
  my $package = "ScalarTextLongDecimal::$name";
  my $loaded = defined($emitted) && eval "package $package; $emitted; 1;";
  ok($loaded, "$name standalone source loads") or diag($@);
  my $execute = $package->can('Execute');
  my $emitted_input = 'xx';
  is($json->encode($loaded && $execute ? $execute->(\$emitted_input) : undef),
   $json->encode($expected), "$name standalone preserves numeric and quoted values");
 }
};

done_testing;
