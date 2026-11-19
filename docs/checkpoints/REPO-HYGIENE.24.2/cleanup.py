"""Remove only byte-qualified ordinary copies of the history producer's Git inputs.

Plans, channels and per-file journals are ignored local output. Unmatched files,
links, special entries and repository/device boundaries are always retained.
"""
import argparse
import ast
from datetime import datetime, timezone
import gzip
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import stat
import subprocess

ROOT = Path(__file__).resolve().parents[3]
SOURCE = '.linkedspec-data/scratch/history-rollover-eof'
DATA = ROOT / '.linkedspec-data/repo-hygiene24-disposal-2026-11-19'
ACTIVATION = '07b219cbf0eb16262d5aa688e8bbdbf7c7bd9e2c'
PRODUCER = 'tools/test_document_history_rollover.py'
SUPPORT = 'docs/checkpoints/compiler-cache-cleanup45-2026-11-18/accepted_support.py'
OWNER = 'REPO-HYGIENE.24.2'


def require(condition, message):
    if not condition:
        raise ValueError(message)


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def git(*arguments):
    return subprocess.check_output(['git', '-C', str(ROOT), *arguments])


def directory(relative):
    path = Path(relative)
    require(not path.is_absolute() and '..' not in path.parts, 'noncanonical directory')
    cursor = ROOT
    for part in path.parts:
        cursor /= part
        info = cursor.lstat()
        require(stat.S_ISDIR(info.st_mode) and info.st_dev == ROOT.stat().st_dev
                and info.st_uid == os.getuid() and not os.path.lexists(cursor / '.git'),
                'directory symlink/device/owner/repository boundary')
    return cursor


def output(name, value):
    directory(DATA.relative_to(ROOT))
    raw = (json.dumps(value, sort_keys=True, separators=(',', ':')) + '\n').encode()
    if name.endswith('.gz'):
        raw = gzip.compress(raw, mtime=0)
    with (DATA / name).open('xb') as stream:
        stream.write(raw)
        stream.flush()
        os.fsync(stream.fileno())


def load(name):
    raw = (DATA / name).read_bytes()
    return json.loads(gzip.decompress(raw) if name.endswith('.gz') else raw)


def support():
    spec = importlib.util.spec_from_file_location('history_cleanup_access', ROOT / SUPPORT)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    module.SOURCE = SOURCE
    module.QUARANTINE = SOURCE + '-unused-private-boundary'
    return module


def logical(identity):
    # APFS allocation is diagnostic, not file identity (Rust cleanup45.2.1).
    return identity[:6] + identity[7:]


def digest_fd(descriptor):
    os.lseek(descriptor, 0, os.SEEK_SET)
    digest = hashlib.sha256()
    while chunk := os.read(descriptor, 1024 * 1024):
        digest.update(chunk)
    return digest.hexdigest()


def census(hashes=True):
    directory(SOURCE)
    lib = support()
    rows, aliases = [], {}
    device = ROOT.stat().st_dev
    for folder, dirs, files, descriptor in os.fwalk(ROOT / SOURCE, follow_symlinks=False):
        relative_folder = Path(folder).relative_to(ROOT / SOURCE)
        info = os.fstat(descriptor)
        require(info.st_dev == device and info.st_uid == os.getuid(), 'walk boundary changed')
        lib.ConfinedTree.no_repository(descriptor)
        rows.append(dict(path=relative_folder.as_posix(), kind='dir', uid=info.st_uid,
                         identity=lib.identity(info)))
        for name in sorted(dirs + files):
            info = os.stat(name, dir_fd=descriptor, follow_symlinks=False)
            relative = (relative_folder / name).as_posix()
            item = dict(path=relative, uid=info.st_uid, identity=lib.identity(info))
            if stat.S_ISDIR(info.st_mode):
                child = os.open(name, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW, dir_fd=descriptor)
                try:
                    foreign = (info.st_dev != device or info.st_uid != os.getuid()
                               or os.path.lexists(Path(folder) / name / '.git'))
                finally:
                    os.close(child)
                if foreign:
                    dirs.remove(name)
                    item['kind'] = 'boundary'
                    rows.append(item)
                continue
            if name in dirs:
                dirs.remove(name)  # fwalk must never enter a directory symlink.
            if stat.S_ISLNK(info.st_mode):
                item.update(kind='symlink', target=os.readlink(name, dir_fd=descriptor))
            elif (stat.S_ISREG(info.st_mode) and info.st_dev == device
                  and info.st_uid == os.getuid()):
                item['kind'] = 'file'
                if hashes:
                    key = (info.st_dev, info.st_ino)
                    cached = aliases.get(key)
                    if cached and logical(cached[0]) == logical(item['identity']):
                        item['sha256'] = cached[1]
                    else:
                        handle = os.open(name, os.O_RDONLY | os.O_NOFOLLOW, dir_fd=descriptor)
                        try:
                            require(logical(lib.identity(os.fstat(handle))) == logical(item['identity']),
                                    'file changed before hashing')
                            item['sha256'] = digest_fd(handle)
                            require(logical(lib.identity(os.fstat(handle))) == logical(item['identity']),
                                    'file changed while hashing')
                        finally:
                            os.close(handle)
                        aliases[key] = item['identity'], item['sha256']
            else:
                item['kind'] = 'boundary'  # No opening a device, socket or foreign entry.
            rows.append(item)
    return sorted(rows, key=lambda item: item['path'])


