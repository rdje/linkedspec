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
  - "does endcase after an attached branch work in Perl"
  - "can Perl switch case operands be eager value blocks"
  - "does Perl marker default remain fallback before later cases"
  - "how are rule returns preserved through early default switches"
  - "can public event spans choose a complete switch replacement"
date: 2026-11-23
status: current
tags: [actionir, ast, perl-reference, control-flow, switch, lowering]
evidence: "PERL-ACTIONIR-AST-MIGRATION.4.4.3 changed ActionIR::ControlFlow so switch, case, default, endcase, and endswitch statements parse through LinkedSpec::ActionIR::AST before entering the existing switch lowerers. The bridge materializes switch source expressions, case match values, attached case/default bodies, parsed switch branch lists, and end markers from typed fields; attached control_switch nodes prefer parsed cases/default over generic body fallback. Focused t/actionir_ast_parser.t fake-source tests poison original text, fake fallback bodies, and AST source fields for attached and marker forms. Existing switch stack behavior, branch order, default-once semantics, and generated Perl shape remain stable."
reverify: "prove -Iperl t/mixed_marker_control_perl.t t/attached_switch_validation.t t/actionir_ast_parser.t"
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

## November23 — explicit endcase after an attached marker case

A new proposed healthy comparison in typed-switch2.9.3.2.1 exposes an existing
ordinary rule-marker defect: the explicit endcase after an attached case remains
a raw call and Get reports runtime_handler/rule_handler_eval with undefined
LinkedSpec::SpecEntry::endcase. ControlFlow::_lower_endcase_flow_statement returns
undef when open_case is false; the attached case already cleared that state.
RewritePipeline treats that result as no rewrite and leaves the DSL call in host
source. This is distinct from the repaired newline-terminator gap.

P1 owner DART-STARTUP-READING.2.9.3.2.2 repairs it immediately after the current
typed-value leaf, alongside ordinary marker fallback/eager operands. Authored
inputs and literal expectations are retained in
`t/fixtures/mixed_marker_control_perl.json`: a portable attached-case/endcase
source expects7; the original outside-policy source expects Perl's legacy11.
FUTURE5 still owns cross-backend outside-statement normalization. The current
typed value compiler already handles the corresponding closing boundary.

The failed fresh batch stops at that legacy source; it does not establish fresh
proof for later rows. Current typed-switch verification uses the independently
healthy plain-case/endcase equivalent and keeps the failing original with its
repair owner. Neither its expected value nor the shared Dart fixture is changed.


## November23 — marker operands and explicit branch boundaries

DART-STARTUP-READING.2.9.3.2.2.1 repairs the retained closer defect and the
original marker_lazy_case_effects source. The public lowering probe previously
left endcase() raw after an attached case, and emitted eager case bodies as
host-shaped brace expressions. The selector already used the value-block path.

ControlFlow::_lower_endcase_flow_statement now emits an empty statement when an
active switch has no open guard, including after an attached case/default.
Closing an open plain branch still emits its closing brace; a marker without a
switch still declines through the original rejection path. No context key,
public event field, source-coordinate authority or switch-state shape changes.
The closed-marker native return intentionally changes from undef to semicolon;
the historical factory observation remains a historical observation.

ControlFlow::_lower_switch_case_value_expr routes a leading brace through the
existing control value lowerer. Ordinary labels/composite operands keep their
original dependency route, and regex operands retain their match mode. Reached
blocks execute eagerly with local returns; first-match guards skip later
operands. Rule returns, nested switches and the existing outside-branch policy
retain their boundaries. No closure or format capability is added.

The authored producer is t/mixed_marker_control_perl.t. It retains both exact
peer sources/values, the unchanged shared lazy-effects source with only the
explicit-action adapter, ten authored controls and two exact public book fences.
Initial thirteen of twenty-one top-level checks fail: twelve native groups and
the incomplete/aborted fresh batch. Nine modules emit, but its first module fails;
no fresh-row result is claimed for that RED. After repair all twenty-one checks
pass: fifteen native sources twice and every actual emitted module in a fresh
child twice, exact values/source identities and quiet stderr. Direct switch/AST checks pass36. The initial three-file direct run has exactly
four failures among1677 checks, all intentional warm/cold scalar/list closed-marker
results. The factory test now checks the original undef observations, copies only
those four result expectations to semicolon, and preserves every other field and
the historical data. The corrected factory run passes1647, including exact
population and original-observation immutability. Regenerate with:

