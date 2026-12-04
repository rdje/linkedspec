use 5.010;
use strict;
use warnings;

use Cwd qw(abs_path getcwd);
use File::Copy qw(copy);
use File::Find ();
use File::Path qw(make_path);
use File::Spec;
use File::Temp ();
use FindBin qw($Bin);
use Test::More;
use Time::HiRes qw(time);

use lib "$Bin/../perl";
use LinkedSpec;

sub read_bytes {
    my ($path) = @_;
    open my $fh, '<:raw', $path or die "Cannot read '$path': $!";
    local $/;
    return <$fh>;
}

sub capture_lookup {
    my ($name) = @_;
    my ($out, $err) = ('', '');
    local *STDOUT;
    local *STDERR;
    open STDOUT, '>', \$out or die "Cannot capture stdout: $!";
    open STDERR, '>', \$err or die "Cannot capture stderr: $!";
    my $parser = LinkedSpec::get_parser($name);
    return ($parser, $out, $err);
}

sub write_fixture_spec {
    my ($path, $value) = @_;
    open my $fh, '>', $path or die "Cannot create '$path': $!";
    print {$fh} qq{Top:: I { return("$value") }\n} or die "Cannot write '$path': $!";
    close $fh or die "Cannot close '$path': $!";
}

# Run this file in a fresh process: PathSearch's lexical state must neither come
# from Phase0 nor survive into its later cases. Copy only this unchanged module;
# the public resolver and compiler are loaded from the actual checkout above.
ok(!exists $INC{'PathSearch.pm'}, 'fresh process has no legacy discovery state');
my $repo = abs_path("$Bin/..");
my $temporary = File::Temp->newdir(CLEANUP => 1);
my $temporary_path = abs_path("$temporary");
is((stat $temporary_path)[0], (stat $repo)[0], 'fixture stays on repository volume');
my $fixture = File::Spec->catdir($temporary_path, 'consumer');
my $module_dir = File::Spec->catdir($fixture, 'perl');
my $nested = File::Spec->catdir($fixture, 'nested', 'specs');
my $working = File::Spec->catdir($fixture, 'working');
my $excluded = File::Spec->catdir($temporary_path, 'unrelated-build');
make_path($module_dir, $nested, $working, $excluded);
my $module_source = File::Spec->catfile($repo, 'perl', 'PathSearch.pm');
my $module_copy = File::Spec->catfile($module_dir, 'PathSearch.pm');
copy($module_source, $module_copy) or die "Cannot copy PathSearch: $!";
is(read_bytes($module_copy), read_bytes($module_source), 'real PathSearch module is byte-identical');

my $name = 'isolated_legacy_fallback_' . $$;
my $missing = 'isolated_legacy_missing_' . $$;
my $duplicate = 'isolated_legacy_duplicate_' . $$;
my $source_spec = File::Spec->catfile($repo, 'specs', 'Lispish.spec');
my $target = File::Spec->catfile($nested, "$name.spec");
copy($source_spec, $target) or die "Cannot copy fallback spec: $!";

# The implicit search must not enter project storage or Git metadata even
# when a matching name is present at the root of an excluded directory.
my @output_roots = map { File::Spec->catdir($fixture, @$_) }
    ['.linkedspec-data'], ['.git'], ['rust', 'target'], ['dart', '.dart_tool'], ['dart', 'build'];
my $output_branches = $ARGV[0] // 16;
die "Output branch count must be a positive integer\n" unless $output_branches =~ /\A[1-9][0-9]*\z/;
for my $root (@output_roots) {
    make_path(File::Spec->catdir($root, "output-$_", 'deps')) for 1 .. $output_branches;
    write_fixture_spec(File::Spec->catfile($root, "$missing.spec"), 'excluded');
}
my @ordered_directories = map { File::Spec->catdir($fixture, $_) } qw(ordered-a ordered-b);
make_path(reverse @ordered_directories);
write_fixture_spec(File::Spec->catfile($ordered_directories[1], "$duplicate.spec"), 'later');
write_fixture_spec(File::Spec->catfile($ordered_directories[0], "$duplicate.spec"), 'earlier');

# This sibling represents arbitrarily large checkout build/cache storage. A
# discoverable decoy for the missing name makes accidental traversal observable.
for my $index (1 .. 512) {
    make_path(File::Spec->catdir($excluded, "output-$index", 'deps'));
}
copy($source_spec, File::Spec->catfile($excluded, "$missing.spec"))
    or die "Cannot copy excluded decoy: $!";

