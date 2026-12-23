"""Read-only historical publication recovery with finite evidence controls."""
import gzip
import hashlib
import json
from pathlib import Path
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent
REPO = BASE.parents[2]
LOCAL = REPO / '.linkedspec-data' / 'historical-artifacts' / BASE.relative_to(REPO)
HEAD = '3e04f0830abb0338542027d7bf2d2634c34596e7'
OLD = '4683555ec51f04b8977812ce4e984c5cc6e6f42c'
manifest = json.loads((BASE / 'events-manifest.json').read_text())
assert manifest['published_head'] == HEAD
data = {}
for item in manifest['entries']:
    relative = Path(item['target'])
    assert not relative.is_absolute() and '..' not in relative.parts
    path = BASE / relative
    if not path.exists():
        path = LOCAL / relative
    if not path.is_file():
        raise SystemExit(f'Missing historical artifact {path.relative_to(REPO)}. See {BASE.relative_to(REPO)}/REVIEW.md.')
    assert not path.is_symlink()
    stored = path.read_bytes()
    assert len(stored) == item['stored_bytes']
    assert hashlib.sha256(stored).hexdigest() == item['stored_sha256']
    assert oct(path.stat().st_mode & 0o7777) == item['mode']
    body = gzip.decompress(stored) if item['encoding'] == 'gzip' else stored
    assert len(body) == item['source_bytes']
    assert hashlib.sha256(body).hexdigest() == item['source_sha256']
    data[item['target'].removesuffix('.gz') if item['encoding'] == 'gzip' else item['target']] = body
assert len(data) == len(manifest['entries'])
with tarfile.open(BASE / 'capture-before.tar.gz') as archive:
    source = archive.extractfile('.linkedspec-data/publication-checkpoint-2026-11-17/review_outcome.py').read()
    assert source == (BASE / 'events/review_outcome.py').read_bytes()
with tarfile.open(BASE / 'events/push-before.tar.gz') as archive:
    for item in json.loads(data['events/push-inputs.json']):
        member = archive.getmember(item['path'])
        body = archive.extractfile(member).read()
        assert len(body) == item['bytes']
        assert hashlib.sha256(body).hexdigest() == item['sha256']
        assert oct(member.mode) == item['mode']

