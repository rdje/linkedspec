#!/usr/bin/env perl
use strict;
use warnings;
use FindBin qw($Bin);
use lib "$Bin/../perl";
use Test::More;
use File::Path qw(make_path);
use File::Temp qw(tempdir);
use IPC::Open3 ();
use IO::Select ();
use JSON::PP ();
use Symbol qw(gensym);
use LinkedSpec ();

my $literal = '{|| print("NEVER") }';
my @positive;
for my $predicate (qw(is_defined is_undefined is_empty is_nonempty)) {
 push @positive, ["dropped $predicate", "$predicate($literal); return(7)", 7];
}
push @positive,
 ['attached if', "if(is_defined($literal)) { return(7) } else { return(0) }", 7],
 ['attached else', "if(is_undefined($literal)) { return(0) } else { return(7) }", 7],
 ['marker if', "if(is_defined($literal)); return(7); else(); return(0); endif()", 7],
 ['logical condition', "if(and(is_defined($literal),not(is_undefined($literal)))) { return(7) } else { return(0) }", 7],
 ['switch selector', "switch(is_defined($literal)) { case(1) { return(7) } default { return(0) } }", 7],
 ['while condition', "while(is_undefined($literal)) { return(99) }; return(7)", 7],
 ['returned predicate', "return(is_defined($literal))", 1],
 ['bound predicate', "cb=$literal; if(is_defined(cb)) { return(7) }", 7],
 ['primitive definedness', 'a=0; b=0; c=0; if(is_defined(true)) { a=1 }; if(is_defined(false)) { b=1 }; if(is_undefined(undef)) { c=1 }; return(array(a,b,c))', [1,1,1]],
 ['active readonly predicates', "tx=recognition_checkpoint(); is_defined($literal); is_undefined($literal); is_empty($literal); is_nonempty($literal); if(is_defined($literal)) { length(input_text()) }; matched=recognize_once(tx,call(Probe)); recognition_rollback(tx); return(7)", 7],
 ['once-only evaluated operands', "touches=0; is_defined({ touches=add(touches,1); $literal }); if(is_defined({ touches=add(touches,1); $literal })) { return(touches) }", 2];

sub source_for {
 return "Top:: I { $_[0] }\nProbe:AND\n I { return(7) }\n /p/\n";
}