my $original_cwd = getcwd();
my $relative_load = ($ARGV[1] // '') eq 'relative';
chdir($relative_load ? $fixture : $working) or die "Cannot enter fixture: $!";
{
    local @INC = ($relative_load ? 'perl' : $module_dir, @INC);
    require PathSearch;
    is(abs_path($INC{'PathSearch.pm'}), $module_copy, 'legacy discovery is rooted at isolated module copy');
}
chdir $working or die "Cannot enter fixture working directory: $!";
ok(!-e "$name.spec", 'cwd candidate is absent');
ok(!-e File::Spec->catfile($repo, 'specs', "$name.spec"), 'real resolver module-relative candidate is absent');

my ($go_calls, $find_calls, $discovery_seconds) = (0, 0, 0);
my (@visited, @search_roots);
my $real_go = \&PathSearch::go;
my $real_find = \&PathSearch::find;
{
    no warnings 'redefine';
    local *PathSearch::go = sub { ++$go_calls; return $real_go->(@_); };
    local *PathSearch::find = sub {
        my ($wanted, @roots) = @_;
        ++$find_calls;
        push @search_roots, @roots;
        # Fail before traversal if the fixture ever regresses to scanning the
        # actual checkout; never make a regression test enumerate dependencies.
        die "Discovery escaped isolated fixture\n"
            unless @roots == 1 && abs_path($roots[0]) eq $fixture;
        my $start = time();
        $real_find->(sub {
            push @visited, $File::Find::name;
            $wanted->();
        }, @roots);
        $discovery_seconds += time() - $start;
    };

    my ($parser, $out, $err) = capture_lookup($name);
    is($go_calls, 1, 'successful public lookup calls real fallback exactly once');
    is($find_calls, 1, 'cold fallback executes real filesystem discovery once');
    is_deeply(\@search_roots, [$fixture], 'discovery scans only the isolated consumer root');
    ok(ref($parser) eq 'CODE', 'real fallback returns a compiled parser');
    is($out . $err, '', 'successful fallback has no diagnostics');
    my $input = '(u v)';
    my $value = eval { $parser->(\$input) };
    is($@, '', 'fallback parser invocation succeeds');
    is_deeply($value, ['u', ['v']], 'fallback parser returns the exact Lispish value');
    ok(grep($_ eq $target, @visited), 'real recursive search reached the nested spec');
    ok(!grep(index($_, $excluded) == 0, @visited), 'large unrelated tree was never visited');
    for my $root (@output_roots) {
        my $relative = File::Spec->abs2rel($root, $fixture);
        my $child_prefix = File::Spec->catfile($root, 'output-');
        ok(!grep(index($_, $child_prefix) == 0, @visited), "cold discovery prunes $relative");
    }

    ($parser, $out, $err) = capture_lookup($missing);
    is($go_calls, 2, 'missing-name lookup calls real fallback once more');
    is($find_calls, 1, 'warm miss uses the real process-local discovery cache');
    ok(!defined $parser, 'excluded decoy cannot satisfy a missing-name lookup');
    like($out, qr/Spec path not found/, 'public miss diagnostic is preserved');
    like($err, qr/Unable to find file '\Q$missing\E\.spec'/, 'real PathSearch miss diagnostic is preserved');
    like($out . $err, qr/\Q$missing\E/, 'miss diagnostics identify the requested name');
    unlike($out . $err, qr/\Q$excluded\E/, 'miss diagnostics do not enumerate unrelated storage');

    ($parser, $out, $err) = capture_lookup(File::Spec->catfile($working, 'absent.spec'));
    is($go_calls, 2, 'explicit missing path still bypasses fallback');
    ok(!defined $parser, 'explicit missing path returns undef');
    like($out, qr/Spec path not found/, 'explicit missing path retains its diagnostic');

    ($parser, $out, $err) = capture_lookup($duplicate);
    ok(ref($parser) eq 'CODE', 'implicit duplicate resolves to a parser');
    is($parser->(\'x'), 'earlier', 'implicit duplicate names use lexical directory order') if $parser;
    is($out . $err, '', 'the duplicate selection has no diagnostics');

    my $late = 'isolated_legacy_late_' . $$;
    my $new_directory = File::Spec->catdir($fixture, 'created-after-discovery');
    make_path($new_directory);
    write_fixture_spec(File::Spec->catfile($new_directory, "$late.spec"), 'new-directory');
    ($parser, $out, $err) = capture_lookup($late);
    ok(!defined $parser, 'directories created after initialization do not enter the snapshot');
    write_fixture_spec(File::Spec->catfile($nested, "$late.spec"), 'new-file');
    ($parser, $out, $err) = capture_lookup($late);
    ok(ref($parser) eq 'CODE', 'new files in known directories remain discoverable');
    is($parser->(\'x'), 'new-file', 'warm discovery reads the newly added file') if $parser;

    my $extra = File::Spec->catfile($excluded, "$missing.spec");
    is(PathSearch->go($missing, 'spec', undef, $excluded, $output_roots[0]), $extra,
        'explicit extra roots use their supplied order and can name excluded storage');
    is(PathSearch->go($missing, 'spec'), $extra, 'explicit extra roots remain registered on warm lookup');
    ($parser, $out, $err) = capture_lookup($missing);
    ok(ref($parser) eq 'CODE', 'public fallback can use an explicitly registered directory');
    my $config = File::Spec->catfile($excluded, "$missing.conf");
    write_fixture_spec($config, 'default-extension');
    is(PathSearch->new()->go($missing), $config, 'the default extension works through the object API');
    is($find_calls, 1, 'warm lookups and explicit additions never repeat discovery');
}

diag(sprintf 'cold legacy discovery: %d visits, %.6f seconds (excludes compilation)',
    scalar @visited, $discovery_seconds);
chdir $original_cwd or die "Cannot restore cwd: $!";
undef $temporary;
ok(!-e $temporary_path, 'owned fixture and excluded-tree decoy are removed');
done_testing();
