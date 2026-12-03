---
id: lua-helper-regex-split-mutation-preflight
title: Lua regex/split parity has separate value, PCRE2 flag, scalar mutation, and array mutation seams
answers:
  - how is Lua regex split mutation work divided
  - does Lua ActionIR preserve regex flags
  - why does Lua matches currently fail
  - why does Lua statement regex substitution need statement context
  - what is the invalid helper regex boundary before Lua implementation
date: 2026-07-12
status: historical preflight with the four Lua runtime seams implemented
tags: [lua, runtime, regex, split, mutation, PCRE2, planning, LUA-BACKEND-PARITY]
evidence: "LUA-BACKEND-PARITY.4.3.2.2.0 projects ActionIR JSON for matches, pure split, substr/regex_subst mutation, and explicit array-target split; patterns, flags, bare targets, and array wrappers are preserved. LinkedSpec call_spec_handler_subst probes show distinct pure and statement lowering. lua/src/linkedspec/interpreter.lua currently has no regex ActionExpr evaluation and execute_block discards every statement through ordinary value evaluation, while lua/src/linkedspec/matching.lua already owns in-process PCRE2 compilation. The mdBook documents fail-closed invalid helper patterns, although a Perl invalid literal can fail generated parser compilation before runtime."
reverify: "rg -n 'kind == \"regex\"|compile_runtime_regex_alternation|execute_block|evaluate_expr|regex_subst|split' lua/src/linkedspec/action_parser.lua lua/src/linkedspec/interpreter.lua lua/src/linkedspec/matching.lua docs/tasks/LUA-BACKEND-PARITY.md"
---

## Fact

Lua parsing is not the blocker for regex-aware helpers. `action_parser.lua` emits `ActionExpr(kind="regex")` with
separate `pattern` and `flags` fields. Calls also retain bare scalar targets, flag words, and explicit
`array(target)` wrappers.

The preflight identified four separate runtime requirements:

1. Lower regex AST values to typed helper-regex values.
2. Apply `i/m/s/x` through PCRE2, recognize `g/o` on the applicable paths, and reject unknown flags.
3. Distinguish pure `substr(value,start,width?)` from statement-form scalar substitution.
4. Replace the array store for explicit `split(array(target),source,delimiter)`.

`.4.3.2.2.1` implemented the helper-regex value, flag adapter, and function/receiver `matches`. `.2` added pure split,
`.3` added statement scalar substitution, and `.4` added explicit array replacement. Invalid Lua patterns yield
`false` for `matches` and an empty array for pure split. The native regex formatter repair in `LUA-STARTUP-READING.2.3`
restored this path on both admitted Lua runtimes. Perl's generated parser can reject a malformed embedded literal
at compilation, before helper execution.
