use strict;
use warnings;
use Test::More;
use JSON::PP ();
use LinkedSpec ();
use LinkedSpec::ActionIR::AST ();
use File::Temp qw(tempdir);
use File::Path qw(make_path);
use IPC::Open3 qw(open3);
use IO::Select ();
use Symbol qw(gensym);

# Authored portable value-block examples; switch work and function-statement
# admission have separate owners under DART-STARTUP-READING.2.9.3.
open my $file, '<', 'dart/test/fixtures/mixed_value_control_contract.json' or die $!;
my $fixture = JSON::PP->new->decode(do { local $/; <$file> });
close $file or die $!;
my %selected = map { $_ => 1 } qw(
 direct_return marker_if_return marker_if_attached_if marker_if_attached_else
 marker_if_attached_while attached_if_attached_else marker_if_nested_marker
 marker_if_attached_elseif nested_marker_if_in_attached_while dead_attached_bodies
 attached_if_undef attached_fallthrough if_conditions_once_lazy
 scoped_with_local_return bound_callable_local_return
);
my @cases = grep { $selected{$_->{id}} } @{$fixture->{cases}};
is(scalar @cases, scalar keys %selected, 'all selected authored sources exist');
push @cases,
 {id=>'null_return', source=>qq{Top:: /x/ E { result={ if(true) { return() }; "bad" }; return(["continued",result]) }\n}, value=>['continued',undef]},
 {id=>'final_control_no_value', source=>qq{Top:: /x/ E { result={ if(true) { 7 } }; return(["continued",result]) }\n}, value=>['continued',undef]},
 {id=>'while_return_no_extra_condition', source=>qq{Top:: /x/ E { order=""; result={ while({order=cat(order,"C");true}) { return("local") }; "bad" }; return([result,order]) }\n}, value=>['local','C']},
 {id=>'pure_function_value_counterpart', source=>qq{fn choose(arg) { return(if(true,arg,else("bad"))) }\nTop:: /x/ E { arg="outer"; result=choose("inner"); return(["continued",result,arg]) }\n}, value=>['continued','inner','outer']},
 {id=>'nested_block_boundary', source=>qq{Top:: /x/ E { result={ if(true); inner={ if(true) { return("inner") }; "bad" }; endif(); [inner,"outer"] }; return(["continued",result]) }\n}, value=>['continued',['inner','outer']]};
open my $book_file,'<','docs/linkedspec-book/src/dsl/value-container-flow-helper-reference.md' or die $!;
my $book=do {local $/;<$book_file>}; close $book_file or die $!;
my ($section)=$book =~ /### Perl value-block if and while\n(.*?)(?=^### |\z)/ms;
my @examples=$section =~ /```text\n(.*?)```/sg;
is(scalar @examples,2,'both public Perl examples are exercised exactly');
push @cases,
 {id=>'book_if',source=>$examples[0],value=>['continued','local'],explicit_action=>1},
 {id=>'book_while',source=>$examples[1],value=>['continued',undef,1],explicit_action=>1};
