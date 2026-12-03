---
id: lua-scalar-numeric-runtime
title: Lua scalar numeric v1 has one portable evaluator and exact six-runtime proof
answers:
  - "how does Lua implement scalar numeric v1"
  - "does Lua match all 55 scalar numeric cases"
  - "how is six-runtime scalar numeric parity checked"
  - "how does Lua avoid tonumber modulo and rounding drift"
date: 2026-07-12
status: current
tags: [lua, luajit, numeric, helpers, runtime, contract, parity, LUA-BACKEND-PARITY]
evidence: "LUA-BACKEND-PARITY.4.3.3.1.4 adds lua/src/linkedspec/scalar_numeric.lua and canonical dispatch in interpreter.lua. LUA-BACKEND-PARITY.4.3.3.2 adds word/symbol call admission and numeric receiver composition/terminality; .4.3.3.3 adds separately dispatched copied-array reducers. The unchanged linkedspec-scalar-numeric-v1 fixture is executed directly by lua/test/run.lua. PUC Lua and LuaJIT each pass 91/91 plus the exact 105-manifest/CLI scaffold. tools/check_scalar_numeric_six_runtime.sh proves the same 55-case expected value through Perl, Rust, Dart, Julia, PUC Lua, and LuaJIT."
reverify: "bash tools/check_scalar_numeric_six_runtime.sh"
---

`lua/src/linkedspec/scalar_numeric.lua` is the single policy owner for the 18 canonical scalar helpers. It accepts
only finite numbers or untrimmed decimal strings matching the neutral grammar; rejects booleans, null, aggregate
values, codeblocks, host-only number syntax, and wrong arities; and maps invalid operations or non-finite results to
typed null. It implements half-away rounding directly and floor signed modulo as
`a - floor(a / b) * b`, then normalizes negative zero.

`lua/src/linkedspec/interpreter.lua` evaluates canonical call arguments and delegates to that module. Generic scalar
conversion is unchanged. Numeric aliases, symbol call spellings, and first-argument number receiver injection are
now admitted through the same evaluator. Aggregate reducers use a separate typed-array entry point in the same
module, so their one-array contract does not weaken scalar helper arity.

The Lua test reads `capability_conformance/scalar_numeric_contract.json`, executes its exact `spec_source`, and
compares the complete returned JSON value with `expected`. The composed checker runs the same 55 cases through
all six runtime variants. Those cases established the common fixture. Later magnitude tests found wraparound in
PUC Lua integer operations. `LUA-STARTUP-READING.2.13.1.1-.4` repaired the measured scalar and reducer paths
with focused checks on both Lua runtimes. Independent carrier and magnitude verification is owned by `.2.13.2`.
