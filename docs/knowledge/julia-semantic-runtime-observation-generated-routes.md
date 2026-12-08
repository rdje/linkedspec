---
id: julia-semantic-runtime-observation-generated-routes
title: Julia emitted parser modules forward typed runtime semantic observations without changing generated-source format
answers:
  - "do fresh emitted Julia parser wrappers accept semantic_observation_sink"
  - "how do I capture semantic observations from an emitted Julia parser"
  - "does Julia emitted semantic observation work with trace and diagnostics"
  - "do Julia emitted semantic observer callback failures preserve identity"
  - "does Julia semantic observation change generated-source format"
  - "does Julia generated semantic observation change parser results or trace bytes"
  - "does Julia emitted exit produce a final semantic result event"
  - "how do Julia carriers and MCP retain exact filtered matcher evidence"
date: 2026-07-23
status: generated/emitted propagation admitted; open action callback gap limits historical passthrough proof
tags: [julia, semantic-introspection, runtime, observation, generated-source, trace, diagnostics]
evidence: julia/src/source/SourceEmitter.jl; julia/test/semantic_index_runtime_observation_routes_test.jl; docs/tasks/FUTURE-PARITY-BACKLOG.md leaf .10.6.6.3
last_verified: 2026-07-26
reverify:
  - "bash tools/run_julia_project_data.sh --project=julia -e 'using Test, JSON3, LinkedSpecJulia; const REPO_ROOT=pwd(); include(\"julia/test/semantic_index_query_kernel_test.jl\"); include(\"julia/test/semantic_index_runtime_observation_test.jl\"); include(\"julia/test/semantic_index_runtime_projection_test.jl\"); include(\"julia/test/semantic_index_runtime_observation_routes_test.jl\")'"
  - "rg -n 'semantic_observation_sink' julia/src/source/SourceEmitter.jl julia/test/semantic_index_runtime_observation_routes_test.jl"
---

# Julia generated and emitted runtime observation routes

## December 8 filtered matcher carrier proof

`Mixed matcher positions survive Julia carriers and MCP` runs a grammar
whose compiled `Child[2]` is the public slot `regex:rule:Child:1`.
It combines grouped declarations, a filtered anchor, and the original
Unicode range `second = /β/`. The native capture and loaded, normalized
reconstructed, generated-plan, and freshly emitted module runs agree.
The test checks scalar and UTF-8 query provenance, typed and neutral results,
and the registered observed index through decoded MCP and stdio.
The focused run passes 548 Julia assertions, including 31 for this case.
The peer census passes Perl 131, Rust 15, Dart 47, and Lua 1,992 assertions
on each ABI. These are native and admission controls for the same repaired
surfaces. The carrier proof is focused. `.2.16.2` owns the canonical CI
receipt after the reserved PGEN window.

Run the retained carrier test with its shared helpers:

```bash
JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 bash tools/run_julia_project_data.sh --project=julia --depwarn=error -e 'using LinkedSpecJulia, JSON3, Test, SHA; const REPO_ROOT=pwd(); include("julia/test/semantic_index_query_kernel_test.jl"); include("julia/test/semantic_index_runtime_observation_test.jl"); include("julia/test/semantic_index_runtime_observation_routes_test.jl")'
```

**Current qualification (2026-09-11):** historical callback identity evidence below
covers the tested direct/final seams. A callback thrown from a Child slot inside
Top `I { return(call(Child)) }` loses identity at the action-block catch, then is
translated again by generated-plan execution. `.2.6.1/.2.6.2` own repair and carrier
recurrence; see [[julia-semantic-observer-action-failure-wrapping]]. This diagnostic
covers native and validated-plan direct/traced conveniences with tracing disabled;
it grants no new enabled-trace, original-backtrace or fresh-emitted defect proof.
The dated rollout/admission counts below are historical, not current pending state.


The public validated generated-plan helpers and fresh modules produced by `emit_julia_source_v2` accept the same
optional invocation-local `semantic_observation_sink`. Emitted `execute` forwards it to
`execute_generated_parser_v2`; emitted `execute_with_trace` forwards it to
`execute_generated_parser_with_trace_v2`. Capture still occurs only at the shared accepted-slot and successful-
result runtime seams. The emitted module creates no second event vocabulary, capture path, or derivation owner.

Direct and traced emitted calls produce the exact canonical two slot events plus final result. Passing those events
to `with_execution_observation` retains typed/raw-neutral digest
`36897041c6f71b95b577ce7b38f42d3649c6adffc6c37c069944a90f6eb65887`. Installing the sink leaves result values,
diagnostic events, and trace bytes unchanged. Callback exceptions escape as the exact caller object through both
wrappers because the generated-plan helpers' existing semantic-specific marker bypasses broad generated-error
translation. Immediate exit emits its accepted slot but no final successful result.

The wrapper keywords are additive source API only. Deterministic emitted bytes remain
`linkedspec-generated-source-v2` / format 2, and the ordered plan remains `{label, family}` without serialized
observation state or cursor policy. No-sink execution follows the already-guarded runtime path and produces the
same output/source behavior as before.

The 51-assertion route suite covers public helper direct/traced calls, a freshly included emitted module, and a
separate isolated Julia host. It locks event order and digest, result/trace/diagnostic non-interference, exact
callback identity, exit omission, deterministic source, and unchanged contract/format metadata. All twelve Julia
semantic suites compose at 1,337 and complete Julia reaches 8,879 package assertions plus primary process
conformance and corpus 105/105. Semantic rollout remains 4/9 and native admission remains 3/6 until their separate
owners.

Full signoff passes primary 5x2x66, all ten Unicode-manifest legs, unchanged Unicode/semantic/capability/generated/
language/public ledgers, and canonical CI with Rust semantic admission 1/1 in 79.78 seconds, Dart 1/1, reference
primary 66x2, and Phase 0 1,031/1,031 in 637 seconds. mdBook and Knowledge Map 694/5,348 pass; exact
1,749,080-KiB cleanup preserves Julia package/registry caches and all 517 Pgen artifacts.

No-change closeout `.10.6.6.4` later retrieved this fact with the capture, derivation, and authority cards and
recomposed all twelve committed semantic suites at focused 1,337. Parent `.10.6.6` is closed without changing
generated source, runtime behavior, rollout 4/9, or native admission 3/6; exact Julia admission remains pending in
`.10.6.7`.

Related facts: [[julia-semantic-runtime-observation-direct-capture]],
[[julia-semantic-runtime-observation-derivation]], [[julia-semantic-runtime-observation-authority-map]],
[[julia-generated-source-v2-rule-local-cursor]].

## 2026-09-11 — observation and source consumer reading .1.46

Julia .1.46 completes routes150–489 after .1.45 read1–149. Its51 assertions execute
public generated helpers, a fresh emitted module and a separate Julia host with
repository-local scratch/depot state. Direct/traced values, trace/diagnostic
independence, exact event digest, callback identity and exit-without-final behavior
pass; deterministic emitted text retains contract v2/format2. These callback
fixtures cover direct seams, not the known action-mediated failure. Five selected
suites pass509; replay is in [[julia-semantic-runtime-observation-derivation]].
