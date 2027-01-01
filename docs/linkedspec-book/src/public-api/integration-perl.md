# Integrating LinkedSpec into a Perl application

See [Application Integration](integration.md) for backend selection, shared
checkout and storage principles, and the common example.

Use `LinkedSpec::SpecLoader` to load a grammar, compile it once and call the
resulting Perl parser directly. The example in this chapter collects ASCII
words from several independent inputs and prints one JSON value per input.

## Add and pin the source dependency

Run these commands from your application's repository root:

```sh
git submodule add https://github.com/rdje/linkedspec.git vendor/linkedspec
git -C vendor/linkedspec rev-parse HEAD
git add .gitmodules vendor/linkedspec
```

Review and commit the submodule revision with your application. When cloning an
application that already has this dependency, initialize its recorded revision:

```sh
git submodule update --init vendor/linkedspec
```

This Perl route needs the LinkedSpec checkout and a complete Perl installation.
It does not require initialization or compilation of the nested RGX/PGEN
projects. No Cargo, C compiler, CPAN installation or LinkedSpec build step was
needed for the example verified here.

To update deliberately, fetch the LinkedSpec repository, check out a reviewed
revision inside `vendor/linkedspec`, run your application's checks, and commit
the changed submodule pointer. Keep the complete `perl/` module tree. Some
language facilities also use grammars in the checkout's sibling `specs/`
directory; retaining the source checkout preserves that layout.

### Runtime and module prerequisites

Verification uses Perl **5.34.1 on macOS arm64**. The facade declares Perl 5.10,
but this example has not established a minimum supported version or a Windows
support matrix. Use a complete interpreter distribution, including its standard
modules and their matching native libraries.

The word consumer loads 66 repository-owned Perl modules plus 37 modules from
the tested interpreter's core distribution. The latter include `Encode`,
`JSON::PP`, `Cwd`, `File::Spec`, `Scalar::Util`, `Storable` and `Digest::SHA`.
The ten native libraries observed during this run are all supplied by that Perl
installation. No third-party CPAN module is loaded by this route.

This measured closure covers the word consumer. An application that explicitly
adds another package, plugin or service owns that additional dependency. The
portable loader does not call the legacy `get_parser` discovery path; neither
`PathSearch.pm` nor `PPlugin.pm` was loaded by the example.

## Assemble the consumer

From the application root, copy the maintained example and its grammar:

```sh
mkdir -p bin specs
cp vendor/linkedspec/examples/integration/perl/parse_words.pl bin/parse_words.pl
cp vendor/linkedspec/examples/integration/perl/parse-words bin/parse-words
cp vendor/linkedspec/examples/integration/word.spec specs/word.spec
```

The grammar deliberately extracts words and skips other text. It does not
validate the complete input:

```text
{{#include ../../../../examples/integration/word.spec}}
```

`Top` repeatedly dispatches to `Word`, whose capture becomes one array element.
At completion, the array is the direct return value. A grammar without this
collection action can return a different kind of Perl value.

The complete executable consumer is:

```perl
{{#include ../../../../examples/integration/perl/parse_words.pl}}
```

The application selects the library through Perl's `-I` option. Point it at
`vendor/linkedspec/perl`, which contains `LinkedSpec.pm` and its module tree.
Do not rely on the current directory, a developer's `PERL5LIB`, or a globally
installed copy of LinkedSpec.

## Run with application-owned storage

Derive absolute paths at launch time from the application root. Keep the
relative layout in your launcher rather than saving expanded machine paths:

```sh
APP_ROOT=$(pwd -P)
export LINKEDSPEC_PROJECT_DATA_ROOT="$APP_ROOT/.app-data/linkedspec"
export LINKEDSPEC_CACHE_ROOT="$LINKEDSPEC_PROJECT_DATA_ROOT/cache"
export LINKEDSPEC_SCRATCH_ROOT="$LINKEDSPEC_PROJECT_DATA_ROOT/scratch"
bash vendor/linkedspec/tools/project_data_run.sh \
  env PERL5LIB= PERL5OPT= PERL_UNICODE=0 \
  perl -I"$APP_ROOT/vendor/linkedspec/perl" "$APP_ROOT/bin/parse_words.pl" \
  "$APP_ROOT/specs/word.spec" alpha Beta 123 '123 alpha rest'
```

