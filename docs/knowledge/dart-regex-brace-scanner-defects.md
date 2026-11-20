---
id: dart-regex-brace-scanner-defects
title: Dart regex-brace boundaries across action parsing, rule collection and validation
answers:
  - "why does Dart accept a grouped regex alone but reject it in an attached if"
  - "why does Dart count a regex closing brace as an unmatched lifecycle brace"
  - "which tasks own Dart regex brace scanner repairs"
  - "does a programmatic Dart spec bypass regex brace validation failure"
date: 2026-11-20
status: outer collection and lifecycle validation repaired with focused checks; broader admission deferred
tags: [dart, actionir, regex, scanner, validation, startup, defect]
evidence: "DART-STARTUP-READING.2.2.2: source truncation/programmatic validation RED plus intermediate cross-rule RED; final56 focused tests PASS, including native/restored/generated-plan and an independently executed emitted library. File CLI examples/regex-brace-blocks.spec succeeds. Full51.1/54.3 remain deferred."
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 test/regex_brace_blocks_test.dart test/grouped_regex_operand_scanning_test.dart"
---

# Current bounded repair and historical baseline

DART2.2.2 repairs two independent failures. The source collector previously closed at
regex braces, while programmatic lifecycle code bypassing that collector still failed
balance validation. Both now use `actionBraceOffsets` in
`dart/lib/src/action/action_literal_scanner.dart`. The helper shares the existing
ActionIR regex-start decision with `action_parser.dart`; quotes, escapes and slash
state span physical lines. Numeric division calls remain calls. Source collection
retains the full block and its existing line/normalized-source contract, and leaves
recognized closing-line successors available. Validation rejects a close-before-open
prefix even if its net count would be zero.

An intermediate complete-text scan exposed a cross-rule regression: `Top:: I {
return(/(8,2)) }` followed by `Other: /}/` paired the division slash with the next
rule's opener, swallowed that rule, and failed the ordinary CLI. The first commit
attempt was stopped before landing. Its authored regression test observed one rule
instead of two. Collection now keeps the regex-first boundary when its complete
body parses; only an ambiguous, incomplete boundary searches earlier closes with
bounded `parseActionBlock`/raw-syntax diagnostics. Contract errors stay owned by
compilation. The CLI now returns4, and genuine multiline grouped-regex precedence
remains explicit. Both ordinary and cross-rule emitted modules execute independently
and retain distinct values on reuse. No complete historical working-tree replay is
claimed for this intermediate regression.

DART2.7 subsequently repairs literal whitespace in block-code normalization: only
outside-literal indentation is trimmed. Its compact/braced multiline String and
regex controls preserve meaningful spaces. The shared `actionLiteralEnd` reader
also serves parenthesis extraction; current coverage and commands are in
`docs/knowledge/dart-spec-lexical-boundary-defects.md`.

The authored `dart/test/regex_brace_blocks_test.dart` freezes the two independent RED
controls and covers explicit/shorthand and header/body forms, action/blind/bare edges,
nested grouped and whitespace-prefixed patterns, escaped delimiters/classes/quantifiers,
Unicode, LF/CRLF, multiline patterns/quotes, division and malformed blocks. Native,
SpecFile JSON restoration, generated-plan execution and a fresh emitted-library process
retain results on reuse. Blind-edge results remain arrays, while the tested action/bare
results remain scalar, matching independent quoted-pattern controls. The file CLI returns
`[true,true,true,true,false,4,"é🦀}"]` for `examples/regex-brace-blocks.spec`.

The focused selection adds standalone, typed source-location, spec parser and validator
compatibility:56 tests PASS. This is existing-syntax repair, with no public AST or emitted
format movement. Broad grouped-action inventory/admission remains DART2.2.1/54.3-owned;
full51.1 is deferred. Compound slash ambiguity outside this selection and other backends
are not admitted here. TYPE23.3.10.7 previously repaired complete grouped/whitespace
ActionIR classification. The September observations below are historical; their old
failure assertions do not describe current acceptance.

