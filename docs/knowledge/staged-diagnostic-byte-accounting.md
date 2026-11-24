---
id: staged-diagnostic-byte-accounting
title: Shared staged diagnostic byte accounting needs an explicit unrepresentable-sentinel rule
answers:
  - "what does max_diagnostic_bytes count"
  - "what happens when a staged truncation sentinel cannot fit"
  - "which task owns shared staged diagnostic byte accounting"
date: 2026-11-24
status: private-API audit complete; director selects hard cap; formal adoption and runtime repairs pending
tags: [staged-parsing, diagnostics, budgets, contract, DART-STARTUP-READING]
evidence: "DART-STARTUP-READING.2.17.1.1: 11 authored cases on Perl/Rust/Dart/Julia/PUC Lua/LuaJIT, 66 observations and42 independent byte-cap RED controls; no runtime repair or new policy adopted."
reverify: "bash tools/probe_staged_diagnostic_bytes.sh; check RAM headroom first. Outputs remain ignored under .linkedspec-data/staged-diagnostic-accounting/."
---

# Audit boundary and existing authority

ADR0088 decision5/6 and the neutral staged contract require narrowing resource
authority and exact failure policies. keep_text retains a sidecar diagnostic;
diagnostic_node retains a detached node as well. The truncation diagnostic has
five required context keys: code, phase, stage_chain, job_id, maximum_bytes.
The contract's bounds statement does not by itself define whether a byte charge
covers one logical record, retained copies, list wrappers or thrown errors.

The existing [[dart-staged-resource-boundary-gaps]],
[[julia-staged-diagnostic-byte-boundaries]] and
[[lua-staged-completion-reading-and-boundary-gaps]] retain their exact dated
private-API observations and original inputs. Repeated current-looking copies
are not new runtime evidence.

Source inspection at this activation finds the same one-pass shape in Perl
StagedASTEnrichment::_bounded_diagnostic, Rust staged_ast_enrichment::bounded_diagnostic
and Dart _boundedDiagnostic: compute the effective minimum, measure the original,
replace it with the required sentinel if oversized, measure that sentinel, then
clamp/debit the remaining counter without checking its new size again. Perl also
shows retained copies in the diagnostic list, sidecar and diagnostic_node branch.
These were source observations at activation; the current API audit below now
checks accepted tiny configurations, retained/copy bytes and exception behavior.

Any interpretation requiring both a full five-key retained record and a one-byte
hard record ceiling is unsatisfiable. This audit must distinguish that conditional
conflict from a chosen public rule. It adopts no free-metadata exemption, field
omission, failure-policy override, new schema or backend repair. Decision2.17.1.2
settles the proposal only after the evidence and any genuine authority conflict
are explicit; backend implementation/carrier owners remain separate.

## Current bounded audit — November24

Activation c2aacd954; the claim record pins the actual authored instruments,
fixture, directly used runtime authorities, source helpers and build/dependency
recipes. This is the private frozen-callback recursive API, not a new authored,
native-parser, reconstructed or emitted-carrier admission. All six commands and
the independent verifier exit0. That means the audit succeeds; the byte-cap
controls below remain RED and no runtime is repaired by this leaf.

The shared authored fixture retains the exact original seven allowance/marker
pairs: (0,1), (1,1), (64,1), (256,1), (4096,1), (64,2), (4096,2). It adds one
entry-narrowing, diagnostic_node, fail and one-ancestor lineage case. Callback
failure detail is1024 ASCII x characters. The four logical-marker implementations
use identical marker inputs; Perl uses its required opaque native constructor
with a real source authority. That distinction is retained, not normalized away.

| Case | Rust/Dart/Julia/PUC Lua/LuaJIT record bytes | Perl record bytes | Remaining caller bytes |
| --- | --- | --- | --- |
| 0, one marker | rejected before callback | rejected before callback | no result |
| 1, one marker |187|187|0|
| 64, one marker |188|188|0|
| 256, one marker |189|189|67|
| 4096, one marker |1671|1674|2425 / Perl2422|
| 64, two siblings |188 +187|188 +187|0|
| 4096, two siblings |1671 +1671|1674 +1674|754 / Perl748|
| caller4096, entry64 |188|188|3908|
| diagnostic_node, caller64 |188|188|0|
| fail, caller64 |188 thrown|188 thrown|no result|
| one ancestor, caller64 |373|376|0|

Perl zero rejects through a native validation message. The other peers expose a
typed prepare error; Lua identifies caller_ceilings while the others identify
max_diagnostic_bytes. Only rejection before dispatch is shared by this control.
Perl's complete failure and ancestor provenance differ in their actual source
metadata; these extra three bytes are not a serializer discrepancy.

