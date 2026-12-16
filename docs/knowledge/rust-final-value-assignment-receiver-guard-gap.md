---
id: rust-final-value-assignment-receiver-guard-gap
title: "Rust final value-block assignments share the active map_leaves receiver guard"
answers:
  - "why does a final Rust map_leaves callback assignment bypass the receiver guard"
  - "does Rust reject final same-receiver nested writes inside map_leaves bang"
  - "which task owns the Rust final-expression receiver guard repair"
  - "why does adding return value change Rust map_leaves receiver-write rejection"
  - "why does the Rust receiver guard point at a comment or a skipped assignment"
  - "why did a Rust receiver write in a called codeblock have a zero span"
  - "why does a Perl map_leaves guard report a callback offset instead of an action offset"
  - "why does attaching a trailing comment change the scalar assignment lowerer result"
  - "where do Dart and Julia locate guarded array-end writes"
  - "why do Dart and Julia receiver spans drift after CRLF"
  - "how does Julia retain the defining receiver span of identical codeblocks"
  - "why did Lua receiver spans restart in contextual codeblocks returned by a function"
  - "why did Rust copy turn a codeblock returned by a rule into an empty array"
  - "how do emitted parsers carry a receiver mutation diagnostic"
date: 2026-12-15
status: .58.3 closes the receiver diagnostic repairs with the receipt-bound mutation and primary CLI matrices. Historical observations below retain their original scope.
tags: [rust, mutation, map-leaves, assignment, guard, value-block, diagnostics]
evidence: "SESSION-STARTUP-READING.3.3.19 compares six exact fixtures through the verified Rust primary CLI and Perl Get at clean activation acbadc0fce4abdc03585c0fd26c9a1f7545958e2. Rust accepts final scalar/nested writes to the active tree receiver; Perl rejects both with receiver_mutation_reentrant. Nonfinal and explicit-return controls reject on both, while unrelated final assignment agrees. Complete engine reading locates the final-assignment bypass around eval_expr's guard."
reverify: "bash tools/ram_guard.sh -- bash tools/run_cargo_local.sh test -j1 --locked --offline --manifest-path rust/Cargo.toml -p linkedspec-runtime --lib --test map_leaves_mutation_contract -- --test-threads=1 receiver_mutation_ signed_write_guard_precedes_selector final_checkpoint_cannot_supply_a_block_result final_writes_follow_ receiver_validation_and_every_authored_reentrant_write_are_typed receiver_write_spans_follow_ same_spelling_function_parameter_is_a_distinct_binding_identity"
---

# Final value-block writes

At `825fedb28` the Rust CLI still accepted both final writes below.
In .58.1 the final expression uses `eval_expr`, which checks the
resolved binding before evaluating a write. This covers scalar, append,
legacy hash index and nested path assignments. A recognition checkpoint
still cannot supply the final block result. The ordinary assignment path
would otherwise open a transaction. See [[map-leaves-mutation-rust-runtime]].

The private engine tests verify exact errors, retained unrelated effects,
unchanged receiver state and a successful retry. The native contract
tests distinguish a local binding, a function parameter, a codeblock
parameter and a write to the outer binding. For
`tree = {"a":"A"}; cb = {|x| tree = x }; tree.map_leaves!() { cb(value) }`,
the initial guard repair reported zero instead of offset 28. When a
codeblock is called inside the traversal, use its own body and character
base to find the write. A traversal started inside a codeblock still
uses the immediate callback's sites.

## Repeated target diagnostics

SESSION-STARTUP-READING.58.4 owns the scalar and append location repair.
Use the Rust `receiver_write_spans_follow_the_executed_assignment` test
with `tree = [1]; tree.map_leaves!() { PREFIXtree = 2 }`.
Substitute each prefix below, decoding LF. The write is rejected but
before the repair `receiver_mutation_write_sites` kept the first matching
spelling per attempt, even in comments, regexes and inactive branches.

| Prefix | Reported start | Executed start |
| --- | ---: | ---: |
| `# tree = ignored\n` | 35 | 50 |
| `if(false) { tree = 1 }; ` | 45 | 57 |
| `flag = matches("tree =", /tree =/); ` | 59 | 69 |

The Rust ActionIR parser now records the target range on each authored
`AssignScalar` and `AssignArrayAppend` expression. The runtime guard uses
the executed expression's range in the enclosing action's Unicode
coordinates after resolving the active binding. Old compiled data with
missing target spans still uses the previous lookup.

