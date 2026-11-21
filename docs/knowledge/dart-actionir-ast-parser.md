---
id: dart-actionir-ast-parser
title: Dart parses helper/action source into typed ActionIR AST nodes
answers:
  - does Dart parse helper action code into AST
  - where is the Dart ActionIR AST parser
  - what Dart ActionIR nodes exist
  - does Dart parse receiver chains
  - does Dart parse attached control flow
  - does Dart use text to AST for helper code
  - does Dart support punctuation light zero argument calls
  - can Dart receiver methods omit final parentheses
  - is bare next a statement or variable in Dart
date: 2026-07-13
status: current
tags: [dart, actionir, ast, parser, text-to-ast]
evidence: "DART-BACKEND-PARITY.3.1 adds dart/lib/src/action/action_ast.dart, dart/lib/src/action/action_parser.dart, and test/action_ast_parser_test.dart. The parser entrypoints parseActionBlock/parseActionStatement/parseActionExpression cover calls, positional and keyword args, literals, variables, indexed/nested access, array/hash literals, scalar/array/hash/nested assignments, block values, attached controls, receiver chains, trailing block args, value-drop statements, and structural raw_perl fallback. FUTURE-PARITY-BACKLOG.16.4 adds exact statement-context bare next and final-only bare receiver normalization, with equal typed ASTs and unchanged exclusions proved by punctuation_light_zero_arg_contract_test.dart."
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test test/action_ast_parser_test[.]dart test/punctuation_light_zero_arg_contract_test.dart && bash ../tools/run_dart_project_data.sh analyze --fatal-infos --fatal-warnings"
---

Dart helper/action text now has a typed ActionIR parser seam:
`dart/lib/src/action/action_parser.dart`. Its public entrypoints are
`parseActionBlock(...)`, `parseActionStatement(...)`, and
`parseActionExpression(...)`; the node model lives in
`dart/lib/src/action/action_ast.dart`.

The parser produces structural nodes for action blocks, standalone value-drop
statements, calls, positional and keyword arguments, primitive literals, regex
literals, variables, indexed and nested access, array/hash shape literals,
scalar assignment, array append, hash-index assignment, nested-access assignment,
expression-valued blocks, receiver-dot fluent chains, trailing block arguments,
and attached `if`/`when`/`elseif`/`else`/`otherwise`, `while`, and
`switch`/`case`/`default` controls.

The punctuation-light seam is deliberately contextual. Exact bare `next` becomes a zero-argument call only when
parsed as a complete statement; expression/value-position `next` remains a variable. A generic bare receiver
identifier becomes the existing empty-argument fluent call only in the final chain segment. Intermediate receiver
segments, condition headers, general calls, and trailing-block receivers retain their parenthesized grammar.

Unsupported expressions stay as explicit `raw_perl` nodes. This preserves the
frontend shape for diagnostics without doing text-to-text rewriting or host-code
fallback. Canonical helper-family mapping is now owned by
[[dart-actionir-contract-resolver]]. Later `DART-BACKEND-PARITY` leaves have
since added compiled-spec construction and the first runtime interpreter layers.

## Initial parser reading — 2026-09-09

DART-STARTUP-READING.1.3 reads parser lines 1–998. Dispatch tries assignment,
receiver mutation and fluent chains before grouped/literal/shape/control/call/
access alternatives. Unsupported text remains an explicit raw node.
Exact `{|` selects callable-literal parsing before hash/eager-block classification.
Ordinary `_span` retains the parser's UTF-16 offsets unless character mode is
enabled; callable literal/body bounds explicitly use Unicode-character conversion,
and nested-write segment parsing enables character spans. Do not generalize
those conversions to every ActionIR node or runtime register.

Attached-switch extraction is not complete body validation: the confirmed
omission/default-replacement finding and its gated repair owners are in
[[dart-attached-switch-body-omission]]. The 45 selected existing tests pass;
that does not validate the newly exposed malformed-body cases.

## Parser continuation reading — 2026-09-09

