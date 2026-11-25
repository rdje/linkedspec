---
id: julia-staged-diagnostic-hard-caps
title: Julia enforces staged diagnostic byte caps through both scheduler entrypoints
answers:
  - "does Julia enforce diagnostic byte limits in both enrichment entrypoints"
  - "can Julia prepared cancellation and clock validation bypass diagnostic budgets"
  - "how can Julia run native staged compatibility without emitted carriers"
  - "does Julia diagnostic repair preserve the original 64-byte compatibility input"
date: 2026-11-24
status: native repair epoch preserved; shared carrier proof in staged-diagnostic-carrier-adoption
tags: [julia, staged-parsing, diagnostics, resource-budgets]
evidence: "JULIA-STARTUP-READING.2.14.2: frozen53 cases pass390 assertions after31 RED/22 healthy cases; existing native9 pass255 after253 pass/2 fail. Original11 and independent byte oracle pass."
reverify: "Run the managed native commands and both source oracles below; full carrier/public proof remains Julia2.14.3/shared2.17.3-owned."
---

# Julia staged diagnostic hard caps

ADR0143 governs the repair activated from
`40cc6c4e174761404a0aaf58c96ae5ca24fe01da`. A private synchronous
`_StagedDiagnosticBudget` owns one remaining-byte counter per invocation, shared
across prepared plans, siblings and recursive depths. Both scheduler entrypoints
use it; one-depth callbacks still receive their existing nonrecursive contexts.
The recursive public resource record retains its remaining-diagnostic field.
Step, call and result-node accounting remain separate. In particular, exhausted
maximum-call admission still rejects before incrementing or spending dispatch work.

Failure settlement charges a complete normalized/rebased diagnostic once before
retaining it or choosing a policy. Prepared duplicate/target/collision errors,
cache validation, result-path/stitch failures and fatal static preflight share the
same effective/cumulative allowance. Exception boundaries wrap only operations
that have not charged a diagnostic; already-charged policy throws stay outside.
Resource checks can spend dispatch work, so these boundaries do not retry them.

The complete five-key fallback is remeasured against the exact current allowance.
A fitting full record or fallback debits its exact canonical UTF-8 byte count.
If neither fits, the existing native error type carries exactly
`{"code":"staged_diagnostic_limit_exceeded","phase":"execute"}`. This 61-byte
record and fixed standard native message fit the separate 128-byte transport
ceiling. No partial parent outcome escapes under any failure policy. Zero initial
allowance still rejects; a later success can finish after earlier diagnostics
spend the remaining allowance. Sidecar/list/node copies are not charged again.

## Prepared resource-probe validation defect and repair

The authority constructor validates callback types without executing them. After
a valid plan exists, `_staged_dispatch_resource_check` invokes the cancellation
and clock probes at entry and, following a successful callback, at the post safe
point. An invalid probe result used to throw a raw prepare-labelled snapshot
error outside diagnostic budgeting. Returning integer zero from the cancellation
probe produces a 103-byte record under a 64-byte grant. Its phase label does not
exempt an already-prepared job from ADR0143. This was reproduced and repaired in
this leaf rather than deferred as an unrelated validation issue.

Eight controls cover both probes, both safe points and 64/4096-byte grants. Tiny
grants now terminate with the fixed record; fitting grants retain the original
snapshot error and exact callback counts (zero at entry, one at post). Both safe
points map typed scheduler errors through the shared budget without changing
their execution order. Pre-invocation validation retains its existing contract.

## Focused proof and limits

The frozen 53 named cases cover the original 11 rows through both APIs, exact189/
short188, success/failure after zero, narrowed entry grants, siblings/depths,
policies, prepared collisions, static preflight, accented and four-byte diagnostic
text, growing chains and the eight probe-validation controls. They move 31 RED/
22 healthy cases to unchanged 53 GREEN (390 assertions). An initial run had two
missing-key observer errors on old full records; replacing required-key lookup
with `get(..., nothing)` preserved expected values and produced the clean semantic
RED before runtime edits. No expected value or input changed after that freeze.

`tools/run_julia_staged_native_checks.jl` includes the original compatibility
consumer with a checked syntax selector. It recognizes exactly nine native
testsets and five shared frontend setup expressions, deferring those expressions
and the other testsets. Unknown or duplicate setup fails before execution. The
nine unchanged native bodies pass 255 assertions after 253 pass/two fail on the
old runtime. Only the old oversized-success expectation was migrated before RED;
the original 64-byte grant, callback, AST, authority and all other consumer bytes
are preserved by the source oracle below. The full consumer remains available.

These are focused native checks. Fresh reconstructed/generated/emitted carriers,
neutral diagnostic vocabulary, public adoption and canonical CI have not passed
for this repair; Julia2.14.3/shared2.17.3 retain those tasks after native ports.
The new focused test is invoked explicitly; canonical-runner registration belongs
to that adoption work. Generated logs, observations and rendered book stay ignored.

The four original ordinary/maximum call-counter controls are replayed separately
without the historical diagnostic-overrun expectations. Their twelve assertions
and one definitions-only selection assertion pass. This checks the guarded call
admission required by the native repair's acceptance rather than inferring it
from byte-budget tests.

From the repository root, with one Julia job at a time:

```sh
env JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh \
  --project=julia --threads=1 julia/test/staged_diagnostic_byte_limits_test.jl
env JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh \
  --project=julia --threads=1 tools/run_julia_staged_native_checks.jl
env JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh \
  --project=julia --threads=1 tools/probe_staged_diagnostic_bytes.jl \
  tests/fixtures/staged_diagnostic_byte_cases.json \
  capability_conformance/staged_ast_enrichment_contract.json \
  > .linkedspec-data/julia-diagnostic-byte-original11.jsonl
```

