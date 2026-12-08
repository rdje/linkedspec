---
id: dart-repeated-and-group-outcomes
title: Dart repeated AND counts accepted groups independently of falsey or null group results
answers:
  - "why does repeated AND return only the first scalar in Dart"
  - "how does Dart repeated AND collect early returns and falsey group values"
  - "does Dart custom IT replace repeated AND default collection"
  - "does Dart repeated AND run EX or E at its maximum"
date: 2026-10-28
status: bounded39.2.2 repaired/targeted-checked; remaining ordinary minima blind collection and admission open
tags: [dart, and, repetition, returns, collection, minimum, recognition]
evidence: "dart-and-groups-intake.json.gz retains21 final authored sources39 inputs,3healthy18actualRED ->21pass, exact source/normalized/compiled/plan/emitted identity, reused21 fresh modules/consumer, group/structural/live guard75pass2owned-dormant and choice15-role compatibility."
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test test/repeated_and_group_results_test.dart test/sparse_and_structural_sequence_test.dart test/recognition_repetition_progress_test.dart test/repeated_action_result_contract_test.dart"
---

Repeated AND acode uses a private _AndGroupReturn for action-edge returns.
_executeRegexRule catches it as one accepted group, skips remaining structural
slots/post-return LE and finalizes/counts once before resetting required steps.
Lifecycle _ActionReturn remains the whole-rule channel. Group acceptance is
independent of null/false/zero/empty payloads; nested arrays remain one value.
A complete nonreturning group contributes[]. Incomplete groups append nothing,
preserve consumed cursor, and below-minimum AND-acode returns null/matchedfalse.
Custom authored IT replaces default push; its return exits the whole rule.
Choice's ADR0048 collector and no-action generic minimum paths are separate.

`SESSION-STARTUP-READING.27.2.10.7.1` applies the repeated-regex maximum
route to ordered groups. The old Dart guard restricted maximum completion to
choice rules. On `xyxy`, an explicit `EX` in `AND{1,2}` returned `["EX",4]`.
It also returned `["EX",0]` at a zero maximum. Both now enter `E`. Input `xy`
still reaches `EX` when the next group cannot match. A non-null explicit `E`
return at a zero maximum reports a match at cursor 0 with no slot selections.

Early and normal group completion reach the same existing recognition progress
guard before IT/max/ordinary zero termination. The former early-action start
parameter is removed. Ordinary zero-width one-group returns[0]; recognition
still rejects no progress. All24 guard raw source/artifact records are unchanged;
three positive/ordinary AND expectations deliberately change scalar to array.

21 final sources39 input rows distinguish18 actual baseline failures and three
healthy I/LS/LE lifecycle returns. Native/restored/generated-plan and the same21
emitted modules/consumer agree after repair; raw source, normalized, compiled,
plan and emitted bytes stay identical. Combined group/structural/live guard
75pass2owned-dormant; repeated-choice three tests15 roles and fatal changed
analysis pass. Fresh API values are checked; fresh matched/cursor are not claimed.

An initial fixture used unsupported value-method 0.return() instead of the
action-edge suffix -> Value[0] .return(0). Original invalid epochs are retained
without product RED credit; corrected source replays baseline RED, then its
same emitted module passes fixed runtime. A preparer name mismatch stopped
before writing guard expectations; corrected producer/epochs are retained.
Compiler/emitter/matching/recognition authority and public schemas do not change.
Rebuild runtime with existing generated source/plans. Remaining ordinary minima
39.2.3 and implicit blind collection.4 precede peer work/full admission.
