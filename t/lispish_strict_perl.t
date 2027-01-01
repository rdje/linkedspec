use strict;
use warnings;
use utf8;
use Cwd qw(abs_path getcwd);
use FindBin qw($Bin);
use JSON::PP ();
use File::Temp qw(tempdir);
use LinkedSpec ();
use LinkedSpec::SpecLoader ();
use Scalar::Util qw(blessed);
use Test::More;

my $grammar = abs_path(shift @ARGV // "$Bin/../specs/LispishStrict.spec");
die "Pass a readable LispishStrict.spec\n" unless defined($grammar) && -f $grammar;
my $composition_argument = shift @ARGV;
my $composition = defined($composition_argument) ? abs_path($composition_argument) : undef;
die "Pass a readable composition fixture\n"
    if defined($composition_argument) && !(defined($composition) && -f $composition);
die "Usage: perl -I<LinkedSpec perl> $0 STRICT_SPEC [COMPOSITION_FSM]\n" if @ARGV;

# Keep caller-provided module roots valid from the isolated invocation directory.
for my $root (@INC) {
    next if ref $root;
    my $absolute = abs_path($root);
    $root = $absolute if defined $absolute;
}
my $root = getcwd();
my $scratch = tempdir(CLEANUP => 1);
chdir $scratch or die "Cannot enter fixture directory: $!";

my $json = JSON::PP->new->canonical->ascii->allow_nonref;
my %quiet = (trace_level => -1, trace_log_file => '', trace_log_mode => 'route', trace_emoji => 0);
local %ENV = %ENV;
local $main::LOG_FILE = "legacy.log";
@ENV{qw(LINKEDSPEC_TRACE_LEVEL LINKEDSPEC_TRACE_FILE LINKEDSPEC_TRACE_MIRROR_STDOUT
    LINKEDSPEC_TRACE_RESET_FILE LINKEDSPEC_TRACE_EMOJI)} = (4, "ambient.log", 1, 1, 1);
delete @ENV{qw(LINKEDSPEC_TRACE_LEVEL LINKEDSPEC_DUMP_VERBOSITY LINKEDSPEC_TRACE_FILE
    LINKEDSPEC_TRACE_MIRROR_STDOUT LINKEDSPEC_TRACE_RESET_FILE LINKEDSPEC_TRACE_EMOJI)};
{
    local $main::LOG_FILE;
    LinkedSpec::configure_trace(%quiet);
}

sub observe {
    my ($code, $input) = @_;
    my ($stdout, $stderr) = ('', '');
    my ($value, $exception);
    {
        open my $out, '>', \$stdout or die $!;
        open my $err, '>', \$stderr or die $!;
        local *STDOUT = $out;
        local *STDERR = $err;
        my $ok = eval { $value = $code->($input); 1 };
        $exception = $@ unless $ok;
    }
    return {value => $value, error => $exception, stdout => $stdout, stderr => $stderr};
}

sub quiet {
    my ($observed, $name) = @_;
    is($observed->{stdout}, '', "$name stdout");
    is($observed->{stderr}, '', "$name stderr");
}

my $load = observe(sub {
    LinkedSpec::SpecLoader::load_and_compile_spec(
        LinkedSpec::SpecLoader::path_request($grammar),
        LinkedSpec::SpecLoader::load_options(cwd => $scratch, search_roots => []),
        {%quiet, top_rule => 'Document'},
    );
});
quiet($load, 'document compilation');
BAIL_OUT("$load->{error}") if defined $load->{error};
my $loaded = $load->{value};
my $document = $loaded->compiled;

my $descriptor_result = observe(sub {
    my $source = $loaded->loaded->source_text;
    LinkedSpec::Get(\$source, %quiet, top_rule => 'OneForm', return_descriptor => 1);
});
quiet($descriptor_result, 'descriptor compilation');
BAIL_OUT("$descriptor_result->{error}") if defined $descriptor_result->{error};
my $descriptor = $descriptor_result->{value};
my $handler = $descriptor->{spec}{OneForm}{handler};
BAIL_OUT('OneForm descriptor handler is missing') unless ref($handler) eq 'CODE';
my %stream_info;
my $one_form = sub { $handler->($descriptor, $_[0], \%stream_info) };

my @accepted = (
    ['nested curly fragment', '(v {a {b} c})', [['v', ['a {b} c']]]],
    ['set', '(set out "closed")', [['set', ['out', 'closed']]]],
    ['fragment kinds', '(node "two words" x[3] {a + b})', [['node', ['two words', 'x[3]', 'a + b']]]],
    ['joined quote', '(set a ab"cd"ef)', [['set', ['a', 'abcdef']]]],
    ['separate quotes', '(set a "ab" "cd")', [['set', ['a', 'ab', 'cd']]]],
    ['comment and brace', "(set a {x; y \"q\"}) ; comment \"unclosed\n(set b 2)",
        [['set', ['a', 'x; y "q"']], ['set', ['b', '2']]]],
    ['standalone and nested brackets', '(set x [a b] x[a[b] c])', [['set', ['x', '[a b]', 'x[a[b] c]']]]],
    ['curly interiors', '(x {a ; b} {a "b"})', [['x', ['a ; b', 'a "b"']]]],
    ['final comment', '(a 1) (b 2) ; trailing comment without newline', [['a', ['1']], ['b', ['2']]]],
    ['empty list', '()', [[undef]]],
    ['head only', '(only)', [['only', undef]]],
    ['recursive list', '(root (child x) tail)', [['root', [['child', ['x']], 'tail']]]],
    ['empty document', '', []],
    ['whitespace only', "  \n\t", []],
);
for my $case (@accepted) {
    my ($name, $input, $expected) = @$case;
    my $text = $input;
    my $result = observe($document, \$text);
    quiet($result, "$name document");
    is($result->{error}, undef, "$name has no exception");
    is($json->encode($result->{value}), $json->encode($expected), "$name exact document AST");
    is($loaded->runtime_ctx->{last_error}, undef, "$name has no runtime-context error");
    is(pos($text), length($text), "$name document ends at EOF");

    $text = $input;
    %stream_info = ();
    pos($text) = 0;
    for my $form (@$expected) {
        my $before = pos($text);
        my $next = observe($one_form, \$text);
        quiet($next, "$name one form");
        is($next->{error}, undef, "$name step has no exception");
        is($json->encode($next->{value}), $json->encode($form), "$name exact step AST");
        cmp_ok(pos($text), '>', $before, "$name step advances");
    }
    my $eof = observe($one_form, \$text);
    quiet($eof, "$name EOF");
    is($eof->{error}, undef, "$name EOF has no exception");
    is($eof->{value}, undef, "$name EOF is undef");
    is(pos($text), length($text), "$name step EOF position");
}

my $trap = '(actor m (clock clk) (interface (input unclosed (width 4)) (output y (width 4))) '
    . '(rule r (comb y "unclosed)))';
my @rejected = (
    ['unexpected top text', '(a 1) trailing_garbage', 21, 7],
    ['open trailing list', '(a 1) (', 22, 7, 'Form'],
    ['open list', '(actor m (interface (input start))', 22, 34, 'Form'],
    ['open quote', '(set out "unclosed)', 23, 10, 'Form'],
    ['open quote with closers', '(set out "unclosed)))', 23, 10, 'Form'],
    ['declared name quote trap', $trap, 23, index($trap, '"') + 1, 'Form'],
    ['open bracket', '(set a [unclosed)', 24, 17, 'Bracket'],
    ['open brace', '(set a {unclosed)', 25, 17, 'Brace'],
    ['stray paren', ')', 26, 1],
    ['extra paren', '(actor m (interface (input start))))', 26, 36],
    ['stray bracket', ']', 27, 1],
    ['stray brace', '(a })', 28, 4, 'Form'],
    ['open single quote inside braces', "(a {x 'q})", 29, 7, 'Brace'],
    ['Unicode after preceding form', '(a 1) (é "bad)', 23, 10, 'Form'],
    ['Unicode before malformed quote', '(é "bad)', 23, 4, 'Form'],
    ['large quote fragment', '(set out "' . ('x' x 131072) . ')', 23, 10, 'Form'],
);
for my $case (@rejected) {
    my ($name, $input, $status, $offset, $rule) = @$case;
    for my $route (['Document', $document], ['OneForm', $one_form]) {
        my ($entry, $code) = @$route;
        my $text = $input;
        %stream_info = ();
        pos($text) = 0;
        my $result;
        for (1 .. 4) {
            $result = observe($code, \$text);
            quiet($result, "$name $entry");
            last if $entry eq 'Document' || defined($result->{error}) || !defined($result->{value});
        }
        my $error = $result->{error};
        ok(blessed($error) && $error->isa('LinkedSpec::RuntimeExitNow'), "$name $entry typed exit");
        if (blessed($error) && $error->isa('LinkedSpec::RuntimeExitNow')) {
            is($error->{kind}, 'runtime_exit_now', "$name $entry exit kind");
            is($error->status, $status, "$name $entry exact status");
            is($error->{rule_label}, $rule // $entry, "$name $entry names the throwing rule");
        }
        is($result->{value}, undef, "$name $entry returns no accepted result");
        is(pos($text), $offset, "$name $entry exact catch cursor");
    }
}

my $authority_calls = 0;
{
    no warnings 'redefine';
    my $new_authority = \&LinkedSpec::SourceLocation::new;
    local *LinkedSpec::SourceLocation::new = sub { ++$authority_calls; return $new_authority->(@_) };
    my $text = "(a 1) (b 2) ; tail";
    pos($text) = 0;
    %stream_info = ();
    is_deeply($one_form->(\$text), ['a', ['1']], 'shared stream first form');
    is_deeply($one_form->(\$text), ['b', ['2']], 'shared stream second form');
    is($one_form->(\$text), undef, 'shared stream EOF');
    is(pos($text), length($text), 'shared stream cursor reaches EOF');
    is($authority_calls, 1, 'one source authority for the full input stream');

    $authority_calls = 0;
    my $document_text = $text;
    is_deeply($document->(\$document_text), [['a', ['1']], ['b', ['2']]], 'whole document AST');
    is($authority_calls, 1, 'one source authority for the full document');
}

my $after_error = "(recovered 01)";
my $recovered = observe($document, \$after_error);
quiet($recovered, "reuse after rejection");
is($recovered->{error}, undef, "document parser accepts a fresh input after rejection");
is($json->encode($recovered->{value}), '[["recovered",["01"]]]', "recovery preserves exact value and spelling");

my $prefix = "\n # comment\n(a)";
my $prefix_rejected = observe($document, \$prefix);
quiet($prefix_rejected, 'hash prefix');
is($prefix_rejected->{error}->status, 20, 'hash prefix has typed status 20');
is($prefix_rejected->{error}{rule_label}, 'Document', 'hash prefix names the document entry');
is(pos($prefix), index($prefix, '(a)'), 'root entry cursor follows skipped hash comment');
my $skipped = substr($prefix, 0, pos($prefix));
my $bad_offset = $skipped =~ /[^ \t\r\n\f\x0B]/ ? $-[0] : undef;
is($bad_offset, 2, 'the first disallowed scalar is the hash');
pos($prefix) = 0;
%stream_info = ();
my $prefix_step = observe($one_form, \$prefix);
quiet($prefix_step, 'hash prefix through OneForm');
is($prefix_step->{error}->status, 21, 'OneForm rejects the hash at the cursor');
is(pos($prefix) - 1, $bad_offset, 'both entries identify the same offending scalar');

if (defined $composition) {
    open my $file, '<:raw', $composition or die "Cannot read composition input: $!";
    my $source = do { local $/; <$file> };
    close $file or die "Cannot close composition input: $!";
    my $result = observe($document, \$source);
    quiet($result, 'composition');
    is($result->{error}, undef, 'composition has no exception');
    is(ref($result->{value}), 'ARRAY', 'composition returns forms');
    is(pos($source), length($source), 'composition consumes all of its source');
}

opendir my $dir, $scratch or die "Cannot inspect fixture directory: $!";
my @outputs = sort grep { $_ ne '.' && $_ ne '..' } readdir $dir;
closedir $dir;
is_deeply(\@outputs, [], 'quiet compilation and invocations create no files in the invocation cwd');
chdir $root or die "Cannot restore fixture cwd: $!";
done_testing;
