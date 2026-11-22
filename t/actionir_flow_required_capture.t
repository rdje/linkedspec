use strict;
use warnings;
use Test::More;
use JSON::PP ();
use lib 't/lib';
use LinkedSpecTest::FactoryHistory ();
use IPC::Open3 ();
use IO::Select ();
use Symbol qw(gensym);

my $history = LinkedSpecTest::FactoryHistory->new('flow_required');
my $captured = $history->captured;
my $instrument = 't/actionir_flow_required_native.pl';

sub run_native {
 my (@command) = @_;
 my $error = gensym;
 my $pid = IPC::Open3::open3(my $input, my $output, $error, @command);
 close $input;
 my $out_number = fileno($output);
 my $err_number = fileno($error);
 my %bytes = ($out_number => '', $err_number => '');
 my $select = IO::Select->new($output, $error);
 while ($select->count) {
  for my $handle ($select->can_read) {
   my $length = sysread($handle, my $buffer, 65536);
   die "cannot read native diagnostic channel: $!" unless defined $length;
   if ($length) { $bytes{fileno($handle)} .= $buffer }
   else { $select->remove($handle); close $handle }
  }
 }
 waitpid($pid, 0);
 my $status = $?;
 return {returncode => ($status & 127) ? 128 + ($status & 127) : $status >> 8,
         stdout => $bytes{$out_number}, stderr => $bytes{$err_number}};
}

my $controls = run_native('bash', 'tools/run_python_project_data.sh',
 'tools/factory_history.py', 'flow_required', '--self-test');
is($controls->{returncode}, 0, 'source-bound coordinate controls pass');
is($controls->{stderr}, '', 'coordinate controls remain quiet');
like($controls->{stdout}, qr/two exact callback controls PASS\n\z/,
 'changed statements, changed routines and both exact factory wrappers are checked');
my $unmapped = eval { $history->original_line('perl/LinkedSpec/ActionIR/FlowExpr.pm', 999999) };
like($@, qr/no unchanged factory statement/, 'unmapped diagnostics fail rather than losing coordinates');
is_deeply($history->original_coordinates({value => 'at perl/LinkedSpec/ActionIR/FlowExpr.pm line 999999'}),
 {value => 'at perl/LinkedSpec/ActionIR/FlowExpr.pm line 999999'}, 'ordinary values are never coordinate-normalized');

for my $selection ([warm => 1], [cold => 3]) {
 my ($mode, $index) = @$selection;
 my @command = ($^X, '-Iperl', $instrument, $mode eq 'cold' ? ('cold') : ());
 my $process = run_native(@command);
 is($process->{returncode}, 0, "$mode actual diagnostic completes");
 is($process->{stderr}, '', "$mode diagnostic keeps its complete quiet stderr channel");
 my $actual = eval {JSON::PP->new->decode($process->{stdout})};
 BAIL_OUT("$mode native diagnostic did not return complete JSON") unless ref($actual) eq 'HASH';
 $actual = $history->original_coordinates($actual);
 my $original = $captured->[$index]{observation};
 is_deeply([map {$_->{label}} @{$actual->{rows}}],
  [map {$_->{label}} @{$original->{rows}}], "$mode complete original row order and population");
 my %original = map {$_->{label} => $_} @{$original->{rows}};
 is(scalar(keys %original), scalar(@{$original->{rows}}), "$mode original labels are unique");
 is($actual->{emission_loaded}, $mode eq 'cold' ? 0 : 1, "$mode keeps native emission-channel loading");
 is($actual->{trace_loaded}, 0, "$mode keeps Trace lazy");
 for my $row (@{$actual->{rows}}) {
  my $label = $row->{label};
  my $expected = $original{$label}{native};
  if ($label eq 'effect/defined/parse_method_function_expr/undefined') {
   # The accepted literal-predicate repair lowers all values after a rejected
   # direct access, including values whose function parser returns undef.
   # Preserve the historical row and author only that contract's exact delta.
   is($expected->{result}, 'custom()', "$mode historical parser-undefined fallback is retained");
   is_deeply([map {$_->{key}} @{$expected->{calls}}],
    [qw(trim_action_ir_value lower_direct_nested_access_value_expr parse_method_function_expr)],
    "$mode original callback sequence is retained before value-lowering calibration");
   $expected = {%$expected, result => 'VALUE', calls => [@{$expected->{calls}}, {
    key => 'lower_method_value_expr', number => 1, context => 'scalar', args => ['custom()'],
    incoming_error => 'caller-error', first_readonly => 0, first_is_caller_slot => 0,
    first_is_argument_array => 0,
   }]};
  }
  is_deeply($row->{native}, $expected,
   "$mode/$label preserves complete native arguments/context/maps/values/effects/errors");
  next if $mode eq 'cold';
  my $options = $row->{options};
  my @expected = map { +{
   key => $_->{key}, number => $_->{number}, actual_callback => 1,
   eligible => $options->{known} && $_->{key} eq ($options->{key} // '') ? 1 : 0,
  } } @{$row->{authority}{calls}};
  is_deeply($row->{authority}{calls}, \@expected,
   "$label captures each actual callback independently with only its own registration");
  is($row->{authority}{parent_packet}, 0,
   "$label cannot lend a dependency publication to its enclosing callback");
  is($row->{authority}{child_packets}, $label eq 'retained-child/1' ? 1 : 0,
   "$label retains only an actually registered matching child's own packet");
 }
}
done_testing;
