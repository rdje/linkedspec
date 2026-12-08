---
id: dart-semantic-runtime-observation-authority-map
title: Dart runtime semantics use typed post-match and successful-result capture seams
answers:
  - "does Dart already have a semantic runtime observation sink"
  - "where must Dart capture regex slot semantic events"
  - "where must Dart capture final semantic result events"
  - "should Dart semantic observations reuse trace output"
  - "should Dart semantic observations reuse diagnostic output"
  - "what happens when no Dart semantic observation sink is installed"
  - "how must Dart semantic observer callback failures propagate"
  - "why do Dart generated wrappers need semantic observer failure passthrough"
  - "which Dart execution routes reuse the runtime observation seams"
  - "how does Dart derive an observed semantic index"
  - "how does Dart infer compatible observed return and selected-slot shapes"
  - "how does Dart validate observations from direct action edges"
  - "how does Dart observe structural slots and incomplete ordered groups"
  - "does Dart preserve a positive child entry selector in repeated choice"
  - "can Dart semantic query execute the parser"
  - "what is the Dart semantic runtime observation implementation split"
date: 2026-07-27
status: composition closed; action-mediated identity repaired with focused proof; canonical parent closeout deferred
tags: [dart, semantic-introspection, runtime, observation, trace, diagnostics, generated-source]
evidence: dart/lib/src/runtime/semantic_observation.dart; dart/lib/src/runtime/interpreter.dart; dart/lib/src/semantic/semantic_runtime_projection.dart; dart/lib/src/source_emitter.dart; dart/lib/src/io/spec_loader.dart; dart/test/semantic_index_runtime_observation_test.dart; dart/test/semantic_index_runtime_projection_test.dart; dart/test/semantic_index_runtime_observation_routes_test.dart; capability_conformance/semantic_introspection_model.json; docs/tasks/FUTURE-PARITY-BACKLOG.md leaves .10.5.5.0-.4
last_verified: 2026-11-23
reverify:
  - "rg -n 'RuntimeDiagnosticOutputSink|_recordRegexSlotSelected|RuntimeParseResult|executeGeneratedWithPlan|semanticObservationSink' dart/lib/src/runtime/interpreter.dart"
  - "rg -n '_Generated(DiagnosticOutput|SemanticObservation)SinkFailure|executeGeneratedParserV2|executeGeneratedParserWithTraceV2|semanticObservationSink|Object\\? execute\\(' dart/lib/src/source_emitter.dart"
  - "sed -n '134,150p' dart/lib/src/io/spec_loader.dart"
  - "sed -n '143,178p' capability_conformance/semantic_introspection_model.json"
  - "sed -n '236,248p' capability_conformance/semantic_introspection_contract.json"
  - "cd dart && bash ../tools/run_dart_project_data.sh test test/semantic_index_runtime_observation_test.dart test/semantic_index_runtime_projection_test.dart test/semantic_index_runtime_observation_routes_test.dart test/semantic_index_query_kernel_test.dart"
  - "sed -n '1,140p' rust/linkedspec-runtime/src/semantic_observation.rs"
---

# Dart semantic runtime observation authority map

## Current fact

Dart had no semantic runtime-observation sink at the `.10.5.5.0` audit boundary. `.10.5.5.1` now exports the exact
typed v1 event/sink API and threads it through the direct engine topology; `.10.5.5.3` propagates that same optional
sink through public generated helpers and fresh emitted libraries, direct and traced. Trace and diagnostic output
remain separate optional runtime products; neither is a normalized semantic event authority.

The exact regex-slot seam is the audited selection call site, now named `_recordRegexSlotSelected(...)`, in
`dart/lib/src/runtime/interpreter.dart`, not the trace text it emits. Each call happens only after a regex match
exists and any ordered structural identity check succeeds, and before `_acceptRegexMatch(...)` applies match
effects. The seam has the executing `CompiledRule`, every selected `CompiledRegexSlotIdentity` target/index, and
the post-match Unicode-scalar cursor through the execution context.

The exact final-result seam is the successful public `_parse(...)` wrapper immediately after it constructs
`RuntimeParseResult`. It has the resolved entry label, final Unicode-scalar cursor, exact input, and successful
result. Failed entry execution must not emit a final `rule_result` event.