def canonical_inputs():
    tree = ast.parse((ROOT / PRODUCER).read_bytes())
    assignments = [node for node in tree.body if isinstance(node, ast.Assign)
                   and any(isinstance(target, ast.Name) and target.id == 'SOURCE_REVISION'
                           for target in node.targets)]
    require(len(assignments) == 1, 'producer source revision is ambiguous')
    revision = ast.literal_eval(assignments[0].value)
    revision = git('rev-parse', revision).decode().strip()
    result = {}
    entries = git('ls-tree', '-rz', revision, '--', 'docs/history/changes',
                  'docs/history/development-notes')
    for entry in entries.split(b'\0'):
        if not entry:
            continue
        header, raw_path = entry.split(b'\t', 1)
        mode, kind, blob = header.decode().split()
        require(kind == 'blob' and mode == '100644', 'canonical input is not ordinary authored text')
        path = raw_path.decode()
        raw = git('cat-file', 'blob', blob)
        result[path] = dict(blob=blob, bytes=len(raw), sha256=sha(raw), mode=0o644)
    require(result, 'no canonical history source inputs')
    return revision, result


def classify(row, inputs):
    parts = Path(row['path']).parts
    if (row['kind'] != 'file' or len(parts) < 4
            or not re.fullmatch(r'(?:original|repaired)-[a-zA-Z0-9_-]+', parts[0])
            or not re.fullmatch(r'(?:change_history|engineering_notes)-[a-z0-9-]+', parts[1])):
        return None
    source = Path(*parts[2:]).as_posix()
    expected = inputs.get(source)
    if not expected:
        return None
    info = row['identity']
    if (row['uid'] != os.getuid() or info[1] != ROOT.stat().st_dev or info[7] != 1
            or stat.S_IMODE(info[0]) != expected['mode'] or info[3] != expected['bytes']
            or row.get('sha256') != expected['sha256']):
        return None
    return source


def idle(rows, label, source=SOURCE):
    """Existing compiler-cleanup same-user lsof protocol, including inode aliases."""
    identities = {(row['identity'][1], row['identity'][2]) for row in rows}
    prefix = str(ROOT / source)
    argv = ['lsof', '-nP', '-u', str(os.getuid()), '-F0pfnDi']
    result = subprocess.run(argv, capture_output=True)
    hits, current, pid = [], {}, None

    def finish():
        if not current:
            return
        device, inode, name = current.get('D'), current.get('i'), current.get('n', '')
        key = (int(device, 16), int(inode)) if device and inode else None
        if key in identities or name == prefix or name.startswith(prefix + '/'):
            hits.append(dict(pid=pid, fd=current.get('f'), inode_match=key in identities))

    for raw in result.stdout.split(b'\0'):
        field = raw.lstrip(b'\n')
        if not field:
            continue
        kind, value = chr(field[0]), field[1:].decode(errors='replace')
        if kind == 'p':
            finish()
            current, pid = {}, value
        elif kind == 'f':
            finish()
            current = dict(f=value)
        elif kind in ('D', 'i', 'n'):
            current[kind] = value
    finish()
    accepted = result.returncode == 0 and not result.stderr and not hits
    output(label + '.json', dict(argv=argv, exit=result.returncode,
           stderr=result.stderr.decode(errors='replace'), stdout_sha256=sha(result.stdout),
           hits=hits, accepted_idle=accepted,
           limits='Successful same-user observation only; no future or adversarial writer guarantee.'))
    require(accepted, 'incomplete or active liveness observation')


def namespace(expected):
    actual = census(hashes=False)
    require([row['path'] for row in actual] == [row['path'] for row in expected], 'namespace changed')
    for old, new in zip(expected, actual):
        require(old['kind'] == new['kind'] and old['uid'] == new['uid']
                and logical(old['identity']) == logical(new['identity'])
                and old.get('target') == new.get('target'), 'source identity changed')


def file_check(lib, descriptor, row):
    info = os.fstat(descriptor)
    require(info.st_uid == row['uid'] and logical(lib.identity(info)) == logical(row['identity']),
            'candidate identity changed')
    require(digest_fd(descriptor) == row['sha256'], 'candidate payload changed')
    require(logical(lib.identity(os.fstat(descriptor))) == logical(row['identity']),
            'candidate changed while hashing')


def root_check(lib, access, expected):
    named = directory(SOURCE).stat()
    opened = os.fstat(access.fd)
    require(named.st_uid == opened.st_uid == expected['uid']
            and lib.identity(named)[:3] == lib.identity(opened)[:3] == expected['identity'][:3],
            'active fixture root identity changed')
    lib.ConfinedTree.no_repository(access.fd)