The independent Python instrument computes compact sorted JSON UTF-8 bytes,
without using a runtime-reported byte count. For each record it checks the
minimum of the entry ceiling and remaining invocation allowance, then independently
checks the debit. Six retained-overrun cases plus the fail exception yield42
observed byte-cap RED controls over six hosts. Three fitting cases per host and
six zero rejections remain controls. The sibling case records grants64 then0;
the entry64 case debits188 from4096, leaving3908 despite exceeding its local grant.

Accounting distinctions are observable, not policy decisions:

- keep_text returns the diagnostic twice, in the diagnostic list and sidecar.
  A188-byte logical record therefore appears as376 diagnostic-record bytes.
- diagnostic_node returns three copies, totaling564 diagnostic-record bytes,
  while the diagnostic list including its brackets is190 bytes.
- fail throws the188-byte sentinel without returning an AST/resource record.
- Adding one ancestor expands the sentinel from188 to373 logical-marker bytes
  (Perl376). It is not a constant-size substitute.

Those occurrence totals measure separate serialized record appearances, not heap
allocation, complete response size or a chosen accounting exemption. Runtime
counters currently charge one logical record even when multiple copies are returned.
No interpretation of max_diagnostic_bytes as a total response-memory cap is proved.

## A separate node-accounting difference

The first complete-result comparison rejected the lineage result: Dart leaves101
of128 result nodes while Rust/Julia/both Lua hosts leave127. A field-by-field diff
isolates remaining_result_nodes; all other returned logical-marker data agrees.
Dart _detachPlain recursively counts all27 marker values, while the peers treat
an allowed marker as one node. ADR0088's Julia implementation note explicitly
states atomic marker charging with deep plain/live-key validation. The exact
shared fixture/probes retain this witness. DART-STARTUP-READING.2.30 owns P2
contract reconciliation and any repair after the current diagnostic work; it is
not silently dismissed or made a byte-fix blocker. Perl's opaque carrier remains
separately scoped.

## Proposal for decision2.17.1.2 — no adoption here

Recommend specifying a logical diagnostic-record budget charged once per failure,
with detached copies described explicitly. This matches the current debit and
avoids making the same failure cost depend on its presentation policy. It is not
a physical-memory guarantee; result structures and their metadata need their own
honest limits.

For an unrepresentable required sentinel, two coherent contracts are possible:

1. Preserve a hard record ceiling and terminate with an explicit resource failure
   when neither the complete diagnostic nor the sentinel fits. Resource-failure
   transport must have a separately stated bounded contract; it cannot pretend to
   fit a one-byte retained-record allowance. keep_text/diagnostic_node continuation
   would apply only while sufficient diagnostic authority remains.
2. Preserve continuation with mandatory context, but define a separate, bounded
   metadata allowance and make max_diagnostic_bytes govern payload only. Specify
   lineage/string/copy limits and an exhaustion action; merely declaring metadata
   free leaves the original defect unresolved.

Prefer1 for a hard resource ceiling, but it changes the relationship between
resource exhaustion and child failure policies and therefore requires an explicit
shared decision. A fixed minimum alone is insufficient: cumulative siblings can
exhaust any initial allowance, and lineage changes sentinel size. Deleting required
fields, silently omitting diagnostics, or raising ceilings does not settle that
contract. No schema, error code, free-metadata rule or policy override is adopted.

## Director selection — November24; adoption and runtime repair pending

The director explicitly selected “Hard cap; terminate when no diagnostic fits
(recommended)” in reply to the recorded contract question. Diagnostic-budget
exhaustion therefore terminates enrichment even under keep_text or diagnostic_node;
resource-error transport must be separately bounded. Decision2.17.1.2 now owns
formal adoption and the remaining accounting/transport details, followed by the
already-owned backend repairs. This intake does not claim a runtime change.
Finish the current2.20.1 product repair before activating that work.

## Reproduce and custody limits

From the repository root, with the documented native prerequisites and enough
host RAM headroom:

```sh
bash tools/probe_staged_diagnostic_bytes.sh
```

The recipe runs native jobs sequentially (Rust jobs1, Julia threads1), uses project
data wrappers, and writes only ignored repository-local JSONL/logs/accounting JSON.
The authored producers are tools/probe_staged_diagnostic_bytes.{pl,dart,jl,lua},
the Rust runtime example of the same stem, and tools/check_staged_diagnostic_bytes.py.
The independent verifier retains expected original controls, UTF-8/container
negative controls, all42 actual overrun distinctions, copy counts and the exact
isolated marker-node difference. It never calls a zero counter proof of fitting.

This is deterministic current-checkout evidence with declared source identities,
not a full historical environment archive, full CI or public-carrier proof. Normal
Perl/SDK/Cargo/Julia/Lua installations and their declared dependencies are required;
no transitive dependency implementation is inspected or claimed owned. The claim was frozen at actual capture659739a55c5e8db2295e138d5306244ed47016df
under call-counter2.18.1 before its source movement; it preserves that measured epoch.
Backend repair owners: Dart2.17.2/.3, Perl2.17.4, Rust2.17.5, Julia2.14 and Lua2.26.
