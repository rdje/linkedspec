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

open my $file,'<','dart/test/fixtures/mixed_value_control_contract.json' or die $!;
my $fixture=JSON::PP->new->decode(do {local $/;<$file>}); close $file or die $!;
my %selected=map {$_=>1} qw(
 marker_if_attached_switch marker_switch_return marker_switch_attached_if
 marker_switch_nested_attached_switch attached_while_undef attached_switch_undef
 value_marker_attached_case value_marker_attached_default value_marker_attached_undef
);
my @cases=grep {$selected{$_->{id}}} @{$fixture->{cases}};
is(scalar @cases,scalar keys %selected,'all nine original typed value-switch sources retained');
my @extra=(
 ['nested_marker_switches','result={switch(1); case(1); switch(2); default {return("bad")}; case(2); return("local"); endcase(); endswitch(); endcase(); default {return("bad")}; endswitch(); "bad"}; return(["continued",result])',['continued','local']],
 ['marker_if_around_nested_switch','result={switch(1); case(1); if(true); switch(2); case(2); return("local"); endswitch(); endif(); endcase(); endswitch(); "bad"}; return(["continued",result])',['continued','local']],
 ['first_match_without_return','order=""; result={n=0; switch({order=cat(order,"S");1}); case({order=cat(order,"A");1}) {n=7}; case({order=cat(order,"BAD");1}) {n=9}; default {n=10}; endswitch(); n}; return([result,order])',[7,'SA']],
 ['scoped_with_switch','value="outer"; result=with("inner") {switch(value) {case(inner) {return(value)}}; "bad"}; return(["continued",result,value])',['continued','inner','outer']],
 ['ordinary_outside_policy_control','n=0; switch(1); n=9; case(1); n=7; n=10; endcase(); n=11; default {n=12}; endswitch(); return(n)',11],
 ['direct_scoped_return_control','result={return(Top,"local"); "bad"}; return(["continued",result])',['continued','local']],
 ['scoped_return_under_if','result={if(true) {return(Top,"local")}; "bad"}; return(["continued",result])',['continued','local']],
 ['scoped_return_under_switch','result={switch(1) {case(1) {return(Top,"local")}}; "bad"}; return(["continued",result])',['continued','local']],
 ['scoped_null_under_switch','result={switch(1) {case(1) {return_undef(Top)}}; "bad"}; return(["continued",result])',['continued',undef]],
 ['attached_default_before_case','result={switch(1) {default {return("bad")}; case(1) {return("selected")}}; "bad"}; return(["continued",result])',['continued','selected']],
 ['marker_default_before_case','result={switch(1); default {return("bad")}; case(1) {return("selected")}; endswitch(); "bad"}; return(["continued",result])',['continued','selected']],
 ['marker_default_null','result={switch(2); default; return_undef(); case(1) {return("bad")}; endswitch(); "bad"}; return(["continued",result])',['continued',undef]],
 ['once_lazy_effects','order=""; result={switch({order=cat(order,"S");1}); case({order=cat(order,"A");1}) {order=cat(order,"B");return("selected")}; case({order=cat(order,"BAD");1}) {return("bad")}; default {return("bad")}; endswitch(); "bad"}; return([result,order])',['selected','SAB']],
 ['bare_case_tag','tag="shadow"; result={switch("tag") {case(tag) {return("literal")}; default {return("bad")}}; "bad"}; return(result)','literal'],
 ['regex_case_flags','result={switch("X") {case(/x/i) {return("regex")}; default {return("bad")}}; "bad"}; return(result)','regex'],
 ['no_match_fallthrough','result={switch(9); case(1) {return("bad")}; endswitch(); "tail"}; return(result)','tail'],
 ['final_control_no_value','result={switch(1) {case(1) {7}}}; return(["continued",result])',['continued',undef]],
 ['empty_switch','result={switch(1) {}; "tail"}; return(result)','tail'],
 ['nested_value_boundary','result={switch(1); case(1); inner={switch(2) {case(2) {return("inner")}}; "bad"}; endcase(); endswitch(); [inner,"outer"]}; return(["continued",result])',['continued',['inner','outer']]],
 ['selected_callable','result={cb={|| return("callback")}; switch(1) {case(1) {return(cb())}}; "bad"}; return(["continued",result])',['continued','callback']],
 ['perl_outside_branch_policy','result={n=0; switch(1); n=9; case(1) {n=7}; n=10; endcase(); n=11; default {n=12}; endswitch(); n}; return(result)',11],
 ['default_then_outside_tail','result={order=""; switch(2); case(1) {order="bad"}; default {order=cat(order,"D")}; order=cat(order,"T"); endswitch(); order}; return(result)','DT'],
);
push @cases,map {{id=>$_->[0],source=>"Top:: /x/ E { $_->[1] }\n",value=>$_->[2]}} @extra;
push @cases,{id=>'pure_function_value_switch',source=>qq{fn choose(arg) {return({switch(arg); case(inner); return(arg); endswitch(); "bad"})}\nTop:: /x/ E {arg="outer"; result=choose("inner"); return(["continued",result,arg])}\n},value=>['continued','inner','outer']};
open my $book_file,'<','docs/linkedspec-book/src/dsl/value-container-flow-helper-reference.md' or die $!;
my $book=do {local $/;<$book_file>}; close $book_file or die $!;
my ($section)=$book =~ /### Perl value-block switches\n(.*?)(?=^### |\z)/ms;
my @examples=$section =~ /```text\n(.*?)```/sg;
is(scalar @examples,2,'both exact public switch examples are exercised');
push @cases,
 {id=>'book_switch_fallback',source=>$examples[0],value=>['continued','chosen'],explicit_action=>1},
 {id=>'book_switch_regex_null',source=>$examples[1],value=>[undef,'SC'],explicit_action=>1};
