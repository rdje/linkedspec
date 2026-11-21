---
id: dart-compiled-spec-state
title: Dart compileSpec builds compiled rule, dependency-regex, and descriptor state
answers:
  - where is the Dart compiled spec state
  - does Dart have compileSpec
  - how does Dart project descriptor JSON
  - where does Dart build dependency regex data
  - does Dart compiled state carry action payload ASTs
date: 2026-07-09
status: current through rule-local cursor descriptor v1
tags: [dart, compiler, compiled-state, descriptor, dependency-regex, DART-BACKEND-PARITY]
evidence: "DART-BACKEND-PARITY.3.4 adds dart/lib/src/compiler/compiled_spec.dart and exports compileSpec plus CompiledSpec, CompiledRule, CompiledDependencyRegexState, and CompiledDescriptorState. DART-BACKEND-PARITY.5.3 expands test/compiled_spec_test.dart to prove staged function descriptor shape through parsed SpecFile.functions, compiled UserFunctionRegistry bodyParseJobs, descriptor functions records, stitched body_ast, function_order metadata, and runtime output. Existing tests also verify ordered rule state, redefinition metadata when validation is deliberately skipped, dependency-regex derivation, lifecycle/action ActionBlock payloads, registry-aware user-call contracts, source validation reuse, and descriptor-shaped JSON projection."
evidence_update_2026_07_18: "FUTURE-PARITY-BACKLOG.9.1.5.3 migrates CompiledDescriptorState to the rule_local_cursor_v1 outward variant. Root metadata identifies the cursor contract and every rule derives family, cursor policy, aggregate ownership, and exact ordered semantic edge rows from normalized CompiledRule state; direct, normalized SpecFile-JSON, and loaded projections agree."
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test test/compiled_spec_test.dart && bash ../tools/run_dart_project_data.sh analyze --fatal-infos --fatal-warnings"
---

Dart compiled-state construction lives in
`dart/lib/src/compiler/compiled_spec.dart`.

`compileSpec(...)` validates a parsed `SpecFile` by default, then builds
`CompiledSpec` with deterministic `definitionOrder`, `compiledRuleOrder`,
`rulesByLabel`, `redefinedRuleLabels`, and the carried `UserFunctionRegistry`.
Each `CompiledRule` records regex patterns, `dependency_refs`, rule mode
metadata, action/blind edges, lifecycle/plain/edge `ActionBlock` payloads, and
registry-aware ActionIR contract results.

`CompiledDependencyRegexState` derives structured dependency-regex data from
child rule regex slots. Dart stores that as dependency refs plus pattern strings
until the runtime interpreter owns executable match dispatch.

`CompiledDescriptorState` projects the public mdBook descriptor shape:
`spec`, `functions`, `dependency_regex_map`, and `meta`.

Its cursor metadata is now a pure rule-local projection. Root metadata identifies
`linkedspec-rule-local-cursor-v1`; per-rule metadata derives family, cursor
policy, ownership, and resolved semantic edges from the same normalized
compiled state used by normal execution. Dart has no descriptor-input decoder;
normalized `SpecFile` JSON reconstruction recompiles before projection.

The `.5.3` proof asserts that Dart preserves neutral user-function staged fields
through this projection: `body_payload`, normalized `body_parse_job`, stitched
`body_ast`, `function_order`, and executable runtime output from the same
compiled state.

## Compiler prefix reading — 2026-09-09

DART-STARTUP-READING.1.6 reads compiled_spec.dart through line 457. Construction
validates source by default, normalizes callable function bodies against declared
metadata, builds ordered rule state, resolves dependency regexes, then invokes
compiled-state validators before returning. Reading those validators' remaining
bodies belongs to .1.7. Entry selection remains explicit selector, first marker,
then first compiled authored rule; zero and unknown selection keep distinct
portable diagnostics. Duplicate-slot validation checks typed child and parent
indices rather than deduplicating regex pattern text. Existing canonical root
and regex-slot facts remain authoritative; this leaf's 27 selected tests are
bounded proof, not a fresh complete generated/emitted or shared-matrix admission.

Related facts: [[dart-function-registry]], [[dart-actionir-contract-resolver]],
[[dart-staged-function-descriptor-shape]], [[dart-backend-interpreter-first-plan]],
[[compilerstate-internal-model]].

## Compiler completion reading — 2026-09-09

