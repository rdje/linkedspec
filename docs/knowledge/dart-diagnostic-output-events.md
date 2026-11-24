---
id: dart-diagnostic-output-events
title: Dart native diagnostic helpers use typed caller-owned per-invocation events
answers:
  - "where is the exact Dart startup reading 1.37 record"
  - how do I capture Dart print say and print_each diagnostic output
  - what is Dart RuntimeDiagnosticOutputEvent
  - which Dart runtime methods accept diagnosticOutputSink
  - is Dart diagnostic output quiet without a sink
  - how do Dart diagnostic sink failures propagate
  - what typed outcome does Dart exit_now throw
  - are Dart diagnostic events part of RuntimeDiagnostic or native trace
  - how do generated Dart parsers expose diagnostic output
  - how does the native Dart integration example report diagnostic events and typed exit
date: 2026-09-19
status: current
tags: [Dart, runtime, helpers, diagnostic-output, events, sink, Unicode, FUTURE-PARITY-BACKLOG]
evidence: "FUTURE-PARITY-BACKLOG.5.1.4 adds RuntimeDiagnosticOutputEvent/Sink and RuntimeExitNow to native parse/execute and traced aliases. FUTURE-PARITY-BACKLOG.5.1.7 threads the optional sink through generated helpers and emitted direct/traced entrypoints. diagnostic_output_contract_test.dart consumes native and generated linkedspec-diagnostic-output-v1 scenarios and proves exact events, values, trace separation, caller-object identity, and typed exit."
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test test/diagnostic_output_contract_test[.]dart test/runtime_interpreter_test[.]dart test/trace_test.dart && cd .. && rg -n 'RuntimeDiagnosticOutput(Event|Sink)|RuntimeExitNow|diagnosticOutputSink' dart/lib dart/test/diagnostic_output_contract_test.dart"
---

Dart callers install a sink for one native invocation:

```dart
final events = <RuntimeDiagnosticOutputEvent>[];
final result = engine.parse(
  input,
  diagnosticOutputSink: events.add,
);
```

`parse`, `execute`, `parseWithTrace`, and `executeWithTrace` accept the optional callback. Omitting it keeps valid
calls eager and quiet. Every event has `helperName`, current `ruleLabel`, and Unicode `message`; `toJson()` emits
the exact neutral `helper_name`/`rule_label`/`message` record.

Arity rejects before argument effects. Valid calls evaluate once left-to-right. `print` and `say` deliver one
event per call; `print_each` evaluates target/prefix/suffix once and delivers one event per array item. Null and
aggregates render empty, booleans render `1`/`0`, empty and wrong-kind targets are eventless, and helper results
remain null and structural.

Sink invocation is synchronous. A private transport marker carries any thrown object through Dart's action-block
and runtime diagnostic wrappers, then `Error.throwWithStackTrace` restores that exact object and stack to the
caller. This includes a sink that throws `RuntimeInterpreterException` itself. `RuntimeExitNow(status)` is a
separate typed immediate outcome, so preceding events arrive and later actions do not run. Neither rich event
data nor sink failures are `RuntimeDiagnostic` or native trace records.

Generated Dart callers pass `diagnosticOutputSink:` to `executeGeneratedParserV2` or its traced counterpart;
emitted `execute` and `executeWithTrace` expose the same optional named argument. A private generated carrier
restores arbitrary caller failures with their stack while ordinary failures retain generated-source attribution.

Related facts: [[diagnostic-output-neutral-contract]], [[cross-backend-diagnostic-output-drift]],
[[dart-runtime-structured-diagnostics]], [[dart-trace-controls-sinks]], [[rust-diagnostic-output-events]],
[[perl-diagnostic-output-events]], [[lua-diagnostic-output-events]].

## September 10 complete diagnostic-consumer reading

