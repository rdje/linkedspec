"""Independently check real diagnostic-budget carrier observations.

The input population is the authored fixture, not producer-reported totals.
Rust's existing engine has a message-only error channel; no diagnostic record is
invented from that message. Full native error-record proof is a separate leg.
"""
from __future__ import annotations

import argparse
import copy
import hashlib
import json
from pathlib import Path

HOSTS = ('perl', 'rust', 'dart', 'julia', 'lua-puc', 'lua-luajit')
CARRIERS = ('native', 'normalized_reconstructed', 'generated_plan', 'independently_loaded_emitted')
PREFIX = 'LINKEDSPEC_STAGED_AST_ENRICHMENT_ERROR:'
TERMINAL = {'code': 'staged_diagnostic_limit_exceeded', 'phase': 'execute'}


def size(value):
    return len(json.dumps(value, ensure_ascii=False, sort_keys=True,
                          separators=(',', ':')).encode('utf-8'))


def occurrences(value, target):
    if isinstance(value, dict):
        return int(value == target) + sum(occurrences(child, target) for child in value.values())
    if isinstance(value, list):
        return sum(occurrences(child, target) for child in value)
    return 0


def check_records(records, host, fixture, contract):
    cases = fixture['cases']
    expected = [(case['id'], carrier, run) for case in cases for carrier in CARRIERS
                for run in range(1, fixture['runs'] + 1)]
    assert len(cases) == 13 and len({row['id'] for row in cases}) == 13, 'carrier fixture population'
    assert fixture['runs'] == 2, 'fresh repeated execution population'
    assert [(row['id'], row['carrier'], row['run']) for row in records] == expected, 'ordered carrier population'
    by_id = {case['id']: case for case in cases}
    entry = next(row for row in contract['resolution_snapshot']['entries']
                 if row['resolved_spec_id'] == 'registry:expr-v2')
    contexts = {row['code']: set(row['required_context']) for row in contract['diagnostics']}
    fallback = contexts['staged_diagnostic_truncated']
    terminals = successes = ordinary_errors = records_seen = messages_seen = 0
    for row in records:
        case = by_id[row['id']]
        label = host + '/' + row['carrier'] + '/' + row['id'] + '/' + str(row['run'])
        assert row['backend'] == host.split('-')[0], label + ': backend identity'
        assert row['input_unchanged'] is True, label + ': caller input changed'
        assert row['callbacks'] == case['callbacks'], label + ': callback count'
        if 'authority_starts' in row:
            assert row['authority_starts'] == 1, label + ': fresh authority factory'
        requests = row['requests']
        assert len(requests) == row['callbacks'], label + ': request population'
        expected_depths = [1, 1, 2] if case['callbacks'] == 3 else [1] * case['callbacks']
        assert [request['depth'] for request in requests] == expected_depths, label + ': request depth'
        expected_paths = [[0], [1], [1]] if case['callbacks'] == 3 else [[index] for index in range(case['callbacks'])]
        assert [request['path'] for request in requests] == expected_paths, label + ': typed parent paths'
        effective = min(case['caller_bytes'], case.get('entry_bytes', entry['ceilings']['max_diagnostic_bytes']))
        assert all(request['effective_bytes'] == effective for request in requests), label + ': effective entry grant'
        error = case['expected_error']
        if error is not None:
            assert 'result' not in row, label + ': error published partial outcome'
            if 'error_record' in row:
                assert host != 'rust', label + ': Rust engine exposes a message, not a fabricated record'
                record = row['error_record']
                assert record['code'] == error and record['phase'] == 'execute', label + ': error identity'
                if error == TERMINAL['code']:
                    assert record == TERMINAL, label + ': exact terminal record'
                    assert size(record) == 61 and size(record) <= 128, label + ': terminal transport cap'
                else:
                    assert contexts[error] <= set(record), label + ': ordinary error context'
                    assert size(record) <= effective, label + ': thrown diagnostic byte grant'
                records_seen += 1
            elif 'error_envelope' in row:
                envelope = row['error_envelope']
                message = PREFIX + error
                assert len(message.encode('utf-8')) <= 90, label + ': native message cap'
                if host == 'dart' and row['carrier'] in CARRIERS[:2]:
                    assert envelope['message'] == message, label + ': actual Dart runtime message'
                    assert envelope['diagnostic']['code'] == error, label + ': Dart diagnostic code'
                else:
                    assert host in ('rust', 'dart') and row['carrier'] in CARRIERS[2:], label + ': generated error channel'
                    assert envelope['code'] == 'generated_execution_failed', label + ': generated error identity'
                    expected_detail = ('RuntimeInterpreterException: ' if host == 'dart' else '') + message
                    assert envelope['detail'] == expected_detail, label + ': actual generated error detail'
                messages_seen += 1
            else:
                assert host == 'rust', label + ': missing native error record'
                assert row.get('error_text') == PREFIX + error, label + ': actual Rust engine error message'
                assert len(row['error_text'].encode('utf-8')) <= 90, label + ': fixed native message cap'
                messages_seen += 1
            if error == TERMINAL['code']:
                terminals += 1
            else:
                ordinary_errors += 1
            continue
        assert not {'error_record', 'error_text', 'error_envelope'} & row.keys(), label + ': expected fitting outcome'
        result = row['result']
        if 'returned_ast' in row:
            assert row['returned_ast'] == result['ast'], label + ': Dart AST and outcome sink agree'
        diagnostics = result['diagnostics']
        count = 1 if case['behavior'] == 'right_success' else 2
        assert len(diagnostics) == count, label + ': diagnostic population'
        remaining = case['caller_bytes']
        for index, diagnostic in enumerate(diagnostics):
            grant = min(effective, remaining)
            length = size(diagnostic)
            assert length <= grant, label + ': retained diagnostic byte grant'
            if case['id'] in ('exact189_then_success', 'entry_narrow256'):
                assert set(diagnostic) == fallback, label + ': complete fallback context'
                assert diagnostic['code'] == 'staged_diagnostic_truncated', label + ': fallback code'
                assert diagnostic['maximum_bytes'] == grant, label + ': exact fallback allowance'
                assert length == 189, label + ': exact complete fallback bytes'
            else:
                assert diagnostic['code'] == 'staged_child_failed', label + ': fitting full diagnostic'
                assert contexts[diagnostic['code']] <= set(diagnostic), label + ': full diagnostic context'
            depth = 1 if case['behavior'] == 'right_marker' and index == 1 else 0
            assert len(diagnostic['stage_chain']) == depth, label + ': retained lineage'
            remaining -= length
            copies = 3 if case['failure_policy'] == 'diagnostic_node' else 2
            assert occurrences(result, diagnostic) == copies, label + ': uncharged presentation copies'
        assert result['resources']['remaining_diagnostic_bytes'] == remaining, label + ': exact cumulative debit'
        assert result['resources']['total_calls'] == case['callbacks'], label + ': invocation calls'
        snapshot = copy.deepcopy(contract['resolution_snapshot'])
        snapshot['aliases'].append({'declaring_spec_id': fixture['declaring_spec_id'],
                                    'authored_id': fixture['parser_selector'],
                                    'resolved_spec_id': 'registry:expr-v2'})
        for candidate in snapshot['entries']:
            candidate['compiled_authority'] = 'opaque:compiled:callback'
            if 'entry_bytes' in case and candidate['resolved_spec_id'] == 'registry:expr-v2':
                candidate['ceilings']['max_diagnostic_bytes'] = case['entry_bytes']
        digest = hashlib.sha256(json.dumps(snapshot, ensure_ascii=False, sort_keys=True,
                                          separators=(',', ':')).encode('utf-8')).hexdigest()
        assert result['cache'] == {'entries': 1, 'hits': case['callbacks'] - 1, 'misses': 1,
                                   'snapshot_id': 'registry-snapshot:sha256:' + digest}, label + ': fresh plan cache'
        sidecars = result['sidecars']
        assert len(sidecars) == case['callbacks'], label + ': settled jobs'
        failed = [sidecar for sidecar in sidecars if 'diagnostic' in sidecar]
        assert [sidecar['diagnostic'] for sidecar in failed] == diagnostics, label + ': sidecar record copies'
        assert all(sidecar['effective']['max_diagnostic_bytes'] == effective for sidecar in sidecars), label + ': narrowed authority'
        assert all(sidecar['state'] == 'failed_' + case['failure_policy'] for sidecar in failed), label + ': failure policy'
        if case['failure_policy'] == 'keep_text':
            expected_ast = [fixture['input'][:-1]] * 2
        elif case['behavior'] == 'right_success':
            expected_ast = [{'kind': 'staged_parse_diagnostic', 'diagnostic': diagnostics[0]}, 'ok']
        else:
            expected_ast = [{'kind': 'staged_parse_diagnostic', 'diagnostic': diagnostic} for diagnostic in diagnostics]
        assert result['ast'] == expected_ast, label + ': atomic parent settlement'
        successes += 1
    for first, second in zip(records[::2], records[1::2]):
        a = {key: value for key, value in first.items() if key != 'run'}
        b = {key: value for key, value in second.items() if key != 'run'}
        assert a == b, host + ': repeated execution resets authority, cache and byte allowance'
    assert (terminals, successes, ordinary_errors) == (56, 40, 8), host + ': complete case population'
    return {'host': host, 'observations': len(records), 'terminal_outcomes': terminals,
            'fitting_outcomes': successes, 'fitting_error_outcomes': ordinary_errors,
            'structured_error_records': records_seen, 'actual_error_messages': messages_seen}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('directory', type=Path)
    parser.add_argument('--host', action='append', choices=HOSTS)
    parser.add_argument('--fixture', type=Path, default=Path('tests/fixtures/staged_diagnostic_carrier_cases.json'))
    parser.add_argument('--contract', type=Path, default=Path('capability_conformance/staged_ast_enrichment_contract.json'))
    args = parser.parse_args()
    fixture, contract = json.loads(args.fixture.read_text()), json.loads(args.contract.read_text())
    summaries = []
    for host in args.host or HOSTS:
        records = [json.loads(line) for line in (args.directory / (host + '.jsonl')).read_text().splitlines()]
        summaries.append(check_records(records, host, fixture, contract))
    print(json.dumps({'observations': sum(row['observations'] for row in summaries), 'rows': summaries}, indent=2))


if __name__ == '__main__':
    main()
