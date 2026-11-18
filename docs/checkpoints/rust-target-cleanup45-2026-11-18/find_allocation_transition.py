"""Test a bounded allocation-only hypothesis against the actual pre-clean digest.

The earlier rows were not archived. Candidate reconstruction must match their
actual saved whole-tree digest; it is never presented as a retained first image.
No filesystem payload or metadata is amended. Reports stay ignored locally.
"""
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import stat

producer = Path(__file__).with_name('cleanup.py')
spec = importlib.util.spec_from_file_location('cleanup_probe', producer)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
HEAD = '9cb37953e4020335244ecbe437c03a9183060ce1'
module.context(HEAD)
saved = module.load(HEAD)
module.require(saved['phase'] == 'clean-intent' and not os.path.lexists(module.ROOT / module.OLD),
               'unexpected disposition state')
before, current = saved['replacement'], module.census(module.TARGET)
module.require(all(before[key] == current[key] for key in
                   ('root', 'names', 'directories', 'unique_files', 'logical_unique', 'outside_link_inodes')),
               'not the bounded allocation hypothesis')
root = module.directory(module.TARGET)
rows, groups = [], {}
for directory, children, files in os.walk(root, followlinks=False):
    children.sort()
    files.sort()
    for name in children + files:
        path = Path(directory) / name
        value = path.lstat()
        row = [path.relative_to(root).as_posix(), value.st_dev, value.st_ino, value.st_mode,
               value.st_uid, value.st_nlink, value.st_size, value.st_mtime_ns, value.st_ctime_ns, value.st_blocks]
        if stat.S_ISREG(value.st_mode):
            groups.setdefault((value.st_dev, value.st_ino), []).append(len(rows))
        rows.append(row)

def encode(row):
    return json.dumps(row, separators=(',', ':')).encode() + b'\n'

raw = [encode(row) for row in rows]
module.require(hashlib.sha256(b''.join(raw)).hexdigest() == current['fingerprint'], 'current rows changed')
delta = before['allocated_file_bytes'] - current['allocated_file_bytes']
module.require(delta > 0 and delta % 512 == 0, 'not a positive integral block delta')
matches = []
for indices in groups.values():
    candidate = list(raw)
    for index in indices:
        row = list(rows[index])
        row[-1] += delta // 512
        candidate[index] = encode(row)
    if hashlib.sha256(b''.join(candidate)).hexdigest() != before['fingerprint']:
        continue
    wrong = list(candidate)
    row = list(rows[indices[0]])
    row[-1] += delta // 512 + 1
    wrong[indices[0]] = encode(row)
    module.require(hashlib.sha256(b''.join(wrong)).hexdigest() != before['fingerprint'], 'wrong-block control accepted')
    row[-1] -= 1
    row[5] += 1
    wrong[indices[0]] = encode(row)
    module.require(hashlib.sha256(b''.join(wrong)).hexdigest() != before['fingerprint'], 'wrong-link control accepted')
    matches.append(dict(paths=[rows[index][0] for index in indices], old_blocks=rows[indices[0]][-1] + delta // 512,
                        new_blocks=rows[indices[0]][-1], inode=list(groups.keys())[list(groups.values()).index(indices)],
                        wrong_block='RED', wrong_link_count='RED'))
module.require(module.census(module.TARGET) == current, 'current namespace changed during reconstruction')
print(json.dumps(dict(matches=matches, tested_inodes=len(groups), actual_prior_digest=before['fingerprint'],
                      current_digest=current['fingerprint'], allocated_delta=delta,
                      qualification='Candidate reconstruction against the saved actual digest; no retained prior-row image or physical-cause claim.'), sort_keys=True))
module.require(len(matches) == 1, 'single-inode hypothesis did not uniquely explain the dated fingerprint')
