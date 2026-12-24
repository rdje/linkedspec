---
id: regex-substitution-callback-and-flag-discrepancies
title: "Statement regex substitution diverges by Perl lowering context and bypasses Rust receiver protection"
answers:
  - "does regex_subst work inside a map_leaves callback"
  - "does substr regex substitution guard an active receiver"
  - "why does Perl ignore callback regex substitution"
  - "do quoted regex substitution flags work on Perl and Rust"
  - "where are callback substitution and flag-form repairs tracked"
  - "does an unsupported helper descriptor stop Perl execution"
  - "which backends ignore unsupported substitution flags or a trailing x flag"
date: 2026-09-07
status: Scoped substitution and guards verified under SESSION-STARTUP-READING.59.4. Rust and Dart flag repairs pass focused checks under .59.5 and historical replay under .59.6.
tags: [rust, perl, dart, julia, lua, actionir, regex, substitution, callbacks, receiver-mutation, diagnostics]
evidence: "SESSION-STARTUP-READING.3.3.20 at 14a66b821d3ebb64eb91781ebd44e0b80e1f2030 reads engine.rs 7879-9278 and records ten paired primary Rust/Perl Get controls, ten lowering/generated-source captures, and six exact callback descriptor controls. Ordinary bare-g substitutions agree. Quoted flags and callback contexts diverge; Rust accepts four active-receiver substitutions, while Perl emits unsupported-helper markers for those calls and for two unrelated scalar controls. Independent assertions pass after matching the actual Perl error type/stage fields."
reverify:
  - "bash tools/project_data_run.sh prove -Iperl t/regex_substitution_statement.t t/actionir_method_regex_undef_required_capture.t t/multiline_helper_pattern_validation.t t/map_leaves_mutation_perl_contract.t"
  - "bash tools/ram_guard.sh -- bash tools/run_cargo_local.sh test -j1 --locked --offline --manifest-path rust/Cargo.toml -p linkedspec-runtime --lib --test map_leaves_mutation_contract --test scalar_string_results --no-fail-fast -- regex_substitution named_target_regex_mutation_keeps_its_dedicated_overload named_target_substitution_rejects_unsupported_flags receiver_mutation_final_write_guard_precedes_operand_effects receiver_write_spans_follow_the_executed_mutating_call --test-threads=1"
  - "cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 test/scalar_string_results_test.dart test/map_leaves_mutation_contract_test.dart test/recognition_transaction_contract_test.dart"
  - "bash tools/run_julia_project_data.sh --project=julia --startup-file=no -e 'using LinkedSpecJulia, JSON3, Test; const REPO_ROOT = pwd(); include(\"julia/test/scalar_string_results_test.jl\"); include(\"julia/test/substring_optional_arguments_test.jl\"); include(\"julia/test/map_leaves_mutation_contract_test.jl\")'"
---

# Perl repair in SESSION-STARTUP-READING.59.1

The authored regression `t/regex_substitution_statement.t` replays the ordinary
and callback forms on `LinkedSpec::Get`, `return_descriptor`,
`call_spec_handler_subst` and independently loaded `emit_generated_source`.
The September callback and quoted-flag discrepancies persisted at activation.
The repair also observed that Perl emitted its host program name for `$0`.
The new match-reference control distinguishes the actual match from the
host value, and the flag negative uses a literal replacement to distinguish
accepted regex modifiers from host-only modifiers.

`MethodExpr` shares the literal call pattern between the ordinary statement
scanner and callback lowering. `MethodLowering` uses the same emitter for both,
validates authored flags, preserves literal patterns and replacement references,
and consults `BindingRuntime::assert_receiver_writable` with the target AST
span and scalar slot. Guarded callbacks report typed errors in both native and
emitted parsers. Malformed statement forms use the existing unresolved helper
diagnostic and leave their operands unevaluated. The private dependency capture
path retains its input copies and callback order.

The per-leaf commit gate required a shorter task record because the task
collection was already close to its byte ceiling at `2a93a296c`. The original
acceptance remains at that revision in `docs/tasks/SESSION-STARTUP-READING.50-99.md`
under `.59.1`. The general task capacity remains with the existing containment
owner `TYPE-REFERENCE-BOOK.1.2.20`.

