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
    die "source roundtrip refused\n" unless join('', map { $_->content } @tokens) eq $source;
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
            die "source span refused\n" unless substr($source, $start, $end-$start) eq $node->content;
        } else {
            die "unexpected tokenless node\n";
        }
        my $id = scalar @nodes;
        $ids{$address} = $id;
        push @nodes, {class => ref($node), parent => $parent, start => $start, end => $end, location => $location};
        return $id;
    };
    my @token_ids = map { $register->($_) } @tokens;
    push @documents, {path => $input->{path}, source_sha256 => $input->{sha256}, nodes => \@nodes, tokens => \@token_ids};
    undef $register;  # release the recursive closure between documents
}
print JSON::PP->new->canonical->utf8->encode({ppi_version => "$PPI::VERSION", documents => \@documents});
