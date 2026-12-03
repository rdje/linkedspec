---
id: lua-typed-source-compatibility-alias-gap
title: Lua implements all seven neutral source-boundary compatibility aliases through one shared canonical seam
answers:
  - "does Lua execute all seven typed source location compatibility aliases"
  - "which typed source compatibility aliases are missing in Lua"
  - "does Lua capture_from_rule_start match capture_slice"
  - "does Lua capture_len_from_rule_start match capture_slice_len"
  - "does Lua capture_rest_length match capture_rest_len"
  - "does Lua capture_slice_here match start_capture_slice"
  - "does Lua capture_slice_length match capture_slice_len"
  - "does Lua entry_named_map match entry_map"
  - "does Lua match_named_map match match_map"
  - "why must Lua alias parity precede the typed source RED"
  - "where does Lua store source cursor mark and match offsets"
  - "do PUC Lua and LuaJIT share source boundary helper code"
  - "do Lua loaded generated and emitted parsers use the same helper interpreter"
  - "are the seven Lua source boundary compatibility aliases implemented now"
date: 2026-08-07
status: seven aliases implemented on PUC Lua and LuaJIT; typed source admitted on both runtimes
tags: [lua, PUC-Lua, LuaJIT, source-location, helpers, aliases, parity, FUTURE-PARITY-BACKLOG]
evidence: "FUTURE-PARITY-BACKLOG.14.2.5.0.1 added a separate seven-name alias inventory and canonical mapping. The original consumer passed 638 assertions on each Lua runtime while the shared inventory had 246 names and typed rollout was 7/7/41. The shared inventory now has 250 names. Typed source was admitted in .14.2.5.3 and combined typed closeout .14.8 records 14/0/231."
evidence_history_2026_08_07: "Audit FUTURE-PARITY-BACKLOG.14.2.5.0 originally proved 92/92 canonical names and 0/7 aliases on both ABIs; each missing spelling raised RuntimeInterpreterException at runtime_execution with owner lua_runtime and the exact unsupported-helper detail. That prerequisite caused the .0.1 split before dormant typed-source RED .0.2."
evidence_signoff_2026_08_07: "Complete Lua passes byte-fresh MCP 83166 bytes, alias 638/638 and package 177/177 on both ABIs, CLI 66x2, corpus 105/105, storage 18/3, and its exact marker. Five sole-facing book pages build as 79 files/14180 KiB with separate rendered blocks. Knowledge is 788/6489 and all seven doctrines pass. Definitive canonical CI preserves capability 80/0/0 and typed source 7/7/41, proves containment and relocation, passes CLI 66x2, reports RAM 59%, and passes Phase 0 1031/1031 in 659 seconds before the exact local-CI marker."
reverify: "bash tools/run_lua_project_data.sh puc lua/test/source_boundary_compatibility_aliases_test.lua && bash tools/run_lua_project_data.sh luajit lua/test/source_boundary_compatibility_aliases_test.lua && bash tools/run_python_project_data.sh tools/check_typed_source_location_contract.py"
---

# Lua source-boundary compatibility aliases

The neutral typed-source contract defines seven callable compatibility aliases:

- `capture_from_rule_start()` → `capture_slice()`;
- `capture_len_from_rule_start()` → `capture_slice_len()`;
- `capture_rest_length()` → `capture_rest_len()`;
- `capture_slice_here()` → `start_capture_slice()`;
- `capture_slice_length()` → `capture_slice_len()`;
- `entry_named_map()` → `entry_map()`; and
- `match_named_map()` → `match_map()`.

The shared Lua implementation recognizes and executes all 92 canonical source-boundary helpers. The prerequisite
audit first proved that none of these seven authored aliases was recognized. `.14.2.5.0.1` added a separate
seven-name compatibility inventory and a canonical-name map. The shared inventory had 246 names at that point and
has 250 now. Each alias resolves to its preferred helper before interpreter dispatch. PUC Lua and LuaJIT execute
the same result from the same Lua-5.1-compatible source.

The private `match_named_map` function in `interpreter.lua` builds map-shaped results for the canonical
`entry_map()` and `match_map()` branches. The authored `match_named_map()` spelling enters through the alias map.

Lua stores the validated decoded input in one invocation context. `RuntimeMatchRegisters` and
`RuntimeRegexMatch` retain that same source value while cursor, entry/local-match, anonymous-boundary, named-mark,
and save-stack positions remain zero-based UTF-8 byte offsets. `matching.lua` validates UTF-8 boundaries and
converts to Unicode-scalar positions or one-based line/column only at helper and public result seams. Native,
loaded, effective-SpecFile reconstructed, generated-v2-plan, and emitted routes all compile into and re-enter
`LinkedSpecRuntimeEngine`.

The original alias repair established the callable 92+7 baseline before dormant typed-source proof `.14.2.5.0.2`.
Admission `.14.2.5.3` registered the shared typed-source consumer on both Lua runtimes. The preferred branches and
their aliases now both use private typed projections while keeping the same byte registers and external results.

## Links

- Owner: [[FUTURE-PARITY-BACKLOG]] `.14.2.5.0` and prerequisite `.14.2.5.0.1`.
- Neutral plan: [[typed-source-location-neutral-contract-plan]].
- Runtime rollout: [[typed-source-location-runtime-rollout-plan]].
- Runtime state: [[lua-runtime-matching-state]] and [[lua-capture-cursor-runtime-audit]].
- Carrier topology: [[lua-generated-source-family-plan]] and [[lua-native-spec-pipeline]].
