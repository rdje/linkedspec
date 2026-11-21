#!/usr/bin/env perl
# Authored characterization, not an admission oracle. Run from the root:
# bash tools/project_data_run.sh env PERL5LIB= perl -Iperl tools/probe_perl_recognition_entry.pl
use strict;
use warnings;
use FindBin qw($Bin);
use lib "$Bin/../perl";
use LinkedSpec ();
use JSON::PP ();

my @cases=(
 {name=>'initial_zero',child=>"Child:AND\n I { return(0) }\n /p/\n",inputs=>['p','x']},
 {name=>'initial_null',child=>"Child:AND\n I { return(undef) }\n /p/\n",inputs=>['p','x']},
 {name=>'entry_and_different_body',child=>"Child:AND\n /c/ -> Payload { return(0) }\nPayload:AND\n /d/\n",inputs=>['cd','d']},
 {name=>'passive_zero_width',child=>"Child:AND\n /(?=c)/\n",inputs=>['c','x']},
 {name=>'self_slot_null',child=>"Child:AND\n /p/ -> Child[0] { return(undef) }\n",inputs=>['p','pp']},
 {name=>'caller_entry_payload',child=>"Child:AND\n I { return(entry_text()) }\n /p/\n",selected=>1,inputs=>['hp','hx']},
);
my $errors=0;
my $json=JSON::PP->new->canonical;
for my $case(@cases) {
 for my $mode('ordinary','transaction') {
  my $body=$mode eq 'ordinary' ? 'return(array(call(Child),cursor_pos()))'
   : 'tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); payload=recognition_commit(tx); return(array(matched,payload,cursor_pos()))';
  my $top=$case->{selected} ? "Top::AND\n /h/ -> Top[0] { $body }\n" : "Top:: I { $body }\n";
  my $source=$top.$case->{child};
  my %ctx;
  my $parser=LinkedSpec::Get(\$source,runtime_ctx_ref=>\%ctx,trace_level=>-1);
  unless(ref($parser) eq 'CODE') {
   print $json->encode({case=>$case->{name},mode=>$mode,compile_error=>$ctx{last_error}}),"\n";
   ++$errors; next;
  }
  for my $input(@{$case->{inputs}}) {
   my($value,$error);my $text=$input;
   my $ok=eval{$value=$parser->(\$text);1};
   $error="$@" unless $ok;
   ++$errors if !$ok || $ctx{last_error};
   print $json->encode({case=>$case->{name},mode=>$mode,input=>$input,value=>$value,
    cursor=>pos($text),error=>$error,context_error=>$ctx{last_error}}),"\n";
  }
 }
}
# Invalid programs are a separate diagnostic observation, never acceptance proof.
for my $invalid(
 ['target','value=observe_recognition(observation["nested"],call(Child));return(value)'],
 ['operand','value=observe_recognition(observation,dynamic_child);return(value)'],
 ['arity','value=observe_recognition();return(value)'],
) {
 my $source="Top:: I { $invalid->[1] }\nChild:AND\n /x/\n";
 my %ctx;
 my $parser=LinkedSpec::Get(\$source,runtime_ctx_ref=>\%ctx,trace_level=>-1);
 my $error=$ctx{last_error} || {};
 print $json->encode({case=>'invalid_observation_'.$invalid->[0],compiled=>ref($parser) eq 'CODE'?1:0,
  error=>{map {$_=>$error->{$_}} qw(stage code rule rule_role source_id binding_name operand_kind)}}),"\n";
 ++$errors if ref($parser) eq 'CODE';
}
exit($errors?1:0);