At activation `9f385ef63`, the comment fixture failed at `[35,39)` instead
of `[50,54)`. After the repair the focused command above passes eight
private guard tests and four public tests. It checks native and restored
locations for comments, regexes, skipped branches and return operands,
including Unicode before the target, plus rejection before operand effects,
shadowing, rollback and retry. The core regex and symbol statement-boundary
tests and mdBook rendering pass. See `.58.2` for legacy and generated-route
verification, and `.58.3` for canonical closeout.

At `da42be2e9`, the legacy lookup also affected `set(tree, 2)` after a skipped
`if(false) { set(tree, 1) }` and `tree.push_back(2)` after a skipped
`if(false) { tree.push_back(1) }` in the same `[1]` callback. The native
probe reported starts of 45 for both. The executed starts are 61 and 66.

SESSION-STARTUP-READING.58.5 records the whole parenthesized helper call
on `Expr::Call` when the helper targets a binding. The first array-end
method records the receiver's identifier span on `FluentCall`, including
a bare identifier inside grouping parentheses. The parser and guard share
the mutation classification. Reconstructed nodes without the optional
spans use the legacy lookup. The focused call regression checks the skipped
`set`, symbol alias, Unicode `push_back` and grouped receiver examples
through native execution and compiled JSON restore. The skipped helper
was RED at `[45,57)` and is now `[61,73)`. Focused guard, parser-consumer
and mdBook checks passed. Generated-route proof follows below.

## Generated Rust and native peer probes

.58.3 uses the existing six-runtime mutation oracle inside the canonical
gate. It covers binding identity, final and nonfinal writes, callback-local
nested writes, rejected operands and native or generated diagnostic routes.
The mdBook examples show both placements of a guarded write and how to
return an edited detached leaf. Run the exact staged verification with
`LINKEDSPEC_RUN_MUTATION_MATRIX=1 LINKEDSPEC_RUN_CLI_MATRIX=1 bash tools/run_ci_local.sh`.
The canonical receipt binds the candidate tree. See [[mutation-recurring-six-runtime-gate]].

The first canonical attempt passed the doctrine registry and stopped in
`tools/test_reference_scope.py` at the Lua action parser. The historical
reader expected the classifier migration's exact postimage. The committed
comment repair `5fd53ce31` superseded that parser source. Focused replay
also exposed missing committed successors in the compiler, runtime and
diagnostic source chains. The audit verifies the recorded parent, file
preimage and successor digest before supplying the earlier source bytes.
Run `bash tools/run_python_project_data.sh tools/test_reference_scope.py`
to recheck scope controls. The isolated objective audit also required
current Dart parser, fixture and runtime source admissions. It verifies
committed source bytes and rejects perturbed or stale images before replay.
Run the recovery audit with `bash tools/run_python_project_data.sh docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.2.1-proof.py`.
The standalone objective-image test has a deferred repair under
`SUPPORTING-SOURCE-READING.2.18`.

Later in CI, the staged diagnostic carrier check rejected the Perl consumer
from marker repair `87c6c4619`. The check now admits that exact fixture and
implementation, plus the Julia host-identity and authored-job test changes.
The original hard-cap fixture, historical oracle and neutral contract stay
bound to their original inputs. Recheck with
`bash tools/run_python_project_data.sh tools/check_staged_diagnostic_adoption_sources.py`.

The selector-retirement checker also rejected the private Perl fixture
changed by `b45513033`. Its dependency-release checks leave both mocked
selector inputs intact. The scanner accepts the new digest at that exact
path and rejects edited or copied fixtures. Run
`bash tools/run_python_project_data.sh tools/check_public_aggregate_selector_surface.py`.

Phase0 still expected bootstrap parsing to reject a brace inside a comment.
Perl's delimiter repair `03a9d1456` rejects the next rule during DSL
validation because the action remains open. Phase0 checks that stage and
diagnostic. It also checks the current multiline-helper and staged-enrichment
plans, which grew after the corresponding repairs. The historical audit
reverses those exact three assertions before applying its existing checks.

