---
id: perl-recognition-repetition-owner-flow
title: Perl REP owner checks preserve iteration returns and bound-dependent exits
answers:
  - how does Perl validate recognition transactions in REP handlers
  - does a return in a repeated AND action exit the whole handler
  - can a Perl REP EX hook authorize its maximum E path
  - why did a transaction created in an action fail in a later lifecycle hook
  - how does recognition owner analysis handle very large repetition bounds
  - when do LS and LE run in Perl repeated AND and where do they return
  - why does regex-adjacent IT run before a Perl repeated AND group completes
date: 2026-11-21
status: focused implementation/carriers; broader3.2/51.1 remains open
tags: [perl, recognition, repetition, HandlerIR, lifecycle, scope]
evidence: "DART-STARTUP-READING.2.4.4.2.2.2 owns the four selected REP templates, bound-dependent owner paths and dedicated rule-local bindings. Authored consumer: t/recognition_rep_handler_effects.t; final results are recorded in the task leaf."
reverify:
  - "bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/recognition_rep_handler_effects.t t/recognition_handler_effects.t t/recognition_owner_effects.t t/recognition_nested_effects.t t/recognition_transaction_perl_contract.t t/recursive_observation_perl_contract.t t/trace_ruleir_planning.t"
---

Carrier4.3 now passes9 composed Get/file-CLI/emission groups, with14 generated-source
contract groups, syntax and exact book-source agreement. Three fresh modules are
reused twice; [[perl-recognition-effect-carriers]] owns the recipe and limits.

## Selected iteration and exit structure

RecognitionHandlerFlow now builds the four REP shapes from the private actual
HandlerIR collected by SpecEntry. The authored AST units remain the only user
payloads; no lowered Perl string is parsed to recover their control flow.

REP_ACODE matches a choice, executes LS/action/LE, then IT. Its action returns
are rewritten to assignments by the existing emitter, so following statements
remain executable. A satisfied miss executes EX; a below-minimum miss exits
without EX. LX is not an executed phase of this shape.

`.27.2.10.3` connects a satisfied miss through authored `EX` to `E` for a
rule that has `E`. A return inside `EX` still leaves the rule. For this
shape a zero maximum goes directly to `E`. The ordinary live-cursor cutoff
after `IT` has the same continuations as the graph's miss at that count.
A below-minimum miss clears the recognition acceptance of earlier slots.

`.27.2.10.4.1` applies the same exhaustion and progress exits to a rule
without `E`. An `EX` fallthrough completes without selecting action zero.
The original flow let the fallback execute a second recognition rollback
after `EX` had closed the token. A maximum of zero reaches the empty
collection without entering `LS`, the action, `LE`, or `IT`. A fixture with
forbidden work in that unreachable action now admits and returns `[]` in
native and fresh emitted execution.

REP_AND_ACODE executes ordered required slots, including sparse dispatch. An
authored return exits the iteration coderef with its match flag still set; it
does not skip outer IT or finalization. A real slot miss clears that flag and
uses the outer minimum/EX branch. `.27.2.10.5` takes a satisfied `EX`
fallthrough to `E` and skips the group at a zero maximum. Its selected
graph models both routes. `JULIA-STARTUP-READING.2.16.10` owns the separate
LX omission.

`.27.2.10.6` restores authored rule-level LS and LE, originally omitted by
`_build_rep_and_acode_variant`. LS runs before each group attempt, with
the previously selected captures. LE runs after each matched slot whose
action falls through. A slot in a partial group can run LE while the
group remains ineligible for IT. Dart and Julia produce the same order in
the distinguishing `xy`, `xyx` and `xyxy` controls.

LS returns directly from the rule. The ordered worker marks an actual LE
return so the outer rule returns that exact value, including zero and null.
An edge return leaves the mark clear and continues to IT. Recognition
analysis checks the same return targets. Zero maximum skips LS entirely.
The ordinary progress guard also runs when LS uses `next()`.

The book-example replay also found a separate placement defect. With `IT`
immediately after the final regex, `LinkedSpec::Get` reports one synthetic
action for `Top[0]` and no authored edges. On `xy`, this runs IT at cursor 1
before LE for `x`, although the hook is written after `/y/`. `RuleIR.pm`
lowered the adjacent lifecycle into an action. With two authored actions,
the synthetic step made the same input fail at cursor 1. A local prefix IT
with no E selected no slot and returned `0` at cursor 0.

`.27.2.10.8` keeps IT at rule scope in both placements and selects the
ordered local matcher when IT is the only hook. On `xyx`, IT runs for the
completed `xy` group only. An explicit IT return on `xyxy` can end the rule
at cursor 2 without E. The descriptor and emitted parser record the slot
sequence and authored actions.

REP_BCODE and REP_AND_BCODE retain exact BCALL order, last-body duplicate-target
dispatch, implicit compiler calls and iteration-local returns. An OR group
misses after all candidates fail; an AND group misses at its first failed step.
The built REP IR does not carry authored LX/LS/LE. Blind templates also have
their existing zero-progress minimum/EX branch, after the unchanged runtime
progress assertion. The static view conservatively includes matcher/progress
outcomes; it does not infer success from fixture input or replace runtime guards.
Exception/unwind repair remains with its existing owner40.

