---
id: lua-semantic-runtime-observation-derivation
title: Lua derives immutable observed semantic snapshots only from protected events and detached static topology
answers:
  - "how do I derive a Lua observed semantic index"
  - "what does Lua index with_execution_observation do"
  - "how does Lua validate runtime semantic observation events"
  - "does Lua with_execution_observation execute or compile"
  - "does Lua with_execution_observation hash the input"
  - "how does Lua validate selecting rule and regex slot topology"
  - "where do Lua observed event source and value shape come from"
  - "why can a Lua observed result differ from the static default shape"
  - "which genuine Lua slot events are rejected by the observation projector"
  - "how does Lua observe a slot selected by a direct edge"
  - "does Lua observation use compiled or public slot ordinals"
  - "how does Lua observe structural AND matches and incomplete groups"
  - "does Lua observed-index derivation mutate the base index"
  - "what records and relations does Lua observed-index derivation add"
  - "what is the Lua runtime_events response digest"
  - "can Lua query an observed runtime snapshot"
  - "does Lua observed-index derivation work on PUC Lua and LuaJIT"
date: 2026-07-28
status: current immutable observed-index derivation shared by native, generated, and emitted routes
tags: [lua, luajit, semantic-introspection, runtime, observation, query, immutability, topology]
evidence: lua/src/linkedspec/semantic_index.lua; lua/src/linkedspec/semantic_runtime_projection.lua; lua/src/linkedspec/semantic_static_projection.lua; lua/test/semantic_index_runtime_projection_test.lua; docs/tasks/FUTURE-PARITY-BACKLOG.md leaf .10.7.6.2
last_verified: 2026-07-28
reverify:
  - "bash tools/run_lua_project_data.sh puc lua/test/semantic_index_runtime_projection_test.lua"
  - "bash tools/run_lua_project_data.sh luajit lua/test/semantic_index_runtime_projection_test.lua"
  - "rg -n 'with_execution_observation|observed_as|semantic_index_invalid_observation' lua/src/linkedspec/semantic_index.lua lua/src/linkedspec/semantic_runtime_projection.lua lua/test/semantic_index_runtime_projection_test.lua"
---

# Lua immutable observed runtime projection

`index:with_execution_observation(events)` accepts a compiled static opaque Lua semantic index and a dense
sequence of exact protected `RuntimeSemanticObservationEvent` handles. It returns a new protected index and never
mutates the base. The same implementation and projection bytes run on PUC Lua and LuaJIT.

The boundary rejects ambiguous/host-metatable/sparse sequences and non-event values. It validates observation
contract v1, exact slot/result kinds and nullable fields, nonempty valid-UTF-8 labels, finite nonnegative integral
positions and slot indices, exactly one successful final result last, the selected entry rule, and an exact
lowercase `input:sha256:` identity with 64 hex digits. Each slot must map from its executing rule through an owned
edge or eligible structural self match to the named target rule and slot. Failed or
already-observed bases plus foreign, reordered, duplicate-final, wrong-entry, missing-slot, and unrelated-edge
sequences reject as protected `semantic_index_invalid_observation` errors at stage `execution_observation`.
Six original missing-field fixtures supplied a table where they intended to omit a field. Repair
`LUA-STARTUP-READING.2.34.1` removes those keys explicitly and preserves the distinct false, null and table controls.

Authority is one fresh detached materialization of the immutable static projection and its slot evidence, plus detached JSON
from each protected event. Slot source comes from the selected regex-slot record. The slot shape comes from
agreement among compatible edges. Final source comes from the selected static entry rule. The final shape compares
its static default with lifecycle returns and, where an action can preempt `E`, compatible action returns.
Fewer entry selections than the minimum needed for the action path give `unknown`. An ordinary Lua choice can
run `E` even with no selected slot. The derivation module
does not parse, validate, or compile source; execute a target; enable trace or diagnostics; install a sink; hash
input; read a path or environment; inspect a host result; or receive retained source/compiler/staged/generated/
runtime authorities.

