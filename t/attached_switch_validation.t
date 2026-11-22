use strict;
use warnings;
use utf8;
use Test::More;
use JSON::PP;
use FindBin;
use File::Spec;
use File::Path qw(make_path);
use File::Temp qw(tempdir);
use IPC::Open3 qw(open3);
use IO::Select;
use Symbol qw(gensym);
use lib "$FindBin::Bin/../perl";
use LinkedSpec ();
use LinkedSpec::ActionIR::AST ();

open my $fixture_file, '<:raw', "$FindBin::Bin/../dart/test/fixtures/attached_switch_contract.json" or die $!;
my $fixture;
{ local $/; $fixture = JSON::PP->new->utf8->decode(<$fixture_file>); }

sub source_for {
 my ($action) = @_;
 return "Top::\n /x/ -> Top { result = 0; $action; return(result) }\n";
}

sub marker_switch_separator_cases {
 my @rows;
 for my $separator (['semicolon', '; '], ['newline', "\n"]) {
  for my $case (['first', 'a', 0, 7], ['default', 'z', 0, 9], ['later', 'b', 1, 8]) {
   my ($name, $selector, $later_case, $expected) = @$case;
   my @statements = ('switch("'.$selector.'")', 'case("a")', 'result = 7');
   push @statements, 'case("b")', 'result = 8' if $later_case;
   push @statements, 'default()', 'result = 9', 'endswitch()';
   push @rows, [$separator->[0].'_'.$name,
    source_for(join($separator->[1], @statements)), $expected];
  }
 }
 return \@rows;
}

sub run_command {
 my (@command) = @_;
 my $error = gensym;
 my $pid = open3(my $input, my $output, $error, @command);
 close $input;
 my ($out_number, $err_number) = (fileno($output), fileno($error));
 my %bytes = ($out_number => '', $err_number => '');
 my $select = IO::Select->new($output, $error);
 while ($select->count) {
  for my $handle ($select->can_read) {
   my $length = sysread($handle, my $buffer, 65536);
   die "read child output: $!" unless defined $length;
   if ($length) { $bytes{fileno($handle)} .= $buffer }
   else { $select->remove($handle); close $handle }
  }
 }
 waitpid($pid, 0);
 return {status => $?, stdout => $bytes{$out_number}, stderr => $bytes{$err_number}};
}

for my $row (@{$fixture->{cases}}) {
 next unless $row->{reject};
 subtest "reject $row->{id} before execution" => sub {
  my $action = $row->{action};
  my $expected = $row->{reject};
  for my $surface (
   ['AST' => sub { LinkedSpec::ActionIR::AST::parse_action_expr($action) }],
   ['public lowering' => sub { LinkedSpec::call_spec_handler_subst('Top', $action) }],
  ) {
   my $ok = eval { $surface->[1]->(); 1 };
   my $error = $@;
   ok(!$ok, "$surface->[0] rejects malformed body");
   is(ref($error), 'LinkedSpec::ActionIR::AST::Parser::Diagnostic', "$surface->[0] typed parser error");
   my $data = ref($error) eq 'LinkedSpec::ActionIR::AST::Parser::Diagnostic' ? $error : {};
   is($data->{code}, $expected->{code}, "$surface->[0] exact code");
   is($data->{stage}, 'action_parse', "$surface->[0] exact stage");
   is_deeply($data->{source_span}, {start => $expected->{span}[0], end => $expected->{span}[1],
    unit => 'unicode_scalar', provenance => 'authored'}, "$surface->[0] exact authored span");
  }
  my $source = source_for($action);
  my $original = $source;
  my (%context, $parser);
  my $ok = eval { $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context); 1 };
  my $error = $@;
  ok(!$ok || !defined($parser), 'normal Get rejects at build boundary');
  ok($error || $context{last_error}, 'normal Get preserves a failure');
  is($source, $original, 'normal Get preserves authored input');
  my $emitted;
  $ok = eval { $emitted = LinkedSpec::emit_generated_source(\$source,
   source_identity => 'invalid-switch.spec'); 1 };
  $error = $@;
  ok(!$ok || !defined($emitted), 'emitter cannot publish malformed body');
 };
}

