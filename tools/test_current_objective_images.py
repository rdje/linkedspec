"""Exercise exact product-source admission without changing historical images."""

import ast
import importlib.util
from pathlib import Path
import subprocess


ROOT = Path(__file__).resolve().parents[1]
REVIEW = 'e00770976328a86ec59590bdacd3c1a7aae80c5f'
EXPECTED = {
    'dart/lib/src/action/action_parser.dart',
    'dart/lib/src/compiler/compiled_spec.dart',
    'dart/lib/src/runtime/interpreter.dart',
    'dart/test/source_emitter_test.dart',
    'perl/LinkedSpec/ActionIR/Contracts.pm',
    'perl/LinkedSpec/Compiler.pm',
    'rust/linkedspec-core/src/expr.rs',
    'rust/linkedspec-runtime/src/engine.rs',
}
FIRST = {
    'dart/lib/linkedspec_dart.dart',
    'dart/lib/src/action/action_contracts.dart',
    'dart/lib/src/runtime/matching.dart',
    'dart/test/inter_match_gap_capture_contract_test.dart',
    'dart/test/recursive_observation_contract_test.dart',
    't/generated_source_contract.t',
    't/recursive_observation_perl_contract.t',
}


def git(*args):
    return subprocess.check_output(['git', *args], cwd=ROOT)


