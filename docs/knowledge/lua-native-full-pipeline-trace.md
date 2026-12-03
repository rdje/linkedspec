---
id: lua-native-full-pipeline-trace
title: Lua passes one caller-owned emitter through the complete native parser pipeline
answers:
  - does Lua have full pipeline trace
  - how does Lua trace native spec loading compilation and runtime
  - which Lua APIs accept a trace emitter
  - what Lua trace topics identify construction phases
  - does Lua retain the trace emitter in compiled or engine state
  - does Lua full pipeline tracing change results or errors
  - what is native-full-pipeline-trace-v1
  - what did LUA-BACKEND-PARITY 5.3.2 implement
date: 2026-07-15
status: current
tags: [lua, trace, native-api, parser, compiler, staged-parsing, runtime, LUA-BACKEND-PARITY]
evidence: "LUA-BACKEND-PARITY.5.3.2 adds one optional caller-owned emitter across every existing native pipeline owner. PUC Lua and LuaJIT pass 155/155 with exact ordered topics, filters, routed sinks, balanced errors, no hidden factory calls, and result identity."
evidence_update_2026_07_15_no_drift: "LUA-BACKEND-PARITY.5.3.3 confirms exact API/status/test/contract/book/KM agreement without source or census change, closes parents .5.3/.5, and activates corpus .6.1."
reverify: "bash tools/run_lua_local.sh && rg -n 'lua_(io|frontend|compiler|staged|runtime):|options\.trace|trace = emitter' lua/src/linkedspec lua/test/run.lua lua/README.md docs/linkedspec-book/src/public-api/{trace-api,native-spec-loading}.md"
---

`LUA-BACKEND-PARITY.5.3.2` closes the Lua construction-to-runtime trace gap. A caller creates one
`LinkedSpecTraceEmitter`, stores it in `spec_load_options(...)`, and passes that same identity explicitly to loaded
engine creation and `runtime_parse(...)`. Inline parse, validation, compile, function parser/shell, user-function
registry, staged-dispatch, and runtime-engine APIs likewise accept an optional `trace` field.

High-level scopes cover `lua_io:*`, `lua_frontend:*`, `lua_compiler:*`, `lua_staged:*`, and engine/runtime
`lua_runtime:*` topics. Medium decisions cover resolution candidates, loaded content, parser-cache choice,
function projection/registry entries, compiled rules/dependency regex state, normalized staged queues, each staged
resolve/load/compile/execute phase, and body stitching. Existing detailed interpreter rule/branch/position events
remain unchanged.

`LoadedCompiledSpec`, `CompiledSpec`, and runtime engines retain no emitter. The caller controls sink lifetime and
passes the emitter again for runtime events. Disabled tracing suppresses events and line delivery. Emitter setup
may still reset a file. Low filters the medium/high construction stream, medium admits decisions, and high and above
admit scopes. At `.5.3.2`, the healthy-writer proof locked exact routed topic order, zero hidden factory calls,
balanced validation failure, unchanged `SpecPipelineError` JSON, and equal traced/untraced descriptor/runtime
JSON with 155/155 on both ABIs. The trace status was `native-full-pipeline-trace-v1`. `.5.3.3` closed `.5.3`/`.5`
and handed off to corpus `.6.1`. The `.6.3` checkpoint advanced the status to `runtime-corpus-full`.

For scopes managed by `trace_support.run`, `.2.30.1/.2` retain the original operation or formatter failure after an
exit writer failure and restore indentation. `.2.30.4` applies the same precedence to runtime rule and parse exits,
including generated rule-exit markers and late staged or semantic observation failures. `.2.30.5` discards a failed
scope entry from retained events and lines and closes opened scopes when generated entry or family delivery fails.
See [[lua-declaration-trace-reading-and-validation-gaps]] for the exact observations and verification ownership.

Related facts: [[lua-trace-controls-sinks]], [[lua-runtime-trace-events]],
[[lua-native-spec-pipeline]], [[lua-descriptor-trace-admission-split]],
[[trace-cross-variant-capability-contract]], [[lua-descriptor-trace-closeout]], [[lua-full-corpus-gate]].
