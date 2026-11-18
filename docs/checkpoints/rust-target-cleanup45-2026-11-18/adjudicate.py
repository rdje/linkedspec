"""Verify current replacement bytes against the actual reproduction epochs.

Physical allocation is reported separately. Preserve the first refusal and its
missing per-path preimage; this never turns that historical check into PASS.
"""
import argparse
import collections
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import stat

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--fsync', action='store_true')
parser.add_argument('--report-name', choices=('adjudication-final.json',))
args = parser.parse_args()
spec = importlib.util.spec_from_file_location('cleanup_probe', Path(__file__).with_name('cleanup.py'))
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
m.context('9cb37953e4020335244ecbe437c03a9183060ce1')
repro = m.ROOT / m.DATA / 'transition-repro'
baseline = json.loads((repro / 'replacement-before.json').read_bytes())
prior = json.loads((repro / 'replacement-after.json').read_bytes())
m.require(json.loads((repro / 'build-exit.json').read_bytes()) == {'exit': 0}
          and json.loads((repro / 'clean-exit.json').read_bytes()) == {'exit': 0}, 'reproduction did not complete')
m.require(not os.path.lexists(m.ROOT / m.OLD) and not os.path.lexists(repro / 'prior-replacement'), 'cleanup root remains')
fields = ('st_dev', 'st_ino', 'st_mode', 'st_uid', 'st_nlink', 'st_size', 'st_mtime_ns', 'st_ctime_ns', 'st_blocks')
root = m.directory(m.TARGET)
rows, payloads, unique = {}, {}, {}
for directory, children, files in os.walk(root, followlinks=False):
    children.sort()
    files.sort()
    for name in children + files:
        path = Path(directory) / name
        value = path.lstat()
        relative = path.relative_to(root).as_posix()
        m.require(relative in baseline['last_metadata'] and name != '.git'
                  and value.st_dev == root.stat().st_dev and value.st_uid == os.getuid()
                  and (stat.S_ISREG(value.st_mode) or stat.S_ISDIR(value.st_mode)), 'unsafe or new replacement entry')
        row = {field: getattr(value, field) for field in fields}
        rows[relative] = row
        if not stat.S_ISREG(value.st_mode):
            continue
        key = (value.st_dev, value.st_ino)
        if key not in unique:
            descriptor = os.open(path, os.O_RDONLY | os.O_NOFOLLOW)
            with os.fdopen(descriptor, 'rb') as stream:
                before = os.fstat(stream.fileno())
                m.require(all(getattr(before, field) == row[field] for field in fields), 'file changed before read')
                digest = hashlib.sha256()
                while chunk := stream.read(1024 * 1024):
                    digest.update(chunk)
                if args.fsync:
                    os.fsync(stream.fileno())
                after = os.fstat(stream.fileno())
                m.require(all(getattr(after, field) == row[field] for field in fields if field != 'st_blocks'),
                          'logical identity changed during read/flush')
                unique[key] = digest.hexdigest()
                rows[relative] = {field: getattr(after, field) for field in fields}
        payloads[relative] = unique[key]
m.require(set(rows) == set(baseline['last_metadata']), 'replacement path lost')
m.require(payloads == baseline['payload_sha256'] == prior['payload_sha256'], 'replacement payload changed')
changes, counts = [], collections.Counter()
for name, row in rows.items():
    differences = {field: [baseline['last_metadata'][name][field], row[field]] for field in fields
                   if baseline['last_metadata'][name][field] != row[field]}
    if differences:
        changes.append(dict(path=name, fields=differences))
        counts.update(differences.keys())
nonallocation = set(counts) - {'st_blocks'}
m.require(not nonallocation, 'logical stat change requires separate qualification: ' + repr(sorted(nonallocation)))
result = dict(result='PASS', payload_paths=len(payloads), unique_payloads=len(unique), fsync=args.fsync,
              changed_fields=dict(counts), changed_entries=len(changes), changes=changes,
              limits='Current bytes and logical metadata verified; first aggregate-only refusal is retained, not retroactively passed.')
output = repro / (args.report_name or ('adjudication-fsync.json' if args.fsync else 'adjudication-readonly.json'))
with output.open('x') as stream:
    json.dump(result, stream, sort_keys=True)
    stream.write('\n')
print(json.dumps({key: value for key, value in result.items() if key != 'changes'}, sort_keys=True), flush=True)
for row in changes[:4]:
    print(json.dumps(row, sort_keys=True), flush=True)
