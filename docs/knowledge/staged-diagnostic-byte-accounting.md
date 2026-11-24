---
id: staged-diagnostic-byte-accounting
title: Staged diagnostics have a selected hard-cap repair contract; native repairs remain open
answers:
  - "what does max_diagnostic_bytes count"
  - "what happens when a staged truncation sentinel cannot fit"
  - "which task owns shared staged diagnostic byte accounting"
  - "does Perl fatal staged preflight enforce the diagnostic byte grant"
  - "does Perl one-depth enrichment enforce max_diagnostic_bytes"
date: 2026-11-24
status: repair contract settled; backend implementation and executable/canonical adoption pending
tags: [staged-parsing, diagnostics, budgets, contract, DART-STARTUP-READING]
evidence: "DART-STARTUP-READING.2.17.1.1: 11 authored cases on Perl/Rust/Dart/Julia/PUC Lua/LuaJIT, 66 observations and42 independent byte-cap RED controls; no runtime repair or new policy adopted."
reverify: "Current preflight source witness: run tools/probe_staged_diagnostic_preflight.pl with tests/fixtures/staged_diagnostic_byte_cases.json and capability_conformance/staged_ast_enrichment_contract.json, then tools/check_staged_diagnostic_preflight.py --known-pre-repair. Historical six-host audit: tools/probe_staged_diagnostic_bytes.sh at its captured epoch; check RAM headroom. Outputs stay ignored."
---

# Selected repair target and current implementation boundary

ADR0143 is the canonical target: charge each logical
canonical UTF-8 diagnostic once; use the effective/cumulative minimum; remeasure
the complete five-key fallback; abort if neither record fits. The exact terminal
record is `{"code":"staged_diagnostic_limit_exceeded","phase":"execute"}`,
with a separate 128-byte canonical JSON transport ceiling and no unbounded context.
It is 61 bytes; standard existing native message shapes fit within 90 bytes.

This decision changes no native runtime, marker format, machine artifact or admission.
Dart/Perl/Rust/Julia/Lua repairs and later executable/canonical adoption retain their
owners. Current tiny diagnostic grants remain unreliable until those repairs land.
The original audit below remains historical; the new Perl preflight control describes
one additional current failure path, not a fresh six-host/public-carrier result.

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

## Perl fatal-preflight control — November24

Runtime capture: `300f0e87600e8e2b5a9e6c698e2ebe412ca3ecba`; only this leaf's authored probes/docs differ, with no native runtime edit.

`tools/probe_staged_diagnostic_preflight.pl` uses the admitted opaque marker and
frozen-registry APIs with the existing authored fixture and contract. A callback
returns the same source-bound marker; the next depth rejects that exact cycle
before invoking another callback. At caller grants64 and4096, the current runtime
returns identical546-byte `staged_cycle` records. Independent compact UTF-8
encoding rejects the first against64 and accepts the second against4096.

The mechanism is distinct from the fallback recheck: `_prepare_depth` passes
undef to `_bounded_diagnostic`, which returns before checking any allowance.
DART-STARTUP-READING.2.17.4 owns this P1 repair after the settled decision and Dart
implementation, including shared allowance after earlier depths. No other host's
preflight result is inferred. The historical11-case/six-host audit is unchanged.

Regenerate from the repository root; retain output only in ignored local storage:

```bash
bash tools/project_data_run.sh perl -Iperl tools/probe_staged_diagnostic_preflight.pl \
  tests/fixtures/staged_diagnostic_byte_cases.json \
  capability_conformance/staged_ast_enrichment_contract.json \
  > .linkedspec-data/staged-diagnostic-preflight-original.jsonl
```

## Perl one-depth scope — same owned bypass

The documented `enrich_ast` entrypoint passes undef to `_execute_depth`; the same
early return disables its diagnostic byte accounting. The three original flat64-byte
fixture rows are unchanged. Current keep_text/diagnostic_node/fail records are
1674/1680/1669 bytes; the first two return a result and the third throws. Each
invokes exactly one callback. This is Perl-only evidence, not a six-host recurrence.
DART-STARTUP-READING.2.17.4 owns both bypasses; each other port must check its own
one-depth and recursive entrypoints without changing one-depth inert markers.

The following authored adaptation preserves inputs and changes only the API and
its supported argument set. It creates ignored outputs, not tracked snapshots:

```python
from pathlib import Path
import json
out = Path('.linkedspec-data/staged-diagnostic-contract')
out.mkdir(exist_ok=True)
program = Path('tools/probe_staged_diagnostic_bytes.pl').read_text()
old = '$registry->enrich_recursively('
assert program.count(old) == 1
program = program.replace(old, '$registry->enrich_ast(', 1)
old = '%$options, %$recursive, cancelled => sub { 0 }, clock => sub { 0 },'
assert program.count(old) == 1
program = program.replace(old, '%$options,', 1)
(out / 'one_depth_probe.pl').write_text(program)
fixture = json.loads(Path('tests/fixtures/staged_diagnostic_byte_cases.json').read_text())
fixture['cases'] = [row for row in fixture['cases']
                    if row['caller_bytes'] == 64 and row['markers'] == 1
                    and row['mode'] == 'flat']
assert len(fixture['cases']) == 3
(out / 'one_depth_cases.json').write_text(json.dumps(fixture, indent=2) + '\n')
```

Run that recipe with the managed Python wrapper, then:

```bash
bash tools/project_data_run.sh perl -Iperl \
  .linkedspec-data/staged-diagnostic-contract/one_depth_probe.pl \
  .linkedspec-data/staged-diagnostic-contract/one_depth_cases.json \
  capability_conformance/staged_ast_enrichment_contract.json \
  > .linkedspec-data/staged-diagnostic-contract/one-depth-original.jsonl
bash tools/run_python_project_data.sh tools/check_staged_diagnostic_preflight.py \
  .linkedspec-data/staged-diagnostic-preflight-original.jsonl --known-pre-repair \
  --one-depth-output .linkedspec-data/staged-diagnostic-contract/one-depth-original.jsonl
```

Known-pre-repair mode checks four violations and one fitting control. Default mode
is intentionally RED until the Perl repair supplies the exact bounded terminal
record for tiny preflight and all three one-depth policies. Neither mode claims
that native repair or later carrier/canonical admission has already passed.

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
