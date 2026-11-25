---
id: rust-staged-diagnostic-hard-caps
title: Rust enforces staged diagnostic hard caps with a synchronous invocation counter
answers:
  - "does Rust enforce diagnostic byte limits in both enrichment entrypoints"
  - "does Rust fatal staged preflight share prior diagnostic spending"
  - "how can Rust run focused native staged compatibility without emitted carriers"
  - "how do Rust one-depth and recursive staged outcomes expose their records"
date: 2026-11-24
status: native repair epoch preserved; shared carrier proof in staged-diagnostic-carrier-adoption
tags: [rust, staged-parsing, diagnostics, resource-budgets]
evidence: "DART-STARTUP-READING.2.17.5: frozen39 plus existing native2 move26 RED/15 healthy to41 GREEN; crate check, nonmutating format and original11 native rows pass."
reverify: "Run the focused commands and source oracles below; full emitted-carrier consumer remains separately owned by2.17.3."
---

# Rust diagnostic hard caps

ADR0143 governs this native repair, activated from
`def980ac37a621c8c21560659a17c3b158b6b7aa`. A private `DiagnosticBudget` owns
one mutable byte counter per enrichment invocation. Both entrypoints pass it
through synchronous scheduler operations. Callback authority retains its existing
Arc/Mutex step, call and result-node state; it does not need diagnostic authority.
The public recursive resource record still exposes remaining diagnostic bytes.
One-depth execution creates no recursive callback context and leaves returned
markers inert.

Failure settlement charges the complete normalized record once before policy
selection. Prepared target/stitch errors, result target projection and fatal static
preflight share the same remaining allowance. A helper accepts only uncharged pure
operation results; already-charged policy settlement stays outside that boundary.
No result-node, call, step, source, registry/cache or marker-format rule changes.

The complete five-key fallback is remeasured before exact subtraction. When neither
it nor the original record fits the effective entry/invocation allowance, the
existing native error type carries exactly
`{"code":"staged_diagnostic_limit_exceeded","phase":"execute"}`. Its 61-byte JSON
record and fixed native message fit the separate 128-byte transport ceiling. No
partial outcome escapes, including under keep_text or diagnostic_node. A later
success may still finish after earlier diagnostics exhaust the allowance.

The new test adapter uses the actual library exports. One-depth outcomes expose
`ast`, `sidecars`, `diagnostics` and `cache` as public fields; recursive outcomes
also provide `as_record()`. This distinction requires no production API addition.

## Focused proof and limits

The 39 authored tests preserve the original 11 rows through both APIs, plus exact
189/short188, zero remainder success/failure, entry narrowing, sibling/depth
spending, all policies, lineage, prepared collisions and fatal static preflight.
They move 25 RED/14 healthy controls to unchanged 39 GREEN. Two small test
entrypoints additionally call the existing `prove_current_depth_authority` and
`prove_recursive_authority` helpers. They move 1 RED/1 healthy to 2 GREEN, making
41 selected native tests. The original 64-byte compatibility input remains 64;
only the pre-RED expectation changes to the selected terminal contract.

The old full carrier consumer still calls those same helpers and remains present.
It is filtered out during this slice; it has not passed fresh emitted-carrier or
full canonical verification. That work stays with2.17.3 after the remaining
Julia/Lua implementations. Crate checking and exact-three-file formatting pass.
The unchanged original producer preserves fitting 189-byte fallbacks and
1,671-byte full records; tiny, entry-narrowed and lineage grants terminate with
the fixed resource record. No generated proof output is tracked.

From the repository root:

```sh
bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline \
  --jobs 1 -p linkedspec-runtime --test staged_diagnostic_byte_limits -- --test-threads=1
bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline \
  --jobs 1 -p linkedspec-runtime --test staged_ast_enrichment_contract native_ -- --test-threads=1
bash tools/run_cargo_local.sh check --manifest-path rust/Cargo.toml --locked --offline \
  --jobs 1 -p linkedspec-runtime --lib
bash tools/run_cargo_local.sh run --manifest-path rust/Cargo.toml --locked --offline \
  --jobs 1 -p linkedspec-runtime --example probe_staged_diagnostic_bytes -- \
  tests/fixtures/staged_diagnostic_byte_cases.json \
  capability_conformance/staged_ast_enrichment_contract.json \
  > .linkedspec-data/rust-diagnostic-byte-original11.jsonl
```