for my $case (@positive) {
 subtest $case->[0] => sub {
  my $source = source_for($case->[1]);
  my %ctx;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%ctx, trace_level => -1);
  is(ref($parser), 'CODE', 'valid predicate source compiles') or diag explain $ctx{last_error};
  is_deeply($ctx{last_error} // {}, {}, 'admission has no hidden failure');
  return unless ref($parser) eq 'CODE';
  my $output = '';
  open my $capture, '>', \$output or die $!;
  for (1..2) {
   my $input = 'p';
   my ($value, $error);
   { local *STDOUT = $capture; $value = eval { $parser->(\$input) }; $error=$@ }
   is($error, '', 'invocation has no exception');
   is_deeply($ctx{last_error} // {}, {}, 'no deferred handler failure') or diag explain $ctx{last_error};
   is_deeply($value, $case->[2], 'predicate preserves its result on reuse');
  }
  is($output, '', 'literal body remains inert');
 };
}

my @invalid = (
 ['invalid entry', 'Top:: I { my $broken = ; return(7) }', 'Top'],
 ['invalid unused child', "Top:: I { return(7) }\nBroken: I { my \$broken = ; }", 'Broken'],
);
for my $case (@invalid) {
 subtest $case->[0] => sub {
  for my $descriptor (0,1) {
   my %ctx;
   my $result = eval { LinkedSpec::Get(\$case->[1], return_descriptor => $descriptor,
    runtime_ctx_ref => \%ctx, trace_level => -1) };
   is($@, '', 'Get keeps its non-throwing admission interface');
   ok(!defined($result), 'failed handler admits no parser or descriptor');
   is($ctx{last_error}{stage}, 'rule_handler_compile', 'compile owner is retained');
   is($ctx{last_error}{type}, 'compiler_pipeline', 'failure is reported during compilation');
   is($ctx{last_error}{rule_label}, $case->[2], 'failing rule is retained');
   is($ctx{last_error}{handler_variant}, '<none>', 'actual selected variant is retained');
   is($ctx{last_error}{handler_source_label}, "LinkedSpec::generated_handler:$case->[2]:<none>", 'synthetic source label is retained');
   like($ctx{last_error}{detail} // '', qr/syntax error/, 'original compiler detail is retained');
  }
  my $plain = eval { LinkedSpec::Get(\$case->[1], trace_level => -1) };
  is($@, '', 'Get without a context also rejects without throwing');
  ok(!defined($plain), 'no diagnostic reference is required for rejection');
  my $emitted = eval { LinkedSpec::emit_generated_source(\$case->[1], trace_level => -1) };
  my $error = $@;
  ok(!defined($emitted), 'failed handler emits no source');
  is(ref($error), 'HASH', 'emission rejects structurally');
  return unless ref($error) eq 'HASH';
  is($error->{code}, 'generated_source_emit_failed', 'existing emission wrapper');
  like($error->{detail}, qr/syntax error/, 'emission keeps compiler detail');
 };
}

subtest 'valid compile warnings remain nonfatal' => sub {
 require LinkedSpec::SpecEntry;
 my %ctx;
 my $handler = eval { LinkedSpec::SpecEntry::_build_runtime_handler(
  label => 'Warn', handler => 'use warnings; my $value=1; my $value=7; return $value;',
  rule_meta => {selected_handler_variant=>'WARN'}, runtime_ctx => \%ctx) };
 is($@, '', 'warning does not become an admission error');
 is(ref($handler), 'CODE', 'valid handler is available');
 return unless ref($handler) eq 'CODE';
 my $input = '';
 is($handler->({},\$input,{}),7,'warning-bearing code still executes');
 is_deeply($ctx{last_error} // {}, {}, 'no latent failure');
};

sub run_child {
 my ($program, @command) = @_;
 my ($stdin, $stdout); my $stderr=gensym;
 my $pid=IPC::Open3::open3($stdin,$stdout,$stderr,@command);
 print {$stdin} $program if defined($program);
 close $stdin or die $!;
 my ($out_fd,$err_fd)=(fileno($stdout),fileno($stderr));
 my %output=($out_fd=>'', $err_fd=>'');
 my $select=IO::Select->new($stdout,$stderr);
 while ($select->count) {
  for my $stream ($select->can_read) {
   my $read=sysread($stream,my $chunk,65536);
   die $! unless defined($read);
   if($read){$output{fileno($stream)}.=$chunk}
   else{$select->remove($stream);close $stream}
  }
 }
 waitpid($pid,0);
 return ($?,$output{$out_fd},$output{$err_fd});
}

subtest 'fresh emitted predicate contexts' => sub {
 for my $index (0,4,12,13) {
  my $case=$positive[$index];my $source=source_for($case->[1]);
  my $emitted=eval { LinkedSpec::emit_generated_source(\$source, trace_level=>-1,
   source_identity=>'literal-predicates.spec') };
  is($@,'','valid source emits');
  ok(defined($emitted)&&length($emitted),'module source is available');
  next unless defined($emitted)&&length($emitted);
  my $program="package FreshPredicate;\n".$emitted."\npackage main;use JSON::PP ();my \@values;for(1..2){my \$input='p';push \@values,FreshPredicate::Execute(\\\$input)}print JSON::PP->new->canonical->encode(\\\@values);";
  my ($status,$out,$err)=run_child($program,$^X,'-I'.$Bin.'/../perl','-');
  is($status,0,'fresh process succeeds') or diag $err;
  is($err,'','fresh process emits no body output or diagnostics');
  my $values=eval{JSON::PP->new->decode($out)};
  is($@,'','fresh result is JSON');
  is_deeply($values,[$case->[2],$case->[2]],'fresh module preserves repeated results');
 }
};

subtest 'normal file CLI admission and values' => sub {
 my $scratch="$Bin/../.linkedspec-data/scratch";make_path($scratch);
 my $fixtures=tempdir('literal-predicate-XXXXXX',DIR=>$scratch,CLEANUP=>1);
 my @cases=(map {[$positive[$_][0],source_for($positive[$_][1]),$positive[$_][2]]} (0,4,13));
 push @cases,map{[$_->[0],$_->[1],undef]}@invalid;
 for my $index (0..$#cases) {
  my $case=$cases[$index];my $path="$fixtures/$index.spec";
  open my $fh,'>:raw',$path or die $!;print {$fh}$case->[1];close $fh or die $!;
  my ($status,$out,$err)=run_child(undef,$^X,"$Bin/../bin/linkedspec",'--spec-file',$path,'--input','p');
  if(defined($case->[2])) {
   is($status,0,'valid file compiles and executes');is($err,'','valid file has no diagnostics');
   is($out,JSON::PP->new->canonical->encode($case->[2])."\n",'CLI preserves predicate value without body output');
  } else {
   is($status,256,'invalid handler rejects with exit1');is($out,'','invalid file publishes nothing');
   is($err,"linkedspec: parser compilation failed\n",'invalid handler is a compile failure');
  }
 }
};
done_testing;
