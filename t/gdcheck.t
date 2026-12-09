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

subtest 'added and removed keys retain every occurrence and row mask' => sub {
 my $config = checkinfo(['checkinfo', [['lineids', ['Sample 0']]]]);
 my $added = [['same', 11, 'first'], ['other', 7, 'middle'], ['same', 22, 'last']];
 my $baseline = [];
 is_deeply(gd_check($config, 'Sample', $baseline, $added),
  [[[], [], []], [[], [], []], [[], [], []]], 'marks each added column');
 is_deeply($baseline, $added, 'copies every addition in incoming row order');
 my ($copied) = grep { $_->[0] eq 'same' } @$baseline;
 $added->[0][1] = -1;
 is($copied->[1], 11, 'the baseline receives a copy of the added row');

 my $original = [['same', 11, 'first'], ['keep', 7, 'middle'], ['same', 22, 'last']];
 my $remaining = [['keep', 7, 'middle']];
 is_deeply(gd_check($config, 'Sample', $original, $remaining),
  [[{}, {}, {}], undef, [{}, {}, {}]], 'marks both removals at their original indices');
 is_deeply($original, [['same', 11, 'first'], ['keep', 7, 'middle'], ['same', 22, 'last']],
  'removal masks leave the original rows available for reporting');
};

subtest 'matching duplicate keys keep occurrence order when counts differ' => sub {
 my $config = checkinfo(['checkinfo', [['lineids', ['Sample 0']]]]);
 my $baseline = [['same', 11, 'first'], ['keep', 7, 'middle'], ['same', 22, 'second']];
 my $fewer = [['same', 11, 'first'], ['keep', 7, 'middle']];
 is_deeply(gd_check($config, 'Sample', $baseline, $fewer),
  [undef, undef, [{}, {}, {}]], 'only the trailing occurrence is removed');
 is_deeply($baseline, [['same', 11, 'first'], ['keep', 7, 'middle'], ['same', 22, 'second']],
  'the baseline retains matched and removed rows');

 my $current = [['same', 11, 'first'], ['keep', 7, 'middle']];
 my $incoming = [['same', 11, 'first'], ['same', 22, 'second'], ['new', 3, 'new'],
  ['keep', 7, 'middle'], ['same', 33, 'third']];
 is_deeply(gd_check($config, 'Sample', $current, $incoming),
  [undef, undef, [[], [], []], [[], [], []], [[], [], []]],
  'marks all unmatched incoming rows, including a distinct key');
 is_deeply($current, [['same', 11, 'first'], ['keep', 7, 'middle'], ['same', 22, 'second'],
  ['new', 3, 'new'], ['same', 33, 'third']], 'appends unmatched occurrences in incoming order');
};

subtest 'duplicate keys retain the numeric comparison policy' => sub {
 my $config = comparison_config('10');
 my $baseline = [['same', 11], ['unique', 100], ['same', 22]];
 my $incoming = [['same', 111], ['unique', 125], ['same', 222]];
 my ($warnings, $masks);
 {
  open my $output, '>', \$warnings or die "cannot capture comparison warnings: $!";
  local *STDOUT = $output;
  $masks = gd_check($config, 'Sample', $baseline, $incoming);
 }
 is_deeply($masks, [undef, [undef, 'above']], 'only the unique matching key gets a numeric mask');
 like($warnings, qr/LineID \*same\* is \*\*NOT\*\* unique/,
  'the existing duplicate comparison warning is preserved');
 is_deeply($baseline, [['same', 11], ['unique', 100], ['same', 22]],
  'equal duplicate counts leave the baseline unchanged');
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

subtest 'DEFAULT requires exactly one quoted pattern' => sub {
 my $program = <<'PERL';
my ($utility, $description) = @ARGV;
require $utility;
my ($section) = $description =~ /^(\S+)/;
my $patterns = checkinfo_uniquify(['uniquify', [$description]]);
print defined($patterns->{$section}) ? "$patterns->{$section}\n" : "<undefined>\n";
PERL
 my $diagnostic = "(a2xhs)(checkinfo-uniquify) -E- 'DEFAULT' should have exactly *one* RE.\n";
 for my $case (
  ['DEFAULT', 1, $diagnostic],
  ['DEFAULT "one"', 0, "one\n"],
  ['DEFAULT "one" "two"', 1, $diagnostic],
  ['DEFAULT ' . join(' ', map { qq{"pattern$_"} } 1 .. 10), 1, $diagnostic],
  ['Section "one" "two"', 0, "one\n"],
 ) {
  my ($description, $expected_status, $expected_output) = @$case;
  open my $child, '-|', $^X, '-e', $program, "$Bin/../perl/gdcheck.pl", $description
   or die "cannot run the uniquify parser: $!";
  my $output = do { local $/; <$child> };
  close $child;
  my $status = $? >> 8;
  is($status, $expected_status, "$description returns the expected status");
  is($output, $expected_output, "$description returns the expected output");
 }
};

done_testing();
