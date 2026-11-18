"""Bounded incremental-cache cleanup. Each mutating phase is explicitly one-shot."""
from datetime import datetime, timezone
import argparse
import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import stat
import subprocess
import tarfile
import time

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
HEAD = 'fc5966eaab3f88abaa5133ffd6d1612b3544c2d6'
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.45.0'
SOURCES = ('rust/target/debug/incremental', '.linkedspec-data/cache/nested-tree-rust-emitted-target/debug/incremental')


def sha(body):
    return hashlib.sha256(body).hexdigest()


def save(name, value):
    path = BASE / name
    assert not path.exists(), 'refuse to overwrite a phase record'
    body = (json.dumps(value, sort_keys=True, separators=(',', ':')) + '\n').encode()
    path.write_bytes(gzip.compress(body, mtime=0) if name.endswith('.gz') else body)


def load(name):
    body = (BASE / name).read_bytes()
    return json.loads(gzip.decompress(body) if name.endswith('.gz') else body)


def seal(label, paths):
    ids = {}
    with tarfile.open(BASE / (label + '-inputs.tar.gz'), 'x:gz') as archive:
        for path in paths:
            path = Path(path)
            assert path.is_file() and not path.is_symlink()
            body = path.read_bytes()
            ids[str(path)] = dict(bytes=len(body), sha256=sha(body), mode=stat.S_IMODE(path.stat().st_mode))
            archive.add(path, arcname=str(path), recursive=False)
    save(label + '-input-identities.json', ids)


def run(label, argv, environment=None):
    command = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    save(label + '-command.json', command)
    result = subprocess.run(argv, capture_output=True, env=environment)
    for channel in ('stdout', 'stderr'):
        path = BASE / (label + '-' + channel + '.gz')
        assert not path.exists()
        path.write_bytes(gzip.compress(getattr(result, channel), mtime=0))
    save(label + '-result.json', dict(command, exit=result.returncode, ended_utc=datetime.now(timezone.utc).isoformat()))
    return result


def identity(info):
    return [info.st_mode, info.st_dev, info.st_ino, info.st_size, info.st_mtime_ns,
            info.st_ctime_ns, info.st_blocks, info.st_nlink]


def namespace():
    references, bindings = [], []
    tree = {}
    for line in subprocess.check_output(['git', 'ls-tree', '-r', HEAD, '--', 'docs/claims'], text=True).splitlines():
        meta, path = line.split('\t')
        tree[path] = meta.split()[2]
    actual_paths = sorted(str(path) for path in Path('docs/claims').glob('*.json'))
    assert actual_paths == sorted(tree), 'complete activation claim namespace'
    for name in actual_paths:
        path = Path(name)
        assert path.is_file() and not path.is_symlink()
        body = path.read_bytes()
        assert hashlib.sha1(b'blob ' + str(len(body)).encode() + b'\0' + body).hexdigest() == tree[name], 'activation claim bytes'
        references.append(dict(path=name, revision=HEAD, blob=tree[name], sha256=sha(body)))
        record = json.loads(body)
        assert isinstance(record['claims'], list)
        for claim in record['claims']:
            for item in claim['durability'].get('inputs', []):
                value = (ROOT / item['path']).resolve(strict=False)
                for index, source in enumerate(SOURCES):
                    target = ROOT / source
                    if value == target or target.is_relative_to(value):
                        bindings.append(dict(claim=name, input=item['path'], root=index, relative='', subtree=True))
                    elif value.is_relative_to(target):
                        bindings.append(dict(claim=name, input=item['path'], root=index,
                                             relative=value.relative_to(target).as_posix(), subtree=value.is_dir()))
    return dict(references=references, bindings=bindings)


def bound(index, relative, bindings):
    return any(row['root'] == index and (not row['relative'] or relative == row['relative']
               or row['subtree'] and relative.startswith(row['relative'] + '/')) for row in bindings)


