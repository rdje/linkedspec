use strict;
use warnings;
use FindBin qw($Bin);
use Test::More;

require "$Bin/../perl/gdcheck.pl";

sub comparison_config {
 my ($tolerance) = @_;
 return checkinfo(['checkinfo', [
  ['lineids', ['Sample 0']],
  ['numbers', [['Sample', ["1 $tolerance"]]]],
  ['diff', ['above "above"', 'below "below"', 'notequal "different"']],
 ]]);
}

subtest 'signed baselines use the same relative tolerance magnitude' => sub {
 my $config = comparison_config('10');
 for my $case (
  [-100, -100, []],
  [-100, -95, []],
  [-100, -105, []],
  [-100, -90, []],
  [-100, -110, []],
  [-100, -89, [[undef, 'above']]],
  [-100, -111, [[undef, 'below']]],
  [100, 100, []],
  [100, 105, []],
  [100, 95, []],
  [100, 110, []],
  [100, 90, []],
  [100, 111, [[undef, 'above']]],
  [100, 89, [[undef, 'below']]],
  [-12.5, -11.25, []],
  [12.5, 11.25, []],
  [0, 0, []],
  [0, 1, [[undef, 'above']]],
  [0, -1, [[undef, 'below']]],
 ) {
  my ($baseline, $value, $expected) = @$case;
  my $base_rows = [['key', $baseline, 'retained']];
  my $new_rows = [['key', $value, 'retained']];
  is_deeply(gd_check($config, 'Sample', $base_rows, $new_rows),
   $expected, "$baseline to $value gives the expected mask");
  is_deeply($base_rows, [['key', $baseline, 'retained']],
   "$baseline to $value preserves the keyed baseline row");
 }
};

subtest 'zero tolerance and exact comparison retain their masks' => sub {
 my $zero = comparison_config('0');
 my $exact = comparison_config('-');
 is_deeply(gd_check($zero, 'Sample', [['key', -5]], [['key', -5]]),
  [], 'zero percentage admits equality');
 is_deeply(gd_check($zero, 'Sample', [['key', -5]], [['key', -4]]),
  [[undef, 'above']], 'zero percentage keeps the comparison direction');
 is_deeply(gd_check($exact, 'Sample', [['key', -5]], [['key', -5]]),
  [], 'exact comparison admits equality');
 is_deeply(gd_check($exact, 'Sample', [['key', -5]], [['key', -4]]),
  [[undef, 'different']], 'exact comparison uses the difference mask');
};

subtest 'an empty numeric column description is rejected' => sub {
 my ($message, $config);
 {
  open my $output, '>', \$message or die "cannot capture configuration error: $!";
  local *STDOUT = $output;
  $config = checkinfo_numbers_sec(['Sample', ['']]);
 }
 ok(!defined($config), 'the malformed column has no parsed configuration');
 like($message, qr/Column description should have one or two numbers provided/,
  'configuration emits the existing diagnostic');
};

done_testing();