## Required native boundary

The public API exposes immutable typed `regex_slot_selected` and `rule_result` events under
`linkedspec-semantic-execution-observation-v1`, delivered synchronously to an optional invocation-local callback.
It is distinct from `LinkedSpecTraceEmitter` and `RuntimeDiagnosticOutputSink`. Explicit null guards precede event
construction and final input hashing. A caller callback failure escapes as the exact original object with its
original stack after any active trace scope is closed.

Direct `parse`/`execute`, their traced convenience forms, `LoadedCompiledSpec.createEngine()`, reconstructed
`CompiledSpec`, the validated generated-plan engine entry, public generated helpers, and emitted library direct/
traced functions now reuse the same `_parse` and rule-execution seams. The source-emitter's broad execution catch
would otherwise translate a callback failure into `GeneratedSourceException`, so `_GeneratedSemanticObservationSinkFailure`
contains only that caller failure and the public helper restores its exact object and stack before generic
translation. The adapter returns `null` when no sink exists, and generated-source v2/format 2 does not change.

## Required immutable derivation boundary

Captured host values are evidence, not semantic records by themselves. `SemanticIndex.withExecutionObservation`
now accepts caller-retained typed events, validates the versioned contract and complete topology, and maps them
through the base index's rule, regex-slot, and compiled action-edge evidence. It derives value shapes
from static records, never from the host result object. Exactly one successful final event must occur last. The
derived index adds one canonical execution record, ordered event records, and `observed_as` relations to a new
snapshot with `has_execution = true`; the base index stays static and immutable. Negative Dart positions/indices,
empty/malformed/foreign/reordered/duplicate-final sequences, failed/already-observed bases, and a selector that does
not own the chosen slot all return the portable invalid-observation error.

Semantic query remains projection-only. It can read the derived snapshot but cannot execute a parser, enable
trace, install a sink, hash a new input, or mutate either index.

## December 8 structural slot observations

At `570c0af61`, `Top::AND` with `/a/`, `/b/`, and `E` returns `"done"`
on `ab` and emits both slot events. The observed index rejects them and
reports a string shape for the complete miss on `z`. A repeated `AND{1}`
whose first matcher covers two action targets emits two events on a
partial miss before `/b/`. Those two events formerly appeared sufficient.

The engine and static projection share the required AND matcher plan.
The projector retains eligible local slots and counts the events emitted by
all required steps. Action-free choice reports local slots. A positive entry
index can also reach a structural slot in a single-match choice with actions.
Structural events cite exact source with an unknown action shape. Incomplete
required groups and repetitions keep the final shape unknown. The tests
`Dart structural observations follow native matcher steps` exercise these paths.

## December 8 repeated child entry difference

With `Top::|` containing `-> Child[1] { return(call(Child)) }` and a Child containing
`/a/`, `/b/`, `-> Child[0] { return("edge") }`, and `E { return("exit") }`,
input `bb` gives `"exit"` for `Child:|` and emits both `Top:Child[1]`
and `Child:Child[1]`. Changing only the child header to `Child:OR` yields
null and emits only `Top:Child[1]`. A bare `-> Child[1]` in the same
repeated case also returns null. `_executeActionEdgeChild` forwards the
resolved selector. `_executeRegexRule` passes it through to `_executeRegexOnce`
in the single-match path. The repeated path omits it, so `_matchChoice`
tries only `/a/`, the outgoing action matcher. `JULIA-STARTUP-READING.2.16.11`
owns parity and the corresponding observation eligibility update after
the lifecycle authority work. The current repeated-route guard rejects
a caller-supplied Child slot event that its native path cannot emit.

## December 8 direct action slot observations

At `efa9856bb`, anchored and edge-only `-> Child { return(7) }` both
emit `Child[0]` on input `x`. Derivation rejects the genuine event when
it checks only public `selects_regex` relations. If a separate indexed edge
shares `Child[0]`, the old projection gives that edge sole authority over
the observed shape. The static projection now maps each compiled action
edge to its exact published slot, including direct edges. The runtime
projection uses the selecting owner and slot to compare compatible action
shapes. Static direct edges retain their rule dispatch. `Dart direct
observations follow compiled target slots` covers captured events and rejects
forged sibling slots, other targets, and other selecting rules.

