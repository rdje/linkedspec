"""Check the Dart component gate's direct and complete-wrapper registrations."""

import copy
import importlib.util
import json
import subprocess
from pathlib import Path
from unittest.mock import patch


ROOT = Path(__file__).resolve().parents[1]
CI = ROOT / 'tools/run_ci_local.sh'
FORMATTER = ROOT / 'tools/test_dart_format_verification.py'
WRAPPED = ('bash "$REPO_ROOT/tools/run_python_project_data.sh" '
           'tools/test_dart_format_verification.py --complete')
DIRECT = 'bash "$REPO_ROOT/tools/run_dart_local.sh"'
TRACKED = 'require_tracked_file tools/test_dart_format_verification.py'
BACKEND_CALL = "subprocess.run(['bash', str(GATE)], cwd=ROOT, env=base_env)"


def replace_once(source, old, new):
    if source.count(old) != 1:
        raise AssertionError(f'expected one registration marker: {old}')
    return source.replace(old, new)


def main():
    ci = CI.read_text(encoding='utf-8')
    formatter = FORMATTER.read_text(encoding='utf-8')
    original_read = Path.read_text
    original_is_file = Path.is_file
    missing_registration = 'canonical driver omits the registered Dart backend driver'
    missing_backend = 'Dart complete formatter wrapper omits the registered backend gate'
    cases = [
        ('current complete wrapper', ci, formatter, True, None),
        ('legacy direct gate', replace_once(ci, WRAPPED, DIRECT), '', False, None),
        ('focused only', replace_once(ci, WRAPPED, WRAPPED.removesuffix(' --complete')),
         formatter, True, missing_registration),
        ('lookalike flag', replace_once(ci, WRAPPED, WRAPPED + '-skip'),
         formatter, True, missing_registration),
        ('commented invocation', replace_once(ci, WRAPPED, '# ' + WRAPPED),
         formatter, True, missing_registration),
        ('unregistered producer', replace_once(ci, TRACKED, '# ' + TRACKED),
         formatter, True, missing_registration),
        ('missing producer', ci, formatter, False, missing_registration),
        ('wrong backend', ci,
         replace_once(formatter, "GATE = ROOT / 'tools/run_dart_local.sh'",
                      "GATE = ROOT / 'tools/wrong_backend.sh'"), True, missing_backend),
        ('missing complete branch', ci,
         replace_once(formatter, 'if args.complete:', 'if False:'),
         True, missing_backend),
        ('missing backend execution', ci,
         replace_once(formatter, BACKEND_CALL, "subprocess.run(['true'])"),
         True, missing_backend),
    ]
    cursor = None
    for name in ('check_rule_local_cursor_contract', 'check_root_rule_selection_contract'):
        spec = importlib.util.spec_from_file_location(name, ROOT / f'tools/{name}.py')
        check = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(check)
        if name == 'check_rule_local_cursor_contract':
            cursor = check
        contract = check.CONTRACT_PATH.read_text(encoding='utf-8')
        for label, ci_source, formatter_source, present, expected in cases:
            def read(path, *args, **kwargs):
                if path == CI:
                    return ci_source
                if path == FORMATTER:
                    return formatter_source
                return original_read(path, *args, **kwargs)

            def is_file(path):
                return present if path == FORMATTER else original_is_file(path)

            with (
                patch.object(Path, 'read_text', new=read),
                patch.object(Path, 'is_file', new=is_file),
            ):
                try:
                    check.validate_contract(json.loads(contract))
                except check.ContractError as error:
                    if expected is None or str(error) != expected:
                        raise AssertionError((name, label, expected, str(error))) from error
                else:
                    if expected is not None:
                        raise AssertionError((name, label, 'missing registration admitted'))
        print(f'dart-gate-registration: PASS {name}: complete/direct controls; '
              '8 source denials; source bytes unchanged')
    if CI.read_text(encoding='utf-8') != ci or FORMATTER.read_text(encoding='utf-8') != formatter:
        raise AssertionError('registration proof changed source files')

    baseline = json.loads(subprocess.check_output(
        ['git', 'show', 'e00770976328a86ec59590bdacd3c1a7aae80c5f:'
         'capability_conformance/rule_local_cursor_contract.json'], cwd=ROOT))
    current = json.loads(cursor.CONTRACT_PATH.read_text(encoding='utf-8'))
    expected = copy.deepcopy(baseline)
    inventory = expected['migration_inventory']
    assert inventory['expected_file_count'] == 79
    new_path = 'dart/test/structural_regex_case_options_test.dart'
    next(group for group in inventory['groups']
         if group['kind'] == 'dart_backend')['paths'].append(new_path)
    inventory['expected_file_count'] = 80
    for record in expected['public_contract']['documents']:
        if record['path'] == 'docs/TASK_TREE.md':
            # This is an immutable closeout anchor, not the live token census.
            continue
        record['required_markers'] = [
            marker.replace('79 migration', '80 migration').replace('at 79 files', 'at 80 files')
            for marker in record['required_markers']]
    assert current == expected, 'cursor semantic/rollout/diagnostic or other inventory drift'
    observed = cursor.observed_inventory(inventory['scan_roots'], inventory['token_patterns'])
    original_paths = {name for group in baseline['migration_inventory']['groups']
                      for name in group['paths']}
    assert len(original_paths) == 79 and observed == original_paths | {new_path}
    unknown = 'dart/test/unowned_future_mode_test.dart'
    for label, population in (
            ('missing new source', observed - {new_path}),
            ('extra unowned source', observed | {unknown}),
            ('same-count replacement', observed - {new_path} | {unknown})):
        with patch.object(cursor, 'observed_inventory', return_value=population):
            try:
                cursor.validate_contract(current)
            except cursor.ContractError as error:
                assert str(error).startswith('migration inventory drifted;'), (label, error)
            else:
                raise AssertionError('census omission admitted: ' + label)
    original_test = subprocess.check_output(
        ['git', 'show', f'e00770976328a86ec59590bdacd3c1a7aae80c5f:{new_path}'], cwd=ROOT)
    assert (ROOT / new_path).read_bytes() == original_test
    print('dart-gate-registration: PASS exact Git inventory delta79-to80; '
          '3 census denials; original semantic/rollout/diagnostic inputs and Dart test unchanged')


if __name__ == '__main__':
    main()
