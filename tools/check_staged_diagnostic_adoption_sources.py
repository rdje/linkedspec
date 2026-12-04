"""Preserve pre-adoption runtime inputs and the historical byte oracle exactly."""
from __future__ import annotations
import ast
import copy
from functools import cache
import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess

BASE = 'b3dca2ae6eccc4eadb0fa4d7c155b50dcf3bc3a2'
LUA_SEED_PARENT = 'a915b250f213b79265aefb45857ce9de475c0733'
LUA_SEED_COMMIT = '45e397d25fe13f3cf836a47e9ad79867cdb5e959'
LUA_SEED_PATHS = (
    'lua/src/linkedspec/staged_ast_enrichment.lua',
    'lua/test/staged_ast_enrichment_contract_test.lua',
)
LUA_STAGED_NATIVE_SHA256 = (
    'd8777d0663cfd1a36548d5ea416f3fd94ca60bb9e096b09a4a0f7ad6e1b5416d',
    'ddf31d6fe7dac405eec93a9557b9015f7a921704a0421395ba0a7fccb2ee94c8',
)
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


def baseline(path, revision=BASE):
    return subprocess.check_output(['git', 'show', revision + ':' + path]).decode()


def lua_seed_successor(path, previous):
    if path not in LUA_SEED_PATHS:
        return previous
    parent = subprocess.check_output(['git', 'rev-parse', LUA_SEED_COMMIT + '^1']).decode().strip()
    assert parent == LUA_SEED_PARENT, 'Lua seed commit parent changed'
    assert baseline(path, parent) == previous, path + ': diagnostic adoption preimage changed'
    successor = baseline(path, LUA_SEED_COMMIT)
    assert successor != previous, path + ': empty Lua seed transition'
    return successor


def lua_consumer_image(path, seed):
    auditor = Path(__file__).resolve().parents[1] / 'tests/language-readiness/verify_objectives.py'
    spec = importlib.util.spec_from_file_location('lua_diagnostic_source_audit', auditor)
    audit = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(audit)
    _, before, transitions = next(row for row in audit.LUA_AUDIT_TRANSITIONS if row[0] == path)
    parent, commit, digest = transitions[0]
    assert (parent, commit) == (LUA_SEED_PARENT, LUA_SEED_COMMIT), 'Lua consumer seed transition changed'
    images = audit.current_image_admissions(audit.read_relative)
    assert images.image(commit, path, digest) == seed.encode(), path + ': Lua seed consumer changed'
    _, current = audit.lua_audit_images(path, before, transitions, images)
    return current.decode()


@cache
def expected_consumer(path):
    value = baseline(path)
    for old, new in MIGRATIONS[path]:
        assert value.count(old) == 1, path + ': inventory migration anchor'
        value = value.replace(old, new)
    seed = lua_seed_successor(path, value)
    return lua_consumer_image(path, seed) if path == LUA_SEED_PATHS[1] else seed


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
    native_inputs = [
        'tests/fixtures/staged_diagnostic_byte_cases.json',
        'perl/LinkedSpec/StagedASTEnrichment.pm',
        'rust/linkedspec-runtime/src/staged_ast_enrichment.rs',
        'dart/lib/src/runtime/staged_ast_enrichment.dart',
        'julia/src/runtime/StagedAstEnrichment.jl',
        LUA_SEED_PATHS[0],
    ]
    for path in native_inputs:
        expected = lua_seed_successor(path, baseline(path))
        actual = Path(path).read_text()
        if path == LUA_SEED_PATHS[0]:
            images = tuple(hashlib.sha256(value.encode()).hexdigest() for value in (expected, actual))
            assert images == LUA_STAGED_NATIVE_SHA256, path + ': unreviewed Lua staged source transition'
        else:
            assert actual == expected, path + ': unreviewed diagnostic implementation/input change'
    print(f'PASS: five whole consumers, exact inventory and reviewed Lua transitions, {controls} corruption rejections, '
          'historical oracle and original fixture, and exact neutral delta.')


if __name__ == '__main__':
    main()
