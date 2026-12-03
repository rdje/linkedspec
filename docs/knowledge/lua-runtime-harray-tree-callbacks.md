---
id: lua-runtime-harray-tree-callbacks
title: Lua harray leaf traversal uses sorted recursion and one atomic copied callback frame
answers:
  - how does Lua execute hash tree walk leaves
  - how does Lua execute harray map leaves
  - how does Lua execute reduce leaves on a harray
  - what bindings does a Lua harray callback receive
  - what depth does a root Lua harray leaf receive
  - are Lua tree callback paths and values copied
  - does Lua restore callback bindings after an error
  - are arrays leaves inside Lua harray traversal
  - does Lua evaluate reduce initial on an invalid receiver
  - does Lua use one dispatcher for hash and array tree traversal
date: 2026-07-13
status: current
tags: [lua, luajit, runtime, harray, tree, callbacks, scope, copy, determinism, LUA-BACKEND-PARITY]
evidence: "LUA-BACKEND-PARITY.4.3.6.5.1.2 adds runtime_scoped_binding.run_frame plus sorted harray walk/map/reduce dispatch in lua/src/linkedspec/interpreter.lua. LUA-BACKEND-PARITY.4.3.6.5.2 generalizes it to one receiver-root-kind dispatcher without changing harray semantics. The focused cases lock copied callback scope, root depth 1, arrays as harray leaves, source/result isolation, walk continuation, terminal reduce, empty/invalid boundaries, typed malformed calls, and exact Perl results. tools/run_lua_local.sh passes 114/114 on PUC Lua and LuaJIT."
reverify: "bash tools/run_lua_local.sh && rg -n 'run_frame|evaluate_tree_receiver_block|exact Perl reference callback result|runtime harray traversal' lua/src/linkedspec/runtime_scoped_binding.lua lua/src/linkedspec/interpreter.lua lua/test/run.lua"
---

Lua evaluates `walk_leaves`, `map_leaves`, and `reduce_leaves` only after the existing receiver callable metadata
has validated the final `callback: codeblock` slot and the method's ordinary argument count. The dispatcher
accepts harray and array roots. A receiver of any other kind returns null before evaluating the reduce initial
expression or callback. Empty harrays execute no callbacks.

Each harray node visits its string keys in lexical order. A nested harray is an interior node; every other typed
value is a leaf, including arrays and null. The path is a fresh array of root-to-leaf keys and `depth` is exactly
`count(path)`, so a root leaf receives depth 1.

One `runtime_scoped_binding.run_frame` call installs copied `value`, `key`, `path`, `depth`, and reduce-only `acc`
values in the uniform scalar store. Before installation it snapshots all scalar/array/harray stores for every
name. It copies the callback result, then restores every prior or absent store in reverse frame order after normal
completion or error. Callback mutation therefore cannot alias the receiver, mapped result, path, or accumulator;
side effects on names outside the callback frame persist normally.

`walk_leaves` ignores callback results and returns a copy of the receiver, so hash-family continuation remains
valid. `map_leaves` rebuilds a typed harray with each leaf replaced by its copied callback result. `reduce_leaves`
evaluates its initial value once for a valid harray and threads each copied callback result. The final accumulator
can continue into a compatible method, such as `.trim()` on a String. The receiver root kind selects interior
nodes, so arrays remain leaves under a harray root.

Related facts: [[perl-hash-tree-traversal-callback-frame]], [[rust-hash-tree-traversal-receiver-blocks]],
[[hash-tree-callback-append-scope-collision]], [[lua-runtime-builtin-final-codeblocks-with]],
[[lua-runtime-block-control-callback-split]], [[lua-runtime-array-tree-callbacks]].