## December 8 result and slot shapes

At `de7ce0bdd`, the native graph on `a` returns `"first"`, but the observed
execution and final event copy the string-array default of `E`. Early I/LE
and blind returns and missing required matches expose the same mismatch.
Shared target slots copy the first edge, losing disagreements.

`JULIA-STARTUP-READING.2.16.8.5.2` compares the complete compatible edge
shapes, lifecycle returns, and the static default. Insufficient entry slot
evidence gives an unknown final shape. A nonrepeating choice can still run
its `E` with no selected slot. `observed Dart shapes reflect compatible
returns and matches` exercises fourteen native results and both final records.

## Dependency order

- `.10.5.5.1`: complete public typed events/sink and direct, loaded, reconstructed, traced-convenience, and
  generated-plan engine capture.
- `.10.5.5.2`: complete validated immutable derivation and exact twentieth response digest.
- `.10.5.5.3`: complete generated/emitted direct/traced propagation, non-interference, exit omission, and callback identity.
- `.10.5.5.4`: complete composition/signoff and parent closure without Dart admission promotion.
- `.10.5.6`: complete exact composed admission; its 12-role consumer promotes only Dart to rollout 4/9 and native
  admission 3/6.

## Exact neutral anchor

The governed input is the three UTF-8 bytes `61 62 0a` (`ab\n`). Its identity is
`input:sha256:a63d8014dba891345b30174df2b2a57efbb65b4f9f09b98f245d1b3192277ece`. The expected events select
`Top[0]` at scalar position 1, select `Top[1]` at position 2, then complete `Top` at position 2. Query case
`runtime_events` must retain response digest
`36897041c6f71b95b577ce7b38f42d3649c6adffc6c37c069944a90f6eb65887`.

## 2026-09-09 — action-mediated child failure qualification

`DART-STARTUP-READING.1.16` confirms a gap in the original-object/original-stack claim.
Six public native controls show direct slot/final-result and blind-child slot failures
preserve both identities, while an explicit call(Child) in lifecycle I wraps the same
selected-slot callback failure as RuntimeInterpreterException. A final Top-result failure
after that call still preserves identity, and the nonthrowing observer returns ok.

_executeActionBlock has a diagnostic-output wrapper passthrough but lacks the semantic
counterpart. Its broad catch translates the private wrapper before _parse can restore the
original callback error/stack. [[dart-semantic-observer-action-failure-wrapping]] owns exact
source, events, diagnostics and reproduction under gated Dart .2.8. The selected 100 tests
include existing emitted semantic consumers, but the new gap is proved only through public
native execution; broad route-admission claims must retain this composition qualification.

## 2026-09-10 — observation record reading complete

`DART-STARTUP-READING.1.24` reads semantic_observation.dart 1-113 through EOF.
The two event kinds are regex_slot_selected and rule_result. Records hold
immutable fields and produce detached JSON; result identity hashes UTF-8 input
with an input:sha256 prefix. Slot records leave input/status absent; successful
result records carry both. The optional sink executes synchronously. Immutable
derivation validates retained observations separately; record construction alone
does not establish that contract. The selected 58 tests pass; the earlier
action-wrapper failure remains .2.8, with no new observer defect or repair.

## 2026-09-10 — immutable runtime projection reading complete

`DART-STARTUP-READING.1.32` reads semantic_runtime_projection.dart 1-293 through
EOF. Derivation rejects failed/already-observed bases, malformed event fields,
invalid contract/input identity, missing/duplicate/nonfinal successful results,
foreign entry rules and selector/slot pairs absent from static topology. It
copies static records/relations, appends execution/events/observed_as evidence,
canonicalizes it and returns a new snapshot while preserving the base.

Value shapes come from static entry-rule and selected-edge facts, never from a
host result object. Caller-retained events are evidence supplied to derivation;
query does not execute or independently establish an execution history.
The 21 selected query/runtime/static/observation tests include the exact
twentieth response digest and existing invalid-event/base-isolation controls;
neutral 6/20/128 also passes. Earlier action-wrapper identity failure remains
Dart .2.8, and no fresh emitted-route or MCP reproduction is claimed.

