use strict;
use warnings;
use PPI ();
use JSON::PP ();
binmode STDIN, ':raw';
binmode STDOUT, ':raw';
my $request = JSON::PP->new->utf8->decode(do { local $/; <STDIN> });
my @result;
for my $input (@{$request->{documents}}) {
    my $source = $input->{source};
    my $document = PPI::Document->new(\$source, readonly => 1);
    my @tokens = $document->tokens;
    my $joined = join '', map { $_->content } @tokens;
    next if $joined eq $source;
    my $offset = 0;
    ++$offset while $offset < length($joined) && $offset < length($source)
        && substr($joined, $offset, 1) eq substr($source, $offset, 1);
    push @result, {path => $input->{path}, source_length => length($source),
        serialize_exact => $document->serialize eq $source ? JSON::PP::true : JSON::PP::false,
        content_exact => $document->content eq $source ? JSON::PP::true : JSON::PP::false,
        joined_length => length($joined), first_difference => $offset,
        source_at_difference => substr($source, $offset, 100), joined_at_difference => substr($joined, $offset, 100),
        last_token_classes => [map { ref($_) } @tokens[($#tokens > 4 ? $#tokens-4 : 0)..$#tokens]],
        top_children => [map { {class => ref($_), length => length($_->content)} } $document->children]};
}
print JSON::PP->new->canonical->utf8->encode(\@result);
