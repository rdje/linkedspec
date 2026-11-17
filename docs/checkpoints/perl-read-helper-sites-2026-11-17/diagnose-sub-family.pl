use strict;
use warnings;
use PPI ();
use JSON::PP ();
use Encode qw(encode_utf8);
use Digest::SHA qw(sha256_hex);
binmode STDIN, ':raw';
binmode STDOUT, ':raw';
my $request = JSON::PP->new->utf8->decode(do { local $/; <STDIN> });
die "PPI version\n" unless "$PPI::VERSION" eq $request->{ppi_version};
my @documents;
for my $input (@{$request->{documents}}) {
    my $source = $input->{source};
    die "source identity\n" unless sha256_hex(encode_utf8($source)) eq $input->{sha256};
    my $document = PPI::Document->new(\$source, readonly => 1);
    $document->index_locations;
    my @rows;
    for my $node (@{$document->find('PPI::Statement::Sub') || []}) {
        my @parts = $node->schildren;
        push @rows, {class => ref($node), isa_sub => $node->isa('PPI::Statement::Sub') ? JSON::PP::true : JSON::PP::false,
            location => [@{$node->location}[0..2]], head => @parts ? $parts[0]->content : undef};
    }
    push @documents, {path => $input->{path}, source_sha256 => $input->{sha256},
        roundtrip => $document->serialize eq $source ? JSON::PP::true : JSON::PP::false, rows => \@rows};
}
print JSON::PP->new->canonical->utf8->encode({ppi_version => "$PPI::VERSION", documents => \@documents}), "\n";
