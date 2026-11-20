#!/usr/bin/env perl
use strict;
use warnings;
use FindBin qw($Bin);
use lib "$Bin/../perl";
use JSON::PP ();
use IPC::Open3 ();
use Symbol qw(gensym);
use Test::More;
use LinkedSpec ();
use LinkedSpec::RecognitionEffects ();
use LinkedSpec::RecognitionTransactionPolicy ();

subtest 'missing captured units cannot borrow canonical authorization' => sub {
 my @events = (
  {kind => 'RECOGNITION_CHECKPOINT', args => {token => 'tx'}},
  {kind => 'RECOGNIZE_ONCE', args => {token => 'tx', callee => 'Child'}},
  {kind => 'RECOGNITION_ROLLBACK', args => {token => 'tx'}},
 );
 my $rows = [
  ['Top', {meta => {action_rewriter => {canonical_action_ir_events => \@events}}}],
  ['Child', {meta => {action_rewriter => {canonical_action_ir_events => [{kind => 'RETURN'}]}}}],
 ];
 my $error = LinkedSpec::RecognitionTransactionPolicy::validate_rule_rows($rows, {sources => {}});
 is($error->{code}, 'recognition_unknown_effect', 'declared source capture fails closed when absent');
 is($error->{effect}, 'unknown_or_raw', 'missing child source remains unknown');
};

subtest 'helper assignments remain the closed neutral contract' => sub {
 open my $fh, '<', "$Bin/../capability_conformance/recognition_transaction_contract.json" or die $!;
 my $contract = do { local $/; JSON::PP->new->decode(<$fh>) };
 my $count = 0;
 for my $effect (sort keys %{$contract->{canonical_call_effect_rows}}) {
  for my $name (@{$contract->{canonical_call_effect_rows}{$effect}}) {
   is(LinkedSpec::RecognitionEffects::helper_effect($name), $effect, $name);
   ++$count;
  }
 }
 is($count, 250, 'all current ordinary calls have authored assignments');
 is(LinkedSpec::RecognitionEffects::helper_effect('future_helper'), 'unknown_or_raw', 'new names fail closed');
};

sub program {
 my ($body, %options) = @_;
 my $invoke = $options{ordinary}
  ? 'return(call(Child))'
  : 'tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); payload=recognition_commit(tx); return(payload)';
 return ($options{prefix} // '')."Top:: I { seen=0; items=[7]; $invoke }\n"
  ."Child:AND\n I { $body }\n /x/\n";
}

sub compile_source {
 my ($source, %options) = @_;
 my %context;
 my $value = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context, %options);
 return ($value, $context{last_error} // {});
}

my $function = "fn ident(value) { return(value) }\n";
my @negative = (
 ['function return', 'return(ident(7))', 'dynamic_callable'],
 ['array operand', 'return([ident(7)])', 'dynamic_callable'],
 ['hash operand', 'return({"key":ident(7)})', 'dynamic_callable'],
 ['index operand', 'return(items[ident(0)])', 'dynamic_callable'],
 ['immediate block', 'return({ ident(7) })', 'dynamic_callable'],
 ['inline control', 'return(if(true,ident(7),0))', 'dynamic_callable'],
 ['attached condition', 'if(ident(true)) { return(7) } else { return(0) }', 'dynamic_callable'],
 ['fluent operand', 'return(items.join_values(ident(",")))', 'dynamic_callable'],
 ['contextual callback', 'return(with(1) { return(value) })', 'dynamic_callable'],
 ['receiver callback', 'return("x".with() { return(value) })', 'dynamic_callable'],
 ['nested write', 'return([set(seen,1)])', 'binding_write'],
 ['void transform', 'trim_each(items); return(7)', 'aggregate_write'],
 ['scalar substitution', 'substr(text,/a/,"x","g"); return(7)', 'binding_write'],
);
for my $case (@negative) {
 my ($name, $body, $effect) = @$case;
 subtest $name => sub {
  my ($parser, $error) = compile_source(program($body, prefix => $function));
  ok(!defined($parser), 'Get rejects before execution');
  is($error->{code}, 'recognition_effect_forbidden', 'portable effect diagnostic');
  is($error->{effect}, $effect, 'actual evaluated operand is classified');
 };
}

for my $case (
 ['pure value', 'return([trim_each([" A "]),7])', [["A"],7]],
 ['final value block', 'return({ trim_each([" A "]) })', ["A"]],
 ['inert literal', 'return(is_defined({|| return(missing_helper()) }))', 1],
 ['inert observation', 'return(is_defined({|| obs=observe_recognition(call(Missing)) }))', 1],
) {
 my ($name, $body, $expected) = @$case;
 subtest $name => sub {
  my ($parser, $error) = compile_source(program($body));
  is(ref($parser), 'CODE', 'pure/inert source compiles') or diag explain $error;
  return unless ref($parser) eq 'CODE';
  my $input = 'x';
  is_deeply($parser->(\$input), $expected, 'ordinary value behavior preserved');
 };
}

subtest 'ordinary registered function still runs' => sub {
 my ($parser, $error) = compile_source(program('return(ident(7))', prefix => $function, ordinary => 1));
 is(ref($parser), 'CODE', 'ordinary function compiles') or diag explain $error;
 return unless ref($parser) eq 'CODE';
 my $input = 'x';
 is($parser->(\$input), 7, 'ordinary function value preserved');
};

subtest 'fresh standalone emitted pure and ordinary callable controls' => sub {
 for my $case (
  [program('return([trim_each([" A "]),7])'), [["A"],7]],
  [program('return(ident(7))', prefix => $function, ordinary => 1), 7],
 ) {
  my ($source, $expected) = @$case;
  my $emitted = LinkedSpec::emit_generated_source(\$source, source_identity => 'recognition/nested-effects.spec');
  ok(defined($emitted) && length($emitted), 'current source emits');
  next unless defined($emitted) && length($emitted);
  my ($stdin, $stdout); my $stderr = gensym;
  my $pid = IPC::Open3::open3($stdin, $stdout, $stderr, $^X, '-I'.$Bin.'/../perl', '-');
  print {$stdin} "package FreshRecognitionEffects;\n", $emitted, "\n", <<'RUN';
package main;
use JSON::PP ();
my $input = 'x';
print JSON::PP->new->allow_nonref->encode(FreshRecognitionEffects::Execute(\$input));
RUN
  close $stdin or die $!;
  my $out = do { local $/; <$stdout> };
  my $err = do { local $/; <$stderr> };
  waitpid($pid, 0);
  is($?, 0, 'independent emitted process exits cleanly') or diag($err);
  is($err, '', 'independent emitted process has no diagnostics');
  my $decoded = eval { JSON::PP->new->allow_nonref->decode($out) };
  is($@, '', 'emitted output is valid JSON');
  is_deeply($decoded, $expected, 'emitted value matches authored expectation');
 }
};

done_testing;
