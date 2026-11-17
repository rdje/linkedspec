use strict;
use warnings;
use PPI ();
use JSON::PP ();
use Encode qw(encode_utf8);
use Digest::SHA qw(sha256_hex);
use Scalar::Util qw(refaddr);

binmode STDIN, ':raw';
binmode STDOUT, ':raw';
my $request = JSON::PP->new->utf8->decode(do { local $/; <STDIN> });
die "PPI version changed\n" unless "$PPI::VERSION" eq $request->{ppi_version};

sub position {
    my ($element) = @_;
    my $value = $element->location;
    return ref($value) eq 'ARRAY' ? [@{$value}[0 .. 2]] : [];
}

sub simple_quote {
    my ($token) = @_;
    return undef unless ref($token) && $token->isa('PPI::Token::Quote');
    # Public ->string strips wrappers; it is not a Perl evaluator.
    return $token->string;
}

sub open_shape {
    my ($token, $statement) = @_;
    return (undef, 'no source statement') unless ref($statement);
    my @children = $statement->schildren;
    return (undef, 'not a standalone open head')
        unless @children && refaddr($children[0]) == refaddr($token);
    shift @children;
    my (@arguments, @guard);
    if (@children && $children[0]->isa('PPI::Structure::List')) {
        my @inside = $children[0]->schildren;
        return (undef, 'unqualified parenthesized argument structure')
            unless @inside == 1 && $inside[0]->isa('PPI::Statement');
        @arguments = $inside[0]->schildren;
        @guard = @children[1 .. $#children];
    } else {
        my ($boundary) = grep {
            $children[$_]->content eq 'or' || $children[$_]->content eq '||'
        } 0 .. $#children;
        return (undef, 'no supported source load guard') unless defined($boundary) && $boundary > 0;
        @arguments = @children[0 .. $boundary - 1];
        @guard = @children[$boundary .. $#children];
    }
    return (undef, 'no supported source load guard') unless @guard >= 2
        && ($guard[0]->content eq 'or' || $guard[0]->content eq '||') && $guard[1]->content eq 'die';
    shift @arguments if @arguments && $arguments[0]->content eq 'my';
    return (undef, 'not the bounded three-argument open shape') unless @arguments == 5
        && $arguments[1]->content eq ',' && $arguments[3]->content eq ',';
    my $handle = $arguments[0]->content;
    return (undef, 'unqualified handle') unless $handle =~ /\A(?:\$[A-Za-z_]\w*|STDOUT|STDERR)\z/;
    my $mode = simple_quote($arguments[2]);
    return (undef, 'mode is not a supported literal file mode') unless defined($mode)
        && $mode =~ /\A[<>](?::raw|:encoding\(UTF-8\))?\z/;
    my $operand = $arguments[4];
    return (undef, 'operand is not a simple source symbol') unless $operand->isa('PPI::Token::Symbol')
        && $operand->content =~ /\A\$[A-Za-z_]\w*\z/;
    return ({handle => $handle, mode => $mode, symbol => $operand->content}, undef);
}

sub binding {
    my ($token, $statement) = @_;
    my ($open, $reason) = open_shape($token, $statement);
    return (undef, $reason) unless $open;
    my (@previous, @declarations);
    my $previous = $statement->sprevious_sibling;
    while (ref($previous)) {
        my @declaration = $previous->schildren;
        if ($previous->isa('PPI::Statement::Variable') && @declaration == 5
            && $previous->type eq 'my' && $declaration[0]->content eq 'my'
            && $declaration[1]->isa('PPI::Token::Symbol')
            && $declaration[1]->content eq $open->{symbol}
            && $declaration[2]->content eq '=' && $declaration[4]->content eq ';') {
            my $value = simple_quote($declaration[3]);
            if (defined($value) && $value =~ m{\A[A-Za-z0-9_.\/-]+\z}
                && $value !~ m{\A/} && !grep { $_ eq '..' } split m{/+}, $value) {
                my @scope;
                my $node = $statement->parent;
                while (ref($node) && !$node->isa('PPI::Document')) {
                    if ($node->isa('PPI::Statement')) {
                        my @head;
                        for my $child ($node->schildren) {
                            last if $child->isa('PPI::Structure::Block');
                            push @head, $child->content;
                        }
                        push @scope, {class => ref($node), location => position($node), head => join ' ', @head};
                    }
                    $node = $node->parent;
                }
                push @declarations, {%$open, source_path => $value,
                    declaration_location => position($previous), declaration => $previous->content,
                    parent_class => ref($statement->parent), scope => \@scope,
                    gap => [reverse @previous]};
            }
        }
        push @previous, {class => ref($previous), location => position($previous), content => $previous->content,
            symbols => [map { $_->content } grep { $_->isa('PPI::Token::Symbol') } $previous->tokens]};
        $previous = $previous->sprevious_sibling;
    }
    return ({%$open, declarations => \@declarations}, undef);
}

my @documents;
for my $input (@{$request->{documents}}) {
    my $source = $input->{source};
    die "source digest mismatch\n" unless sha256_hex(encode_utf8($source)) eq $input->{sha256};
    my $document = eval { PPI::Document->new(\$source, readonly => 1) };
    die "PPI constructor refused $input->{path}: $@\n" unless ref($document);
    $document->index_locations;
    my (@unknown, @sites);
    my @tokens = $document->tokens;
    for my $ordinal (0 .. $#tokens) {
        my $token = $tokens[$ordinal];
        push @unknown, {ordinal => $ordinal, class => ref($token), content => $token->content}
            if ref($token) =~ /Unknown|Unmatched/;
        next unless $token->isa('PPI::Token::Word');
        my $word = $token->content;
        $word =~ s/.*:://;
        next unless $word eq 'open';
        my $statement = $token->statement;
        my ($found, $reason) = binding($token, $statement);
        push @sites, {ordinal => $ordinal, raw_word => $token->content, location => position($token),
            statement_class => ref($statement) || undef,
            statement => ref($statement) ? $statement->content : undef,
            matched => $found ? JSON::PP::true : JSON::PP::false,
            binding => $found, unmatched_reason => $reason};
    }
    push @documents, {path => $input->{path}, source_sha256 => $input->{sha256},
        roundtrip => $document->serialize eq $source ? JSON::PP::true : JSON::PP::false,
        unknown_tokens => \@unknown, token_count => scalar(@tokens), sites => \@sites};
}
print JSON::PP->new->canonical->utf8->encode({ppi_version => "$PPI::VERSION", documents => \@documents,
    limits => 'Bounded lexical adjacent initializer/open source bindings only. No LinkedSpec source execution, actual IO, Perl evaluation, alias/callee/full scope semantics, complete dependency graph or canonical/native custody.'}), "\n";
