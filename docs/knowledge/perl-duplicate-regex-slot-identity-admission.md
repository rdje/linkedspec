---
id: perl-duplicate-regex-slot-identity-admission
title: "Perl preserves compiled regex slot identity in ordered and choice handlers"
answers:
  - "how did Perl fix duplicate regex slot identity"
  - "what is LinkedRE match_slot"
  - "why does generated source contain dependency_slot_map"
  - "why did an emitted Perl sparse choice report the wrong regex slot"
  - "how does Perl preserve a positive selector in an unflagged repeated choice"
  - "how does Perl admit structural child regex events to its semantic index"
  - "how does a positive selector control a single Perl choice"
  - "how are duplicate regex slot selections traced in Perl"
  - "why did cross-target AND use the default handler"
  - "where are regex slot match captures snapshotted"
date: 2026-07-20
status: confirmed; Perl reference admitted by FUTURE-PARITY-BACKLOG.9.1.8.1.2
tags: [perl, regex, slot-identity, and, repetition, generated-source, trace, diagnostics, FUTURE-PARITY-BACKLOG]
evidence: "LinkedRE::match_slot receives one compiled required row and returns that row's dispatch index, target_rule, and regex_index after matching under the rule cursor policy. HandlerVariantEmitter uses it for AND_SINGLE_ACODE and AND_ACODE sequence steps, asserts identity, and leaves LinkedRE::or choice behavior unchanged. Match text, positional captures, and named captures are snapshotted inside the successful regex branch because Perl match variables are dynamically scoped. SpecEntry builds cross-target AND action sequences from dependency-row count rather than local-regex count. Generated-source v2 embeds dependency_slot_map while plan rows remain exactly {label,family}. Trace serializes regex_slot_selected selection_role/target_rule/regex_index. The 12-role Perl consumer passes all five neutral fixtures plus loaded, descriptor, emitted/generated, trace, and both portable diagnostics."
reverify: "prove -Iperl t/duplicate_regex_slot_identity_perl_contract.t t/default_finalization.t t/semantic_index_perl_runtime_observation.t t/inter_match_gap_capture_perl_contract.t"
---

The implementation keeps ordered execution and choice execution separate.
Ordered AND handlers already know the required structural row and call
`LinkedRE::match_slot` with only that compiled regex. OR/default handlers still
call the combined matcher so earliest-start and first-authored priority remain
unchanged.

Live descriptors resolve required rows through `dependency_refs` and the target
rule's regex array. Standalone generated source cannot carry those hashes inside
its callable `spec` table, so it embeds equivalent rows in
`dependency_slot_map`. That payload is execution state, not a public generated
plan field; v2 plan rows remain `{label, family}`.

Cross-target indexed action edges have zero local regexes on the enclosing rule.
Their compiled dependency rows are nevertheless the AND sequence. Counting
those rows when building handler variants aligns emitted behavior with the
already-selected `AND_ACODE` metadata.
Run `bash tools/run_python_project_data.sh tools/check_duplicate_regex_slot_identity_contract.py`
for the neutral contract and fixture checks.

## December 9 sparse choice and positive child entry

`LinkedRE::or` returns the position of the selected action in choice order.
The emitted slot map keeps that order for Default, single and repeated choice,
including gap capture. It expands sparse local rows for ordered handlers.
On `b`, the sole action for `Top[second]` sees slot 1 in both native and
emitted execution. `JULIA-STARTUP-READING.2.16.11.2.4` owns this repair.

Perl repeated choice uses a positive caller selector for its first attempt,
including when the child captures gaps. Later attempts use the choice plan. The semantic index admits
a genuine structural match from the positive entry or from a local-only
catalogue and rejects selections when the maximum is zero. See
[[rust-semantic-runtime-observation]] for the cross-runtime observations.

Perl single-choice bodies share that exact slot matcher under
`JULIA-STARTUP-READING.2.16.11.2.3`. A pinned hit uses only its action or
structural event and reaches an authored `E` when execution falls through.
A pinned miss retains `LX` and `E` authority. The ordinary `LX` action-zero
fallback remains available when the caller provides no positive selector.

Related: [[duplicate-regex-slot-identity-contract]],
[[duplicate-regex-slot-identity-cross-backend-audit]],
[[rule-local-cursor-and-bare-edge-contract]], and
[[FUTURE-PARITY-BACKLOG]].
