package LinkedSpec::Numeric;

use 5.010;
use strict;
use warnings;

use B ();
use POSIX ();
use Scalar::Util qw(looks_like_number);

our $CONTRACT_ID = 'linkedspec-scalar-numeric-v1';

my $NUMERIC_FLAGS = B::SVp_IOK() | B::SVp_NOK();
my %UNARY_HELPER = map { $_ => 1 } qw(num_abs num_floor num_ceil num_round);
my %VARIADIC_HELPER = map { $_ => 1 } qw(num_add num_mul num_min num_max);
my %BINARY_HELPER = map { $_ => 1 } qw(num_sub num_div num_mod num_eq num_ne num_gt num_ge num_lt num_le);
my %SYMBOL_HELPER = (
 '+' => 'num_add', '-' => 'num_sub', '*' => 'num_mul', '/' => 'num_div', '%' => 'num_mod',
 '==' => 'num_eq', '!=' => 'num_ne', '>' => 'num_gt', '>=' => 'num_ge', '<' => 'num_lt', '<=' => 'num_le',
);

sub scalar_helper_name {
 my ($name) = @_;
 return undef unless defined($name) && !ref($name);
 my $helper = $SYMBOL_HELPER{$name} // $name;
 $helper = 'num_'.$helper unless $helper =~ /\Anum_/;
 return $helper if $UNARY_HELPER{$helper} || $VARIADIC_HELPER{$helper}
  || $BINARY_HELPER{$helper} || $helper eq 'num_clamp';
 return undef
}

# Array reducers use the Perl aggregate policy independently of CONTRACT_ID.
# Terms must match the legacy decimal spelling.
sub array_helper_name {
 my ($name) = @_;
 return undef unless defined($name) && !ref($name);
 my $helper = $name =~ /\Anum_/ ? $name : 'num_'.$name;
 return $helper if $helper =~ /\Anum_(?:sum|avg|median|range|min|max)\z/;
 return undef
}

sub array_selected_value {
 my ($value) = @_;
 # The legacy match also admits overloaded operands and Unicode decimal
 # characters Perl cannot convert. Preserve those values and empty results.
 return $value if !defined($value) || ref($value) || !looks_like_number($value);
 return 0 + $value
}

sub evaluate_array {
 my ($helper, $source) = @_;
 $helper = array_helper_name($helper);
 return undef unless defined($helper) && ref($source) eq 'ARRAY';
 # Perl may cache string or numeric representations on the scalar it reads.
 # Work on local copies so the source keeps its original value kinds.
 foreach my $operand (@$source) {
  my $term = $operand;
  return undef unless defined($term) && $term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/;
 }
 if ($helper eq 'num_sum' || $helper eq 'num_avg') {
  my $total = 0;
  foreach my $operand (@$source) {
   my $term = $operand;
   $total += $term;
  }
  return $total if $helper eq 'num_sum';
  return @$source ? $total / @$source : undef
 }
 return undef unless @$source;
 if ($helper eq 'num_median') {
  my @terms = @$source;
  @terms = sort { $a <=> $b } @terms;
  my $middle = int(@terms / 2);
  return @terms % 2
   ? array_selected_value($terms[$middle])
   : ($terms[$middle - 1] + $terms[$middle]) / 2
 }
 if ($helper eq 'num_min' || $helper eq 'num_max') {
  my $selected;
  foreach my $operand (@$source) {
   my $term = $operand;
   $selected = $term if !defined($selected)
    || ($helper eq 'num_min' ? $term < $selected : $term > $selected);
  }
  return array_selected_value($selected)
 }
 my ($minimum, $maximum, $seen);
 foreach my $operand (@$source) {
  my $term = $operand;
  if ($seen) {
   $minimum = $term if $term < $minimum;
   $maximum = $term if $term > $maximum;
  } else {
   ($minimum, $maximum, $seen) = ($term, $term, 1);
  }
 }
 return $maximum - $minimum
}

sub arity_is_valid {
 my ($helper, $argc) = @_;
 return 0 unless defined($helper);
 return $argc == 1 if $UNARY_HELPER{$helper};
 return $argc >= 2 if $VARIADIC_HELPER{$helper};
 return $argc == 2 if $BINARY_HELPER{$helper};
 return $argc == 3 if $helper eq 'num_clamp';
 return 0
}

sub scalar_number {
 my ($value) = @_;
 return undef unless defined($value) && !ref($value);
 my $flags = B::svref_2object(\$value)->FLAGS;
 my $number;
 if ($flags & $NUMERIC_FLAGS) {
  $number = 0 + $value;
 } elsif ($value =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/) {
  $number = 0 + $value;
 } else {
  return undef;
 }
 return POSIX::isfinite($number) ? $number : undef
}