def plan():
    require(git('rev-parse', 'HEAD').decode().strip() == ACTIVATION, 'activation moved')
    require(not (DATA / 'plan.json.gz').exists(), 'plan already exists')
    revision, inputs = canonical_inputs()
    rows = census()
    selected = []
    for row in rows:
        source = classify(row, inputs)
        if source:
            selected.append(dict(path=row['path'], source=source))
    chosen = {row['path'] for row in selected}
    totals = dict(entries=len(rows), selected_names=len(selected),
                  selected_logical_bytes=sum(row['identity'][3] for row in rows if row['path'] in chosen),
                  selected_allocated_bytes=sum(row['identity'][6] * 512 for row in rows if row['path'] in chosen),
                  retained_entries=len(rows) - len(selected))
    require(selected, 'no qualified copies; no deletion authorized')
    source_hashes = {path: sha((ROOT / path).read_bytes())
                     for path in (PRODUCER, SUPPORT, Path(__file__).relative_to(ROOT).as_posix())}
    record = dict(owner=OWNER, activation=ACTIVATION, source=SOURCE, revision=revision,
                  canonical=inputs, rows=rows, selected=selected, totals=totals, source_hashes=source_hashes)
    output('plan.json.gz', record)
    print(json.dumps(totals, sort_keys=True), flush=True)


def dispose():
    record = load('plan.json.gz')
    require(record['activation'] == ACTIVATION and record['source'] == SOURCE
            and git('rev-parse', 'HEAD').decode().strip() == ACTIVATION, 'wrong disposal boundary')
    for path, digest in record['source_hashes'].items():
        require(sha((ROOT / path).read_bytes()) == digest, 'cleanup source changed after plan')
    revision, inputs = canonical_inputs()
    require(revision == record['revision'] and inputs == record['canonical'], 'canonical inputs changed')
    rows = record['rows']
    namespace(rows)
    chosen = {item['path'] for item in record['selected']}
    require(len(chosen) == len(record['selected']) and chosen, 'invalid selection')
    require(chosen == {row['path'] for row in rows if classify(row, inputs)}, 'selection drift')
    idle(rows, 'idle-before-disposal')
    lib = support()
    root = next(row for row in rows if row['path'] == '.')
    directories = {row['path']: row['identity'] for row in rows if row['kind'] == 'dir'}
    access = lib.ConfinedTree(ROOT, SOURCE, root['identity'], directories)
    removed = 0
    try:
        with (DATA / 'unlink-journal.jsonl').open('x') as journal:
            for row in rows:
                if row['path'] not in chosen:
                    continue
                root_check(lib, access, root)
                # Rewalk every ancestor instead of trusting a cached parent after namespace changes.
                for handle in access.cache.values():
                    os.close(handle)
                access.cache.clear()
                descriptor = access.open(row['path'])
                try:
                    file_check(lib, descriptor, row)
                    require(logical(lib.identity(access.stat(row['path']))) == logical(row['identity']),
                            'candidate name replaced before unlink')
                    access.unlink(row['path'])
                finally:
                    os.close(descriptor)
                removed += 1
                journal.write(json.dumps(dict(path=row['path'], sha256=row['sha256'], removed=True)) + '\n')
                journal.flush()
                os.fsync(journal.fileno())
                if removed % 5000 == 0:
                    print('verified copies removed:', removed, flush=True)
    finally:
        access.close()
    final = census()
    retained = [row for row in rows if row['path'] not in chosen]
    require([row['path'] for row in final] == [row['path'] for row in retained], 'unexpected final residue')
    for old, new in zip(retained, final):
        require(old['kind'] == new['kind'] and old['uid'] == new['uid'], 'retained kind/owner changed')
        if old['kind'] == 'dir':
            require(old['identity'][:3] == new['identity'][:3], 'retained directory replaced')
        else:
            require(logical(old['identity']) == logical(new['identity'])
                    and old.get('sha256') == new.get('sha256')
                    and old.get('target') == new.get('target'), 'retained data changed')
    output('result.json', dict(result='PASS', removed_names=removed, totals=record['totals'],
           retained_entries=len(final), retained_payloads_exact=True, directories_preserved=True,
           ended_utc=datetime.now(timezone.utc).isoformat(),
           limits='File metadata accounting only, not physical/APFS freed space. Unmatched copies remain.'))
    print(json.dumps(load('result.json'), sort_keys=True), flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('phase', choices=('plan', 'dispose'))
    args = parser.parse_args()
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use the project-data Python wrapper')
    os.chdir(ROOT)
    directory(DATA.parent.relative_to(ROOT))
    if not DATA.exists():
        DATA.mkdir(mode=0o700)
    directory(DATA.relative_to(ROOT))
    (plan if args.phase == 'plan' else dispose)()


if __name__ == '__main__':
    main()