my @emitted;
make_path('.linkedspec-data/scratch');
my $scratch=tempdir('mixed-value-if-while-XXXXXX',DIR=>'.linkedspec-data/scratch',CLEANUP=>1);
for my $case (@cases) {
 subtest $case->{id} => sub {
  my $source = $case->{source};
  if ($case->{explicit_action}) {
   like($source,qr/-> Top \{/, 'execute exact public explicit-action source');
  } else {
   is(($source =~ s{ /x/\s+E \{}{ /x/ -> Top \{}), 1, 'apply only documented explicit-action carrier');
  }
  my %context;
  my $value = eval {
   my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref=>\%context);
   my $input='x';
   $parser->(\$input);
  };
  is($@, '', 'native compilation/execution has no host exception');
  is($context{last_error}, undef, 'native has no structured failure') or diag explain $context{last_error};
  is_deeply($value, $case->{value}, 'native exact value, local return and effects');
  my $emitted=LinkedSpec::emit_generated_source(\$source, source_identity=>'mixed-value-'.$case->{id}.'.spec');
  my $path=$scratch.'/'.$case->{id}.'.pl';
  open my $module,'>',$path or die $!;
  print {$module} $emitted or die $!;
  close $module or die $!;
  push @emitted, {id=>$case->{id}, path=>$path};
 };
}
subtest 'while failure matches action boundary and parser reuse' => sub {
 my @errors;
 for my $body (
  'result={ if(true); if(str_eq(input_text(),"x")) { while(true) {} }; endif(); "safe" }; return(["continued",result])',
  'if(str_eq(input_text(),"x")) { while(true) {} }; return(["continued","safe"])',
 ) {
  my $source='Top:: /[xy]/ -> Top { '.$body.' }' . "\n";
  my %context; my $parser=LinkedSpec::Get(\$source,runtime_ctx_ref=>\%context);
  ok(ref($parser) eq 'CODE','guard source compiles');
  next unless ref($parser) eq 'CODE';
  my $bad='x'; my ($value,$inner_error);
  my $ok=eval { $value=$parser->(\$bad); $inner_error=$@; 1 };
  ok($ok,'facade owns handler failure') or diag $@;
  is($value,undef,'guard does not produce a successful value');
  like($inner_error,qr/LinkedSpec while iteration safety limit exceeded after 10000 iterations/,'existing inner-eval guard message');
  push @errors,$inner_error;
  for (1..2) {
   my $good='y';
   is_deeply($parser->(\$good),['continued','safe'],'later healthy execution retains local/action flow');
   is($context{last_error},undef,'later execution clears failure');
  }
 }
 is(scalar @errors,2,'both independent boundaries reach guard');
 like($errors[0],qr/while iteration safety limit/,'value block preserves action failure boundary');
};
subtest 'function statement MVP is unchanged' => sub {
 my ($case)=grep {$_->{id} eq 'function_local_return'} @{$fixture->{cases}};
 my $source=$case->{source};
 is(($source =~ s{ /x/\s+E \{}{ /x/ -> Top \{}),1,'retain exact original function source through carrier adapter');
 my $descriptor=LinkedSpec::Get(\$source,return_descriptor=>1);
 my $meta=$descriptor->{spec}{Top}{meta}{action_rewriter};
 is_deeply($meta->{unresolved_helpers},['choose'],'statement body retains deterministic unsupported helper');
 is($meta->{raw_perl_dependency_count},0,'no host fallback');
 ok(!$meta->{language_agnostic_action_ir_ready},'unsupported body is not advertised ready');
};
subtest 'fresh emitted execution and reuse' => sub {
 my $manifest=$scratch.'/modules.json';
 open my $output,'>',$manifest or die $!;
 print {$output} JSON::PP->new->encode(\@emitted) or die $!;
 close $output or die $!;
 my $child=q{
  use strict; use warnings; use JSON::PP ();
  open my $file,'<',shift or die $!;
  my $rows=JSON::PP->new->decode(do {local $/;<$file>}); close $file or die $!;
  my @results; my $index=0;
  for my $row (@$rows) {
   open my $module,'<',$row->{path} or die $!;
   my $source=do {local $/;<$module>}; close $module or die $!;
   my $package='LinkedSpec::FreshMixedValue'.++$index;
   my $loaded=eval "package $package; $source; 1"; die $@ unless $loaded;
   my @values;
   for (1..2) {my $input='x'; no strict 'refs'; push @values,&{$package.'::Execute'}(\$input)}
   push @results,{id=>$row->{id},values=>\@values};
  }
  print JSON::PP->new->canonical->encode(\@results);
 };
 my ($input,$output_handle,$error_handle); $error_handle=gensym;
 my $pid=open3($input,$output_handle,$error_handle,$^X,'-Iperl','-e',$child,$manifest);
 close $input;
 my $select=IO::Select->new($output_handle,$error_handle);
 my ($stdout,$stderr)=('',''); my $stdout_fd=fileno($output_handle);
 while ($select->count) {
  for my $handle ($select->can_read) {
   my $read=sysread($handle,my $chunk,8192); die $! unless defined $read;
   if (!$read) {$select->remove($handle); close $handle; next}
   if (fileno($handle)==$stdout_fd) {$stdout.=$chunk} else {$stderr.=$chunk}
  }
 }
 waitpid($pid,0); is($?,0,'fresh process exits successfully');
 is($stderr,'','fresh process emits no host warnings');
 my $rows=eval {JSON::PP->new->decode($stdout)};
 ok(ref($rows) eq 'ARRAY','fresh process returns structured results') or diag $stdout;
 if (ref($rows) eq 'ARRAY') {
  is(scalar @$rows,scalar @cases,'all emitted sources execute');
  for my $index (0..$#cases) {
   is($rows->[$index]{id},$cases[$index]{id},'fresh source identity');
   is_deeply($rows->[$index]{values},[($cases[$index]{value}) x 2],$cases[$index]{id}.' exact fresh values on reuse');
  }
 }
};
subtest 'typed control fields own value lowering' => sub {
 my $body='{ if(true); if(false) {} else { while(true) { return("typed") } }; endif(); "bad" }';
 my $node=LinkedSpec::ActionIR::AST::parse_action_expr($body);
 my $poison; $poison=sub {
  my ($value)=@_;
  if(ref($value) eq 'HASH') {
   $value->{$_}='__poisoned_source__()' for grep { /^(?:source|source_text|body_source)$/ } keys %$value;
   $poison->($_) for values %$value;
  } elsif(ref($value) eq 'ARRAY') { $poison->($_) for @$value }
 };
 $poison->($node);
 my $original=\&LinkedSpec::ActionIR::AST::parse_action_expr;
 no warnings 'redefine';
 local *LinkedSpec::ActionIR::AST::parse_action_expr=sub {
  return $node if $_[0] eq $body;
  return $original->(@_);
 };
 my $lowered=LinkedSpec::call_spec_handler_subst('Top','return('.$body.')');
 unlike($lowered,qr/__poisoned_source__/, 'typed conditions/bodies/returns do not reparse poisoned source');
 like($lowered,qr/\$__ls_block_done/, 'nested returns use a local completion flag');
 like($lowered,qr/10000/, 'while retains its iteration guard');
 like($lowered,qr/"typed"/, 'typed return payload survives');
};
done_testing;