DART-STARTUP-READING.1.7 completes compiled_spec.dart through EOF. The remaining validators walk serialized payloads and specific function bodies; compilation normalizes bare edges by family, preserves named/indexed slot provenance, expands dependency patterns and projects descriptors from compiled state. Optional edge payload code selects an explicit block when present, otherwise joins its fluent calls; the separate fluent chain remains carried. The special observation closure follows explicit calls/functions but omits structural edges. [[dart-recognition-effect-integration-gap]] owns the confirmed bypass and disconnected generic classifier; 74 selected tests do not close those defects.

## 2026-09-10 — compiler test prefix reading

`DART-STARTUP-READING.1.36` reads compiled_spec_test.dart 1-418. Tests
assert ordered rules, modes, dependency patterns and descriptor fields, staged
function jobs/body ASTs and execution, edge-only parent/child regex indexes,
last-definition replacement with validation explicitly disabled, and ordinary
undefined-target rejection. The staged descriptor fixture helper tail remains
.1.37 reading. All 38 selected callable/compiled/action/variadic tests pass.

The separately confirmed recognition, lexical/semantic and malformed selector
findings retain their existing repair owners. These fixtures do not establish
complete validation of caller-constructed state.

## Historical task record .1.6 — routed 2026-11-21

Exact authored narrative from `DART-STARTUP-READING.1.6` at
`dcadef2fe1a82e463a05225f40068fb145e8e690`; routed only to make room for product
repair6 under the unchanged task cap. Historical scope and evidence are unchanged;
no reading or verification rerun is implied.

```text
  Comprehension: Spec-AST strict optional/list/map shape decoding; separate corpus and primary CLI arguments/exits; native parse/compile/invoke composition, strict UTF-8/BOM preservation, recursive key-sorted JSON, independent trace thresholds/escaping/sinks; ordered compiled-state construction and callable normalization, entry selection precedence, structural regex-slot validation and the aggregate-selector validator prefix. Compilation invokes further validators whose bodies remain owned by .1.7; no complete compiled_spec.dart reading is claimed yet.
  Findings: Numeric trace validation accepts decimal strings that int.tryParse cannot represent; trace construction resets the selected file before conversion throws StateError. .2.3 owns the gated repair and exact seven-case evidence in docs/knowledge/dart-primary-cli-trace-overflow.md. Existing switch .2.1 and regex .2.2 remain pending.
  Verification: Physically read all four declared ranges in untruncated windows, 1,500 fragments / 43,571 baseline-identical bytes with pinned digest unchanged. Existing selected tests pass 18 + 5 + 4 = 27. Seven adapter probes isolate signed-endpoint successes, adjacent-overflow exceptions after reset and an invalid-text usage failure preserving the file. Additional test excerpts are diagnostic reading only, not EOF credit. No whole CLI matrix, process overflow or other-backend proof is claimed. Workflow/retention/rendered-book results belong to this commit.
```

## Historical task record .1.7 — routed 2026-11-21

Exact authored narrative from `DART-STARTUP-READING.1.7` at
`dc322b495a5270d0c7a068352c029459d14ddab5`; routed for required formatter-repair task capacity.
All historical scope, evidence and verification limits remain unchanged.

```text
  Comprehension: Complete compiler validators and serialized payload walkers; fixed-point observation/dispatch closure through explicit calls/functions; compiled rule/edge/payload/dependency metadata and descriptor projection; mode-owned bare-edge lowering, named/index slot resolution, dependency-pattern expansion, optional payload selection, final-codeblock normalization and last-definition order. Corpus reading begins only through its fixture constructor prefix at line 36.
  Findings: The neutral recognition classifier is callable and rejects binding_write but has no production caller. A recognized child can mutate a binding and rollback leaves it changed. The special observation compiler closure omits action/blind transitions, allowing Observer lifecycle execution through both routes. Eight precise controls and source mechanisms are retained in docs/knowledge/dart-recognition-effect-integration-gap.md; .2.4.1-.2.4.3 own gated contract, implementation and carrier/public closeout. Earlier .2.1-.2.3 repairs remain pending.
  Verification: Physically read compiler lines 458-1921 through EOF and corpus lines 1-36 in untruncated windows: 1,500 fragments / 47,088 baseline-identical bytes with pinned digest unchanged. All 74 selected tests pass. Eight independent probes show ordinary observation-call rejection, action/blind bypass, pure controls, write persistence after rollback and direct authority rejection. Extra runtime/test excerpts are diagnostic reading only; the eight new probes establish native/authority outcomes, with no inferred reconstructed/generated/emitted or other-backend result. Workflow/retention/book results belong to this commit.
```
