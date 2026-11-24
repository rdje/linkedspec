---
id: dart-native-full-pipeline-trace
title: "Dart admits one caller-owned native emitter from file loading through runtime"
answers:
  - "does Dart have full-pipeline native trace parity"
  - "can Dart loadAndCompileSpec accept a trace emitter"
  - "does Dart retain the trace emitter in LoadedCompiledSpec"
  - "how does one Dart emitter span loading compilation and runtime"
  - "what proves Dart routed full-pipeline tracing"
  - "what did FUTURE-PARITY-BACKLOG.1.6.5.3 implement"
  - "where is the exact closed startup reading 1.42 narrative"
date: 2026-07-11
status: current
tags: [dart, trace, native-api, loader, parser, compiler, runtime, FUTURE-PARITY-BACKLOG]
evidence: "dart/lib/src/io/spec_loader.dart; dart/test/native_pipeline_trace_test.dart; capability_conformance/manifest.json"
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test test/native_pipeline_trace_test.dart && bash ../tools/run_dart_project_data.sh analyze --fatal-infos --fatal-warnings && cd .. && perl tools/check_capability_conformance.pl"
---

`FUTURE-PARITY-BACKLOG.1.6.5.3` adds optional `trace:` injection to Dart's public
`loadAndCompileSpec(...)`. A balanced `dart_io:load_and_compile_spec` scope and loaded-
source decision wrap the existing resolution/load boundary, then the same caller-owned
emitter propagates through staged function parsing, validation, and compilation.

`LoadedCompiledSpec` deliberately does not retain mutable emitter or sink state. The caller
passes the same emitter explicitly to `loaded.createEngine().execute(..., trace: trace)`,
making ownership and lifecycle visible while preserving ordinary compiled-result semantics.

Three direct tests prove one routed file contains balanced IO/frontend/function/staged/
compiler/runtime topics, compiled and runtime JSON remain identical, disabled tracing is
empty, source identity survives, and validation failure JSON is exact. Format, strict
analysis, 22 affected tests, the full 175-test Dart suite, 61 CLI cases in both environments,
105 corpus fixtures, and canonical core CI pass. Dart promotes to pass for the full-pipeline
row, moving the census to 57/1/2 and closing `.1.6.5`; core Phase 0 `1..1030` completes in
514 seconds.

Related facts: [[dart-frontend-compiler-trace-events]], [[dart-function-staged-trace-events]],
[[dart-runtime-trace-events]], [[dart-trace-controls-sinks]], [[dart-full-pipeline-trace-gap]].

## Closed startup reading1.42 — exact retained narrative

Required receiver-commit headroom routes these closed fields without changing
original scope, contracts, activation or reading credit.

```text
  Comprehension: Native pipeline tests reuse one emitter across loader/frontend/function/staged/compiler/runtime, compare compiled/result JSON and balanced scopes, keep disabled tracing quiet and preserve structured validation errors; temporary roots follow managed TMPDIR. CLI tests cover exact help/options, removed global mode, compile-before-input ordering, phase-owned malformed UTF-8, BOM/newline preservation, named lookup order, top-rule override, nested JSON, exact low trace, routed emoji reset and setup failure. Progressive consumer pins the complete neutral inventory but keeps v1 staged registry separate, requires one logical-only dedicated node, rejects malformed/static recognition forms and live transactions, starts fresh opaque host seeds, proves native/reconstructed/generated results and strictly analyzes/runs one emitted source in the current package. Punctuation aliases compare semantic ASTs with source metadata removed, retain variable/exclusion boundaries and preserve known contains-without-needle zero; emission reconstructs embedded state only. Recognition prefix pins current 138/250/58 and nine completed legs, isolates same-label invocation/mark generations and starts the eight-positive-token loop.
  Findings: No new confirmed defect. Known trace overflow .2.3, recognition effect integration .2.4, private nested progressive authority startup .37 and contains arity backlog .5 are not closed by these covered fixtures. Progressive emission uses the current package, not a newly resolved external package; punctuation emission is state reconstruction only. All source-repair gates remain.
  Verification: Read native trace 4-182 through EOF, primary CLI 1-303 through EOF in 152/151-line outputs, progressive 1-614 through EOF in 205/205/204-line outputs, punctuation 1-188 through EOF and recognition 1-216: exact 1,500 fragments / 48,485 baseline-identical bytes and ordered digest. All 39 selected tests pass, including progressive and existing recognition emitted consumers; unread recognition implementation remains .1.43. Progressive neutral is 9/9 complete/116 mutations plus public 6/12/10/60; punctuation is 6 standalone/4 receiver/6 invalid with exact fixture; recognition is 138 ActionIR/250 calls/58 mutations, 9/9 complete, public 3/26/45 and guide 1/14/18. No full process CLI matrix or other runtime is rerun. Full coverage/preservation, Knowledge/book/memory/histories, whitespace/staged scope and commit-hook doctrines govern this focused commit.
```
