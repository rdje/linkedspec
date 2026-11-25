"""Distinguishing controls for real six-runtime diagnostic observations.

Run after tools/probe_staged_diagnostic_bytes.sh has emitted its native rows;
all mutation workspaces are disposable repository-local data. No runtime is
replaced with a synthetic producer and no observed source input is edited.
"""
from __future__ import annotations

import contextlib
import copy
import importlib.util
import io
import json
from pathlib import Path
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
DIRECTORY = ROOT / '.linkedspec-data/staged-diagnostic-limits'
FIXTURE = ROOT / 'tests/fixtures/staged_diagnostic_byte_cases.json'
CONTRACT = ROOT / 'capability_conformance/staged_ast_enrichment_contract.json'
SPEC = importlib.util.spec_from_file_location('staged_byte_oracle', ROOT / 'tools/check_staged_diagnostic_bytes.py')
ORACLE = importlib.util.module_from_spec(SPEC)
assert SPEC.loader is not None
SPEC.loader.exec_module(ORACLE)


class DiagnosticByteOracleTests(unittest.TestCase):
    def setUp(self):
        scratch = ROOT / '.linkedspec-data/scratch/diagnostic-byte-oracle'
        scratch.mkdir(parents=True, exist_ok=True)
        self.workspace = tempfile.TemporaryDirectory(dir=scratch)
        self.addCleanup(self.workspace.cleanup)
        self.directory = Path(self.workspace.name)
        self.records = {}
        for host in ['perl', 'rust', 'dart', 'julia', 'lua-puc', 'lua-luajit']:
            source = DIRECTORY / (host + '.jsonl')
            self.records[host] = [json.loads(line) for line in source.read_text().splitlines()]
        self.write()

    def write(self):
        for host, rows in self.records.items():
            (self.directory / (host + '.jsonl')).write_text(
                ''.join(json.dumps(row, ensure_ascii=False) + '\n' for row in rows))

    def row(self, identity, host='rust'):
        return next(row for row in self.records[host] if row['id'] == identity)

    def audit(self):
        stream = io.StringIO()
        with contextlib.redirect_stdout(stream):
            ORACLE.check(self.directory, FIXTURE, CONTRACT)
        return json.loads(stream.getvalue())

    def rejected(self, reason):
        self.write()
        with self.assertRaisesRegex(AssertionError, reason):
            self.audit()

    def test_real_current_outputs_pass(self):
        try:
            result = self.audit()
        except AssertionError as error:
            self.fail('valid current hard-cap output rejected: ' + str(error))
        self.assertEqual(result['observations'], 66)
        self.assertEqual(result['terminal_records'], 42)
        self.assertEqual(result['initial_rejections'], 6)
        self.assertEqual(result['fitting_outcomes'], 18)

    def test_terminal_cannot_retain_job_identity(self):
        self.row('caller_64_markers_1')['error']['job_id'] = 'caller-derived'
        self.rejected('terminal record')

    def test_terminal_phase_is_exact(self):
        self.row('fail_64')['error']['phase'] = 'prepare'
        self.rejected('terminal record')

    def test_terminal_cannot_include_unbounded_message(self):
        self.row('diagnostic_node_64')['error']['message'] = 'é' * 128
        self.rejected('terminal record')

    def test_old_over_cap_fallback_is_not_terminal(self):
        row = self.row('caller_64_markers_1')
        fallback = copy.deepcopy(self.row('caller_256_markers_1')['result']['diagnostics'][0])
        fallback['maximum_bytes'] = 64
        row['error'] = fallback
        self.rejected('terminal record')

    def test_terminal_does_not_publish_partial_result(self):
        self.row('caller_1_markers_1')['result'] = {'ast': {'partial': True}}
        self.rejected('partial outcome')

    def test_tiny_sibling_stops_before_second_callback(self):
        self.row('caller_64_markers_2')['callbacks'] = 2
        self.rejected('callback count')

    def test_zero_initial_grant_has_no_callback(self):
        self.row('caller_0_markers_1')['callbacks'] = 1
        self.rejected('zero grant')

    def test_fitting_counter_is_exact_not_clamped(self):
        self.row('caller_256_markers_1')['result']['resources']['remaining_diagnostic_bytes'] = 0
        self.rejected('remaining diagnostic bytes')

    def test_each_sibling_occurrence_is_charged(self):
        result = self.row('caller_4096_markers_2')['result']
        result['resources']['remaining_diagnostic_bytes'] = 4096 - ORACLE.size(result['diagnostics'][0])
        self.rejected('remaining diagnostic bytes')

    def test_effective_entry_ceiling_cannot_elevate(self):
        self.row('caller_256_markers_1')['result']['sidecars'][0]['effective']['max_diagnostic_bytes'] = 4096
        self.rejected('effective diagnostic allowance')

    def test_fallback_must_keep_required_context(self):
        del self.row('caller_256_markers_1')['result']['diagnostics'][0]['job_id']
        self.rejected('fallback context')

    def test_fallback_records_exact_current_allowance(self):
        self.row('caller_256_markers_1')['result']['diagnostics'][0]['maximum_bytes'] = 255
        self.rejected('fallback allowance')

    def test_full_record_must_fit_even_with_saturated_counter(self):
        result = self.row('caller_4096_markers_1')['result']
        result['diagnostics'][0]['child_diagnostic']['detail'] += '🧭' * 4096
        result['resources']['remaining_diagnostic_bytes'] = 0
        self.rejected('diagnostic byte grant')

    def test_sidecar_copy_is_same_logical_record(self):
        self.row('caller_256_markers_1')['result']['sidecars'][0]['diagnostic']['code'] = 'changed'
        self.rejected('diagnostic sidecar copies')

    def test_parent_settlement_is_preserved(self):
        self.row('caller_4096_markers_1')['result']['ast']['nodes'][0] = 'changed'
        self.rejected('parent settlement')

    def test_lineage_request_depth_does_not_reset(self):
        self.row('lineage_64')['requests'][1]['depth'] = 1
        self.rejected('request depth')


if __name__ == '__main__':
    unittest.main()