The Perl signed-selector fixture also retained callable-statement offsets
after the origin repair. Its callable errors now check the authored selector
or active receiver through native and independently emitted execution.
For `write/callable/underflow`, `[34,36)` in `action:Top` covers `-4`.
The ordinary case reports `[5,7)` even though `-4` starts at 23 in the
action. `.58.6` owns that remaining source-location defect.

The receiver-copy probe was still intercepting an operand reparse. The
typed return path keeps the original AST, so the probe now injects the
operand when parsing the return statement. The source receiver holds
`"raw"` and the typed receiver holds `"v"`; the observed copy contains
`"v"` with the poisoned source strings absent from the emitted Perl.

The private Perl preflight also found two callback regressions. Statement
parsing passed a copy of the trimmed fragment, so the parser and value
lowerer saw different slots. Passing the original slot preserves their
shared updates and the source offset. The `set` lowering now scopes the
retained value AST around the existing assignment callback dispatch, which
keeps the selected callback's identity, argument aliases and errors.

The test added after `687828f29`, `guarded_write_diagnostics_survive_generated_execution`,
passes from a reconstructed source AST through the v2 plan and a fresh
crate containing five independently emitted modules. The test checks the
outer generated stage and code and the inner guard's attempt, binding and
exact span. The nested write rejects before `exit_now(9)` runs as a selector.
Run the producer from the repository root:

```bash
CARGO_BUILD_JOBS=1 bash tools/ram_guard.sh -- bash tools/run_cargo_local.sh test -j1 --locked --offline --manifest-path rust/Cargo.toml -p linkedspec-runtime --test map_leaves_mutation_contract guarded_write_diagnostics_survive_generated_execution -- --exact
```

The native peer check used `Top::` with `-> Done { ACTION }`, `Done:` with
`/[a-z]+/`, and input `xhello`. Generate `ACTION` as
`tree = [1]; updated = tree.map_leaves!() { BODY }; return([tree, updated])`.
Final `tree = 2`, `tree += 2` and `tree[0] = 2` all reject on Perl Get,
Dart, Julia, repository-local PUC Lua 5.4.8 and LuaJIT. Final `other = 2`
returns `[[2],[2]]` on each. Repeated scalar, helper and method specimens
use `if(false) { WRITE1 }; WRITE2` with `tree =`, `set(tree, n)` or
`tree.push_back(n)` and values 1 and 2. Add `; return(value)` to the two
call specimens. Dart, Julia and both Lua ABIs reject the executed call.
The method diagnostic highlights `tree.push_back(2)` in Dart,
`push_back(2)` in Julia and `tree` in both Lua ABIs at this checkpoint.

### Dart and Julia array-end targets

In .58.2.3 the guard uses the source span of the variable node for all
four array-end methods. The ordinary and receiver-reentry tests still
check that the guard runs before the first operand effect. For the
book's `push_back` example with LF, Dart reported `[68,85)` and now
reports `[68,72)`. Julia's initial test with CRLF reported `[73,85)`;
the corrected width alone reports `[68,72)` there. With LF both
backends agree on `[68,72)` and highlight the executed `tree`. Run
the focused tests with these repository-root commands:

```bash
(cd dart && bash ../tools/run_dart_project_data.sh test --reporter expanded test/map_leaves_mutation_contract_test.dart)
bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no -e 'using LinkedSpecJulia, JSON3, Test; const REPO_ROOT = pwd(); include("julia/test/map_leaves_mutation_contract_test.jl")'
```

.58.2.7 fixes the CRLF drift in braced action, blind and bare edges.
Changing only the line break moved the authored receiver to `[69,73)`
while both runtime spans stayed at `[68,72)`. A blank line with trailing
and leading spaces expected `[73,77)` but both returned `[69,73)`.
Dart's boundary scan joins lines using LF. It now slices the body from
the physical source at the selected braces. Julia compiles the body from
the collected wrapper, carrying the opening line's suffix through
collection. The full interior is retained between the first and last
non-whitespace characters. Both probes pass with these changes, and
the lexical tests exercise all three edge forms with nested CRLF code.

In .58.2.9 both frontends use the physical braced body for plain
lifecycle compilation. Put the same CRLF book body in
`Top::` followed by `I { ACTION }` and `/x/`. Both public wrapper probes
using `parseSpec`/`parse_spec`, compile and runtime parse on `x` reported
`[68,72)` with `source_span.provenance = authored` before the repair.
After JSON restoration both report `[69,73)` with CRLF and `[68,72)`
with LF. Explicit and shorthand initializer tests with two CRLF line
breaks, spaces and an identical skipped write now report `[75,79)`;
both had reported `[69,73)`.

