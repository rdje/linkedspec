#!/usr/bin/env perl
use strict;
use warnings;
use utf8;

use Digest::SHA qw(sha256_hex);
use Encode qw(encode);
use File::Spec;
use File::Temp qw(tempdir);
use FindBin qw($Bin);
use JSON::PP ();
use Scalar::Util qw(refaddr);
use Test::More;

use lib "$Bin/../perl";
use LinkedSpec;
use LinkedSpec::SpecLoader ();
use LinkedSpec::Trace ();

my $JSON = JSON::PP->new->canonical(1)->utf8(1);
my $ROOT = File::Spec->rel2abs(File::Spec->catdir($Bin, '..'));
my $CONTRACT_ID = 'linkedspec-semantic-execution-observation-v1';
my $generated_package_counter = 0;

sub read_bytes {
 my ($path) = @_;
 open my $fh, '<:raw', $path or die "cannot read $path: $!";
 local $/;
 my $bytes = <$fh>;
 close $fh or die "cannot close $path: $!";
 return $bytes
}

sub read_json {
 my ($path) = @_;
 return $JSON->decode(read_bytes($path))
}

sub clone_plain {
 my ($value) = @_;
 return $JSON->decode($JSON->encode($value))
}

sub canonical_digest {
 my ($value) = @_;
 return sha256_hex($JSON->encode($value))
}

sub write_bytes {
 my ($path, $bytes) = @_;
 open my $fh, '>:raw', $path or die "cannot write $path: $!";
 print {$fh} $bytes;
 close $fh or die "cannot close $path: $!";
 return $path
}

sub load_generated_source {
 my ($source, $suffix) = @_;
 my $package = 'LinkedSpec::SemanticRuntimeGenerated::'
  . ++$generated_package_counter . $suffix;
 my $loaded = eval "package $package;\n$source\n1;";
 my $error = $@;
 ok($loaded, "$suffix generated source loads independently") or diag($error);
 no strict 'refs';
 return {
  execute => *{"${package}::Execute"}{CODE},
  execute_with_trace => *{"${package}::ExecuteWithTrace"}{CODE},
  get => *{"${package}::Get"}{CODE},
  metadata => *{"${package}::LinkedSpecGeneratedMetadata"}{CODE},
  plan => *{"${package}::LinkedSpecGeneratedPlan"}{CODE},
  validate_plan => *{"${package}::ValidateGeneratedPlan"}{CODE},
 }
}

sub event_rows {
 my ($events) = @_;
 return [map { +{%$_} } @$events]
}

sub normalized_trace {
 my ($trace) = @_;
 $trace =~ s/\A\x{FEFF}//;
 $trace =~ s/\[20\d\d-\d\d-\d\d \d\d:\d\d:\d\d\]//g;
 return $trace
}

sub shape_kinds {
 my ($shape) = @_;
 my @kinds = ($shape->{kind});
 push @kinds, $shape->{element}{kind} if defined $shape->{element};
 return \@kinds
}

my $contract = read_json(File::Spec->catfile(
 $ROOT,
 qw(capability_conformance semantic_introspection_contract.json),
));
my ($runtime_case) = grep { $_->{id} eq 'runtime_events' } @{$contract->{query_cases}};
ok($runtime_case, 'canonical runtime query case exists');

my $source_path = File::Spec->catfile(
 $ROOT,
 qw(capability_conformance semantic_introspection runtime.spec),
);
my $input_path = File::Spec->catfile(
 $ROOT,
 qw(capability_conformance semantic_introspection runtime.input),
);
my $source = read_bytes($source_path);
my $canonical_input = read_bytes($input_path);
is($canonical_input, "ab\n", 'canonical runtime input bytes are exact');

my $base_index = LinkedSpec::semantic_index(
 \$source,
 logical_name => 'runtime.spec',
 source_detail_ceiling => 'text',
);
isa_ok($base_index, 'LinkedSpec::SemanticIndex', 'runtime source builds a native semantic index');

my $captured_source = '';
my $direct_parser = LinkedSpec::Get(
 \$source,
 dump_parser_source => 1,
 parser_source_ref => \$captured_source,
 generated_source_identity => 'semantic-introspection/runtime.spec',
);
ok(ref($direct_parser) eq 'CODE', 'runtime source builds a direct parser');
my $emitted_source = LinkedSpec::emit_generated_source(
 \$source,
 source_identity => 'semantic-introspection/runtime.spec',
);
is($captured_source, $emitted_source, 'captured and public emitted generated source are byte-identical');

my $scratch = tempdir('linkedspec-semantic-runtime-XXXXXX', TMPDIR => 1, CLEANUP => 1);
my $loaded_path = write_bytes(File::Spec->catfile($scratch, 'runtime.spec'), $source);
my $loaded_parser = LinkedSpec::get_parser($loaded_path);
ok(ref($loaded_parser) eq 'CODE', 'runtime source builds through the loaded-spec route');
my $loader_result = LinkedSpec::SpecLoader::load_and_compile_spec(
 LinkedSpec::SpecLoader::path_request('runtime.spec'),
 LinkedSpec::SpecLoader::load_options(cwd => $scratch),
);
ok(ref($loader_result->compiled) eq 'CODE', 'portable spec loader exposes the compiled route');

