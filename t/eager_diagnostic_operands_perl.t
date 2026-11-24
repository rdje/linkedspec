use strict;
use warnings;
use utf8;
use Test::More;
use JSON::PP ();
use LinkedSpec ();
use LinkedSpec::ActionIR::AST ();
use File::Temp qw(tempdir);
use File::Path qw(make_path);
use IPC::Open3 qw(open3);
use IO::Select ();
use Symbol qw(gensym);

my @cases = (
 {id=>'slice_numeric', expr=>'input_slice({1},{2})', value=>'ab'},
 {id=>'slice_assignment', expr=>'input_slice({a=1;1},{b=2;2})', value=>'ab'},
 {id=>'substr_numeric', expr=>'substr({"xabc"},1,2)', value=>'ab'},
 {id=>'slice_print', expr=>'input_slice({print("S");1},{print("W");2})',
  value=>'ab', events=>['S','W']},
 {id=>'substr_print_source', expr=>'substr({print("S");"xabc"},1,2)',
  value=>'ab', events=>['S']},
 {id=>'substr_print_counts', expr=>'substr("xabc",{print("S");1},{print("W");2})',
  value=>'ab', events=>['S','W']},
 {id=>'local_returns',
  expr=>'input_slice({print("S");return(1);print("late");3},{print("W");return(2);3})',
  value=>'ab', events=>['S','W']},
 {id=>'result_chain', expr=>'input_slice({print("S");1},{print("W");2}).uppercase()',
  value=>'AB', events=>['S','W']},
 {id=>'attached_control', expr=>'input_slice({if(true){print("S");return(1)};3},2)',
  value=>'ab', events=>['S']},
 {id=>'say_operand', expr=>'input_slice({say("S");1},2)',
  value=>'ab', events=>["S\n"]},
 {id=>'print_each_operand', expr=>'input_slice({print_each(["a","b"],"<",">");1},2)',
  value=>'ab', events=>['<a>','<b>']},
 {id=>'print_each_binding',
  expr=>'input_slice({items=["a","b"];print_each(items,"<",">");1},2)',
  value=>'ab', events=>['<a>','<b>']},
 {id=>'print_each_scalar',
  expr=>'input_slice({items=7;print_each(items,"<",">");1},2)', value=>'ab'},
 {id=>'unicode_operand', expr=>'input_slice({print("é🙂");1},2)',
  input=>'x🙂éZ', value=>'🙂é', events=>['é🙂']},
 {id=>'clipped_width', expr=>'input_slice({print("S");1},9223372036854775807)',
  value=>'abc', events=>['S']},
 {id=>'cursor_unchanged',
  expr=>'[cursor_pos(),input_slice({print("S");1},2),cursor_pos()]',
  value=>[1,'ab',1], events=>['S']},
);

sub spec_for {
 my ($expression) = @_;
 return "Top::\n -> Done { return($expression) }\n\nDone:\n /x/\n";
}

sub capture {
 my ($callback) = @_;
 my ($value, $error, $stdout, $stderr);
 ($stdout, $stderr) = ('', '');
 {
  local *STDOUT; open STDOUT, '>', \$stdout or die $!;
  local *STDERR; open STDERR, '>', \$stderr or die $!;
  my $ok = eval { $value = $callback->(); 1 };
  $error = $@ unless $ok;
 }
 return ($value, $error, $stdout, $stderr);
}

make_path('.linkedspec-data/scratch');
my $scratch = tempdir('eager-diagnostic-operands-XXXXXX',
 DIR=>'.linkedspec-data/scratch', CLEANUP=>1);