def main():
    spec = importlib.util.spec_from_file_location(
        'current_product_audit', ROOT / 'tests/language-readiness/verify_objectives.py')
    audit = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(audit)
    factory_stage = audit.owned_factory_source_stage()
    reference_predecessor = factory_stage.reference_scope_migration.read_before
    constructor_stage = factory_stage.constructor_admission
    runtime_stage = factory_stage.runtime_successor
    diagnostic_stage = constructor_stage.staged_diagnostic_admission
    diagnostic_base = 'b3dca2ae6eccc4eadb0fa4d7c155b50dcf3bc3a2'
    for name in diagnostic_stage.SOURCES:
        assert diagnostic_stage.read_before(name) == git('show', f'{diagnostic_base}:{name}')
        assert diagnostic_stage.read(name) == reference_predecessor(name)
    for name in constructor_stage.SOURCES:
        assert constructor_stage.read_before(name) == git('show', f'6d79b3cbb315075bef57883e5bd37bcc5424aab9:{name}')
        assert constructor_stage.read(name) == git('show', f'{diagnostic_base}:{name}')
    previous_auditor = git('show', f'{diagnostic_base}:tests/language-readiness/verify_objectives.py').decode()
    current_auditor = (ROOT / 'tests/language-readiness/verify_objectives.py').read_text()
    for identity in ('owned_constructor_admission_stage', 'owned_dart_runtime_successor_stage'):
        old_node = next(node for node in ast.parse(previous_auditor).body
                        if isinstance(node, ast.FunctionDef) and node.name == identity)
        current_node = next(node for node in ast.parse(current_auditor).body
                            if isinstance(node, ast.FunctionDef) and node.name == identity)
        assert ast.get_source_segment(previous_auditor, old_node) == ast.get_source_segment(current_auditor, current_node)
    runtime_name = 'dart/lib/src/runtime/interpreter.dart'
    assert runtime_stage.read_before(runtime_name) == git('show', f'{REVIEW}:{runtime_name}')
    previous_runtime = runtime_stage.before[runtime_name]
    for transition in runtime_stage.report()['committed_transitions']:
        parent, commit = transition['activation_commit'], transition['source_commit']
        assert git('rev-parse', commit + '^1').decode().strip() == parent
        assert previous_runtime == git('show', f'{parent}:{runtime_name}')
        assert audit.digest(previous_runtime) == transition['before_sha256']
        previous_runtime = git('show', f'{commit}:{runtime_name}')
        assert audit.digest(previous_runtime) == transition['current_sha256']
    assert previous_runtime == git('show', f'6d79b3cbb315075bef57883e5bd37bcc5424aab9:{runtime_name}')
    post_constructor = runtime_stage.current_successor
    assert post_constructor.read_before(runtime_name) == previous_runtime
    for transition in post_constructor.report()['committed_transitions']:
        parent, commit = transition['activation_commit'], transition['source_commit']
        assert git('rev-parse', commit + '^1').decode().strip() == parent
        assert previous_runtime == git('show', f'{parent}:{runtime_name}')
        assert audit.digest(previous_runtime) == transition['before_sha256']
        previous_runtime = git('show', f'{commit}:{runtime_name}')
        assert audit.digest(previous_runtime) == transition['current_sha256']
    assert previous_runtime == post_constructor.read(runtime_name) == (ROOT / runtime_name).read_bytes()
    constructor_controls = audit.falsify_current_source_stage(
        audit.owned_current_constructor_admission_stage, reference_predecessor)
    diagnostic_controls = audit.falsify_current_source_stage(
        audit.owned_staged_diagnostic_admission_stage, reference_predecessor)
    assert len(diagnostic_controls) == 16
    runtime_successor_controls = audit.falsify_current_source_stage(
        audit.owned_current_dart_runtime_successor_stage, audit.read_relative)
    post_constructor_controls = audit.falsify_current_source_stage(audit.owned_dart_post_constructor_stage)
    assert len(post_constructor_controls) == 4
    assert len(constructor_controls) == 11 and len(runtime_successor_controls) == 4
    matching_stage = factory_stage.matching_successor
    matching_name = 'dart/lib/src/runtime/matching.dart'
    previous_matching = git('show', f'{REVIEW}:{matching_name}')
    assert matching_stage.read_before(matching_name) == previous_matching
    for transition in matching_stage.report()['committed_transitions']:
        parent, commit = transition['activation_commit'], transition['source_commit']
        assert git('rev-parse', commit + '^1').decode().strip() == parent
        assert previous_matching == git('show', f'{parent}:{matching_name}')
        assert audit.digest(previous_matching) == transition['before_sha256']
        previous_matching = git('show', f'{commit}:{matching_name}')
        assert audit.digest(previous_matching) == transition['current_sha256']
    assert previous_matching == matching_stage.read(matching_name) == (ROOT / matching_name).read_bytes()
    matching_controls = audit.falsify_current_source_stage(audit.owned_dart_matching_successor_stage)
    assert len(matching_controls) == 4
    diagnostic_sources = factory_stage.diagnostic_sources
    assert len(diagnostic_sources.SOURCES) == 14 and len(diagnostic_sources.SUPPORT) == 1
    lua_seed_parent = 'a915b250f213b79265aefb45857ce9de475c0733'
    lua_staged_sources = {
        'lua/src/linkedspec/staged_ast_enrichment.lua',
        'lua/test/staged_ast_enrichment_contract_test.lua',
    }
    for name in diagnostic_sources.SOURCES:
        assert diagnostic_sources.read_before(name) == git('show', f'{REVIEW}:{name}')
        expected = (git('show', f'{lua_seed_parent}:{name}') if name in lua_staged_sources
                    else (ROOT / name).read_bytes())
        assert diagnostic_sources.read(name) == expected
    previous_diagnostics = dict(diagnostic_sources.before)
    native_transitions = diagnostic_sources.report()['committed_transitions']
    assert len(native_transitions) == 6
    changed_native = set()
    for transition in native_transitions:
        name = transition['path']
        parent, commit = transition['activation_commit'], transition['source_commit']
        assert git('rev-parse', commit + '^1').decode().strip() == parent
        assert previous_diagnostics[name] == git('show', f'{parent}:{name}')
        assert audit.digest(previous_diagnostics[name]) == transition['before_sha256']
        previous_diagnostics[name] = git('show', f'{commit}:{name}')
        assert audit.digest(previous_diagnostics[name]) == transition['current_sha256']
        changed_native.add(name)
    assert len(changed_native) == 5
    for name in changed_native:
        assert previous_diagnostics[name] == diagnostic_sources.read(name)
    lua_predecessor = audit.lua_audit_predecessor(reference_predecessor)
    diagnostic_source_controls = audit.falsify_current_source_stage(
        audit.owned_staged_diagnostic_source_stage, lua_predecessor)
    assert len(diagnostic_source_controls) == 57
    images = audit.current_image_admissions(factory_stage.read_before)
    # The scanner successor must retain the actual earlier alias validator.
    scanner_commit = '6fd927d796196589ee5648af0c6f67373e896d48'
    scanner_parent = '51bd556efc0760f06175e62bba39c4657531cd9e'
    action_name = 'dart/lib/src/action/action_parser.dart'
    alias_source = git('show', f'{scanner_parent}:{action_name}')
    old_tree = ast.parse(git('show', f'{scanner_parent}:tests/language-readiness/verify_objectives.py'))
    old_function = next(node for node in old_tree.body
                        if isinstance(node, ast.FunctionDef)
                        and node.name == 'owned_dart_action_source_stage')
    old_namespace = dict(audit.__dict__)
    exec(compile(ast.Module(body=[old_function], type_ignores=[]),
                 '<committed-alias-validator>', 'exec'), old_namespace)
    alias_read = lambda name: alias_source if name == action_name else factory_stage.read_before(name)
    previous_action = old_namespace['owned_dart_action_source_stage'](alias_read, images)
    action = audit.owned_dart_action_source_stage(factory_stage.read_before, images)
    action_report = action.report()
    assert action_report['previous_alias_admission'] == previous_action.report()
    scanner = action_report['committed_scanner_transition']
    assert scanner['owner'] == 'DART-STARTUP-READING.2.2.1'
    assert scanner['activation_commit'] == scanner_parent
    assert scanner['source_commit'] == scanner_commit
    assert git('rev-parse', scanner_commit + '^1').decode().strip() == scanner_parent
    assert audit.digest(alias_source) == scanner['before_sha256']
    assert audit.digest(git('show', f'{scanner_commit}:{action_name}')) == scanner['current_sha256']
    scanner_source = git('show', f'{scanner_commit}:{action_name}')
    scanner_read = lambda name: scanner_source if name == action_name else factory_stage.read_before(name)
    prior_tree = ast.parse(git('show', '6d79b3cbb315075bef57883e5bd37bcc5424aab9:tests/language-readiness/verify_objectives.py'))
    prior_function = next(node for node in prior_tree.body
                          if isinstance(node, ast.FunctionDef)
                          and node.name == 'owned_dart_action_source_stage')
    prior_namespace = dict(audit.__dict__)
    exec(compile(ast.Module(body=[prior_function], type_ignores=[]),
                 '<committed-scanner-validator>', 'exec'), prior_namespace)
    prior_action = prior_namespace['owned_dart_action_source_stage'](scanner_read, images)
    assert action_report['previous_scanner_admission'] == prior_action.report()
    mixed = action_report['committed_mixed_transition']
    mixed_commit = 'cd780538349471bb7c740771b18c99d9db776751'
    mixed_parent = '2119a1c9bfb41fc7b1765150dd9cd439a1b3db79'
    assert mixed['owner'] == 'DART-STARTUP-READING.2.9.1'
    assert mixed['source_commit'] == mixed_commit
    assert mixed['activation_commit'] == mixed_parent
    assert git('rev-parse', mixed_commit + '^1').decode().strip() == mixed_parent
    assert scanner_source == git('show', f'{mixed_parent}:{action_name}')
    assert audit.digest(scanner_source) == mixed['before_sha256']
    current_action = git('show', f'{mixed_commit}:{action_name}')
    assert audit.digest(current_action) == mixed['current_sha256']
    assert (ROOT / action_name).read_bytes() == current_action
    for predecessor_read in (alias_read, scanner_read):
        try:
            audit.owned_dart_action_source_stage(predecessor_read, images)
        except ValueError as error:
            assert str(error) == 'unreviewed artifact CI source: ' + action_name
        else:
            raise AssertionError('predecessor admitted as current control-head source')
    read, _ = audit.phase0_fixture_reader(action.read_before, images)
    sources = {row['path']: {'sha256': row['historical_sha256']} for row in images.report()}
    current = {name: (ROOT / name).read_bytes() for name in sources}
    rows = images.verify(sources, read)
    old = {row['path']: row for row in images.baseline.report()}
    assert {row['path'] for row in rows if 'previous_current_admission' in row} == EXPECTED
    assert set(images.baseline.additional.rows) == FIRST
    assert 'rust/Cargo.toml' not in images.rows
    assert audit.falsify_first_image_evolution_overlap() == ['existing-numeric-evolution']
    for row in rows:
        name = row['path']
        if name in EXPECTED:
            assert row['previous_current_admission'] == old[name]
            assert row['activation_commit'] == REVIEW
            assert read(name) == git('show', f'{REVIEW}:{name}')
            previous = git('show', f"{old[name]['activation_commit']}:{name}")
            assert audit.digest(previous) == old[name]['current_sha256']
            assert audit.digest(read(name)) == row['current_sha256']
            assert row['historical_sha256'] == old[name]['historical_sha256']
            assert images.read_predecessor(name, read) == images.baseline.read_predecessor(name, read)
        else:
            assert row == old[name], name
        if name in FIRST:
            previous_revision = ('8ea0c1107889b02e68eeb874970ecdbb4bb41ab2'
                                 if name == 'dart/lib/src/runtime/matching.dart'
                                 else '2aeed31ff571025cff1040593015683400caa7c0')
            assert row['prior_revision'] == previous_revision
            assert row['activation_commit'] == REVIEW
            assert read(name) == git('show', f'{REVIEW}:{name}')
            if name != matching_name:
                assert current[name] == read(name)
            assert audit.digest(git('show', f'{previous_revision}:{name}')) == row['historical_sha256']
    rejected = images.falsify(sources, read)
    assert set(rejected) == set(old), 'existing current-image denial population changed'
    declarations = list(audit.PRODUCT_IMAGE_TRANSITIONS)
    first = declarations[0]
    def changed(index, value):
        row = tuple(value if i == index else item for i, item in enumerate(first))
        return [row, *declarations[1:]]
    blob = git('rev-parse', f'{REVIEW}:{first[0]}').decode().strip()
    controls = [
        ('duplicate', declarations + declarations[:1], REVIEW, 'product image declarations'),
        ('reordered', declarations[::-1], REVIEW, 'product image declarations'),
        ('unexpected-path', changed(0, 'tools/unreviewed-source.py'), REVIEW, 'product image scope'),
        ('prior-revision', changed(1, REVIEW), REVIEW, 'product image predecessor mismatch'),
        ('prior-hash', changed(2, '0' * 64), REVIEW, 'product image predecessor mismatch'),
        ('current-hash', changed(3, '0' * 64), REVIEW, 'committed source image mismatch:'),
        ('omitted', declarations[1:], REVIEW, 'unreviewed current source image:'),
        ('old-current-revision', declarations, first[1], 'committed source image mismatch:'),
        ('blob-revision', declarations, blob, 'image revision is not a commit'),
    ]
    for label, candidate, revision, expected in controls:
        try:
            audit.CurrentProductImageAdmissions(images.baseline, candidate, revision).verify(sources, read)
        except ValueError as error:
            assert str(error).startswith(expected), (label, error)
        else:
            raise AssertionError('product image control admitted: ' + label)
    assert images.falsify_declarations(sources, read) == [row[0] for row in controls]
    storage_name = 'doctrine/project_data_storage/perl_temporary_owners.json'
    storage_before = (ROOT / storage_name).read_bytes()
    storage_read, storage = audit.perl_storage_support_reader(factory_stage.read_before, images)
    assert storage_read(storage_name) == git('show', f'{REVIEW}:{storage_name}')
    assert storage['activation_commit'] == REVIEW
    assert storage['actual_current_sha256'] == audit.digest(factory_stage.read_before(storage_name))
    storage_controls = audit.falsify_perl_storage_support(images)
    assert len(storage_controls) == 7
    assert (ROOT / storage_name).read_bytes() == storage_before
    numeric_name = 'rust/linkedspec-core/src/lib.rs'
    numeric_before = (ROOT / numeric_name).read_bytes()
    numeric_read, numeric = audit.numeric_support_reader(audit.read_relative, images)
    assert numeric_read(numeric_name) == git('show', f'b370de8d31e3f38da6abf8ed4702a523aa3d6d97:{numeric_name}')
    assert numeric['source_commit'] == REVIEW
    assert numeric_before == git('show', f'{REVIEW}:{numeric_name}')
    numeric_controls = audit.falsify_current_numeric_support(images)
    assert len(numeric_controls) == 3
    assert (ROOT / numeric_name).read_bytes() == numeric_before
    ci_stage = audit.owned_dart_ci_stage()
    for name in ci_stage.SOURCES:
        assert ci_stage.read_before(name) == git('show', f'{REVIEW}:{name}')
    ci_controls = audit.falsify_owned_dart_ci()
    assert len(ci_controls) == 10
    historical_ci = audit.task_index_ci_stage(ci_stage.read_before)
    restored_ci = historical_ci.restore('tools/run_ci_local.sh', ci_stage.before['tools/run_ci_local.sh'])
    assert restored_ci == git('show', 'fa808b5042afabca693f710f5feee1e66ad22c8b:tools/run_ci_local.sh')
    progressive = audit.owned_progressive_source_stage()
    expected_progressive = {
        'capability_conformance/progressive_span_dispatch_contract.json',
        'tools/check_progressive_span_dispatch_contract.py',
        'dart/test/progressive_span_dispatch_contract_test.dart',
        'julia/test/progressive_span_dispatch_contract_test.jl',
        'lua/test/progressive_span_dispatch_contract_test.lua',
        'rust/linkedspec-runtime/tests/progressive_span_dispatch_contract.rs',
        't/progressive_span_dispatch_perl_contract.t',
    }
    assert set(progressive.before) == expected_progressive
    progressive_current = {name: (ROOT / name).read_bytes() for name in expected_progressive}
    for name in expected_progressive:
        assert progressive.read_before(name) == git('show', f'{REVIEW}:{name}')
        assert progressive_current[name] != progressive.before[name]
    assert not expected_progressive & set(images.rows), 'prior image ownership crossed'
    progressive_controls = audit.falsify_owned_progressive_sources()
    assert len(progressive_controls) == 29
    assert all((ROOT / name).read_bytes() == value for name, value in progressive_current.items())
    action_name = 'dart/lib/src/action/action_parser.dart'
    assert action.SOURCES == (action_name,) and action.SUPPORT == ()
    assert action.read_before(action_name) == git('show', f'{REVIEW}:{action_name}')
    assert current[action_name] != action.before[action_name]
    assert action.report()['sources'][0]['current_sha256'] == audit.digest(current[action_name])
    action_controls = audit.falsify_owned_dart_action_source()
    assert action_controls == ['appended', 'missing', 'prior', 'input']
    storage_stage = audit.owned_dart_storage_source_stage()
    dart_storage_name = 'tools/test_dart_project_data_storage.sh'
    dart_storage_current = (ROOT / dart_storage_name).read_bytes()
    assert storage_stage.SOURCES == (dart_storage_name,) and storage_stage.SUPPORT == ()
    assert storage_stage.read_before(dart_storage_name) == git('show', f'{REVIEW}:{dart_storage_name}')
    assert dart_storage_current != storage_stage.before[dart_storage_name]
    assert storage_stage.report()['sources'][0]['current_sha256'] == audit.digest(dart_storage_current)
    dart_storage_controls = audit.falsify_owned_dart_storage_source()
    assert dart_storage_controls == ['appended', 'missing', 'prior', 'input']
    assert (ROOT / dart_storage_name).read_bytes() == dart_storage_current
    observation_stage = audit.owned_rust_observation_source_stage()
    observation_name = 'rust/linkedspec-runtime/tests/recursive_observation_contract.rs'
    observation_current = (ROOT / observation_name).read_bytes()
    observation_before = git('show', f'{REVIEW}:{observation_name}')
    assert observation_stage.SOURCES == (observation_name,) and observation_stage.SUPPORT == ()
    assert observation_stage.read_before(observation_name) == observation_before
    assert observation_stage.report()['sources'][0]['current_sha256'] == audit.digest(observation_current)
    unchanged_tests = b'#[test]\nfn native_and_reconstructed_execution_preserve_falsey_payloads_and_detached_records() {'
    assert observation_before.count(unchanged_tests) == observation_current.count(unchanged_tests) == 1
    assert observation_before.split(unchanged_tests, 1)[1] == observation_current.split(unchanged_tests, 1)[1]
    assert observation_before.count(b'#[test]\n') == observation_current.count(b'#[test]\n') == 7
    for compact in (
            b'r#"Top:: I { value = observe_recognition(observation["nested"], call(Child)) } Child::AND /x/"#',
            b'r#"Top:: I { value = observe_recognition(observation, dynamic_child) } Child::AND /x/"#'):
        assert observation_before.count(compact) == observation_current.count(compact) == 1
        assert compact.replace(b' } Child::AND', b' }\nChild::AND') in observation_current
    for diagnostic in (b'"source_location_recursive_observation_target"',
                       b'"source_location_recursive_observation_operand"',
                       b'"recognition_effect_forbidden:binding_write"'):
        assert observation_before.count(diagnostic) == observation_current.count(diagnostic)
    observation_controls = audit.falsify_owned_rust_observation_source()
    assert observation_controls == ['appended', 'missing', 'prior', 'input']
    assert (ROOT / observation_name).read_bytes() == observation_current
    factory_controls = audit.falsify_owned_factory_source()
    assert factory_stage.SOURCES == ('tools/test_generated_artifacts.py',)
    assert len(factory_stage.SUPPORT) == 2 and len(factory_controls) == 6
    for name in factory_stage.SOURCES:
        assert factory_stage.read_before(name) == git('show', f'{REVIEW}:{name}')
    for key in ('flow_required', 'control_single', 'control_ifwhile', 'control_switch',
                'control_output', 'control_kind', 'control_calls'):
        name = 't/actionir_' + key + '_capture.t'
        old = git('show', f'{REVIEW}:{name}')
        new = (ROOT / name).read_bytes()
        # All existing population/loading/authority checks remain byte-exact.
        for anchor in (b' is_deeply([map {$_->{label}}',
                       b'  next if $mode eq \'cold\';'):
            assert old.count(anchor) == new.count(anchor) == 1
        tail = b'  next if $mode eq \'cold\';'
        current_tail = new.split(tail, 1)[1]
        if key == 'control_switch':
            # The product repair adds two post-loop assertions while retaining
            # every earlier loading/authority check and the historical capture.
            assert new == git('show', f'ba1294242d972b7dffa9715ba4a92f9e0c617a57:{name}')
            additions = (
                b"is($closed_marker_results, 4, 'only warm/cold scalar/list closed-marker results change');\n"
                b"is($codec->encode($captured), $captured_before, 'historical observations are not mutated');\n")
            assert current_tail.count(additions) == 1
            current_tail = current_tail.replace(additions, b'', 1)
        assert old.split(tail, 1)[1] == current_tail, name
        assert b'my $original = $captured->[$index]{observation};' in new
        assert b'$actual = $history->original_coordinates($actual);' in new
    try:
        images.verify(sources, audit.read_relative)
    except ValueError as error:
        assert str(error) == 'unreviewed current source image: ' + action_name
    else:
        raise AssertionError('current alias repair silently admitted as committed source')
    assert all((ROOT / name).read_bytes() == value for name, value in current.items())
    print(f'current-product-images: PASS exact Git images and prior lineage; '
          f'{len(rejected)} source denials; {len(controls)} declaration denials; '
          f'{len(storage_controls)} storage/{len(numeric_controls)} numeric denials; '
          f'{len(ci_controls)} owned CI denials; '
          f'{len(constructor_controls)} constructor/{len(runtime_successor_controls)} runtime successor denials; '
          f'{len(diagnostic_controls)} staged diagnostic admission denials; '
          f'{len(post_constructor_controls)} post-constructor source denials; '
          f'{len(matching_controls)} literal-normalization source denials; '
          f'{len(diagnostic_source_controls)} staged contract/native source denials; '
          f'7 progressive views/{len(progressive_controls)} denials; '
          f'1 alias/scanner view/{len(action_controls)} denials plus alias-predecessor rejection; '
          f'1 Dart storage view/{len(dart_storage_controls)} denials; '
          f'1 Rust observation view/{len(observation_controls)} denials; '
          f'1 factory guard view/{len(factory_controls)} denials; '
          'evolution overlap rejected; sources unchanged')


if __name__ == '__main__':
    main()
