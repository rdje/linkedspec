# DART-STARTUP-READING.2.17.3: real post-AST carriers, no synthetic outcomes.
use strict;
use warnings;
use utf8;
use JSON::PP ();
use LinkedSpec ();
use LinkedSpec::StagedASTEnrichment ();
use LinkedSpec::StagedASTEnrichmentRuntime ();
use LinkedSpec::StagedParseJob ();

my $json = JSON::PP->new->canonical(1)->utf8(1)->allow_nonref(1);
sub read_json {
 open my $file, '<:raw', $_[0] or die "$_[0]: $!";
 local $/; return $json->decode(<$file>);
}
sub copy { return $json->decode($json->encode($_[0])) }
my ($fixture, $contract) = map { read_json($_) } @ARGV;
# Match the documented machine-readable primary adapter trace policy.
LinkedSpec::configure_trace(trace_level => -1, trace_log_file => '', trace_log_mode => 'route', trace_emoji => 0);
my %carriers;
for my $policy (qw(keep_text diagnostic_node fail)) {
 my $source = $fixture->{spec_template};
 $source =~ s/\@FAILURE_POLICY\@/$policy/g;
 my (%native_ctx, %normalized_ctx);
 my $native = LinkedSpec::Get(\$source, runtime_ctx_ref => \%native_ctx);
 die $json->encode($native_ctx{last_error} // {}) unless ref($native) eq 'CODE';
 my $descriptor = LinkedSpec::Get(\$source, return_descriptor => 1, runtime_ctx_ref => \%normalized_ctx);
 die $json->encode($normalized_ctx{last_error} // {}) unless ref($descriptor) eq 'HASH';
 my $emitted = LinkedSpec::emit_generated_source(\$source,
  source_identity => 'staged-diagnostic-carriers/perl-' . $policy . '.spec');
 die 'missing emitted carrier' unless defined($emitted) && length($emitted);
 my $load = sub {
  my ($suffix) = @_;
  my $package = 'LinkedSpec::DiagnosticBudgetCarrier::' . $policy . '::' . $suffix;
  my $ok = eval "package $package; $emitted; 1";
  die $@ unless $ok;
  no strict 'refs';
  return {
   execute => *{"${package}::Execute"}{CODE},
   plan => *{"${package}::LinkedSpecGeneratedPlan"}{CODE},
   validate_plan => *{"${package}::ValidateGeneratedPlan"}{CODE},
  };
 };
 my $generated = $load->('GeneratedPlan');
 my $independent = $load->('IndependentlyLoaded');
 die 'invalid generated plan' unless $generated->{validate_plan}->($generated->{plan}->());
 $carriers{$policy} = {
  native => sub { return $native->($_[0], $_[1]) },
  normalized_reconstructed => sub {
   my ($input, $options) = @_;
   return LinkedSpec::StagedASTEnrichmentRuntime::with_invocation($descriptor, $input, $options, sub {
    return $descriptor->{spec}{Top}{handler}->($descriptor, $input, {});
   });
  },
  generated_plan => sub { return $generated->{execute}->($_[0], $_[1]) },
  independently_loaded_emitted => sub { return $independent->{execute}->($_[0], $_[1]) },
 };
}
LinkedSpec::configure_trace(trace_level => -1, trace_log_file => '', trace_log_mode => 'route', trace_emoji => 0);
for my $row (@{$fixture->{cases}}) {
 for my $carrier (qw(native normalized_reconstructed generated_plan independently_loaded_emitted)) {
  my ($calls, $active_input) = (0, undef);
  my @requests;
  my $snapshot = copy($contract->{resolution_snapshot});
  push @{$snapshot->{aliases}}, {
   declaring_spec_id => $fixture->{declaring_spec_id},
   authored_id => $fixture->{parser_selector}, resolved_spec_id => 'registry:expr-v2',
  };
  my $child_marker = sub {
   my $span = {start => 1, end => 2};
   return LinkedSpec::StagedParseJob::construct_marker($active_input,
    {match_span => $span, match_spans => [$span]}, undef, 'diagnostic-carrier:child',
    $json->encode({text_plan => {kind => 'direct_span', source => 'entry_text'}, options => {
     node_kind => 'expression', payload_kind => 'embedded_expression',
     spec => $fixture->{parser_selector}, top => 'Expr', result_policy => 'replace_marker',
     on_error => $row->{failure_policy},
    }}));
  };
  for my $entry (@{$snapshot->{entries}}) {
   $entry->{ceilings}{max_diagnostic_bytes} = $row->{entry_bytes}
    if exists($row->{entry_bytes}) && $entry->{resolved_spec_id} eq 'registry:expr-v2';
   $entry->{compiled_authority} = sub {
    my ($request) = @_;
    ++$calls;
    push @requests, copy({depth => $request->{stage_depth}, path => $request->{parent_ast_path},
     effective_bytes => $request->{effective}{max_diagnostic_bytes}, text => $request->{text}});
    my $right = $json->encode($request->{parent_ast_path}) eq '[1]';
    return 'ok' if $row->{behavior} eq 'right_success' && $right;
    return $child_marker->() if $row->{behavior} eq 'right_marker' && $right && $request->{stage_depth} == 1;
    die {code => $fixture->{failure}{code},
     detail => $fixture->{failure}{detail} x $fixture->{failure}{repeat}};
   };
  }
  my $options = {
   staged_ast_enrichment => {
    snapshot => $snapshot, declaring_spec_id => $fixture->{declaring_spec_id},
    caller_capabilities => [qw(staged-parse-job-v2 structured-result-v1 typed-source-location-v1 xml-v1 yaml-v1)],
    caller_policy_modes => [qw(append_child diagnostic_node fail keep_text replace_field replace_marker sibling_field trace)],
    caller_ceilings => {source_detail => 'text', max_steps => 200, max_result_nodes => 128,
     max_diagnostic_bytes => $row->{caller_bytes}},
    required_source_detail => 'identity',
    required_versions => {spec_language_version => 2, helper_contract_version => 'actionir-v3', staged_contract_version => 2},
    cancellation_token => 'diagnostic-carrier', cancelled => sub { 0 }, clock => sub { 0 },
    deadline => 100, remaining_steps => 100, required_steps => 1, max_depth => 4, max_calls => 10,
   },
  };
  for my $run (1 .. $fixture->{runs}) {
   my $input = $fixture->{input};
   $active_input = \$input;
   my ($before_calls, $before_requests) = ($calls, scalar(@requests));
   my $record = {backend => 'perl', carrier => $carrier, id => $row->{id}, run => $run};
   my $ok = eval { $record->{result} = $carriers{$row->{failure_policy}}{$carrier}->($active_input, $options); 1 };
   if (!$ok) {
    my $error = $@;
    if (LinkedSpec::StagedASTEnrichment::is_error($error)) { $record->{error_record} = {%$error} }
    else { $record->{error_text} = "$error" }
   }
   $record->{callbacks} = $calls - $before_calls;
   $record->{requests} = [@requests[$before_requests .. $#requests]];
   $record->{input_unchanged} = $input eq $fixture->{input} ? JSON::PP::true : JSON::PP::false;
   print $json->encode($record), "\n";
  }
 }
}