Run this Julia source through the same wrapper (stdin `-`); it imports only the
original consumer definitions and executes the four original call controls:

```julia
# JULIA_DIAGNOSTIC_CALL_COMPATIBILITY
using LinkedSpecJulia, Test
const J = LinkedSpecJulia
selected = Ref(0)
Base.include(Main, joinpath(pwd(), "julia", "test",
    "staged_ast_enrichment_contract_test.jl")) do expression
    if expression isa Expr && expression.head == :macrocall &&
            expression.args[1] == Symbol("@testset")
        expression.args[3] == "Admitted Julia staged-AST enrichment" ||
            error("unexpected consumer root")
        selected[] += 1
        return :(nothing)
    end
    expression
end
@testset "unchanged Julia call admission" begin
    @test selected[] == 1
    for (initial, maximum) in [(31, 32), (32, 32),
        (typemax(Int) - 1, typemax(Int)), (typemax(Int), typemax(Int))]
        calls = Ref(0)
        registry = _julia_staged_enrichment_registry((_request, _context) -> begin
            calls[] += 1
            J._staged_child_success("ok")
        end)
        marker = _julia_staged_enrichment_marker("x", 0, "replace_marker", nothing, "fail")
        authority = _julia_staged_enrichment_recursive_authority(;
            total_calls = initial, max_calls = maximum)
        if initial == maximum
            error = _julia_staged_enrichment_capture(() -> J._enrich_staged_recursively(
                registry, marker, _julia_staged_enrichment_options(), authority))
            @test calls[] == 0
            @test _julia_staged_enrichment_error_code(error) == "staged_call_limit_exceeded"
            @test J.to_json(error)["calls"] == (initial == typemax(Int) ? initial : initial + 1)
        else
            result = J._enrich_staged_recursively(
                registry, marker, _julia_staged_enrichment_options(), authority)
            @test calls[] == 1
            @test result.resources.total_calls == maximum
            @test result.ast == "ok"
        end
    end
end
```

This independent oracle measures the original producer's complete records rather
than trusting its reported counter:

```python
# JULIA_DIAGNOSTIC_HARD_CAP_FOCUSED
import json
from pathlib import Path
size = lambda value: len(json.dumps(value, ensure_ascii=False, sort_keys=True,
    separators=(',', ':')).encode('utf-8'))
fixture = json.loads(Path('tests/fixtures/staged_diagnostic_byte_cases.json').read_text())
records = [json.loads(line) for line in Path(
    '.linkedspec-data/julia-diagnostic-byte-original11.jsonl').read_text().splitlines()]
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
print('PASS original11 Julia native observations and independent byte oracle')
```

This oracle preserves the entire original consumer, permitting only the selected
expectation change. Negative controls reject grant, callback and AST-span changes.

```python
# JULIA_DIAGNOSTIC_LEGACY_INPUTS
from pathlib import Path
import subprocess
name = 'julia/test/staged_ast_enrichment_contract_test.jl'
base = subprocess.check_output(['git', 'show',
    '40cc6c4e174761404a0aaf58c96ae5ca24fe01da:' + name]).decode()
start = base.index('        truncated = LinkedSpecJulia._enrich_staged_recursively(')
stop = base.index('        @test only(truncated.diagnostics)', start)
original_call = base[start:stop]
new_call = original_call.replace('        truncated = ', '            ', 1)
lines = new_call.splitlines(keepends=True)
new_call = lines[0] + ''.join('    ' + line for line in lines[1:])
old_assertions = '''        @test only(truncated.diagnostics)["code"] ==
              "staged_diagnostic_truncated"
        @test truncated.resources.remaining_diagnostic_bytes == 0'''
new_assertions = '''        @test exhausted isa LinkedSpecJulia.StagedAstEnrichmentException
        @test exhausted isa LinkedSpecJulia.StagedAstEnrichmentException &&
              to_json(exhausted) == Dict{String,Any}(
                  "code" => "staged_diagnostic_limit_exceeded",
                  "phase" => "execute",
              )'''
assert base.count(old_assertions) == 1
expected = base[:start] + '        exhausted = try\n' + new_call + \
    '        catch error\n            error\n        end\n' + base[stop:]
expected = expected.replace(old_assertions, new_assertions, 1)
current = Path(name).read_text()
assert current == expected
for old, new in [
    ('diagnostic_options["caller_ceilings"]["max_diagnostic_bytes"] = 64',
     'diagnostic_options["caller_ceilings"]["max_diagnostic_bytes"] = 4096'),
    ('"detail" => repeat("x", 1024)', '"detail" => repeat("x", 1000)'),
    ('"bad", 0, "replace_marker", nothing, "keep_text"',
     '"bad", 1, "replace_marker", nothing, "keep_text"'),
]:
    assert old in current
    assert current.replace(old, new, 1) != expected
print('PASS entire Julia legacy consumer except selected oracle; 3 corruptions rejected')
```

Shared adoption update (2026-11-24): `docs/knowledge/staged-diagnostic-carrier-adoption.md` owns current neutral38/134/public130, normal624 and oracle/runtime falsification. Native source/oracle recipes above retain their captured commit epochs; current full-consumer source replay also applies the exact inventory-only migration enforced by `tools/check_staged_diagnostic_adoption_sources.py`. Canonical acceptance requires the shared candidate receipt.