DART-STARTUP-READING.1.4 reads lines 999–2498. Exact scalar assignments own
the private parse_job/dispatch_span nodes. Staged options require literal,
closed, unique keys; accepted result/failure policies constrain the target,
capabilities are unique/sorted, and nonempty cat plans flatten in source order.
The reserved map_leaves! parser requires one bare addressable receiver, empty
parentheses and an immediate callback; continuations are ordinary parenthesized
calls. Callback/continuation nodes use explicit Unicode-character spans.
These are parsing boundaries; runtime guarantees remain in the mutation and
staged-provenance facts.

Contextual candidates keep the containing body span while reparsing their
body AST from local source. Signatures reject invalid/reserved/duplicate
parameters and nonfinal rest parameters. Scanner helpers retain quote/regex
and delimiter state when splitting statements, arguments and fluent segments.
The scope ends inside quoted/regex consumption, before the final scanner tail.
All 79 selected tests pass; attached-switch repair remains separately pending.

Related facts: [[text-to-ast-backend-doctrine]],
[[perl-actionir-ast-parser-seam]], [[dart-backend-interpreter-first-plan]],
[[dart-actionir-contract-resolver]], [[dart-runtime-value-control-tree-helpers]],
[[dart-backend-scaffold-package]].

## Historical task record .1.4 — routed 2026-11-21

Exact authored narrative from `DART-STARTUP-READING.1.4` at
`c8a667576949e51c5aaf8de082ebc44b1e7adadf`; routed for required task capacity.
Historical reading/defect/test boundaries are unchanged; no rerun is implied.

```text
  Comprehension: Scalar/append/nested assignment lowering; exclusive parse_job/dispatch_span carriers; bang-only bare-receiver mutation with immediate callback and ordinary parenthesized continuation; contextual codeblock candidates; strict literal staged options and flattened provenance; fixed/rest signatures; quote/regex-aware delimiter, statement, CSV and fluent scanners. The quoted/regex scanner ends mid-function at line 2498; .1.5 owns its tail. Existing mutation, staged and callable facts remain canonical.
  Findings: No additional confirmed defect. Attached-switch omission/default replacement remains pending under .2.1; this passing test selection does not close it.
  Verification: Physically read all 1,500 scoped lines in five untruncated 300-line windows, 42,924 baseline-identical bytes with pinned digest unchanged. All 79 selected existing tests pass, including their covered generated/emitted routes. Exact proof remains limited to those tests; no whole parser/scanner completion is claimed before .1.5. Workflow, retention and rendered-book results belong to this commit.
```

## Historical task record .1.5 — routed 2026-11-21

Exact authored narrative from `DART-STARTUP-READING.1.5` at
`c8a667576949e51c5aaf8de082ebc44b1e7adadf`; routed for required task capacity.
Historical reading/defect/test boundaries are unchanged; no rerun is implied.

```text
  Comprehension: Complete parser scanner tail; metadata-owned final-codeblock normalization, including structural normalization within retained callable bodies; immutable ordered one-name function registry, fixed/variadic matching and descriptor versions; SpecFile/function/staged-job/rule/mode/body/edge JSON shapes. SourceSpan line fields, staged offsets and ActionIR offsets remain distinct. Spec AST helper decoding ends inside optional-integer handling at line 880; .1.6 owns its remainder.
  Findings: Grouped regex-brace action scanning and lifecycle balance failures are confirmed by five controlled probes. DART-STARTUP-READING.2.2.1/.2.2.2 own fixes after startup .3/.4/.5; startup .54.3 coordinates existing cross-backend closeout. Exact source mechanism and reproduction live in docs/knowledge/dart-regex-brace-scanner-defects.md. Switch repair .2.1 remains pending.
  Verification: Physically read all four declared ranges, 1,500 fragments / 42,210 baseline-identical bytes with pinned digest unchanged. All 55 selected tests pass. Standalone /(})/ remains a regex, its attached-if use becomes raw_perl, and programmatic SpecFile validation rejects both /}/ and /(})/ as unmatched close; ordinary-group and quoted-pattern controls execute true. The validator excerpt is diagnostic reading only; no outer collector, emitted or other-backend outcome is inferred. Workflow/retention/book proof belongs to this commit.
```
