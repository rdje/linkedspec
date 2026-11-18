"""Qualify the observed external-link transition before any disposal."""
import copy
import hashlib
import json
import os
from pathlib import Path
import stat
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
paths = [BASE / name for name in ('qualify_transition.py', 'cleanup.py', 'support.py', 'plan.json.gz', 'headers.json.gz', 'rust-proof.json')]
ids = {}
with tarfile.open(BASE / 'transition-inputs.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'transition-input-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')

import cleanup
import support


def qualify(original, current, observed_names, selected):
    if original == current:
        return 'exact'
    assert not selected, 'selected inode changed'
    assert all(original[i] == current[i] for i in (0, 1, 2, 3, 4, 6)), 'payload stat identity changed'
    assert original[7] > current[7] >= observed_names > 0, 'not a closed-scope external-link decrease'
    assert current[5] >= original[5], 'ctime moved backward'
    return 'outside alias removed; payload stat identity unchanged'


plan = cleanup.load('plan.json.gz')
try:
    cleanup.verify_entries(support, plan, True)
except AssertionError as error:
    assert str(error) == 'retained identity changed'
    strict_red = str(error)
else:
    raise AssertionError('the strict original refusal no longer reproduces')

selected = {tuple(name) for group in plan['selected'] for name in group['names']}
observed = {}
for row in plan['entries']:
    if row['kind'] == 'file':
        key = tuple(row['identity'][1:3])
        observed[key] = observed.get(key, 0) + 1
entries, changes = [], []
for row in plan['entries']:
    path = Path(plan['roots'][row['root']]['path'] + '-cleanup45-quarantine') / row['path']
    actual = cleanup.identity(path.lstat())
    if row['kind'] == 'dir':
        assert actual[:3] == row['identity'][:3], 'directory identity changed'
        result = 'directory mode/device/inode unchanged'
    else:
        key = tuple(row['identity'][1:3])
        result = qualify(row['identity'], actual, observed.get(key, 1), (row['root'], row['path']) in selected)
    entries.append(dict(row, identity=actual))
    if actual != row['identity']:
        changes.append(dict(root=row['root'], path=row['path'], before=row['identity'], after=actual, qualification=result))
assert changes and all(row['qualification'].startswith('outside alias removed') for row in changes), 'only qualified file link transitions'

# Independent same-volume OS control: removing an outside alias preserves the
# original named inode/payload while link count and ctime can change.
fixture = Path('.linkedspec-data/verification/compiler-cleanup45-link-transition')
fixture.mkdir()
original = fixture / 'kept.bin'
alias = fixture / 'external-alias.bin'
body = b'cleanup45 payload remains unchanged\n'
original.write_bytes(body)
os.link(original, alias)
before = cleanup.identity(original.stat())
os.unlink(alias)
after = cleanup.identity(original.stat())
assert original.read_bytes() == body and before[7] == 2 and after[7] == 1
assert qualify(before, after, 1, False).startswith('outside alias removed')
controls = []
for label, index, value in [('mode', 0, after[0] ^ 0o200), ('device', 1, after[1] + 1),
                            ('inode', 2, after[2] + 1), ('size', 3, after[3] + 1),
                            ('mtime', 4, after[4] + 1), ('blocks', 6, after[6] + 1),
                            ('link increase', 7, before[7] + 1), ('missing retained name', 7, 0),
                            ('ctime backward', 5, before[5] - 1)]:
    damaged = list(after)
    damaged[index] = value
    try:
        qualify(before, damaged, 1, False)
    except AssertionError as error:
        controls.append(dict(control=label, refusal=str(error)))
    else:
        raise AssertionError('surviving transition control ' + label)
try:
    qualify(before, after, 1, True)
except AssertionError as error:
    assert str(error) == 'selected inode changed'
    controls.append(dict(control='selected link mutation', refusal=str(error)))
else:
    raise AssertionError('selected inode transition admitted')
cleanup.save('after-rust-entries.json.gz', entries)
cleanup.save('link-transition.json', dict(result='PASS', strict_original_red=strict_red,
                                         changes=changes, changed_files=len(changes),
                                         fixture=dict(before=before, after=after, payload_sha256=hashlib.sha256(body).hexdigest()),
                                         controls=controls,
                                         limits='Observed outside-alias removal in the build interval; original payload stat identity and all named old entries survive. No claim about Rust implementation or unseen original alias path. Selected inodes remain original-exact; after-Rust retained stat identities are sealed before disposal.'))
print(json.dumps(dict(result='PASS', changed_files=len(changes), selected_changed=0, controls=len(controls))), flush=True)