Ignore `.app-data/` in the application repository. The wrapper keeps temporary
work and runtime caches on the application's volume and removes its owned
successful run scratch. The interpreter and its standard libraries are required
read-only toolchain dependencies. This example writes results to stdout; if you
redirect them, select an application-owned output path.

The empty `PERL5LIB` and `PERL5OPT` overrides remove ambient module injection and
startup options. `PERL_UNICODE=0` disables automatic Unicode stream settings; an
empty value would enable them. The script also explicitly sets raw output streams. The script
decodes command-line arguments strictly as UTF-8 and emits UTF-8 JSON bytes.
Each `INPUT` argument is text to parse, rather than a file name.

Expected output:

```json
["alpha"]
["Beta"]
[]
["alpha","rest"]
```

Repeat the same command to start a new Perl process with the same pinned source.
No dependency compilation or installation is performed. Within each process,
`load_and_compile_spec` runs once and the parser is reused for all inputs.
The compiled parser is an in-memory coderef; this example does not persist a
compiled cache between processes.

## Use the native values in your application

`path_request` selects exactly the supplied grammar path. A relative path is
resolved against the explicit `cwd`; no search roots are supplied here.
`load_and_compile_spec` performs resolution, strict UTF-8 source loading and
compilation. Its result retains the loaded source, resolved identity, parser
coderef and runtime context.

Pass the parser a reference to a fresh input scalar for each independent parse.
The result is already the grammar's value: this example receives an array
reference such as `["alpha", "rest"]`, with no extra accumulator envelope.
Iterate `@$value` or adapt it into your application's own model before serializing.
The grammar intentionally recognizes ASCII letters only; `café` produces
`["caf"]`. An empty input or an input containing only digits produces `[]`.
Other grammars can return `undef`, scalars or nested containers; an undefined
value alone is not a universal parse-error test.

The example projects loader failures with `SpecLoader::Error->to_hash`. For a
missing grammar, stderr contains a JSON `spec_pipeline_error` record with stage
`resolve_spec_path` and code `spec_path_not_found`, and the process exits 1.
Argument/UTF-8 failures use the example's `consumer_error` record. The standard
loader's complete resolution and error contract is described in
[Native Spec Loading](native-spec-loading.md). The lower-level inline API remains
documented in [`Get(...)` and `get_parser(...)`](get-and-get-parser.md).

## Select a Unicode rule label

Perl rule headers follow the repository's pinned Unicode 17 label class.
Save this grammar as UTF-8 in `labels.spec`.

```text
Fallback::AND
 /x/ I { return("fallback") }

Mid·Dot:AND
 /x/ I { return("selected") }
```

```sh
bin/linkedspec --spec-file labels.spec --top-rule 'Mid·Dot' --input x
```

The command returns `["selected"]`. The selector preserves the exact middle
dot in `Mid·Dot`. Standalone generated Perl modules preserve the same rule
name in their metadata and entry selection.

The same rule names work as bare operands of `call(...)` in Perl actions.
For example, save this grammar as UTF-8 in `calls.spec`.

```text
Top:: I { return(call(Mid·Dot)) }

Mid·Dot:AND
 /x/ { return("called") }
```

```sh
bin/linkedspec --spec-file calls.spec --input x
```

The command returns `["called"]`. Assignments, result indexing and array
operations also use the exact callee label. A string such as
`"call(Mid·Dot)"` is ordinary text.

Declarative edges use the same labels. In this UTF-8 grammar, `=> Mid·Dot`
calls the child and `-> Mid·Dot[0]` selects its first regex slot.

```text
Top::AND
 => Mid·Dot

Mid·Dot:AND
 /x/ -> Mid·Dot[0] { return("called") }
```

Save this grammar as `edges.spec` and run `bin/linkedspec --spec-file edges.spec --input x`.
The result is `["called"]`. A bare `Mid·Dot` member in this AND rule has the
same blind-call ownership. Named slots and grouped action targets also retain
the exact written label. Perl compares the exact Unicode scalar sequence, so
case and normalization differences distinguish labels.

## Parse complete s-expression documents

Load `specs/SExprDocumentV1.spec` from your pinned checkout when every character
must belong to a valid document. Select `top_rule => 'Document'` in the loader's
compilation options. The word example explicitly selects `Top`, so adapting it
requires changing that option as well as the grammar path.

