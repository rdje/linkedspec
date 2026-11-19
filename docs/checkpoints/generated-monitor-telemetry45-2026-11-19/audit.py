"""Verify only the copied compiler-cleanup monitor family; never delete payloads."""
import argparse
from contextlib import redirect_stdout
import hashlib
import importlib.util
import io
import json
import os
from pathlib import Path
import stat
import subprocess
import sys
import tarfile

ROOT = Path(__file__).resolve().parents[3]
TARGET = Path('docs/checkpoints/compiler-cache-cleanup45-2026-11-18/telemetry')
ORIGINAL = Path('.linkedspec-data/push-monitor/20261118T065634.561792Z')
PREIMAGE = '1c8a64295f27dd8a04abb434159bb40c2b0afe41'
PRODUCER = Path('docs/checkpoints/publication-size-monitor-2026-11-12/measure.py')
TAGS = ('memory', 'head', 'base', 'ahead', 'git-version', 'object-format',
        'pack-config', 'objects', 'object-metadata', 'empty-range',
        'head-after', 'base-after', 'pack-config-after')
NAMES = frozenset(tag + suffix for tag in TAGS for suffix in
                  ('-command.json', '-exit.txt', '-stdout.gz', '-stderr.gz')) | frozenset((
    'object-metadata-stdin.gz', 'empty-range-stdin.gz', 'producer-input-identities.json',
    'producer-inputs.tar.gz', 'revisions.txt', 'result.json',
    'pack-command.json', 'pack-exit.txt', 'pack-stderr.log', 'pack-stderr.gz'))
INPUTS = frozenset((PRODUCER.as_posix(), PRODUCER.with_name('policy.json').as_posix(),
                   'tools/project_data_run.sh', 'tools/project_data_env.sh',
                   'tools/run_python_project_data.sh'))


def require(ok, message):
    if not ok:
        raise ValueError(message)


