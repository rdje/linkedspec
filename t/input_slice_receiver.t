use strict;
use warnings;
use Test::More;
use JSON::PP ();
use LinkedSpec ();

open my $fixture, '<:raw', 'tests/fixtures/input_slice_receiver_cases.json' or die $!;
my $cases = JSON::PP->new->utf8->decode(do { local $/; <$fixture> });
close $fixture or die $!;

sub observe {
 my ($action) = @_;
 my $source = "Top::\n -> Done { $action }\n\nDone:\n /x/\n".$cases->{rules};
 my (%context, $descriptor, $emitted, $lowering, $value, $error);
 my @events;
 my ($stdout, $stderr) = ('', '');
 {
  local *STDOUT; open STDOUT, '>', \$stdout or die $!;
  local *STDERR; open STDERR, '>', \$stderr or die $!;
  my $ok = eval {
   $lowering = LinkedSpec::call_spec_handler_subst('Top', $action);
   $descriptor = LinkedSpec::Get(\$source, return_descriptor=>1);
   my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref=>\%context,
    dump_parser_source=>1, parser_source_ref=>\$emitted);
   die 'public parser did not build' unless ref($parser) eq 'CODE';
   my $input = 'xabc';
   $value = $parser->(\$input, {diagnostic_sink=>sub {push @events, $_[0]{message}}});
   1;
  };
  $error = $@ unless $ok;
 }
 my $meta = ref($descriptor) eq 'HASH'
  ? $descriptor->{spec}{Top}{meta}{action_rewriter} : {};
 return {value=>$value, error=>$error, context=>\%context, meta=>$meta,
  lowering=>$lowering, emitted=>$emitted, output=>join('', @events),
  stdout=>$stdout, stderr=>$stderr};
}

sub quiet_execution {
 my ($row) = @_;
 is($row->{error}, undef, 'no thrown host error');
 is($row->{context}{last_error}, undef, 'no handler compile/eval error');
 is($row->{stdout}, '', 'no host stdout');
 is($row->{stderr}, '', 'no host stderr');
}

for my $case (@{$cases->{valid}}) {
 subtest "valid $case->{id}" => sub {
  my $row = observe('return('.$case->{expression}.')');
  quiet_execution($row);
  is($row->{value}, $case->{expected}, 'literal expected value');
  is($row->{output}, $case->{output} // '', 'effects occur once in order');
  is(!!$row->{meta}{language_agnostic_action_ir_ready},
   exists($case->{ready}) ? !!$case->{ready} : 1, 'current readiness boundary');
  is($row->{meta}{raw_perl_dependency_count}, 0, 'no raw dependency');
  is_deeply($row->{meta}{unresolved_helpers}, $case->{unresolved} // [],
   'current quoted-data diagnostic limitation is explicit');
 };
}
for my $case (@{$cases->{invalid}}) {
 subtest "unsupported receiver $case->{id}" => sub {
  my $row = observe('return('.$case->{expression}.')');
  quiet_execution($row);
  is($row->{value}, undef, 'existing unsupported expression yields undef locally');
  is($row->{output}, '', 'receiver, operands and chain effects do not execute');
  ok(!$row->{meta}{language_agnostic_action_ir_ready}, 'unsupported receiver is unready');
  is($row->{meta}{raw_perl_dependency_count}, $case->{raw_dependencies} // 0,
   'raw source presence remains disclosed without executing it');
  is_deeply($row->{meta}{unresolved_helpers}, ['input_slice'], 'descriptor names unsupported helper');
  like($row->{lowering} // '', qr/LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER:input_slice/,
   'standalone lowering uses established marker');
  like($row->{emitted} // '', qr/LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER:input_slice/,
   'actual public handler contains the marker');
  unlike($row->{emitted} // '', qr/SourceLocation::Runtime::source_slice_text/,
   'receiver call never becomes a free source-slice helper');
 };
}
subtest 'unreached receiver preserves lazy control evaluation' => sub {
 my $row = observe($cases->{unreached}{action});
 quiet_execution($row);
 is($row->{value}, $cases->{unreached}{expected}, 'unselected branch stays unexecuted');
 is($row->{output}, '', 'unreached receiver and operands are silent');
 ok(!$row->{meta}{language_agnostic_action_ir_ready}, 'descriptor still discloses source presence');
 is_deeply($row->{meta}{unresolved_helpers}, ['input_slice'], 'unreached unsupported helper is disclosed');
};
for my $case (@{$cases->{raw_perl}}) {
 subtest "raw compatibility $case->{id}" => sub {
  my $row = observe($case->{action});
  quiet_execution($row);
  is($row->{value}, $case->{expected}, 'explicit host concatenation remains compatible');
  is($row->{output}, '', 'no output effects');
  ok(!$row->{meta}{language_agnostic_action_ir_ready}, 'raw compatibility remains unready');
  cmp_ok($row->{meta}{raw_perl_dependency_count}, '>', 0, 'raw source remains disclosed');
  is_deeply($row->{meta}{unresolved_helpers}, [], 'not reclassified as a typed receiver');
 };
}
done_testing();
