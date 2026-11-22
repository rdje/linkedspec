package LinkedSpecTest::FactoryHistory;
use strict;
use warnings;
use JSON::PP ();
use Digest::SHA qw(sha256_hex);

sub new {
 my ($class, $recipe) = @_;
 open my $pipe, '-|', 'bash', 'tools/run_python_project_data.sh',
  'tools/factory_history.py', $recipe, '--perl', $^X
  or die "start factory history reader: $!";
 my $raw = do { local $/; <$pipe> };
 close $pipe or die "factory history reader failed: $?";
 my $value = JSON::PP->new->decode($raw);
 for my $path (keys %{$value->{coordinates}}) {
  open my $source, '<:raw', $path or die "read factory source $path: $!";
  my $bytes = do { local $/; <$source> };
  close $source or die "close factory source $path: $!";
  die "factory coordinate/source identity mismatch: $path"
   unless sha256_hex($bytes) eq $value->{coordinates}{$path}{current_sha256};
 }
 return bless $value, $class;
}

sub captured { return $_[0]->{captured} }

sub original_line {
 my ($self, $path, $line) = @_;
 my $lines = $self->{coordinates}{$path}{lines};
 die "no unchanged factory statement for $path line $line"
  unless ref($lines) eq 'HASH' && exists $lines->{$line};
 return $lines->{$line};
}

sub original_coordinates {
 my ($self, $value, $error_context) = @_;
 return [map {$self->original_coordinates($_, $error_context)} @$value]
  if ref($value) eq 'ARRAY';
 return {map {$_ => $self->original_coordinates($value->{$_}, /(?:^|_)(?:error|fatal)\z/ ? 1 : 0)} keys %$value}
  if ref($value) eq 'HASH';
 return $value if ref($value) || !defined($value) || !$error_context;
 my $copy = $value;
 $copy =~ s{(\bat )(perl/LinkedSpec/ActionIR/(?:FlowExpr|ControlFlow)\.pm)( line )(\d+)}
  {$1.$2.$3.$self->original_line($2,$4)}ge;
 return $copy;
}

1;
