#!/usr/bin/env perl
use strict;
use warnings;
use FindBin qw($Bin);
use lib "$Bin/../perl";
use Test::More;
use LinkedSpec ();
use JSON::PP ();
use File::Path qw(make_path);
use File::Temp qw(tempdir);
use IPC::Open3 ();
use IO::Select ();
use Symbol qw(gensym);

my $take = 'payload=recognition_commit(tx); return(array(1,payload,cursor_pos()))';
my $miss = 'recognition_rollback(tx); return(array(0,undef,cursor_pos()))';
my $attempt = 'recognize_once(tx,call(Child))';
my $attached = "if($attempt) { $take } else { $miss }";
my @positive = (
 ['attached condition', $attached],
 ['bound attached control', "matched=$attempt; if(matched) { $take } else { $miss }"],
 ['marker condition', "if($attempt); $take; else(); $miss; endif()"],
 ['bound marker control', "matched=$attempt; if(matched); $take; else(); $miss; endif()"],
 ['negated condition', "if(not($attempt)) { $miss } else { $take }"],
 ['composed condition', "if(and($attempt,true)) { $take } else { $miss }"],
 ['switch selector', "switch($attempt) { case(1) { $take } default { $miss } }"],
 # Existing runtime39 owns boolean payload kind; direct bound commit yields scalar0.
 ['falsey boolean payload uses current Perl projection', $attached, 'false', 0],
 ['empty payload', $attached, '""', ''],
 ['undefined payload', $attached, 'undef', undef],
 ['nested transaction statements', "if(true) { tx=recognition_checkpoint(); $attached } else { return(array(0,undef,0)) }", '0', 0, 1],
);
for my $case (@positive) {
 push @$case, '0', 0 if @$case == 2;
 push @$case, 0 if @$case == 4;
}

sub source_for {
 my ($body,$payload,$nested)=@_;
 $payload='0' unless defined $payload;
 my $open=$nested?'':'tx=recognition_checkpoint();';
 return "Top:: I { $open $body }\nChild:AND\n I { return($payload) }\n /p/\n";
}

