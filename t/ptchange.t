use strict;
use warnings;
use utf8;

use Cwd qw(getcwd);
use Errno qw(ENOSYS EOPNOTSUPP EPERM);
use File::Copy qw(copy);
use File::Path qw(make_path);
use File::Spec;
use File::Temp qw(tempdir);
use FindBin qw($Bin);
use IPC::Open3;
use Symbol qw(gensym);
use Test::More;

my $scratch_root = File::Spec->catdir($Bin, '..', '.linkedspec-data', 'scratch');
make_path($scratch_root);
my $scratch = tempdir('ptchange-test-XXXXXXXX', DIR => $scratch_root, CLEANUP => 1);
my $fixture_root = File::Spec->catdir($scratch, 'checkout');
my $fixture_perl = File::Spec->catdir($fixture_root, 'perl');
make_path($fixture_perl);
my $script = File::Spec->catfile($fixture_perl, 'ptchange.pl');
copy(File::Spec->catfile($Bin, '..', 'perl', 'ptchange.pl'), $script)
 or die "cannot copy ptchange into test checkout: $!";
chmod 0755, $script or die "cannot make the test executable: $!";

sub write_bytes {
 my ($path, $bytes) = @_;
 open my $file, '>:raw', $path or die "cannot write '$path': $!";
 print {$file} $bytes or die "cannot write '$path': $!";
 close $file or die "cannot close '$path': $!";
}

sub read_bytes {
 my ($path) = @_;
 open my $file, '<:raw', $path or die "cannot read '$path': $!";
 local $/;
 return <$file> // '';
}

sub run_command {
 my (@command) = @_;
 my $errors = gensym();
 my $pid = open3(undef, my $output, $errors, @command);
 local $/;
 my $stdout = <$output> // '';
 my $stderr = <$errors> // '';
 waitpid $pid, 0;
 return ($? >> 8, $stdout, $stderr);
}

sub run_ptchange {
 return run_command($^X, $script, @_);
}

my $source = <<'SDC';
# preserved input
set_input_delay -clock [get_clocks {boundary_clk}] 1.0 [get_pins {input_port}]
SDC
my $expected = <<'SDC';
# preserved input
set_input_delay -clock [get_clocks {boundary_clk}] 1.0 [get_ports {input_port}]
SDC

subtest 'literal input filenames retain constraints and clock output' => sub {
 for my $case (
  ['plain', 'plain.sdc'], ['spaced', 'with spaces.sdc'],
  ['unicode', 'café input.sdc'], ['punctuation', 'signal [top].sdc'],
 ) {
  my ($label, $name) = @$case;
  my $input = File::Spec->catfile($scratch, $name);
  my $output = File::Spec->catfile($scratch, "$label-constraints.sdc");
  my $clock = File::Spec->catfile($scratch, "$label-clock.tcl");
  write_bytes($input, $source);
  my ($status, undef, $stderr) = run_ptchange($input, $clock, $output);
  is($status, 0, "$label input exits successfully");
  is($stderr, '', "$label input produces no diagnostic");
  is(read_bytes($output), $expected, "$label input produces the expected constraints");
  like(-f $clock ? read_bytes($clock) : '', qr/foreach mypotential_clk \[list boundary_clk\]/,
   "$label input produces the expected clock script");
 }
};

subtest 'invalid inputs fail before writing either output' => sub {
 my $missing = File::Spec->catfile($scratch, 'missing.sdc');
 my $empty = File::Spec->catfile($scratch, 'empty.sdc');
 write_bytes($empty, '');
 for my $case (
  ['missing', $missing, qr/Input file .*missing\.sdc.*regular file/],
  ['directory', $scratch, qr/Input file .*regular file/],
  ['empty', $empty, qr/Input file .*empty\.sdc.*empty/],
 ) {
  my ($label, $input, $diagnostic) = @$case;
  my $output = File::Spec->catfile($scratch, "$label-constraints.sdc");
  my $clock = File::Spec->catfile($scratch, "$label-clock.tcl");
  my ($status, undef, $stderr) = run_ptchange($input, $clock, $output);
  isnt($status, 0, "$label input fails");
  like($stderr, $diagnostic, "$label diagnostic describes the input failure");
  ok(!-e $output && !-e $clock, "$label failure leaves both output paths untouched");
 }
};