def validate(values):
    def event(name):
        return values['events/' + name]

    def obj(name):
        return json.loads(event(name))

    gate = obj('ci-result.json')
    assert gate['exit'] == 0 and event('ci-exit.txt') == b'0\n', 'gate-exit'
    invocation = obj('ci-command.json')
    assert invocation['argv'] == ['bash', 'tools/run_ci_local.sh'], 'gate-command'
    assert invocation['fingerprint'] == gate['fingerprint'], 'gate-fingerprint'
    base, digest = gate['fingerprint'].split()
    patch = gzip.decompress(event('candidate.patch.gz'))
    assert hashlib.sha256(patch).hexdigest() == digest, 'candidate-identity'
    actual = subprocess.check_output(['git', 'diff', '--binary', '--full-index', '--no-ext-diff', base, HEAD])
    assert actual == patch, 'committed-candidate'
    assert subprocess.check_output(['git', 'rev-parse', HEAD + '^1'], text=True).strip() == base, 'candidate-parent'
    tree = subprocess.check_output(['git', 'rev-parse', HEAD + '^{tree}'], text=True).strip()
    staged = dict(line.split('=', 1) for line in event('staged.receipt').decode().splitlines())
    assert staged == dict(version='1', state='staged', head=base, content=digest, gate='tools/run_ci_local.sh'), 'staged-receipt'
    committed = dict(line.split('=', 1) for line in event('committed.receipt').decode().splitlines())
    assert committed == dict(version='1', state='committed', head=HEAD, content=tree, gate='tools/run_ci_local.sh'), 'committed-receipt'
    assert b'[ci] local CI gate passed\n' in event('ci-stdout.log'), 'gate-channel'
    assert b'doctrines: ALL 10 enforced doctrines PASS.' in event('ci-stderr.log'), 'gate-doctrines'
    assert obj('commit-result.json')['exit'] == 0, 'commit-exit'
    assert b'doctrines: ALL 10 enforced doctrines PASS.' in event('commit-stderr.log'), 'commit-doctrines'
    assert ('promoted canonical receipt to committed HEAD ' + HEAD).encode() in event('commit-stderr.log'), 'commit-promotion'
    assert b'[memory-pointer] ok: post-commit activation_commit ' in event('commit-stderr.log'), 'commit-pointer'
    assert obj('push-result.json')['exit'] == 0, 'push-exit'
    for label in ('prepush-status', 'prepush-branch', 'prepush-refs', 'prepush-receipt',
                  'prepush-ram', 'prepush-probe', 'postpush-probe', 'postpush-api-ref',
                  'postpush-actions', 'postpush-refs', 'postpush-status', 'postpush-receipt'):
        assert obj(label + '-result.json')['exit'] == 0, 'event-exit:' + label
    argv = obj('push-command.json')['argv']
    assert argv == ['git', '-c', 'pack.threads=1', '-c', 'pack.windowMemory=64m',
                    '-c', 'push.followTags=false', 'push', '--porcelain', '--progress',
                    '--recurse-submodules=no', 'origin', 'HEAD:refs/heads/main'], 'push-scope'
    output = event('push-stdout.log').decode()
    assert 'pre-push: reusing canonical local-CI receipt for exact committed HEAD' in output, 'receipt-reuse'
    assert 'pre-push: canonical boundary verified' in output, 'push-boundary'
    rows = [line.split('\t') for line in output.splitlines() if '\t' in line]
    updates = [row for row in rows if len(row) == 3 and row[1] == 'HEAD:refs/heads/main']
    assert len(updates) == 1 and updates[0][0] == ' ', 'push-update'
    assert OLD[:7] in updates[0][2] and HEAD[:7] in updates[0][2], 'push-update-range'
    assert obj('before-push-remote-result.json')['head'] == OLD, 'fresh-before'
    assert obj('after-push-remote-result.json')['head'] == HEAD, 'ssh-readback'
    api = json.loads(event('postpush-api-ref-stdout.log'))
    assert api['ref'] == 'refs/heads/main' and api['object']['sha'] == HEAD, 'api-readback'
    assert event('postpush-refs-stdout.log').decode().splitlines() == [HEAD, HEAD], 'local-refs'
    assert event('prepush-status-stdout.log') == event('postpush-status-stdout.log') == b'', 'clean-publication'
    runs = json.loads(event('postpush-actions-stdout.log'))
    assert runs['total_count'] >= len(runs['workflow_runs']), 'hosted-runs'
    assert all(row['head_sha'] == HEAD for row in runs['workflow_runs']), 'hosted-heads'
    size = obj('prepush-size.stdout')
    assert size['head'] == HEAD and size['cached_origin_main'] == OLD, 'pack-scope'
    assert json.loads(values['pack/result.json']) == size, 'pack-metadata'
    assert size['estimated_non_thin_pack_bytes'] == 1499665864, 'dated-estimate'
    result = obj('publication-result.json')
    assert result['result'] == 'PASS' and result['published_head'] == HEAD, 'publication-result'
    assert result['ssh_head'] == result['api_head'] == HEAD and result['local_refs'] == [HEAD, HEAD], 'publication-ref-summary'
    assert result['hosted_runs'] == runs['total_count'], 'hosted-summary'
    assert result['estimated_non_thin_pack_bytes'] == size['estimated_non_thin_pack_bytes'], 'publication-metadata-summary'

validate(data)

def replace_json(body, **fields):
    return json.dumps(dict(json.loads(body), **fields)).encode()

def wrong_fingerprint(body):
    value = json.loads(body)
    value['fingerprint'] = value['fingerprint'].split()[0] + ' ' + '0' * 64
    return json.dumps(value).encode()

controls = [
    ('gate-exit', 'ci-exit.txt', lambda body: b'1\n'),
    ('gate-fingerprint', 'ci-result.json', wrong_fingerprint),
    ('staged-receipt', 'staged.receipt', lambda body: body.replace(b'head=', b'head=0', 1)),
    ('ssh-readback', 'after-push-remote-result.json', lambda body: replace_json(body, head='0' * 40)),
    ('api-readback', 'postpush-api-ref-stdout.log', lambda body: replace_json(body, object=dict(sha='0' * 40))),
    ('pack-scope', 'prepush-size.stdout', lambda body: replace_json(body, head='0' * 40)),
]
rejected = []
for reason, name, alter in controls:
    changed = dict(data)
    changed['events/' + name] = alter(data['events/' + name])
    try:
        validate(changed)
    except AssertionError as error:
        assert str(error) == reason, (reason, str(error))
        rejected.append(reason)
    else:
        raise AssertionError('accepted control: ' + reason)
print(json.dumps(dict(result='PASS', published_head=HEAD, rejected_controls=rejected,
                      scope='Historical retained event/source/receipt/ref evidence only; no live-state, wire-size, optional-matrix or source/native admission claim.'), sort_keys=True))