The focused checks use the `reverify` command above, plus
`t/actionir_method_regex_undef_required_capture_cold.t` and
`t/actionir_contract_dependency_capture.t` in the same prove invocation.
The installed Perl compiled the named BNF, ebnf, lib_reader, simenv, tablegrep
and vhdl specifications and resolved each descriptor. The two book examples
run through `LinkedSpec::Get` and the book renders with
`bash tools/run_mdbook_local.sh`.

# Rust repair in SESSION-STARTUP-READING.59.2

The current CLI still returned two roots with empty-string leaves when an
ordinary `regex_subst(tree, /A/, "X", "g")` call or scoped
`substr(Top, tree, /A/, "X", g)` ran inside `tree.map_leaves!()`. The new
native guard tests observed successful returns where a receiver error was
required. The local parameter and pure slicing control already succeeded.

The core expression owner now shares the existing substitution target
selection with the interpreter. It keeps the scoped target preference and
requires the four operand slots of the mutating overload. The parser
records the full authored call span. The interpreter issues its existing
receiver check before evaluating arguments and uses the same overload
selection when applying the substitution.

The private engine regression checks that unrelated effects completed before
the rejected call survive, all three substitution operands are skipped, the
receiver is unchanged, and the next traversal and continuation succeed. The
native contract checks ordinary and scoped calls, final and nonfinal placement,
Unicode call offsets, an unrelated scalar, a local parameter with the active
receiver's spelling, and pure `substr` slicing.

# Dart repair in SESSION-STARTUP-READING.59.3.1

With `text = "AA"`, Dart's CLI returned `"AA"` after
`regex_subst(Top, text, /A/, "X", "g")`. A callback using
`substr(Top, tree, /A/, "X", "g")` could also continue against its active
receiver. Both paths treated `Top` as the scalar target. The shared
`actionRegexSubstitutionTarget` selector now serves recognition-effect
classification and execution. Runtime checks the resolved binding before any
substitution operand runs. The authored tests exercise both spellings in ordinary
and unrelated callback writes through native, restored and generated plans.
They also check pure slicing and the full Unicode call span on rejected final
and nonfinal callback writes, with no operand diagnostics emitted.

# Julia repair in SESSION-STARTUP-READING.59.3.2

The primary Julia CLI rejected `regex_subst(Top, text, /A/, "X", "g")`
and returned the receiver unchanged after a callback attempted
`substr(Top, tree, /A/, "X", g)`. The interpreter selected the initial
rule name as the target and read the wrong operands. It now resolves the
scalar name and operand offset together. It checks the active receiver against
that binding before evaluating the pattern, flags or replacement.

A flagged call at the end of a value block uses statement semantics. A pure
character slice can still supply the final value. Focused native, generated
and emitted checks cover scoped values. Native callback checks verify guard
behavior, authored call spans and skipped operand effects.

# Lua repair in SESSION-STARTUP-READING.59.3.3

The PUC Lua and LuaJIT commands rejected the scoped scalar call and returned
after an attempted write to the active receiver. The statement interpreter now
selects the second binding for the scoped form and applies the receiver guard
before evaluating the pattern, flags or replacement. The final callback
position uses that same statement path for flagged substitutions.

Both ABIs pass the primary CLI example and reject the scoped receiver write.
Their native, generated and emitted checks verify scoped values and pure
slices. The receiver suite checks both spellings in final and nonfinal positions
with authored Unicode spans and zero operand diagnostics.
Run `lua/test/scalar_string_results_test.lua`,
`lua/test/substring_optional_arguments_test.lua` and
`lua/test/map_leaves_mutation_contract_test.lua` through
`tools/run_lua_project_data.sh` on each ABI.

# Rust and Dart flag repair in SESSION-STARTUP-READING.59.5

Both statement spellings now reject unsupported trailing flags before writing
the scalar. Dart applies extended spacing for a trailing `x` and reuses the
already-normalized pattern when a slash literal itself carries `x`. The
escaped-space control with both flag positions distinguishes one normalization
from repeating it. Native, restored and generated-plan calls own the exact
result and diagnostic checks in both affected backends. `.59.6` binds the
reviewed sources from `0cce7be20` in the historical verifier. Dart records
the exact parent `31210d958` and successor. Rust's product reader accepts
the exact new engine and retains the existing predecessor. Historical recovery
replays the earlier inputs with stale and altered input controls.

# Follow-up flag discrepancies from December 23