subtest 'outputs use literal filenames and preserve the generated text' => sub {
 my $input = File::Spec->catfile($scratch, 'plain.sdc');
 my $output = File::Spec->catfile($scratch, 'updated café [top].sdc ');
 my $clock = File::Spec->catfile($scratch, 'clocks [top].tcl ');
 my ($status, undef, $stderr) = run_ptchange($input, $clock, $output);
 is($status, 0, 'literal output paths succeed');
 is($stderr, '', 'literal output paths produce no diagnostic');
 is(-f $output ? read_bytes($output) : undef, $expected, 'constraints use the exact filename');
 like(-f $clock ? read_bytes($clock) : '', qr/foreach mypotential_clk \[list boundary_clk\]/,
  'clock script uses the exact filename');
};

subtest 'regeneration replaces writable regular outputs' => sub {
 my $input = File::Spec->catfile($scratch, 'plain.sdc');
 my $output = File::Spec->catfile($scratch, 'replacement.sdc');
 my $clock = File::Spec->catfile($scratch, 'replacement.tcl');
 my $expected_clock = read_bytes(File::Spec->catfile($scratch, 'plain-clock.tcl'));
 write_bytes($output, "old constraints\n");
 write_bytes($clock, "old clocks\n");
 chmod 0640, $output or die "cannot set test output permissions: $!";
 my ($status, undef, $stderr) = run_ptchange($input, $clock, $output);
 is($status, 0, 'regeneration replaces existing files');
 is($stderr, '', 'regeneration produces no diagnostic');
 is(read_bytes($output), $expected, 'constraints are replaced with the converted text');
 is(read_bytes($clock), $expected_clock, 'clock script is replaced with the generated text');
 is((stat($output))[2] & 0777, 0640, 'replacement keeps the existing output permissions');
};

subtest 'new outputs install with hard links unavailable' => sub {
 my $input = File::Spec->catfile($scratch, 'plain.sdc');
 my $output = File::Spec->catfile($scratch, 'new constraints.sdc');
 my $clock = File::Spec->catfile($scratch, 'new clocks.tcl');
 my $expected_clock = read_bytes(File::Spec->catfile($scratch, 'plain-clock.tcl'));
 my $runner = <<'PERL';
use Errno qw(EOPNOTSUPP);
BEGIN { *CORE::GLOBAL::link = sub { $! = EOPNOTSUPP; return 0; } }
my $program = shift @ARGV;
$0 = $program;
do $program;
die $@ if length $@;
PERL
 my ($status, undef, $stderr) = run_command($^X, '-e', $runner, $script, $input, $clock, $output);
 is($status, 0, 'both new outputs install');
 is($stderr, '', 'the install produces no diagnostic');
 is(-f $output ? read_bytes($output) : undef, $expected, 'constraints retain their converted text');
 is(-f $clock ? read_bytes($clock) : undef, $expected_clock, 'clock script retains its generated text');
};

subtest 'invalid clock destinations leave existing constraints untouched' => sub {
 my $input = File::Spec->catfile($scratch, 'plain.sdc');
 my $output = File::Spec->catfile($scratch, 'old constraints.sdc');
 my $missing_parent = File::Spec->catfile($scratch, 'missing parent', 'clocks.tcl');
 for my $clock ('', $scratch, $missing_parent) {
  write_bytes($output, "previous constraints\n");
  my ($status, undef, $stderr) = run_ptchange($input, $clock, $output);
  isnt($status, 0, 'invalid clock output fails');
  like($stderr, qr/clock output/, 'diagnostic identifies the clock destination');
  is(read_bytes($output), "previous constraints\n", 'existing constraints survive');
 }
};

