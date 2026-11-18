"""One focused reproduction with actual per-path payload/stat epochs.

Keep the earlier refused producer/state unchanged. Everything emitted here is
ignored local data. Use the managed wrapper and a fresh host RAM check first.
"""
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import stat
import subprocess

spec = importlib.util.spec_from_file_location('cleanup_probe', Path(__file__).with_name('cleanup.py'))
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
HEAD = '9cb37953e4020335244ecbe437c03a9183060ce1'
m.context(HEAD)
REPRO = m.DATA / 'transition-repro'
BACKUP = REPRO / 'prior-replacement'
FIELDS = ('st_dev', 'st_ino', 'st_mode', 'st_uid', 'st_nlink', 'st_size', 'st_mtime_ns', 'st_ctime_ns', 'st_blocks')


def record(name, value):
    path = m.ROOT / REPRO / name
    with path.open('x') as stream:
        json.dump(value, stream, sort_keys=True)
        stream.write('\n')
        stream.flush()
        os.fsync(stream.fileno())


def status(phase):
    print(phase, flush=True)


def metadata():
    root = m.directory(m.TARGET)
    result = {}
    for directory, children, files in os.walk(root, followlinks=False):
        children.sort()
        files.sort()
        for name in children + files:
            path = Path(directory) / name
            row = path.lstat()
            m.require(row.st_dev == root.stat().st_dev and row.st_uid == os.getuid()
                      and (stat.S_ISREG(row.st_mode) or stat.S_ISDIR(row.st_mode)) and name != '.git',
                      'unsafe replacement path')
            result[path.relative_to(root).as_posix()] = {field: getattr(row, field) for field in FIELDS}
    return result


def payloads():
    initial = metadata()
    result, by_inode = {}, {}
    for name, row in initial.items():
        if not stat.S_ISREG(row['st_mode']):
            continue
        key = (row['st_dev'], row['st_ino'])
        if key not in by_inode:
            path = m.ROOT / m.TARGET / name
            fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW)
            with os.fdopen(fd, 'rb') as stream:
                before = os.fstat(stream.fileno())
                m.require(all(getattr(before, field) == row[field] for field in FIELDS if field != 'st_blocks'),
                          'logical identity changed before payload read')
                digest = hashlib.sha256()
                while chunk := stream.read(1024 * 1024):
                    digest.update(chunk)
                after = os.fstat(stream.fileno())
                m.require(all(getattr(before, field) == getattr(after, field)
                              for field in FIELDS if field != 'st_blocks'), 'logical identity changed while hashing')
                by_inode[key] = digest.hexdigest()
        result[name] = by_inode[key]
    final = metadata()
    m.require(set(initial) == set(final), 'namespace changed while hashing')
    for name in initial:
        m.require(all(initial[name][field] == final[name][field] for field in FIELDS if field != 'st_blocks'),
                  'logical metadata changed while hashing: ' + name)
    return dict(first_metadata=initial, last_metadata=final, payload_sha256=result)


def differences(before, after):
    m.require(set(before) == set(after), 'replacement namespace changed')
    return [dict(path=name, fields={field: [before[name][field], after[name][field]] for field in FIELDS
                                  if before[name][field] != after[name][field]})
            for name in before if before[name] != after[name]]


m.require(not os.path.lexists(m.ROOT / REPRO), 'existing reproduction; inspect first')
m.directory(m.DATA)
(m.ROOT / REPRO).mkdir(mode=0o700)
m.idle(m.TARGET)
original = m.census(m.TARGET)
record('backup-before.json', original)
m.rename(m.TARGET, BACKUP)
m.require(m.census(BACKUP) == original, 'backup descendants changed')
record('phase-start.json', dict(phase='quarantined', source_sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest(), head=HEAD))
status('prior replacement quarantined; starting fresh one-worker test')
environment = dict(os.environ, CARGO_BUILD_JOBS='1', RUST_TEST_THREADS='1')
with (m.ROOT / REPRO / 'fresh-tests.log').open('xb') as stream:
    build = subprocess.run(m.CARGO + ['test', *m.COMMON, '--target-dir', m.TARGET.as_posix(),
                                      '-p', 'linkedspec-runtime', '--test', 'rule_call_result_selection'],
                           cwd=m.ROOT, env=environment, stdout=stream, stderr=subprocess.STDOUT)
record('build-exit.json', dict(exit=build.returncode))
if build.returncode != 0:
    m.idle(m.TARGET)
    m.census(m.TARGET)
    m.rename(m.TARGET, REPRO / 'failed-fresh-target')
    m.idle(BACKUP)
    m.rename(BACKUP, m.TARGET)
    raise ValueError('reproduction build failed; prior replacement restored')
m.require(b'test result: ok. 6 passed; 0 failed;' in (m.ROOT / REPRO / 'fresh-tests.log').read_bytes(), 'six-test completion missing')
status('fresh six tests PASS; capturing full payload/stat epoch')
initial = payloads()
record('replacement-before.json', initial)
m.require(m.census(BACKUP) == original, 'backup changed during build')
m.idle(BACKUP)
m.require(m.census(BACKUP) == original, 'backup changed before cleanup')
m.context(HEAD)
record('clean-intent.json', dict(backup=BACKUP.as_posix(), source_sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest()))
status('payload/stat epoch captured; cleaning only prior generated replacement')
with (m.ROOT / REPRO / 'clean.log').open('xb') as stream:
    cleaned = subprocess.run(m.CARGO + ['clean', *m.COMMON, '--target-dir', BACKUP.as_posix()], cwd=m.ROOT,
                             env=dict(os.environ, CARGO_CACHE_RUSTC_INFO='0'), stdout=stream, stderr=subprocess.STDOUT)
record('clean-exit.json', dict(exit=cleaned.returncode))
m.require(cleaned.returncode == 0 and not os.path.lexists(m.ROOT / BACKUP), 'reproduction cleanup incomplete')
final = payloads()
record('replacement-after.json', final)
m.require(initial['payload_sha256'] == final['payload_sha256'], 'replacement payload changed during cleanup')
changes = differences(initial['last_metadata'], final['first_metadata'])
record('metadata-differences.json', changes)
print(json.dumps(dict(result='payloads-identical', paths=len(initial['payload_sha256']), metadata_changes=changes,
                      limits='Actual reproduction; the first attempt retained no per-path preimage and is not retroactively rewritten.'), sort_keys=True), flush=True)