.58.2.10 repairs attached conditional offsets. Before the repair,
`I.when(true)` around the book body reported `[81,85)` with either LF or
CRLF. Both frontends now keep the original slice from `when` to the last
branch. The typed parser recognizes dotted `otherwise` as a braced
fallback and retains its real body position. After JSON restoration the
book example reports `[81,85)` with LF and `[82,86)` with CRLF.
The initializer test with indentation moves `[81,85)` to `[84,88)`.
The dotted fallback edge moves `[106,110)` to `[110,114)`.

Dart's inline header reader previously inserted a space at the first
slash when a section started immediately after the colon without a mode.
`Top:: I.when(and(/(8,2), matches("}", /}/))) ...` exposed that one-column
drift while preserving the original conditional. The reader now uses
the physical suffix. Julia's route suite also checks the physical CRLF
that .58.2.7 restored after an opening brace, including reconstructed
specs.

.58.2.8 owns diagnostic source identities. The native Dart, Julia and
Lua guard originally returned `start`, `end`, `unit` and `provenance`
without the neutral fixture's `source_id`. Rust's typed
`ReceiverMutationError::payload` builds the same four-field span.

In .58.2.8.1 Dart uses the definition's typed body and origin throughout
codeblock creation, copies and invocation. A shared text-keyed cache
formerly gave the first explicit literal's write the later literal's
span, `[57,61)` instead of `[21,25)`. Identical callback text also displaced
locations when a block was returned by `Make` or `make()`. The origin now
uses the scoped `action:<rule>` or `function:<name>` of the definition.
Rules entered from a callable get their own action identity. Codeblock
copies keep an out-of-band reference to their own typed body and origin.
An explicitly authored body now uses Unicode-scalar coordinates across
non-BMP text. Attached and parenthesized argument bodies keep their
containing offset instead of restarting at zero. The public record
retains its eight fields.

Julia's focused probe exposed six failures. The same-rule first literal
reported `[57,61)`, and the copied `Make` and `make()` blocks reported
`[47,51)` and `[43,47)`. All three omitted `source_id`. .58.2.8.2 removes
the source-text body cache. Julia's runtime body record carries the compiled
body and the lexical definition's ID through ordinary copies, with the same
JSON fields. Native and restored execution report `action:Top` at `[21,25)`,
`action:Make` at `[22,26)`, and `function:make` at `[22,26)`. The ordinary
receiver tests also cover both contextual final-argument spellings.
Run the focused receiver and callable controls from the repository root:

```bash
bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no -e 'using LinkedSpecJulia, JSON3, Test; const REPO_ROOT = pwd(); include("julia/test/map_leaves_mutation_contract_test.jl"); include("julia/test/callable_codeblock_literal_contract_test.jl"); include("julia/test/variadic_user_function_contract_test.jl")'
```

Repository-local PUC Lua 5.4.8 and LuaJIT report the actual
`[21,25)` for the first literal and `[22,26)` for the cross-rule and
function examples. Before .58.2.8.3 both omitted the source identity.
Function binding also reparsed contextual argument copies at offset zero.
`tree = ["🪲"]; cb = stash(0) { tree = []; return(2) };` followed by the
guarded invocation reported `[2,6)` for the inner write. The parenthesized
spelling did too. Both production copy paths now retain provenance with the
typed value, using a weak identity association. The registry parses copies
from the original scalar offset. The two forms now report `action:Top`
and `[30,34)` on both ABIs, including after spec restoration. The runner
`bash tools/run_lua_project_data.sh` runs the map-leaves mutation and
callable-codeblock test files with `puc` or `luajit`. For PUC 5.4.8 select
the repo-local binary with `LINKEDSPEC_LUA_CMD` and its `pkgconfig`
directory with `PKG_CONFIG_PATH`.

.58.2.8.4 adds Rust `source_id` for missing, wrong-kind and guarded
receivers. Rule entries, functions and invoked codeblocks establish their
own diagnostic scope. The Rust runtime codeblock value carries its defining
ID through copies while its JSON and equality use the authored record.
The same-rule literal previously gave `[21,25)` without the ID. The rule
fixture also exposed `copy(call(Make))` falling into the aggregate-target
fallback and producing an empty array. Calling that result gave
`value_not_callable`. A single-argument `copy` now clones the codeblock
value. The native, restored and generated-plan fixtures cover the defining
action or function, including `copy(make())`, and exact Unicode-scalar spans.

