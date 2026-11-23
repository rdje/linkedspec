use strict;
use warnings;
use Test::More;
use JSON::PP ();
use LinkedSpec ();
use File::Temp qw(tempdir);
use File::Path qw(make_path);
use IPC::Open3 qw(open3);
use IO::Select ();
use Symbol qw(gensym);

sub read_text {
 my ($path) = @_;
 open my $file, '<', $path or die $!;
 my $text = do { local $/; <$file> };
 close $file or die $!;
 return $text;
}

sub run_fresh_perl {
 my ($program, @args) = @_;
 my $error = gensym;
 my $pid = open3(my $input, my $output, $error, $^X, '-Iperl', '-e', $program, @args);
 close $input;
 my $select = IO::Select->new($output, $error);
 my ($stdout, $stderr) = ('', '');
 my $out_fd = fileno($output);
 while ($select->count) {
  for my $handle ($select->can_read) {
   my $read = sysread($handle, my $chunk, 8192);
   die $! unless defined $read;
   if (!$read) { $select->remove($handle); close $handle; next }
   if (fileno($handle) == $out_fd) { $stdout .= $chunk }
   else { $stderr .= $chunk }
  }
 }
 waitpid($pid, 0);
 return ($?, $stdout, $stderr);
}

my $codec = JSON::PP->new->canonical;
my $peer = $codec->decode(read_text('t/fixtures/mixed_marker_control_perl.json'));
my @cases = @{$peer->{cases}};
is(scalar @cases, 2, 'both originally failing explicit-closer sources retained');
my $shared = $codec->decode(read_text('dart/test/fixtures/mixed_value_control_contract.json'));
my $shared_snapshot = $codec->encode($shared);
# The original Perl intake excluded only the separately owned nonbranch policy.
# Keep its complete cohort here, including the unsupported function source below.
my @original_ids = qw(
 direct_return marker_if_return marker_if_attached_if marker_if_attached_else
 marker_if_attached_while marker_if_attached_switch marker_switch_return
 marker_switch_attached_if attached_if_attached_else marker_if_nested_marker
 marker_if_attached_elseif marker_switch_nested_attached_switch
 nested_marker_if_in_attached_while dead_attached_bodies attached_if_undef
 attached_while_undef attached_switch_undef attached_fallthrough
 if_conditions_once_lazy scoped_with_local_return bound_callable_local_return
 function_local_return marker_attached_case marker_attached_default
 marker_attached_first_match marker_default_before_case
 marker_default_before_case_fallback marker_attached_rule_return
 marker_nested_attached marker_lazy_case_effects value_marker_attached_case
 value_marker_attached_default value_marker_attached_undef
);
my @original = grep { $_->{id} ne 'marker_nonbranch_policy' } @{$shared->{cases}};
is_deeply([map { $_->{id} } @original], \@original_ids,
 'all original33 identities and their order retained');
