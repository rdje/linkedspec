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
         '            "staged_diagnostic_truncated",\n            "staged_diagnostic_limit_exceeded",\n'),
        ('use std::time::{SystemTime, UNIX_EPOCH};\n',
         'use std::time::{SystemTime, UNIX_EPOCH};\n\n#[path = "support/offline_cargo.rs"]\nmod offline_cargo;\n'),
        ('    .expect("write emitted staged-AST manifest");\n',
         '    .expect("write emitted staged-AST manifest");\n'
         '    offline_cargo::seed_workspace_lock(&project.root).expect("seed emitted staged-AST Cargo.lock");\n')],
    'dart/test/staged_ast_enrichment_contract_test.dart': [
        ("'diagnostics': 37,", "'diagnostics': 38,"), ("'mutations': 123,", "'mutations': 134,"),
        ("contract['expected_counts'])['mutations'], 123)", "contract['expected_counts'])['mutations'], 134)")],
    'julia/test/staged_ast_enrichment_contract_test.jl': [
        ('"diagnostics" => 37,', '"diagnostics" => 38,'), ('"mutations" => 123,', '"mutations" => 134,')],
    'lua/test/staged_ast_enrichment_contract_test.lua': [
        ('diagnostics = 37,', 'diagnostics = 38,'), ('mutations = 123,', 'mutations = 134,')],
}
PERL_MARKER_PARENT = 'f317a7f137f9239d64ff53a1da390bdc76f63233'
PERL_MARKER_COMMIT = '87c6c4619262de95a738ccde2fc0ce972a231ac6'
PERL_MARKER_SOURCE = 'perl/LinkedSpec/StagedASTEnrichment.pm'
PERL_MARKER_DISPATCH_BASE = 'e9151ecae08afa3e303ccbf24f07b83904822a36'
PERL_MARKER_DISPATCH_SHA256 = '0748c85796710b8887cf20b37b093054d172b5cdef14eca6f9db246e412110ce'
JULIA_STAGED_PARENT = '0464344d469b8441624773aa269a2af9e80ae765'
JULIA_STAGED_COMMIT = '01ef62e3151c10be4325fda775c1e5e1549b7187'
STAGED_SUCCESSORS = {
    't/staged_ast_enrichment_perl_contract.t': (
        (PERL_MARKER_PARENT, PERL_MARKER_COMMIT,
         '0d3889b281ed9e257ebf117d5aa2cb6e459bf3045dab504a5ed962629835f176'),),
    PERL_MARKER_SOURCE: (
        (PERL_MARKER_PARENT, PERL_MARKER_COMMIT,
         '24e54ff47b7704d914e7ade95292e3d0f7a4b0c647a771c77f5c6afab098621c'),),
    'julia/test/staged_ast_enrichment_contract_test.jl': (
        (JULIA_STAGED_PARENT, JULIA_STAGED_COMMIT,
         '6bc7a8a86ede9f03962a8c6afdc44d903e26bd2ab81e73688d460712d8bab969'),
        (JULIA_STAGED_COMMIT, 'cd079f3d9e4f21f72fd577e247ba8301b2ac65ae',
         '4b0ad3b08a3271984ad7c319c749dfc6a47aec26ea8fda12ec2692d4d8205086'),),
    'julia/src/runtime/StagedAstEnrichment.jl': (
        (JULIA_STAGED_PARENT, JULIA_STAGED_COMMIT,
         '9bc87519c530811e14618a2b5f38a2849a1a2399cfa93f17663a12690a1668c2'),),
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


def reviewed_successor(path, previous):
    for parent, commit, fingerprint in STAGED_SUCCESSORS.get(path, ()):
        actual_parent = subprocess.check_output(['git', 'rev-parse', commit + '^1']).decode().strip()
        assert actual_parent == parent, path + ': staged successor parent changed'
        assert baseline(path, parent) == previous, path + ': staged successor preimage changed'
        previous = baseline(path, commit)
        assert hashlib.sha256(previous.encode()).hexdigest() == fingerprint, path + ': staged successor changed'
    return previous


@cache
def expected_consumer(path):
    value = baseline(path)
    for old, new in MIGRATIONS[path]:
        assert value.count(old) == 1, path + ': inventory migration anchor'
        value = value.replace(old, new)
    seed = lua_seed_successor(path, value)
    return lua_consumer_image(path, seed) if path == LUA_SEED_PATHS[1] else reviewed_successor(path, seed)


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
        original = Path(path).read_text()
        candidates = [original + '\n# unowned oracle change\n', original + '\n# changed 64-byte input\n']
        if path in STAGED_SUCCESSORS:
            candidates.append(baseline(path, STAGED_SUCCESSORS[path][-1][0]))
        for candidate in candidates:
            try:
                verify_consumer(path, candidate)
            except AssertionError as error:
                assert str(error) == path + ': original consumer inputs changed'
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
        PERL_MARKER_SOURCE,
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
        elif path == PERL_MARKER_SOURCE:
            assert reviewed_successor(path, expected) == baseline(path, PERL_MARKER_DISPATCH_BASE), (
                path + ': Perl marker dispatch preimage changed')
            assert hashlib.sha256(actual.encode()).hexdigest() == PERL_MARKER_DISPATCH_SHA256, (
                path + ': unreviewed Perl marker dispatch')
        else:
            assert actual == reviewed_successor(path, expected), path + ': unreviewed diagnostic implementation/input change'
    print(f'PASS: five whole consumers, exact inventory and reviewed Perl, Julia and Lua transitions, {controls} corruption rejections, '
          'historical oracle and original fixture, and exact neutral delta.')


if __name__ == '__main__':
    main()