Restored Dart execution through `executeGeneratedWithPlan` retains
`action:Make` and `[22,26)`. .58.2.8.5 reproduces lost receiver diagnostics
in fresh emitted Dart, Julia and Lua modules. The generated wrapper emits
`generated_execution_failed`, but the original detail is rendered as
exception text. All three now encode the runtime diagnostic as JSON in
the existing `detail` string for `map_leaves_mutation` failures. The
outer failure still identifies the generated spec. Direct and traced
emitted calls retain the inner `receiver_mutation_reentrant` code and
the span `[22,26)` in `action:Make`, where the callback returned by `Make`
was defined.

Perl Get loses the action origin in the same direct final-assignment
specimen. `LinkedSpec::ActionIR::AST::parse_action_block` reports the
`tree = 2` node at `[43,51)`. `LinkedSpec::call_spec_handler_subst` emits
`assert_receiver_writable` at `[21,25)` but labels the payload `action:Top`,
and public Get returns that span. Removing `updated = ` reduces the true
offset by 10 while the diagnostic stays at `[21,25)`. The preceding
`tree = [1]; ` accounts for the remaining 12. .58.2.2 owns the lowering
repair. The broader AST prerequisite .15 does not account for this case,
since the complete block AST already reports the correct coordinate.

In .58.2.2, the selected canonical event already carries the assignment
at `[12,53)`. MethodLowering used zero when parsing that statement, then
used zero again when parsing the extracted RHS. RewritePipeline now
scopes the original event for the actual lowering call. The statement
parser accepts its validated prefix and uses that offset. Value lowering
takes the existing typed RHS or dropped expression and retains child
spans. Half-open coordinates include all authored characters inside the
action braces, including the space after the opening brace.

`t/map_leaves_mutation_perl_contract.t` compares exact spans through
`call_spec_handler_subst` and Get for an assignment, a receiver expression
inside an assigned array, and a standalone expression with Unicode, CRLF
and identical skipped write text. Independently emitted Perl agrees on
the assignment. Run `bash tools/project_data_run.sh env PERL5LIB= prove
-Iperl t/map_leaves_mutation_perl_contract.t`. The three forms expose
seven wrong-span assertions on the preimage.

At `bb9d1cb3f`, return and `set` arguments lose their offsets in
separate lowering paths. With `tree = [1]; ` before either
`return(tree.map_leaves!() { tree = 2 })` or
`set(updated, tree.map_leaves!() { tree = 2 })`, Get reports start 21.
.58.2.4 parses the selected call at the event origin and retains each
typed argument through lowering. The `set` handoff keeps the positional
callback arguments and reuses the parsed value when normalization
retains its source. Exact Get and standalone emitted checks cover both,
including Unicode, CRLF and an identical skipped write.

The labeled `return` scanner required nonempty content in nested
parentheses. `return(Top, tree.map_leaves!() { tree = 2 })` fell into
RAW_PERL and failed handler compilation. `map_leaves!( )` already queued
and lowered. The scanner now admits an empty nested pair. The same
lowerer preserves its typed payload location and scoped `set` argument
locations. The adjacent return capture and trace checks also pass.

.58.2.5 preserves the source and types of deferred write spans, including
`push(Child, tree)`, with the exact native/emitted cases in
[[perl-dynamic-codeblock-receiver-guard-gap]].

The adjacent required-capture suite fails cases 751, 755 and 806 with
the `e010928b8` MethodLowering preimage and with the .58.2.2 candidate.
`_lower_scalar_assignment_operator_statement` concatenates even an empty
trailing comment, converting an opaque reference to text and fallback
`undef` to an empty string. .58.2.6 fixes both branches and retains
comment text on successful source strings. See
[[perl-method-assignment-required-capture]] for the focused replay.

Inserting `cb = {|| tree = []; return(2) };` after `tree = [1];` and using
`return(cb())` as `BODY` reproduces the Perl .19 guard bypass through Get.
Perl returns `[[2],[2]]` with no error. Dart, Julia, PUC Lua and LuaJIT
reject the outer assignment with `receiver_mutation_reentrant`. See
[[perl-dynamic-codeblock-receiver-guard-gap]] for the subsequent repair.

