---
id: staged-diagnostic-byte-accounting
title: Staged diagnostic byte accounting and historical native repair checkpoints
answers:
  - "what does max_diagnostic_bytes count"
  - "what happens when a staged truncation sentinel cannot fit"
  - "which task owns shared staged diagnostic byte accounting"
  - "does Perl fatal staged preflight enforce the diagnostic byte grant"
  - "does Perl one-depth enrichment enforce max_diagnostic_bytes"
  - "does Dart enforce diagnostic byte limits in both enrichment entrypoints"
date: 2026-11-24
status: native repair epoch preserved; shared carrier proof in staged-diagnostic-carrier-adoption
tags: [staged-parsing, diagnostics, budgets, contract, DART-STARTUP-READING]
evidence: "DART-STARTUP-READING.2.17.1.1: 11 authored cases on Perl/Rust/Dart/Julia/PUC Lua/LuaJIT, 66 observations and42 independent byte-cap RED controls; no runtime repair or new policy adopted."
reverify: "Dart: run the three focused tests and DART_DIAGNOSTIC_HARD_CAP_FOCUSED recipe below. Perl: use the native tests/probes and default target checker in perl-staged-diagnostic-hard-caps. Known-pre-repair mode requires captured pre-repair outputs. Historical six-host audit: tools/probe_staged_diagnostic_bytes.sh at its captured epoch; check RAM headroom. Outputs stay ignored."
---

# Selected repair target and current implementation boundary

ADR0143 is the canonical target: charge each logical
canonical UTF-8 diagnostic once; use the effective/cumulative minimum; remeasure
the complete five-key fallback; abort if neither record fits. The exact terminal
record is `{"code":"staged_diagnostic_limit_exceeded","phase":"execute"}`,
with a separate 128-byte canonical JSON transport ceiling and no unbounded context.
It is 61 bytes; standard existing native message shapes fit within 90 bytes.

The decision itself changed no runtime. Dart2.17.2 now implements it through both
native scheduler entrypoints with focused checks passing. Perl2.17.4 now also passes
focused checks through both APIs and fatal preflight; [[perl-staged-diagnostic-hard-caps]]
owns its implementation and recipes. Rust2.17.5 now passes39 new/2 existing native tests,
crate check/format and original11; [[rust-staged-diagnostic-hard-caps]] owns that proof.
Julia2.14.2 now passes frozen53 cases/390 assertions, native9/255, original11 and call13;
[[julia-staged-diagnostic-hard-caps]] owns both-entrypoint and prepared-probe repair.
Lua2.26.2 passes57 frozen cases/410 assertions, native339 and original11 per explicit
PUC5.4.8 and LuaJIT; [[lua-staged-diagnostic-hard-caps]] owns that proof and controlled
primary setup. All five native implementations pass focused checks. Shared executable vocabulary,
runner registration and supported-carrier proof are now owned by [[staged-diagnostic-carrier-adoption]];
canonical acceptance requires its exact candidate receipt. Default Lua toolchain guards/full conformance
retain2.2. The native checkpoint evidence alone does not establish fresh carrier admission.
The original audit and Perl bypass controls below remain historical; neither is
a fresh six-host/public-carrier result after these repairs.

## Dart focused implementation — November24

Activation56e4bb3b5e35f276a13b5df976d599273530365c. The new authored
`dart/test/staged_diagnostic_byte_limits_test.dart` freezes39 controls across
one-depth and recursive APIs before production changes. Together with19 existing
contract tests,26 fail and32 controls pass before repair; the unchanged58 pass
afterward. The original64-byte legacy input remains64; its expectation was changed
before RED from oversized continuation to the selected terminal error.

A private diagnostic counter is created once per invocation and shared through
prepared validation, cache/stitch failures, callback settlement and recursive
preflight. Settlement charges exactly once before policy dispatch; guarded pure
operations cannot catch and recharge an already-charged policy error. The complete
fallback is remeasured before exact subtraction. Insufficient allowance throws the
fixed two-key terminal record without publishing caller-AST changes. No result-node,
step/call, source authority, marker format or one-depth recursion rule changes.

The39 controls retain the original11 cases through both APIs, plus exact189-byte
fallback/one-byte-short188, success after zero remainder, failure after zero,
entry-narrowed sibling charges, prepared stitch collisions, fatal static cycles
and prior-depth cumulative preflight. One-depth returned markers stay inert.
Direct call-counter19, selected fatal analysis and nonmutating format pass too.
These are native focused checks, not full carrier or canonical admission.

Reproduce from `dart/` with the repository-local Dart wrapper:

```sh
bash ../tools/run_dart_project_data.sh test --concurrency=1 \
  test/staged_diagnostic_byte_limits_test.dart \
  test/staged_ast_enrichment_contract_test.dart \
  test/staged_call_counter_limits_test.dart
```

The unchanged original producer and three authored inputs remain frozen at RED.
From the repository root, regenerate its11 native observations locally:

```sh
bash tools/run_dart_project_data.sh tools/probe_staged_diagnostic_bytes.dart \
  tests/fixtures/staged_diagnostic_byte_cases.json \
  capability_conformance/staged_ast_enrichment_contract.json \
  > .linkedspec-data/dart-diagnostic-byte-original11.jsonl
```

This independent source oracle checks actual canonical bytes, terminal shape,
callbacks and exact remaining allowance without trusting the runtime's size claim:

```python
# DART_DIAGNOSTIC_HARD_CAP_FOCUSED
import json
from pathlib import Path
size = lambda value: len(json.dumps(value, ensure_ascii=False, sort_keys=True,
    separators=(',', ':')).encode('utf-8'))
fixture = json.loads(Path('tests/fixtures/staged_diagnostic_byte_cases.json').read_text())
records = [json.loads(line) for line in Path(
    '.linkedspec-data/dart-diagnostic-byte-original11.jsonl').read_text().splitlines()]
assert [r['id'] for r in records] == [r['id'] for r in fixture['cases']]
terminal = {'code': 'staged_diagnostic_limit_exceeded', 'phase': 'execute'}
assert size(terminal) == 61 and size(terminal) <= 128
for row, record in zip(fixture['cases'], records):
    maximum = row['caller_bytes']
    if maximum == 0:
        assert record['callbacks'] == 0 and 'result' not in record
        assert record['error']['code'] == 'staged_registry_snapshot_invalid'
    elif maximum < 256 or row.get('entry_bytes', maximum) < 256:
        assert record['error'] == terminal and 'result' not in record
        assert record['callbacks'] == (2 if row['mode'] == 'lineage' else 1)
    else:
        assert record['callbacks'] == row['markers'] and 'error' not in record
        diagnostics = record['result']['diagnostics']
        sizes = list(map(size, diagnostics))
        assert sizes == ([189] if maximum == 256 else [1671] * row['markers'])
        remaining = maximum
        for diagnostic, length in zip(diagnostics, sizes):
            assert length <= min(row.get('entry_bytes', maximum), remaining)
            remaining -= length
        assert record['result']['resources']['remaining_diagnostic_bytes'] == remaining
print('PASS: original11 Dart native hard-cap observations and independent byte oracle')
```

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

Known-pre-repair mode checks four violations and one fitting control only at the
captured old runtime. Default mode was RED before repair; Perl2.17.4 now passes it
with fresh outputs for tiny preflight and all three one-depth policies. Native
focused proof is in [[perl-staged-diagnostic-hard-caps]]; full carrier/canonical
admission remains pending.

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

## Verbatim closed2.17.1.2 narrative routing

  Verification: ADR0143 fixes target unit/minimum/recheck/terminal128-byte transport and policy override; no runtime/admission change. Perl preflight2/one-depth3 controls pass known-gap mode with four violations/one fit; default target RED1. Source-based one-depth recipe regenerates executed inputs exactly. Native carriers reviewed; source92, book and integrity govern landing. Backend repairs precede executable/canonical adoption.

## Preserve the recent closed repair records

```python
# DART_DIAGNOSTIC_REPAIR_HEADROOM
from pathlib import Path
import re
import subprocess
base = subprocess.check_output([
    'git', 'show', '56e4bb3b5e35f276a13b5df976d599273530365c:docs/tasks/DART-STARTUP-READING.md'
]).decode()
current = Path('docs/tasks/DART-STARTUP-READING.md').read_text()
red = 0
for suffix, labels, home in [
    ('2.20.1', ['Verification', 'Regression'], 'docs/knowledge/dart-semantic-call-projection-counterexamples.md'),
    ('2.17.1.2', ['Verification'], 'docs/knowledge/staged-diagnostic-byte-accounting.md'),
]:
    pattern = r'^- ID: `DART-STARTUP-READING\.'+re.escape(suffix)+r'`\n.*?(?=^- ID: |^## |\Z)'
    old = re.search(pattern, base, re.M|re.S)[0]
    fields = list(re.finditer(r'^  ('+'|'.join(labels)+r'):[^\n]*(?:\n    [^\n]*)*\n', old, re.M))
    assert len(fields) == len(labels)
    payload = Path(home).read_bytes()
    expected = old
    for field in fields:
        original = field[0].encode()
        assert payload.count(original) == 1
        assert payload.replace(original, b'CORRUPTED CLOSED FIELD\n', 1).count(original) == 0
        red += 1
        expected = expected.replace(field[0], f'  {field[1]}: Exact historical .{suffix} narrative: {home}.\n', 1)
    assert re.search(pattern, current, re.M|re.S)[0] == expected
assert red == 3
for match in re.finditer(r'^- ID: `([^`]+)`\n(.*?)(?=^- ID: |^## |\Z)', base, re.M|re.S):
    new = re.search(r'^- ID: `'+re.escape(match[1])+r'`\n(.*?)(?=^- ID: |^## |\Z)', current, re.M|re.S)[1]
    for field in ['Goal', 'Acceptance']:
        assert re.findall(r'^  '+field+r':.*$', match[2], re.M) == re.findall(r'^  '+field+r':.*$', new, re.M)
assert subprocess.check_output(['git', 'diff', 'HEAD', '--',
    'doctrine/readme_stability/routes.jsonl', 'scripts/check_task_tree_partitions.pl',
    'tools/check_task_narrative.py']) == b''
print('PASS3 recent closed fields/corruption controls; both nodes otherwise exact; all contracts/limits unchanged')
```

Shared adoption update (2026-11-24): `docs/knowledge/staged-diagnostic-carrier-adoption.md` owns current neutral38/134/public130, normal624 and oracle/runtime falsification. Native source/oracle recipes above retain their captured commit epochs; current full-consumer source replay also applies the exact inventory-only migration enforced by `tools/check_staged_diagnostic_adoption_sources.py`. Canonical acceptance requires the shared candidate receipt.