The ordinary, detached callback, and scoped examples return the same values
through the Perl, Rust, Dart, Julia, PUC Lua 5.4.8 and LuaJIT CLIs. An active
receiver write exits with parser failure in each CLI. Existing native and
emitted regressions inspect the typed cause and span behind that failure.
All six invocations expand `$0` and `$1` in the control `regex_subst(text,
/(a)/, "$0/$1", "ig")`, returning `"A/Aa/a"` from `text = "Aa"`.

Run the primary Rust and Dart commands with `--input x` and the inline spec
`Top:: I { text = "AA"; regex_subst(text, /A/, "X", e); return(text) } /x/`.
Both return `"XA"` with exit 0. Rust's `regex_subst_pattern_with_flags` selects
recognized letters and the dispatcher applies the replacement even when an
unknown letter remains. Dart's `_compileRegex` reads recognized booleans and
the mutation statement records a successful write. The same source leaves
`"AA"` unchanged on Perl, whose descriptor marks the helper unresolved, and
fails on Julia, PUC Lua and LuaJIT.

Replacing `/A/` with `/A A/` and `e` with `"x"` returns `"X"` on Rust and `"AA"`
on Dart. Switching the Dart call to `/A A/x` with trailing `""` returns `"X"`.
Dart's `_regexLiteralPattern` normalizes extended spacing for slash flags.
The substitution passes the trailing flags separately to `_compileRegex`,
which handles `i`, `m`, and `s` without extended-spacing normalization.
`SESSION-STARTUP-READING.59.5` owns the repairs for these observations.

# September intake

# Exact substitution boundaries

The current book's helper catalog describes a named scalar mutation, a scalar flags
argument, and bare-token examples such as `g`/`go`. Pure character slicing has a
different signature. The existing neutral receiver contract rejects helper-mediated
writes through the active binding identity. These two authorities motivate the
controls; Perl's observed callback result is not treated as the intended semantics.

Every fixture uses this exact scaffold and input `xhello`:

```text
Top::
 I { BODY }
 /x/ -> Done
Done:
 /[a-z]+/
```

For each helper `H` in `regex_subst` and `substr`:

- Ordinary body: `text = "A"; H(text, /A/, "X", FLAGS); return(text)`.
- Receiver body: `tree = { "a" : "A" }; result = tree.map_leaves!() { H(tree, /A/, "X", FLAGS); return(tree) }; return([tree, result])`.
- Unrelated body: `text = "A"; tree = { "a" : "A" }; result = tree.map_leaves!() { H(text, /A/, "X", g); return(text) }; return([text, tree, result])`.

Ordinary/receiver bodies each run with `FLAGS` equal to `"g"` and `g`. The unrelated
body runs only with bare `g`, giving ten paired cases.

| Case name | Rust JSON value | Perl result / error |
| --- | --- | --- |
| regex_scalar | `"X"` | null; undefined host subroutine |
| substr_scalar | `"X"` | `"A"`; no error |
| regex_scalar_bare | `"X"` | `"X"`; no error |
| substr_scalar_bare | `"X"` | `"X"`; no error |
| regex_receiver | `[{"a":""},{"a":""}]` | `[{"a":{"a":"A"}},{"a":{"a":"A"}}]` |
| substr_receiver | `[{"a":""},{"a":""}]` | `[{"a":{"a":"A"}},{"a":{"a":"A"}}]` |
| regex_receiver_bare | `[{"a":""},{"a":""}]` | `[{"a":{"a":"A"}},{"a":{"a":"A"}}]` |
| substr_receiver_bare | `[{"a":""},{"a":""}]` | `[{"a":{"a":"A"}},{"a":{"a":"A"}}]` |
| regex_unrelated | `["X",{"a":"X"},{"a":"X"}]` | `["A",{"a":"A"},{"a":"A"}]` |
| substr_unrelated | `["X",{"a":"X"},{"a":"X"}]` | `["A",{"a":"A"},{"a":"A"}]` |

All Rust processes exit 0 with empty stderr. All Perl parsers are created, build/call
exception strings are empty, and captured warnings are empty. Only `regex_scalar`
has `last_error`: `type=runtime_handler`, `stage=rule_handler_eval`,
`owner_stage=runtime_handler:rule_handler_eval`. Its exact detail is
`Undefined subroutine &LinkedSpec::SpecEntry::regex_subst called at LinkedSpec::generated_handler:Top:_default line 22.\n`.
The collector's plain projection serializes parser-created truth as `"1"`, not a
native JSON boolean. The initial four-case Perl stdout contains 367 trace bytes
despite trace level NONE; its stderr and later bare/unrelated execution logs are
empty. Successful callback cases have null `last_error`.

