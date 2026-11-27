---
id: lua-numeric-aggregate-reducers
title: Lua numeric aggregate reducers preserve arrays and return Number results
answers:
  - "does Lua support sum avg median range min max on arrays"
  - "what do Lua numeric reducers return for empty arrays"
  - "are Lua array numeric reducer receivers terminal"
date: 2026-07-12
status: current
tags: [lua, luajit, numeric, arrays, reducers, receivers, LUA-BACKEND-PARITY]
evidence: "LUA-BACKEND-PARITY.4.3.3.3 adds strict copied-array sum/avg/median/range/min/max in scalar_numeric.lua and function/receiver dispatch in interpreter.lua. Closeout .4 directly covers all six canonical calls, all six aliases, all six terminal receivers, invalid/empty/wrong-arity boundaries, and source preservation at 91/91 on PUC Lua and LuaJIT."
reverify: "With the declared Lua pair, run the numeric aggregate group in lua/test/run.lua and the numeric result controls through tools/run_lua_project_data.sh on both hosts."
---

Reducers accept exactly one typed array and reuse the strict scalar numeric grammar for every element. Sum of an
empty array is zero; average, median, range, minimum, and maximum of empty arrays are null. Invalid elements or
non-array inputs are null. Median sorts a copied numeric projection and averages the middle pair for even lengths,
so source arrays retain their values. The historical terminal policy in the
initial closeout was superseded by `TYPE-REFERENCE-BOOK.1.2.23.3.4.5`.
The Array receiver forms produce results that can feed compatible Number methods.
See [[terse-array-numeric-reducer-receiver-methods]] for the current contract.

Startup `.2.2.4.7` verifies the complete numeric aggregate group on PUC 5.4.8
and LuaJIT. `scores.sum().add(1)` returns 13 from `[1,"2",5,4]`. Empty sum
returns zero, while a null average remains null through `.add(1)`. The
group retains source preservation, malformed arity and invalid-input checks.
