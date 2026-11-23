use strict;
use warnings;
use JSON::PP ();
use LinkedSpec ();

@ARGV == 1 or die "usage: probe_perl_hash_splice.pl <fixture>\n";
open my $file, '<', $ARGV[0] or die $!;
my $codec = JSON::PP->new->canonical;
my $fixture = $codec->decode(do { local $/; <$file> });
close $file or die $!;
my @rows;
for my $entry (@{$fixture->{cases}}) {
 next unless $entry->{origin} eq 'original9';
 my $source = $fixture->{carrier}{prefix}.$entry->{body}.$fixture->{carrier}{suffix};
 my $row = {id=>$entry->{id}};
 my (%context, $emitted);
 my $ok = eval {
  my $lowered = LinkedSpec::call_spec_handler_subst('Top', $entry->{body});
  # These nine original bodies assign meta, then return one constructor value.
  # Get adds binding-presence bookkeeping to the assignment. Compare the actual
  # lowered return payload, rather than claiming identity for the whole body.
  my ($returned) = $lowered =~ /;\s*(return\b.*)\z/s;
  die "original body has no lowered return suffix" unless defined $returned;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref=>\%context,
   dump_parser_source=>1, parser_source_ref=>\$emitted);
  die "normal parser construction failed" unless ref($parser) eq 'CODE';
  my $input = $fixture->{carrier}{input};
  $row->{value} = $parser->(\$input);
  $row->{unsupported_hash} = index($lowered, 'LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER:hash') >= 0
   ? JSON::PP::true : JSON::PP::false;
  $row->{return_lowering_in_emitted} = defined($emitted) && index($emitted, $returned) >= 0
   ? JSON::PP::true : JSON::PP::false;
  my $error = $context{last_error};
  $row->{has_context_error} = defined($error) ? JSON::PP::true : JSON::PP::false;
  $row->{context_error_type} = defined($error) ? ref($error) || 'scalar' : undef;
  1;
 };
 if (!$ok) {
  my $error = $@;
  $row->{error} = "$error";
  $row->{error_type} = ref($error) || 'scalar';
 }
 push @rows, $row;
}
print $codec->encode(\@rows), "\n";