my $captured_generated = load_generated_source($captured_source, 'Captured');
my $emitted_generated = load_generated_source($emitted_source, 'Emitted');
my $reconstructed_plan = $emitted_generated->{plan}->();
is_deeply(
 $reconstructed_plan,
 [{label => 'Top', family => 'rep_acode'}],
 'generated source reconstructs the exact validated plan',
);
ok(
 $emitted_generated->{validate_plan}->($reconstructed_plan),
 'reconstructed generated plan validates before execution',
);

my @expected_events = (
 {
  contract_id => $CONTRACT_ID,
  event_kind => 'regex_slot_selected',
  rule_label => 'Top',
  target_rule => 'Top',
  regex_index => 0,
  position => 1,
  input_identity => undef,
  status => undef,
 },
 {
  contract_id => $CONTRACT_ID,
  event_kind => 'regex_slot_selected',
  rule_label => 'Top',
  target_rule => 'Top',
  regex_index => 1,
  position => 2,
  input_identity => undef,
  status => undef,
 },
 {
  contract_id => $CONTRACT_ID,
  event_kind => 'rule_result',
  rule_label => 'Top',
  target_rule => undef,
  regex_index => undef,
  position => 2,
  input_identity => 'input:sha256:' . sha256_hex($canonical_input),
  status => 'succeeded',
 },
);

my @routes = (
 [direct => sub { $direct_parser->(@_) }],
 [loaded_spec => sub { $loaded_parser->(@_) }],
 [spec_loader => sub { $loader_result->compiled->(@_) }],
 [captured_generated_direct => sub { $captured_generated->{execute}->(@_) }],
 [captured_generated_get => sub { $captured_generated->{get}->(@_) }],
 [loaded_generated_direct => sub { $emitted_generated->{execute}->(@_) }],
 [loaded_generated_traced => sub {
  my ($input_ref, $options) = @_;
  return $emitted_generated->{execute_with_trace}->(
   $input_ref,
   {trace_level => 'none'},
   $options,
  )
 }],
 [reconstructed_plan => sub {
  my ($input_ref, $options) = @_;
  $emitted_generated->{validate_plan}->($reconstructed_plan);
  return $emitted_generated->{execute}->($input_ref, $options)
 }],
);

my @route_observations;
foreach my $route (@routes) {
 my ($name, $callback) = @$route;
 my @events;
 my $input = $canonical_input;
 my $result = $callback->(
  \$input,
  {semantic_observation_sink => sub { push @events, $_[0] }},
 );
 is_deeply($result, ['A', 'B'], "$name observer preserves the exact parser result");
 is($input, $canonical_input, "$name observer preserves the exact input bytes");
 is(pos($input), 2, "$name observer preserves the final cursor");
 is_deeply(event_rows(\@events), \@expected_events, "$name emits the exact typed observation sequence");
 ok(
  !(grep { ref($_) ne 'LinkedSpec::RuntimeSemanticObservationEvent' } @events),
  "$name delivers only native typed observation events",
 );
 push @route_observations, [$name, \@events];
}

ok(
 $base_index->can('with_execution_observation'),
 'opaque native index can derive a runtime snapshot from a completed observation',
);
if ($base_index->can('with_execution_observation')) {
 my $base_response = $base_index->query(clone_plain($runtime_case->{request}));
 ok(!$base_response->{snapshot}{has_execution}, 'base index remains static after caller capture');
 is_deeply($base_response->{records}, [], 'base index does not acquire caller observation records');

 foreach my $route (@route_observations) {
  my ($name, $events) = @$route;
  next unless @$events == @expected_events;
  my $runtime_index = $base_index->with_execution_observation($events);
  isa_ok($runtime_index, 'LinkedSpec::SemanticIndex', "$name derives the same opaque index type");
  isnt(refaddr($runtime_index), refaddr($base_index), "$name derives a new immutable index object");
  my $response = $runtime_index->query(clone_plain($runtime_case->{request}));
  ok($response->{snapshot}{has_execution}, "$name runtime snapshot advertises execution");
  is_deeply(
   [map { $_->{id} } @{$response->{records}}],
   $runtime_case->{expected}{record_ids},
   "$name runtime record ids are exact",
  );
  is(canonical_digest($response), $runtime_case->{expected}{response_sha256}, "$name exact runtime response digest matches");

  $events->[0]{position} = 999;
  $response->{records}[0]{facts}{status} = 'mutated';
  is(
   canonical_digest($runtime_index->query(clone_plain($runtime_case->{request}))),
   $runtime_case->{expected}{response_sha256},
   "$name caller mutations cannot alter the derived snapshot",
  );
  $events->[0]{position} = 1;
 }
}

