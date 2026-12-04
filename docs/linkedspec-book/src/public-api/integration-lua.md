# Integrating LinkedSpec into a Lua application

See [Application Integration](integration.md) for backend selection, shared
checkout and storage principles, and the common example.

Use `require("linkedspec")` to load a grammar, compile it once and parse independent
inputs in your Lua process. The repository supplies the Lua modules and JSON
codec. Matching uses a small native PCRE2 binding; native filesystem inspection
supports exact grammar loading. This route needs no RGX/PGEN or Perl parser.

## Add and pin the source dependency

From your application's repository root:

```sh
git submodule add https://github.com/rdje/linkedspec.git vendor/linkedspec
git -C vendor/linkedspec rev-parse HEAD
git add .gitmodules vendor/linkedspec
```

Review and commit the submodule revision with the application. For an existing
clone, run `git submodule update --init vendor/linkedspec`. The Lua consumer does
not need nested RGX/PGEN source. To update deliberately, fetch LinkedSpec, select
a reviewed revision, rebuild the selected Lua native products if their inputs
changed, test the application, then commit the new submodule pointer.

Retain the complete checkout. In particular, `lua/src/` and `specs/` must keep
their relative layout. The staged loader resolves
`specs/user_function_definition.spec` from its Lua module's own file location,
even when the application grammar has no user functions. It does not find that
supporting grammar through the caller's working directory or search roots.
Standard Lua `debug.getinfo` is needed for this module-relative lookup.

## Select a runtime and matching native products

The setup verifier passes on **macOS arm64** with these toolchain selections.

| Route | Interpreter | Header package | Matching library |
| --- | --- | --- | --- |
| PUC Lua | Lua 5.4.8 | `pkg-config lua` 5.4.8 | PCRE2 10.48 |
| LuaJIT | LuaJIT 2.1.1788460057 | `pkg-config luajit` 2.1.1788460057 | PCRE2 10.48 |

The native builder checks the PUC executable, the `lua` package version and
the actual `lua.h` selected by the compiler before it creates output. All three
must identify Lua 5.4.8. A default `lua` reporting 5.5.1 fails with a version
diagnostic. The committed deployment verifier passes on the PUC 5.4.8 and
LuaJIT configurations in the table, including relocation and unchanged native
products. Earlier PUC measurements used the former 5.5.1 build route.

The November 29 canonical run at `f39cdfbc4` passed 269 package groups per host, including
the native and generated observation suites. It also runs the primary CLI in
its default and POSIX environments, executes 105 corpus fixtures on PUC, and
checks repository-local storage for both ABIs.

For a matching build and `lua.pc` already prepared in repository-local
storage, set the following from the LinkedSpec checkout root. The PUC launcher
and consumer verifiers resolve `lua` from `PATH`.

```sh
lua_root="$PWD/.linkedspec-data/toolchains/puc-lua-5.4.8"
puc_bin="$lua_root/lua-5.4.8/src"
export PATH="$puc_bin:$PATH"
export LINKEDSPEC_LUA_CMD="$puc_bin/lua"
export PKG_CONFIG_PATH="$lua_root/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
bash tools/run_lua_project_data.sh puc -e 'local l = require("linkedspec"); print(l.backend_name())'
```

The command prints `lua` with that pair. The same selections apply to the
native builder, `tools/run_lua_local.sh`, and local CI. Use
`includedir=${pcfiledir}/../lua-5.4.8/src` and `Cflags: -I${includedir}` in the
repository-local `lua.pc` to follow the checkout when it moves.

Initial native preparation needs a C99 compiler, `pkg-config`, the selected Lua
development headers and PCRE2 development headers/library. The interpreter,
compiler, SDK, headers, PCRE2 and operating-system libraries are necessary
read-only toolchain/runtime inputs. Project outputs stay in the application.
There is no LuaRocks or external Lua JSON package installation for this consumer.

The maintained builder produces three files for each chosen ABI:

- `linkedspec_regex_pcre2.so`: native matching through PCRE2;
- `linkedspec_filesystem_native.so`: file-kind and working-directory inspection;
- `linkedspec_mcp_system.so`: native services used by the separate MCP interface.

