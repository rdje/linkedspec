---
id: perl-actionir-ast-switch-control-lowering
title: Perl switch/case/default statement controls lower from ActionIR AST nodes
answers:
  - "are Perl switch controls lowered from AST"
  - "which leaf moved switch control lowering to AST"
  - "do switch/case/default controls still use original source text"
  - "does Perl ActionIR AST lowering preserve switch stack behavior"
  - "does Perl reject duplicate defaults in attached switches"
  - "why did Perl empty case headers silently no-op"
  - "when does Perl validate attached switch branch syntax"
date: 2026-11-20
status: current
tags: [actionir, ast, perl-reference, control-flow, switch, lowering]
evidence: "PERL-ACTIONIR-AST-MIGRATION.4.4.3 changed ActionIR::ControlFlow so switch, case, default, endcase, and endswitch statements parse through LinkedSpec::ActionIR::AST before entering the existing switch lowerers. The bridge materializes switch source expressions, case match values, attached case/default bodies, parsed switch branch lists, and end markers from typed fields; attached control_switch nodes prefer parsed cases/default over generic body fallback. Focused t/actionir_ast_parser.t fake-source tests poison original text, fake fallback bodies, and AST source fields for attached and marker forms. Existing switch stack behavior, branch order, default-once semantics, and generated Perl shape remain stable."
reverify: "prove -Iperl t/attached_switch_validation.t t/actionir_ast_parser.t && perl tools/check_attached_switch_reference.pl"
---

`PERL-ACTIONIR-AST-MIGRATION.4.4.3` moves the switch-family structured-control
lowering path onto the Perl ActionIR AST bridge.

Covered statement forms:

- `switch(...)`
- `case(...)`
- `default` / `default()`
- `endcase` / `endcase()`
- `endswitch` / `endswitch()`

The parser already emits typed `control_switch`, `control_case`, `control_default`,
`control_endcase`, and `control_endswitch` nodes. `ControlFlow` now materializes trusted
control statements from those typed fields before reusing the existing switch stack
lowerers. Attached `control_switch` nodes use parsed `cases` and optional `default`
branch fields when available, so fake fallback bodies and `source` fields are not
authoritative.

The migration is behavior-preserving: switch sources are still evaluated once, cases keep
their existing branch order, only one default branch can run, and marker `endcase` /
`endswitch` still close the existing switch stack.

## November20 — complete attached-body structural validation

DART-STARTUP-READING.2.1.3 validates the complete body before the optional pure-branch
projection is extracted. The previous projection declined malformed/nonbranch lists,
then generic lowering could leave host-shaped duplicate defaults or convert invalid
case/default headers to unsupported-helper no-ops. Validation now raises the existing
`LinkedSpec::ActionIR::AST::Parser::Diagnostic` with `duplicate_switch_default` or
`invalid_switch_branch`, stage `action_parse`, and authored Unicode-scalar half-open
spans. AST and public substitution preserve the exact code/span; normal Get and source
emission refuse the invalid source before action execution. The CLI reports compilation
failure with no action effect or result on stdout.

The read-only validator tracks each nested marker switch's default independently,
walks nested branch/value/callable blocks for their own marker scopes, and rejects
unfinished nested marker switches. It does not invoke helpers or change dependency
resolution, AST fields, public signatures or generated formats. Existing valid ordinary
statement placement, marker/mixed bodies and first-match/default lowering are retained.

Six frozen negative groups were RED before implementation; an additional nested-block
group exposed three missing nested checks before recursion was added. Final regression10
groups pass; the unchanged24 AST compatibility groups also passed. The reference oracle
passes107 assertions. Exact scopes/recipes are the authored
`t/attached_switch_validation.t`, its26-case fixture input and
`tools/check_attached_switch_reference.pl`. A fresh process loads two actual emitted
files and returns `[8,42,8,42]` on reuse; normal file CLI acceptance/rejection passes.
Broad recurrence remains deferred under startup51.1 after the agreed repair set.

An extra proposed healthy control was not healthy before this repair: callable-literal
assignment inside an attached case remains raw host syntax. A HEAD74a parser-module
comparison confirms the independent gap. It is not counted as healthy regression proof;
P1 repair2.1.4 is next. Exact source, normal failure, distinguishing plain-assignment
control and bounded comparison producer are in
`docs/knowledge/perl-switch-callable-literal-gap.md`.
