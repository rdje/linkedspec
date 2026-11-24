use strict;
use warnings;
use Test::More;
use JSON::PP ();
use LinkedSpec ();

open my $fixture, '<:raw', 'tests/fixtures/input_slice_arity_cases.json' or die $!;
my $cases = JSON::PP->new->utf8->decode(do { local $/; <$fixture> });
close $fixture;

sub compiled_table_lowering {
 my ($lowering) = @_;
 # Get's table holds coderefs; the standalone probe uses descriptor slots.
 $lowering =~ s/(\$\$descr\{spec\}\{(?:SliceStart|SliceWidth|SliceExtra|SliceSuffix)\})\{handler\}/$1/g
  if defined($lowering);
 return $lowering;
}

sub observe {
 my ($case) = @_;
 my $expression = $case->{expression};
 my $source = "Top::\n -> Done { return($expression) }\n\nDone:\n /x/\n".$cases->{rules};
 my (%context, $emitted, $lowering, $value, $error);
 my @events;
 my ($stdout, $stderr) = ('', '');
 {
  local *STDOUT; open STDOUT, '>', \$stdout or die $!;
  local *STDERR; open STDERR, '>', \$stderr or die $!;
  my $ok = eval {
   $lowering = LinkedSpec::call_spec_handler_subst('Top', "return($expression)");
   my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context,
    dump_parser_source => 1, parser_source_ref => \$emitted);
   die 'Get did not build a parser' unless ref($parser) eq 'CODE';
   my $input = $case->{input} // 'xabc';
   $value = $parser->(\$input,
    {diagnostic_sink => sub { push @events, $_[0]{message} }});
   1;
  };
  $error = $@ unless $ok;
 }
 return {value => $value, error => $error, context => \%context,
  lowering => $lowering, emitted => $emitted, stdout => $stdout, stderr => $stderr,
  output => join('', @events)};
}

for my $case (@{$cases->{valid}}) {
 subtest "valid $case->{id}" => sub {
  my $row = observe($case);
  ok(!defined($row->{error}), 'public parser has no thrown error') or diag($row->{error});
  is($row->{context}{last_error}, undef, 'no handler error');
  is($row->{value}, $case->{expected}, 'literal expected text');
  is($row->{output}, $case->{output} // '', 'operand effects occur once in order');
  is($row->{stdout}, '', 'no host output');
  is($row->{stderr}, '', 'no producer stderr');
  my $compiled_lowering = compiled_table_lowering($row->{lowering});
  ok(defined($row->{emitted}) && defined($compiled_lowering)
   && index($row->{emitted}, $compiled_lowering) >= 0, 'context-adjusted lowering is in the actual handler');
 };
}
for my $case (@{$cases->{invalid}}) {
 subtest "invalid $case->{id}" => sub {
  my $row = observe($case);
  my $error = $row->{error};
  isa_ok($error, 'LinkedSpec::RuntimeDiagnosticOutput::Error');
  if (ref($error) eq 'LinkedSpec::RuntimeDiagnosticOutput::Error') {
   is($error->{code}, 'helper_arity_mismatch', 'typed diagnostic code');
   is($error->{helper_name}, 'input_slice', 'helper identity');
   is($error->{actual_arity}, $case->{actual_arity}, 'positional count');
   is($error->{expected_arity}, 'exactly 2 positional arguments', 'required signature');
   is($error->{arguments_evaluated}, 0, 'no operand evaluation');
   is($error->{rule_label}, 'Top', 'rule attribution');
  }
  is($row->{output}, '', 'no operand events');
  is($row->{stdout}, '', 'no operand or fallback diagnostic output');
  is($row->{stderr}, '', 'no handler compilation warnings');
  my $context_error = $row->{context}{last_error};
  unlike(ref($context_error) eq 'HASH' ? ($context_error->{detail} // '') : '', qr/Undefined subroutine|syntax error/,
   'no raw helper fallback');
  like($row->{lowering} // '', qr/helper_arity_mismatch/, 'typed preflight is lowered');
  my $compiled_lowering = compiled_table_lowering($row->{lowering});
  ok(defined($row->{emitted}) && defined($compiled_lowering)
   && index($row->{emitted}, $compiled_lowering) >= 0, 'preflight is in the actual handler');
 };
}
done_testing();
