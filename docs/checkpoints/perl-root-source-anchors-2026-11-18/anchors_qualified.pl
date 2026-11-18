use strict;
use warnings;
use PPI ();
use JSON::PP ();
use Encode qw(encode_utf8);
use Digest::SHA qw(sha256_hex);
use Scalar::Util qw(refaddr);

# Parse supplied text only. Never require, do, eval or execute an inspected file.
binmode STDIN, ':raw';
binmode STDOUT, ':raw';
my $request = JSON::PP->new->utf8->decode(do { local $/; <STDIN> });
die "PPI epoch changed\n" unless "$PPI::VERSION" eq $request->{ppi_version};
my @documents;
for my $input (@{$request->{documents}}) {
    my $source = $input->{source};
    die "source digest mismatch\n" unless sha256_hex(encode_utf8($source)) eq $input->{sha256};
    my @offsets = (0);
    push @offsets, pos($source) while $source =~ /\n/g;
    my $document = PPI::Document->new(\$source, readonly => 1);
    die "PPI constructor refused\n" unless ref($document);
    $document->index_locations;
    my @tokens = $document->tokens;
    die "source serialization refused\n" unless $document->serialize eq $source;
    my (%ids, @nodes);
    my $register;
    $register = sub {
        my ($node) = @_;
        return undef unless ref($node);
        my $address = refaddr($node);
        return $ids{$address} if exists $ids{$address};
        my $parent = $register->($node->parent);
        my @leaves = $node->isa('PPI::Token') ? ($node) : $node->tokens;
        my ($start, $end, $location);
        if (@leaves) {
            my ($a, $z) = ($leaves[0]->location, $leaves[-1]->location);
            $start = $offsets[$a->[0]-1] + $a->[1]-1;
            $end = $offsets[$z->[0]-1] + $z->[1]-1 + length($leaves[-1]->content);
            $location = [@{$a}[0..2]];
            die "token source span refused\n" if $node->isa('PPI::Token') && substr($source, $start, $end-$start) ne $node->content;
        } else {
            die "unexpected tokenless node\n";
        }
        my $id = scalar @nodes;
        $ids{$address} = $id;
        $start = 0, $end = length($source), $location = [1,1,1] if $node->isa('PPI::Document');
        push @nodes, {class => ref($node), parent => $parent, start => $start, end => $end, location => $location,
            ppi_content_sha256 => sha256_hex(encode_utf8($node->content))};
        return $id;
    };
    my @token_ids = map { $register->($_) } @tokens;
    my (@gaps, $at);
    $at = 0;
    for my $id (@token_ids) {
        my $row = $nodes[$id];
        die "overlapping source tokens\n" unless $row->{start} >= $at;
        push @gaps, {start => $at, end => $row->{start}, kind => 'opaque source outside token content',
            sha256 => sha256_hex(encode_utf8(substr($source, $at, $row->{start}-$at)))} if $row->{start} > $at;
        $at = $row->{end};
    }
    push @gaps, {start => $at, end => length($source), kind => 'opaque source outside token content',
        sha256 => sha256_hex(encode_utf8(substr($source, $at)))} if $at < length($source);
    push @documents, {path => $input->{path}, source_sha256 => $input->{sha256}, nodes => \@nodes, tokens => \@token_ids, gaps => \@gaps};
    undef $register;  # release the recursive closure between documents
}
print JSON::PP->new->canonical->utf8->encode({ppi_version => "$PPI::VERSION", documents => \@documents});