def inventory(lib):
    assert not (BASE / 'plan.json.gz').exists()
    refs = namespace()
    cutoff = int(subprocess.check_output(['git', 'show', '-s', '--format=%ct', HEAD], text=True)) * 1_000_000_000
    entries, roots, groups = [], [], {}
    for index, name in enumerate(SOURCES):
        source = Path(name)
        root_info = identity(source.lstat())
        assert stat.S_ISDIR(root_info[0]) and root_info[1] == ROOT.stat().st_dev
        test = lib.ConfinedTree(ROOT, name, root_info, {})
        test.close()
        roots.append(dict(path=name, identity=root_info))
        for directory, children, files in os.walk(source, followlinks=False):
            assert '.git' not in children + files, 'repository boundary'
            for filename in sorted(children + files):
                path = Path(directory) / filename
                info = identity(path.lstat())
                relative = path.relative_to(source).as_posix()
                lib.canonical_parts(relative)
                assert info[1] == root_info[1], 'volume boundary'
                kind = 'dir' if stat.S_ISDIR(info[0]) else 'file' if stat.S_ISREG(info[0]) else 'other'
                row = dict(root=index, path=relative, kind=kind, identity=info)
                entries.append(row)
                if kind == 'file':
                    groups.setdefault((info[1], info[2]), []).append(row)
            children[:] = [name for name in children if not (Path(directory) / name).is_symlink()]
    selected = []
    for key, names in sorted(groups.items()):
        info = names[0]['identity']
        if not all(row['identity'] == info for row in names) or not lib.closed_links(len(names), info[7]):
            continue
        if not all(lib.metadata_eligible('debug/incremental/' + row['path'], info, cutoff, ROOT.stat().st_dev)
                   and not bound(row['root'], row['path'], refs['bindings']) for row in names):
            continue
        first = names[0]
        path = Path(SOURCES[first['root']]) / first['path']
        fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW)
        try:
            assert identity(os.fstat(fd)) == info
            header = os.read(fd, 32)
            kind = lib.header_kind(header)
            if not all(lib.compatible('debug/incremental/' + row['path'], kind) for row in names):
                continue
            digest = lib.digest_fd(fd)
            assert identity(os.fstat(fd)) == info
        finally:
            os.close(fd)
        selected.append(dict(identity=info, names=[[row['root'], row['path']] for row in names], sha256=digest, header_kind=kind))
    totals = dict(names=sum(len(row['names']) for row in selected), inodes=len(selected),
                  logical_bytes=sum(row['identity'][3] for row in selected),
                  allocated_bytes=sum(row['identity'][6] * 512 for row in selected),
                  retained_entries=len(entries) - sum(len(row['names']) for row in selected))
    assert selected and totals['allocated_bytes'] > 0
    plan = dict(owner=OWNER, base=HEAD, roots=roots, entries=entries, selected=selected,
                namespace=refs, cutoff_ns=cutoff, totals=totals)
    save('plan.json.gz', plan)
    print(json.dumps(totals), flush=True)


def idle(plan, label):
    ids = {(row['identity'][1], row['identity'][2]) for row in plan['entries']}
    ids.update((row['identity'][1], row['identity'][2]) for row in plan['roots'])
    prefixes = [str(ROOT / name) for source in SOURCES for name in (source, source + '-cleanup45-quarantine')]
    argv = ['lsof', '-nP', '-u', str(os.getuid()), '-F0pfnDi']
    command = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    save(label + '-command.json', command)
    result = subprocess.run(argv, capture_output=True)
    hits, current, pid = [], {}, None

    def finish():
        if not current:
            return
        device, inode, name = current.get('D'), current.get('i'), current.get('n', '')
        key = (int(device, 16), int(inode)) if device and inode else None
        if key in ids or any(name == prefix or name.startswith(prefix + '/') for prefix in prefixes):
            hits.append(dict(pid=pid, fd=current.get('f'), inode_match=key in ids,
                             path=str(Path(name).relative_to(ROOT)) if name.startswith(str(ROOT) + '/') else '<external alias>'))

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
    record = dict(command, exit=result.returncode, stderr=result.stderr.decode(errors='replace'),
                  raw_stdout_sha256=sha(result.stdout), hits=hits,
                  accepted_idle=result.returncode == 0 and not result.stderr and not hits,
                  limits='Successful same-user boundary observation only. Unrelated process metadata is not retained. No other-user/future/concurrent-adversary guarantee.')
    save(label + '.json', record)
    assert record['accepted_idle'], 'incomplete or active liveness observation; no disposal'


