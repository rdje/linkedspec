"""Compare allocation-rounding models with the actual dated whole-tree digest.

Models must match every encoded row of the saved digest, not just its byte sum.
A same-volume generated fixture separately observes write/flush allocation.
This does not establish physical/APFS free-space causality.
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
current = module.census(module.TARGET)
root = module.directory(module.TARGET)
rows, unique = [], {}
for directory, children, files in os.walk(root, followlinks=False):
    children.sort()
    files.sort()
    for name in children + files:
        path = Path(directory) / name
        value = path.lstat()
        row = [path.relative_to(root).as_posix(), value.st_dev, value.st_ino, value.st_mode,
               value.st_uid, value.st_nlink, value.st_size, value.st_mtime_ns, value.st_ctime_ns, value.st_blocks]
        rows.append(row)
        if stat.S_ISREG(value.st_mode):
            unique.setdefault((value.st_dev, value.st_ino), row)

def digest(values):
    return hashlib.sha256(b''.join(json.dumps(row, separators=(',', ':')).encode() + b'\n'
                                   for row in values)).hexdigest()

module.require(digest(rows) == current['fingerprint'], 'current rows changed')
models = []
for quantum in (512, 4096, 16384, 65536):
    modified = []
    for row in rows:
        value = list(row)
        if stat.S_ISREG(row[3]):
            value[-1] = ((row[6] + quantum - 1) // quantum) * quantum // 512
        modified.append(value)
    model_digest = digest(modified)
    total = sum(((row[6] + quantum - 1) // quantum) * quantum for row in unique.values())
    models.append(dict(quantum=quantum, digest=model_digest, allocated_file_bytes=total,
                       matches_prior=model_digest == saved['replacement']['fingerprint'],
                       matches_current=model_digest == current['fingerprint']))
for label, selected in (
    ('binary-outputs', lambda row: Path(row[0]).suffix in ('.o', '.rlib', '.rmeta', '.bin') or bool(row[3] & 0o111)),
    ('objects', lambda row: Path(row[0]).suffix == '.o'),
    ('above-one-block', lambda row: row[6] > 4096),
):
    modified, unique_modified = [], {}
    for row in rows:
        value = list(row)
        if stat.S_ISREG(row[3]) and selected(row):
            value[-1] = ((row[6] + 16383) // 16384) * 32
        modified.append(value)
        if stat.S_ISREG(row[3]):
            unique_modified[(row[1], row[2])] = value[-1] * 512
    result = digest(modified)
    models.append(dict(model=label, digest=result, allocated_file_bytes=sum(unique_modified.values()),
                       matches_prior=result == saved['replacement']['fingerprint']))
module.require(module.census(module.TARGET) == current, 'namespace changed during model comparison')
print(json.dumps(dict(models=models, actual_prior=saved['replacement'], actual_current=current), sort_keys=True), flush=True)

fixture = Path(os.environ['LINKEDSPEC_RUN_DIR']).relative_to(module.ROOT) / 'allocation-flush'
module.directory(fixture.parent)
(module.ROOT / fixture).mkdir()
for size in (1, 4097, 8193, 16385, 1048577):
    path = module.ROOT / fixture / (str(size) + '.bin')
    payload = (b'generated allocation control\n' * ((size + 28) // 29 + 1))[:size]
    module.require(len(payload) == size, 'control construction length')
    with path.open('xb') as stream:
        stream.write(payload)
    before = path.stat()
    with path.open('rb') as stream:
        first_hash = hashlib.sha256(stream.read()).hexdigest()
        os.fsync(stream.fileno())
    after = path.stat()
    second_hash = hashlib.sha256(path.read_bytes()).hexdigest()
    fields = ('st_dev', 'st_ino', 'st_mode', 'st_uid', 'st_nlink', 'st_size', 'st_mtime_ns', 'st_ctime_ns')
    same_fields = all(getattr(before, name) == getattr(after, name) for name in fields)
    module.require(first_hash == second_hash == hashlib.sha256(payload).hexdigest(), 'control payload changed')
    print(json.dumps(dict(fixture_size=size, before_blocks=before.st_blocks, after_fsync_blocks=after.st_blocks,
                          logical_stat_fields_identical=same_fields, sha256=first_hash), sort_keys=True), flush=True)

# LLVM/linker-style memory-mapped output, independently of Cargo or dependencies.
import mmap
for size in (1, 4097, 8193, 16385, 1048577):
    path = module.ROOT / fixture / ('mapped-' + str(size) + '.bin')
    payload = (b'generated mapped allocation control\n' * (size // 16 + 1))[:size]
    with path.open('x+b') as stream:
        stream.truncate(size)
        mapping = mmap.mmap(stream.fileno(), size)
        mapping[:] = payload
        before = os.fstat(stream.fileno())
        first_hash = hashlib.sha256(mapping).hexdigest()
        mapping.flush()
        flushed = os.fstat(stream.fileno())
        mapping.close()
        os.fsync(stream.fileno())
        after = os.fstat(stream.fileno())
    second_hash = hashlib.sha256(path.read_bytes()).hexdigest()
    module.require(first_hash == second_hash == hashlib.sha256(payload).hexdigest(), 'mapped control payload changed')
    same_fields = all(getattr(before, name) == getattr(after, name) for name in fields)
    print(json.dumps(dict(mapped_fixture_size=size, before_blocks=before.st_blocks,
                          after_flush_blocks=flushed.st_blocks, after_close_fsync_blocks=after.st_blocks,
                          logical_stat_fields_identical=same_fields, sha256=first_hash), sort_keys=True), flush=True)
