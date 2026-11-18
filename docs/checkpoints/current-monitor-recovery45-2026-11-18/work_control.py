"""Actual encoder-work unavailability, preserving every known sidecar."""
import json
import os
from pathlib import Path
from evidence import BASE, PRIOR, archive, identity, run, save, sha

WORK = Path('.linkedspec-data/verification/current-monitor-recovery45')
UNAVAILABLE = WORK.with_name(WORK.name + '-unavailable')
folder = BASE / 'work-control'
assert not folder.exists() and WORK.is_dir() and not WORK.is_symlink() and not UNAVAILABLE.exists()
names = {path.name for path in WORK.iterdir()}
assert {'selected.idx', 'selected.pack'} <= names <= {'selected.idx', 'selected.rev', 'selected.pack'}
regular = sorted(names - {'selected.pack'})
folder.mkdir()
archive('work-control/before', [BASE / name for name in
        ('work_control.py', 'review.py', 'evidence.py', 'review-input-identities.json')]
        + [PRIOR / name for name in ('codec_qualified.py', 'recover_qualified.py')])
before = dict(regular={name: dict(identity=identity(WORK / name), sha256=sha((WORK / name).read_bytes()))
                           for name in regular}, pack_symlink=os.readlink(WORK / 'selected.pack'))
save('work-control/before.json', before)
WORK.rename(UNAVAILABLE)
try:
    assert not WORK.exists() and UNAVAILABLE.is_dir()
    output = run('work-control/review', ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py')])
    assert json.loads(output)['result'] == 'PASS'
finally:
    assert not WORK.exists() and UNAVAILABLE.is_dir()
    UNAVAILABLE.rename(WORK)
for name, row in before['regular'].items():
    assert identity(WORK / name) == row['identity'] and sha((WORK / name).read_bytes()) == row['sha256']
assert os.readlink(WORK / 'selected.pack') == before['pack_symlink'] and not UNAVAILABLE.exists()
save('work-control/result.json', dict(result='PASS', encoder_work='unavailable during complete readonly recovery',
                                      restored=True, source_original_modified=False))
print(json.dumps(dict(result='PASS', encoder_work='unavailable', restored=True)), flush=True)