## September 11 generated/emitted consumer prefix

Dart .1.47 reads semantic_index_runtime_observation_routes_test.dart 1-240. The complete generated-helper
test compares direct/traced results, diagnostics, trace bytes, exact events and
the twentieth digest; callback controls compare original error/stack identity,
and exit_now omits the final result event. The next test starts a fresh emitted
package and its child source, ending mid trace configuration at 240. Its remaining
child program and parent process checks receive reading credit only in .1.48.
The full existing test runs successfully within the 30-test selection, including
standalone emitted direct/traced observation. This does not close the separate
native action-mediated callback-wrapping defect .2.8 or prove an MCP route.

## September 11 observer consumer completion

Dart .1.48 completes semantic_index_runtime_observation_routes_test.dart through
462, runtime observation through 284 and runtime projection through 281. The
emitted harness requires successful offline pub get, fatal analysis and child
execution, then checks result/trace/diagnostic equivalence, exact events and
twentieth digest, callback error/stack identity, exit omission and scratch cleanup.
Native direct/loaded/reconstructed/generated/traced entries and Unicode cursor
positions retain the same typed sink. Derived indexes reject malformed sequences
and non-owning selector/slot pairs, detach input/output and preserve the base.
All 24 selected tests pass, including standalone emitted observation and the
existing admission consumer. These controlled routes do not close .2.8's
separate action-mediated wrapper failure or establish an MCP execution surface.


## November23 — focused action-mediated identity repair

`DART-STARTUP-READING.2.8.1` repairs the qualified September9 gap with one
semantic-failure passthrough arm in `_executeActionBlock`. Eleven authored
sources cover lifecycle/actions, nested calls, attached controls, bound/contextual
callbacks and legal function arguments. Native/reconstructed/generated-plan
execution exposes54 identity REDs; public generated helpers and fresh emitted
modules each expose54 named REDs in154-row direct/traced reports. The repair
passes202 focused tests including exact original object/stack, event order,
trace balance, later invocation reuse, diagnostics, recognition and pure-function
restrictions. Exact sources, scope and replay live in
[[dart-semantic-observer-action-failure-wrapping]].

Slot-callback failure omits final completion; a final-result callback failure
retains the event already delivered. Existing rule/recognition/binding finally
blocks and generated restoration boundaries are unchanged. Parent `.2.8` remains
open for deferred canonical/public closeout `.2.8.2`; this focused implementation
does not establish new other-backend or complete startup admission.

## Verbatim closed1.48 narrative routing

  Comprehension: The emitted observer harness requires exit0 for offline pub get, fatal analysis and execution, checks direct/traced result, trace/diagnostic and callback identity, validates exact events/digest/exit omission and removes its owned scratch. Native capture covers direct/loaded/reconstructed/generated-plan/traced entries and Unicode positions. Observed-index derivation locks detached base/results, malformed-event rejection and static selector ownership. Source tests check strict byte/text, scalar/CRLF coordinates, ceilings and deterministic early failures; static tests separate raw foundation diagnostics from normalized oracle evidence and occurrence-specific lifecycle shapes. Admission prefix defines exactly twelve ordered roles, verifies registration/rollout, reads source/compiled/failed/direct and starts loaded/reconstructed runtime; .1.49 owns the remainder.
  Verification: Physically read observation routes241-462 EOF; observation1-150/151-284 EOF; projection1-155/156-281 EOF; source1-164/165-299 EOF; static1-248 EOF; admission1-166. Exact1500 fragments/48937 bytes and digest pass; all115 baseline paths remain identical. All24 tests from six selected files pass, including existing standalone emitted execution and twelve-role admission; no unread suffix credit is inferred. Neutral semantic passes6 groups/20 exact queries/128 mutations, rollout9/0 and admission6/0. Prior action-wrapped observer .2.8, non-JSON query .2.21 and source-correlation owners remain open. Coverage/preservation, Knowledge/book/memory/histories, diff hygiene and all doctrines govern the focused commit.