This independent oracle checks the actual original 11 rows without trusting a
runtime-reported size or saturated counter:

```python
# RUST_DIAGNOSTIC_HARD_CAP_FOCUSED
import json
from pathlib import Path
size = lambda value: len(json.dumps(value, ensure_ascii=False, sort_keys=True,
    separators=(',', ':')).encode('utf-8'))
fixture = json.loads(Path('tests/fixtures/staged_diagnostic_byte_cases.json').read_text())
records = [json.loads(line) for line in Path(
    '.linkedspec-data/rust-diagnostic-byte-original11.jsonl').read_text().splitlines()]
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
        sizes = list(map(size, record['result']['diagnostics']))
        assert sizes == ([189] if maximum == 256 else [1671] * row['markers'])
        remaining = maximum
        for length in sizes:
            assert length <= min(row.get('entry_bytes', maximum), remaining)
            remaining -= length
        assert record['result']['resources']['remaining_diagnostic_bytes'] == remaining
print('PASS original11 Rust native observations and independent byte oracle')
```

The following source oracle preserves the entire existing compatibility consumer,
allowing only the selected expectation change and two focused entrypoints. Three
corruption controls reject changes to the grant, callback input and AST span.

```python
# RUST_DIAGNOSTIC_LEGACY_INPUTS
from pathlib import Path
import subprocess
name = 'rust/linkedspec-runtime/tests/staged_ast_enrichment_contract.rs'
base = subprocess.check_output(['git', 'show',
    'def980ac37a621c8c21560659a17c3b158b6b7aa:' + name]).decode()
old = '''    .expect("oversized keep-text diagnostic is bounded");
    assert_eq!(
        truncated.diagnostics[0]["code"],
        "staged_diagnostic_truncated"
    );
    assert_eq!(truncated.resources.remaining_diagnostic_bytes, 0);'''
new = '''    .expect_err("no complete diagnostic fits the unchanged 64-byte grant");
    assert_eq!(
        exhausted.as_record(),
        json!({"code": "staged_diagnostic_limit_exceeded", "phase": "execute"})
    );'''
assert base.count(old) == 1 and base.count('let truncated = enrich_recursively(') == 1
expected = base.replace(old, new, 1).replace(
    'let truncated = enrich_recursively(', 'let exhausted = enrich_recursively(', 1)
entry = '#[test]\nfn final_path_admits_fresh_production_carriers() {'
wrappers = '''// Keep focused native compatibility available without rebuilding emitted carriers.
#[test]
fn native_current_depth_authority() {
    prove_current_depth_authority(&contract());
}

#[test]
fn native_recursive_authority() {
    prove_recursive_authority(&contract());
}

'''
assert expected.count(entry) == 1
expected = expected.replace(entry, wrappers + entry, 1)
def verify(candidate):
    assert candidate == expected, 'original consumer input or covered matrix changed'
verify(Path(name).read_text())
for old, new in [
    ('diagnostic_options["caller_ceilings"]["max_diagnostic_bytes"] = json!(64);',
     'diagnostic_options["caller_ceilings"]["max_diagnostic_bytes"] = json!(256);'),
    ('"code": "child_parse_error", "detail": "x".repeat(1024)',
     '"code": "child_parse_error", "detail": "x".repeat(1025)'),
    ('staged_marker("bad", 0, "replace_marker", None, "keep_text")',
     'staged_marker("bad", 1, "replace_marker", None, "keep_text")'),
]:
    assert expected.count(old) == 1
    try:
        verify(expected.replace(old, new, 1))
    except AssertionError:
        pass
    else:
        raise AssertionError('changed authored input was accepted')
print('PASS complete original Rust consumer/input preservation and3 corruption controls')
```

Shared adoption update (2026-11-24): `docs/knowledge/staged-diagnostic-carrier-adoption.md` owns current neutral38/134/public130, normal624 and oracle/runtime falsification. Native source/oracle recipes above retain their captured commit epochs; current full-consumer source replay also applies the exact inventory-only migration enforced by `tools/check_staged_diagnostic_adoption_sources.py`. Canonical acceptance requires the shared candidate receipt.