`DART-STARTUP-READING.1.37` completes all 342 lines of
`dart/test/diagnostic_output_contract_test.dart`; its seven tests pass within the selected
38-test suite. Native and alias paths prove ordered Unicode, quiet results, every scalar
render row, arity rejection before effects, wrong-kind silence, events before typed exit,
caller error-object identity and trace separation. Generated direct/traced helpers prove
their stated outcomes; this file does not independently compile an emitted module.
The identity assertions do not independently assert stack-object identity.
The neutral checker passes three helpers, eleven render rows, six scenarios,
eight complete/zero pending legs and twenty drift mutations.
These diagnostic-sink controls do not close the distinct semantic-observer wrapping defect
in [[dart-semantic-observer-action-failure-wrapping]].

## September19 native application adapter

Integration .3.2 extends examples/integration/dart/bin/parse_words.dart with
--diagnostics. Each execute call receives its own optional sink; the example
projects event.toJson() on stderr with type diagnostic_output and leaves stdout
for direct result values. Quiet and ordered Unicode controls pass in source and
native AOT execution. RuntimeExitNow has status only, so this adapter emits a
separate runtime_exit_now record with that status and chooses process exit 1.
Its x/y/x fixture retains the first successful value and preceding event, stops
before the third input and never executes the post-exit action.

RuntimeInterpreterException.toJson() preserves the message and optional nested
diagnostic; the arity fixture confirms stage, rule and exact loaded grammar path.
Successful null is distinct from failure. The 36-group application verifier
passes with current and clean pinned source, alongside 23 native API tests.
Neither caller error identity nor stack handling changes. Native trace remains
separate and unconfigured by this adapter; inherited trace controls leave a
sentinel file untouched. See [[backend-integration-inventory]] for packaging.

## Closed startup reading .1.37 — preserved November24

Arity2.15.1 routes only these closed narrative fields for required defect and
verification metadata. Verbatim from2119a1c9b; all contracts/limits remain.
This is historical reading evidence, not fresh execution proof.

```text
  Comprehension: Compiled-test helpers finish function body payload/job metadata and 1-based LF source coordinates. Named-mark tests bind exactly seven names and compare the neutral Unicode fixture across native, generated-plan, emitted-state reconstruction and primary CLI routes; they do not compile an independent emitted module or prove same-label recursive isolation. Corpus tests retain concrete portmap/HLink/helper/accumulator/parser-smoke/function/vhistory shapes, full 105-fixture success, controlled scalar/aggregate/dispatch/lifecycle results, mismatch collection, named/bounded selection, dedicated corpus CLI and primary-command separation, manifest schema/count/name/directory/file rejection, and owned temporary-fixture cleanup. Diagnostic tests exercise quiet/eager aliases, scalar rendering, arity-before-effects, wrong-kind silence, immediate exit, synchronous caller error identity, trace separation and generated direct/traced outcomes. Duplicate-slot entry binds exactly fifteen roles, five fixtures and structural target/index identity, then covers native/choice/repetition/cross-target/loaded routes and begins reconstruction through line 123.
  Findings: No new confirmed defect. All earlier Dart .2.1-.2.23 and startup owners remain pending with their exact evidence. Diagnostic-output callback proof does not close the separately owned semantic-observer wrapping gap .2.8. Current capacity is canonical at bef5dafd; CI evidence intake is committed at eaf4331e under .80.0.
  Verification: Physically read compiled tests 419-478 through EOF, all 92 named-mark lines, corpus 1-883 in four complete outputs, diagnostic 1-342 in two complete ranges, and duplicate-slot 1-123: 1,500 fragments / 44,134 bytes with exact baseline/current identity and ordered digest. All 38 selected tests pass; the full-corpus test executes 105/105, and the duplicate consumer executes all fifteen declared roles. Neutral named-mark passes seven helpers/three mutations; diagnostic passes three helpers/eleven render cases/six scenarios/8 complete/0 pending/20 mutations; duplicate-slot passes five fixtures/two diagnostics/six runtime rows/7 complete/0 pending/59 mutations. Generated-plan execution and reconstructed emitted payload are distinct from independent emitted compilation; no new cross-backend or MCP proof is claimed. Full declared-scope reconstruction, previous evidence preservation, Knowledge, book, memory, both history checks, doctrines and staged scope/whitespace belong to this focused commit.
```
