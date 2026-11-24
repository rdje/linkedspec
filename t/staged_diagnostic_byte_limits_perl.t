use strict;
use warnings;
use Test::More;
use JSON::PP ();
use Scalar::Util qw(refaddr);
use LinkedSpec::StagedASTEnrichment ();
use LinkedSpec::StagedParseJob ();

# ADR0143 controls use native opaque markers and independent UTF-8 accounting.
my $json = JSON::PP->new->canonical(1)->allow_nonref(1)->utf8(1);
sub read_json {
 open my $handle, '<:raw', $_[0] or die "$_[0]: $!";
 local $/;
 return $json->decode(<$handle>);
}
sub copy { $json->decode($json->encode($_[0])) }
sub bytes { length($json->encode($_[0])) }
my $fixture = read_json('tests/fixtures/staged_diagnostic_byte_cases.json');
my $contract = read_json('capability_conformance/staged_ast_enrichment_contract.json');
my $terminal = {code => 'staged_diagnostic_limit_exceeded', phase => 'execute'};

sub row {
 my ($maximum, %extra) = @_;
 return {caller_bytes => $maximum, markers => 1, failure_policy => 'keep_text',
  mode => 'flat', %extra};
}

sub harness {
 my ($api, $row, %extra) = @_;
 my $source = exists($extra{source}) ? $extra{source}
  : $row->{mode} eq 'lineage' ? 'xxx' : 'x' x $row->{markers};
 my $h = {api => $api, row => $row, calls => 0, source => \$source,
  callback => $extra{callback}};
 my $snapshot = copy($contract->{resolution_snapshot});
 for my $entry (@{$snapshot->{entries}}) {
  if ($entry->{resolved_spec_id} eq 'registry:expr-v2') {
   $entry->{ceilings}{max_diagnostic_bytes} = $row->{entry_bytes}
    if exists $row->{entry_bytes};
   $h->{entry_maximum} = $entry->{ceilings}{max_diagnostic_bytes};
  }
  $entry->{compiled_authority} = sub {
   my ($request, $context) = @_;
   ++$h->{calls};
   return $h->{callback}->($request, $context) if defined $h->{callback};
   return marker($h, 'x', 1)
    if $row->{mode} eq 'lineage' && $request->{stage_depth} == 1;
   failure();
  };
 }
 $h->{registry} = LinkedSpec::StagedASTEnrichment->new(snapshot => $snapshot);
 return $h;
}

sub failure {
 die {code => $fixture->{failure}{code}, detail =>
  $fixture->{failure}{detail_character} x $fixture->{failure}{detail_length}};
}

sub marker {
 my ($h, $text, $start, %options) = @_;
 my $template = $fixture->{marker}{staged_parse_job_v2};
 my $span = {start => $start, end => $start + length($text)};
 return LinkedSpec::StagedParseJob::construct_marker(
  $h->{source}, {match_span => $span, match_spans => [$span]}, undef,
  $template->{origin}, $json->encode({
   text_plan => {kind => 'direct_span', source => 'entry_text'},
   options => {
    node_kind => $template->{node_kind}, payload_kind => $template->{payload_kind},
    spec => $template->{parser_spec_id}, top => $template->{top_rule},
    result_policy => $template->{result_policy},
    on_error => $h->{row}{failure_policy},
    required_capabilities => copy($template->{required_capabilities}),
    %options,
   },
  }),
 );
}

sub input {
 my ($h) = @_;
 return {nodes => [map {
  marker($h, $h->{row}{mode} eq 'lineage' ? 'xxx' : 'x', $_)
 } 0 .. $h->{row}{markers} - 1]};
}

sub run {
 my ($h, $ast) = @_;
 my $options = copy($fixture->{options});
 $options->{caller_ceilings}{max_diagnostic_bytes} = $h->{row}{caller_bytes};
 return $h->{registry}->enrich_ast($ast, %$options) if $h->{api} eq 'one_depth';
 return $h->{registry}->enrich_recursively($ast, %$options,
  %{copy($fixture->{recursive})}, cancelled => sub { 0 }, clock => sub { 0 });
}