Ordinary word parsing loads the first two modules. The setup verifier also loads
the third to check the complete builder output. Keep PUC Lua and LuaJIT products
in separate directories and select the matching directory at invocation time.
Do not treat the two ABI builds as interchangeable.

## Assemble and prepare the application

From the application root:

```sh
mkdir -p bin specs
cp vendor/linkedspec/examples/integration/lua/bin/parse_words.lua bin/parse_words.lua
cp vendor/linkedspec/examples/integration/lua/bin/parse-words bin/parse-words
cp vendor/linkedspec/examples/integration/word.spec specs/word.spec

APP_ROOT=$(pwd -P)
LINKEDSPEC_ROOT="$APP_ROOT/vendor/linkedspec"
export LINKEDSPEC_PROJECT_DATA_ROOT="$APP_ROOT/.app-data/linkedspec"
export LINKEDSPEC_CACHE_ROOT="$LINKEDSPEC_PROJECT_DATA_ROOT/cache"
export LINKEDSPEC_SCRATCH_ROOT="$LINKEDSPEC_PROJECT_DATA_ROOT/scratch"
export TMPDIR="$LINKEDSPEC_SCRATCH_ROOT/tmp"
export TMP="$TMPDIR"
export TEMP="$TMPDIR"

lua -E -v
pkg-config --modversion lua libpcre2-8
bash "$LINKEDSPEC_ROOT/tools/build_lua_native.sh" puc "$APP_ROOT/build/native/puc"
```

For LuaJIT, prepare its own products instead:

```sh
luajit -E -v
pkg-config --modversion luajit libpcre2-8
bash "$LINKEDSPEC_ROOT/tools/build_lua_native.sh" luajit "$APP_ROOT/build/native/luajit"
```

Build both products if your application tests both runtimes. The builder uses
`lua` for the PUC header package and `luajit` for the LuaJIT package. The setup
verifier compares the actual interpreter banner with the package and checks the
native modules from the built directory.

On macOS the default builder invokes the selected developer tree's real `clang`
and supplies its SDK explicitly. This avoids the Apple compiler-selection shim's
temporary metadata writes. Native output paths are derived from the application
and checked against the checkout's filesystem volume before creation.

Ignore `build/` and `.app-data/`. Commit application source, grammar assets and
the Git submodule pointer. Retain compatible native products for ordinary runs;
rerun the builder when the pinned native source, interpreter ABI, headers,
compiler target or PCRE2 inputs change. The builder itself does not perform a
freshness check: invoking it explicitly rebuilds its three modules.

## Parse complete s-expression documents

Load `specs/SExprDocumentV1.spec` from your pinned checkout for complete
s-expression documents. Keep the module/supporting-grammar layout and select the
matching PUC Lua or LuaJIT native products as described above. Change the word
adapter's `top_rule = "Top"` to `top_rule = "Document"` for this grammar.

Read `result.value` as the native document: `format` is `linkedspec-sexpr-v1`,
`forms` is an ordered array, lists have `kind`/`items`, and atoms have
`kind`/`lexeme`. Preserve the JSON codec's array and harray identities, including
empty arrays. Atom lexemes remain strings with original quotes and escapes;
the [document grammar chapter](../specs-and-corpora/sexpr-document-v1.md) supplies
the full schema and examples.

Empty documents succeed with no forms. Invalid documents raise the typed
`runtime_exit_now` value with status 1; use `pcall` and
`linkedspec.is_runtime_exit_now` to identify it. No partial document is accepted.
From the LinkedSpec root, verify each prepared runtime separately:

```sh
bash tools/run_lua_project_data.sh puc lua/test/sexpr_document_v1_test.lua
bash tools/run_lua_project_data.sh luajit lua/test/sexpr_document_v1_test.lua
```

Each route checks all 37 base and 14 entry-prefix cases, token-spelling round trips and fresh
independent input after every rejection using one compiled engine. This is
grammar-specific recovery proof, not a rollback promise for application effects.
The existing word adapter still takes text arguments. Its deployment instructions
continue to apply; include the selected document grammar in your application assets.