subtest 'nested branch, value and callable blocks validate their own marker scopes' => sub {
 for my $body (
  'case(1) { switch(2); default; result = 7; default; result = 9; endswitch() }',
  'case(1) { result = { switch(2); default; return(7); default; return(9); endswitch() } }',
  'case(1) { cb = {|| switch(2); default; return(7); default; return(9); endswitch() }; result = 7 }',
 ) {
  my $action = "switch(\"😀\") { $body }";
  my $ok = eval { LinkedSpec::ActionIR::AST::parse_action_expr($action); 1 };
  my $error = $@;
  ok(!$ok, 'nested duplicate default is rejected');
  is(ref($error) ? $error->{code} : undef, 'duplicate_switch_default', 'nested diagnostic is specific');
  is(ref($error) ? $error->{source_span}{start} : undef,
   rindex($action, 'default'), 'nested scalar offset remains in containing source');
  my $source = source_for($action);
  my $parser;
  $ok = eval { $parser = LinkedSpec::Get(\$source); 1 };
  ok(!$ok || !defined($parser), 'normal build rejects nested malformed scope');
 }
};

subtest 'marker carriers and explicit origins retain precise validation' => sub {
 for my $case (
  ['switch(1) { default {}; default; result = 9 }', 'duplicate_switch_default', 'default'],
  ['switch(1) { default; result = 4; endcase(); default {} }', 'duplicate_switch_default', 'default {}'],
  ['switch(1) { case(1, 2) { result = 7 } }', 'invalid_switch_branch', 'case(1, 2)'],
  ['switch(1) { case(1); switch(2); case(2); result = 7 }', 'invalid_switch_branch', 'switch(2)'],
 ) {
  my ($source, $code, $fragment) = @$case;
  my $ok = eval { LinkedSpec::ActionIR::AST::parse_action_expr($source, {base_start => 100}); 1 };
  my $error = $@;
  ok(!$ok, "$code rejects");
  is(ref($error) ? $error->{code} : undef, $code, 'specific code');
  my $start = 100 + rindex($source, $fragment);
  is_deeply(ref($error) ? $error->{source_span} : undef,
   {start => $start, end => $start + length($fragment), unit => 'unicode_scalar', provenance => 'authored'},
   'explicit source origin and exact fragment preserved');
 }
 for my $action (
  'switch(1) { switch(2); case(2); result = 6; default; result = 9; endswitch(); case(1) { result = 7 } default { result = 8 } }',
 ) {
  my $source = source_for($action);
  my %context;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context);
  ok(ref($parser) eq 'CODE', 'nested marker frame builds') or next;
  my $input = 'x';
  is($parser->(\$input), 7, 'nested marker frame remains independent');
  is($context{last_error}, undef, 'no handler failure');
 }
 my $literal = 'switch(1) { case(1) { cb = {|| return(missing()) }; result = 7 } }';
 ok(eval { LinkedSpec::ActionIR::AST::parse_action_expr($literal); 1 },
  'syntax validation retains deferred unknown-body syntax');
};