The parser returns a hash reference with `format => 'linkedspec-sexpr-v1'` and
an ordered `forms` array reference. Each list has `kind` and `items`; atoms have
`kind` and a string-valued `lexeme`, including original string quotes and escapes.
The [document grammar chapter](../specs-and-corpora/sexpr-document-v1.md) gives
the full schema, numeric classification and worked examples. Empty documents
succeed with no forms. Invalid documents throw `LinkedSpec::RuntimeExitNow`
with status 1 and return no accepted partial document; retain the exception and
context handling below.

From the LinkedSpec root, verify this grammar through the native Perl parser:

```sh
bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/sexpr_document_v1.t
```

This checks all 37 base and 14 entry-prefix cases, token-spelling round trips and fresh independent
input after each rejection on the same compiled parser. That recovery evidence
is specific to this grammar; it does not promise rollback for arbitrary grammars
or application side effects. The word consumer's text-argument and deployment
contracts remain as documented below.

After preparing the repository integration example, replay this guide’s public-loader
path and exact `Top` → `Document` adaptation with:

```sh
bash tools/run_python_project_data.sh examples/integration/verify_sexpr.py --runtime perl
```

The verifier checks all 37 base and 14 entry-prefix cases, earlier-output retention, the documented
relative grammar path, missing files and invalid UTF-8 grammar bytes. It preserves
the original examples and expectations. These are text-argument checks; the Rust
[file-consumer verifier](integration-rust.md#reproduce-the-integration-checks) separately
covers document-file bytes and relocated bundles.

## Parse complete Lispish documents on Perl

Use `specs/LispishStrict.spec` for complete Lispish input with the historical
head-and-tail array shape. Select `Document` to parse a whole input in one call.
The parser returns an array reference of forms. For example, `(set out "x")`
returns `[["set", ["out", "x"]]]`. An empty list returns `[undef]` as a form, a
single head returns `[$head, undef]`, and an empty document returns `[]`.

Adjacent word fragments are concatenated. `(node ab"cd"ef x[3] [a b] {a + b})`
returns `[["node", ["abcdef", "x[3]", "[a b]", "a + b"]]]`. Double quotes
contribute their exact interior. Brackets preserve both delimiters and the
interior, including spaces and nested brackets. Braces contribute their
exact interior. Semicolon comments end at LF or EOF and are consumed as
trivia outside bracket and brace fragments.

### Compile the document and cursor entries

Set `$root` to the absolute path of the pinned LinkedSpec installation and
put its `perl/` directory on Perl's module search path. For a quiet host, clear
inherited trace configuration during initialization. Trace configuration is
shared within the Perl process.

```perl
use LinkedSpec ();
use LinkedSpec::SpecLoader ();

my %quiet = (
    trace_level => -1, trace_log_file => '', trace_log_mode => 'route',
    trace_emoji => 0,
);
local %ENV = %ENV;
delete @ENV{qw(LINKEDSPEC_TRACE_LEVEL LINKEDSPEC_DUMP_VERBOSITY
    LINKEDSPEC_TRACE_FILE LINKEDSPEC_TRACE_MIRROR_STDOUT
    LINKEDSPEC_TRACE_RESET_FILE LINKEDSPEC_TRACE_EMOJI)};
local $main::LOG_FILE;
LinkedSpec::configure_trace(%quiet);

my $loaded = LinkedSpec::SpecLoader::load_and_compile_spec(
    LinkedSpec::SpecLoader::path_request('specs/LispishStrict.spec'),
    LinkedSpec::SpecLoader::load_options(cwd => $root, search_roots => []),
    {top_rule => 'Document', %quiet},
);
my $document = $loaded->compiled;

my $source = $loaded->loaded->source_text;
my $descriptor = LinkedSpec::Get(
    \$source, %quiet, top_rule => 'OneForm', return_descriptor => 1,
);
my $one_form = $descriptor->{spec}{OneForm}{handler};
```

Compile each entry once and retain the descriptor with its own handler. For whole
documents call `$document->(\$text)`. Check both the caught exception and
`$loaded->runtime_ctx->{last_error}` as with other native loaders. For sequential
one-form reads, initialize `pos($text) = 0` once for a fresh input and keep the
same scalar throughout. Pass one empty match-info hash for that stream to reuse
its source position index. Create a fresh hash if you start a different input
scalar or edit the source. Keep that scalar reference and its source text stable
throughout the stream.

```perl
my $text = "(first a)\n(second b) ; trailing comment";
pos($text) = 0;
my (@forms, %stream_info);
while (1) {
    my $value = eval { $one_form->($descriptor, \$text, \%stream_info) };
    my $error = $@;
    die $error if ref($error) || length($error);
    last unless defined $value;
    push @forms, $value;
}
```

`OneForm` returns the next complete form. At clean EOF it returns `undef`,
after consuming any remaining whitespace or comments, with
`pos($text) == length($text)`. Reuse the same descriptor and handler for
later sequential inputs. Public document invocation starts at its own entry
cursor each time.

### Read syntax failures and offsets

Syntax errors throw `LinkedSpec::RuntimeExitNow`, with `status()`, hash field
`kind` equal to `runtime_exit_now`, and hash field `rule_label`. The grammar
does not call process exit or send diagnostic events. Exact offsets below
refer to the same input scalar the parser received.

| Status | Error | Offending offset |
| --- | --- | --- |
| 20 | Invalid prefix skipped by the public document entry, such as a leading hash comment | First non-ASCII-whitespace scalar in the original prefix before `pos($text)` |
| 21 | Unexpected token | `pos($text) - 1` |
| 22 | Unclosed list | `length($text)` |
| 23 | Unclosed double quote | `pos($text) - 1`, at the opening quote |
| 24 | Unclosed bracket group | `length($text)` |
| 25 | Unclosed brace group | `length($text)` |
| 26 | Stray closing parenthesis | `pos($text) - 1` |
| 27 | Stray closing bracket | `pos($text) - 1` |
| 28 | Stray closing brace | `pos($text) - 1` |
| 29 | Unclosed single quote inside a brace group | `pos($text) - 1`, at the opening quote |

Positions count bytes on a raw byte string and Unicode scalars on decoded
text. Convert a decoded prefix to UTF-8 bytes if your own API reports byte
offsets. An invalid document returns no partial document. With `OneForm`,
an earlier call can have returned a valid form before a later call encounters
malformed input.

Run the fixture verifier from the LinkedSpec checkout, or pass explicit
paths when using the verifier with a deployed runtime:

```sh
bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/lispish_strict_perl.t
perl -Ivendor/linkedspec/perl path/to/lispish_strict_perl.t \
  vendor/linkedspec/specs/LispishStrict.spec
```

## Verify the checked-in example

From the LinkedSpec repository root:

```sh
bash tools/project_data_run.sh env PERL5LIB= PERL5OPT= PERL_UNICODE=0 \
  perl -Iperl examples/integration/perl/parse_words.pl \
  examples/integration/word.spec alpha Beta 123 '123 alpha rest'
bash tools/run_python_project_data.sh examples/integration/perl/verify_words.py
bash tools/run_python_project_data.sh examples/integration/perl/verify_deployment.py
```

Python is used only by the example verifier. The application runs Perl directly.
The verifier uses `inspect_modules.pl` to check repository module origins, core
module identities and standard-library locations. It also checks independent/
repeated inputs, Unicode working-directory and grammar paths, missing arguments
and grammar, invalid UTF-8 arguments on POSIX, and cleanup of its own fixtures.
Native setup was also replayed using a clean
pinned LinkedSpec submodule, without initializing its nested dependencies.

The deployment verifier additionally exercises quiet and explicit diagnostics,
Unicode event bytes, typed exits and arity errors, invalid UTF-8 source,
undefined successful values, and a forced failure in the real generated handler.
It packages the runtime sources and launcher, moves the application to a Unicode
path, executes from outside that directory, checks source/grammar hashes and
same-volume storage, and removes its own test fixtures.

## Regex and division in action code

Regex patterns are supported operands of helpers such as `matches`, `split` and
`regex_subst`. They are not a separate builtin variable type. For example,
`return(matches("abc", /b/))` returns `1`; a reusable string pattern also works:
`pattern = "b"; return(matches("abc", pattern))`.

Do not treat `pattern = /b/` as construction of a regex object. Current Perl
lowers that standalone expression to a host match against implicit `$_`, storing
`1` or the empty string. That compatibility behavior is different from a helper
matching its explicit subject. See [regex patterns and variable values](../dsl/value-container-flow-helper-reference.md#regex-patterns-and-variable-values).

Multiline helper patterns retain their physical line endings. With input
containing `x`, a physical LF, then `y`, this parser returns `1`. The following
`Done` rule remains a separate rule:

```text
Top::
 -> Done { return(matches(match_text(), /(x)
y/)) }
Done:
 /[\s\S]+/
```

For a physical CRLF inside the pattern, use a CRLF subject when that exact
sequence should match. Validation preserves original source positions and keeps
rule-like text inside a complete helper pattern from becoming rule metadata.

Substitution also accepts a multiline pattern and preserves the following
statement. With input containing `x`, a physical LF, then `y`, this parser
returns `"ok"`:

```text
Top::
 -> Done { text = match_text(); regex_subst(text, /x
y/, "ok", g); return(text) }
Done:
 /[\s\S]+/
```

A `matches` assignment can be followed by a newline-separated statement, and
multiline patterns also work in statement-form `if` inside an `I` block.
The same patterns and subsequent statements survive standalone generated Perl
parsers. These checks cover supported helper operands, without introducing a
regex-valued variable type.

Quoted subjects can contain physical line endings too. Both single and double
quotes preserve LF or CRLF in ordinary return values, helper operands and
lifecycle assignments. For example, this parser returns `"ok"` on input `x`:

```text
Top::
 -> Done { text = "x
y"; regex_subst(text, /x
y/, "ok", g); return(text) }
Done:
 /x/
```

Rule-like text inside the quoted value remains string content. A real malformed
rule after the action still reports its original source line.

Grouped patterns such as `/(x).*y/` and `/(x),y/` retain one helper operand.
A comma, dot or quoted character inside the pattern does not become an outer
argument or end the following statement. Flags also work, for example
`return(matches("X,Y", /(x),y/i))`. A literal quoted character needs no string
escaping inside a slash pattern: `return(matches('x,"', /(x),"/))` returns `1`.

With input `x,y`, this complete parser returns `[1, "ok"]`:

```text
Top::
 -> Done {
  hit = matches(match_text(), /(x),y/)
  text = match_text(); regex_subst(text, /(x),y/, "ok", g)
  return(array(hit, text))
 }
Done:
 /[\s\S]+/
```

The grouped forms also work with `split` and receiver `filter_match`, for
example `return(["x,y", "z"].filter_match(/(x),y/))` returns `["x,y"]`.
Equivalent string patterns remain useful for reusable bindings:
`pattern = "(x).*y"; return(matches("xy", pattern))` returns `1`.
Recognition uses the helper's pattern position while preserving numeric slash
calls and existing Perl compatibility expressions. It does not introduce a
regex-valued variable type.

Quoted DSL values preserve `\n` and `\r` as a backslash followed by a letter,
including when passed directly to a helper. To match a physical line ending,
use `match_text()` to read it from the input or put the actual line ending in
the quoted subject. The examples above show both approaches. Check both
failure channels described below when invoking a parser.

For arithmetic division, `div(14, 2)` works at the end of an action block.
The equivalent slash call `/(14, 2)` also works before a block's closing brace,
including an action edge following on the same line, with LF or CRLF line endings. This parser stores `7`
in `out`, then its explicit action adds one and returns `8` on input `x`:

```text
Top::
 I { out = /(14, 2) } -> Done { return(add(out, 1)) }
Done:
 /x/
```

The edge matches `Done`'s regex; input `y` returns `undef` without a runtime
error. The different assignment and return values also prove that the action
ran. This avoids Perl's known direct-rule `I`/`E` omission and value-leakage
problem; see [action and lifecycle placement](../dsl/action-and-lifecycle-placement.md).

Newline-separated division followed by another
assignment also works. Prefer `div(...)` when slash syntax would obscure the
arithmetic intent.

Named and anonymous regex members may also share a line with lifecycle blocks.
Their written order defines their indices, and a named selector keeps the
selected member's identity. This example returns `"b"` for input `b`:

```text
Top::
 -> Token[second] { return(match_text()) }
Token: I { ignored=0 } first=/a/ second=/b/ /c/
```

`first` has index `0`, `second` has index `1`, and the anonymous `/c/` has index
`2`. `Token[1]` selects the same regex as `Token[second]`. Input `a` returns
`undef`: the edge selects `second`, even though another member matches `a`.
Patterns inside code, quoted text or comments do not declare regex slots.
Names remain case-sensitive, exact Unicode identities and unique within a rule.

Unescaped `}` inside an action's regex remains a separate Perl parsing defect:
structural validation can accept the source while execution returns no result
or reports a handler-compilation error (`SESSION-STARTUP-READING.54.1`). Escape
a literal closing brace as `\}` in the pattern; the assigned multiline control
with that escape retains its following `return(7)`. The final-division repair
does not close this regex-brace issue.

To verify these five complete examples against your checkout, run:

```bash
bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/generated_source_contract.t
```

The test reads their source directly from this chapter, loads each through the
public file API, and executes each generated parser in a fresh Perl process.
It checks the documented values, error channel, rule descriptors and generated
source identities alongside the existing generated-source contract tests.

These examples cover ordinary rule actions. Callable `matches` supports literal/string patterns through
its existing helper contract; ordinary function-position `filter_match` now returns its pure array value.
For current array-composition and arithmetic boundaries, use the
[value-helper reference](../dsl/value-container-flow-helper-reference.md#regex-patterns-and-variable-values)
and its [numeric helper restrictions](../dsl/value-container-flow-helper-reference.md#numeric-value-helpers)
for their current supported forms. The regex-brace and escape limitations
above remain outside this verified example set.

For Rust’s statement boundaries and regex interpretation rules, see the
[Rust action examples](integration-rust.md#compile-once-parse-independent-inputs).

## Handle runtime outcomes explicitly

The parser has two failure channels. Catch exceptions with `eval` and immediately
save `$@`. Also inspect `$loaded->runtime_ctx->{last_error}`: a generated rule
handler can record a structured failure and return `undef` without throwing to
the outer caller. Check the context before treating the value as a success.
Conversely, a grammar that explicitly returns `undef` without an error is a
successful undefined value; the example writes JSON `null`.

### Primary CLI runtime failures

The primary Perl command checks both failure channels too. A recorded handler failure exits `1`, writes no JSON to stdout, and prints the stable invocation-failure heading to stderr.

For example, this invalid fractional array write reports `linkedspec: parser invocation failed` on stderr:

```sh
perl -Iperl bin/linkedspec --inline-spec 'Top: /x/
 I { items=[10,20,30]; items[1.5]=99; return(items) }
' --input x
```

A grammar that deliberately returns `undef` remains successful and prints `null` plus a newline with exit `0`:

```sh
perl -Iperl bin/linkedspec --inline-spec 'Top: /x/
 I { return(undef) }
' --input x
```

An explicit routed trace ends in `invoke:error` for a handler failure and `invoke:ok` for a successful null value. Primary CLI errors keep the portable heading; the application adapter below exposes selected structured context fields.

### Native application adapter

The standalone JSON adapter also selects `trace_level => -1` and an empty
`route` destination, and clears inherited native trace settings within its work.
Native level-zero tracing can otherwise print failure records on stdout; it is
separate from the grammar's `diagnostic_sink` events. These trace controls affect
the Perl process's shared trace configuration. An embedded application with
multiple parsers should choose its own process-wide trace policy instead of
silently overriding another component's settings.

The application example serializes a selected view of error fields:

| Outcome | Example stderr record | Process exit |
| --- | --- | --- |
| Missing grammar | `spec_pipeline_error`, stage `resolve_spec_path`, code `spec_path_not_found` | 1 |
| Invalid UTF-8 grammar bytes | `spec_pipeline_error`, stage `decode_spec_content`, code `invalid_utf8` | 1 |
| Recorded handler/parser error | `runtime_error` with a `context` object | 1 |
| `exit_now(7)` | `runtime_exit_now` with `status: 7` and `rule_label` | 1 |
| Diagnostic helper arity failure | `runtime_diagnostic_output_error` with its code and helper fields | 1 |
| Bad arguments or another host exception | `consumer_error` with class and detail | 1 |

These JSON envelopes belong to the example. Native applications receive the
original Perl values and exception objects. In particular, `exit_now` throws a
`LinkedSpec::RuntimeExitNow` object; it does not terminate your process. The host
chooses its own process exit policy. The example consistently exits 1 on failure
and reports the grammar's requested status separately.

Runtime context details can retain typed objects. Preserve those objects in a
native application; when exporting JSON, choose the fields your application
needs. Generic blessed-object conversion can otherwise erase useful details.
The example projects referenced context fields as class plus string detail.

The consumer stops on its first failure. Earlier result lines and events remain
emitted; later inputs are not attempted. This is not a transaction or a promise
that a failed parser can safely continue with its prior state. Create a new
compiled parser when your application needs to recover; design application
side effects and retry policy separately.

The word grammar is an extractor. Digits, punctuation and incomplete language-like
text do not necessarily fail: only its ASCII words are collected. A strict
configuration parser needs a grammar and checks that enforce its complete-input
contract.

## Capture diagnostics only when requested

The parser's optional second argument accepts a `diagnostic_sink` callback:

```perl
my @events;
my $input = 'x';
my $value = $parser->(\$input, {
    diagnostic_sink => sub { push @events, {%{$_[0]}} },
});
```

Each callback receives a blessed `LinkedSpec::RuntimeDiagnosticOutputEvent` hash
with `helper_name`, `rule_label` and `message`. `say` appends a newline; `print`
does not. Delivery is synchronous. Without a sink, the diagnostic helpers write
nothing to host stdout or stderr, though their arguments still evaluate.
If your callback throws, its exception escapes unchanged and later delivery
stops; handle that host exception as well as runtime context errors.

Copy the demonstration grammars into your application's assets:

```sh
cp vendor/linkedspec/examples/integration/perl/diagnostics.spec specs/diagnostics.spec
cp vendor/linkedspec/examples/integration/perl/exit.spec specs/exit.spec
bash bin/parse-words --diagnostics specs/diagnostics.spec x
```

The diagnostic grammar is:

```text
{{#include ../../../../examples/integration/perl/diagnostics.spec}}
```

Stdout contains `"ok"`. Stderr contains two UTF-8 JSON lines:

```json
{"event":{"helper_name":"say","message":"héllo 雪\n","rule_label":"Top"},"type":"diagnostic"}
{"event":{"helper_name":"print","message":"done","rule_label":"Top"},"type":"diagnostic"}
```

Omit `--diagnostics` to keep stderr empty on this successful parse. An optional
`--` ends option processing if the grammar path itself is `--diagnostics`.

The exit example makes the failure boundary visible:

```sh
bash bin/parse-words --diagnostics specs/exit.spec x y x
```

It emits one `"ok"` result for the first input. The second input emits the
`before\n` event followed by `{"rule_label":"Top","status":7,"type":"runtime_exit_now"}`,
and the process exits 1. The third input is never parsed.

## Package and relocate the application

Install the maintained launcher alongside `bin/parse_words.pl`:

```sh
{{#include ../../../../examples/integration/perl/parse-words}}
```

It derives the application root from its own location, selects the bundled Perl
modules, and places managed data under that root's `.app-data/`. It preserves the
caller's working directory: relative grammar arguments remain relative to the
caller. Invoke it with `bash`; executable permission is not required.

A source deployment needs the complete `vendor/linkedspec/perl/` tree and its
sibling `specs/`. This launcher also needs `vendor/linkedspec/tools/` for the
managed storage wrapper. Retain the checkout's license and notices. Keep your
application's `bin/` and `specs/` assets together with that layout. Git metadata,
RGX/PGEN and Rust build products are not required for this Perl consumer. The
full pinned source checkout is also a valid deployment; no CPAN installation or
LinkedSpec compilation is needed by the verified word/diagnostic route.

For example, after placing that layout at `release/my-app`, invoke it from the
application repository root:

```sh
APP_ROOT=$(cd release/my-app && pwd -P)
bash "$APP_ROOT/bin/parse-words" "$APP_ROOT/specs/word.spec" 'one two'
```

This returns `["one","two"]` regardless of the caller's directory. Moving the
whole bundle preserves the relative module and asset relationships. The launcher
recomputes storage paths at each invocation. Keep reusable data on the same
volume as the application, and make the selected `.app-data/` location writable;
the wrapper also maintains a small checkout identity under the bundled library's
`.linkedspec-data/` directory. This example does not target a read-only bundle.

The host must still provide the compatible Perl distribution, its core native
libraries, Bash and the platform utilities used by the storage wrapper. The
verified deployment is macOS arm64 with Perl 5.34.1. A successful relocation on
that host does not establish another operating system or interpreter version.
This guide uses live compilation; it does not package a standalone emitted parser.