After preparing the repository integration example, replay this guide’s public-loader
path and exact `Top` → `Document` adaptation with:

```sh
bash tools/run_python_project_data.sh examples/integration/verify_sexpr.py --runtime puc
bash tools/run_python_project_data.sh examples/integration/verify_sexpr.py --runtime luajit
```

The verifier checks all 37 base and 14 entry-prefix cases, earlier-output retention, the documented
relative grammar path, missing files and invalid UTF-8 grammar bytes. It preserves
the original examples and expectations. These are text-argument checks; the Rust
[file-consumer verifier](integration-rust.md#reproduce-the-integration-checks) separately
covers document-file bytes and relocated bundles.

## Parse native values

The shared grammar is:

```text
{{#include ../../../../examples/integration/word.spec}}
```

It extracts ASCII words and skips other text. It is not a complete-input
validator: `123 alpha rest` returns two words, and `café` returns `caf`.

The complete consumer is:

```lua
{{#include ../../../../examples/integration/lua/bin/parse_words.lua}}
```

With the same managed environment, run the PUC Lua application:

```sh
export LINKEDSPEC_LUA_NATIVE_ROOT="$APP_ROOT/build/native/puc"
bash "$LINKEDSPEC_ROOT/tools/project_data_run.sh" lua -E \
  "$APP_ROOT/bin/parse_words.lua" specs/word.spec alpha Beta 123 '123 alpha rest'
```

Or select the LuaJIT interpreter and its matching products:

```sh
export LINKEDSPEC_LUA_NATIVE_ROOT="$APP_ROOT/build/native/luajit"
bash "$LINKEDSPEC_ROOT/tools/project_data_run.sh" luajit -E \
  "$APP_ROOT/bin/parse_words.lua" specs/word.spec alpha Beta 123 '123 alpha rest'
```

Both routes produce:

```json
["alpha"]
["Beta"]
[]
["alpha","rest"]
```

The generic managed wrapper preserves the caller's working directory and supplies
`LINKEDSPEC_REPO_ROOT` for its own checkout. The example uses that root to select
exact `package.path` entries and uses `LINKEDSPEC_LUA_NATIVE_ROOT` for its sole
native `package.cpath` entry. The interpreter's `-E` flag ignores ambient Lua
initialization and module-path environment settings. These explicit paths select
the application's pinned dependency.

The grammar argument is an exact path: relative paths resolve against the caller's
working directory, while absolute paths select that file. Input arguments are
text to parse, not input file names. Use an absolute application grammar path
when invoking from a different working directory.

`load_and_compile_spec` resolves and strictly decodes the file, composes the
staged frontend, validates and compiles it. The loaded value retains source
identity; `loaded:create_engine()` builds a native engine. One engine handles
the loop's independent `runtime_parse` calls with `top_rule = "Top"`.
The bundled function parser is compiled once on first use and cached in that Lua
process; loading another application grammar reuses that supporting parser.

Read `result.value` for the direct native value. Arrays and harrays use the
repository JSON codec's explicit identities; plain Lua tables are not assumed
to be either kind. This adapter maps a host `nil` result to `json.null` before
encoding, preserving successful null and false values. For application use,
adapt the native result to your own model before serialization.

The adapter writes successful JSON values to stdout, stops at its first caught
failure and exits 1. Loader errors use `spec_pipeline_error_to_json`, retaining
type, stage, code and source identity. Missing grammar paths report
`resolve_spec_path` / `spec_path_not_found`; invalid file bytes report
`decode_spec_content` / `invalid_utf8`. Runtime errors retain their message and
optional structured diagnostic in a `runtime_error` record. The adapter also
copies `code`, `helper_name`, `expected_arity` and `actual_arity` from the native
error when present; those fields are not all included by the standard error JSON
projection. A distinct `runtime_exit_now` record preserves the requested `status`.
Other caught errors,
including missing arguments, use `consumer_error`.

Module or native-library loading happens before that handler and uses Lua's own
error reporting. The managed launcher can also emit its own process-control
diagnostics; a captured warning accompanies correct parser values and status0.
Its verification/repair remains tracked in [project status](../overview/project-status.md).
For programmatic event handling, use the native `diagnostic_sink` callback:
stderr can contain interpreter and launcher messages in addition to adapter records.
See [Native Spec Loading](native-spec-loading.md) for the loader
contract and [Diagnostics](../compiler/diagnostics.md) for runtime fields.
Ordinary parsing repeats the interpreter command, without invoking the native
builder. Each fresh process loads the retained modules and compiles its grammar
in memory; the example does not persist an engine across processes.

## JSON number precision

`linkedspec.json` writes integers held by PUC Lua 5.4 as exact decimal numbers,
including values above `2^53`. LuaJIT uses a floating-point representation for
those values. The same JSON input can therefore decode to a different number on
LuaJIT, and encoding preserves the number that runtime holds.

```lua
local json = require("linkedspec").json
local value = json.decode("9007199254740993")
local encoded = json.encode(value)
if math.type then
  assert(encoded == "9007199254740993") -- PUC Lua 5.4
else
  assert(encoded == "9007199254740992") -- LuaJIT
end
assert(json.decode(encoded) == value)
```

For exact interchange with consumers that use double-precision numbers,
represent identifiers beyond `2^53 - 1` as JSON strings.

## Capture diagnostic events and handle failures

Diagnostic helpers deliver typed events separately from parse values. In an
embedded Lua application, pass `diagnostic_sink` to `runtime_parse` to receive
events synchronously. The child rule below calls `say` and returns `"child"`.
Both calls return the same parse value. The call with a sink receives one typed
event with the helper name, rule label and newline-terminated message. Running
the example on its own leaves both stdout and stderr empty.

```lua
{{#include ../../../../lua/README.md:lua-native-diagnostic-sink}}
```

The command-line adapter enables a per-parse sink only when its first argument
is `--diagnostics`.
For a grammar name equal to that option, put `--` before the grammar argument.
The sink writes one JSON record per event to stderr; successful values stay on
stdout. Delivery is synchronous and ordered, including events before a failure.
Without the option, diagnostic helpers are quiet and values are unchanged.

The maintained `diagnostics.spec` is:

```text
{{#include ../../../../examples/integration/lua/diagnostics.spec}}
```

Copy it into the application and run with the selected interpreter/native products:

```sh
cp "$LINKEDSPEC_ROOT/examples/integration/lua/diagnostics.spec" "$APP_ROOT/specs/"
bash "$LINKEDSPEC_ROOT/tools/project_data_run.sh" lua -E \
  "$APP_ROOT/bin/parse_words.lua" --diagnostics "$APP_ROOT/specs/diagnostics.spec" x
```

Stdout contains `"ok"`. Stderr contains these two records, whose key order is not
part of the contract:

```json
{"type":"diagnostic_output","helper_name":"say","rule_label":"Top","message":"héllo 雪\n"}
{"type":"diagnostic_output","helper_name":"print","rule_label":"Top","message":"done"}
```

Use `luajit -E` with the LuaJIT native directory for that route. Diagnostic events
are not parser trace events. This JSON adapter supplies a disabled trace emitter
explicitly and does not construct one from the ambient trace environment; an
inherited trace-file/reset setting therefore does not replace or mix with its
diagnostic output. Applications wanting parser tracing can inject a separate
caller-owned emitter through the [trace API](trace-api.md).

The maintained `exit.spec` demonstrates earlier values and immediate termination:

```text
{{#include ../../../../examples/integration/lua/exit.spec}}
```

With `--diagnostics`, parsing the three inputs `x y x` produces one stdout value
`"ok"`, then the stderr event `say` / `before\n`, followed by
`{"type":"runtime_exit_now","status":7}`. The final input is not executed.
This adapter exits **1 for any caught failure**, including typed `exit_now`;
the requested status is data for the application, not its process exit code.
Previously written values and delivered events remain observable.

A native helper arity failure retains its message, available error fields and
structured source attribution. For runtime interpreter errors,
`linkedspec.interpreter.to_json(error)` publishes `message` plus optional
`diagnostic`; it does not copy every raw error-table field. A binding error may
also expose raw `code`, `identifier`, `expected_kind` and `actual_kind`. A user
function arity error may expose raw `stage`, `helper_name`, `rule_label` and
`handler_source_label` without numeric expected/actual-arity fields. Inspect
those raw fields explicitly when needed; equal published JSON alone cannot
establish that every raw field is unchanged. Missing files and invalid UTF-8 remain loader
failures. A successful null or false value remains a successful JSON value.
Module loading occurs before the handler and still uses the interpreter's native
error output.

### Inspect a regex compile error

Use the matching API directly when your application needs the alternative
index, pattern and provider diagnostic. Catch the typed error with `pcall`:

```lua
local linkedspec = require("linkedspec")
local ok, failure = pcall(linkedspec.compile_runtime_regex_alternation, { "a", "é(" })
assert(not ok and linkedspec.is_runtime_regex_error(failure))
assert(failure.stage == "regex_compile" and failure.alternative_index == 1)
assert(failure.pattern == "é(")
print(failure.message)
```

The error identifies alternative `1` in source order and includes
`PCRE2 compile error at byte 3: missing closing parenthesis`. The index is
zero-based. The offset is measured from the start of the pattern. `é` takes
two UTF-8 bytes.

On both supported hosts, the native binding and matching API report the same
offsets and messages as PCRE2 for incomplete groups and character classes. The
primary CLI reports a parser failure on stderr and exits with status `1` for an
invalid pattern. Use the matching API above for the detailed diagnostic.

### Supply a matching cursor

Omit the cursor to start at byte zero. A supplied cursor must be an integer.
The matcher clamps negative and past-end offsets to the input bounds and
rejects offsets inside a UTF-8 character. Register construction uses an options
table whose optional `cursor_byte` follows the same rule.

```lua
local linkedspec = require("linkedspec")
local alternation = linkedspec.compile_runtime_regex_alternation({ "a" })
local input = "éa"
assert(alternation:seek_match(input).byte_start == 2)
assert(alternation:consume_match(input, 2).byte_start == 2)

local ok, failure = pcall(linkedspec.seek_match, alternation, input, false)
assert(not ok and linkedspec.is_runtime_regex_error(failure))
assert(failure.stage == "regex_offset" and failure.message == "byte offset must be an integer")

local registers = linkedspec.runtime_match_registers(input, { cursor_byte = 2 })
assert(registers.cursor_byte == 2 and registers:cursor_char_offset() == 1)
```

### Inspect a quoted ActionIR value

Lua reads each quoted value through its first unescaped matching delimiter.
Use `cat("é", "b")` to combine two strings in an action. Adjacent quoted
values produce a typed error. The diagnostic highlights the extra source:

```lua
local linkedspec = require("linkedspec")

local expression = linkedspec.parse_action_expression('cat("é", "b")')
assert(linkedspec.resolve_action_expression_contracts(expression).ok)

local ok, failure = pcall(linkedspec.parse_action_expression, 'cat("é" "b")')
assert(not ok and linkedspec.is_action_parse_error(failure))
local diagnostic = linkedspec.action_parse_error_to_json(failure)
assert(diagnostic.code == "trailing_string_literal_source")
assert(diagnostic.source_span.start == 8 and diagnostic.source_span["end"] == 11)

local unsupported = linkedspec.parse_action_expression('"x".𐐀Rule()')
assert(unsupported.kind == "raw_perl" and unsupported.reason == "unsupported_expression")
```

The span uses zero-based Unicode scalar offsets and excludes its end. A value
without an unescaped closing quote reports `unterminated_string_literal`.
Both quote styles decode escaped quotes and backslashes and retain regex
escapes such as `\s` in string values. An unsupported single-dot postfix after
a quoted receiver retains the unsupported-expression result.

Compilation keeps the same check when a grammar is rebuilt from its typed
`SpecFile` JSON. In a rule, the span is relative to the action body. The
example compiles both quote styles and runs their generated modules.

```lua
local linkedspec = require("linkedspec")
local ast, json = linkedspec.spec_ast, linkedspec.json
local load_chunk = loadstring or load

for _, expression in ipairs({ [=[cat("é", "b\"🐈")]=], [=[cat('é', 'b"🐈')]=] }) do
  local source = "Top::\n /x/\n E { return(" .. expression .. ") }\n"
  local spec = linkedspec.parse_spec(source)
  local reconstructed = ast.from_json("SpecFile", json.decode(json.encode(ast.to_json(spec))))
  local compiled = linkedspec.compile_spec(reconstructed)
  local generated = assert(load_chunk(linkedspec.emit_lua_source_v2(compiled, "quoted.spec")))()
  assert(generated.execute("x") == 'éb"🐈')
end
```

With `return(cat("é" "b"))`, compilation reports
`trailing_string_literal_source` at the half-open action span `[15, 18)`.
That check also runs with `validate_source = false`. When a generated module
loads a malformed embedded `SpecFile`, `generated_source_compile_failed`
reports the source identity and the underlying parser error text.

### Inspect an ActionIR harray literal

Every member of a harray literal uses `key: value`. In Lua, a member without a
top-level colon reports `harray_member_missing_separator`. The source span
covers the offending member, including any nested expression within it.

```lua
local linkedspec = require("linkedspec")

local harray = linkedspec.parse_action_expression('{ "key": 1, "nested": { "name": "é" } }')
assert(harray.kind == "hash_literal" and #harray.entries == 2)

local ok, failure = pcall(linkedspec.parse_action_expression, "{ key: 1, 99 }")
assert(not ok and linkedspec.is_action_parse_error(failure))
local diagnostic = linkedspec.action_parse_error_to_json(failure)
assert(diagnostic.code == "harray_member_missing_separator")
assert(diagnostic.source_span.start == 10 and diagnostic.source_span["end"] == 12)
```

Quote fixed field names because keys are expressions. A nonempty brace
expression with no top-level pair is an eager block. A colon inside a string
or nested value stays part of that value.

Compiled and generated execution preserve the complete nested harray. For
example, the colon in `"a:b"` stays inside the array item.

```lua
local linkedspec = require("linkedspec")
local source = [[
Top::
 /x/
 E { return({ "key": 1, "nested": { "name": "é", "items": [1, "a:b"] } }) }
]]
local compiled = linkedspec.compile_spec(linkedspec.parse_spec(source))
local load_chunk = loadstring or load
local generated = assert(load_chunk(linkedspec.emit_lua_source_v2(compiled, "harray.spec")))()
assert(linkedspec.json.encode(generated.execute("x")) ==
  '{"key":1,"nested":{"items":[1,"a:b"],"name":"é"}}')
```

Normal and reconstructed compilation reject
`return({ "é": 1, mystery_probe() })` at the half-open action span `[17, 32)`.
The diagnostic points to `mystery_probe()` because it has no top-level colon.
Compilation checks the member even with `validate_source = false`. When a
generated module loads a malformed embedded `SpecFile`, the error identifies
the source and carries the underlying parser error text.

### Inspect static diagnostics in an attached switch

The contract resolver walks the whole attached body in source order. It
reports unknown calls in every branch and between branches, even when the
runtime would reject the switch structure before evaluating its subject.

```lua
local linkedspec = require("linkedspec")
local expression = linkedspec.parse_action_expression([[
switch("ready") {
 case("ready") { return("go") }
 missing_trailing()
}
]])
local resolution = linkedspec.resolve_action_expression_contracts(expression)
assert(not resolution.ok and #resolution.diagnostics == 1)
local diagnostic = resolution.diagnostics[1]
assert(diagnostic.code == "unknown_helper")
assert(diagnostic.source == "missing_trailing()")
```

The static check includes calls in both default bodies if the source has two.
Runtime validation rejects the duplicate before running the subject or either
branch.

The runtime interpreter error exposes the structural failure in its diagnostic.

```lua
local linkedspec = require("linkedspec")
local source = [[
Top::
 /x/ E {
   switch(exit_now(40)) {
     default { return(1) }
     default { return(2) }
   }
 }
]]
local compiled = linkedspec.compile_spec(linkedspec.parse_spec(source))
local ok, failure = pcall(linkedspec.runtime_parse, linkedspec.runtime_engine(compiled), "x")
assert(not ok and linkedspec.is_runtime_interpreter_error(failure))
local diagnostic = failure.diagnostic
assert(diagnostic.code == "malformed_statement_control")
assert(diagnostic.reason == "duplicate default")
assert(diagnostic.control_keyword == "default" and diagnostic.action_kind == "control_default")
assert(diagnostic.rule_label == "Top")
```

Generated execution uses its `generated_execution_failed` envelope and includes
the failing rule, source identity, and interpreter message.

### Set the runtime iteration limit

`runtime_engine` uses 10,000 when you omit `max_iterations`. Supply a positive
integer to change the guard for repetitions and attached `while` loops. An
invalid supplied value raises a typed runtime error during construction.

```lua
local linkedspec = require("linkedspec")
local source = 'Top::\n /x/\n E { return("ok") }\n'
local compiled = linkedspec.compile_spec(linkedspec.parse_spec(source))

local engine = linkedspec.runtime_engine(compiled, { max_iterations = 20 })
assert(linkedspec.runtime_parse(engine, "x").value == "ok")

local ok, failure = pcall(linkedspec.runtime_engine, compiled, { max_iterations = false })
assert(not ok and linkedspec.is_runtime_interpreter_error(failure))
assert(failure.message == "max_iterations must be a positive integer")
```

### Supply runtime options

`runtime_engine`, `runtime_parse`, `runtime_execute` and the traced variants
accept an options table. Omit the argument or use `{}` for defaults. A supplied
boolean, number or string raises a typed table error. Traced calls copy the
options before installing their emitter.

```lua
local linkedspec = require("linkedspec")
local source = 'Top::\n /x/\n E { return(false) }\n'
local compiled = linkedspec.compile_spec(linkedspec.parse_spec(source))
local engine = linkedspec.runtime_engine(compiled)

assert(linkedspec.runtime_parse(engine, "x").value == false)
assert(linkedspec.runtime_execute(engine, "x", {}).value == false)

local ok, failure = pcall(linkedspec.runtime_execute, engine, "x", false)
assert(not ok and linkedspec.is_runtime_interpreter_error(failure))
assert(failure.message == "runtime parse options must be a table")
```

### Supply generated execution options

Generated execution accepts an omitted options argument or a table on both
direct and traced calls. A freshly emitted module uses the same validation.

```lua
local linkedspec = require("linkedspec")
local source = 'Top::\n -> Done { return(7) }\nDone::\n /x/\n'
local compiled = linkedspec.compile_spec(linkedspec.parse_spec(source))
local load_chunk = loadstring or load
local generated = assert(load_chunk(linkedspec.emit_lua_source_v2(compiled, "example.spec")))()

assert(generated.execute("x", { top_rule = "Top" }) == 7)
local ok, message = pcall(generated.execute, "x", false)
assert(not ok and message == "GeneratedSourceError: generated execution options must be a table")
```

`generated_source_execution_failed` also accepts omitted options or a table.
Its optional `rule_label` and `handler_family` fields annotate the typed error
it constructs.

## Package and relocate the application

The launcher `bin/parse-words` derives its application root from its own location,
selects `vendor/linkedspec` and the chosen ABI directory, and configures writable
application-local data. It preserves the caller's working directory, so a relative
grammar argument is caller-relative. It rejects missing supporting grammar/native
products before starting the parser. For example:

```sh
bash "$APP_ROOT/bin/parse-words" puc "$APP_ROOT/specs/word.spec" alpha Beta
```

Keep a matching Lua interpreter and PCRE2 runtime library installed. Native
products are specific to their ABI, architecture and linked runtime libraries;
moving them on the verified host does not prove compatibility with another host.
No compiler, dependency build or native rebuild is needed for ordinary execution.

For a smaller source deployment, archive the committed Lua modules, grammar assets
and managed wrappers while preserving their relative layout. Copy the application's
adapter, launcher, grammar and already-built parsing modules:

```sh
ABI=puc
BUNDLE="$APP_ROOT/dist/lua-app"
mkdir -p "$BUNDLE/bin" "$BUNDLE/specs" "$BUNDLE/vendor/linkedspec" \
  "$BUNDLE/build/native/$ABI"
git -C "$LINKEDSPEC_ROOT" archive HEAD lua/src specs tools | \
  tar -x -C "$BUNDLE/vendor/linkedspec"
cp "$APP_ROOT/bin/parse_words.lua" "$APP_ROOT/bin/parse-words" "$BUNDLE/bin/"
cp "$APP_ROOT/specs/word.spec" "$BUNDLE/specs/"
cp "$APP_ROOT/build/native/$ABI/linkedspec_regex_pcre2.so" \
  "$APP_ROOT/build/native/$ABI/linkedspec_filesystem_native.so" \
  "$BUNDLE/build/native/$ABI/"
bash "$BUNDLE/bin/parse-words" "$ABI" "$BUNDLE/specs/word.spec" 'alpha Beta'
```

Choose `ABI=luajit` for its matching prepared products. Copy any additional
application grammars you use. The word parser does not load the MCP interface,
so its third native module is unnecessary in this bundle. RGX/PGEN are absent.
Package reviewed committed source and compatible native products together;
`git archive` does not include uncommitted source edits.

The bundle returns `["alpha","Beta"]` and can be moved as a unit. Invoke the
launcher at its new location and supply the moved grammar path, or an explicit
caller-relative application grammar. Source/native files may be read-only, but
the bundle's application data and managed checkout-identity directories must be
writable. The deployment checks cover the two macOS arm64 toolchains listed
above.

## Run the maintained consumer checks

From the LinkedSpec repository root, prepare the checked-in example:

```sh
REPO_ROOT=$(pwd -P)
APP_ROOT="$REPO_ROOT/examples/integration/lua"
LINKEDSPEC_ROOT="$REPO_ROOT"
export LINKEDSPEC_PROJECT_DATA_ROOT="$APP_ROOT/.app-data/linkedspec"
export LINKEDSPEC_CACHE_ROOT="$LINKEDSPEC_PROJECT_DATA_ROOT/cache"
export LINKEDSPEC_SCRATCH_ROOT="$LINKEDSPEC_PROJECT_DATA_ROOT/scratch"
export TMPDIR="$LINKEDSPEC_SCRATCH_ROOT/tmp"
export TMP="$TMPDIR"
export TEMP="$TMPDIR"
bash tools/build_lua_native.sh puc "$APP_ROOT/build/native/puc"
bash tools/build_lua_native.sh luajit "$APP_ROOT/build/native/luajit"
bash tools/run_python_project_data.sh examples/integration/lua/verify_words.py --runtime puc
bash tools/run_python_project_data.sh examples/integration/lua/verify_words.py --runtime luajit
bash tools/run_python_project_data.sh examples/integration/lua/verify_deployment.py --runtime puc
bash tools/run_python_project_data.sh examples/integration/lua/verify_deployment.py --runtime luajit
```

The Python 3.9+ verifier uses already-built products and performs no native build.
It checks runtime/header identities, actual module sources, the native module
trio, exact supporting-grammar identity and its one-build cache, independent and
repeated values, Unicode paths, missing files/arguments, strict UTF-8, successful
null/false values, ignored ambient Lua initialization and missing native products.
Native hashes and modification times must remain unchanged after repeated calls.
All temporary fixtures are removed and application data stays on this volume.

For a prepared separate application, supply `--package`, `--library-root` and
`--grammar` explicitly. Its native products must already exist under
`build/native/puc` or `build/native/luajit`. Keep the application-owned storage and
products; do not substitute `tools/run_lua_project_data.sh` for the ordinary
consumer command, because that targeted test wrapper builds disposable native
products on every invocation.

The deployment verifier additionally checks exact Unicode events, typed exit and
arity records, stop behavior, null/false/nested values, trace separation and
option-like grammar paths. It constructs the committed source closure without
copying caches, packages only the two parsing modules, moves it to a Unicode path,
and verifies outside-cwd calls and unchanged source/native bytes. Controlled bad
caller and bad packaged supporting grammars prove which asset is selected;
missing assets fail explicitly. Its source-identity check compares the selected
library against the verifier repository's committed revision. Run it from a
matching checkout; a prepared separate application can use the same `--package`,
`--library-root` and `--grammar` options. No native build runs in either verifier.
