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
my %wanted = map { $_ => 1 } qw(open sysopen read sysread readline glob opendir readdir readlink pipe);

sub literal {
    my ($token) = @_;
    return undef unless ref($token) && $token->isa('PPI::Token::Quote');
    my $value = $token->string;
    # PPI strips wrappers; do not evaluate escapes or interpolation.
    return defined($value) && $value =~ /\A[A-Za-z0-9_.\/<>:()|-]+\z/ ? $value : undef;
}

sub open_shape {
    my ($token) = @_;
    my $statement = $token->statement;
    my @children = $statement->schildren;
    return {role => 'unqualified-open-context'} unless @children && refaddr($children[0]) == refaddr($token);
    shift @children;
    my @arguments;
    if (@children && $children[0]->isa('PPI::Structure::List')) {
        my @inside = $children[0]->schildren;
        return {role => 'unqualified-open-list'} unless @inside == 1 && $inside[0]->isa('PPI::Statement');
        @arguments = $inside[0]->schildren;
    } else {
        @arguments = @children;
        my ($end) = grep { $arguments[$_]->content =~ /\A(?:or|\|\|)\z/ } 0 .. $#arguments;
        @arguments = @arguments[0 .. $end - 1] if defined($end) && $end > 0;
    }
    shift @arguments if @arguments && $arguments[0]->content eq 'my';
    pop @arguments if @arguments && $arguments[-1]->content eq ';';
    return {role => 'unqualified-open-arguments'} unless @arguments >= 5
        && $arguments[1]->content eq ',' && $arguments[3]->content eq ',';
    my $mode = literal($arguments[2]);
    return {role => 'unqualified-open-mode'} unless defined($mode);
    my @operand = @arguments[4 .. $#arguments];
    my $operand = join '', map { $_->content } @operand;
    my $role = 'unqualified-open-mode';
    if ($mode eq '-|' || $mode eq '|-') {
        $role = 'process-pipe-declaration';
    } elsif ($mode =~ /\A[<>](?::raw|:encoding\(UTF-8\))?\z/) {
        if (@operand == 2 && $operand[0]->content eq '\\' && $operand[1]->isa('PPI::Token::Symbol')
                && $operand[1]->content =~ /\A\$[A-Za-z_]\w*\z/) {
            $role = $mode =~ /^>/ ? 'scalar-output-declaration' : 'scalar-input-declaration';
        } elsif (@operand == 1 && defined(literal($operand[0]))) {
            $role = $mode =~ /^>/ ? 'literal-output-declaration' : 'literal-input-declaration';
        } else {
            $role = $mode =~ /^>/ ? 'unresolved-file-output-operand' : 'unresolved-file-input-operand';
        }
    }
    return {role => $role, mode => $mode, handle => $arguments[0]->content, operand => $operand,
        path_operand_parts => [map { path_snapshot_node($_) } @operand],
        path_statement_location => source_position($statement), path_container => path_container($statement),
        path_previous_peer => path_peer($statement->sprevious_sibling)};
}


sub source_position {
    my ($node) = @_;
    my $location = $node->location;
    return [@{$location}[0..2]];
}


sub path_snapshot_node {
    my ($node) = @_;
    my $block = $node->isa('PPI::Structure::Block');
    my $row = {class => ref($node), location => source_position($node),
        content => $block ? undef : $node->content};
    if ($node->isa('PPI::Token::Quote')) {
        my $value = $node->string;
        $row->{literal_ascii} = $value if defined($value) && $value =~ /\A[A-Za-z0-9_.\/-]*\z/;
    }
    $row->{children} = [map { path_snapshot_node($_) } $node->schildren]
        if !$block && $node->can('schildren');
    return $row;
}

sub path_peer {
    my ($node) = @_;
    return undef unless ref($node);
    return {class => ref($node), location => source_position($node)};
}

sub path_container {
    my ($statement) = @_;
    my $parent = $statement->parent;
    return {class => ref($parent), location => $parent->isa('PPI::Document') ? undef : source_position($parent)};
}

sub parts {
    my ($node) = @_;
    return [] unless $node->can('schildren');
    return [map { {class => ref($_), location => source_position($_),
        content => $_->isa('PPI::Structure::Block') ? undef : $_->content} } $node->schildren];
}

sub sub_name {
    my ($node) = @_;
    return undef unless $node->isa('PPI::Statement::Sub');
    my @head = $node->schildren;
    return @head > 1 && $head[0]->content eq 'sub' && $head[1]->isa('PPI::Token::Word')
        ? $head[1]->content : undef;
}

sub context {
    my ($token) = @_;
    my (@blocks, $named);
    my $anonymous = 0;
    my $node = $token->parent;
    while (ref($node) && !$node->isa('PPI::Document')) {
        if ($node->isa('PPI::Statement::Sub') && defined(sub_name($node)) && !defined($named)) {
            $named = {name => sub_name($node), location => source_position($node)};
        }
        if ($node->isa('PPI::Structure::Block')) {
            my $parent = $node->parent;
            my $head = parts($parent);
            my $anonymous_here = !defined(sub_name($parent))
                && grep { $_->{class} eq 'PPI::Token::Word' && defined($_->{content}) && $_->{content} eq 'sub' } @$head;
            $anonymous = 1 if $anonymous_here && !defined($named);
            push @blocks, {block_location => source_position($node), parent_class => ref($parent),
                parent_location => source_position($parent), parts => $head};
        }
        $node = $node->parent;
    }
    return {named_sub => $named, anonymous_before_named => $anonymous ? JSON::PP::true : JSON::PP::false,
        blocks => \@blocks};
}

sub line_offsets {
    my ($source) = @_;
    my @offsets = (0);
    push @offsets, pos($source) while $source =~ /\n/g;
    return \@offsets;
}

sub region {
    my ($node, $source, $offsets) = @_;
    my @tokens = $node->tokens;
    return undef unless @tokens;
    my ($first, $last) = ($tokens[0], $tokens[-1]);
    my ($a, $z) = ($first->location, $last->location);
    my $start = $offsets->[$a->[0]-1] + $a->[1]-1;
    my $end = $offsets->[$z->[0]-1] + $z->[1]-1 + length($last->content);
    my $raw = substr($source, $start, $end-$start);
    return {start => $start, end => $end, source => $raw, sha256 => sha256_hex(encode_utf8($raw)),
        unit => 'Unicode character offsets in retained UTF-8 source'};
}

my @documents;
for my $input (@{$request->{documents}}) {
    my $source = $input->{source};
    my $offsets = line_offsets($source);
    die "source digest mismatch\n" unless sha256_hex(encode_utf8($source)) eq $input->{sha256};
    my $document = PPI::Document->new(\$source, readonly => 1);
    die "PPI constructor refused\n" unless ref($document);
    $document->index_locations;
    my (@sites, @unknown);
    my @tokens = $document->tokens;
    for my $ordinal (0 .. $#tokens) {
        my $token = $tokens[$ordinal];
        push @unknown, $ordinal if ref($token) =~ /Unknown|Unmatched/;
        my $word = $token->content;
        $word =~ s/.*:://;
        my $readline = $token->isa('PPI::Token::QuoteLike::Readline');
        next unless $readline || ($token->isa('PPI::Token::Word') && $wanted{$word});
        my $previous = $token->sprevious_sibling;
        my $next = $token->snext_sibling;
        my $excluded = !$readline && ((ref($previous) && $previous->content =~ /\A(?:->|sub)\z/)
            || (ref($next) && $next->content eq '=>'));
        my $statement = $token->statement;
        my $location = $token->location;
        my $shape = $excluded ? {role => 'excluded-member-declaration-or-key'}
            : !$readline && $word eq 'open' ? open_shape($token)
            : {role => $readline ? 'readline-syntax-candidate' : 'non-open-word-candidate'};
        push @sites, {ordinal => $ordinal, class => ref($token), word => $readline ? 'readline-syntax' : $word,
            raw => $token->content, location => [@{$location}[0 .. 2]],
            statement => ref($statement) ? $statement->content : undef,
            path_full_statement_parts => ref($statement) ? [map { path_snapshot_node($_) } $statement->schildren] : undef,
            path_full_statement_location => ref($statement) ? source_position($statement) : undef,
            context => context($token), %$shape};
    }
    my @subroutines;
    for my $sub (@{$document->find('PPI::Statement::Sub') || []}) {
        my ($body) = grep { $_->isa('PPI::Structure::Block') } $sub->schildren;
        push @subroutines, {name => sub_name($sub), location => source_position($sub), parts => parts($sub),
            source_region => region($sub, $source, $offsets), context => context($sub),
            body_location => ref($body) ? source_position($body) : undef,
            body_statements => ref($body) ? [map { {class => ref($_), location => source_position($_),
                content => $_->content, parts => parts($_),
                symbols => [map { $_->content } grep { $_->isa('PPI::Token::Symbol') } $_->tokens]} } $body->schildren] : []};
    }
    my @path_declarations = map { {class => ref($_), location => source_position($_),
        content => $_->content, parts => [map { path_snapshot_node($_) } $_->schildren],
        source_region => region($_, $source, $offsets), context => context($_),
        container => path_container($_), previous_peer => path_peer($_->sprevious_sibling)} }
        @{$document->find('PPI::Statement::Variable') || []};
    push @documents, {path => $input->{path}, source_sha256 => $input->{sha256},
        roundtrip => $document->serialize eq $source ? JSON::PP::true : JSON::PP::false,
        unknown_tokens => \@unknown, sites => \@sites, subroutines => \@subroutines,
        path_declarations => \@path_declarations,
        packages => [map { {location => source_position($_), content => $_->content, parts => parts($_)} }
            @{$document->find('PPI::Statement::Package') || []}]};
}
my %helper_names;
for my $document (@documents) {
    for my $site (@{$document->{sites}}) {
        next unless $site->{role} =~ /\A(?:literal-input-declaration|unresolved-file-input-operand)\z/;
        my $named = $site->{context}{named_sub};
        next unless ref($named);
        my $name = $named->{name};
        $name =~ s/.*:://;
        $helper_names{$name} = 1;
    }
}
for my $i (0..$#documents) {
    my $source = $request->{documents}[$i]{source};
    my $offsets = line_offsets($source);
    my $document = PPI::Document->new(\$source, readonly => 1);
    $document->index_locations;
    my @calls;
    my @tokens = $document->tokens;
    for my $ordinal (0..$#tokens) {
        my $token = $tokens[$ordinal];
        next unless $token->isa('PPI::Token::Word');
        my $raw = $token->content;
        my $tail = $raw;
        $tail =~ s/.*:://;
        next unless $helper_names{$tail};
        my $previous = $token->sprevious_sibling;
        my $next = $token->snext_sibling;
        my $role = ref($previous) && $previous->content eq '->' ? 'method-word'
            : ref($previous) && $previous->content eq 'sub' ? 'declaration-word'
            : ref($next) && $next->content eq '=>' ? 'hash-key-word'
            : $raw =~ /::/ ? 'namespace-word' : 'unqualified-source-word';
        my $statement = $token->statement;
        my $list = ref($next) && $next->isa('PPI::Structure::List') ? $next : undef;
        my $arguments;
        if (ref($list)) {
            my @inside = $list->schildren;
            $arguments = !@inside ? [] : @inside == 1 && $inside[0]->isa('PPI::Statement')
                ? parts($inside[0]) : undef;
        }
        push @calls, {ordinal => $ordinal, raw => $raw, location => source_position($token), role => $role,
            statement_class => ref($statement), statement => $statement->content,
            statement_location => source_position($statement), source_region => region($statement, $source, $offsets),
            context => context($token), argument_parts => $arguments,
            style => ref($list) ? 'parenthesized' : 'unbounded-source-word'};
    }
    $documents[$i]{helper_words} = \@calls;
}
print JSON::PP->new->canonical->utf8->encode({ppi_version => "$PPI::VERSION", documents => \@documents,
    helper_tail_vocabulary => [sort keys %helper_names],
    limits => 'Source definitions, structural contexts and name spellings only; no program execution, callee resolution or path value evaluation.'}), "\n";
