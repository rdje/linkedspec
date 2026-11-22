"""Check progressive source ownership across the Dart effect-policy extraction."""

import ast
import copy
import importlib.util
import json
import subprocess
from pathlib import Path
from unittest.mock import patch


ROOT = Path(__file__).resolve().parents[1]
BASE = 'e00770976328a86ec59590bdacd3c1a7aae80c5f'
CHECKER = 'tools/check_progressive_span_dispatch_contract.py'
CONTRACT = 'capability_conformance/progressive_span_dispatch_contract.json'
COMPILER = 'dart/lib/src/compiler/compiled_spec.dart'
POLICY = 'dart/lib/src/compiler/recognition_effect_policy.dart'
CLASSIFIER = 'dart/lib/src/action/recognition_effects.dart'
COMPILER_TOKENS = [
    'validateProgressiveSpanDispatchContract',
    "import 'recognition_effect_policy.dart';",
    'validateCompiledRecognitionEffects(compiled);',
]
EXTRACTED = [
    {'path': POLICY, 'tokens': [
        "import '../action/recognition_effects.dart';",
        'void validateCompiledRecognitionEffects(CompiledSpec compiled)',
        'effects.visitBlock(payload.actionAst, compiled.functionRegistry);',
        'validateRecognitionEffectGraph({',
    ]},
    {'path': CLASSIFIER, 'tokens': [
        'String recognitionExpressionBaseEffect(',
        "ActionProgressiveDispatchSpanExpr() ||\n"
        "  ActionStagedParseJobExpr() => 'parser_registry_or_staged_dispatch',",
    ]},
]


def historical(path):
    return subprocess.check_output(['git', 'show', f'{BASE}:{path}'], cwd=ROOT)


def main():
    document = json.loads((ROOT / CONTRACT).read_text())
    expected = json.loads(historical(CONTRACT))
    rows = expected['current_boundary']['dart_carriers']['marker_rows']
    assert len(rows) == expected['expected_counts']['dart_carrier_paths'] == 8
    assert rows[3]['path'] == COMPILER
    rows[3]['tokens'] = COMPILER_TOKENS
    rows.extend(copy.deepcopy(EXTRACTED))
    expected['expected_counts']['dart_carrier_paths'] = 10
    assert document == expected, 'unrelated progressive contract or rollout drift'

    def without_owners(source):
        tree = ast.parse(source)
        tree.body = [node for node in tree.body if not (
            isinstance(node, ast.Assign) and any(
                isinstance(target, ast.Name) and target.id == 'CURRENT_BOUNDARY'
                for target in node.targets))]
        return ast.dump(tree)

    assert without_owners(historical(CHECKER)) == without_owners(
        (ROOT / CHECKER).read_bytes()), 'original checker/control logic changed'
    sources = {ROOT / path: (ROOT / path).read_text()
               for path in (COMPILER, POLICY, CLASSIFIER)}
    for path, source in sources.items():
        assert path.read_bytes() == historical(path.relative_to(ROOT).as_posix())

    spec = importlib.util.spec_from_file_location('progressive_owner_check', ROOT / CHECKER)
    check = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(check)
    check.validate_contract(document)
    original_read = Path.read_text
    cases = []
    for row in [{'path': COMPILER, 'tokens': COMPILER_TOKENS}, *EXTRACTED]:
        path = ROOT / row['path']
        for token in row['tokens']:
            assert token in sources[path]
            cases.append(({path: sources[path].replace(token, 'MISSING')},
                          f"Dart carrier is missing {token}: {row['path']}"))
    classification = EXTRACTED[1]['tokens'][1]
    cases.append(({
        ROOT / CLASSIFIER: sources[ROOT / CLASSIFIER].replace(classification, 'MISSING'),
        ROOT / COMPILER: sources[ROOT / COMPILER] + '\n// parser_registry_or_staged_dispatch\n',
    }, f'Dart carrier is missing {classification}: {CLASSIFIER}'))
    for changes, expected_error in cases:
        def read(path, *args, **kwargs):
            return changes[path] if path in changes else original_read(path, *args, **kwargs)

        with patch.object(Path, 'read_text', new=read):
            try:
                check.validate_contract(document)
            except check.ContractError as error:
                assert str(error) == expected_error, (expected_error, error)
            else:
                raise AssertionError('missing effect-owner edge admitted')
    original_is_file = Path.is_file
    for missing in (POLICY, CLASSIFIER):
        with patch.object(Path, 'is_file', new=lambda path: (
                False if path == ROOT / missing else original_is_file(path))):
            try:
                check.validate_contract(document)
            except check.ContractError as error:
                assert str(error) == f'Dart carrier path is missing: {missing}'
            else:
                raise AssertionError('missing effect owner admitted: ' + missing)
    assert all(path.read_text() == source for path, source in sources.items())
    for path, token in (
        ('t/progressive_span_dispatch_perl_contract.t', 'dart_carrier_paths => 8,'),
        ('rust/linkedspec-runtime/tests/progressive_span_dispatch_contract.rs',
         '"dart_carrier_paths": 8,'),
        ('julia/test/progressive_span_dispatch_contract_test.jl',
         '"dart_carrier_paths" => 8,'),
        ('lua/test/progressive_span_dispatch_contract_test.lua', 'dart_carrier_paths = 8,'),
    ):
        before = historical(path).decode()
        assert before.count(token) == 1, path
        assert (ROOT / path).read_text() == before.replace(token, token.replace('8', '10'))
    print('dart-progressive-owners: PASS exact Git metadata delta8-to10; '
          'original checker/116 controls unchanged; 9 source denials, '
          'wrong-location denial and 2 missing-file denials; '
          'Dart implementation owners unchanged; four other consumers count-only')


if __name__ == '__main__':
    main()
