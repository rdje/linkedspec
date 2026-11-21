#!/usr/bin/env perl
use strict;
use warnings;
use FindBin qw($Bin);
use lib "$Bin/../perl";
use Test::More;
use IPC::Open3 ();
use JSON::PP ();
use Symbol qw(gensym);
use LinkedSpec ();
use LinkedSpec::RecognitionEffects ();
use LinkedSpec::RecognitionOwnerEffects ();

my $checkpoint = 'tx=recognition_checkpoint();';
my $attempt = 'matched=recognize_once(tx,call(Child));';
my $rollback = 'recognition_rollback(tx);';
my $function = "fn ident(value) { return(value) }\n";

sub program {
 my ($body, %options) = @_;
 my $owner = $options{owner} // "Top:: I { seen=0; items=[7]; text=\"aba\"; $body }\n";
 return ($options{prefix} // '').$owner
  ."Child:AND\n I { return(7) }\n /x/\n"
  .($options{extras} // '');
}

sub compile_source {
 my ($source) = @_;
 my %context;
 my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context);
 return ($parser, $context{last_error} // {});
}

my @negative = (
 ['write before attempt', "$checkpoint set(seen,1); $attempt $rollback return(seen)", 'binding_write'],
 ['write after attempt', "$checkpoint $attempt set(seen,1); $rollback return(seen)", 'binding_write'],
 ['assignment', "$checkpoint $attempt seen=1; $rollback return(seen)", 'binding_write'],
 ['aggregate mutation', "$checkpoint $attempt push_back(items,1); $rollback return(seen)", 'aggregate_write'],
 ['void transform', "$checkpoint $attempt trim_each(items); $rollback return(seen)", 'aggregate_write'],
 ['scalar substitution', "$checkpoint $attempt substr(text,/a/,\"x\",\"g\"); $rollback return(seen)", 'binding_write'],
 ['output', "$checkpoint $attempt print(\"NEVER\"); $rollback return(seen)", 'output'],
 ['function', "$checkpoint $attempt ident(7); $rollback return(seen)", 'dynamic_callable'],
 ['attached branch', "$checkpoint if(false) { set(seen,1) } else { length(input_text()) }; $attempt $rollback return(seen)", 'binding_write'],
 ['marker branch', "$checkpoint if(false); set(seen,1); else(); length(input_text()); endif(); $attempt $rollback return(seen)", 'binding_write'],
 ['unbounded control', "$checkpoint while(false) { length(input_text()) }; $attempt $rollback return(seen)", 'exit_or_unbounded_control'],
 ['ordinary transitive call', "$checkpoint $attempt call(Writer); $rollback return(seen)", 'binding_write', {extras => "Writer: I { set(seen,1); return(7) }\n"}],
 ['two initial chunks', '', 'binding_write', {owner => "Top:: I { seen=0; $checkpoint $attempt } I { set(seen,1); $rollback return(seen) }\n"}],
 ['pending assignment', "seen={ $checkpoint $attempt 7 }; $rollback return(seen)", 'binding_write'],
 ['switch common statement', "$checkpoint $attempt switch(1) { case(1) { length(input_text()) } default { length(input_text()) }; set(seen,1) }; $rollback return(seen)", 'binding_write'],
);
for my $case (@negative) {
 my ($name, $body, $effect, $options) = @$case;
 subtest $name => sub {
  my ($parser, $error) = compile_source(program($body, prefix => $function, %{$options || {}}));
  ok(!defined($parser), 'Get rejects before forbidden work');
  is($error->{code}, 'recognition_effect_forbidden', 'effect diagnostic retained');
  is($error->{effect}, $effect, 'owner effect is classified');
  is($error->{origin}, 'Top:recognize_once', 'owner interval is attributed');
  is($error->{rule}, $name eq 'ordinary transitive call' ? 'Writer' : 'Top', 'effect source is attributed');
 };
}

my @positive = (
 ['ordinary writes around interval', "set(seen,5); $checkpoint $attempt $rollback set(seen,7); return(seen)", 7],
 ['safe work while active', "cb={|| print(\"NEVER\") }; $checkpoint length(input_text()); mark_here(origin); if(is_defined(cb)) { length(input_text()) }; $attempt $rollback return(seen)", 0],
 ['attached terminals', "$checkpoint $attempt if(matched) { $rollback set(seen,7) } else { $rollback set(seen,8) }; return(seen)", 7],
 ['marker terminals', "$checkpoint $attempt if(matched); $rollback else(); $rollback endif(); set(seen,7); return(seen)", 7],
 ['function after terminal', "$checkpoint $attempt $rollback seen=ident(7); return(seen)", 7],
 ['terminal in next initial chunk', '', 7, {owner => "Top:: I { seen=0; $checkpoint $attempt } I { $rollback set(seen,7); return(seen) }\n"}],
 ['attached switch terminals', "$checkpoint $attempt switch(1) { case(1) { $rollback set(seen,7) } default { $rollback set(seen,8) } }; return(seen)", 7],
 ['marker switch terminals', "$checkpoint $attempt switch(1); case(1); $rollback endcase(); default(); $rollback endcase(); endswitch(); set(seen,7); return(seen)", 7],
 ['switch common terminal', "$checkpoint $attempt switch(1) { case(1) { length(input_text()) } default { length(input_text()) }; $rollback set(seen,7) }; return(seen)", 7],
);
for my $case (@positive) {
 my ($name, $body, $expected, $options) = @$case;
 subtest $name => sub {
  my ($parser, $error) = compile_source(program($body, prefix => $function, %{$options || {}}));
  is(ref($parser), 'CODE', 'safe owner path compiles') or diag explain $error;
  is_deeply($error, {}, 'no latent handler-compilation failure');
  return unless ref($parser) eq 'CODE';
  my $input = 'x';
  is($parser->(\$input), $expected, 'ordinary/post-terminal behavior preserved');
 };
}

subtest 'malformed intrinsic signatures never gain typed authority' => sub {
 for my $case (
  ['checkpoint arguments', 'tx=recognition_checkpoint(1);', $attempt, $rollback, 'rule_handler_compile'],
  ['rollback arguments', $checkpoint, $attempt, 'recognition_rollback(tx,1);', 'recognition_terminal_required'],
  ['commit arguments', $checkpoint, $attempt, 'result=recognition_commit(tx,1);', 'rule_handler_compile'],
  ['all malformed', 'tx=recognition_checkpoint(1);', 'matched=recognize_once(tx,call(Child),1);', 'recognition_rollback(tx,1);', 'rule_handler_compile'],
  ['unbound results', 'recognition_checkpoint();', 'recognize_once(tx,call(Child));', 'recognition_commit(tx);', 'recognition_unknown_effect'],
 ) {
  my ($name, @parts) = @$case;
  my $code = pop @parts;
  my ($parser, $error) = compile_source(program(join(' ', @parts).' return(0)'));
  ok(!defined($parser), "$name rejects before execution");
  if ($code eq 'rule_handler_compile') {
   # Repair4.4 rejects this invalid generated Perl before policy admission.
   # The committed825588e module control has the same early failure.
   is($error->{type}, 'compiler_pipeline', "$name is a compilation failure");
   is($error->{stage}, $code, "$name retains the earlier compile owner");
   like($error->{detail}, qr/Can't modify constant item in scalar assignment/,
    "$name retains the original malformed-assignment detail");
  } else {
   is($error->{stage}, 'recognition_transaction_policy', "$name is rejected by policy");
   is($error->{code}, $code, "$name retains shape rejection");
  }
 }
};

subtest 'private operand and exit-state boundaries' => sub {
 my $check = sub {
  my ($effects) = @_;
  for my $effect (qw(binding_write aggregate_write output dynamic_callable exit_or_unbounded_control unknown_or_raw)) {
   return {code => 'recognition_effect_forbidden', effect => $effect} if $effects->{base}{$effect};
  }
  return undef;
 };
 for my $case (
  ['pending value', "seen={ $checkpoint $attempt 7 }; $rollback", 'binding_write'],
  ['completed value', "seen={ $checkpoint $attempt $rollback 7 }", undef],
  ['lazy terminal', "seen={ $checkpoint $attempt coalesce(1,{ $rollback 7 }) }", 'binding_write'],
  ['early local return', "seen={ $checkpoint $attempt if(true) { return(7) }; $rollback 8 }", 'binding_write'],
  ['inert construction', "$checkpoint is_defined({|| print(\"NEVER\") }); $attempt $rollback", undef],
  ['inline if active exit', "seen=if(true,{ $checkpoint $attempt 7 },{0})", 'binding_write'],
  ['inline if completed', "seen=if(true,{ $checkpoint $attempt $rollback 7 },{0})", undef],
  ['inline switch active exit', "seen=switch(1,case(1,{ $checkpoint $attempt 7 }),default(0))", 'binding_write'],
  ['inline switch completed', "seen=switch(1,case(1,{ $checkpoint $attempt $rollback 7 }),default(0))", undef],
 ) {
  my ($name, $source, $effect) = @$case;
  my $typed = LinkedSpec::RecognitionEffects::source_effects([{kind => 'icode', source => $source}], {});
  my $error = LinkedSpec::RecognitionOwnerEffects::validate_initial($typed->{blocks}, {}, 'Top', $check);
  is(ref($error) eq 'HASH' ? $error->{effect} : undef, $effect, $name);
 }
};

subtest 'fresh emitted owner paths and rejected emission' => sub {
 for my $case ($positive[0], $positive[2]) {
  my ($name, $body, $expected) = @$case;
  my $source = program($body, prefix => $function);
  my $emitted = LinkedSpec::emit_generated_source(\$source, source_identity => 'recognition/owner.spec');
  ok(defined($emitted) && length($emitted), "$name emits current source");
  my ($stdin, $stdout);my $stderr = gensym;
  my $pid = IPC::Open3::open3($stdin, $stdout, $stderr, $^X, '-I'.$Bin.'/../perl', '-');
  print {$stdin} "package FreshOwner;\n", $emitted, "\n", <<'RUN';
package main;
use JSON::PP ();
my $input='x';
print JSON::PP->new->allow_nonref->encode(FreshOwner::Execute(\$input));
RUN
  close $stdin or die $!;
  my $out = do {local $/; <$stdout>}; my $err = do {local $/; <$stderr>};
  waitpid($pid,0);
  is($?,0,'fresh process exits cleanly') or diag $err;
  is($err,'','fresh process has no diagnostics');
  my $decoded=eval {JSON::PP->new->allow_nonref->decode($out)};
  is($@,'','fresh process returns JSON');
  is($decoded,$expected,'post-terminal value survives emission');
 }
 my $source=program("$checkpoint $attempt set(seen,1); $rollback return(seen)");
 my $emitted; my $ok=eval {$emitted=LinkedSpec::emit_generated_source(\$source, source_identity => 'recognition/rejected-owner.spec');1};
 my $error=$@;
 ok(!$ok && !defined($emitted),'forbidden owner emits no source');
 is(ref($error),'HASH','emission preserves structured rejection');
 is($error->{code},'generated_source_emit_failed','emission preserves its public error wrapper');
 is($error->{stage},'emit_source','emission stage is attributed');
 is($error->{source_identity},'recognition/rejected-owner.spec','emission source is attributed');
 like($error->{detail},qr/recognition_effect_forbidden/,'emission retains the effect cause');
};

done_testing;
