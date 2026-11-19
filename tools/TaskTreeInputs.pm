package TaskTreeInputs;
use strict;
use warnings;
use Cwd qw(abs_path);
use Digest::SHA qw(sha256_hex);
use Exporter 'import';
use Fcntl qw(O_RDONLY O_NOFOLLOW);
use File::Basename qw(dirname);
use JSON::PP ();
use MIME::Base64 qw(decode_base64 encode_base64);

our @EXPORT_OK = qw(input_bytes input_exists input_unsafe task_paths source_paths);
my $ROOT = dirname(dirname(abs_path(__FILE__)));
my $JSON = JSON::PP->new->utf8(1);
my $SNAPSHOT;

sub capture {
    my (@arguments) = @_;
    open my $stream, '-|', @arguments or die "cannot start task input reader: $!\n";
    binmode $stream;
    local $/;
    my $raw = <$stream>;
    close $stream or die "task input reader failed\n";
    return $raw // '';
}

sub snapshot {
    return $SNAPSHOT if defined $SNAPSHOT;
    my $raw = capture('python3', '-I', '-B', "$ROOT/tools/task_tree_index.py", '--snapshot');
    my $state = $JSON->decode($raw);
    die "invalid task input snapshot\n"
        if ref($state) ne 'HASH' || ref($state->{files}) ne 'HASH'
        || ref($state->{entries}) ne 'HASH' || ref($state->{others}) ne 'ARRAY'
        || !JSON::PP::is_bool($state->{staged})
        || ($state->{index_sha256} // '') !~ /\A[0-9a-f]{64}\z/
        || ($state->{head} // '') !~ /\A[0-9a-f]{40,64}\z/;
    for my $name (keys %{$state->{files}}) {
        safe_path($name);
        my $encoded = $state->{files}{$name};
        die "invalid task input payload\n" if !defined($encoded) || ref($encoded);
        my $body = decode_base64($encoded);
        die "invalid task input framing\n" if encode_base64($body, '') ne $encoded;
        $state->{files}{$name} = $body;
    }
    $SNAPSHOT = $state;
    return $SNAPSHOT;
}

sub safe_path {
    my ($path) = @_;
    die "unsafe task input path\n"
        if !defined($path) || ref($path) || $path !~ m{\A[A-Za-z0-9_./-]+\z}
        || $path =~ m{\A/|(?:\A|/)(?:\.{1,2}|\.git)(?:/|\z)|//};
    return $path;
}

sub input_unsafe {
    my ($name) = @_;
    safe_path($name);
    my $state = snapshot();
    return 0 if exists $state->{files}{$name};
    if ($state->{staged}) {
        my $entry = $state->{entries}{$name};
        return !defined($entry) || ref($entry) ne 'ARRAY' || @$entry != 2
            || ($entry->[0] ne '100644' && $entry->[0] ne '100755');
    }
    my $cursor = $ROOT;
    for my $piece (split m{/}, $name) {
        $cursor .= "/$piece";
        return 1 if -l $cursor;
    }
    return 0;
}

sub input_exists {
    my ($name) = @_;
    safe_path($name);
    my $state = snapshot();
    return 1 if exists $state->{files}{$name};
    return exists($state->{entries}{$name}) if $state->{staged};
    return -f "$ROOT/$name" && !input_unsafe($name);
}

sub input_bytes {
    my ($name) = @_;
    safe_path($name);
    my $state = snapshot();
    return $state->{files}{$name} if exists $state->{files}{$name};
    die "missing or unsafe task input: $name\n" if !input_exists($name) || input_unsafe($name);
    my $body;
    if ($state->{staged}) {
        my $blob = $state->{entries}{$name}[1];
        die "invalid immutable task input object\n" if $blob !~ /\A[0-9a-f]{40,64}\z/;
        $body = capture('git', '-C', $ROOT, 'cat-file', 'blob', $blob);
    } else {
        sysopen my $stream, "$ROOT/$name", O_RDONLY | O_NOFOLLOW
            or die "cannot read task input $name: $!\n";
        binmode $stream;
        my @before = stat($stream);
        my @root = stat($ROOT);
        die "unsafe task input identity: $name\n"
            if !-f $stream || $before[0] != $root[0] || $before[4] != $<;
        local $/;
        $body = <$stream> // '';
        my @after = stat($stream);
        close $stream or die "cannot close task input $name: $!\n";
        die "task input changed during read: $name\n"
            if join(':', @before[0,1,2,3,4,5,7,9,10]) ne join(':', @after[0,1,2,3,4,5,7,9,10]);
    }
    $state->{files}{$name} = $body;
    return $body;
}

sub task_paths {
    return sort grep { m{\Adocs/tasks/[^/]+\.md\z} } keys %{snapshot()->{files}};
}

sub source_paths {
    my $state = snapshot();
    my %paths = map { $_ => 1 } (keys %{$state->{entries}}, @{$state->{others}});
    return sort grep { m{\Adoctrine/task_partitions/.*\.json\z} } keys %paths;
}

END {
    if (defined($SNAPSHOT) && $? == 0) {
        my $index = capture('git', '-C', $ROOT, 'ls-files', '--stage', '-z');
        my $head = capture('git', '-C', $ROOT, 'rev-parse', 'HEAD');
        chomp $head;
        die "task source index or HEAD changed during validation\n"
            if sha256_hex($index) ne $SNAPSHOT->{index_sha256} || $head ne $SNAPSHOT->{head};
    }
}

1;
