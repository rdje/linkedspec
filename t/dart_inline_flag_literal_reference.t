use strict;
use warnings;
use JSON::PP ();
use Test::More;
use LinkedSpec ();

open my $file, '<:raw', 'tests/fixtures/dart_inline_flag_literal_cases.json' or die $!;
my $fixture = JSON::PP->new->utf8->decode(do {local $/; <$file>});
close $file or die $!;

for my $case (@{$fixture->{cases}}) {
 subtest $case->{id} => sub {
  my ($pattern, $input) = @{$case}{qw(pattern input)};
  my $reference = qr/$pattern/;
  my $expected = exists $case->{reference_matches} ? $case->{reference_matches} : $case->{matches};
  is(!!($input =~ $reference), !!$expected, 'independent Perl regex oracle');
  my $source = "Top::\n -> Done { return(\"hit\") }\n\nDone:\n /$pattern/\n";
  my (%context, $emitted);
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref=>\%context,
   dump_parser_source=>1, parser_source_ref=>\$emitted);
  is(ref($parser), 'CODE', 'public reference parser builds');
  my $copy = $input;
  my $value = $parser->(\$copy);
  is($value, $expected ? 'hit' : undef, 'public reference value');
  is($context{last_error}, undef, 'no handler error');
  my $quoted = "$reference";
  $quoted =~ s/\\/\\\\/g;
  $quoted =~ s/'/\\'/g;
  my $needle = "'$quoted'";
  for my $map (qw(dependency_regex_map dependency_slot_map recognition_regex_map)) {
   my ($body) = $emitted =~ /\b\Q$map\E\s*=>\s*\{(.*?)(?=\n[ \t]*\},?[ \t]*\n)/s;
   like($body // '', qr/\Q$needle\E/, "$map retains the authored pattern");
  }
 };
}
done_testing();
