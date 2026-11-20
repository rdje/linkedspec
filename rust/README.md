# LinkedSpec — Rust Variant

A Rust implementation of the [LinkedSpec](https://github.com/rdje/linkedspec) progressive-extraction parser DSL.

To embed this backend in another Rust project, follow the
[application integration guide](../docs/linkedspec-book/src/public-api/integration-rust.md):
pinned submodules, RGX's published preparation, Cargo setup, native Lispish file
parsing, typed application values, errors and relocatable grammar packaging.

## Standalone lifecycle block

A rule-item-leading `{ ... }` is exact shorthand for `I { ... }`. Source parsing emits lifecycle `I` directly,
preserves the authored block source and line, and appends duplicate explicit/shorthand blocks in authored order.
Legacy serialized `PlainBlock` data remains readable and inert. Run the complete five-backend/six-runtime contract
with `bash tools/check_standalone_lifecycle_block_five_backend.sh` from the repository root.

Compact fluent calls accept horizontal spaces and tabs before their argument lists:
`I.set (message, "ok").return (message)` behaves like the unspaced form. The same scanner preserves
arguments on action, blind, bare and continued calls. Unterminated argument lists report a parse error.
Parentheses inside quoted or regex literals stay within the argument; nested and multiline lifecycle calls
retain their boundaries. See `examples/compact-fluent-literals.spec` in the mdBook for a complete example.

Slash-delimited regex operands retain literal braces inside rule blocks, including multiline patterns and
quoted text. Run `examples/regex-brace-blocks.spec` with the CLI; it returns
`[true,true,true,true,false,4,"é🦀}"]`. Numeric division and a following brace-pattern binding accept either
a semicolon or an authored newline; `examples/compound-slash-braces.spec` returns `[4,true]` on the CLI.

Free `cat(...)` requires two or more scalar fragments. Zero/one-argument calls return null without
evaluating their operands. Valid calls evaluate left to right and return null if any fragment is non-text.
See `examples/cat-arity.spec` and the mdBook helper reference for effects and helper-name precedence.

## What This Is

The `rust/` directory contains a Cargo workspace with two crates:

| Crate | Purpose |
|-------|---------|
| `linkedspec-core` | `.spec` parser, compiler, validation, HandlerIR types, expression AST |
| `linkedspec-runtime` | Handler execution engine, regex dispatch, helper functions, lifecycle interpreter, generated-source scaffold |

The Rust variant primarily interprets its compiled structural contract at runtime: the engine walks compiled rule
specifications and executes regex matching, child rule dispatch, and lifecycle code as direct Rust function calls.
It also exposes a generated-source path (`linkedspec_runtime::source_emitter`) that emits a Rust module embedding a
`CompiledSpec`, source identity, contract metadata, a validated rule-family plan, and typed `execute(input)` plus
compatible string-returning `parse(input)` entry points. Generated parsers now route through a
plan-aware executor: default, OR acode, AND acode, AND bcode, OR bcode, REP acode, REP bcode, REP-AND acode, and
REP-AND bcode families run directly. The generated-source test harness validates every supported structural family
and a manifest-backed corpus subset; the full 105-fixture corpus remains the interpreter oracle gate.

### Generated Rust source

New native callers should use the typed v2 API and supply the identity that owns the compiled input:

```rust
use linkedspec_runtime::source_emitter::{
    GeneratedSourceError, emit_rust_source_v2,
};

let source = emit_rust_source_v2(&compiled, "specs/example.spec")?;

// If a caller's Rust compiler rejects the emitted module, project that host
// boundary into the same portable generated-source error contract.
let compile_error = GeneratedSourceError::compile_failed(
    "specs/example.spec",
    "rustc exited with status 1",
);
assert_eq!(compile_error.source_identity, "specs/example.spec");
# Ok::<(), Box<dyn std::error::Error>>(())
```

The generated module identifies `linkedspec-generated-source-v2` / format 2 and exports exact contract id, source
identity, and `metadata()`. Its sole embedded plan contains deterministic ordered `label` / neutral `family` rows;
neither a global cursor mode nor a per-row cursor policy is serialized. During reconstruction, the five default/OR
families derive `seek` and the five AND families derive `consume`. A v1 contract is rejected before plan
reconstruction with `generated_source_contract_version_mismatch`, exact `expected_contract` / `actual_contract`,
and guidance to regenerate from the original `.spec` source. Typed
`execute`/`execute_with_trace` entrypoints return the direct effective-entry value or `GeneratedSourceError`;
legacy `parse`/`parse_with_trace` retain their original accumulator result and `String` error API. Existing
signatures resolve the first authored `Rule::`, falling back to the first declared rule. Their
`execute_with_options` / `execute_with_trace_and_options` and `parse_with_options` /
`parse_with_trace_and_options` sibling families accept `ExecutionOptions::with_entry_rule(...)`; that explicit
selector wins over every authored marker. Diagnostic-output combinations have corresponding option-bearing
siblings. The selector is invocation state: generated metadata and `plan()` expose only exact ordered
`label`/neutral-family rows, and `validate_plan(...)` distinguishes count, label, known-family mismatch,
and unknown-family failures before execution. Portable generated-rule enter/family/exit trace roles appear beside
the richer native trace. The generated-plan selection event reports the effective label and whether its basis was
an explicit selector, the first authored marker, or the first authored rule. Unknown explicit selection returns
`entry_rule_not_found` at `select_entry_rule`; zero-rule reconstructed state returns `no_rules_defined` at
`validate_spec`. `emit_rust_source(&compiled)` remains a compatibility adapter using `<inline>` identity.

Root-selection parity is closed at 7 complete / 0 pending. The recurring proof is
`bash tools/check_root_rule_selection_five_backend.sh`; it composes this exact 15-role Rust admission with Perl,
Dart, Julia, PUC Lua, LuaJIT, and the selected shared primary cases.

Duplicate regex-slot identity is closed at 7 complete / 0 pending. Rust matches
an ordered rule's required compiled slot directly, retains combined matching for
choice, and preserves exact slot identity through descriptors, generated source,
trace, and diagnostics. The cross-backend recurring proof is
`bash tools/check_duplicate_regex_slot_identity_five_backend.sh`.

Repeated-action result parity is closed at 8 complete / 0 pending. Rust treats
bare `OR` as minimum-one repetition, collects one typed action-edge return per
accepted explicit-repetition hit, preserves lifecycle whole-rule returns and
scalar pipe, and retains generated-source v2. The exact six-runtime recurring
proof is `tools/check_repeated_action_result_five_backend.sh`.

## Quick Start

```bash
cd rust/
cargo build
cargo test
```

From the repository root, `bash tools/run_rust_local.sh` is the focused operational gate. It checks formatting,
runs the complete `linkedspec-core` package before the complete `linkedspec-runtime` package, builds the primary
command, and runs the shared byte-exact CLI manifest in default and POSIX option environments. Rule-local cursor
slice `FUTURE-PARITY-BACKLOG.9.1.4.6` removes the retired global option/trace projection, so the focused primary
leg now passes all 63 cases in both environments.

### Callable codeblock values and invocation

Five-backend callable recurring/public admission is complete; this Rust consumer remains one unchanged leg of
the neutral, Perl, Rust, Dart, Julia, PUC Lua, and LuaJIT composition.

Rust recognizes exact brace-pipe forms `{|params| body }` and `{|| body }` as inert callable-codeblock data, then
executes a bound value through `cb(args)`:

```text
Top::
 /x/ -> Done {
   state = "before"
   cb = {|value| state = cat(state, value); return(state) }
   alias = cb
   result = alias("!")
   return({ "state" : state, "result" : result })
 }

Done::
 /x/
```

Constructing and assigning `cb` does not execute its body. Invoking `alias("!")` later updates the caller's
nonparameter `state` binding and returns `"before!"`, so both result fields are `"before!"`. The stored value has
the neutral eight-field `codeblock_literal` shape: version, fixed/rest callable signature, exact body source,
typed ActionIR body, exact literal source, and half-open source/body spans. Spans use Unicode character coordinates
in the containing action source, including nested literals. Empty and keyed braces remain harrays, and ordinary
nonempty `{ statements }` remains an eager block value.

The record stays plain data through `CompiledSpec` JSON, user-function arguments/results, generated-plan
reconstruction, and emitted Rust source; no Rust closure or captured environment is encoded. Semantic binding
descriptors report a `codeblock` value shape with the same signature. Controls, helpers, and registered user
functions win over a same-named codeblock binding. Positional arguments evaluate once from left to right before
recursively copied fixed/rest values enter temporary bindings; prior same-name bindings restore on success or
failure, while other caller bindings remain live. `return(...)` exits only the invocation, a final expression is
the implicit result, receiver chains may continue, and a standalone call discards only the result.

```text
outer = "kept"
collector = {|outer, ...items|
  return({ "outer" : outer, "items" : items })
}
count = collector("local", "a", "b")["items"].length()
# count == 2; outer == "kept"
```

A callable may also declare one final contextual codeblock value. Attached and direct parenthesized eager-block
spellings normalize through callable metadata to the same zero-positional codeblock argument:

```text
fn apply(value, callback: codeblock) { return(callback()) }

attached = apply("ready") { return(cat(value, "!")) }
parenthesized = apply("ready", { return(cat(value, "!")) })
# both values are "ready!"
```

The same metadata owner governs helper `with`, receiver `.with`, and tree receiver callbacks. An explicit
`{|item| ...}` argument keeps its own signature; an harray such as `{ "item" : value }` remains an harray and a
typed final slot rejects it as `final_argument_not_codeblock`. The compiler preserves contextual source
provenance until the complete builtin/user-function registry is known, then emits one typed `codeblock_argument`.
Ordinary non-codeblock `{ statements }` arguments remain eager block values, and attached `if`/`switch`/`while`
forms retain their control semantics. Native, reconstructed, generated-plan, and emitted-source execution all
reuse the same runtime evaluator without a Rust closure or captured environment.

Runtime failures use the existing structured diagnostic envelope with exact neutral codes:
`codeblock_arity_mismatch`, `codeblock_keyword_arguments_unsupported`, `value_not_callable`, `unknown_helper`,
and `codeblock_recursion_unsupported`. They retain callable name, expected/got counts, runtime value kind, unknown
name, or ordered cycle as applicable. Generic attached/parenthesized final-block equivalence is current through
`.11.4.3`.

Rust execution, descriptor projection, generated-source v2, and public option/CLI removal are current through
`.9.1.4.6`. The parser retains complete-line and header-rest bare edges as
typed nodes; validation derives AND bare edges as blind calls and OR/default bare edges as action edges, rejects
undefined/mixed/index/group shapes with portable code/stage/fields, and compilation preserves that ownership in
the corresponding dispatch table. Compact `|` is authored OR and compact `&` is authored AND. Normal live,
loaded, and ordinary JSON-reconstructed rules derive seek/consume from the rule being entered; compiled rules no
longer store an independently mutable policy, and execution options select only an entry rule.
Descriptor v1 publishes the neutral cursor identity plus each rule's normalized family, derived policy, aggregate
ownership, and ordered semantic edge rows without root/rule global fields. Generated source likewise derives
policy from its minimal neutral family plan and has no serialized cursor field. The primary command recognizes
the retired `--parse-mode` spelling only to return the targeted usage error; help and request traces expose no
global cursor field.

### Compiled descriptor introspection

Rust exposes the backend-neutral outward descriptor directly from its in-memory compiled state:

```rust
use linkedspec_core::compiler::compile;
use linkedspec_core::parser::parse_spec;

let spec = parse_spec("Top::\n -> Child\n\nChild:\n /x/\n")?;
let compiled = compile(&spec)?;

let typed = compiled.descriptor_state();
assert_eq!(typed.meta.descriptor_model, "compiled_descriptor_state");
assert_eq!(typed.meta.cursor_contract, "linkedspec-rule-local-cursor-v1");
assert_eq!(typed.meta.compiled_rule_order, ["Top", "Child"]);
assert_eq!(typed.spec["Top"].dependency_refs[0].label, "Child");
assert_eq!(typed.spec["Top"].meta.family, "or_default");
assert_eq!(typed.spec["Top"].meta.cursor_policy, linkedspec_core::types::ParseMode::Seek);
assert_eq!(typed.spec["Top"].meta.resolved_edges[0].ownership, "action");

let json = compiled.to_descriptor_json()?;
assert!(json.get("dependency_regex_map").is_some());
# Ok::<(), Box<dyn std::error::Error>>(())
```

`descriptor_state()` returns typed, serializable records from `linkedspec_core::descriptor`;
`to_descriptor_json()` returns the same public `spec` / `functions` / `dependency_regex_map` / `meta` projection
as JSON. Neither API depends on `linkedspec-runtime` or launches a subprocess. Runtime execution continues to use
`CompiledSpec` directly. Each resolved-edge row contains `ownership`, `target`, child `regex_index`, `block`, and
`fluent`; bare/explicit provenance is optional and intentionally omitted after semantic normalization.

### Structured runtime diagnostics

Native Rust callers can opt into the backend-neutral diagnostic record without changing existing string-returning
code:

```rust
use linkedspec_runtime::engine::Engine;

let engine = Engine::new(compiled)
    .with_spec_name("Example")
    .with_spec_path("/specs/Example.spec");

match engine.execute_with_diagnostics("input") {
    Ok(value) => println!("{value}"),
    Err(error) => {
        eprintln!("{}", error.message());
        eprintln!("failing rule: {:?}", error.diagnostic().rule_label);
        eprintln!("{}", error.to_json()?);
    }
}
# Ok::<(), Box<dyn std::error::Error>>(())
```

`RuntimeExecutionError` keeps the original message and a serializable `RuntimeDiagnostic` with `type`, `stage`,
`owner_stage`, `summary`, `detail`, and available spec/top/rule/handler identity. Use
`execute_value_with_diagnostics(...)` for direct entry-rule values. Existing `execute(...)` / `execute_value(...)`
remain compatible `Result<_, String>` adapters over the same path; successful JSON values are identical.

## Architecture

```
.spec file
    │
    ▼
┌──────────────────────────┐
│  linkedspec-core         │
│  ├─ parser.rs            │  → AST (SpecFile, Rule, BodyElement)
│  ├─ validation.rs        │  → validates rules, edges, regexes
│  ├─ compiler.rs          │  → CompiledSpec (HandlerIR-like)
│  ├─ expr.rs              │  → expression parser (CodeBlock)
│  └─ types.rs             │  → shared types (RuntimeValue, ParseMode)
└──────────┬───────────────┘
           │ CompiledSpec
           ▼
┌──────────────────────────┐
│  linkedspec-runtime      │
│  ├─ engine.rs            │  → lifecycle loop, helper dispatch
│  ├─ helpers/regex_engine │  → regex alternation (seek/consume)
│  ├─ runtime.rs           │  → RuntimeContext (variable store)
│  ├─ source_emitter.rs    │  → generated Rust module emitter + family plan
│  └─ helpers/             │  → 80+ helper functions
└──────────┬───────────────┘
           │
           ▼
       JSON output
```

### Semantic introspection

`linkedspec-runtime` exposes an opaque immutable `SemanticIndex` whose typed and raw-neutral queries implement the
same `linkedspec-semantic-query-v1` contract as every other backend. Construction accepts copied in-memory text or
strict UTF-8 bytes plus caller-owned logical identity; it never infers or reads a path:

```rust
use linkedspec_runtime::semantic_index::{
    SemanticIndex, SemanticIndexOptions, SemanticQuery, SemanticQueryOperation,
    SemanticSourceDetail,
};

let index = SemanticIndex::from_source(
    "Top::\n /x/\n",
    SemanticIndexOptions::new("example.spec", SemanticSourceDetail::Text),
)?;
let mut request = SemanticQuery::new(SemanticQueryOperation::List);
request.record_kinds = vec!["rule".to_string()];
request.source.detail = SemanticSourceDetail::Identity;

let response = index.query(&request);
assert!(response.ok);
assert_eq!(response.records[0].id, "rule:Top");
# Ok::<(), Box<dyn std::error::Error>>(())
```

`SemanticQuery::new` supplies the canonical typed defaults. `index.capabilities()` reports the snapshot's effective vocabulary and limits. `index.query_neutral(&value)`
validates the exact JSON-like envelope and shares the typed evaluator. Normal execution can receive a
`RuntimeSemanticObservationSink`; after completion, `with_execution_observation` derives a separate immutable
index containing execution/event records. Queries never compile, execute, trace, read paths, expose `CompiledSpec`,
or mutate either index. Current semantic rollout 9/9 and native admission 6/6 are closed under the independent
128-mutation neutral checker and the six-runtime recurring proof.

### Native MCP server

ADR `0058` and `FUTURE-PARITY-BACKLOG.10.9.3.1` provide a public in-process
`linkedspec_runtime::McpServer`. A host registers an already-created immutable `Arc<SemanticIndex>` with an opaque
1..4,096-byte authorization context and optional lowering-only policy, then calls `dispatch` with decoded JSON
values or `serve_stdio` over borrowed `Read`/`Write` streams. The server implements only modern
`server/discover`, `tools/list`, the capabilities/query `tools/call`
operations, and cancellation notifications. It never loads source, compiles, executes, traces, or caches semantic
responses.

Production handles contain 256 operating-system-random bits encoded as 43 unpadded base64url characters. The
registry stores only the index, a SHA-256 authorization digest, absolute monotonic expiry, and effective policy;
unknown, expired, revoked, and unauthorized handles return the same tool error. The generated filesystem-free
binding is derived from the one neutral MCP contract and checked after independent contract validation. Decoded
and wire responses carry the Rust server identity while preserving exact native semantic payloads.

`serve_stdio(input, output, authorization, log)` consumes strict UTF-8 JSON lines in fixed 65,536-byte reads,
retains no more than the 1,048,576-byte contract payload plus a possible CR, drains an overlong frame before
continuing, accepts LF/CRLF and one complete final EOF frame, and rejects decoded duplicate keys, malformed
escapes/surrogates/numbers, batches, invalid request-id lexemes, and nesting beyond 64. Validated responses use
sorted-key UTF-8 JSON plus exactly one LF. Request activity remains live until a successful flush, so cancellation
before emission suppresses the frame while cancellation after emission cannot retract it.

Normal operation and clean EOF are silent. EOF, read failure, write failure, or flush failure shuts the server
down and releases every retained `Arc`; an optional separate log receives only
`linkedspec_mcp_io_failure\n`, and the caller receives the typed sanitized error. Safe Rust's exclusive mutable
borrows prevent the same writer from serving as protocol output and log. Exact twelve-role Rust admission
`.10.9.3.3` composes the public behavior; subsequent Dart, Julia, and shared Lua admissions plus recurring
all-twenty proof close the shared ledger at 5/5 implementations, 6/6 runtimes, and rollout complete/141. There is no MCP
executable, primary-CLI mode, SDK/network transport, source bootstrap, semantic cache, aggregator, or legacy
adapter. No-change `.10.9.3.4` recomposes the committed Rust owners without another implementation or test owner;
final `.10.9.7.2` closes the MCP parent, and `.10.10` locks the current public projection.

## Lifecycle Loop

For non-repeating rules: `I → LS → match → (acode dispatch) → LE → E`
For repeating rules: `I → loop { LS → match → LE → IT } → EX → E`
On no-match: `I → LS → no match → LX → E`

## Supported Helpers (v0.1)

The engine implements 80+ helpers covering:

- **Working variables and assignment**: Bare typed bindings carry scalar, array, harray, or codeblock values; use `name = value` or `set(name, value)`, including `set(items, [])` and `set(meta, {})`
- **Unknown helper fallback**: helper-looking calls outside the current contract return `undef` through the generic unknown-helper path rather than a name-specific retired-helper implementation
- **Arrays**: `array`, `copy`, `push`, explicit `is_nonempty(...)` guard plus `push(...)`, `count`
- **Scalars**: bare scalar reads, `coalesce`, `coalesce_nonempty`, `cat`
- **Capture**: `entry_text`, `entry_group`, `entry_groups`, `entry_len`; an absent/out-of-range compacted capture
  returns `undef`/JSON `null`, while a participating empty capture remains the empty string
- **Match**: `match_text`, `match_group`, `match_groups`, `match_len`
- **Control flow**: `return`, `return_undef`, `exit_now`, `next`
- **Strings**: `trim`, `lowercase`, `uppercase`, `length`, `substr`, `split`, `split_each`, `trim_each`, `lowercase_each`, `uppercase_each`, `filter_nonempty`, `filter_match`, `uniq`, `sorted`, `reversed`, `take`, `take_last`, `drop_front`, `drop_back`, `slice`, `contains`, `index_of`, `is_empty`, `is_nonempty`, `is_defined`, `is_undefined`, `join_values`, `flat_array`, `concat_arrays`
- **String matching**: `starts_with`, `ends_with`, `contains_substr`, `matches`, `replace_substr`, `rm_prefix`, `rm_suffix`
- **Hashes**: `hash`, `copy`, `merge_hash`, `set_key`, `rename_key`, `drop_keys`, `pick_keys`, `sorted_keys`, `sorted_values`, `count_keys`, `has_key`, `flat_hash`; direct nested access reads fields from scalar-held hash/array payloads
- **Arithmetic**: `num_add`, `num_sub`, `num_mul`, `num_div`, `num_mod`, `num_abs`, `num_floor`, `num_ceil`, `num_round`, `num_min`, `num_max`, `num_clamp`, `num_sum`, `num_avg`, `num_median`, `num_range`
- **Cursor/position**: `cursor_pos`, `cursor_line`, `cursor_col`, `cursor_rest`, `cursor_rest_len`, `input_text`, `input_len`, `input_slice`
- **Marks/capture**: anonymous start/bridge, slice/line/column/position, stable and advancing cursor/rest reads;
  named mark creation, input boundaries, copy/existence/position, stable and advancing from/between reads, and
  anonymous-to-named capture bridging. Bare mark arguments remain symbolic identifiers; quoted names are also
  accepted.
- **Debug**: `print`, `say`, `print_each`
- **Dispatch**: `call`

## Logical Helpers

`and`, `or`, and `not` are ordinary eager boolean value helpers. `and` and `or` require at least one positional
operand; `not` requires exactly one. The runtime validates those arities before evaluating an operand, so
`and()` and `not(false, side_effect())` fail with `helper_arity_mismatch` without running `side_effect()`.
After a valid call is admitted, every operand evaluates exactly once from left to right—even after a decisive
false `and` value or true `or` value.

`RuntimeValue::as_bool` is the shared typed truth seam for those helpers and lazy `if`/`switch`/`while` controls.
Null, false, numeric zero, empty strings, and empty arrays/harrays are false. Nonzero numbers, every nonempty
string (including `"0"` and `"false"`), and nonempty aggregates are true. A typed codeblock is true without being
invoked. Explicit callable-literal construction and bound-variable invocation are current as described above;
testing truthiness still never invokes the value.

```text
Top::
 /x/
 E {
   seen = []
   eager = or(true, { push(seen, "still-runs"); return(false) })
   lazy = if(false, { push(seen, "skipped"); return(true) }, { return(false) })
   return(hash("eager", eager, "lazy", lazy, "seen", copy(seen)))
 }
```

The result is `{"eager":true,"lazy":false,"seen":["still-runs"]}`. Native and serialized execution, generated
plans, typed `execute_generated_parser_v2` / traced v2, compatibility direct/traced calls, and independently
compiled emitted `execute`/`execute_with_trace`/`parse`/`parse_with_trace` roles preserve that behavior. Typed v2
returns the direct top-rule value; compatibility roles intentionally retain their historical parse-output array.
Shared primary case `success_logical_helpers_eager` passes every backend command in default and POSIX
environments. Run the whole recurring cross-backend proof from the repository root with
`bash tools/check_logical_helper_five_backend.sh`.

## Diagnostic Output Events

Parser-authored `print`, `say`, and `print_each` use a caller-owned typed event channel; they never write host
stdout/stderr directly. Arity rejects before effects (`print`/`say` need at least one argument; `print_each` needs
two or three), valid arguments evaluate once left-to-right, and an absent sink stays quiet. Native top-rule and
direct-value execution accept the optional sink explicitly through `execute_with_diagnostic_output` and
`execute_value_with_diagnostic_output`:

```rust
use linkedspec_runtime::{RuntimeDiagnosticOutputEvent, RuntimeDiagnosticOutputSink};
use std::{cell::RefCell, convert::Infallible, rc::Rc};

let events = Rc::new(RefCell::new(Vec::<RuntimeDiagnosticOutputEvent>::new()));
let captured = Rc::clone(&events);
let sink = RuntimeDiagnosticOutputSink::new(move |event| {
    captured.borrow_mut().push(event);
    Ok::<(), Infallible>(())
});

let output = engine.execute_with_diagnostic_output(input, Some(&sink))?;
let value = engine.execute_value_with_diagnostic_output(input, &options, Some(&sink))?;
```

Each `RuntimeDiagnosticOutputEvent` has exactly `helper_name`, `rule_label`, and Unicode `message`. Rich events
stay outside `RuntimeDiagnostic`, native trace, parse values, and the primary command. The typed
`RuntimeDiagnosticOutputExecutionError` keeps ordinary runtime failure, the caller's concrete sink error, and
`RuntimeExitNow { status }` distinct.

Emitted modules preserve legacy `execute`/`execute_with_trace` signatures and add paired
`execute_with_diagnostic_output` and `execute_with_trace_and_diagnostic_output` entrypoints:

```rust
let value = generated_parser::execute_with_diagnostic_output(input, Some(&sink))?;
let traced = generated_parser::execute_with_trace_and_diagnostic_output(
    input,
    trace_config,
    Some(&sink),
)?;
```

Compatibility generated roles likewise expose `parse_with_diagnostic_output` and
`parse_with_trace_and_diagnostic_output`. Their `GeneratedDiagnosticOutputExecutionError` preserves generated-
source attribution, compatibility failure, caller sink error, and typed immediate exit as separate outcomes.

## Relationship to Perl Reference

The Perl reference implementation lives at `perl/LinkedSpec.pm`. The Rust variant:

- Uses the **same** `.spec` file format (parses all shipped specs)
- Uses the **same** lifecycle model (I/LS/LE/E/EX/IT/LX blocks)
- Uses the **same** regex dispatch semantics (seek/consume modes)
- Uses the **same** rule modes (AND, OR, OR+, AND+, bounded, *, +, ?, &, |)
- **Does not** generate Perl code or use `eval` — the default runtime path interprets `CompiledSpec` directly
- Provides generated Rust source that embeds `CompiledSpec` plus a validated family plan; default/OR/AND acode and
  AND/OR/REP acode-bcode families now execute directly through the plan-aware generated executor, with an
  all-family compile/run matrix plus a curated manifest-backed corpus-subset proof
- **Does not** implement the legacy plugin system (`.plg` files, `PPlugin`)

## Test Corpus

All shipped `.spec` files from the parent `specs/` directory are parsed, validated, and compiled as part of the test suite. The integration test discovers them directly, including `SExprDocumentV1.spec`, and covers:

- Full pipeline: parse → validate → compile → execute
- Recursive grammars (self-referencing rules with multi-entrypoint dispatch)
- Lifecycle marker ordering (I, LS, LE, IT, LX, EX, E)
- Blind-call dispatch (AND rules with sequential `=> child` edges)
- REP bounds (OR{N,M}, *, +, bounded repetition)

## Building

RGX's [published integration contract](../rgx/docs/INTEGRATION.md) requires
Rust **1.95 or newer**. LinkedSpec's integration proof uses Rust 1.95.0 on macOS
arm64; it does not establish support for an older compiler or another platform.
Follow that contract's bootstrap instructions before building a new checkout,
running preparation through `tools/project_data_run.sh` to keep its data local.
For an embedding application, the [application integration guide](../docs/linkedspec-book/src/public-api/integration-rust.md#initial-rgx-preparation)
also supplies host workspace and storage setup. RGX owns transitive preparation.

Run development commands from the LinkedSpec repository root so the maintained
wrapper keeps package stores, temporary files and build products local:

```bash
bash tools/run_cargo_local.sh build --manifest-path rust/Cargo.toml
bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml
bash tools/run_cargo_local.sh clippy --manifest-path rust/Cargo.toml
bash tools/run_cargo_local.sh build --release --manifest-path rust/Cargo.toml
```

## License

MIT OR Artistic-2.0 (same as the Perl reference).