subtest 'attached branch assignments preserve deferred callable values' => sub {
 my $inert = '{|| return(missing()) }';
 my @cases = (
  ['selected', 'switch(1) { case(1) { cb = '.$inert.'; result = 7 } default { result = 9 } }', 7],
  ['unselected', 'cb = "kept"; switch(0) { case(1) { cb = '.$inert.'; result = 7 } default { result = 9 } }; result = [result, cb]', [9, 'kept']],
  ['nested', 'switch(1) { case(1) { switch(2) { case(2) { cb = '.$inert.'; result = 17 } } } }', 17],
  ['default', 'switch(0) { case(1) { result = 7 } default { cb = '.$inert.'; result = 19 } }', 19],
  ['set', 'switch(1) { case(1) { set(cb, '.$inert.'); result = 23 } }', 23],
  ['if', 'if(true) { cb = '.$inert.'; result = 29 }', 29],
  ['while', 'result = 0; while(num_lt(result, 1)) { cb = '.$inert.'; result = 1 }', 1],
  ['append', 'switch(1) { case(1) { items = []; items += '.$inert.'; result = count(items) } }', 1],
  ['hash', 'switch(1) { case(1) { slots = {}; slots["cb"] = '.$inert.'; result = slots["cb"] } }', LinkedSpec::ActionIR::AST::parse_action_expr($inert)],
  ['nested_write', 'switch(1) { case(1) { slots = {}; slots["items"][0] = '.$inert.'; result = slots["items"][0] } }', LinkedSpec::ActionIR::AST::parse_action_expr($inert)],
  ['invoke', 'value = 2; outer = 1; switch(1) { case(1) { cb = {|value| value = num_add(value, 1); return(num_add(value, outer)) }; outer = 4; result = cb(3) } }; result = [result, value, outer]', [8, 2, 4]],
 );
 my $serial = 0;
 for my $case (@cases) {
  my ($name, $action, $expected) = @$case;
  my $source = source_for($action);
  my %context;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context);
  ok(ref($parser) eq 'CODE', "$name builds") or next;
  my $input = 'x';
  is_deeply($parser->(\$input), $expected, "$name executes through normal Get");
  is($context{last_error}, undef, "$name no runtime compilation/dependency error");
  my $package = 'AttachedSwitchCallable::Generated'.++$serial;
  my $emitted = LinkedSpec::emit_generated_source(\$source, source_identity => "$name.spec");
  ok(eval("package $package; $emitted; 1"), "$name emitted source loads") or do { diag($@); next };
  no strict 'refs';
  for (1 .. 2) {
   $input = 'x';
   is_deeply(&{"${package}::Execute"}(\$input), $expected, "$name emitted reuse $_");
  }
 }
};

subtest 'complete valid body controls use normal and generated entry points' => sub {
 my %wanted = map { $_ => 1 } qw(case trailing_assignment leading_assignment interleaved_assignment
  default_before_case empty marker mixed nested first_match early_return implicit_mixed default_only);
 my $serial = 0;
 for my $row (@{$fixture->{cases}}) {
  next unless $wanted{$row->{id}};
  my $source = source_for($row->{action});
  my %context;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context);
  ok(ref($parser) eq 'CODE', "$row->{id} builds") or next;
  my $input = 'x';
  is($parser->(\$input), $row->{value}, "$row->{id} normal value");
  is($context{last_error}, undef, "$row->{id} no handler error");
  next unless $row->{id} =~ /\A(?:trailing_assignment|mixed|nested|default_before_case)\z/;
  my $package = 'AttachedSwitchValidation::Generated' . ++$serial;
  my $emitted = LinkedSpec::emit_generated_source(\$source, source_identity => "$row->{id}.spec");
  ok(eval("package $package; $emitted; 1"), "$row->{id} emitted source loads") or diag($@);
  no strict 'refs';
  for (1 .. 2) {
   $input = 'x';
   is(&{"${package}::Execute"}(\$input), $row->{value}, "$row->{id} emitted reuse $_");
  }
 }
};

subtest 'marker branch headers preserve newline statement separation' => sub {
 my $serial = 0;
 for my $case (@{marker_switch_separator_cases()}) {
  my ($name, $source, $expected) = @$case;
  my $original = $source;
  my %context;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context);
  is($source, $original, "$name preserves authored source");
  ok(ref($parser) eq 'CODE', "$name builds") or do {
   diag(JSON::PP->new->canonical->encode($context{last_error}));
   next;
  };
  my $input = 'x';
  is($parser->(\$input), $expected, "$name selects the intended branch");
  is($context{last_error}, undef, "$name has no handler error");
  my $package = 'MarkerSwitchSeparator::Generated'.++$serial;
  my $emitted = LinkedSpec::emit_generated_source(\$source, source_identity => "$name.spec");
  my $loaded = eval "package $package; $emitted; 1";
  ok($loaded, "$name emitted source loads") or do { diag($@); next };
  my $execute = $package->can('Execute');
  ok($execute, "$name exports Execute") or next;
  for (1 .. 2) {
   $input = 'x';
   is($execute->(\$input), $expected, "$name emitted reuse $_");
  }
 }
};

