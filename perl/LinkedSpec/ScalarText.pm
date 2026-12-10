package LinkedSpec::ScalarText;

use 5.010;
use strict;
use warnings;

use B ();
use JSON::PP ();
use POSIX ();

# The arguments have already been evaluated. Work on local scalar copies so
# host representation caches cannot change an argument's kind at the caller.
sub concatenate {
 my @parts;
 foreach my $value (@_) {
  my $text = _scalar_text($value);
  return undef unless defined $text;
  push @parts, $text;
 }
 return join '', @parts
}

sub _scalar_text {
 my ($value) = @_;
 return undef unless defined $value;
 if (ref($value)) {
  return $value ? '1' : '0' if JSON::PP::is_bool($value);
  return undef;
 }
 my $flags = B::svref_2object(\$value)->FLAGS;
 # Public string and integer flags preserve authored text and exact native
 # integers even if Perl also cached a conversion to a different kind.
 return "$value" if $flags & (B::SVf_POK() | B::SVf_IOK());
 return _finite_number_text($value) if $flags & B::SVf_NOK();
 return "$value"
}

sub _finite_number_text {
 my ($value) = @_;
 return undef unless POSIX::isfinite($value);
 return '0' if $value == 0;
 my $sign = $value < 0 ? '-' : '';
 my $magnitude = abs($value);
 my ($digits, $exponent);
 local $!;

 # Seventeen significant digits suffice for a binary64 round trip. At powers
 # of two the rounding interval can be asymmetric. If the nearest decimal
 # misses it, also try the adjacent decimal on the other side of the value.
 foreach my $precision (1 .. 17) {
  my $candidate = sprintf('%.*e', $precision - 1, $magnitude);
  ($digits, $exponent) = split /e/, $candidate;
  $digits =~ tr/.//d;
  $exponent -= $precision - 1;

  my $parsed = POSIX::strtod($candidate);
  last if $parsed == $magnitude;
  my $direction = $parsed < $magnitude ? 1 : -1;
  my $adjacent = $digits + $direction;
  my $adjacent_exponent = $exponent;
  if ($direction < 0 && $digits =~ /\A10*\z/) {
   # Just below a power of ten, the same precision has one smaller place.
   $adjacent = '9' x $precision;
   --$adjacent_exponent;
  }
  if (POSIX::strtod($adjacent . 'e' . $adjacent_exponent) == $magnitude) {
   $digits = "$adjacent";
   $exponent = $adjacent_exponent;
   last;
  }
 }
 return $sign . _expand_decimal($digits, $exponent)
}

sub _expand_decimal {
 my ($digits, $exponent) = @_;
 return $digits . ('0' x $exponent) if $exponent >= 0;
 my $point = length($digits) + $exponent;
 my $text = $point <= 0
  ? '0.' . ('0' x -$point) . $digits
  : substr($digits, 0, $point) . '.' . substr($digits, $point);
 $text =~ s/0+\z//;
 $text =~ s/\.\z//;
 return $text
}

1;
