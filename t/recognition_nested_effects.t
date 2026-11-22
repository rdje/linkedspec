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

subtest 'exclusive dispatch declarations keep their dedicated effect' => sub {
 for my $declaration (
  ['parse_job', 'parse_job(entry_text(), hash("node_kind", "expression", '
   .'"payload_kind", "embedded_expression", "spec", "expr-v1", '
   .'"result_policy", "replace_marker", "on_error", "fail"))', 'STAGED_PARSE_JOB_MARKER'],
  ['dispatch_span', 'dispatch_span("expr-v1", "Expr", span)', 'PROGRESSIVE_DISPATCH_SPAN'],
 ) {
  my ($helper, $call, $node) = @$declaration;
  my $spaced_call = $call;
  $spaced_call =~ s/\A\Q$helper\E/$helper /;
  for my $body ("marker = $call; return(marker)", "marker\t=\t$spaced_call; return(marker)") {
   my ($descriptor) = compile_source(program($body, ordinary => 1), return_descriptor => 1);
   ok(defined($descriptor), "$helper compiles outside recognition");
   my $nodes = $descriptor->{spec}{Child}{meta}{action_rewriter}{canonical_action_ir_nodes} || [];
   is(scalar(grep { $_ eq $node } @$nodes), 1, "$helper has one dedicated node");
   is(scalar(grep { $_ eq 'ASSIGN' } @$nodes), 0, "$helper has no generic ASSIGN");
  }
  for my $case (
   ['exact marker', "marker = $call; return(marker)", 0],
   ['spaced marker', "marker\t=\t$spaced_call; return(marker)", 0],
   ['ordinary write before marker', "seen = 1; marker = $call; return(marker)", 1],
   ['ordinary write after marker', "marker = $call; seen = 1; return(marker)", 1],
  ) {
   my ($name, $body, $binding) = @$case;
   $name = "$helper $name";
   my $effects = LinkedSpec::RecognitionEffects::source_effects([
    {kind => 'icode', source => $body},
   ]);
   ok($effects->{base}{parser_registry_or_staged_dispatch}, "$name retains the staged effect");
   is($effects->{base}{binding_write} ? 1 : 0, $binding, "$name counts only ordinary writes");
   my ($parser, $error) = compile_source(program($body));
   ok(!defined($parser), "$name rejects before execution");
   is($error->{code}, 'recognition_effect_forbidden', "$name keeps the portable code");
   is($error->{effect}, $binding ? 'binding_write' : 'parser_registry_or_staged_dispatch',
    "$name keeps dedicated effects and ordered ordinary-write precedence");
  }
  for my $body ("items[0] = $call", "marker = copy($call)") {
   my $effects = LinkedSpec::RecognitionEffects::source_effects([
    {kind => 'icode', source => $body},
   ]);
   ok($effects->{base}{binding_write}, "$helper non-annotation assignment keeps its binding effect");
  }
 }
};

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