# September reproduction

Use input `xhello` and this complete source, replacing `BODY` with one table row:

```text
Top::
 I { tree = { "a" : "A" }; result = tree.map_leaves!() { BODY }; return([tree, result]) }
 /x/ -> Done
Done:
 /[a-z]+/
```

| Fixture | BODY | Rust primary CLI | Perl Get |
| --- | --- | --- | --- |
| assign_final | `tree = {}` | exit 0; `[{"a":{}},{"a":{}}]` | receiver_mutation_reentrant / assign |
| assign_nonfinal | `tree = {}; return(value)` | exit 1; generic invocation failure | receiver_mutation_reentrant / assign |
| nested_final | `tree["x"] = value` | exit 0; `[{"a":{"a":"A","x":"A"}},{"a":{"a":"A","x":"A"}}]` | receiver_mutation_reentrant / nested_write |
| nested_nonfinal | `tree["x"] = value; return(value)` | exit 1; generic invocation failure | receiver_mutation_reentrant / nested_write |
| assign_return | `return(tree = {})` | exit 1; generic invocation failure | receiver_mutation_reentrant / assign |
| unrelated_final | `other = {}` | exit 0; `[{"a":{}},{"a":{}}]` | same successful value; no last_error |

Rust successes have empty stderr; failures have empty stdout and only
`linkedspec: parser invocation failed` on stderr. That CLI message alone does not
identify an internal diagnostic code. All six Perl parsers are constructed;
build/call exception strings and warning arrays are empty. Its five rejected
calls return null and record a typed detail under `last_error`; the successful
control has no last_error. Existing failure trace output is captured separately.

## September mechanism and repair ownership

`rust/linkedspec-runtime/src/engine.rs`'s `eval_block_value` (7601) sends the last active statement to
`eval_block_final_expr` (7740). Its scalar-assignment and nested-write branches
evaluate/store directly instead of calling the guarded `eval_expr` entry (5544).
Nonfinal statements pass through `execute_block_statement_expr`'s guard (4263);
an explicit return evaluates its payload through `eval_expr`, so those controls
reject. The nested-write coordinator (4733) and `RuntimeContext::set_scalar`
in `rust/linkedspec-runtime/src/runtime.rs` (2038)
do not supply a replacement receiver guard. Supporting runtime source reading
is limited to that setter and neighboring scoped-binding implementation.

The bang coordinator still commits its rebuild after callback success, but an
unguarded final write can modify the active receiver during rebuilding and feed
that modified root into the callback result. The observed success values above
are the evidence; this is not a claim about every write form or failure sequence.

`SESSION-STARTUP-READING.58.1` owns the shared final-expression fix, exact typed
diagnostics, pre-evaluation segment/RHS rejection, state rollback/guard cleanup,
and legal unrelated/shadow controls. `.58.2` owns other callback routes and
native/reconstructed/generated/emitted carrier recurrence; `.58.3` owns public
teaching and canonical closeout. No runtime repair is claimed by this reading.

The existing native contract's authored assignment/nested-write cases at
`rust/linkedspec-runtime/tests/map_leaves_mutation_contract.rs` 540–546 include
a following `return(value)`. Passing those cases, or the neutral 167 base and
592 composition mutations, does not prove the missing final-expression route.

## Reproduction and retained evidence

All six fixtures and collectors are under
`.linkedspec-data/scratch/startup78-receiver-guard/`. Recreate each named
`.spec` from the template/table if that disposable directory is absent.
Build the current CLI with
`bash tools/run_cargo_local.sh build --manifest-path rust/Cargo.toml -p linkedspec-runtime --bin linkedspec-rust`,
then invoke it through the project environment, for example:

```bash
bash tools/project_data_run.sh rust/target/debug/linkedspec-rust --spec-file .linkedspec-data/scratch/startup78-receiver-guard/assign_final.spec --input xhello
```

The recorded CLI run used `--inline-spec` with the exact fixture text, not a
different source. Its binary is 34,992,496 bytes, SHA-256
`ad45555750489b78f7835457a09ecfa174d56b7ebf6242a4db5850570797c81a`,
from the preceding managed build; runtime source remains baseline-identical.
Perl uses `LinkedSpec::Get(\$source, runtime_ctx_ref => \%context)` then invokes
the parser with a reference to `xhello` and reads `$context{last_error}`.
The retained collector recursively projects blessed hash/array error details
before JSON encoding. Its first attempt failed to serialize that object; the
initial source/stdout/stderr are retained separately and provide no completed
six-case evidence.

