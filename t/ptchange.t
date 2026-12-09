use strict;
use warnings;
use utf8;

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
my $script = File::Spec->catfile($Bin, '..', 'perl', 'ptchange.pl');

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

sub run_ptchange {
 my (@arguments) = @_;
 my $errors = gensym();
 my $pid = open3(undef, my $output, $errors, $^X, $script, @arguments);
 local $/;
 my $stdout = <$output> // '';
 my $stderr = <$errors> // '';
 waitpid $pid, 0;
 return ($? >> 8, $stdout, $stderr);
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

done_testing();
