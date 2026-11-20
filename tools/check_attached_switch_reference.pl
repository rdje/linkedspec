use strict;
use warnings;
use utf8;
use JSON::PP;
use Encode qw(encode decode);
use Test::More;
use FindBin;
use lib "$FindBin::Bin/../perl";
use LinkedSpec;

# The fixture is authored input, never populated from either backend's output.
my $path = "$FindBin::Bin/../dart/test/fixtures/attached_switch_contract.json";
open my $fh, '<:raw', $path or die "read $path: $!";
my $fixture;
{ local $/; $fixture = JSON::PP->new->utf8->decode(<$fh>); }
my %seen;
for my $row (@{$fixture->{cases}}) {
 my $id = $row->{id};
 ok(!$seen{$id}++, "$id unique authored case");
 my $source = $row->{action};
 # Structural parse errors use Unicode scalars; existing contract diagnostics
 # retain their AST UTF-16 offsets. Check both against the authored source.
 for my $diagnostic (@{$row->{diagnostics} // []}, $row->{reject} // ()) {
  my ($start, $end) = @{$diagnostic->{span}};
  my $units = $diagnostic->{span_unit} eq 'utf16'
   ? encode('UTF-16LE', $source) : undef;
  my $length = defined($units) ? length($units) / 2 : length($source);
  ok($start >= 0 && $end > $start && $end <= $length, "$id bounded span");
  my $fragment = defined($units)
   ? decode('UTF-16LE', substr($units, 2 * $start, 2 * ($end - $start)))
   : substr($source, $start, $end - $start);
  like($fragment, $diagnostic->{code} eq 'unknown_helper' ? qr/^mystery_probe\(1\)$/
   : $diagnostic->{code} eq 'duplicate_switch_default' ? qr/^default.*\}$/s
   : qr/^(?:case\(\)|default\(1\))$/, "$id exact diagnostic fragment");
 }
 next if exists $row->{reject}; # Rejection is covered by t/attached_switch_validation.t.
 my $lowered = LinkedSpec::call_spec_handler_subst('Top', $source);
 for my $diagnostic (@{$row->{diagnostics}}) {
  like($lowered, qr/LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER:mystery_probe/,
   "$id retains unknown helper in public lowering");
 }
 my $execute = eval 'sub { my $result = 0; ' . $lowered . '; return $result }';
 is($@, '', "$id reference lowering compiles");
 next unless ref($execute) eq 'CODE';
 # Perl's unsupported sentinel is not Dart's runtime-error oracle.
 my $value = eval { $execute->() };
 is($@, '', "$id reference lowering executes");
 is($value, $row->{value}, "$id authored semantic value") if exists $row->{value};
}
done_testing;