subtest 'scanner callbacks own nested discovery' => sub {
 require LinkedSpec::ActionIR::ScannerCore;
 my $source="if($attempt) { recognition_rollback(tx) }";
 my $deps={
  split_action_ir_statements=>sub{return []},
  trim_action_ir_value=>sub{my $v=$_[0];$v=~s/\A\s+|\s+\z//g;return $v},
  parse_method_function_expr=>sub{die 'unexpected method parser'},
  normalize_method_args_with_optional_scope=>sub{die 'unexpected normalizer'},
  build_array_pipeline_plan_from_expr=>sub{die 'unexpected array planner'},
 };
 my $events=LinkedSpec::ActionIR::ScannerCore::scan_contract_ir_events({id=>'recognize_once'},$source,$deps);
 is_deeply($events,[],'empty selected split suppresses nested discovery');
 $deps->{split_action_ir_statements}=sub{return ['if(recognize_once(tx,call(Other))) { recognition_rollback(tx) }']};
 $events=LinkedSpec::ActionIR::ScannerCore::scan_contract_ir_events({id=>'recognize_once'},$source,$deps);
 is(scalar(@$events),1,'selected statement supplies one nested operation');
 is($events->[0]{args}{callee},'Other','actual callback text owns the callee');
 my @origins;
 {
  local $LinkedSpec::ActionIR::ScannerCore::_source_event_recorder=sub{push @origins,$_[0]};
  $events=LinkedSpec::ActionIR::ScannerCore::scan_contract_ir_events({id=>'recognize_once'},$source,$deps);
  is_deeply(\@origins,[],'changed callback text has no original source authority');
  require LinkedSpec::ActionIR::StatementSplit::Core;
  $deps->{split_action_ir_statements}=sub{
   return LinkedSpec::ActionIR::StatementSplit::Core::split_action_ir_statements($_[0],$deps->{trim_action_ir_value});
  };
  $events=LinkedSpec::ActionIR::ScannerCore::scan_contract_ir_events({id=>'recognize_once'},$source,$deps);
  is(scalar(@origins),1,'unchanged selected source records one nested origin');
  my $origin=$origins[0];
  is($origin ? substr($source,$origin->{source_span}{start},$origin->{source_span}{end}-$origin->{source_span}{start}) : undef,
   $attempt,'origin selects the exact unevaluated intrinsic');
 }
 $deps->{split_action_ir_statements}=sub{return ['cb={|| matched=recognize_once(tx,call(Missing)) }']};
 $events=LinkedSpec::ActionIR::ScannerCore::scan_contract_ir_events({id=>'recognize_once'},$source,$deps);
 is_deeply($events,[],'callable literal bodies remain inert scanner data');
 require LinkedSpec::RecognitionEffects;
 for my $arg ({kind=>'variable',name=>'Child'}, {kind=>'variable',name=>'Child',source=>'Other'}) {
  my $effects=LinkedSpec::RecognitionEffects::direct_effects({kind=>'call',name=>'call',args=>[$arg]});
  is_deeply($effects->{calls},{Child=>1},'typed variable identity remains authoritative without matching source text');
 }
};

for my $case (@positive) {
 subtest $case->[0] => sub {
  my $source=source_for(@$case[1,2,4]);
  my %ctx;
  my $parser=LinkedSpec::Get(\$source,runtime_ctx_ref=>\%ctx,trace_level=>-1);
  is(ref($parser),'CODE','valid form admits a parser') or diag explain $ctx{last_error};
  is_deeply($ctx{last_error}//{},{},'no hidden admission failure');
  return unless ref($parser) eq 'CODE';
  if ($case->[0] eq 'attached condition') {
   my $descriptor=LinkedSpec::Get(\$source,return_descriptor=>1,trace_level=>-1);
   is(ref($descriptor),'HASH','canonical form also admits a descriptor');
   if (ref($descriptor) eq 'HASH') {
    my $events=$descriptor->{spec}{Top}{meta}{action_rewriter}{canonical_action_ir_events};
    my @operations=sort map {$_->{kind}} grep {($_->{kind}//'') =~ /^RECOGN(?:ITION_|IZE_ONCE)/} @{$events||[]};
    is_deeply(\@operations,[sort qw(RECOGNITION_CHECKPOINT RECOGNIZE_ONCE RECOGNITION_COMMIT RECOGNITION_ROLLBACK)],
     'conditional form retains all four dedicated operations');
   }
  }
  my $payload=$case->[3];
  for (1..2) {
   for my $text ('p','x') {
    my $value=eval{$parser->(\$text)};
    is($@,'','invocation has no exception');
    is_deeply($ctx{last_error}//{},{},'no deferred transaction error');
    is_deeply($value,$text eq 'p'?[1,$payload,1]:[0,undef,0],
     'match channel, staged payload and cursor agree on reuse');
   }
  }
 };
}

subtest 'conditional static callee identity' => sub {
 for my $label ("\x{03a9}","T\x{00f6}p","To\x{0308}p") {
  utf8::upgrade($label);
  my $source=source_for($attached);
  $source =~ s/Child/$label/g;
  utf8::upgrade($source);
  my %ctx;
  my $descriptor=LinkedSpec::Get(\$source,return_descriptor=>1,runtime_ctx_ref=>\%ctx,trace_level=>-1);
  is(ref($descriptor),'HASH','declared Unicode callee is accepted') or diag explain $ctx{last_error};
  next unless ref($descriptor) eq 'HASH';
  my ($event)=grep{($_->{kind}//'') eq 'RECOGNIZE_ONCE'}
   @{$descriptor->{spec}{Top}{meta}{action_rewriter}{canonical_action_ir_events}};
  is($event->{args}{callee},$label,'dedicated operation preserves exact label identity');
  ok(!exists($event->{args}{matched}),'a direct condition invents no result binding');
  my $parser=LinkedSpec::Get(\$source,runtime_ctx_ref=>\%ctx,trace_level=>-1);
  is(ref($parser),'CODE','Unicode form produces a normal parser');
  next unless ref($parser) eq 'CODE';
  my $input='p';
  is_deeply($parser->(\$input),[1,0,1],'Unicode target executes within the same transaction');
  is_deeply($ctx{last_error}//{},{},'Unicode invocation has no diagnostic');
 }
};

my @negative=(
 ['extra argument',"if(recognize_once(tx,call(Child),1)) { $take } else { $miss }",'recognition_unknown_effect'],
 ['dynamic operand',"if(recognize_once(tx,Child)) { $take } else { $miss }",'recognition_static_rule_required'],
 ['wrong token',"if(recognize_once(other,call(Child))) { $take } else { $miss }",'recognition_token_escape'],
 ['repeated attempt',"matched=$attempt; $attached",'recognition_attempt_count'],
 ['missing terminal',"if($attempt) { $take }",'recognition_terminal_required'],
 ['token escape',"matched=$attempt; recognition_rollback(tx); return([tx])",'recognition_token_escape'],
 ['unbounded owner',"while($attempt) { $take }; $miss",'recognition_effect_forbidden'],
);
for my $case (@negative) {
 subtest $case->[0] => sub {
  my $source=source_for($case->[1]);
  for my $descriptor(0,1) {
   my %ctx;
   my $result=eval{LinkedSpec::Get(\$source,return_descriptor=>$descriptor,
    runtime_ctx_ref=>\%ctx,trace_level=>-1)};
   is($@,'','Get rejects without throwing');
   ok(!defined($result),'invalid transaction is not admitted');
   is($ctx{last_error}{stage},'recognition_transaction_policy','policy rejects before child entry');
   is($ctx{last_error}{code},$case->[2],'diagnostic identifies the actual invalid operation');
  }
 };
}

sub run_child {
 my ($program,@command)=@_;
 my ($stdin,$stdout);my $stderr=gensym;
 my $pid=IPC::Open3::open3($stdin,$stdout,$stderr,@command);
 print {$stdin} $program if defined $program;
 close $stdin or die $!;
 my ($out_fd,$err_fd)=(fileno($stdout),fileno($stderr));
 my %output=($out_fd=>'', $err_fd=>'');
 my $select=IO::Select->new($stdout,$stderr);
 while($select->count) {
  for my $stream($select->can_read) {
   my $read=sysread($stream,my $chunk,65536);die $! unless defined $read;
   if($read){$output{fileno($stream)}.=$chunk}
   else{$select->remove($stream);close $stream}
  }
 }
 waitpid($pid,0);
 return ($?,$output{$out_fd},$output{$err_fd});
}

subtest 'fresh emitted condition and nested statements' => sub {
 for my $index(0,10) {
  my $case=$positive[$index];my $source=source_for(@$case[1,2,4]);
  my $emitted=eval{LinkedSpec::emit_generated_source(\$source,trace_level=>-1,
   source_identity=>'conditional-recognition.spec')};
  is($@,'','valid form emits') or diag explain $@;
  ok(defined($emitted)&&length($emitted),'module is available');
  next unless defined($emitted)&&length($emitted);
  my $program="package FreshConditional;\n".$emitted.<<'PERL';
package main;
use JSON::PP ();
FreshConditional::ValidateGeneratedPlan();
my @values;
for(1..2){for my $input('p','x'){push @values,FreshConditional::Execute(\$input)}}
print JSON::PP->new->canonical->encode(\@values);
PERL
  my($status,$out,$err)=run_child($program,$^X,'-I'.$Bin.'/../perl','-');
  is($status,0,'independent process succeeds') or diag $err;
  is($err,'','fresh execution has no diagnostics');
  my $values=eval{JSON::PP->new->decode($out)};
  is($@,'','fresh results are JSON');
  is_deeply($values,[[1,0,1],[0,undef,0],[1,0,1],[0,undef,0]],'fresh module preserves all channels on reuse');
 }
};

subtest 'normal file CLI accepts canonical form and rejects invalid shape' => sub {
 my $scratch="$Bin/../.linkedspec-data/scratch";make_path($scratch);
 my $fixtures=tempdir('conditional-recognition-XXXXXX',DIR=>$scratch,CLEANUP=>1);
 for my $invalid(0,1) {
  my $source=source_for($invalid?$negative[0][1]:$attached);
  my $path="$fixtures/$invalid.spec";
  open my $fh,'>:raw',$path or die $!;print {$fh}$source;close $fh or die $!;
  my($status,$out,$err)=run_child(undef,$^X,"$Bin/../bin/linkedspec",'--spec-file',$path,'--input','p');
  is($status,$invalid?256:0,'CLI reports admission status');
  is($out,$invalid?'':"[1,0,1]\n",'CLI preserves the payload and publishes nothing on rejection');
  is($err,$invalid?"linkedspec: parser compilation failed\n":'','existing CLI diagnostic protocol');
 }
};
done_testing;
