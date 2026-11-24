# DART-STARTUP-READING.2.17.1.1: private admitted-API accounting probe.
# Uses the native opaque marker constructor; source identities differ from the
# logical JSON markers used by the other backends. Outputs are local JSONL.
use strict;
use warnings;
use JSON::PP ();
use LinkedSpec::StagedASTEnrichment ();
use LinkedSpec::StagedParseJob ();

my $json = JSON::PP->new->canonical(1)->allow_nonref(1)->utf8(1);
sub read_json {
 open my $handle, '<:raw', $_[0] or die "$_[0]: $!";
 local $/;
 return $json->decode(<$handle>);
}
sub copy { $json->decode($json->encode($_[0])) }
my ($fixture, $contract) = map { read_json($_) } @ARGV;
for my $row (@{$fixture->{cases}}) {
 my $snapshot = copy($contract->{resolution_snapshot});
 my $source = $row->{mode} eq 'lineage' ? 'xxx' : 'x' x $row->{markers};
 my $marker = sub {
  my ($text, $start) = @_;
  my $template = $fixture->{marker}{staged_parse_job_v2};
  my $span = {start => $start, end => $start + length($text)};
  return LinkedSpec::StagedParseJob::construct_marker(
   \$source, {match_span => $span, match_spans => [$span]}, undef,
   $template->{origin}, $json->encode({
    text_plan => {kind => 'direct_span', source => 'entry_text'},
    options => {
     node_kind => $template->{node_kind}, payload_kind => $template->{payload_kind},
     spec => $template->{parser_spec_id}, top => $template->{top_rule},
     result_policy => $template->{result_policy}, on_error => $row->{failure_policy},
     required_capabilities => copy($template->{required_capabilities}),
    },
   }),
  );
 };
 my $calls = 0;
 my @requests;
 for my $entry (@{$snapshot->{entries}}) {
  $entry->{ceilings}{max_diagnostic_bytes} = $row->{entry_bytes}
   if exists($row->{entry_bytes}) && $entry->{resolved_spec_id} eq 'registry:expr-v2';
  $entry->{compiled_authority} = sub {
   my ($request) = @_;
   ++$calls;
   push @requests, copy({depth => $request->{stage_depth}, text => $request->{text},
    stage_chain => $request->{stage_chain}});
   return $marker->('x', 1)
    if $row->{mode} eq 'lineage' && $request->{stage_depth} == 1;
   die {code => $fixture->{failure}{code}, detail =>
    $fixture->{failure}{detail_character} x $fixture->{failure}{detail_length}};
  };
 }
 my $record = {backend => 'perl', id => $row->{id}};
 eval {
  my $registry = LinkedSpec::StagedASTEnrichment->new(snapshot => $snapshot);
  my $options = copy($fixture->{options});
  $options->{caller_ceilings}{max_diagnostic_bytes} = $row->{caller_bytes};
  my $recursive = copy($fixture->{recursive});
  $record->{result} = $registry->enrich_recursively(
   {nodes => [map { $marker->($row->{mode} eq 'lineage' ? 'xxx' : 'x', $_) }
    0 .. $row->{markers} - 1]},
   %$options, %$recursive, cancelled => sub { 0 }, clock => sub { 0 },
  );
  1;
 } or do {
  my $error = $@;
  if (LinkedSpec::StagedASTEnrichment::is_error($error)) {
   $record->{error} = {%$error};
  } elsif ($row->{caller_bytes} == 0 && !ref($error) &&
    $error =~ /caller_ceilings max_diagnostic_bytes must be a positive integer/) {
   $record->{native_error} = "$error";
  } else { die $error }
 };
 $record->{callbacks} = $calls;
 $record->{requests} = \@requests;
 print $json->encode($record), "\n";
}