On clean `2562f780d`, `graph.spec` returned `"first"` for input `a`, while the observed execution and final
event reported the declared `E` shape of array of strings. A positive-minimum repeat returned null below its
bound but reported an array. Matching two actions against the same target slot used the first shape without
establishing which action supplied the value. `JULIA-STARTUP-READING.2.16.8.3.2` corrects these cases on both Lua
ABIs in the focused runtime projection test, including early `I`, `LE`, and blind action controls.

The same native probe found three independent topology rejections:

- `.2.16.8.3.3` owns `Top -> Child` with a return of 7 for `x`. Typed `Child[0]` was rejected because the
  direct edge publishes a rule dispatch without `selects_regex`. The repair freezes the resolved slot
  from `CompiledActionEdge.child_regex_index` alongside the graph. Derivation uses this private mapping
  and preserves the direct public graph. Indexed and direct edges sharing a slot both supply shape evidence.
- `.2.16.8.3.4` owns `Top -> Child[1]` with a filtered cross-rule parent at compiled slot 0. At `bec27ea34`,
  both hosts rejected native `Child[1]` for `y` and `Child[2]` for `z`. Each accepted the wrong event with the
  lower public ordinal instead. Static projection already had the right edge targets. The repair freezes that
  exact compiled-position map and uses it for observation lookup. Filtered indexes have no published slot and
  cannot bind to a different source. Public slot IDs keep authored structural order.
- `.2.16.8.3.5` owns a regex-only `Top::AND` with `/a/`, `/b/`, and `E { return("done") }`. Native input
  `ab` returns `"done"` and emits both self slots. At `edb1b22b3`, those events were rejected, while an
  input missing both slots returned null and the projector still reported the declared exit's string shape.
  Structural evidence now uses the native ordered steps, the action-free choice catalogue and positive child
  entry selectors. The structural match is evidence for its source, with unknown action shape. Ordered
  groups contribute their required slot count before a concrete final shape can be reported. Sparse actions,
  nested entries, incomplete repetitions and inactive-declaration rejections are covered on both hosts.

The derived projection sets `snapshot.has_execution=true`, adds canonical `execution:0`, ordered
`event:execution:0:N` records, and one `observed_as` relation per event. Relation evidence points to the selected
regex slot for slot events and to the entry rule for the final event. The shared static-projection owner performs
canonical ordering and recursive freezing. Event-sequence, detached-event JSON, response, and private-materialized
projection mutations cannot alter either the base or derived index; repeated and interleaved derivations remain
identical.

Canonical `runtime.spec` over `ab\n` produces two slot events at scalar positions one and two plus final `Top`
success at position two. Typed `query` and raw-neutral `query_neutral` both retain exact `runtime_events` digest
`36897041c6f71b95b577ce7b38f42d3649c6adffc6c37c069944a90f6eb65887`. The original derivation proof passed 269
assertions per ABI, and nine owners totaled 1,884 assertions per ABI. `.10.7.6.3` added generated-plan and emitted
propagation through this method. Its original 80 route assertions brought the ten-owner total to 1,964 per ABI.
The ledger then recorded rollout 5/9 and native admission 4/6. Lua admission followed under `.10.7.7`.

Complete proof passes Lua package `1..177` on both ABIs, PUC primary 66x2, corpus 105/105, storage 14, primary
5x2x66, Unicode 10/10, all six ledgers, canonical CI through Phase 0 1,031/1,031 in 654 seconds, mdBook, and
Knowledge Map 732 facts / 5,863 question keys.

Related facts: [[lua-semantic-runtime-observation-authority-map]],
[[lua-semantic-runtime-observation-direct-capture]], [[lua-semantic-runtime-observation-generated-routes]],
[[lua-semantic-query-public-api]],
[[semantic-introspection-neutral-contract]], [[julia-semantic-runtime-observation-derivation]], and
[[rust-semantic-runtime-observation]].
