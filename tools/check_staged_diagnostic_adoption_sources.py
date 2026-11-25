"""Preserve pre-adoption runtime inputs and the historical byte oracle exactly."""
from __future__ import annotations
import ast
import copy
import json
from pathlib import Path
import subprocess

BASE = 'b3dca2ae6eccc4eadb0fa4d7c155b50dcf3bc3a2'
MIGRATIONS = {
    't/staged_ast_enrichment_perl_contract.t': [
        ('diagnostics => 37,', 'diagnostics => 38,'), ('mutations => 123,', 'mutations => 134,'),
        ("37, 'freezes all thirty-seven diagnostic contracts'", "38, 'freezes all thirty-eight diagnostic contracts'")],
    'rust/linkedspec-runtime/tests/staged_ast_enrichment_contract.rs': [
        ('"diagnostics": 37,', '"diagnostics": 38,'), ('"mutations": 123,', '"mutations": 134,'),
        ('            "staged_diagnostic_truncated",\n',
         '            "staged_diagnostic_truncated",\n            "staged_diagnostic_limit_exceeded",\n')],
    'dart/test/staged_ast_enrichment_contract_test.dart': [
        ("'diagnostics': 37,", "'diagnostics': 38,"), ("'mutations': 123,", "'mutations': 134,"),
        ("contract['expected_counts'])['mutations'], 123)", "contract['expected_counts'])['mutations'], 134)")],
    'julia/test/staged_ast_enrichment_contract_test.jl': [
        ('"diagnostics" => 37,', '"diagnostics" => 38,'), ('"mutations" => 123,', '"mutations" => 134,')],
    'lua/test/staged_ast_enrichment_contract_test.lua': [
        ('diagnostics = 37,', 'diagnostics = 38,'), ('mutations = 123,', 'mutations = 134,')],
}


def baseline(path):
    return subprocess.check_output(['git', 'show', BASE + ':' + path]).decode()


def expected_consumer(path):
    value = baseline(path)
    for old, new in MIGRATIONS[path]:
        assert value.count(old) == 1, path + ': inventory migration anchor'
        value = value.replace(old, new)
    return value


def verify_consumer(path, value):
    assert value == expected_consumer(path), path + ': original consumer inputs changed'


def function_source(source, name):
    node = next(node for node in ast.parse(source).body if isinstance(node, ast.FunctionDef) and node.name == name)
    return '\n'.join(source.splitlines()[node.lineno:node.end_lineno])


def main():
    for path in MIGRATIONS:
        verify_consumer(path, Path(path).read_text())
    controls = 0
    for path in MIGRATIONS:
        for suffix in ['\n# unowned oracle change\n', '\n# changed 64-byte input\n']:
            try:
                verify_consumer(path, Path(path).read_text() + suffix)
            except AssertionError:
                controls += 1
            else:
                raise AssertionError('preservation corruption accepted')
    path = 'tools/check_staged_diagnostic_bytes.py'
    assert function_source(baseline(path), 'check') == function_source(Path(path).read_text(), 'check_known_pre_repair'), 'historical oracle body changed'
    path = 'capability_conformance/staged_ast_enrichment_contract.json'
    old, new = json.loads(baseline(path)), json.loads(Path(path).read_text())
    expected = copy.deepcopy(old)
    expected['policy']['diagnostic_bytes'] = new['policy']['diagnostic_bytes']  # values independently mutation-gated by the neutral checker
    expected['diagnostics'].append({'code': 'staged_diagnostic_limit_exceeded', 'required_context': ['code', 'phase']})
    expected['expected_counts'].update(diagnostics=38, mutations=134)
    additions = ['diagnostic_byte_unit', 'diagnostic_byte_charge', 'diagnostic_byte_copies', 'diagnostic_byte_fallback', 'diagnostic_byte_terminal', 'diagnostic_byte_transport', 'diagnostic_byte_terminal_charge', 'diagnostic_byte_policy_override', 'diagnostic_byte_partial_outcome', 'diagnostic_byte_success_after_zero']
    index = expected['mutation_ids'].index('policy_bounds') + 1
    expected['mutation_ids'][index:index] = additions
    index = expected['mutation_ids'].index('diagnostic_context') + 1
    expected['mutation_ids'].insert(index, 'diagnostic_terminal_context')
    assert new == expected, 'original neutral inputs or contracts changed'
    unchanged = ['tests/fixtures/staged_diagnostic_byte_cases.json',
                 'perl/LinkedSpec/StagedASTEnrichment.pm',
                 'rust/linkedspec-runtime/src/staged_ast_enrichment.rs',
                 'dart/lib/src/runtime/staged_ast_enrichment.dart',
                 'julia/src/runtime/StagedAstEnrichment.jl',
                 'lua/src/linkedspec/staged_ast_enrichment.lua']
    for path in unchanged:
        assert Path(path).read_text() == baseline(path), path + ': shared adoption changed native implementation/input'
    print(f'PASS: five whole consumers preserve every input except exact inventory migration; {controls} corruptions rejected; historical oracle, original11 and five native implementations preserved; neutral delta exact.')


if __name__ == '__main__':
    main()
