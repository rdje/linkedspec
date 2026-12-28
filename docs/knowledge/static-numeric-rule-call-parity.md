---
id: static-numeric-rule-call-parity
title: Digit-only static calls lose the written rule label on non-Perl backends
answers:
  - "why does call(010) run rule 10 in Rust Dart or Julia"
  - "why do PUC Lua and LuaJIT reject a numeric static rule call"
  - "can the numeric rule labels 010 and 10 be selected directly"
date: 2026-12-28
status: confirmed open
tags: [rule-labels, action-ir, dispatch, rust, dart, julia, lua]
evidence: "SESSION-STARTUP-READING.14.5 records Dot BUG-006 and the independent macOS replay on published 2e3272e327e5762c19cf5ea55be94dc3a7fe1b2f."
reverify: "Save the example below as a UTF-8 spec and call the normal file CLI with an empty input. Select Top, 010 and 10 explicitly."
---

```text
Top:: I { return(call(010)) }
010: I { return("zero-padded") }
10: I { return("ten") }
```

`010` and `10` identify distinct rules. All six observed native routes select
the right rule directly. The ordinary static call through `Top` returns
`"zero-padded"` in Perl and `"ten"` in Rust, Dart and Julia. PUC Lua 5.4.8 and
LuaJIT both report a numeric call-operand error. The `call(10)` and ASCII
controls distinguish the failing cases in the focused replay.

Rust's `resolve_rule_name`, Dart's `_ruleNameFromExpr` and Julia's
`_runtime_rule_name_from_expr` preserve variable-shaped names and otherwise
convert an evaluated value to text. A parsed numeric value has already lost
its leading zeros. Lua's `target_name` admits variable and String expression
kinds. The repair belongs to the static rule operand and its compiled form.
Arithmetic and quoted-call behavior use their own contracts.