```sh
prove -Iperl t/mixed_marker_control_perl.t
prove -Iperl t/attached_switch_validation.t t/actionir_ast_parser.t t/actionir_control_switch_capture.t
```

Early-default fallback remains sibling2.9.3.2.2.2; complete33-source reconciliation
remains3.3, and canonical CI registration/public admission remains2.9.2.
Generated modules, manifests and proof logs stay ignored on this repository volume.


## Early-default activation — November23

Sibling3.2.2.2 activates from clean ba1294242 after actual normal52910 exit0,
all11/post-pointer/brief0/clean. The parent Goal/Acceptance stays intact.
Root grouping must retain normal rule statement lowering. The value compiler's
local-return normalizer is a different contract and is not a replacement for it.
A read-only public Get/call_spec_handler_subst probe confirms healthy controls:
return(Top,7,8) and a selected ordinary marker branch both return ["?Top:",7,8]
and emit the existing tagged array; return_undef(Top) returns null; an eager
value return inside a selected branch leaves the rule running and returns
["continued",7]. The exact four authored bodies are retained by the regression producer.
This is a normal-rule compatibility requirement, not adoption of new syntax.
Ordinary diagnostic/action helpers must retain their existing statement path too.
Actual SourceOrigins header/terminator events must authorize complete replacement
ranges; descriptive AST/public spans cannot choose or extend those ranges.


## Implemented early-default repair and focused proof — November23

ControlFlow groups same-depth attached and plain branch inputs, keeping nested
marker if/switch boundaries and Perl's existing ordinary-statement placement.
Each branch uses the normal case/default statement compiler with independent
compile-time branch state and the same runtime selector/hit pair. Bodies compile
in authored order. Only emission of default waits until after the last case and
before the later ordinary tail. This preserves once-only/lazy operands, first
match, all normal statement helpers and tagged/multiple-payload rule returns.
Eager operand/value returns keep their existing local boundary. Nested branch
lists and mixed attached outer bodies use the same range handling. Inline
composites retain their existing contract; no new syntax or capture is added.

RewritePipeline bounds each complete replacement by actual original header and
terminator events from SourceOrigins. AST nodes classify marker versus attached
or inline syntax; descriptive spans cannot choose or extend a replacement.
Grouping is acknowledged only on success. The original interval must still map
contiguously, consumed original events are skipped, and public canonical records
remain unchanged. An unlocated legacy residual conservatively leaves the old
continuation path. The existing terminator normalizer validates closing arity
before it can be consumed. No SourceEmissions permission or public format moves.

The first expanded run fails25/52:23 native groups, an incomplete/aborted fresh
batch and an observer that did not attach through Get's normalized action text.
The corrected direct public call_spec_handler_subst observer passes while the
same23 native groups and fresh batch fail24/52. No authority RED is claimed for
that instrument error. First implementation passes52 with42 native/fresh sources.
The final producer adds a qualified-header source, an unlocated residual control
and paired invalid-closing controls; all55 checks pass. All43 native sources and
actual emitted modules execute twice, with exact IDs/values and quiet fresh
stderr. Four exact marker/fallback book fences execute. Misleading public spans
leave generated code unchanged; the unlocated residual cannot borrow them, and
invalid closing arity retains the normal rejection stage.

All five directly affected switch/AST/factory/original-span/source-emission files
pass1754 assertions. Production bytes are unchanged between that run and final55.
The authored producer remains t/mixed_marker_control_perl.t; its three selected
shared sources, original two peer inputs, independent controls and four book
fences retain literal expectations. Regenerate the direct proof with:

```sh
prove -Iperl t/attached_switch_validation.t t/actionir_ast_parser.t t/actionir_control_switch_capture.t t/primary_rewrite_source_locations.t t/actionir_source_emissions.t
```

Only exact closed1.28 reading narratives additionally route for required task
capacity. The existing source-preservation fence now checks eight complete
records/twenty-four verbatim fields and corruption controls, all original
Goal/Acceptance fields and unchanged limits. Full33-source reconciliation3.3,
function-MVP diagnostics and canonical/public2.9.2 remain open. Keep every output
ignored on the repository volume; retain authored sources and recipes instead.


Original33 focused reconciliation3.3 now passes183 checks in the three mixed-control producers, including117 expanded marker checks,73 native/fresh positives twice, the retained function-MVP boundary, guards2 and book8. Exact scope/corrected prior repeat shorthand: [[dart-mixed-control-value-block-gap]]. Canonical/public2.9.2 and formal ancestor closeout remain separate.
