---
id: static-numeric-rule-call-parity
title: Static calls preserve digit-leading rule labels
answers:
  - "why does call(010) run rule 10 in Rust Dart or Julia"
  - "why do PUC Lua and LuaJIT reject a numeric static rule call"
  - "can the numeric rule labels 010 and 10 be selected directly"
  - "how does call resolve a rule name that starts with a digit"
  - "how does the historical readiness audit accept the digit-label parser repairs"
date: 2026-12-29
status: current
tags: [rule-labels, action-ir, dispatch, rust, dart, julia, lua]
evidence: "SESSION-STARTUP-READING.14.5 repairs Dot BUG-006. The independent macOS replay reproduced the original on published 2e3272e327e5762c19cf5ea55be94dc3a7fe1b2f."
reverify: "Run the focused rule_call_result_selection tests or pass tests/fixtures/rule_call_digit_label.spec to the normal file CLI with empty input. Select 010 and 10 explicitly for direct-entry controls."
---

```text
Top:: I { return(call(010)) }
010: I { return("zero-padded") }
10: I { return("ten") }
```

`010` and `10` identify distinct rules. The ordinary static call through
`Top` returns `"zero-padded"`. On the original revision, the same call
returned `"ten"` in Rust, Dart and Julia. PUC Lua 5.4.8 and LuaJIT reported a
numeric call-operand error. Direct selection distinguished both declarations
on every observed runtime.

The action parsers recognize a complete bare pinned rule label that starts
with an ASCII digit in the first `call` operand. They store the spelling in
the existing symbolic expression form, which survives reconstruction and
generated plans. A missing `007` raises the normal lookup error even if `7`
is declared. Arithmetic operands still use number parsing. On the changed
backends, the pre-existing quoted `call("010")` still selects `010`.

The historical readiness audit binds the four parser sources to the exact
Git transition in `.14.5`. Each reader checks the successor and its parent
image, then returns the earlier source needed for historical replay.
`SESSION-STARTUP-READING.14.8` owns this transition and its rejection checks.