def git(*arguments):
    return subprocess.check_output(['git', *arguments], cwd=ROOT,
           env=dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1'))


def directory(relative):
    require(not relative.is_absolute() and relative.parts and '..' not in relative.parts,
            'noncanonical relative directory')
    current = ROOT
    for part in relative.parts:
        current /= part
        row = current.lstat()
        require(stat.S_ISDIR(row.st_mode) and row.st_uid == os.getuid()
                and row.st_dev == ROOT.stat().st_dev and not os.path.lexists(current / '.git'),
                'directory owner/link/device/repository boundary')
    return current


def read(relative):
    path = directory(relative.parent) / relative.name
    descriptor = os.open(path, os.O_RDONLY | os.O_NOFOLLOW)
    with os.fdopen(descriptor, 'rb') as stream:
        before = os.fstat(stream.fileno())
        require(stat.S_ISREG(before.st_mode) and before.st_uid == os.getuid()
                and before.st_dev == ROOT.stat().st_dev and before.st_size <= 4 * 1024 * 1024,
                'unsafe or oversized sidecar/source')
        body = stream.read()
        after = os.fstat(stream.fileno())
    require((before.st_mode, before.st_dev, before.st_ino, before.st_size, before.st_mtime_ns,
             before.st_ctime_ns) == (after.st_mode, after.st_dev, after.st_ino, after.st_size,
                                     after.st_mtime_ns, after.st_ctime_ns), 'file changed during read')
    return body, stat.S_IMODE(before.st_mode)


def copied(target, source, expected=None):
    body, mode = read(target)
    original, original_mode = read(source)
    require(body == original and mode == original_mode, 'copy bytes/mode differ')
    if expected is not None:
        require(body == expected, 'indexed copy bytes differ')
    return dict(name=target.name, bytes=len(body), mode=mode, sha256=hashlib.sha256(body).hexdigest())


def source_inputs(relative, revision):
    identities = json.loads(read(relative / 'producer-input-identities.json')[0])
    require(identities.keys() == INPUTS, 'producer source population')
    members = {}
    archive = read(relative / 'producer-inputs.tar.gz')[0]
    with tarfile.open(fileobj=io.BytesIO(archive), mode='r:gz') as packed:
        for member in packed:
            require(member.name in INPUTS and member.name not in members and member.isfile()
                    and member.size <= 1024 * 1024, 'source archive membership/type/size')
            row = identities[member.name]
            require(set(row) == {'bytes', 'mode', 'sha256'}, 'source identity fields')
            body = packed.extractfile(member).read()
            require(len(body) == row['bytes'] and hashlib.sha256(body).hexdigest() == row['sha256']
                    and member.mode & 0o777 == row['mode'], 'captured source identity')
            entries = git('ls-tree', '-z', revision, '--', member.name).split(b'\0')
            require(len(entries) == 2 and entries[0], 'source Git preimage membership')
            header, name = entries[0].split(b'\t', 1)
            mode, kind, blob = header.decode().split()
            require(name.decode() == member.name and kind == 'blob' and mode in ('100644', '100755')
                    and int(mode, 8) & 0o777 == row['mode']
                    and git('cat-file', 'blob', blob) == body, 'source Git bytes/mode differ')
            members[member.name] = row
    require(members.keys() == INPUTS, 'incomplete source archive')
    return members


def inspect(after):
    require(set(os.listdir(directory(TARGET))) == NAMES, 'copied namespace differs')
    original_names = {p.name for p in directory(ORIGINAL).iterdir()
                      if p.suffix not in ('.pack', '.idx', '.rev')}
    require(original_names == NAMES, 'original producer namespace differs')
    indexed = {}
    for entry in git('ls-files', '--stage', '-z', '--', TARGET.as_posix()).split(b'\0'):
        if not entry:
            continue
        header, name = entry.split(b'\t', 1)
        mode, blob, stage = header.decode().split()
        path = Path(name.decode())
        require(stage == '0' and mode in ('100644', '100755') and path.parent == TARGET,
                'unsafe indexed telemetry member')
        indexed[path.name] = (mode, blob)
    require(not indexed if after else indexed.keys() == NAMES, 'unexpected index membership')
    rows = []
    for name in sorted(NAMES):
        expected = git('cat-file', 'blob', indexed[name][1]) if not after else None
        row = copied(TARGET / name, ORIGINAL / name, expected)
        if not after:
            require(int(indexed[name][0], 8) & 0o777 == row['mode'], 'indexed mode differs')
        rows.append(row)
    sources = source_inputs(TARGET, PREIMAGE)
    report = json.loads(read(TARGET / 'result.json')[0])
    return dict(result='PASS', files=len(rows), bytes=sum(row['bytes'] for row in rows),
                index_files=len(indexed), copied_files=rows, source_preimage=PREIMAGE, source_inputs=sources,
                historical_report=dict(head=report['head'], ahead=report['ahead'],
                    reported_bytes=report['estimated_non_thin_pack_bytes']),
                limits='Exact local copies and authored Git inputs; no historical raw, native-origin or physical replay claim.')


def monitor():
    spec = importlib.util.spec_from_file_location('telemetry_monitor', ROOT / PRODUCER)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def controls(m):
    root = m.managed_run().relative_to(ROOT) / 'telemetry-copy-control'
    (ROOT / root).mkdir()
    body = read(TARGET / 'revisions.txt')[0]
    (ROOT / root / 'source').write_bytes(body)
    (ROOT / root / 'copy').write_bytes(body)
    copied(root / 'copy', root / 'source', body)
    (ROOT / root / 'copy').write_bytes(b'changed:' + body)
    try:
        copied(root / 'copy', root / 'source', body)
    except ValueError as error:
        require(str(error) == 'copy bytes/mode differ', 'wrong changed-copy rejection')
    else:
        raise ValueError('changed copy accepted')
    return dict(result='PASS', positive_copy=True, changed_copy_refused=True)


def regenerate(m):
    run = m.managed_run()
    root = run / 'telemetry-regeneration'
    root.mkdir()
    m.LEGACY_ROOT = (root / 'capture').relative_to(ROOT)
    m.LATEST_ROOT = (root / 'latest').relative_to(ROOT)
    before = sys.argv
    try:
        sys.argv = [str(PRODUCER), '--retain-pack']
        console = io.StringIO()
        with redirect_stdout(console):
            m.main()
        report = json.loads(console.getvalue())
    finally:
        sys.argv = before
    output = Path(report['evidence'])
    require(set(os.listdir(ROOT / output)) == NAMES | {'outgoing-estimate.pack'},
            'current regenerated sidecar population differs')
    sources = source_inputs(output, report['head'])
    digest = hashlib.sha256()
    pack = ROOT / report['raw_pack_path']
    with pack.open('rb') as stream:
        while chunk := stream.read(1024 * 1024):
            digest.update(chunk)
    require(digest.hexdigest() == report['pack_sha256']
            and pack.stat().st_size == report['estimated_non_thin_pack_bytes'], 'regenerated raw bytes differ')
    return dict(result='PASS', current_head=report['head'], sidecars=len(NAMES),
                authored_sources=len(sources), pack_bytes=pack.stat().st_size,
                managed_output=output.as_posix(), raw_lifetime='leased run only',
                limits='Fresh current Git scope, not exact historical sidecar or raw replay.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode', choices=('inspect', 'controls', 'regenerate', 'paths'))
    parser.add_argument('--after-untrack', action='store_true')
    args = parser.parse_args()
    os.chdir(ROOT)
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed wrapper')
    m = monitor()
    m.managed_run()
    require(not args.after_untrack or args.mode == 'inspect', 'after-untrack applies only to inspect')
    if args.mode == 'paths':
        inspect(False)
        sys.stdout.buffer.write(b''.join((TARGET / name).as_posix().encode() + b'\0' for name in sorted(NAMES)))
        return
    result = inspect(args.after_untrack) if args.mode == 'inspect' else controls(m) if args.mode == 'controls' else regenerate(m)
    print(json.dumps(result, indent=2, sort_keys=True))


if __name__ == '__main__':
    main()
