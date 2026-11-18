"""Readonly historical field-preserving epoch recovery; live checks are optional."""
import argparse
import gzip
import hashlib
import json
from pathlib import Path
import re
import stat
import subprocess
import tarfile
import types

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)


def sha(body):
    return hashlib.sha256(body).hexdigest()


def unpack(path, identities):
    result = {}
    with tarfile.open(path, 'r:gz') as archive:
        for item in archive:
            name = item.name
            assert item.isfile() and name not in result and not Path(name).is_absolute() and '..' not in Path(name).parts
            body = archive.extractfile(item).read()
            row = identities[name]
            assert (len(body), sha(body), stat.S_IMODE(item.mode)) == (row['bytes'], row['sha256'], row['mode']), 'phase input identity'
            result[name] = body
    assert set(result) == set(identities), 'complete phase input population'
    return result


def report(current=False):
    ids = json.loads((BASE / 'review-input-identities.json').read_bytes())
    for name, row in ids.items():
        path = Path(name)
        assert path.is_file() and not path.is_symlink()
        body = path.read_bytes()
        assert (len(body), sha(body), stat.S_IMODE(path.stat().st_mode)) == (row['bytes'], row['sha256'], row['mode']), 'sealed actual input'
    before_inputs = unpack(BASE / 'before-inputs.tar.gz', json.loads((BASE / 'before-input-identities.json').read_bytes()))
    landing_inputs = unpack(BASE / 'landing-inputs.tar.gz', json.loads((BASE / 'landing-input-identities.json').read_bytes()))
    consumer_inputs = unpack(BASE / 'consumer-inputs.tar.gz', json.loads((BASE / 'consumer-input-identities.json').read_bytes()))
    q = json.loads((BASE / 'qualification.json').read_bytes())
    before = gzip.decompress((BASE / 'source.md.gz').read_bytes())
    after = gzip.decompress((BASE / 'proposal.md.gz').read_bytes())
    manifest = (BASE / 'proposal-manifest.json').read_bytes()
    assert q['result'] == 'PASS' and q['source_mutated'] is False and q['shared_tool_changed'] is False
    assert before_inputs[q['source_path']] == landing_inputs[q['source_path']] == before
    assert sha(before) == q['source_sha256'] and sha(after) == q['proposal_sha256'] and sha(manifest) == q['manifest_sha256']
    scope_consumer = types.ModuleType('retained_scope_consumer')
    exec(compile(consumer_inputs[str(BASE / 'scope_consumer.py')], str(BASE / 'scope_consumer.py'), 'exec'), scope_consumer.__dict__)
    card = consumer_inputs['docs/knowledge/conformance-source-reading-coverage.md']
    scopes = scope_consumer.scopes(before, card)
    assert len(scopes) == 143 and scope_consumer.scopes(after, card) == scopes, 'canonical Scope parser inputs'
    assert scope_consumer.scopes(after.replace(b'  Scope: ', b'  Scope: CHANGED ', 1), card) != scopes, 'effective consumer Scope RED'
    assert json.loads((BASE / 'consumer-result.json').read_bytes()) == dict(
        result='PASS', groups=143, canonical_scope_inputs_unchanged=True, scope_change='RED', card_sha256=sha(card),
        limits='Task parser inputs only; no current source-identity/range audit, new reading credit or runtime proof.')
    native = types.ModuleType('retained_native')
    native.__file__ = str(ROOT / 'tools/task_narrative.py')
    exec(compile(before_inputs['tools/task_narrative.py'], native.__file__, 'exec'), native.__dict__)
    oracle = types.ModuleType('retained_oracle')
    exec(compile(before_inputs[str(BASE / 'oracle.py')], str(BASE / 'oracle.py'), 'exec'), oracle.__dict__)
    proof = oracle.verify(before, after, q['tree'], q['owner'], q['selected'])
    assert proof == q['proof']
    prefix, old, tail = oracle.split(before)
    for key, row in q['spans'].items():
        start, end = oracle.verification_span(old[key])
        value = old[key][start:end]
        assert row == dict(start=start, end=end, sha256=sha(value), bytes=len(value)), 'exact moved interval'
    assert set(q['spans']) == set(q['selected'])
    generic = prefix + b''.join(native.compact_epoch(body, q['tree'], key, q['owner']) if key in q['selected'] else body
                                for key, body in old.items()) + tail
    try:
        oracle.verify(before, generic, q['tree'], q['owner'], q['selected'])
    except AssertionError as error:
        assert str(error) == 'all non-Verification bytes retained'
    else:
        raise AssertionError('actual generic loss no longer rejected')
    controls = json.loads((BASE / 'controls.json').read_bytes())
    assert controls['result'] == 'PASS' and len(controls['controls']) == q['controls'] == 9
    assert q['native_after'] == q['native_before'] + len(q['selected'])
    epoch_inputs = [name for name in before_inputs if name.startswith('docs/history/task-narrative-epochs/')]
    task_inputs = [name for name in before_inputs if name.startswith('docs/tasks/')]
    assert len(epoch_inputs) == q['seeded_epochs'] and len(task_inputs) == q['seeded_task_inputs']
    old_selections = [(json.loads(before_inputs[name])['tree'], key) for name in epoch_inputs
                      for key in json.loads(before_inputs[name])['selected']]
    assert len(old_selections) == len(set(old_selections)) == q['native_before'], 'complete retained selection population'
    for call in q['fixture_git_calls']:
        label = call['label']
        command = json.loads((BASE / (label + '-command.json')).read_bytes())
        result = json.loads((BASE / (label + '-result.json')).read_bytes())
        assert command['argv'] == ['git', *call['args']] == result['argv'] and result['exit'] == 0
    git_source = subprocess.check_output(['git', 'show', q['activation'] + ':' + q['source_path']])
    assert git_source == before, 'complete retained Git source'
    assert hashlib.sha1(b'blob ' + str(len(before)).encode() + b'\0' + before).hexdigest() == q['source_blob']
    expected_row = dict(version=1, epoch=q['owner'], tree=q['tree'], source_commit=q['activation'],
                        source_path=q['source_path'], source_blob=q['source_blob'], sha256=sha(before),
                        bytes=len(before), lines=before.count(b'\n'), selected=sorted(q['selected']))
    assert json.loads(manifest) == expected_row and native.canonical(expected_row) == manifest
    for index, key in [(None, None), *enumerate(q['selected'])]:
        label = 'query-all' if index is None else 'query-' + str(index).zfill(3)
        result = json.loads((BASE / (label + '-result.json')).read_bytes())
        assert result['exit'] == 0 and not gzip.decompress((BASE / (label + '-stderr.gz')).read_bytes())
        expected = before if key is None else old[key]
        assert gzip.decompress((BASE / (label + '-stdout.gz')).read_bytes()) == expected, 'exact public query body'
    assert json.loads((BASE / 'metadata-result.json').read_bytes())['exit'] == 0
    actual = json.loads((BASE / 'landing-result.json').read_bytes())
    assert actual == dict(result='PASS', source_sha256=sha(after), manifest_sha256=sha(manifest),
                          source_mode=q['source_mode'], queries=len(q['selected']) + 1,
                          selected=len(q['selected']), shared_tool_changed=False)
    if current:
        source = Path(q['source_path'])
        assert source.read_bytes() == after and stat.S_IMODE(source.stat().st_mode) == q['source_mode'], 'dated live source'
        assert Path(native.epoch_path(q['owner'])).read_bytes() == manifest, 'immutable actual manifest'
    return dict(result='PASS', current_boundary=current, **proof, controls=9, consumer_groups=143, consumer_scope_control='RED', queries=len(q['selected']) + 1,
                seeded_epochs=q['seeded_epochs'], native_before=q['native_before'], native_after=q['native_after'],
                limits='Exact task-data epoch only. Every non-Verification byte retained; reading/runtime/native admission and shared39/41 repairs unchanged. Full namespace/native/per-read/physical/outer/source-origin closure remains4.2/SESSION5.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--current', action='store_true')
    args = parser.parse_args()
    print(json.dumps(report(args.current), sort_keys=True))