sub is_nonnegative_whole_number {
 my ($value) = @_;
 return 0 unless defined($value) && !ref($value);
 my $flags = B::svref_2object(\$value)->FLAGS;
 # A string can also carry a cached numeric representation.
 return 0 if $flags & B::SVf_POK();
 return 0 unless $flags & (B::SVf_IOK() | B::SVf_NOK());
 return POSIX::isfinite($value) && $value >= 0 && $value == int($value)
}

sub array_count {
 my ($value) = @_;
 return $value if is_nonnegative_whole_number($value);
 return 0 unless defined($value) && $value =~ /\A-?\d+\z/;
 return $value < 0 ? 0 : $value
}

# Earlier emitted handlers call this entry point.
sub drop_front_count {
 return array_count(@_)
}

sub _normalized {
 my ($value) = @_;
 return undef unless defined($value) && POSIX::isfinite($value);
 return 0 if $value == 0;
 return $value
}

sub _integer_remainder {
 my ($dividend, $divisor) = @_;
 my $dividend_is_native = B::svref_2object(\$dividend)->FLAGS & B::SVf_IOK();
 my $divisor_is_native = B::svref_2object(\$divisor)->FLAGS & B::SVf_IOK();
 return $dividend % $divisor if $dividend_is_native && $divisor_is_native;

 # Keep every digit of each represented whole operand before taking the remainder.
 require Math::BigInt;
 no warnings 'once';
 local $Math::BigInt::accuracy;
 local $Math::BigInt::precision;
 my $exact_dividend = $dividend_is_native ? "$dividend" : sprintf('%.0f', $dividend);
 my $exact_divisor = $divisor_is_native ? "$divisor" : sprintf('%.0f', $divisor);
 return 0 + Math::BigInt->new($exact_dividend)->bmod($exact_divisor)->bstr()
}

sub evaluate {
 my ($helper, @args) = @_;
 return undef unless arity_is_valid($helper, scalar(@args));

 my @numbers;
 foreach my $arg (@args) {
  my $number = scalar_number($arg);
  return undef unless defined($number);
  push @numbers, $number;
 }

 my $result;
 if ($helper eq 'num_add') {
  $result = 0;
  $result += $_ for @numbers;
 } elsif ($helper eq 'num_mul') {
  $result = 1;
  $result *= $_ for @numbers;
 } elsif ($helper eq 'num_sub') {
  $result = $numbers[0] - $numbers[1];
 } elsif ($helper eq 'num_div') {
  return undef if $numbers[1] == 0;
  $result = $numbers[0] / $numbers[1];
 } elsif ($helper eq 'num_mod') {
  my ($dividend, $divisor) = map { int($_) } @numbers;
  return undef if $divisor == 0 || $numbers[0] != $dividend || $numbers[1] != $divisor;
  $result = _integer_remainder($dividend, $divisor);
 } elsif ($helper eq 'num_abs') {
  $result = abs($numbers[0]);
 } elsif ($helper eq 'num_floor') {
  $result = POSIX::floor($numbers[0]);
 } elsif ($helper eq 'num_ceil') {
  $result = POSIX::ceil($numbers[0]);
 } elsif ($helper eq 'num_round') {
  $result = int($numbers[0]);
  my $fraction = $numbers[0] - $result;
  ++$result if $fraction >= 0.5;
  --$result if $fraction <= -0.5;
 } elsif ($helper eq 'num_min') {
  $result = $numbers[0];
  foreach my $number (@numbers[1 .. $#numbers]) {
   $result = $number if $number < $result;
  }
 } elsif ($helper eq 'num_max') {
  $result = $numbers[0];
  foreach my $number (@numbers[1 .. $#numbers]) {
   $result = $number if $number > $result;
  }
 } elsif ($helper eq 'num_clamp') {
  return undef if $numbers[1] > $numbers[2];
  $result = $numbers[0] < $numbers[1] ? $numbers[1]
          : $numbers[0] > $numbers[2] ? $numbers[2]
          : $numbers[0];
 } elsif ($helper eq 'num_eq') {
  $result = $numbers[0] == $numbers[1] ? 1 : 0;
 } elsif ($helper eq 'num_ne') {
  $result = $numbers[0] != $numbers[1] ? 1 : 0;
 } elsif ($helper eq 'num_gt') {
  $result = $numbers[0] > $numbers[1] ? 1 : 0;
 } elsif ($helper eq 'num_ge') {
  $result = $numbers[0] >= $numbers[1] ? 1 : 0;
 } elsif ($helper eq 'num_lt') {
  $result = $numbers[0] < $numbers[1] ? 1 : 0;
 } elsif ($helper eq 'num_le') {
  $result = $numbers[0] <= $numbers[1] ? 1 : 0;
 }
 return _normalized($result)
}

1;