subtest 'derived queries never execute and malformed observations fail structurally' => sub {
 return pass('runtime derivation unavailable in RED state')
  unless $base_index->can('with_execution_observation');
 my @valid_events;
 my $input = $canonical_input;
 is_deeply(
  $direct_parser->(
   \$input,
   {semantic_observation_sink => sub { push @valid_events, $_[0] }},
  ),
  ['A', 'B'],
  'fresh completed observation is available for validation cases',
 );
 my $runtime_index = $base_index->with_execution_observation(\@valid_events);
 my $response;
 {
  no warnings qw(redefine once);
  local *LinkedSpec::Runtime::run_get = sub { die "derived query attempted execution\n" };
  $response = $runtime_index->query(clone_plain($runtime_case->{request}));
 }
 is(
  canonical_digest($response),
  $runtime_case->{expected}{response_sha256},
  'derived query remains exact when parser execution is unavailable',
 );

 my @plain_events = @{event_rows(\@valid_events)};
 my @missing_final = @valid_events[0, 1];
 my @foreign_slot = @valid_events;
 $foreign_slot[0] = bless {%{$valid_events[0]}, target_rule => 'Missing'}, ref($valid_events[0]);
 my @cases = (
  [empty => []],
  [non_native => \@plain_events],
  [missing_final => \@missing_final],
  [foreign_slot => \@foreign_slot],
 );
 foreach my $case (@cases) {
  my ($name, $observation) = @$case;
  my $ok = eval {
   $base_index->with_execution_observation($observation);
   1
  };
  my $caught = $@;
  ok(!$ok, "$name observation is rejected");
  isa_ok($caught, 'LinkedSpec::SemanticIndex::Error', "$name observation returns a typed index error");
  is(
   ref($caught) && $caught->can('code') ? $caught->code : undef,
   'semantic_index_invalid_observation',
   "$name observation uses the stable error code",
  );
 }
};

