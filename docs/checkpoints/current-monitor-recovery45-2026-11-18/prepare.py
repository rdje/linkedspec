"""Retain accepted instruments, then adapt only the new case/scope constants."""
import hashlib
import json
from pathlib import Path
import stat
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
SOURCE = Path('docs/checkpoints/monitor-cohort-seed45-2026-11-18')
names = ('evidence.py', 'produce.py', 'review.py', 'controls.py', 'seal_and_review.py')
paths = [SOURCE / name for name in names] + [BASE / 'prepare.py', BASE / 'PLAN.md']
ids, bodies = {}, {}
with tarfile.open(BASE / 'preparation-inputs.tar.gz', 'x:gz') as archive:
    for path in paths:
        assert not path.is_symlink() and path.stat().st_dev == Path.cwd().stat().st_dev
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        bodies[str(path)] = body
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'preparation-input-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')


def change(text, old, new):
    assert old in text, 'missing exact adaptation: ' + old
    return text.replace(old, new)


for name in names:
    text = bodies[str(SOURCE / name)].decode()
    if name == 'evidence.py':
        text = change(text, '3e680ddb6b60ccd8bdcff04d865269cf5c22418d', 'd9c88e26a68161dc22ed380ca7d90d04c24580dc')
        text = change(text, '20261118T092858.330138Z', '20261118T112307.891892Z')
    elif name == 'produce.py':
        text = change(text, 'monitor-cohort-seed45', 'current-monitor-recovery45')
        text = change(text, 'PAYLOAD_LIMIT = 768 * 1024 * 1024', 'PAYLOAD_LIMIT = 200 * 1024 * 1024')
        text = change(text, "len(cohort['sources']) == 52", "len(cohort['sources']) == 1")
        text = change(text, 'original_stat_identities=52', 'original_stat_identities=1')
        text = change(text, '768MiB payload cap', '200MiB payload cap')
        text = change(text, 'One selected frozen source; census is not full-cohort recovery.', 'One current operational source; no further-source recovery claim.')
    elif name == 'review.py':
        text = change(text, "len(cohort['sources']) == 52", "len(cohort['sources']) == 1")
        text = change(text, 'original_stat_identities=52', 'original_stat_identities=1')
        text = change(text, '768 * 1024 * 1024', '200 * 1024 * 1024')
        text = change(text, 'sources=52', 'sources=1')
        text = change(text, 'One selected source recovered; census is not full-cohort recovery.', 'One current operational source recovered; no further-source recovery claim.')
    with (BASE / name).open('x') as output:
        output.write(text)
print('Prepared new bounded case instruments; accepted originals unchanged.')