make_path('.linkedspec-data/scratch');
my $scratch=tempdir('mixed-value-switch-XXXXXX',DIR=>'.linkedspec-data/scratch',CLEANUP=>1);
my @emitted;
for my $case (@cases) {
 subtest $case->{id} => sub {
  my $source=$case->{source};
  if ($case->{explicit_action}) {like($source,qr/-> Top \{/, 'execute exact public source')}
  else {is(($source =~ s{ /x/\s+E \{}{ /x/ -> Top \{}),1,'only documented explicit-action adapter')}
  my %context; my $value=eval {
   my $parser=LinkedSpec::Get(\$source,runtime_ctx_ref=>\%context);
   my $input='x'; $parser->(\$input);
  };
  is($@,'','native has no outer exception');
  is($context{last_error},undef,'native has no compiler failure') or diag explain $context{last_error};
  is_deeply($value,$case->{value},'native literal value/effect/return oracle');
  my $emitted=LinkedSpec::emit_generated_source(\$source,source_identity=>'mixed-value-switch-'.$case->{id}.'.spec');
  my $path=$scratch.'/'.$case->{id}.'.pl';
  open my $module,'>',$path or die $!; print {$module} $emitted or die $!; close $module or die $!;
  push @emitted,{id=>$case->{id},path=>$path};
 };
}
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
   my $package='LinkedSpec::FreshMixedSwitchValue'.++$index;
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
subtest 'typed full body owns switch lowering' => sub {
 my $body='{ switch("X") {default {return("bad")}; case(/x/i) {return(Top,"typed")}}; "bad" }';
 my $node=LinkedSpec::ActionIR::AST::parse_action_expr($body);
 # The projection is descriptive; a caller-supplied stale projection cannot
 # replace the complete body that retains statements and their order.
 $node->{block}{statements}[0]{expr}{cases}=[];
 delete $node->{block}{statements}[0]{expr}{default};
 my $poison; $poison=sub {
  my ($value)=@_;
  if(ref($value) eq 'HASH') {
   $value->{$_}='__poisoned_switch_source__()' for grep {/^(?:source|source_text|body_source)$/} keys %$value;
   $poison->($_) for values %$value;
  } elsif(ref($value) eq 'ARRAY') {$poison->($_) for @$value}
 };
 $poison->($node);
 my $original=\&LinkedSpec::ActionIR::AST::parse_action_expr;
 no warnings 'redefine';
 local *LinkedSpec::ActionIR::AST::parse_action_expr=sub {
  return $node if $_[0] eq $body;
  return $original->(@_);
 };
 my $lowered=LinkedSpec::call_spec_handler_subst('Top','return('.$body.')');
 unlike($lowered,qr/__poisoned_switch_source__/, 'typed fields govern selector/match/body/returns');
 like($lowered,qr/"typed"/,'actual body survives misleading projection');
 like($lowered,qr{/x/i},'regex pattern and flags survive poisoned source');
 like($lowered,qr/\$__ls_block_done/, 'switch returns share the value-local boundary');
};
done_testing;