subtest 'output aliases cannot replace the input or another output' => sub {
 my $input = File::Spec->catfile($scratch, 'protected source.sdc');
 my $output = File::Spec->catfile($scratch, 'shared output.sdc');
 my $clock = File::Spec->catfile($scratch, 'other clock.tcl');
 my $hard_link = File::Spec->catfile($scratch, 'source hard link.sdc');
 write_bytes($input, $source);
 my $hard_link_created = link $input, $hard_link;
 if (!$hard_link_created && $! != EOPNOTSUPP && $! != ENOSYS && $! != EPERM) {
  die "cannot link test input: $!";
 }
 for my $alias ($input, $hard_link) {
  SKIP: {
   skip 'scratch filesystem lacks hard-link support', 4 if $alias eq $hard_link && !$hard_link_created;
   write_bytes($input, $source);
   my ($status, undef, $stderr) = run_ptchange($input, $clock, $alias);
   isnt($status, 0, 'input alias fails');
   like($stderr, qr/same file as input/, 'diagnostic identifies the input collision');
   is(read_bytes($input), $source, 'source bytes survive');
   ok(!-e $clock, 'clock output is unwritten');
  }
 }

 write_bytes($input, $source);
 my $alternate = File::Spec->catfile($scratch, '.', 'shared output.sdc');
 my ($status, undef, $stderr) = run_ptchange($input, $alternate, $output);
 isnt($status, 0, 'two outputs at one destination fail');
 like($stderr, qr/same output file/, 'diagnostic identifies the output collision');
 ok(!-e $output, 'no output is installed');

 SKIP: {
  skip 'scratch filesystem distinguishes case variants', 3
   unless -f File::Spec->catfile($scratch, 'PLAIN.SDC');
  my $lower = File::Spec->catfile($scratch, 'case alias.sdc');
  my $upper = File::Spec->catfile($scratch, 'CASE ALIAS.SDC');
  my ($case_status, undef, $case_stderr) = run_ptchange($input, $lower, $upper);
  isnt($case_status, 0, 'two absent case aliases fail');
  like($case_stderr, qr/same output file/, 'case collision names its destination');
  ok(!-e $lower && !-e $upper, 'case aliases leave no new output');
 }

 my $output_staging = File::Spec->catdir($fixture_root, '.linkedspec-data', 'scratch');
 opendir my $dir, $output_staging or die "cannot inspect output staging directory: $!";
 my @staging_files = grep { /^\.ptchange-/ } readdir $dir;
 is_deeply(\@staging_files, [], 'output staging files are removed');
};

subtest 'a clock destination is unused when the source has no clock references' => sub {
 my $input = File::Spec->catfile($scratch, 'without clocks.sdc');
 my $output = File::Spec->catfile($scratch, 'without clocks output.sdc');
 write_bytes($input, "# no clock references\n");
 my ($status, undef, $stderr) = run_ptchange($input, $input, $output);
 is($status, 0, 'unused clock argument does not restrict the constraint output');
 is($stderr, '', 'unused clock argument produces no diagnostic');
 is(read_bytes($output), "# no clock references\n", 'constraints are still written');
 is(read_bytes($input), "# no clock references\n", 'unused clock argument cannot overwrite input');
};

subtest 'checkout-local default and direct execution work from another directory' => sub {
 my $caller = File::Spec->catdir($scratch, 'another working directory');
 make_path($caller);
 my $input = File::Spec->catfile($scratch, 'without clocks.sdc');
 my $caller_output = File::Spec->catfile($caller, 'ptchange-of.txt');
 my $default_output = File::Spec->catfile($fixture_root, '.linkedspec-data', 'scratch', 'ptchange-of.txt');
 my $direct_output = File::Spec->catfile($caller, 'direct output.sdc');
 write_bytes($caller_output, "previous caller data\n");

 my $previous_cwd = getcwd() // die "cannot identify the test working directory: $!";
 chdir $caller or die "cannot enter test working directory: $!";
 my ($status, undef, $stderr) = run_ptchange($input);
 my ($direct_status, undef, $direct_stderr) = eval { run_command($script, $input, '', 'direct output.sdc') };
 my $direct_error = $@;
 chdir $previous_cwd or die "cannot restore the test working directory: $!";

 is($status, 0, 'implicit output succeeds from another directory');
 is($stderr, '', 'implicit output produces no diagnostic');
 is(-f $default_output ? read_bytes($default_output) : undef, "# no clock references\n",
  'implicit output is rooted at the script checkout');
 is(read_bytes($caller_output), "previous caller data\n", 'caller directory file is preserved');
 is($direct_error, '', 'the executable finds Perl on PATH');
 is($direct_status, 0, 'direct execution succeeds');
 is($direct_stderr, '', 'direct execution produces no diagnostic');
 is(-f $direct_output ? read_bytes($direct_output) : undef, "# no clock references\n",
  'explicit relative output still uses the caller directory');
};

done_testing();
