# DART-STARTUP-READING.2.17.1.2: static-cycle preflight through admitted Perl APIs.
# Authored probe; write output only to ignored repository-local storage.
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
for my $maximum (64, 4096) {
 my $source = 'xxx';
 my $template = $fixture->{marker}{staged_parse_job_v2};
 my $marker = sub {
  my $span = {start => 0, end => 3};
  return LinkedSpec::StagedParseJob::construct_marker(
   \$source, {match_span => $span, match_spans => [$span]}, undef,
   $template->{origin}, $json->encode({
    text_plan => {kind => 'direct_span', source => 'entry_text'},
    options => {
     node_kind => $template->{node_kind}, payload_kind => $template->{payload_kind},
     spec => $template->{parser_spec_id}, top => $template->{top_rule},
     result_policy => $template->{result_policy}, on_error => 'fail',
     required_capabilities => copy($template->{required_capabilities}),
    },
   }),
  );
 };
 my $calls = 0;
 my $snapshot = copy($contract->{resolution_snapshot});
 for my $entry (@{$snapshot->{entries}}) {
  $entry->{compiled_authority} = sub { ++$calls; return $marker->() };
 }
 my $registry = LinkedSpec::StagedASTEnrichment->new(snapshot => $snapshot);
 my $options = copy($fixture->{options});
 $options->{caller_ceilings}{max_diagnostic_bytes} = $maximum;
 my $record = {maximum => $maximum};
 eval {
  $record->{result} = $registry->enrich_recursively(
   {nodes => [$marker->()]}, %$options, %{$fixture->{recursive}},
   cancelled => sub { 0 }, clock => sub { 0 },
  );
  1;
 } or do {
  my $error = $@;
  die $error unless LinkedSpec::StagedASTEnrichment::is_error($error);
  $record->{error} = {%$error};
 };
 $record->{callbacks} = $calls;
 print $json->encode($record), "\n";
}