# Markers are opaque handles, so compare their public sidecars and identities
# rather than asking JSON::PP to serialize blessed implementation objects.
sub visible_ast {
 my ($value) = @_;
 return {marker_address => refaddr($value), sidecar =>
  LinkedSpec::StagedParseJob::sidecar_record($value)}
  if LinkedSpec::StagedParseJob::is_marker($value);
 return {map { $_ => visible_ast($value->{$_}) } keys %$value}
  if ref($value) eq 'HASH';
 return [map { visible_ast($_) } @$value] if ref($value) eq 'ARRAY';
 return $value;
}

sub capture {
 my ($operation) = @_;
 my ($value, $error);
 {
  local $@;
  my $ok = eval { $value = $operation->(); 1 };
  $error = $@ unless $ok;
 }
 return ($value, $error);
}

sub expect_terminal {
 my ($h, %options) = @_;
 my $ast = exists($options{ast}) ? $options{ast} : input($h);
 my $before = $json->encode(visible_ast($ast));
 my ($result, $error) = capture(sub { run($h, $ast) });
 ok(!defined($result), 'no partial result is published');
 ok(LinkedSpec::StagedASTEnrichment::is_error($error), 'native typed resource error');
 is_deeply(LinkedSpec::StagedASTEnrichment::is_error($error) ? {%$error} : $error,
  $terminal, 'exact detached terminal record');
 cmp_ok(bytes($terminal), '<=', 128, 'separate JSON transport ceiling');
 cmp_ok(length("$error"), '<=', 128, 'fixed native message stays bounded')
  if LinkedSpec::StagedASTEnrichment::is_error($error);
 is($h->{calls}, $options{calls} // 1, 'exact callback count at termination');
 is($json->encode(visible_ast($ast)), $before, 'caller AST is unchanged');
}

sub expect_budget {
 my ($h, $result, $count, $code) = @_;
 my $diagnostics = $result->{diagnostics};
 is(scalar(@$diagnostics), $count, 'one logical diagnostic per failed occurrence');
 my $remaining = $h->{row}{caller_bytes};
 for my $diagnostic (@$diagnostics) {
  is($diagnostic->{code}, $code, 'selected diagnostic code');
  my $maximum = $h->{entry_maximum} < $remaining ? $h->{entry_maximum} : $remaining;
  my $length = bytes($diagnostic);
  cmp_ok($length, '<=', $maximum, 'complete UTF-8 record fits effective remainder');
  $remaining -= $length;
  is_deeply([sort keys %$diagnostic],
   [sort qw(code phase stage_chain job_id maximum_bytes)], 'complete fallback context')
   if $code eq 'staged_diagnostic_truncated';
 }
 is($result->{resources}{remaining_diagnostic_bytes}, $remaining,
  'exact cumulative charge excludes presentation copies') if $h->{api} eq 'recursive';
}

for my $api (qw(one_depth recursive)) {
 for my $value (@{$fixture->{cases}}) {
  my $row = copy($value);
  subtest "$api original $row->{id}" => sub {
   my $h = harness($api, $row);
   my $maximum = $row->{caller_bytes};
   if ($maximum == 0) {
    my ($result, $error) = capture(sub { run($h, input($h)) });
    ok(!defined($result), 'zero initial authority publishes no result');
    like("$error", qr/caller_ceilings max_diagnostic_bytes must be a positive integer/,
     'existing validation contract');
    is($h->{calls}, 0, 'rejects before dispatch');
   } elsif ($api eq 'one_depth' && $row->{mode} eq 'lineage') {
    my $result = run($h, input($h));
    is_deeply($result->{diagnostics}, [], 'successful one-depth work spends no diagnostics');
    ok(LinkedSpec::StagedParseJob::is_marker($result->{ast}{nodes}[0]),
     'returned marker remains inert');
    is($h->{calls}, 1, 'no recursive dispatch');
   } elsif ($maximum >= 256 && !exists($row->{entry_bytes})) {
    my $result = run($h, input($h));
    expect_budget($h, $result, $row->{markers},
     $maximum == 256 ? 'staged_diagnostic_truncated' : 'staged_child_failed');
    is($h->{calls}, $row->{markers}, 'all fitting occurrences settle');
   } else {
    expect_terminal($h, calls => $row->{mode} eq 'lineage' ? 2 : 1);
   }
  };
 }

 subtest "$api exact fallback fits189" => sub {
  my $h = harness($api, row(189));
  my $result = run($h, input($h));
  expect_budget($h, $result, 1, 'staged_diagnostic_truncated');
  is(bytes($result->{diagnostics}[0]), 189, 'complete exact-fit record');
 };
 subtest "$api fallback one byte short terminates188" => sub {
  expect_terminal(harness($api, row(188)));
 };
 subtest "$api success may follow exhausted diagnostic allowance" => sub {
  my $h = harness($api, row(189, markers => 2));
  $h->{callback} = sub { failure() if $h->{calls} == 1; return 'ok' };
  my $result = run($h, input($h));
  expect_budget($h, $result, 1, 'staged_diagnostic_truncated');
  is_deeply($result->{ast}{nodes}, ['x', 'ok'], 'later success still completes');
  is($h->{calls}, 2, 'both children execute');
 };
 subtest "$api another failure at zero aborts after second callback" => sub {
  expect_terminal(harness($api, row(189, markers => 2)), calls => 2);
 };
 subtest "$api entry narrowing debits caller remainder rather than local cap" => sub {
  my $h = harness($api, row(4096, markers => 2, entry_bytes => 256));
  my $result = run($h, input($h));
  expect_budget($h, $result, 2, 'staged_diagnostic_truncated');
  is_deeply([map { $_->{maximum_bytes} } @{$result->{diagnostics}}], [256, 256],
   'entry ceiling narrows each occurrence without resetting invocation allowance');
  is($h->{calls}, 2, 'both narrowed occurrences settle');
 };

 for my $maximum (64, 4096) {
  subtest "$api prepared stitch collision at grant$maximum" => sub {
   my $h = harness($api, row($maximum));
   my $into = 'field' x 200;
   my $ast = {payload => marker($h, 'x', 0,
    result_policy => 'sibling_field', into => $into), $into => 'existing'};
   if ($maximum == 64) {
    expect_terminal($h, ast => $ast, calls => 0);
   } else {
    my ($result, $error) = capture(sub { run($h, $ast) });
    ok(!defined($result), 'fatal collision publishes no result');
    ok(LinkedSpec::StagedASTEnrichment::is_error($error), 'typed collision');
    if (LinkedSpec::StagedASTEnrichment::is_error($error)) {
     is($error->{code}, 'staged_stitch_target_collision', 'fitting error unchanged');
     cmp_ok(bytes({%$error}), '<=', $maximum, 'complete collision fits');
    }
    is($h->{calls}, 0, 'collision precedes dispatch');
   }
  };
 }
}

for my $maximum (64, 4096) {
 subtest "recursive static cycle preflight at grant$maximum" => sub {
  my $h = harness('recursive', row($maximum));
  $h->{callback} = sub { marker($h, 'x', 0, on_error => 'fail') };
  my $ast = {nodes => [marker($h, 'x', 0, on_error => 'fail')]};
  if ($maximum == 64) {
   expect_terminal($h, ast => $ast);
  } else {
   my ($result, $error) = capture(sub { run($h, $ast) });
   ok(!defined($result), 'fatal cycle publishes no result');
   ok(LinkedSpec::StagedASTEnrichment::is_error($error), 'typed cycle');
   if (LinkedSpec::StagedASTEnrichment::is_error($error)) {
    is($error->{code}, 'staged_cycle', 'fitting cycle unchanged');
    cmp_ok(bytes({%$error}), '<=', $maximum, 'complete cycle fits');
   }
   is($h->{calls}, 1, 'cycle rejects before second dispatch');
  }
 };
}

subtest 'recursive preflight uses allowance already spent at earlier depth' => sub {
 my $h = harness('recursive', row(512, markers => 2), source => 'ab');
 $h->{callback} = sub {
  my ($request) = @_;
  failure() if $request->{text} eq 'a';
  return marker($h, 'b', 1, on_error => 'fail');
 };
 my $ast = {nodes => [marker($h, 'a', 0), marker($h, 'b', 1, on_error => 'fail')]};
 expect_terminal($h, ast => $ast, calls => 2);
};

done_testing();
