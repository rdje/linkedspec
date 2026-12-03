---
id: lua-runtime-structured-diagnostics
title: Lua runtime failures carry neutral RuntimeDiagnostic payloads with deepest-rule attribution
answers:
  - "does Lua runtime expose structured diagnostics"
  - "what is Lua RuntimeDiagnostic"
  - "where are Lua runtime diagnostic fields"
  - "how does Lua preserve the deepest failing rule"
  - "how do Lua callers attach spec name and path"
  - "how do Lua callers serialize runtime diagnostics"
  - "does Lua structured diagnostics change successful parse output"
  - "does Lua published error JSON preserve every raw native error field"
  - "does Lua user function arity error have numeric expected and actual fields"
date: 2026-11-12
status: current
tags: [lua, runtime, diagnostics, embedding, LUA-BACKEND-PARITY]
evidence: "LUA-BACKEND-PARITY.4.4.1 adds RuntimeDiagnostic, diagnostic-carrying RuntimeInterpreterException tables, optional engine spec_name/spec_path, rule/input/top-stage attribution, and focused dual-ABI proof at 126/126."
reverify: "bash tools/run_lua_project_data.sh puc lua/test/raw_error_observation_test.lua; bash tools/run_lua_project_data.sh luajit lua/test/raw_error_observation_test.lua; bash tools/run_python_project_data.sh docs/checkpoints/lua-raw-error-observation-2026-11-13/review.py"
---

`LUA-BACKEND-PARITY.4.4.1` adds the backend-neutral failure payload to Lua's native runtime path.

A typed runtime error remains recognizable through `linkedspec.is_runtime_interpreter_error(error)` and now has
node type `RuntimeInterpreterException`. Its optional `error.diagnostic` is a typed `RuntimeDiagnostic` carrying:

- `type`, `stage`, `owner_stage`, `summary`, and `detail`;
- optional caller-owned `spec_name` and `spec_path`;
- `top_rule`, deepest available `rule_label`, and `handler_source_label`.

`runtime_engine(compiled, { spec_name = ..., spec_path = ... })` stores source identity for failures only. An unknown
entry reports `select_entry_rule` / `entry_rule_not_found`. A spec with no rules reports `validate_spec` /
`no_rules_defined`. Other stages include `runtime_input`, `rule_lookup`, and `runtime_execution`. Lua handler identity
uses `lua_runtime` without a rule or `lua_runtime:rule:<label>` when a rule is known.

Each rule wrapper attaches a fallback diagnostic before its local context is discarded. If a child or direct
lookup already supplied a richer payload, parent and parse wrappers preserve it. A failure in `Child` therefore
retains `top_rule = "Top"`, `rule_label = "Child"`, and `handler_source_label = "lua_runtime:rule:Child"` after
the entire stack unwinds.

`linkedspec.interpreter.to_json(error.diagnostic)` returns the neutral diagnostic object, while
`linkedspec.interpreter.to_json(error)` returns `message` plus the nested diagnostic. Unavailable optional fields
are omitted. Existing textual `tostring(error)` / `error.message` content and all successful `RuntimeParseResult`
fields remain unchanged.

The original `.4.4.1` checkpoint passed 126/126 on PUC Lua and LuaJIT, including exact missing-rule JSON, nested child attribution,
richer lookup preservation, empty-state selection, strict invalid-input attribution, optional source identity,
runtime-error JSON, and successful-result preservation. Its milestone status was `runtime-structured-diagnostics`.

Related facts: [[lua-runtime-diagnostics-trace-split]], [[dart-runtime-structured-diagnostics]],
[[julia-runtime-structured-diagnostics]], [[rust-runtime-structured-diagnostics]],
[[trace-cross-variant-capability-contract]].

The bounded78.6.5 two-case public probe on each installed PUC5.5.1/LuaJIT host
confirms this projection: raw binding errors expose code/identifier/expected_kind/
actual_kind in addition to message/diagnostic. Mutating expected_kind does not
change published JSON; mutating message does. Raw function-arity errors expose
code/stage/helper_name/rule_label/handler_source_label, without numeric
expected_arity/actual_arity or expected/got. This is two-case evidence, not a full
raw-field population or preservation claim. The callable observer preserves full
published JSON/text and selected outer flags. Historical raw-field-claim/coverage
audit TYPE-REFERENCE-BOOK.1.2.23.4.28 remains owned before admission. Source and
first-use inputs/results: docs/checkpoints/array-transform-callable-lua-2026-11-12/
REVIEW.md; readonly recovery uses review_qualified2.py in that packet.


November13 selected-field qualification: [[lua-raw-error-observation-scope]] records the eight-case/four-route old-current companion and the original scopes of eight function-grammar result-guard normals. Earlier counts/observations remain dated; no all-native-field, retrospective custody or fresh-process credit is added. Selected normal128 per installed host and specific legacyRED1/rawGREEN0 pass; broader native4.2/SESSION5 and current discovery4.1 remain separate.

The November probe excluded the then-defective native regex formatter. `LUA-STARTUP-READING.2.3` repaired and
verified that path on both admitted Lua runtimes.