## Historical September9 observations

Two independent boundaries fail. The inner ActionIR parser accepts `/(})/`
as a regex with pattern `(})` in isolation. Inside
`if(true) { return(matches("}", /(})/)) }`, it returns `raw_perl` instead of
`control_if`. The `/}/`, `/(x)/` and quoted-pattern controls retain typed control
nodes. This is an action-parser failure before runtime matching.

`dart/lib/src/action/action_parser.dart:2523` classifies a slash followed by
`(` as not starting a regex. The delimiter walker at line 2019 consequently
counts the grouped regex's `}` as the attached block's closing delimiter;
complete-block recognition fails. The repair must preserve symbolic division
calls while distinguishing complete regex literals, not simply treat every
slash as regex syntax. `.2.2.1` owns that work and surrounding lexical controls.

A second probe builds a normal public `SpecFile` with a lifecycle `E` payload,
bypassing the outer `.spec` source collector. Normal compilation still rejects
both regex-brace patterns as one unmatched close. At
`dart/lib/src/validation/spec_validator.dart:356`, `_braceDepthDelta` tracks
quotes/escapes and braces but no regex state. `_checkBalancedLifecycleBlocks`
uses it on the lifecycle payload. `.2.2.2` owns this validator repair plus a
bounded audit of relevant outer collectors before claiming source-file coverage.
The validator excerpt at lines 322–398 is diagnostic reading only, not full-file
startup credit. No normal regex-brace runtime success is claimed while this gate fails.

| Input/control | Public ActionIR result | Programmatic spec result |
| --- | --- | --- |
| standalone `/(})/` | `regex`, no diagnostics | not executed as a spec |
| attached `matches("}", /}/)` | `control_if`, no diagnostics | unmatched close validation error |
| attached `matches("}", /(})/)` | `raw_perl` diagnostic | unmatched close validation error |
| attached `matches("x", /(x)/)` | `control_if`, no diagnostics | true |
| attached `matches("}", "(})")` | `control_if`, no diagnostics | true |

Each attached form is inside `if(true) { return(...) }`. The controls show
that the grouped pattern itself is supported when represented as a string and
that ordinary regex groups are supported. They do not prove all regex syntax,
outer-source collection, emitted carriers or other backends.

Existing startup `.54.1/.54.2` own the independently observed Perl/Rust outer
collector defects. `.54.3` remains the single broad public/recurrence closeout
and now coordinates the concrete Dart owners. These are pending repairs after
startup `.3/.4/.5`; the passing 55-test selection does not close them.

## Historical replay

Exact September public AST/programmatic-spec recipe remains in this path at Gitdc7b9950764bdf717b07de3429c7de9dd9336098. Its old raw-classifier results are historical; use current grouped_regex_operand_scanning_test.dart for repaired ordinary operands.

Related: [[dart-actionir-ast-parser]], [[dart-frontend-validation]],
[[rust-body-parser-lexical-boundary-defects]], [[bootstrap-conditional-regex-delimiters]].

## 2026-09-09 — authored-source outer collector now measured

Reading `DART-STARTUP-READING.1.12` completes the outer spec parser. Four additional
authored-source controls now establish that /}/ and /(})/ truncate lifecycle-I payloads
at the regex brace and retain Raw tails, causing ordinary validation failure. Ordinary
regex and quoted-brace twins execute true. `_consumeBlockFromRest` at spec_parser.dart:1092
calls the quote-aware but regex-unaware `_scanLineForBraces` at line 1381.
Existing .2.2.2 now owns this confirmed collector mechanism as well as lifecycle validation;
the earlier five-case evidence above remains unchanged and independently scoped.
[[dart-spec-lexical-boundary-defects]] preserves the exact new replay. This resolves the
earlier outer-source uncertainty for these two patterns, without emitted/other-backend proof.