# Mechanisms shown by LinkedSpec tools

The probes use `call_spec_handler_subst`, `Get(..., dump_parser_source=>1,
parser_source_ref=>...)`, and a separate `Get(..., return_descriptor=>1)` call.

- Ordinary bare flags produce `$text =~ s{A}{X}g` for both names.
  `Contracts.pm:2142–2149` matches bare-word flags; quoted flags do not enter it.
- Ordinary quoted `regex_subst` remains a host call in the generated handler and
  fails at execution. Ordinary quoted `substr` becomes an unsupported-helper
  sentinel yielding undef, leaving the scalar untouched.
- All six callback variants emit
  `LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER:regex_subst` or `:substr` followed by
  the callback's return payload. Their descriptors each report
  `unresolved_helper_count=1` and `language_agnostic_action_ir_ready=0`.
  `MethodLowering.pm:687–742` routes assignments, array pipelines and set/set_key/push
  statements, then falls back to value lowering; it has no substitution statement
  route. The ordinary substitution emitter lives at `8003–8030`. The sentinel's
  undef result is its existing diagnostics behavior, not a receiver rejection.
  See [[perl-actionir-ast-covered-call-diagnostics]].
- Rust `engine.rs:5314–5362` omits these names from `receiver_write_attempt`.
  The helper at `8360–8381` resolves a raw target, reads its private scalar slot,
  substitutes, and invokes unguarded `set_scalar`. Four receiver cases therefore
  continue with an empty scalar value and rebuild leaves from it. This is a
  different omission from final assignment dispatch in
  [[rust-final-value-assignment-receiver-guard-gap]].

These are primary Rust and live Perl observations. Generated source was captured
and inspected, not loaded/executed independently. No fresh direct native diagnostic,
other-backend, operand-effect, rollback, or generated-carrier result is inferred.

# Evidence and repair

All ten specs, Perl collectors, lowerings, descriptors, generated text and raw logs
are retained under `.linkedspec-data/scratch/startup79-substitution-guard/`.
Primary invocation is `rust/target/debug/linkedspec-rust --inline-spec <exact spec>
--input xhello` under `tools/project_data_run.sh`. Perl uses `LinkedSpec::Get` with
`runtime_ctx_ref` and a mutable input reference. Reconstruct fixtures from the
scaffold above if scratch is later retired. The reverify field checks the neutral
invariant and retrieves source owners; it does not rerun these ten pairs.

The existing Rust executable is 34,992,496 bytes, SHA-256
`ad45555750489b78f7835457a09ecfa174d56b7ebf6242a4db5850570797c81a`.
No compiler was launched for this checkpoint.

| Retained artifact | Bytes | SHA-256 |
| --- | ---: | --- |
| rust-cli.jsonl | 334 | c263d811d06c4c9333399e12311080d798a9f915847daf4cf54473d719da7822 |
| rust-cli-bare.jsonl | 354 | a0392990c081d60c4153c9b71b5edff9131d8f92c560429d6f08b9f2103c4253 |
| rust-cli-unrelated.jsonl | 209 | bf0c2d078e25cfdcb207bf543dbe25325b361733d3f37d905104b041545aa32c |
| perl-results.jsonl | 996 | 04e02817ebf88f824aed3881c325c3da5314977ff872ad5f5eb939980c8db53d |
| perl-bare-results.jsonl | 578 | e9fcef3541e22b5be86003ef1de38bf8e957e7db6b914007149ecd9aa16fd433 |
| perl-unrelated-results.jsonl | 297 | 3c251763d5a136da04cac7e0096e0f64c6719ab6533ce87e94721797fbe6d89d |
| artifact-manifest.json | 12347 | 73014aadabf548dfcd9c676fd504acfc60b9cb170feb1c5b2408fe528f7c42a5 |

`SESSION-STARTUP-READING.59.1` owns Perl flags and callback statement routing;
`.59.2` owns Rust target protection with `.58.1`; `.59.3` owns permanent carrier and
remaining-backend proof; `.59.4` owns public examples and canonical closeout.
All repairs follow startup prerequisites. Four focused neutral checks (typed
source, gap, diagnostic output, uniform binding) pass; they do not cover these
substitution contexts or close the defects.