my @selected = grep { $_->{id} ne 'function_local_return' } @original;
for my $case (@selected) {
 my $source = $case->{source};
 is(($source =~ s{ /x/\s+E \{}{ /x/ -> Top \{}), 1, 'only documented explicit-action adapter');
 push @cases, {%$case, source => $source};
}
my @extra = (
 ['plain_case_control', 'result=0; switch(1); case(1); result=7; endcase(); endswitch(); return(result)', 7],
 ['attached_case_implicit_close_control', 'result=0; switch(1); case(1) {result=7}; endswitch(); return(result)', 7],
 ['attached_default_explicit_close', 'result=0; switch(2); case(1) {result=9}; default {result=7}; endcase(); endswitch(); return(result)', 7],
 ['eager_case_local_return', 'order=""; result=0; switch(1); case({order=cat(order,"A"); return(1); order="bad"}) {result=7}; default {result=9}; endswitch(); return([result,order])', [7,'A']],
 ['eager_case_nested_control', 'result=0; switch(1); case({if(true) {return(1)}; 9}) {result=7}; default {result=9}; endswitch(); return(result)', 7],
 ['lazy_later_case_control', 'result=0; order=""; switch(1); case(1) {result=7}; case({order="bad"; 1}) {result=9}; default {result=10}; endswitch(); return([result,order])', [7,'']],
 ['eager_case_no_match', 'result=0; order=""; switch(2); case({order=cat(order,"A"); 1}) {result=9}; default {result=7}; endswitch(); return([result,order])', [7,'A']],
 ['eager_case_in_attached_switch', 'result=0; switch(1) {case({return(1)}) {result=7}; default {result=9}}; return(result)', 7],
 ['eager_case_in_attached_if', 'result=0; if(true) {switch(1); case({return(1)}) {result=7}; endcase(); endswitch()}; return(result)', 7],
 ['nested_closer_boundaries', 'result=0; switch(1); case(1) {switch(2); case(2) {result=7}; endcase(); endswitch()}; endcase(); endswitch(); return(result)', 7],
 ['early_attached_fallback', 'switch(2); default {return(7)}; case(1) {return(9)}; endswitch(); return("bad")', 7],
 ['default_between_cases', 'result=0; switch(2); case(1) {result=9}; default {result=10}; case(2) {result=7}; endswitch(); return(result)', 7],
 ['early_default_first_match_effects', 'order=""; result=0; switch({order=cat(order,"S");1}); default {order=cat(order,"D");result=9}; case({order=cat(order,"A");1}) {order=cat(order,"B");result=7}; case({order=cat(order,"bad");1}) {result=10}; endswitch(); return([result,order])', [7,'SAB']],
 ['early_default_after_all_operands', 'order=""; result=0; switch({order=cat(order,"S");3}); default {order=cat(order,"D");result=7}; case({order=cat(order,"A");1}) {result=9}; case({order=cat(order,"B");2}) {result=10}; endswitch(); return([result,order])', [7,'SABD']],
 ['plain_default_outside_tail', 'order=""; result=0; switch(2); default; order=cat(order,"D"); result=8; endcase(); order=cat(order,"X"); case(1) {result=7}; order=cat(order,"T"); endswitch(); return([result,order])', [8,'XDT']],
 ['matched_plain_default_outside_tail', 'order=""; result=0; switch(1); default; order=cat(order,"D"); result=8; endcase(); order=cat(order,"X"); case(1) {result=7}; order=cat(order,"T"); endswitch(); return([result,order])', [7,'XT']],
 ['nested_early_marker_groups', 'result=0; switch(1); default {result=9}; case(1); switch(2); default {result=10}; case(2); result=7; endcase(); endswitch(); endcase(); endswitch(); return(result)', 7],
 ['early_group_in_attached_if', 'result=0; if(true) {switch(1); default {result=9}; case(1) {result=7}; endswitch()}; return(result)', 7],
 ['mixed_attached_switch_early_default', 'result=0; switch(1) {default {result=9}; case(1); result=7; endcase()}; return(result)', 7],
 ['early_group_in_attached_case', 'result=0; switch(1); default {result=9}; case(1) {switch(2); default {result=10}; case(2) {result=7}; endswitch()}; endswitch(); return(result)', 7],
 ['early_default_tagged_match', 'switch(1); default {return(Top,9,10)}; case(1) {return(Top,7,8)}; endswitch(); return("bad")', ['?Top:',7,8]],
 ['early_default_tagged_fallback', 'switch(2); default {return(Top,7,8)}; case(1) {return(Top,9,10)}; endswitch(); return("bad")', ['?Top:',7,8]],
 ['early_default_null_return', 'switch(1); default {return(7)}; case(1) {return_undef(Top)}; endswitch(); return("bad")', undef],
 ['early_default_nested_value_boundary', 'result=0; switch(1); default {result=9}; case(1) {result={return(7);9}}; endswitch(); return(["continued",result])', ['continued',7]],
 ['quoted_header_terminator', 'quoted="switch(1); default; case(1); endswitch()"; result=0; switch(1); default {result=9}; case(1) {result=7}; endswitch(); return([quoted,result])', ['switch(1); default; case(1); endswitch()',7]],
 ['sibling_early_groups', 'first=0; second=0; switch(1); default {first=9}; case(1) {first=7}; endswitch(); switch(2); default {second=8}; case(1) {second=10}; endswitch(); return([first,second])', [7,8]],
 ['newline_early_group', "result=0\nswitch(1)\ndefault\nresult=9\ncase(1)\nresult=7\nendcase\nendswitch\nreturn(result)", 7],
 ['early_default_regex_flags', 'switch("X"); default {return(9)}; case(/x/i) {return(7)}; endswitch(); return("bad")', 7],
 ['early_default_bare_tag', 'tag="shadow"; switch("tag"); default {return("bad")}; case(tag) {return("selected")}; endswitch(); return("bad")', 'selected'],
 ['scoped_marker_headers', 'result=0; switch(Top,2); default(Top); result=7; case(Top,1) {result=9}; endswitch(Top); return(result)', 7],
 ['direct_tagged_return_control', 'return(Top,7,8)', ['?Top:',7,8]],
 ['marker_tagged_return_control', 'switch(1); case(1) {return(Top,7,8)}; default {return(Top,9,10)}; endswitch(); return("bad")', ['?Top:',7,8]],
 ['marker_null_return_control', 'switch(1); case(1) {return_undef(Top)}; default {return(9)}; endswitch(); return("bad")', undef],
 ['nested_value_return_control', 'result=0; switch(1); case(1) {result={return(7);9}}; default {result=10}; endswitch(); return(["continued",result])', ['continued',7]],
);
push @cases, map { +{id=>$_->[0], source=>"Top:: /x/ -> Top { $_->[1] }\n", value=>$_->[2]} } @extra;
push @cases, {
 id => 'supported_value_function_counterpart',
 source => qq{fn choose(arg) { return(if(true,arg,else("bad"))) }\nTop:: /x/ -> Top { arg="outer"; result=choose("inner"); return(["continued",result,arg]) }\n},
 value => ['continued', 'inner', 'outer'],
};
my $book = read_text('docs/linkedspec-book/src/dsl/value-container-flow-helper-reference.md');
my ($section) = $book =~ /### Perl marker switch operands and closers\n(.*?)(?=^### |\z)/ms;
my @examples = $section =~ /```text\n(.*?)```/sg;
is(scalar @examples, 2, 'both exact public marker examples exercised');
push @cases,
 {id=>'book_attached_closer', source=>$examples[0], value=>7},
 {id=>'book_eager_case', source=>$examples[1], value=>[7,'SAB']};
my ($fallback_section) = $book =~ /### Perl marker fallback order\n(.*?)(?=^### |\z)/ms;
my @fallback_examples = $fallback_section =~ /```text\n(.*?)```/sg;
is(scalar @fallback_examples, 2, 'both exact public fallback examples exercised');
push @cases,
 {id=>'book_early_default_match', source=>$fallback_examples[0], value=>7},
 {id=>'book_early_default_effect_order', source=>$fallback_examples[1], value=>[7,'SAD']};

make_path('.linkedspec-data/scratch');
my $scratch = tempdir('mixed-marker-control-XXXXXX', DIR=>'.linkedspec-data/scratch', CLEANUP=>1);
my @modules;
for my $case (@cases) {
 subtest $case->{id} => sub {
  my $source = $case->{source};
  my %context;
  my $parser = eval { LinkedSpec::Get(\$source, runtime_ctx_ref=>\%context) };
  is($@, '', 'normal construction has no outer exception');
  ok(ref($parser) eq 'CODE', 'normal parser builds') or diag explain $context{last_error};
  is($source, $case->{source}, 'authored source identity preserved');
  if (ref($parser) eq 'CODE') {
   for (1..2) {
    my $input = 'x';
    my $value = eval { $parser->(\$input) };
    is($@, '', 'native call has no outer exception');
    is($context{last_error}, undef, 'native call has no recorded error') or diag explain $context{last_error};
    is_deeply($value, $case->{value}, 'literal result/effect oracle on reuse');
   }
  }
  my $emitted = eval { LinkedSpec::emit_generated_source(\$source, source_identity=>$case->{id}.'.spec') };
  is($@, '', 'normal source emission succeeds');
  ok(defined($emitted) && length($emitted), 'actual emitted module available');
  if (defined($emitted) && length($emitted)) {
   my $path = $scratch.'/'.$case->{id}.'.pl';
   open my $file, '>', $path or die $!;
   print {$file} $emitted or die $!; close $file or die $!;
   push @modules, {id=>$case->{id}, path=>$path};
  }
 };
}

subtest 'fresh emitted modules retain values and boundaries on reuse' => sub {
 is(scalar @modules, scalar @cases, 'every authored case emitted');
 my $manifest = $scratch.'/modules.json';
 open my $file, '>', $manifest or die $!;
 print {$file} $codec->encode(\@modules) or die $!; close $file or die $!;
 my $child = q{
  use strict; use warnings; use JSON::PP ();
  open my $file, '<', shift or die $!;
  my $rows=JSON::PP->new->decode(do {local $/; <$file>}); close $file or die $!;
  my (@results,$index);
  for my $row (@$rows) {
   open my $module, '<', $row->{path} or die $!;
   my $source=do {local $/; <$module>}; close $module or die $!;
   my $package='LinkedSpec::FreshMixedMarker'.++$index;
   my $ok=eval "package $package; $source; 1"; die $@ unless $ok;
   my @values;
   for (1..2) {my $input='x'; no strict 'refs'; push @values, &{$package.'::Execute'}(\$input)}
   push @results, {id=>$row->{id},values=>\@values};
  }
  print JSON::PP->new->canonical->encode(\@results);
 };
 my ($status, $stdout, $stderr) = run_fresh_perl($child, $manifest);
 is($status,0,'fresh child completes');
 is($stderr,'','fresh modules have quiet stderr');
 my $rows=eval {$codec->decode($stdout)};
 ok(ref($rows) eq 'ARRAY','fresh results are structured') or diag $stdout;
 if (ref($rows) eq 'ARRAY') {
  is(scalar @$rows,scalar @cases,'fresh source population complete');
  for my $i (0..$#cases) {
   is($rows->[$i]{id},$cases[$i]{id},'fresh source identity');
   is_deeply($rows->[$i]{values},[($cases[$i]{value}) x 2],$cases[$i]{id}.' exact fresh values twice');
  }
 }
};

subtest 'original function-statement source retains its MVP boundary' => sub {
 my ($case) = grep { $_->{id} eq 'function_local_return' } @original;
 ok($case, 'original function case is present');
 return unless $case;
 is_deeply($case->{value}, ['continued','inner','outer'], 'original Dart value oracle is unchanged');
 my $source = $case->{source};
 is(($source =~ s{ /x/\s+E \{}{ /x/ -> Top \{}), 1, 'only documented explicit-action adapter');
 my $adapted = $source;
 my $descriptor = LinkedSpec::Get(\$source, return_descriptor=>1);
 is($source, $adapted, 'descriptor construction preserves the supplied source');
 my $meta = $descriptor->{spec}{Top}{meta}{action_rewriter};
 is_deeply($meta->{unresolved_helpers}, ['choose'], 'unsupported statement body has deterministic unresolved helper');
 is($meta->{raw_perl_dependency_count}, 0, 'unsupported body gains no host dependency');
 is($meta->{language_agnostic_action_ir_ready}, 0, 'unsupported body is explicitly unready');
};

subtest 'guard diagnostics and healthy reuse preserve each public entry point' => sub {
 my @bodies = (
  'result={ if(true); if(str_eq(input_text(),"x")) { while(true) {} }; endif(); "safe" }; return(["continued",result])',
  'if(str_eq(input_text(),"x")) { while(true) {} }; return(["continued","safe"])',
 );
 for my $index (0 .. $#bodies) {
  my $source = 'Top:: /[xy]/ -> Top { '.$bodies[$index]." }\n";
  my %context;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref=>\%context);
  ok(ref($parser) eq 'CODE', 'guard source builds normally');
  next unless ref($parser) eq 'CODE';
  my ($value, $inner_error);
  my $bad = 'x';
  my $ok = eval { $value=$parser->(\$bad); $inner_error=$@; 1 };
  ok($ok, 'native facade owns handler failure') or diag $@;
  is($value, undef, 'native guard returns no successful value');
  like($inner_error, qr/LinkedSpec while iteration safety limit exceeded after 10000 iterations/,
   'native guard retains the existing error');
  for (1 .. 2) {
   my $good = 'y';
   is_deeply($parser->(\$good), ['continued','safe'], 'native parser recovers on reuse');
   is($context{last_error}, undef, 'native successful reuse clears failure');
  }
  my $path = $scratch.'/guard-'.$index.'.pl';
  open my $file, '>', $path or die $!;
  print {$file} LinkedSpec::emit_generated_source(\$source, source_identity=>'mixed-guard-'.$index.'.spec') or die $!;
  close $file or die $!;
  my $child = q{
   use strict; use warnings; use JSON::PP ();
   open my $file, '<', shift or die $!;
   my $source=do {local $/; <$file>}; close $file or die $!;
   my $loaded=eval "package LinkedSpec::FreshMixedGuard; $source; 1"; die $@ unless $loaded;
   my ($value,$inner_error);
   my $bad='x';
   my $ok=eval {$value=LinkedSpec::FreshMixedGuard::Execute(\$bad); $inner_error=$@; 1};
   my $outer_error=$@;
   my @healthy;
   for (1..2) {
    my $good='y';
    my $result=LinkedSpec::FreshMixedGuard::Execute(\$good);
    my $error=$@;
    push @healthy,{value=>$result,error=>$error};
   }
   print JSON::PP->new->canonical->encode({ok=>$ok,value=>$value,inner_error=>$inner_error,
    outer_error=>$outer_error,healthy=>\@healthy});
  };
  my ($status,$stdout,$stderr)=run_fresh_perl($child,$path);
  is($status,0,'fresh guard child completes');
  is($stderr,'','fresh guard and recovery have quiet stderr');
  my $result=eval {$codec->decode($stdout)};
  ok(ref($result) eq 'HASH','fresh guard observations are structured') or diag $stdout;
  next unless ref($result) eq 'HASH';
  ok(!$result->{ok},'fresh Execute throws its existing structured failure');
  my $error=$result->{outer_error};
  is(ref($error),'HASH','fresh Execute retains its structured error envelope');
  next unless ref($error) eq 'HASH';
  is($error->{type},'generated_source_error','fresh error type is preserved');
  is($error->{code},'generated_execution_failed','fresh execution error code is preserved');
  is($error->{stage},'execute_generated','fresh execution error stage is preserved');
  is($error->{source_identity},'mixed-guard-'.$index.'.spec','fresh error retains source identity');
  is($error->{rule_label},'Top','fresh error retains its rule label');
  is($error->{handler_family},'default','fresh error retains its handler family');
  is($result->{value},undef,'fresh guard returns no successful value');
  like($error->{detail},qr/LinkedSpec while iteration safety limit exceeded after 10000 iterations/,
   'fresh guard retains the existing error');
  is_deeply($result->{healthy},[({value=>['continued','safe'],error=>''}) x 2],
   'fresh parser recovers twice with no stale error');
 }
};

is(LinkedSpec::call_spec_handler_subst('Top','endcase()'),'endcase()',
 'a marker without an enclosing switch keeps its existing rejection path');
subtest 'public event spans do not choose complete marker replacement ranges' => sub {
 require LinkedSpec::ActionIR::RewritePipeline;
 my $body = q{quoted="switch(1); default; case(1); endswitch()"; result=0; switch(1); default {result=9}; case(1) {result=7}; endswitch(); return([quoted,result])};
 my $expected = LinkedSpec::call_spec_handler_subst('Top',$body);
 my $real = \&LinkedSpec::ActionIR::RewritePipeline::_lower_action_code_from_canonical_ir;
 my @unchanged;
 my $with_public_spans;
 {
  no warnings 'redefine';
  local *LinkedSpec::ActionIR::RewritePipeline::_lower_action_code_from_canonical_ir = sub {
   my ($label,$code,$rules,$diagnostics) = @_;
   return $real->(@_) unless $code eq $body;
   for my $event (@{$diagnostics->{canonical_action_ir_events}}) {
    $event->{source_span}={start=>0,end=>length($code)}
     if ($event->{contract_id} // '') =~ /\A(?:switch|endswitch)_flow\z/;
   }
   my $before=$codec->encode($diagnostics);
   my $result=$real->(@_);
   push @unchanged,$codec->encode($diagnostics) eq $before;
   return $result;
  };
  $with_public_spans=LinkedSpec::call_spec_handler_subst('Top',$body);
 }
 is($with_public_spans,$expected,'misleading public coordinates cannot change emitted code');
 ok(@unchanged && !grep(!$_,@unchanged),'public canonical event records remain unchanged');
};
subtest 'an unlocated residual cannot authorize consuming a marker range' => sub {
 require LinkedSpec::ActionIR::RewritePipeline;
 my $body=q{result=0; switch(1); default {result=9}; case(1) {result=7}; endswitch(); return(result)};
 my $real=\&LinkedSpec::ActionIR::RewritePipeline::_lower_action_code_from_canonical_ir;
 my ($seen,$lowered)=(0,undef);
 {
  no warnings 'redefine';
  local *LinkedSpec::ActionIR::RewritePipeline::_lower_action_code_from_canonical_ir=sub {
   my ($label,$code,$rules,$diagnostics)=@_;
   if ($code eq $body) {
    ++$seen;
    push @{$diagnostics->{canonical_action_ir_events}}, {
     kind=>'CALL', source=>'unmatched_helper_scan_event', contract_id=>'return_general',
     raw=>'unlocated_probe()', args=>{}, source_span=>{start=>0,end=>length($code)},
    };
   }
   return $real->(@_);
  };
  $lowered=LinkedSpec::call_spec_handler_subst('Top',$body);
 }
 is($seen,1,'actual public compiler receives the unlocated residual');
 like($lowered,qr/\bcase\s*\(\s*1\s*\)/,'the unsupported legacy path remains instead of borrowing the public span');
};
subtest 'invalid closing arity keeps the normal compilation failure' => sub {
 my @stages;
 for my $body (
  'result=0; switch(1); case(1) {result=7}; default {result=9}; endswitch(1,2); return(result)',
  'result=0; switch(1); default {result=9}; case(1) {result=7}; endswitch(1,2); return(result)',
 ) {
  my ($stdout,$stderr)=('','');
  my (%context,$parser,$outer);
  {
   local *STDOUT; local *STDERR;
   open STDOUT,'>',\$stdout or die $!;
   open STDERR,'>',\$stderr or die $!;
   my $source="Top:: /x/ -> Top { $body }\n";
   $parser=eval {LinkedSpec::Get(\$source,runtime_ctx_ref=>\%context)};
   $outer=$@;
  }
  ok(ref($parser) ne 'CODE','invalid endswitch is rejected before execution') or diag $stdout,$stderr;
  ok($outer || $context{last_error},'normal compiler failure is retained');
  my $error=$context{last_error};
  ok(ref($error) eq 'HASH','normal diagnostic metadata is available');
  push @stages,ref($error) eq 'HASH' ? $error->{stage} : undef;
 }
 ok(defined($stages[0]),'healthy-path control defines the rejection stage');
 is($stages[1],$stages[0],'early-default grouping keeps the existing rejection stage');
};
is($codec->encode($shared),$shared_snapshot,'all original authored sources and expected values remain unchanged');
done_testing();
