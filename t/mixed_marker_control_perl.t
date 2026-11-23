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

my $codec = JSON::PP->new->canonical;
my $peer = $codec->decode(read_text('t/fixtures/mixed_marker_control_perl.json'));
my @cases = @{$peer->{cases}};
is(scalar @cases, 2, 'both originally failing explicit-closer sources retained');
my $shared = $codec->decode(read_text('dart/test/fixtures/mixed_value_control_contract.json'));
my @lazy = grep { $_->{id} eq 'marker_lazy_case_effects' } @{$shared->{cases}};
is(scalar @lazy, 1, 'original eager-case/lazy-effects source retained');
for my $case (@lazy) {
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
);
push @cases, map { +{id=>$_->[0], source=>"Top:: /x/ -> Top { $_->[1] }\n", value=>$_->[2]} } @extra;
my $book = read_text('docs/linkedspec-book/src/dsl/value-container-flow-helper-reference.md');
my ($section) = $book =~ /### Perl marker switch operands and closers\n(.*?)(?=^### |\z)/ms;
my @examples = $section =~ /```text\n(.*?)```/sg;
is(scalar @examples, 2, 'both exact public marker examples exercised');
push @cases,
 {id=>'book_attached_closer', source=>$examples[0], value=>7},
 {id=>'book_eager_case', source=>$examples[1], value=>[7,'SAB']};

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
 my $error = gensym;
 my $pid = open3(my $input, my $output, $error, $^X, '-Iperl', '-e', $child, $manifest);
 close $input;
 my $select=IO::Select->new($output,$error);
 my ($stdout,$stderr)=('',''); my $out_fd=fileno($output);
 while ($select->count) {
  for my $handle ($select->can_read) {
   my $read=sysread($handle,my $chunk,8192); die $! unless defined $read;
   if (!$read) {$select->remove($handle); close $handle; next}
   if (fileno($handle)==$out_fd) {$stdout.=$chunk} else {$stderr.=$chunk}
  }
 }
 waitpid($pid,0);
 is($?,0,'fresh child completes');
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

is(LinkedSpec::call_spec_handler_subst('Top','endcase()'),'endcase()',
 'a marker without an enclosing switch keeps its existing rejection path');
done_testing();