def trees(lib, plan, quarantined):
    result = []
    for index, row in enumerate(plan['roots']):
        directories = {entry['path']: entry['identity'] for entry in plan['entries'] if entry['root'] == index and entry['kind'] == 'dir'}
        result.append(lib.ConfinedTree(ROOT, row['path'] + ('-cleanup45-quarantine' if quarantined else ''), row['identity'], directories))
    return result


def verify_entries(lib, plan, quarantined, removed=False, qualified=False):
    handles = trees(lib, plan, quarantined)
    selected = {tuple(name) for group in plan['selected'] for name in group['names']}
    entries = plan['entries']
    if qualified:
        import transition_guard
        entries = load('after-rust-entries.json.gz')
        transition_guard.validate_epoch(plan, entries)
    try:
        for row in entries:
            handle = handles[row['root']]
            if removed and (row['root'], row['path']) in selected:
                try:
                    handle.stat(row['path'])
                except FileNotFoundError:
                    continue
                raise AssertionError('selected original path remains')
            actual = identity(handle.stat(row['path']))
            assert (actual[:3] == row['identity'][:3] if row['kind'] == 'dir' else actual == row['identity']), 'retained identity changed'
    finally:
        for handle in handles:
            handle.close()


def quarantine(lib):
    plan = load('plan.json.gz')
    assert namespace() == plan['namespace'], 'claim bindings changed'
    verify_entries(lib, plan, False)
    idle(plan, 'idle-before-quarantine')
    for row in plan['roots']:
        source = Path(row['path'])
        quarantine_path = Path(str(source) + '-cleanup45-quarantine')
        assert not os.path.lexists(quarantine_path)
        os.rename(source, quarantine_path)
    save('quarantine.json', dict(roots=SOURCES, result='complete', selected=plan['totals']))


def qualify_headers(lib):
    plan = load('plan.json.gz')
    headers = []
    for group in plan['selected']:
        index, relative = group['names'][0]
        path = Path(SOURCES[index]) / relative
        fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW)
        try:
            assert identity(os.fstat(fd)) == group['identity']
            header = os.read(fd, 32)
            assert lib.header_kind(header) == group['header_kind']
            assert identity(os.fstat(fd)) == group['identity']
        finally:
            os.close(fd)
        headers.append(dict(names=group['names'], header_hex=header.hex()))
    save('headers.json.gz', headers)


def rust_check():
    plan = load('plan.json.gz')
    assert load('quarantine.json')['result'] == 'complete'
    for name in SOURCES:
        assert not os.path.lexists(name) and Path(name + '-cleanup45-quarantine').is_dir()
    inputs = ['rust/Cargo.toml', 'rust/Cargo.lock', 'rust/linkedspec-runtime/tests/rule_call_result_selection.rs',
              'tools/run_cargo_local.sh', 'tools/project_data_env.sh', 'tools/project_data_run.sh']
    save('rust-inputs.json', {name: dict(revision=HEAD, sha256=sha(Path(name).read_bytes())) for name in inputs})
    env = dict(os.environ, CARGO_BUILD_JOBS='1')
    argv = ['bash', 'tools/run_cargo_local.sh', 'test', '--manifest-path', 'rust/Cargo.toml', '--locked', '--offline', '-p', 'linkedspec-runtime', '--test', 'rule_call_result_selection']
    result = run('rust', argv, env)
    assert result.returncode == 0 and b'6 passed; 0 failed' in result.stdout, 'current Rust route failed; restore quarantine before other work'
    matches = re.findall(rb'Running tests/rule_call_result_selection\.rs \(([^)]+)\)', result.stderr)
    assert len(matches) == 1
    path = Path(matches[0].decode())
    path = path if path.is_absolute() else ROOT / path
    assert path.resolve().is_relative_to(ROOT / 'rust/target') and not path.is_symlink()
    body = path.read_bytes()
    (BASE / 'actual-test-executable.gz').write_bytes(gzip.compress(body, mtime=0))
    save('rust-proof.json', dict(result='PASS', tests=6, unavailable=SOURCES,
                                executable=dict(path=path.relative_to(ROOT).as_posix(), bytes=len(body), sha256=sha(body), mode=stat.S_IMODE(path.stat().st_mode)),
                                limits='One warm offline target with old incremental caches unavailable. Executable copy is after use; complete native/transitive/per-read custody remains4.2/SESSION5. No cold bootstrap or full Rust suite.'))


