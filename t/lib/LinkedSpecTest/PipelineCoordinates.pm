package LinkedSpecTest::PipelineCoordinates;
use strict;
use warnings;
use Cwd qw(abs_path);
use Digest::SHA qw(sha256_hex);
use File::Basename qw(dirname);

my $before_revision = 'e00770976328a86ec59590bdacd3c1a7aae80c5f';
my $source_path = 'perl/LinkedSpec/ActionIR/RewritePipeline.pm';
my $before_sha256 = '23b5570368b5a7ffe4d0c54f5eb01bc805c5ed7da437495e90c0b76956d42901';
my $dispatch = '  my $lowered_stmt = do { my $apply = $rewrite_by_id{$contract_id}{apply}; _capture_canonical_apply($apply, sub { $apply->(@_) }, $source_stmt, $lower_ctx) };';
# 2f0e16c63 moved the ordinary dispatch into the early-switch fallback arm.
# Admit that exact statement too; neither callback selection nor arguments changed.
my $fallback_dispatch = '   $lowered_stmt = do { my $apply = $rewrite_by_id{$contract_id}{apply}; _capture_canonical_apply($apply, sub { $apply->(@_) }, $source_stmt, $lower_ctx) };';

sub dispatch_line {
 my ($source) = @_;
 my ($inside, $routines) = (0, 0);
 my @sites;
 my @lines = split /\n/, $source, -1;
 for my $index (0 .. $#lines) {
  if ($lines[$index] =~ /\Asub\s+([A-Za-z_]\w*)\b/) {
   $inside = $1 eq '_lower_action_code_from_canonical_ir';
   ++$routines if $inside;
  }
  push @sites, $index + 1 if $inside &&
   ($lines[$index] eq $dispatch || $lines[$index] eq $fallback_dispatch);
 }
 die 'pipeline diagnostic dispatch source is missing, changed or ambiguous'
  unless $routines == 1 && @sites == 1;
 return $sites[0]
}

sub project_rows {
 my ($rows, $filename, $before_line, $current_line) = @_;
 die 'pipeline diagnostic rows must be an array' unless ref($rows) eq 'ARRAY';
 die 'invalid pipeline diagnostic coordinate'
  unless defined($filename) && !ref($filename) && length($filename) &&
   defined($before_line) && !ref($before_line) && $before_line =~ /\A[1-9][0-9]*\z/ &&
   defined($current_line) && !ref($current_line) && $current_line =~ /\A[1-9][0-9]*\z/;
 my %expected = map {$_ => 0} qw(array zero missing undefined);
 my @projected;
 for my $row (@$rows) {
  die 'invalid pipeline diagnostic row' unless ref($row) eq 'HASH' && defined($row->{kind});
  my %copy = %$row;
  if (exists $expected{$row->{kind}}) {
   die 'duplicate pipeline diagnostic kind' if $expected{$row->{kind}}++;
   die 'pipeline diagnostic does not identify the admitted source statement'
    unless defined($copy{error}) && !ref($copy{error}) &&
     $copy{error} =~ s/(\bat \Q$filename\E line )\Q$before_line\E(\.\n)\z/$1.$current_line.$2/e;
  } else {
   die 'unexpected pipeline diagnostic kind' if defined($copy{error});
  }
  push @projected, \%copy;
 }
 die 'missing pipeline diagnostic kind' if grep {$_ != 1} values %expected;
 return \@projected
}

sub project_expected {
 my ($rows, $loaded_filename) = @_;
 my $root = abs_path(dirname(__FILE__).'/../../..');
 die 'pipeline diagnostic module is not the owned source'
  unless defined(abs_path($loaded_filename)) &&
   abs_path($loaded_filename) eq abs_path("$root/$source_path");
 open my $history, '-|', 'git', '-C', $root, 'show', "$before_revision:$source_path"
  or die "read admitted pipeline source: $!";
 my $before = do {local $/; <$history>};
 close $history or die 'admitted pipeline Git source is unavailable';
 die 'admitted pipeline source identity differs' unless sha256_hex($before) eq $before_sha256;
 open my $current_input, '<:raw', $loaded_filename or die "read owned pipeline source: $!";
 my $current = do {local $/; <$current_input>};
 close $current_input or die "close owned pipeline source: $!";
 # Close both readers before the probe: open readers can alter native Perl errors.
 return project_rows($rows, $loaded_filename, dispatch_line($before), dispatch_line($current))
}

1;
