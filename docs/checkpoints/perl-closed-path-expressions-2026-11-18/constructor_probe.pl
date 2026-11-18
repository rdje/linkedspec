use strict;
use warnings;
use File::Spec ();
use JSON::PP ();

binmode STDIN, ':raw';
binmode STDOUT, ':raw';
my $json = JSON::PP->new->utf8->canonical;
my $input = $json->decode(do { local $/; <STDIN> });
my @results;
for my $request (@{$input->{requests}}) {
    my @args = @{$request->{arguments}};
    die "unbounded constructor arguments\n" unless @args >= 1 && @args <= 16;
    die "unqualified argument characters\n" if grep { ref($_) || /[^A-Za-z0-9_.\/-]/ } @args;
    my $method = $request->{method};
    die "unqualified constructor method\n" unless $method eq 'catfile' || $method eq 'catdir';
    my $value = $method eq 'catfile' ? File::Spec->catfile(@args) : File::Spec->catdir(@args);
    push @results, {request => $request, value => $value};
}
print $json->encode({os => $^O, perl_version => "$^V", file_spec_version => "$File::Spec::VERSION",
                     results => \@results});
