"""Falsify the carrier oracle, including a real Lua hard-cap regression."""
from __future__ import annotations
import copy
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

from check_staged_diagnostic_carriers import check_records, size, CARRIERS, HOSTS


def main():
    directory = Path(sys.argv[1])
    fixture = json.loads(Path('tests/fixtures/staged_diagnostic_carrier_cases.json').read_text())
    contract = json.loads(Path('capability_conformance/staged_ast_enrichment_contract.json').read_text())
    observations = {host: [json.loads(line) for line in (directory / (host + '.jsonl')).read_text().splitlines()]
                    for host in HOSTS}
    for host, rows in observations.items():
        check_records(rows, host, fixture, contract)
    controls = []

    def reject(name, reason, host, mutate):
        rows = copy.deepcopy(observations[host])
        mutate(rows)
        try:
            check_records(rows, host, fixture, contract)
        except AssertionError as error:
            assert reason in str(error), (name, str(error))
        else:
            raise AssertionError(name + ': corrupted observation accepted')
        controls.append(name)

    def select(rows, case):
        return next(row for row in rows if row['id'] == case and row['carrier'] == 'native' and row['run'] == 1)

    reject('missing_route', 'ordered carrier population', 'perl', lambda rows: rows.pop())
    reject('continued_tiny_policy', 'callback count', 'perl', lambda rows: rows[0].update(callbacks=2))
    reject('partial_outcome', 'partial outcome', 'perl', lambda rows: rows[0].update(result={'ast': []}))
    reject('terminal_context_leak', 'exact terminal record', 'perl', lambda rows: rows[0]['error_record'].update(job_id='unbounded'))
    reject('native_message_leak', 'actual Rust engine error message', 'rust', lambda rows: rows[0].update(error_text=rows[0]['error_text'] + 'x'))
    reject('generated_detail_loss', 'actual generated error detail', 'rust', lambda rows: rows[4]['error_envelope'].update(detail='staged_diagnostic_limit_exceeded'))
    reject('entry_elevation', 'effective entry grant', 'perl', lambda rows: select(rows, 'entry_narrow256')['requests'][0].update(effective_bytes=8192))
    reject('counter_clamp', 'exact cumulative debit', 'perl', lambda rows: select(rows, 'exact189_then_success')['result']['resources'].update(remaining_diagnostic_bytes=189))
    reject('budget_reuse', 'fresh plan cache', 'perl', lambda rows: select(rows, 'fitting_node')['result']['cache'].update(hits=2))
    reject('published_wrong_ast', 'atomic parent settlement', 'perl', lambda rows: select(rows, 'fitting_keep_text')['result'].update(ast=['ok', 'ok']))
    reject('depth_reset', 'request depth', 'perl', lambda rows: select(rows, 'fitting_depth')['requests'][2].update(depth=1))
    reject('dart_outcome_disagreement', 'AST and outcome sink agree', 'dart', lambda rows: select(rows, 'fitting_node').update(returned_ast=[]))

    # Reintroduce the old clamp in a disposable copy of the actual Lua module.
    # The same four normal carriers and authored fixture then expose over-cap retention.
    source = Path('lua/src/linkedspec/staged_ast_enrichment.lua').read_text()
    guard = '  if bytes > maximum then raise("staged_diagnostic_limit_exceeded", "execute") end\n  budget.remaining_bytes = budget.remaining_bytes - bytes'
    assert source.count(guard) == 1, 'runtime fault anchor drift'
    parent = Path('.linkedspec-data/scratch/diagnostic-carrier-faults')
    parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='runtime-', dir=parent) as scratch:
        mutant = Path(scratch) / 'staged_ast_enrichment.lua'
        mutant.write_text(source.replace(guard, '  budget.remaining_bytes = math.max(0, budget.remaining_bytes - bytes)'))
        environment = dict(os.environ, LINKEDSPEC_DIAGNOSTIC_RUNTIME_SOURCE=mutant.resolve().relative_to(Path.cwd()).as_posix())
        run = subprocess.run(['bash', 'tools/run_lua_project_data.sh', 'luajit',
                              'tools/probe_staged_diagnostic_carriers.lua',
                              'tests/fixtures/staged_diagnostic_carrier_cases.json',
                              'capability_conformance/staged_ast_enrichment_contract.json',
                              'tests/fixtures/staged_diagnostic_byte_cases.json'],
                             env=environment, text=True, capture_output=True, check=False)
        assert run.returncode == 0, ('runtime fault setup failed', run.stderr)
        rows = [json.loads(line) for line in run.stdout.splitlines()]
        tiny = [row for row in rows if row['id'] == 'tiny_keep_text']
        assert len(tiny) == len(CARRIERS) * fixture['runs'] == 8, 'real runtime counterexample population'
        assert all(row['callbacks'] == 2 and 'result' in row and
                   size(row['result']['diagnostics'][0]) > 64 for row in tiny), 'old runtime overrun not reproduced'
        try:
            check_records(rows, 'lua-luajit', fixture, contract)
        except AssertionError as error:
            assert 'callback count' in str(error), str(error)
        else:
            raise AssertionError('real runtime regression accepted')
    print(json.dumps({'healthy_observations': sum(map(len, observations.values())),
                      'rejected_capture_faults': controls,
                      'real_runtime_red': {'carriers': 4, 'tiny_over_cap_outcomes': 8,
                                           'oracle_rejected': True}}, indent=2))


if __name__ == '__main__':
    main()