Related: [[map-leaves-mutation-rust-runtime]],
[[rust-callable-codeblock-dynamic-invocation]], and
[[write-map-leaves-neutral-composition]].

## Direct native diagnostic confirmation

A fresh small Rust harness loads the same six source files through
`load_and_compile_spec` and calls `execute_value_with_diagnostics`.
It exits 0 with empty stderr. Three successful values exactly match the CLI;
the three failures have `runtime_execution` / rule `Top` envelopes with
`receiver_mutation_reentrant`, binding `tree`, and the expected assign or
nested_write attempt. Their authored Unicode-scalar spans are [52,56) for
nonfinal writes and [59,63) for the explicit-return control. The outer diagnostic
detail equals the serialized error message. Independent assertions check every
case and these fields; they do not infer generated-carrier or other-backend results.

Exact native source:

```rust
use linkedspec_runtime::engine::ExecutionOptions;
use linkedspec_runtime::spec_loader::{SpecLoadOptions, SpecRequest, load_and_compile_spec};
fn main() {
    let root = std::env::current_dir().expect("repository cwd");
    let options = SpecLoadOptions::new(&root);
    for name in ["assign_final", "assign_nonfinal", "nested_final", "nested_nonfinal", "assign_return", "unrelated_final"] {
        let path = format!(".linkedspec-data/scratch/startup78-receiver-guard/{name}.spec");
        let loaded = load_and_compile_spec(&SpecRequest::path(path), &options).expect("valid fixture");
        match loaded.into_engine().execute_value_with_diagnostics("xhello", &ExecutionOptions::new()) {
            Ok(value) => println!("{name} OK {value}"),
            Err(error) => println!("{name} ERROR {}", error.to_json().expect("serializable diagnostic")),
        }
    }
}
```

After recreating the fixtures and saving that source as `probe.rs`, build the
current stable library with
`bash tools/run_cargo_local.sh build --manifest-path rust/Cargo.toml -p linkedspec-runtime --lib`
and compile/run the probe:

```bash
bash tools/project_data_run.sh rustc --edition=2024 --crate-name startup78_receiver_guard_probe .linkedspec-data/scratch/startup78-receiver-guard/probe.rs -L dependency=rust/target/debug/deps --extern linkedspec_runtime=rust/target/debug/liblinkedspec_runtime.rlib -o .linkedspec-data/scratch/startup78-receiver-guard/probe &&
bash tools/project_data_run.sh .linkedspec-data/scratch/startup78-receiver-guard/probe
```

The recorded compilation instead reused the verified prior managed archive
`rust/target/debug/deps/liblinkedspec_runtime-3d20e574f9bdf113.rlib`,
51,910,968 bytes, SHA-256
`7cbddb91b8c3043adaf709ae4344f94cf0b17f80e25569456445285648f8c972`.
Its source was unchanged. Retained evidence under the same scratch directory:

| File | Bytes | SHA-256 |
| --- | --- | --- |
| rust-cli.jsonl | 629 | 4a407217c9cccc6c2fb6988dd6f918be2d3c3dab1d11136c98c457dad1b0389c |
| perl-results.jsonl | 3981 | f3a60fddbc9089d3eb389a7167c139ab3bfb9956da479f7f41c6e62debbf24eb |
| perl_probe.pl | 1446 | b673a5df79bd9ce1554a4144acc341db275dd229d951f5db75f1af5f86653af6 |
| probe.rs | 873 | 138d060271116c04229ceebf79592a56d490f1e43d3f8e115944912cf46e632c |
| probe | 34838536 | 4e675cb5d0894bf094f618346eb7c55c25e1618b867e06539f5458676d6cbdf9 |
| stdout.log | 3371 | c160222cc4f7c4160c285845cce01f2a25a4830477629032a487a8ca7e895bac |

Native `stderr.log` and corrected Perl `perl-stderr.log` are empty. Raw runtime
diagnostics retain their resolved source-path attribution; the fixtures, commands
and tracked references derive all project paths from the current repository root.
