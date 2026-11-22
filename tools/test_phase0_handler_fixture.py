"""Check runtime fixture repairs and preserve every earlier Phase0 inverse."""

import importlib.util
from pathlib import Path
import re
import subprocess


ROOT = Path(__file__).resolve().parents[1]
FIXTURE = 't/phase0_regression.t'
COMMIT = '49ae6e904610d763b595af4b5f59b92813a10c6d'
CHANGED = {
    'spec_entry_runtime_handler_records_compile_failure_context',
    'compiler_pipeline_records_structured_runtime_parser_failure_for_outer_die',
}
RUNTIME_CHANGED = {
    'get_parser_malformed_handler_runtime_error',
    'get_parser_runtime_ctx_ref_records_runtime_parser_failure_with_spec_identity',
    'get_parser_runtime_ctx_ref_records_invalid_input_ref_with_spec_identity',
    'compiler_pipeline_records_structured_runtime_parser_failure_for_invalid_input_ref',
    'compiler_pipeline_clears_stale_runtime_handler_error_after_successful_parse',
    'compiler_pipeline_records_structured_runtime_parser_failure_for_missing_top_rule_label',
    'compiler_pipeline_records_structured_runtime_parser_failure_for_missing_top_rule_handler',
    'compiler_pipeline_records_structured_runtime_parser_failure_for_missing_top_rule_descriptor_entry',
    'emit_context_canonical_action_ir_ignores_line_comment_semicolon_fragmentation',
}


def committed(revision):
    return subprocess.check_output(['git', 'show', f'{revision}:{FIXTURE}'], cwd=ROOT)


def sections(contents):
    parts = re.split(rb"(?m)^(subtest '[^'\n]+' => sub \{\n)", contents)
    names = [part.decode().split("'", 2)[1] for part in parts[1::2]]
    assert len(names) == len(set(names)), 'duplicate top-level subtest'
    return parts[0], dict(zip(names, parts[2::2]))


def main():
    source = ROOT / 'tests/language-readiness/verify_objectives.py'
    spec = importlib.util.spec_from_file_location('phase0_fixture_audit', source)
    audit = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(audit)
    before_run = (ROOT / FIXTURE).read_bytes()
    images = audit.current_image_admissions(audit.read_relative)
    _, report = audit.phase0_fixture_reader(audit.read_relative, images)
    runtime_read, runtime = audit.phase0_runtime_fixture_reader(audit.read_relative, images)
    prior_read, handler = audit.phase0_handler_fixture_reader(runtime_read, images)
    before, after = committed(COMMIT + '^'), committed(COMMIT)
    assert runtime_read(FIXTURE) == after, 'runtime inverse loses reviewed handler commit'
    assert prior_read(FIXTURE) == before, 'handler inverse loses the committed predecessor'
    assert handler['source_commit'] == COMMIT
    assert report['actual_current_sha256'] == audit.digest(before_run)
    assert report['handler_compilation'] == handler
    assert report['runtime_diagnostics'] == runtime
    old_prefix, old = sections(before)
    new_prefix, new = sections(after)
    assert old_prefix == new_prefix and old.keys() == new.keys()
    assert {name for name in old if old[name] != new[name]} == CHANGED
    current_prefix, current = sections(before_run)
    assert current_prefix == new_prefix and current.keys() == new.keys()
    assert len(current) == 1034, 'original named subtest population changed'
    assert {name for name in new if new[name] != current[name]} == RUNTIME_CHANGED
    for name in RUNTIME_CHANGED:
        # Preserve every original DSL input, including the commented-brace rejection.
        pattern = rb"<<'SPEC';\n(.*?)^SPEC\n"
        assert re.findall(pattern, new[name], re.M | re.S) == re.findall(
            pattern, current[name], re.M | re.S), name
        if name == 'get_parser_malformed_handler_runtime_error':
            continue  # Accepted constructor contract rejects invalid code before invocation.
        assertions = lambda body: [line.strip() for line in body.splitlines()
            if re.match(rb'\s*(?:ok|is|like|is_deeply)\(', line)]
        remaining = iter(assertions(current[name]))
        assert all(any(line == old_line for line in remaining)
                   for old_line in assertions(new[name])), name
    controls = {
        'runtime': audit.falsify_phase0_runtime_fixture(images),
        'handler': audit.falsify_phase0_handler_fixture(images),
        'value': audit.falsify_phase0_value_fixture(images),
        'earlier_fixture': audit.falsify_phase0_fixture(images),
    }
    assert [len(rows) for rows in controls.values()] == [10, 8, 12, 11]
    assert (ROOT / FIXTURE).read_bytes() == before_run, 'verification wrote the fixture'
    print('phase0-handler-fixture: PASS exact nine-group runtime and two-group committed transitions; '
          '1034 named groups, original DSL inputs and runtime diagnostics retained; runtime/handler/value/earlier denials: '
          + '/'.join(str(len(rows)) for rows in controls.values()))


if __name__ == '__main__':
    main()