def dispose(lib):
    plan = load('plan.json.gz')
    assert load('rust-proof.json')['result'] == 'PASS'
    assert namespace() == plan['namespace'], 'claim bindings changed'
    assert load('link-transition.json')['result'] == 'PASS'
    verify_entries(lib, plan, True, qualified=True)
    idle(plan, 'idle-before-disposal')
    assert not (BASE / 'removal-journal.jsonl').exists()
    handles = trees(lib, plan, True)
    try:
        with (BASE / 'removal-journal.jsonl').open('x') as journal:
            for group in plan['selected']:
                index, relative = group['names'][0]
                fd = handles[index].open(relative)
                try:
                    saved = group['identity']
                    assert identity(os.fstat(fd)) == saved
                    lib.check_hash(fd, group['sha256'])
                    links, ctime = saved[7], saved[5]
                    for index, relative in group['names']:
                        actual = identity(handles[index].stat(relative))
                        lib.check_inode(actual, saved, links, ctime)
                        handles[index].unlink(relative)
                        links -= 1
                        actual = identity(os.fstat(fd))
                        lib.check_inode(actual, saved, links)
                        ctime = actual[5]
                    assert links == 0
                    journal.write(json.dumps(dict(names=group['names'], inode=saved[2], final_links=links, sha256=group['sha256'])) + '\n')
                    journal.flush()
                finally:
                    os.close(fd)
    finally:
        for handle in handles:
            handle.close()
    verify_entries(lib, plan, True, removed=True, qualified=True)
    recreated = []
    for index, name in enumerate(SOURCES):
        if os.path.lexists(name):
            assert Path(name).is_dir() and not Path(name).is_symlink()
            destination = Path('.linkedspec-data/verification/compiler-cleanup45-recreated-' + str(index))
            assert not destination.exists()
            os.rename(name, destination)
            recreated.append(str(destination))
        os.rename(name + '-cleanup45-quarantine', name)
    verify_entries(lib, plan, False, removed=True, qualified=True)
    assert all(not os.path.lexists(name + '-cleanup45-quarantine') for name in SOURCES)
    save('disposal.json', dict(result='PASS', totals=plan['totals'], restored_original_roots=True,
                              recreated_cache_locations=recreated, quarantine_absent=True,
                              qualified_external_link_losses=load('link-transition.json')['changed_files'],
                              limits='Unique-inode logical/allocated metadata, not physical/APFS free-space causality. Disposable payloads are intentionally not archived. All retained payload stat identities survive from original capture; eight outside-link losses during Rust are independently qualified and post-Rust full stat identities remain exact through disposal. Directory mode/device/inode remain exact.'))
    print(json.dumps(plan['totals']), flush=True)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('phase', choices=('inventory', 'headers', 'quarantine', 'rust', 'dispose'))
    args = parser.parse_args()
    assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
    assert '- ID: `' + OWNER + '`\n  Status: `active`' in Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md').read_text()
    paths = sorted(BASE.glob('*.py')) + [Path(name) for name in ('tools/run_python_project_data.sh', 'tools/project_data_run.sh', 'tools/project_data_env.sh')]
    if args.phase != 'inventory':
        paths += [BASE / 'plan.json.gz']
    if args.phase == 'dispose':
        paths += [BASE / name for name in ('headers.json.gz', 'after-rust-entries.json.gz', 'link-transition.json', 'rust-proof.json', 'guards-qualified.json')]
    seal(args.phase, paths)
    import support as lib
    if args.phase == 'inventory':
        inventory(lib)
    elif args.phase == 'headers':
        qualify_headers(lib)
    elif args.phase == 'quarantine':
        quarantine(lib)
    elif args.phase == 'rust':
        rust_check()
    else:
        dispose(lib)


if __name__ == '__main__':
    main()
