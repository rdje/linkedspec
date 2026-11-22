---
id: perl-newline-switch-close-terminator-gap
title: "Resolved: Perl newline-separated statement after endswitch receives the required generated do-block terminator"
answers:
  - "why does a statement after newline endswitch fail to compile in Perl"
  - "does newline endswitch followed by return work in Perl"
  - "what does FUTURE-PARITY-BACKLOG.1.6.1.2.1 own"
  - "why is newline if followed by assignment valid but switch followed by return invalid"
  - "why did newline default and later case headers produce invalid Perl"
  - "which regression covers marker branch header separators"
date: 2026-11-22
status: original close resolved; marker headers24.2 focused-checked, whole admission pending
tags: [actionir, rewrite-pipeline, switch, newline, semicolon, perl-reference, FUTURE-PARITY-BACKLOG]
evidence: "FUTURE-PARITY-BACKLOG.1.6.1.2.0 toolbox audit. After universal splitting landed, `call_spec_handler_subst` on a newline-only if chain, assignment, switch chain, and return emits valid `if (...) { ... }` followed by `$selected = ...`, but emits the switch close as `} }\nreturn [...]`. Perl requires a separator after the expression-style `do { ... }` switch wrapper. `RewritePipeline::_lowered_statement_needs_terminator` currently suppresses a pending terminator for every lowered statement beginning with `}`, which is correct for if/while block closures but too broad for `endswitch_flow`. FUTURE-PARITY-BACKLOG.1.6.1.2.1 owns the contract-aware repair."
evidence_update_2026_07_10: "FUTURE-PARITY-BACKLOG.1.6.1.2.1 resolved the gap. `RewritePipeline` now retains the canonical contract ID in its pending-lowered record, and `_lowered_statement_needs_terminator` explicitly requires a terminator for `endswitch_flow` before applying generic leading-`}` suppression. Exact source locks prove `endswitch()\nreturn(...)` emits `};\nreturn`, while `endif()\nreturn(...)` remains `}\nreturn`. A newline-only combined if/switch fixture compiles and returns `[\"elif\",\"case-b\"]`. Phase 0 passes `1..1030` in 491 wall-clock seconds."
reverify: "perl -Iperl -MLinkedSpec -e 'print LinkedSpec::call_spec_handler_subst(\"Top\", \"switch(\\\"b\\\")\\ncase(\\\"b\\\")\\nvalue = 1\\nendcase()\\nendswitch()\\nreturn(value)\"), \"\\n\"'"
---

# Resolved Newline Switch-Close Terminator Gap

The language contract remains unchanged: the newline after `endswitch()` separates it from the following
statement. The Perl reference already splits both statements correctly. The remaining defect is emitted-host
syntax: marker-style switch lowers through an expression-style `do { ... }` wrapper, which needs a generated
semicolon before the following Perl statement.

The repair carries the canonical contract into the pending-terminator decision. `endswitch_flow` receives the
generated host terminator it needs, while ordinary `if` and `while` block closures keep their statement syntax.
At the LinkedSpec source level, the author still writes only the newline separator.

## November22 — marker branch headers

Canonical11's Phase0 failures expose a related boundary. Later case/default
headers can begin with a closing brace for the preceding branch and end with
the new branch's hit assignment. Public lowering emitted hit=1 followed by a
newline and the next statement without a terminator. Get correctly rejected
the invalid generated handler; the semicolon-separated controls were healthy.

RewritePipeline's leading-brace suppression mistook these fragments for complete
block closures. Its contract-aware exception now covers case_flow/default_flow
alongside endswitch_flow. Ordinary if/else block boundaries and authored separator
rules remain unchanged. The source contract requires no author-added semicolon.

The authored marker branch regression in t/attached_switch_validation.t first
observed3 failing newline profiles with27 healthy assertions. After repair all48
assertions pass across first/later/default selection, explicit-semicolon controls,
normal execution, source identity and emitted-module reuse. The complete directly
affected switch and AST files pass36 reported TAP tests. A fresh child loads the
two retained modules plus newline-default/later-case modules and returns
[8,42,9,8,8,42,9,8] on reuse. Remaining Phase0 repairs and exact canonical24.2
admission are still required.

## Links

- Separator contract: [[terse-statement-separator-contract]].
- Resolved splitter gap: [[perl-newline-statement-separator-coverage-gap]].
- Owner: [[FUTURE-PARITY-BACKLOG]] `.1.6.1.2.1`.
