"""Actual encoder-work unavailability control with guarded restoration."""
import json
import os
from pathlib import Path
from evidence import BASE, PRIOR, archive, identity, run, save, sha

WORK = Path('.linkedspec-data/verification/monitor-cohort-seed45')
UNAVAILABLE = WORK.with_name(WORK.name + '-unavailable')
folder = BASE / 'work-control'
assert not folder.exists() and WORK.is_dir() and not WORK.is_symlink() and not UNAVAILABLE.exists()
assert {path.name for path in WORK.iterdir()} == {'selected.idx', 'selected.pack'}
folder.mkdir()
archive('work-control/before', [BASE / name for name in
        ('work_cache_control.py', 'review.py', 'evidence.py', 'review-input-identities.json')]
        + [PRIOR / name for name in ('codec_qualified.py', 'recover_qualified.py')])
index = WORK / 'selected.idx'
before = dict(index_identity=identity(index), index_sha256=sha(index.read_bytes()),
              pack_symlink=os.readlink(WORK / 'selected.pack'))
save('work-control/before.json', before)
WORK.rename(UNAVAILABLE)
try:
    assert not WORK.exists() and UNAVAILABLE.is_dir()
    output = run('work-control/review', ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py')])
    assert json.loads(output)['result'] == 'PASS'
finally:
    assert not WORK.exists() and UNAVAILABLE.is_dir()
    UNAVAILABLE.rename(WORK)
assert identity(index) == before['index_identity'] and sha(index.read_bytes()) == before['index_sha256']
assert os.readlink(WORK / 'selected.pack') == before['pack_symlink'] and not UNAVAILABLE.exists()
save('work-control/result.json', dict(result='PASS', encoder_work='unavailable during complete readonly recovery',
                                      restored=True, source_originals_modified=False))
print(json.dumps(dict(result='PASS', encoder_work='unavailable', restored=True)), flush=True)
