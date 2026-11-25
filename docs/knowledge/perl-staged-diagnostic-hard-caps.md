---
id: perl-staged-diagnostic-hard-caps
title: Perl shares hard diagnostic byte allowance across both native enrichment entrypoints
answers:
  - "does Perl enforce staged diagnostic byte limits in both entrypoints"
  - "does Perl fatal staged preflight share prior diagnostic spending"
  - "how can Perl bound diagnostics without making enrich_ast recursive"
date: 2026-11-24
status: native repair epoch preserved; shared carrier proof in staged-diagnostic-carrier-adoption
tags: [perl, staged-parsing, diagnostics, resource-budgets]
evidence: "DART-STARTUP-READING.2.17.4: frozen39 controls move25 RED/14 healthy to GREEN; unchanged legacy143 passes. Original11 native rows and independent preflight2/one-depth3 oracle pass."
reverify: "Run the focused tests and original probe recipes below; outputs stay ignored repository-local data."
---

# Perl diagnostic hard caps

ADR0143 governs the repaired native scheduler. Activation was
`993c28228e3d279f88286114815b638ba426f334`. The earlier six-host audit and Perl
preflight/one-depth bypass observations remain historical under
[[staged-diagnostic-byte-accounting]]. This repair changes only Perl runtime
accounting and adds an authored native test; the original fixture, contract,
standalone producers and 143-test compatibility source remain unchanged.

`enrich_ast` creates a diagnostic counter without constructing recursive execution
authority. `enrich_recursively` supplies its existing invocation counter to the
same preparation and settlement helpers. A required budget argument replaces both
old undef bypasses: one-depth execution and fatal static preflight. This preserves
one-depth callback arguments, inert returned markers, opaque marker provenance,
registry/cache identity, and existing call/step/result-node semantics.

Prepared target/cache/stitch operations route typed errors through the same budget.
Only uncharged pure operations are wrapped: policy throws already charged during
settlement cannot be caught and charged twice. Normalized diagnostics are measured
as canonical compact UTF-8 JSON. The complete five-key fallback is measured again
against the smaller of entry authority and invocation remainder before exact debit.

If neither fits, the existing native Error type carries exactly
`{"code":"staged_diagnostic_limit_exceeded","phase":"execute"}`. Its 61-byte JSON
record and fixed native message fit the separate 128-byte transport ceiling. All
three policies terminate before publishing a partial result; the caller AST stays
unchanged. Exhausted allowance still permits a later successful child.

## Focused proof and limits

`t/staged_diagnostic_byte_limits_perl.t` freezes 39 native opaque-marker controls
before production edits. 25 fail and 14 controls pass; the unchanged 39 pass after
repair. The untouched 143-test staged contract passes before and after, yielding 182
selected top-level tests after repair. These include original 11 rows through both
APIs, exact 189/short 188, zero remainder success/failure, entry-narrowed siblings,
all policies, lineage, prepared collisions, fatal cycles and prior-depth preflight.
Terminal controls independently check record shape, JSON/message size, exact callback
count and unchanged public marker sidecars/identities. Syntax checks pass.

The original standalone probes also pass: preflight 64 now terminates with 61 bytes;
preflight 4096 preserves the fitting 546-byte cycle. The original three one-depth 64
rows all terminate with the exact resource record. The original 11 recursive rows
preserve fitting 189-byte fallbacks and 1674-byte full diagnostics, with exact debit.
No generated proof output is tracked. No new shared vocabulary, full carrier or
canonical admission is claimed. Rust and existing Julia/Lua owners remain next;
shared executable/carrier adoption stays with2.17.3 after those implementations.

From the repository root:

```sh
bash tools/project_data_run.sh env PERL5LIB= prove -Iperl \
  t/staged_diagnostic_byte_limits_perl.t t/staged_ast_enrichment_perl_contract.t
bash tools/project_data_run.sh perl -Iperl tools/probe_staged_diagnostic_bytes.pl \
  tests/fixtures/staged_diagnostic_byte_cases.json \
  capability_conformance/staged_ast_enrichment_contract.json \
  > .linkedspec-data/perl-diagnostic-byte-original11.jsonl
bash tools/project_data_run.sh perl -Iperl tools/probe_staged_diagnostic_preflight.pl \
  tests/fixtures/staged_diagnostic_byte_cases.json \
  capability_conformance/staged_ast_enrichment_contract.json \
  > .linkedspec-data/perl-diagnostic-byte-preflight.jsonl
```

Regenerate the exact one-depth adaptation with the authored Python recipe in the
shared accounting card. Run it with the same three-case input, writing to
`.linkedspec-data/perl-diagnostic-byte-one-depth.jsonl`. Then run the existing
independent checker in its default target mode:

```sh
bash tools/run_python_project_data.sh tools/check_staged_diagnostic_preflight.py \
  .linkedspec-data/perl-diagnostic-byte-preflight.jsonl \
  --one-depth-output .linkedspec-data/perl-diagnostic-byte-one-depth.jsonl
```

The following independent source oracle checks the original 11 actual native rows.
It does not trust the scheduler's size calculation or saturating counter:

```python
# PERL_DIAGNOSTIC_HARD_CAP_FOCUSED
import json
from pathlib import Path
size = lambda value: len(json.dumps(value, ensure_ascii=False, sort_keys=True,
    separators=(',', ':')).encode('utf-8'))
fixture = json.loads(Path('tests/fixtures/staged_diagnostic_byte_cases.json').read_text())
records = [json.loads(line) for line in Path(
    '.linkedspec-data/perl-diagnostic-byte-original11.jsonl').read_text().splitlines()]
assert [r['id'] for r in records] == [r['id'] for r in fixture['cases']]
terminal = {'code': 'staged_diagnostic_limit_exceeded', 'phase': 'execute'}
assert size(terminal) == 61 and size(terminal) <= 128
for row, record in zip(fixture['cases'], records):
    maximum = row['caller_bytes']
    if maximum == 0:
        assert record['callbacks'] == 0 and 'result' not in record
        assert 'caller_ceilings max_diagnostic_bytes must be a positive integer' in record['native_error']
    elif maximum < 256 or row.get('entry_bytes', maximum) < 256:
        assert record['error'] == terminal and 'result' not in record
        assert record['callbacks'] == (2 if row['mode'] == 'lineage' else 1)
    else:
        assert record['callbacks'] == row['markers'] and 'error' not in record
        sizes = list(map(size, record['result']['diagnostics']))
        assert sizes == ([189] if maximum == 256 else [1674] * row['markers'])
        remaining = maximum
        for length in sizes:
            assert length <= min(row.get('entry_bytes', maximum), remaining)
            remaining -= length
        assert record['result']['resources']['remaining_diagnostic_bytes'] == remaining
print('PASS original 11 Perl native observations and independent byte oracle')
```

Shared adoption update (2026-11-24): `docs/knowledge/staged-diagnostic-carrier-adoption.md` owns current neutral38/134/public130, normal624 and oracle/runtime falsification. Native source/oracle recipes above retain their captured commit epochs; current full-consumer source replay also applies the exact inventory-only migration enforced by `tools/check_staged_diagnostic_adoption_sources.py`. Canonical acceptance requires the shared candidate receipt.