my @modules;
for my $case (@cases) {
 subtest $case->{id} => sub {
  my $source = spec_for($case->{expr});
  my (%context, $emitted);
  my @events;
  my ($value, $error, $stdout, $stderr) = capture(sub {
   my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref=>\%context);
   my $result;
   if (ref($parser) eq 'CODE') {
    my $input = $case->{input} // 'xabc';
    $result = $parser->(\$input, {
     diagnostic_sink=>sub { push @events, $_[0]{message} },
    });
   }
   $emitted = LinkedSpec::emit_generated_source(\$source,
    source_identity=>'eager-operands/'.$case->{id}.'.spec');
   return $result;
  });
  ok(!defined($error), 'public compilation and execution have no exception') or diag($error);
  is($context{last_error}, undef, 'no handler compilation or runtime failure')
   or diag explain $context{last_error};
  is_deeply($value, $case->{value}, 'literal value, bounds and local return');
  is_deeply(\@events, $case->{events} // [], 'effects occur once in authored order');
  is($stdout, '', 'no host stdout');
  is($stderr, '', 'no host stderr');
  ok(defined($emitted) && length($emitted), 'standalone source is emitted');
  if (defined($emitted) && length($emitted)) {
   my $path = $scratch.'/'.$case->{id}.'.pl';
   open my $module, '>:encoding(UTF-8)', $path or die $!;
   print {$module} $emitted or die $!;
   close $module or die $!;
   push @modules, {id=>$case->{id}, path=>$path, input=>$case->{input} // 'xabc'};
  }
 };
}

for my $case (
 {id=>'outer_preflight', helper=>'input_slice',
  expr=>'input_slice({print("S");1},{print("W");2},3)', actual=>3},
 {id=>'print_preflight', helper=>'print', expr=>'input_slice({print();1},{print("W");2})', actual=>0},
 {id=>'print_each_preflight', helper=>'print_each',
  expr=>'input_slice({print_each({print("X");["a"]});1},2)', actual=>1},
) {
 subtest $case->{id} => sub {
  my $source = spec_for($case->{expr});
  my @events;
  my ($value, $error, $stdout, $stderr) = capture(sub {
   my $parser = LinkedSpec::Get(\$source);
   die 'public parser did not compile' unless ref($parser) eq 'CODE';
   my $input = 'xabc';
   return $parser->(\$input, {diagnostic_sink=>sub {push @events,$_[0]{message}}});
  });
  isa_ok($error, 'LinkedSpec::RuntimeDiagnosticOutput::Error');
  if (ref($error) eq 'LinkedSpec::RuntimeDiagnosticOutput::Error') {
   is($error->{code}, 'helper_arity_mismatch', 'typed arity failure');
   is($error->{helper_name}, $case->{helper}, 'failing helper identity');
   is($error->{actual_arity}, $case->{actual}, 'positional count');
   is($error->{arguments_evaluated}, 0, 'preflight precedes argument evaluation');
  }
  is_deeply(\@events, [], 'no operand or continuation effects');
  is($stdout, '', 'no host stdout');
  is($stderr, '', 'no host stderr');
 };
}

subtest 'typed output operands retain AST authority' => sub {
 my $body = 'input_slice({print("S");return(1)},2)';
 my $node = LinkedSpec::ActionIR::AST::parse_action_expr($body);
 my $poison;
 $poison = sub {
  my ($value) = @_;
  if (ref($value) eq 'HASH') {
   $value->{$_} = '__poisoned_source__()'
    for grep {/\A(?:source|source_text|body_source)\z/} keys %$value;
   $poison->($_) for values %$value;
  } elsif (ref($value) eq 'ARRAY') {
   $poison->($_) for @$value;
  }
 };
 $poison->($node);
 my $original = \&LinkedSpec::ActionIR::AST::parse_action_expr;
 my $used = 0;
 no warnings 'redefine';
 local *LinkedSpec::ActionIR::AST::parse_action_expr = sub {
  if ($_[0] eq $body) {++$used; return $node}
  return $original->(@_);
 };
 my $lowering = LinkedSpec::call_spec_handler_subst('Top', 'return('.$body.')');
 ok($used > 0, 'the poisoned typed operand was actually consumed');
 unlike($lowering, qr/__poisoned_source__/, 'typed operands avoid source fallback');
 like($lowering, qr/RuntimeDiagnosticOutput::emit/, 'existing diagnostic emitter is retained');
};

subtest 'fresh emitted execution and reuse' => sub {
 is(scalar @modules, scalar @cases, 'every source has a standalone module');
 my $manifest = $scratch.'/modules.json';
 open my $file, '>:raw', $manifest or die $!;
 print {$file} JSON::PP->new->utf8->encode(\@modules) or die $!;
 close $file or die $!;
 my $child = q{
  use strict; use warnings; use JSON::PP ();
  open my $file,'<:raw',shift or die $!;
  my $modules=JSON::PP->new->utf8->decode(do {local $/;<$file>});close $file or die $!;
  my (@rows,$index);
  for my $row (@$modules) {
   open my $file,'<:encoding(UTF-8)',$row->{path} or die $!;
   my $source=do {local $/;<$file>};close $file or die $!;
   my $package='LinkedSpec::FreshEagerDiagnostic'.++$index;
   my $loaded=eval "package $package; $source; 1";
   my $failure=$loaded ? undef : "$@";
   my @calls;
   if ($loaded) {
    for (1..2) {
     my ($value,$error);my @events;my $input=$row->{input};
     my $ok=eval {no strict 'refs';$value=&{$package.'::Execute'}(\$input,
      {diagnostic_sink=>sub {push @events,$_[0]{message}}});1};
     $error="$@" unless $ok;
     push @calls,{value=>$value,error=>$error,events=>\@events};
    }
   }
   push @rows,{id=>$row->{id},load_error=>$failure,calls=>\@calls};
  }
  print JSON::PP->new->utf8->canonical->encode(\@rows);
 };
 my ($input, $output, $error); $error = gensym;
 my $pid = open3($input, $output, $error, $^X, '-Iperl', '-e', $child, $manifest);
 close $input;
 my $select = IO::Select->new($output, $error);
 my ($stdout, $stderr) = ('', '');
 my $stdout_fd = fileno($output);
 while ($select->count) {
  for my $handle ($select->can_read) {
   my $read = sysread($handle, my $chunk, 8192); die $! unless defined $read;
   if (!$read) {$select->remove($handle); close $handle; next}
   if (fileno($handle) == $stdout_fd) {$stdout .= $chunk} else {$stderr .= $chunk}
  }
 }
 waitpid($pid, 0);
 is($?, 0, 'fresh process succeeds');
 is($stderr, '', 'fresh process emits no warnings');
 my $rows = eval {JSON::PP->new->utf8->decode($stdout)};
 ok(ref($rows) eq 'ARRAY', 'fresh process returns observations') or diag $stdout;
 if (ref($rows) eq 'ARRAY') {
  is(scalar @$rows, scalar @cases, 'all actual modules are observed');
  my %by_id = map {$_->{id}=>$_} @$rows;
  for my $case (@cases) {
   my $row = $by_id{$case->{id}};
   ok(ref($row) eq 'HASH', $case->{id}.' is observed') or next;
   is($row->{load_error}, undef, $case->{id}.' loads independently');
   is_deeply($row->{calls}, [
    map {+{value=>$case->{value}, error=>undef, events=>$case->{events} // []}} 1..2
   ], $case->{id}.' has exact values/effects on two fresh-module calls');
  }
 }
};
done_testing();