All four increment accepted iterations before IT. Repeated regex choice and
ordered action repetition check the bound before entry, then test it again
after IT. Ordinary ordered repetition stops after a group with no cursor
progress. Recognition keeps its typed progress rejection before IT. Blind
templates retain their existing progress handling and exit routes.

## Bounded finite-state analysis

The existing four token states propagate through each iteration graph. Function
returns normally reach the handler exit; inner group returns instead reach the
outer iteration continuation. Local value-block returns remain local. Every
normal analyzed handler exit must be unallocated or terminal. Dedicated bindings
are allowed; ordinary effects while active still use the closed recursive
classifier, including implicit blind calls.

The loop counter is independent of token state. The analyzer evaluates incoming
state sets until one repeats within the same minimum region. It can then skip
whole state-set cycles up to the next minimum/maximum boundary. It retains
already observed exits, evaluates the boundary itself and keeps the final E
path separate. Thus a bound of a billion does not require a billion compiler
iterations, and a finite one-iteration program is not treated as an arbitrary
cycle. The exact-large-bound control makes EX unreachable: minimum and maximum
are equal, so below-minimum misses exit directly and reaching the maximum uses E.

## Repaired rule-local binding scope

A normal Get/handler dump established a real producer defect during this leaf.
For AND{0,1}, an action containing checkpoint/attempt/return followed by an IT
rollback compiled, then threw recognition_token_expected on input xp. The dump
placed `my $tx` and `my $matched` inside the action's dispatch arm, while IT
referred to different outer bindings. An ordered later-slot control reproduced
the same loss. This is now fixed, not merely logged.

During rule emission, Contracts records the dedicated token, match-result and
commit-result names in a dynamically local compilation collector. Their exact
intrinsic lowering emits assignments; EmitContext declares each collected name
once in the existing rule preamble. Those variables are now per-invocation
lexicals visible across action arms, iteration coderefs and later hooks. Direct
standalone lowering retains its prior declaration form outside that collector.
No general variable journal, token serialization, descriptor field or runtime
authority is added. The consumer checks both rollback and commit-result paths,
including a non-REP action-to-LE control and fresh emitted execution.

Two initial fixtures required correction using actual tools. A source LS placed
before its edge was collected as an action slot, as shown by the captured IR;
the maximum0 negative now puts its transaction in the actual action. A child
with an action matching its own local regex attempted that regex twice under
recognize_once: attempt_static first consumes the local pattern, then the child
action matcher tried it again. Probe uses a header I result after the intrinsic
pre-match; ordinary blind Worker uses its own action matcher to advance. The
dedicated-result control asserts both matched1 and payload7 so this distinction
cannot be hidden by an unused boolean. These are fixture corrections, not new
runtime fixes or exceptions to the selected-IR authority.

## Focused proof and historical replay

The consumer covers all four actual tags before invoking positives, minimum
failure, satisfied miss, maximum, maximum0 body admission, large bounds, sparse
ordered slots, return rewriting/locality, unused hooks, active IT work, EX
fallthrough, and normal/fresh emitted results. Compile-negative cases never
execute. Existing handler/owner/operand/transaction/observation/planning
consumers remain the direct-dependent selection. Full Phase0, portable
admission and canonical CI remain deferred3.2/51.1.

To reproduce the original-module comparison, use the recipe in
[[perl-recognition-selected-handler-flow]], substituting base279d25b1b and
consumer t/recognition_rep_handler_effects.t. Overlay exactly these five files:
ActionIR/Contracts.pm, RecognitionHandlerFlow.pm, RecognitionOwnerEffects.pm,
RecognitionTransactionPolicy.pm and RuleIR/EmitContext.pm. Preload them in that
order and verify each canonical INC path before running the current consumer.
Remaining dependencies/runtime come from the current checkout. This is a finite
module comparison, not a complete historical environment; missing Git objects
make historical replay unavailable. Outputs/overlays stay ignored and local.

## Existing literal rewrite repair remains deferred

Final review reverified the existing SESSION-STARTUP-READING.14.1/.14.2 finding,
not a new task or priority. `Top::OR{1}` with `/x/ -> Top[0] {
return("return foo") }` returns `[" = foo"]` for x. The ordinary substitution
probe retains `return "return foo"`; independently emitted source contains
`$Top = "$Top = foo"`. The emitter's existing global return replacement changes
quoted data after lowering. The original canonical record is
[[perl-and-icode-literal-and-state-corruption]], including its separate internal
result-slot scope issue. This leaf repairs dedicated transaction slots only.
A verified workaround initializes `text="return foo"` in header I and uses
`return(text)` in the action, yielding `["return foo"]`. No new literal rewrite,
internal result-slot fix, or historical owner closure is claimed here. Those
repairs keep their existing deferral under director24.
