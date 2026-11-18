"""Private distinguishing controls; no real cache is modified here."""
import gzip
import hashlib
import json
import os
from pathlib import Path
import stat
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
OLD = Path('.linkedspec-data/verification/project-data-cleanup46-3')
INPUTS = [BASE / name for name in ('guards_qualified.py', 'cleanup.py', 'support.py', 'accepted_support.py')]
INPUTS += [OLD / name for name in ('compiler-probe.json', 'executable-probe.json', 'compiler-probe/cleanup_fixture.o', 'compiler-probe/executable')]
ids = {}
with tarfile.open(BASE / 'guards-qualified-inputs.tar.gz', 'x:gz') as archive:
    for path in INPUTS:
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'guards-qualified-input-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')

import cleanup
import support as lib

checks = []


def rejects(name, action, expected=None):
    try:
        action()
    except (AssertionError, ValueError) as error:
        if expected:
            assert expected in str(error), (name, str(error))
        checks.append(dict(control=name, refusal=str(error)))
    else:
        raise AssertionError('surviving guard: ' + name)


for path in ('../escape.o', '/absolute.o', 'a//b.o', 'a/./b.o'):
    rejects('canonical path ' + path, lambda: lib.canonical_parts(path))
fixture = Path('.linkedspec-data/verification/compiler-cleanup45-guards-qualified')
fixture.mkdir()
object_bytes = (OLD / 'compiler-probe/cleanup_fixture.o').read_bytes()
object_row = next(row for row in json.loads((OLD / 'compiler-probe.json').read_bytes())['outputs'] if row['path'].endswith('/cleanup_fixture.o'))
assert hashlib.sha256(object_bytes).hexdigest() == object_row['sha256']
executable = (OLD / 'compiler-probe/executable').read_bytes()
assert hashlib.sha256(executable).hexdigest() == json.loads((OLD / 'executable-probe.json').read_bytes())['sha256']
assert lib.compatible('debug/incremental/session/output.o', lib.header_kind(object_bytes[:32]))
assert not lib.compatible('debug/incremental/session/disguised.o', lib.header_kind(executable[:32]))
checks.append(dict(control='actual public compiler object accepted and disguised executable refused', result='PASS'))

source = fixture / 'source'
source.mkdir()
path = source / 'output.o'
path.write_bytes(object_bytes)
path.chmod(0o600)
alias = fixture / 'outside-alias.o'
os.link(path, alias)
assert path.stat().st_ino == alias.stat().st_ino and path.stat().st_nlink == 2
assert not lib.closed_links(1, path.stat().st_nlink)
def unsafe_metadata_only_model():
    admitted = lib.metadata_eligible('debug/incremental/session/output.o', lib.identity(path.stat()), path.stat().st_mtime_ns + 1, path.stat().st_dev)
    assert not admitted, 'unsafe model admitted an externally linked object'

rejects('executed metadata-only model RED', unsafe_metadata_only_model, 'externally linked')
checks.append(dict(control='actual complete two-name hardlink group accepted', result=lib.closed_links(2, path.stat().st_nlink)))
assert checks[-1]['result'] is True

binding = dict(claims=[dict(durability=dict(status='checked', mode='historical', inputs=[dict(path='rust/target/debug/incremental/protected.bin')]))])
assert list(lib.artifact_paths(binding)) == ['rust/target/debug/incremental/protected.bin']
assert cleanup.bound(0, 'protected.bin', [dict(root=0, relative='protected.bin', subtree=False)])
assert cleanup.bound(0, 'sub/protected.bin', [dict(root=0, relative='sub', subtree=True)])
assert not cleanup.bound(1, 'protected.bin', [dict(root=0, relative='protected.bin', subtree=False)])
checks.append(dict(control='nested historical bindings and subtree boundaries', result='PASS'))

allowed = lib.SOURCES
lib.SOURCES = (source.as_posix(),)
root_identity = lib.identity(source.stat())
try:
    tree = lib.ConfinedTree(Path.cwd(), source.as_posix(), root_identity, {})
    fd = tree.open('output.o')
    try:
        rejects('payload hash change', lambda: lib.check_hash(fd, '0' * 64), 'payload hash')
        (source / 'symlink.o').symlink_to(alias.resolve())
        try:
            tree.open('symlink.o')
        except OSError:
            checks.append(dict(control='symbolic leaf refused', result='PASS'))
        else:
            raise AssertionError('symbolic leaf admitted')
        # The descriptor remains open while the real public lsof command runs.
        plan = dict(entries=[dict(identity=lib.identity(os.fstat(fd)))], roots=[dict(identity=root_identity)])
        rejects('actual live alias refused', lambda: cleanup.idle(plan, 'guard-qualified-live-alias'), 'liveness')
        observation = cleanup.load('guard-qualified-live-alias.json')
        assert observation['exit'] == 0 and not observation['stderr'] and any(row['inode_match'] for row in observation['hits']), 'actual live refusal, not inspection denial'
    finally:
        os.close(fd)
        tree.close()
    # A marker is a private guard fixture, not an initialized Git repository.
    (source / '.git').write_text('private boundary fixture\n')
    rejects('repository ancestor refused', lambda: lib.ConfinedTree(Path.cwd(), source.as_posix(), root_identity, {}), 'repository')
finally:
    lib.SOURCES = allowed
cleanup.save('guards-qualified.json', dict(result='PASS', controls=checks, actual_cache_touched=False,
                                 limits='Private current guards plus retained actual public-compiler payloads. Alias inspection succeeds and observes a real open inode; no other-user or concurrent-adversary guarantee.'))
print(json.dumps(dict(result='PASS', controls=len(checks), actual_cache_touched=False)), flush=True)