subtest 'observer failures preserve exact identity at slot and final-result delivery' => sub {
 {
  package LinkedSpec::SemanticObservationFailureProbe;
  sub new { return bless {id => $_[1]}, $_[0] }
 }
 foreach my $route (
  [direct_slot => $direct_parser, 'regex_slot_selected'],
  [direct_result => $direct_parser, 'rule_result'],
  [generated_slot => $emitted_generated->{execute}, 'regex_slot_selected'],
  [generated_result => $emitted_generated->{execute}, 'rule_result'],
 ) {
  my ($name, $callback, $failure_kind) = @$route;
  my $failure = LinkedSpec::SemanticObservationFailureProbe->new($name);
  my @events;
  my $input = $canonical_input;
  my $ok = eval {
   $callback->(
    \$input,
    {semantic_observation_sink => sub {
     my ($event) = @_;
     push @events, $event;
     die $failure if ($event->{event_kind} // '') eq $failure_kind;
    }},
   );
   1
  };
  my $caught = $@;
  ok(!$ok, "$name observer failure aborts synchronously");
  is(refaddr($caught), refaddr($failure), "$name observer failure preserves exact identity");
  ok(@events >= 1, "$name failure occurs only after typed event delivery");
 }
};

subtest 'observer type validation happens before parsing' => sub {
 my $input = $canonical_input;
 my $ok = eval {
  $direct_parser->(\$input, {semantic_observation_sink => 'events'});
  1
 };
 my $caught = $@;
 ok(!$ok, 'non-code semantic observation sink is rejected');
 isa_ok($caught, 'LinkedSpec::RuntimeSemanticObservation::Error');
 is(
  ref($caught) ? $caught->{code} : undef,
  'invalid_semantic_observation_sink',
  'sink type error code is exact',
 );
 ok(
  !defined(pos($input)) || pos($input) == 0,
  'sink validation failure occurs before parsing advances the cursor',
 );
};

subtest 'trace bytes and diagnostic events are independent of semantic observation' => sub {
 my @trace_paths = map { File::Spec->catfile($scratch, "runtime-$_.trace") } qw(quiet observed);
 my @semantic_events;
 my @trace_results;
 for my $index (0, 1) {
  my $input = $canonical_input;
  my $options = $index
   ? {semantic_observation_sink => sub { push @semantic_events, $_[0] }}
   : undef;
  push @trace_results, $emitted_generated->{execute_with_trace}->(
   \$input,
   {
    trace_level => 'debug',
    trace_log_file => $trace_paths[$index],
    trace_log_mode => 'route',
    trace_reset_log => 1,
    trace_topic_spacing => 0,
   },
   $options,
  );
 }
 is_deeply($trace_results[1], $trace_results[0], 'semantic observer does not change traced result');
 is(
  normalized_trace(read_bytes($trace_paths[1])),
  normalized_trace(read_bytes($trace_paths[0])),
  'semantic observer does not add, remove, or alter trace events',
 );
 is_deeply(event_rows(\@semantic_events), \@expected_events, 'traced observer still receives exact semantic events');
 LinkedSpec::Trace::configure_trace(trace_level => 'none', trace_log_file => '', trace_log_mode => 'stdout');

 my $diagnostic_contract = read_json(File::Spec->catfile(
  $ROOT,
  qw(capability_conformance diagnostic_output_contract.json),
 ));
 my ($program) = grep { $_->{id} eq 'ordered_unicode' } @{$diagnostic_contract->{programs}};
 my $diagnostic_source = $program->{spec_source};
 $diagnostic_source =~ s/\n E \{/\n -> Done {/ or die 'diagnostic fixture has no E block';
 $diagnostic_source .= "\nDone::\n /x/\n";
 my $diagnostic_parser = LinkedSpec::Get(\$diagnostic_source);
 ok(ref($diagnostic_parser) eq 'CODE', 'diagnostic neutrality fixture compiles');
 my (@quiet_diagnostics, @observed_diagnostics, @diagnostic_semantic_events);
 my $quiet_input = $program->{input} . 'x';
 my $quiet_result = $diagnostic_parser->(
  \$quiet_input,
  {diagnostic_sink => sub { push @quiet_diagnostics, $_[0] }},
 );
 my $observed_input = $program->{input} . 'x';
 my $observed_result = $diagnostic_parser->(
  \$observed_input,
  {
   diagnostic_sink => sub { push @observed_diagnostics, $_[0] },
   semantic_observation_sink => sub { push @diagnostic_semantic_events, $_[0] },
  },
 );
 is_deeply($observed_result, $quiet_result, 'semantic observer preserves diagnostic-program result');
 is_deeply(
  event_rows(\@observed_diagnostics),
  event_rows(\@quiet_diagnostics),
  'semantic observer does not add, remove, or alter diagnostic events',
 );
 ok(@diagnostic_semantic_events, 'semantic and diagnostic sinks remain independently active');
};

subtest 'rule defaults combine all action shapes' => sub {
 my ($rules_case) = grep { $_->{id} eq 'graph_list_rules' } @{$contract->{query_cases}};
 my @cases = (
  ['mixed choice', '|', '7', '', 'y', 7, ['unknown']],
  ['unknown action', '|', '[1, 2]', '', 'y', [1, 2], ['unknown']],
  ['mixed repetition', 'OR{2}', '7', '', 'yy', [7, 7], ['array', 'unknown']],
  ['homogeneous repetition', 'OR{2}', '"two"', '', 'yy', ['two', 'two'], ['array', 'string']],
  ['authored exit', 'OR{2}', '7', ' E { return(["done"]) }', 'yy', ['done'], ['array', 'string']],
 );
 foreach my $case (@cases) {
  my ($name, $mode, $second_value, $exit, $input, $result, $expected) = @$case;
  my $spec = <<"SPEC";
Top::$mode
 /x/ -> Top[0] { return("one") }
 /y/ -> Top[1] { return($second_value) }
$exit
SPEC
  my $index = LinkedSpec::semantic_index(
   \$spec,
   logical_name => 'action-shapes.spec',
   source_detail_ceiling => 'text',
  );
  my $static = $index->query(clone_plain($rules_case->{request}));
  my ($entry) = grep { $_->{id} eq 'rule:Top' } @{$static->{records}};
  my @events;
  my $parser = LinkedSpec::Get(\$spec);
  is_deeply(
   $parser->(\$input, {semantic_observation_sink => sub { push @events, $_[0] }}),
   $result,
   "$name parser result is exact",
  );
  is(pos($input), length($input), "$name parser consumes the expected input");
  my $observation = $index->with_execution_observation(\@events)
   ->query(clone_plain($runtime_case->{request}));
  my ($execution) = grep { $_->{kind} eq 'execution' } @{$observation->{records}};
  my ($final) = grep { ($_->{facts}{event_kind} // '') eq 'rule_result' } @{$observation->{records}};
  foreach my $surface (
   [rule => $entry->{facts}{value_shape}],
   [execution => $execution->{facts}{result_shape}],
   [result => $final->{facts}{value_shape}],
  ) {
   my ($kind, $shape) = @$surface;
   is_deeply(shape_kinds($shape), $expected, "$name $kind shape is conservative");
  }
 }
};

subtest 'observed rule results account for compatible early exits' => sub {
 my ($rules_case) = grep { $_->{id} eq 'graph_list_rules' } @{$contract->{query_cases}};
 my $graph = read_bytes(File::Spec->catfile($ROOT, qw(capability_conformance semantic_introspection graph.spec)));
 my $repeated = <<'SPEC';
Top::OR{2}
 /x/ -> Top[0] { return("one") }
 E { return(["done"]) }
SPEC
 my @cases = (
  ['selected action', $graph, 'a', 'first', 1],
  ['required slot miss', $graph, 'z', undef, 0],
  ['repetition first miss', $repeated, 'z', undef, 0],
  ['repetition partial miss', $repeated, 'x', undef, 1],
 );
 foreach my $hook (
  ['initialization', 'AND', 'I', 'x', 0],
  ['local end', 'OR{2}', 'LE', 'xx', 1],
  ['local exit', 'AND', 'LX', 'z', 0],
 ) {
  my ($name, $mode, $marker, $input, $cursor) = @$hook;
  my $spec = <<"SPEC";
Top::$mode
 $marker { return(true) }
 /x/ -> Top[0] { return("one") }
 E { return(["done"]) }
SPEC
  push @cases, [$name, $spec, $input, JSON::PP::true, $cursor];
 }
 foreach my $case (@cases) {
  my ($name, $spec, $input, $expected_result, $cursor) = @$case;
  my $index = LinkedSpec::semantic_index(
   \$spec,
   logical_name => 'early-exit.spec',
   source_detail_ceiling => 'text',
  );
  my ($rule) = grep { $_->{id} eq 'rule:Top' }
   @{$index->query(clone_plain($rules_case->{request}))->{records}};
  is_deeply(shape_kinds($rule->{facts}{value_shape}), ['array', 'string'], "$name keeps the authored default");
  my @events;
  my $parser = LinkedSpec::Get(\$spec);
  my $result = $parser->(\$input, {semantic_observation_sink => sub { push @events, $_[0] }});
  is_deeply($result, $expected_result, "$name parser result is exact");
  is(pos($input), $cursor, "$name parser cursor is exact");
  my $response = $index->with_execution_observation(\@events)
   ->query(clone_plain($runtime_case->{request}));
  my ($execution) = grep { $_->{kind} eq 'execution' } @{$response->{records}};
  my ($final) = grep { ($_->{facts}{event_kind} // '') eq 'rule_result' } @{$response->{records}};
  is_deeply(shape_kinds($execution->{facts}{result_shape}), ['unknown'], "$name execution shape is conservative");
  is_deeply(shape_kinds($final->{facts}{value_shape}), ['unknown'], "$name final shape is conservative");
 }
};

subtest 'slot observations keep only a shape shared by all compatible selectors' => sub {
 my @cases = (
  ['different returns', '"one"', '7', 'one', 'unknown'],
  ['different returns reversed', '7', '"one"', 7, 'unknown'],
  ['common returns', '"one"', '"two"', 'one', 'string'],
 );
 foreach my $case (@cases) {
  my ($name, $first, $second, $expected_result, $kind) = @$case;
  my $spec = <<"SPEC";
Top::|
 /x/ -> Child[0] { return($first) }
 /y/ -> Child[0] { return($second) }

Child:OR
 /[xy]/
SPEC
  my $input = 'y';
  my $index = LinkedSpec::semantic_index(
   \$spec,
   logical_name => 'shared-slot.spec',
   source_detail_ceiling => 'text',
  );
  my @events;
  my $parser = LinkedSpec::Get(\$spec);
  my $result = $parser->(\$input, {semantic_observation_sink => sub { push @events, $_[0] }});
  is_deeply($result, $expected_result, "$name parser preserves the authored tie order");
  is_deeply(
   [map { [@{$_}{qw(rule_label target_rule regex_index position)}] }
    grep { $_->{event_kind} eq 'regex_slot_selected' } @events],
   [['Top', 'Child', 0, 1]],
   "$name selects the same slot",
  );
  my $request = clone_plain($runtime_case->{request});
  $request->{source}{detail} = 'text';
  my $response = $index->with_execution_observation(\@events)->query($request);
  my ($slot) = grep { ($_->{facts}{event_kind} // '') eq 'regex_slot_selected' } @{$response->{records}};
  is_deeply(shape_kinds($slot->{facts}{value_shape}), [$kind], "$name slot shape is conservative");
  like($slot->{source}{excerpt}, qr{^\s*/\[xy\]/\s*$}, "$name slot retains target source");
 }
};

subtest 'compiled direct edges authorize their exact observed slot' => sub {
 my $spec = <<'SPEC';
Top::|
 /x/ -> Child { return(7) }
 E { return(["done"]) }

Child:OR
 /x/
 /y/

Other:OR
 /z/
SPEC
 my $index = LinkedSpec::semantic_index(
  \$spec,
  logical_name => 'direct-slot.spec',
  source_detail_ceiling => 'text',
 );
 my ($relations_case) = grep { $_->{id} eq 'graph_reverse_dispatch' } @{$contract->{query_cases}};
 my $relations_request = clone_plain($relations_case->{request});
 $relations_request->{subjects} = ['edge:rule:Top:0'];
 $relations_request->{direction} = 'outgoing';
 $relations_request->{relation_kinds} = ['dispatches_to', 'selects_regex'];
 is_deeply(
  [map { [$_->{kind}, $_->{to_id}] } @{$index->query($relations_request)->{relations}}],
  [['dispatches_to', 'rule:Child']],
  'static query retains the authored direct edge',
 );
 my $generated = load_generated_source(LinkedSpec::emit_generated_source(
  \$spec, source_identity => 'semantic-introspection/direct-slot.spec',
 ), 'DirectSlot');
 my $indexed = $spec;
 $indexed =~ s/-> Child \{/-> Child[0] {/;
 my $indexed_index = LinkedSpec::semantic_index(
  \$indexed,
  logical_name => 'indexed-slot.spec',
  source_detail_ceiling => 'text',
 );
 my @native_events;
 foreach my $route (
  ['native', LinkedSpec::Get(\$spec), $index],
  ['generated', $generated->{execute}, $index],
  ['indexed control', LinkedSpec::Get(\$indexed), $indexed_index],
 ) {
  my ($name, $parser, $base) = @$route;
  my $input = 'x';
  my @events;
  is_deeply($parser->(\$input, {semantic_observation_sink => sub { push @events, $_[0] }}), 7, "$name returns the action result");
  is(pos($input), 1, "$name retains the exact cursor");
  if ($name eq 'native') {
   @native_events = @events;
  } else {
   is_deeply(event_rows(\@events), event_rows(\@native_events), "$name emits the exact native events");
  }
  my $derived = eval { $base->with_execution_observation(\@events) };
  ok($derived, "$name slot derives an observed index") or do { diag($@); next };
  my $request = clone_plain($runtime_case->{request});
  $request->{source}{detail} = 'text';
  my $response = $derived->query($request);
  my ($slot) = grep { ($_->{facts}{event_kind} // '') eq 'regex_slot_selected' } @{$response->{records}};
  is_deeply(shape_kinds($slot->{facts}{value_shape}), ['number'], "$name slot uses the direct action shape");
  like($slot->{source}{excerpt}, qr{^\s*/x/\s*$}, "$name slot retains the exact target source");
 }
 foreach my $case (['sibling', 'Child', 1], ['unrelated', 'Other', 0]) {
  my ($name, $target, $slot) = @$case;
  my @events = @native_events;
  $events[0] = bless {%{$events[0]}, target_rule => $target, regex_index => $slot}, ref($events[0]);
  my $ok = eval { $index->with_execution_observation(\@events); 1 };
  my $error = $@;
  ok(!$ok, "$name slot cannot use the direct edge's authority");
  is(ref($error) && $error->can('code') ? $error->code : undef,
   'semantic_index_invalid_observation', "$name rejection is structured");
 }

 my $filtered = $spec;
 $filtered =~ s{Child:OR\n /x/}{Child:OR\n /x/ -> Other[0] { return(5) }};
 my $filtered_index = LinkedSpec::semantic_index(
  \$filtered,
  logical_name => 'filtered-slot.spec',
  source_detail_ceiling => 'text',
 );
 my $parser = LinkedSpec::Get(\$filtered);
 my $input = 'x';
 my @events;
 is_deeply($parser->(\$input, {semantic_observation_sink => sub { push @events, $_[0] }}),
  7, 'a filtered target matcher still supports native dispatch');
 is_deeply(event_rows(\@events), event_rows(\@native_events), 'the compiler still reports Child slot zero');
 my $ok = eval { $filtered_index->with_execution_observation(\@events); 1 };
 my $error = $@;
 ok(!$ok, 'a filtered target matcher cannot bind to the surviving sibling');
 is(ref($error) && $error->can('code') ? $error->code : undef,
  'semantic_index_invalid_observation', 'a filtered target mismatch is structured');
};

subtest 'named matchers preserve compiled selections and exact source' => sub {
 my $unicode_name = "e\x{301}";
 my @cases = (
  ['cross-rule name', "Top::|\n /x/ -> Child[second] { return(7) }\n\nChild:OR\n /x/\n second = /y/\n",
   'y', 'Child', 1, 'y', 'second = /y/'],
  ['distinct Unicode names with duplicate patterns',
   "Top::|\n -> Child[$unicode_name] { return(7) }\n\nChild:OR\n \x{e9}=/x/\n $unicode_name = /x/\n",
   'x', 'Child', 1, 'x', "$unicode_name = /x/"],
  ['same-line self selection', "Top::|\n name=/y/ -> Top[name] { return(7) }\n",
   'y', 'Top', 0, 'y', 'name=/y/ -> Top[name] { return(7) }'],
  ['separate self selection', "Top::|\n name=/y/\n -> Top[name] { return(7) }\n",
   'y', 'Top', 0, 'y', 'name=/y/'],
 );
 my ($get_case) = grep { $_->{id} eq 'graph_duplicate_regex_text' } @{$contract->{query_cases}};
 my ($relations_case) = grep { $_->{id} eq 'graph_reverse_dispatch' } @{$contract->{query_cases}};
 foreach my $case (@cases) {
  my ($name, $spec, $input, $target, $ordinal, $pattern, $excerpt) = @$case;
  my $index = LinkedSpec::semantic_index(
   \$spec,
   logical_name => 'named-slot.spec',
   source_detail_ceiling => 'text',
  );
  my $edge_id = 'edge:rule:Top:0';
  my $slot_id = "regex:rule:$target:$ordinal";
  my $get = clone_plain($get_case->{request});
  $get->{subjects} = [$edge_id, $slot_id];
  my %records = map { $_->{id} => $_ } @{$index->query($get)->{records}};
  is($records{$edge_id}{facts}{source_form}, 'indexed', "$name edge retains selector form");
  is($records{$slot_id}{facts}{pattern}, $pattern, "$name projects the compiled matcher");
  is($records{$slot_id}{source}{excerpt}, $excerpt, "$name publishes the authored slot source");

  my $relations = clone_plain($relations_case->{request});
  $relations->{subjects} = [$edge_id];
  $relations->{direction} = 'outgoing';
  $relations->{relation_kinds} = ['selects_regex'];
  is_deeply([map { $_->{to_id} } @{$index->query($relations)->{relations}}],
   [$slot_id], "$name relation resolves the target slot");

  my @events;
  my $parser = LinkedSpec::Get(\$spec);
  is($parser->(\$input, {semantic_observation_sink => sub { push @events, $_[0] }}),
   7, "$name preserves the native result");
  is_deeply([@{$events[0]}{qw(target_rule regex_index position)}],
   [$target, $ordinal, 1], "$name preserves the native selection");
  my $derived = eval { $index->with_execution_observation(\@events) };
  ok($derived, "$name derives an observed index") or do { diag($@); next };
  my $runtime = clone_plain($runtime_case->{request});
  $runtime->{source}{detail} = 'text';
  my ($observed) = grep { ($_->{facts}{event_kind} // '') eq 'regex_slot_selected' }
   @{$derived->query($runtime)->{records}};
  is($observed->{source}{excerpt}, $excerpt, "$name observation resolves the exact source");
  is_deeply(shape_kinds($observed->{facts}{value_shape}), ['number'], "$name observation retains action shape");
 }
};

subtest 'compiled matcher indexes survive filtering in the public graph' => sub {
 my $before = "/x/ -> Other[0] { return(5) }\n /y/";
 my $after = "/y/\n /x/ -> Other[0] { return(5) }";
 my @cases = (
  ['selected surviving slot', '[1]', $before, 'y', 1, 1],
  ['selected hidden matcher', '[0]', $before, 'x', 0, 0],
  ['direct surviving slot', '', $after, 'y', 0, 1],
 );
 my ($get_case) = grep { $_->{id} eq 'graph_duplicate_regex_text' } @{$contract->{query_cases}};
 my ($relations_case) = grep { $_->{id} eq 'graph_reverse_dispatch' } @{$contract->{query_cases}};
 foreach my $case (@cases) {
  my ($name, $selector, $body, $input, $compiled_index, $published) = @$case;
  my $spec = <<"SPEC";
Top::|
 -> Child$selector { return(7) }

Child:OR
 $body

Other:OR
 /a/
SPEC
  my $index = LinkedSpec::semantic_index(
   \$spec,
   logical_name => 'filtered-slot.spec',
   source_detail_ceiling => 'text',
  );
  my $get = clone_plain($get_case->{request});
  $get->{operation} = 'list';
  $get->{subjects} = [];
  $get->{record_kinds} = ['regex_slot'];
  my @slots = grep { $_->{owner_id} eq 'rule:Child' } @{$index->query($get)->{records}};
  is_deeply([map { [$_->{id}, $_->{source}{excerpt}] } @slots],
   [['regex:rule:Child:0', '/y/']], "$name keeps the structural slot at public ordinal zero");

  my $relations = clone_plain($relations_case->{request});
  $relations->{subjects} = ['edge:rule:Top:0'];
  $relations->{direction} = 'outgoing';
  $relations->{relation_kinds} = ['dispatches_to', 'selects_regex'];
  my @expected = (['dispatches_to', 'rule:Child']);
  push @expected, ['selects_regex', 'regex:rule:Child:0'] if $published && length($selector);
  is_deeply([map { [$_->{kind}, $_->{to_id}] } @{$index->query($relations)->{relations}}],
   \@expected, "$name static topology uses the matching public slot when indexed");

  my @events;
  my $parser = LinkedSpec::Get(\$spec);
  is($parser->(\$input, {semantic_observation_sink => sub { push @events, $_[0] }}),
   7, "$name preserves the native result");
  is_deeply([@{$events[0]}{qw(target_rule regex_index position)}],
   ['Child', $compiled_index, 1], "$name keeps the compiler's ordinal in the event");
  my $derived = eval { $index->with_execution_observation(\@events) };
  if (!$published) {
   my $error = $@;
   ok(!$derived, "$name cannot borrow the surviving slot's source");
   is(ref($error) && $error->can('code') ? $error->code : undef,
    'semantic_index_invalid_observation', "$name rejection is structured");
   next;
  }
  ok($derived, "$name derives an observed index") or do { diag($@); next };
  my $runtime = clone_plain($runtime_case->{request});
  $runtime->{source}{detail} = 'text';
  my ($selected) = grep { ($_->{facts}{event_kind} // '') eq 'regex_slot_selected' }
   @{$derived->query($runtime)->{records}};
  is($selected->{source}{excerpt}, '/y/', "$name observation resolves the structural source");
  is_deeply(shape_kinds($selected->{facts}{value_shape}), ['number'], "$name preserves the selecting action shape");
 }
};

subtest 'shared source lines retain each compiled regex occurrence' => sub {
 my @cases = (
  ['anonymous and named', "Child:OR\n /x/ second=/y/", '[second]', 'y', 1, ['/x/', 'second=/y/']],
  ['compact names', "Child:OR\n first=/x/second=/y/", '[second]', 'y', 1, ['first=/x/', 'second=/y/']],
  ['header declarations', 'Child:OR /x/ second=/y/', '[second]', 'y', 1, ['/x/', 'second=/y/']],
  ['after initializer', "Child:OR\n I { set(flag, matches(\"x\", /x/)) } /x/ second=/y/ # bad=/z/",
   '[second]', 'y', 1, ['/x/', 'second=/y/']],
  ['after multiline initializer', "Child:OR\r\n I {\r\n set(flag,true)\r\n } /x/ second=/y/",
   '[second]', 'y', 1, ['/x/', 'second=/y/']],
  ['beside a cross-rule matcher', "Child:OR\n /x/ /a/ -> Other[0] { return(4) }",
   '[0]', 'x', 0, ['/x/']],
 );
 my ($get_case) = grep { $_->{id} eq 'graph_duplicate_regex_text' } @{$contract->{query_cases}};
 foreach my $case (@cases) {
  my ($name, $child, $selector, $input, $ordinal, $excerpts) = @$case;
  my $spec = "# pr\x{e9}face\nTop::|\n -> Child$selector { return(7) }\n\n$child\n\nOther:OR\n /a/\n";
  utf8::upgrade($spec);
  my $index = LinkedSpec::semantic_index(
   \$spec,
   logical_name => 'shared-source-line.spec',
   source_detail_ceiling => 'text',
  );
  my $list = clone_plain($get_case->{request});
  $list->{operation} = 'list';
  $list->{subjects} = [];
  $list->{record_kinds} = ['regex_slot'];
  my @slots = grep { $_->{owner_id} eq 'rule:Child' } @{$index->query($list)->{records}};
  my @actual = map { [$_->{source}{excerpt}, @{$_->{source}{span}}{qw(start_byte end_byte)}] } @slots;
  my @expected = map {
   my $character = rindex($spec, $_);
   my $start = length(encode('UTF-8', substr($spec, 0, $character)));
   [$_, $start, $start + length(encode('UTF-8', $_))]
  } @$excerpts;
  is_deeply(\@actual, \@expected, "$name projects the exact source bytes for each slot");

  my $parser = LinkedSpec::Get(\$spec);
  my @events;
  is($parser->(\$input, {semantic_observation_sink => sub { push @events, $_[0] }}),
   7, "$name preserves the native result");
  is_deeply([@{$events[0]}{qw(target_rule regex_index position)}],
   ['Child', $ordinal, 1], "$name preserves the compiled slot identity");
  my $derived = eval { $index->with_execution_observation(\@events) };
  ok($derived, "$name derives an observed index") or do { diag($@); next };
  my $runtime = clone_plain($runtime_case->{request});
  $runtime->{source}{detail} = 'text';
  my ($selected) = grep { ($_->{facts}{event_kind} // '') eq 'regex_slot_selected' }
   @{$derived->query($runtime)->{records}};
  is_deeply([$selected->{source}{excerpt}, @{$selected->{source}{span}}{qw(start_byte end_byte)}],
   $expected[$ordinal], "$name observation resolves the exact slot range");
 }
};

subtest 'choice admits its structural child entry' => sub {
 my $spec = <<'SPEC';
Top::|
 -> Child[1] { return(call(Child)) }
Child:OR
 /a/
 /b/
 /c/
 -> Child[0] { return("edge") }
 E { return("exit") }
SPEC
 my $index = LinkedSpec::semantic_index(
  \$spec, logical_name => 'repeated-child-entry.spec', source_detail_ceiling => 'text',
 );
 my $parser = LinkedSpec::Get(\$spec);
 my $input = 'bb';
 my @events;
 is($parser->(\$input, {semantic_observation_sink => sub { push @events, $_[0] }}),
  'exit', 'the child reaches its finalizer');
 my $derived = eval { $index->with_execution_observation(\@events) };
 ok($derived, 'the derived index accepts the selected child slot') or diag($@);
 if ($derived) {
  my $request = clone_plain($runtime_case->{request});
  $request->{source}{detail} = 'text';
  my @slots = grep { ($_->{facts}{event_kind} // '') eq 'regex_slot_selected' }
   @{$derived->query($request)->{records}};
  is_deeply([map { $_->{source}{excerpt} } @slots], ['/b/', '/b/'],
   'the caller and child events resolve the same exact regex source');
  is_deeply(shape_kinds($slots[1]{facts}{value_shape}), ['unknown'],
   'the structural hit has no action result shape');
 }
 my @unreachable = @events;
 $unreachable[1] = bless {%{$events[1]}, regex_index => 2}, ref($events[1]);
 eval { $index->with_execution_observation(\@unreachable) };
 like("$@", qr/does not select regex slot 'Child\[2\]'/, 'an unrelated structural slot is rejected');

 (my $local_spec = $spec) =~ s/^ -> Child\[0\][^\n]*\n//m;
 my $local_index = LinkedSpec::semantic_index(
  \$local_spec, logical_name => 'local-child-entry.spec', source_detail_ceiling => 'text',
 );
 my $local_parser = LinkedSpec::Get(\$local_spec);
 my $local_input = 'bbba';
 my @local_events;
 is($local_parser->(\$local_input, {semantic_observation_sink => sub { push @local_events, $_[0] }}),
  'exit', 'the action-free child reaches its finalizer');
 $derived = eval { $local_index->with_execution_observation(\@local_events) };
 ok($derived, 'the derived index accepts the local catalogue after the pinned match') or diag($@);

 (my $gap_spec = $spec) =~ s/Child:OR\n/Child:OR\n \@capture_gaps\n/;
 my $gap_index = LinkedSpec::semantic_index(
  \$gap_spec, logical_name => 'gap-child-entry.spec', source_detail_ceiling => 'text',
 );
 my $gap_parser = LinkedSpec::Get(\$gap_spec);
 my $gap_input = 'bzb!';
 my @gap_events;
 is($gap_parser->(\$gap_input, {semantic_observation_sink => sub { push @gap_events, $_[0] }}),
  'exit', 'the gap-enabled child accepts its pinned slot');
 $derived = eval { $gap_index->with_execution_observation(\@gap_events) };
 ok($derived, 'the derived index accepts the gap-enabled structural entry') or diag($@);

 (my $single_spec = $spec) =~ s/Child:OR/Child:|/;
 my $single_index = LinkedSpec::semantic_index(
  \$single_spec, logical_name => 'single-child-entry.spec', source_detail_ceiling => 'text',
 );
 my $single_parser = LinkedSpec::Get(\$single_spec);
 my $single_input = 'bb';
 my @single_events;
 is($single_parser->(\$single_input, {semantic_observation_sink => sub { push @single_events, $_[0] }}),
  'exit', 'the single choice reaches E');
 is(pos($single_input), 2, 'the single choice consumes its pinned slot');
 $derived = eval { $single_index->with_execution_observation(\@single_events) };
 ok($derived, 'the derived index accepts the single-choice structural entry') or diag($@);

 (my $zero_spec = $spec) =~ s/Child:OR/Child:OR{0,0}/;
 for my $action_free (0, 1) {
  $zero_spec =~ s/^ -> Child\[0\][^\n]*\n//m if $action_free;
  my $zero_index = LinkedSpec::semantic_index(
   \$zero_spec, logical_name => 'zero-child-entry.spec', source_detail_ceiling => 'text',
  );
  my @fake_events = @events;
  $fake_events[1] = bless {%{$events[1]}, regex_index => $action_free}, ref($events[1]);
  eval { $zero_index->with_execution_observation(\@fake_events) };
  like("$@", qr/maximum is zero/, 'a zero maximum prevents an invented child slot');
 }
};

done_testing;