subtest 'fresh emitted modules and the normal file CLI preserve the boundary' => sub {
 my $root = File::Spec->rel2abs(File::Spec->catdir($FindBin::Bin, '..'));
 my $parent = File::Spec->catdir($root, '.linkedspec-data', 'scratch');
 make_path($parent);
 my $scratch = tempdir('perl-attached-switch-XXXXXX', DIR => $parent, CLEANUP => 1);
 my @modules;
 my %separator_sources = map { $_->[0] => $_->[1] } @{marker_switch_separator_cases()};
 for my $case (
  ['First', source_for('switch(1) { case(1) { cb = {|| return(missing()) }; result = 7 }; result = 8 }')],
  ['Second', source_for('switch(0) { case(1) { result = 7 } default { cb = {|n| return(num_add(n, outer)) }; outer = 40; result = cb(2) } }')],
  ['MarkerDefault', $separator_sources{newline_default}],
  ['MarkerLater', $separator_sources{newline_later}],
 ) {
  my ($name, $source) = @$case;
  my $emitted = LinkedSpec::emit_generated_source(\$source, source_identity => "$name.spec");
  my $file = File::Spec->catfile($scratch, "$name.pl");
  open my $out, '>:encoding(UTF-8)', $file or die $!;
  print {$out} "package SwitchValidation::$name;\n", $emitted;
  close $out or die $!;
  push @modules, $file;
 }
 my $runner = File::Spec->catfile($scratch, 'main.pl');
 open my $out, '>:raw', $runner or die $!;
 print {$out} <<'CHILD';
use strict;
use warnings;
use JSON::PP;
my ($first, $second, $marker_default, $marker_later) = @ARGV;
do $first;
die "first load: $@ $!" unless defined &SwitchValidation::First::Execute;
do $second;
die "second load: $@ $!" unless defined &SwitchValidation::Second::Execute;
do $marker_default;
die "marker default load: $@ $!" unless defined &SwitchValidation::MarkerDefault::Execute;
do $marker_later;
die "marker later load: $@ $!" unless defined &SwitchValidation::MarkerLater::Execute;
my @values;
for (1 .. 2) {
 my $input = 'x'; push @values, SwitchValidation::First::Execute(\$input);
 $input = 'x'; push @values, SwitchValidation::Second::Execute(\$input);
 $input = 'x'; push @values, SwitchValidation::MarkerDefault::Execute(\$input);
 $input = 'x'; push @values, SwitchValidation::MarkerLater::Execute(\$input);
}
print JSON::PP->new->encode(\@values);
CHILD
 close $out or die $!;
 my $process = run_command($^X, '-I', File::Spec->catdir($root, 'perl'), $runner, @modules);
 is($process->{status}, 0, 'fresh child loads actual emitted files') or diag($process->{stderr});
 is($process->{stderr}, '', 'emitted execution has quiet stderr');
 is_deeply(eval {JSON::PP->new->decode($process->{stdout})}, [8, 42, 9, 8, 8, 42, 9, 8], 'distinct modules retain values on reuse');
 for my $case (
  ['valid', 'switch(1) { case(1) { cb = {|| return(missing()) }; result = 7 }; result = 8 }', 0],
  ['invalid', 'print("SHOULD_NOT_RUN"); switch(1) { default {} default {} }', 1],
 ) {
  my ($name, $action, $status) = @$case;
  my $file = File::Spec->catfile($scratch, "$name.spec");
  open my $spec, '>:encoding(UTF-8)', $file or die $!;
  print {$spec} source_for($action);
  close $spec or die $!;
  my $result = run_command($^X, File::Spec->catfile($root, 'bin', 'linkedspec'),
   '--spec-file', $file, '--input', 'x');
  is($result->{status} >> 8, $status, "$name ordinary CLI status");
  if ($status) {
   is($result->{stdout}, '', 'invalid CLI produces neither action effect nor result');
   like($result->{stderr}, qr/parser compilation failed/, 'invalid CLI reports compile phase');
  } else {
   is_deeply(eval {JSON::PP->new->decode($result->{stdout})}, 8, 'valid CLI result');
   is($result->{stderr}, '', 'valid CLI quiet stderr');
  }
 }
};

done_testing;
