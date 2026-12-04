---
id: lua-runtime-named-harray-mutation
title: Lua separates named harray mutation from pure set-key values
answers:
  - does standalone set_key mutate a Lua harray binding
  - does Lua direct hash index assignment mutate and return a value
  - does Lua set_key create an absent harray target
  - how does Lua report wrong kind harray mutation
  - are Lua harray mutation snapshots independent
  - is Lua receiver set_key pure
  - does Lua preserve numeric array index assignment
  - why did the uniform binding documentation guard reject Lua indexed assignment
date: 2026-07-13
status: current
tags: [lua, runtime, harray, mutation, bindings, set-key, LUA-BACKEND-PARITY]
evidence: "LUA-BACKEND-PARITY.4.3.5.4 adds shared kind-checked harray lookup/store functions and a dropped-statement set_key handler in lua/src/linkedspec/interpreter.lua. The direct harray assignment branch uses the same seam while preserving numeric array-index assignment. lua/test/run.lua proves existing and absent targets, statement/direct updates, copied snapshots, nested isolation, pure assigned/function/receiver set_key, array-index preservation, and scalar wrong-kind fields. tools/run_lua_local.sh passes 103/103 on PUC Lua and LuaJIT."
reverify: "bash tools/run_lua_local.sh"
---

Lua treats a dropped top-level `set_key(target, key, value)` call as named
harray mutation. The first argument must be a bare target. An absent target
starts as an empty harray; an existing harray is copied, updated, and stored
through the same private storage class. An incompatible current value raises
`binding_kind_mismatch` with stable `identifier`, `expected_kind`, and
`actual_kind` fields.

Direct `target[key] = value` uses the indexed-write planner and yields an
independent post-operation snapshot in value positions. A wrong-kind root
raises `nested_write_kind_conflict` with `binding`, `expected_kind`, and
`actual_kind`. For example, an integer root reports `actual_kind = "integer"`.
Later direct and nested mutations preserve saved snapshots. Numeric array
indexes continue to select the array path.

The fourth `.2.4.2` canonical run exposed the guard's stale reference to the
old shared binding seam. `tools/check_uniform_binding_mutation_result_surface.py`
checks the indexed-write planner and the independent result described here.
It rejects a changed claim that aliases the current binding.

Statement context is the semantic boundary. Assigned or nested
`set_key(source, key, value)` and receiver `source.set_key(key, value)` remain
pure copied transforms and do not mutate `source`.

Related facts: [[lua-uniform-binding-runtime]],
[[lua-runtime-harray-transforms]], [[terse-hash-receiver-value-chains]],
[[uniform-binding-neutral-contract]].
