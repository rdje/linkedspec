"""Review or remove the exact ignored recovery copies and abandoned runs."""

import argparse
import base64
from collections import Counter
import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import runpy
import shutil
import stat
import subprocess
import sys
import zipfile


ROOT = Path(__file__).resolve().parents[3]
DEVICE = ROOT.stat().st_dev
DATA = Path('.linkedspec-data')
RECOVERY = DATA / 'scratch/objective-artifact-recovery'
CHECKPOINT = Path('docs/checkpoints')
AGGREGATE = CHECKPOINT / 'type-aggregate-codeblocks/admission/portable/manifest.json'
SIGNED = CHECKPOINT / 'signed-array-contract-admission/storage-parts'
OBJECTIVES = Path('tests/language-readiness/artifacts/objective-audit-inputs')
GUARD = runpy.run_path(str(CHECKPOINT / 'rust-target-cleanup45-2026-11-18/cleanup.py'))
require = GUARD['require']


def sha(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def regular(path):
    GUARD['directory'](path.parent)
    info = path.lstat()
    require(stat.S_ISREG(info.st_mode) and info.st_dev == DEVICE and
            info.st_uid == os.getuid() and info.st_nlink == 1, f'unsafe file: {path}')
    return info


def tracked(path):
    subprocess.run(['git', 'ls-files', '--error-unmatch', '--', path],
                   check=True, stdout=subprocess.DEVNULL)
    regular(path)
    return path


def ignored(path):
    require(not subprocess.check_output(['git', 'ls-files', '-z', '--', path]),
            f'tracked cleanup path: {path}')
    subprocess.run(['git', 'check-ignore', '-q', '--', path], check=True)


def idle_file(path):
    result = subprocess.run(['lsof', '-nP', '--', path], capture_output=True)
    require(result.returncode == 1 and not result.stdout and not result.stderr,
            f'file is busy or liveness is ambiguous: {path}')


def aliases():
    layouts = json.loads(tracked(AGGREGATE).read_text())['objects']
    for kind in ('before', 'documentation'):
        index = tracked(SIGNED / kind / 'index.json')
        layouts.append(json.loads(index.read_text()))
    require(len(layouts) == 5, 'unexpected alias population')
    for item in layouts:
        path = Path(item.get('path', item.get('logical_path')))
        if not path.exists():
            continue
        ignored(path)
        info = regular(path)
        require((sha(path), info.st_size, stat.S_IMODE(info.st_mode)) ==
                (item['sha256'], item['size'], item['mode']), f'alias differs: {path}')
        whole = hashlib.sha256()
        total = 0
        for part in item['parts']:
            original = tracked(Path(part['path']))
            if 'payload_sha256' in part:
                packed = original.read_bytes()
                require(hashlib.sha256(packed).hexdigest() == part['file_sha256'] and
                        part['offset'] == total, f'part layout differs: {original}')
                payload = base64.b64decode(json.loads(gzip.decompress(packed))['payload_base64'],
                                           validate=True)
                expected = part['payload_sha256']
            else:
                payload = original.read_bytes()
                expected = part['sha256']
            require(len(payload) == part['size'] and hashlib.sha256(payload).hexdigest() == expected,
                    f'part differs: {original}')
            total += len(payload)
            whole.update(payload)
        require(total == info.st_size and whole.hexdigest() == item['sha256'],
                f'reassembled alias differs: {path}')
        idle_file(path)
        yield path, info


def live(pid):
    try:
        os.kill(pid, 0)
    except ProcessLookupError:
        return False
    except PermissionError:
        return True
    return True


def history_test_link(root, item):
    parts = item.relative_to(root).parts
    target = os.readlink(item)
    if not re.fullmatch(r'repaired-[A-Za-z0-9_]+', parts[0]):
        return False
    if parts[1:] == ('report-escape',):
        return target == os.path.relpath(ROOT.parent, ROOT / item.parent)
    return (len(parts) == 6 and parts[1] in {
                f'{surface}-{kind}-symbolic'
                for surface in ('engineering_notes', 'change_history')
                for kind in ('orphan', 'pending')
            } and parts[2:4] == ('docs', 'history') and
            target == str(ROOT / root / parts[0] / parts[1] / 'fixture-target.md'))


def directories(root, allowed_links=(), allow_history_links=False):
    GUARD['directory'](root)
    for directory, children, files in os.walk(root, followlinks=False):
        for name in children + files:
            item = Path(directory) / name
            info = item.lstat()
            require(info.st_dev == DEVICE and info.st_uid == os.getuid() and
                    name != '.git', f'foreign boundary: {item}')
            if stat.S_ISLNK(info.st_mode):
                require((item.relative_to(root) in allowed_links and
                         os.readlink(item) == 'symlink-target') or
                        (allow_history_links and history_test_link(root, item)),
                        f'unexpected link: {item}')
            elif not stat.S_ISDIR(info.st_mode):
                yield item, regular(item)


def complete_replays():
    manifest = json.loads(tracked(OBJECTIVES.with_suffix('.json')).read_text())
    archive = tracked(OBJECTIVES.with_suffix('.zip'))
    expected = {}
    with zipfile.ZipFile(archive) as source:
        for entry in manifest['entries']:
            with source.open(entry['member']) as stream:
                digest = hashlib.file_digest(stream, 'sha256').hexdigest()
            require(digest == entry['sha256'], 'retained audit archive differs')
            expected[Path('healthy') / entry['path']] = digest
    for directory in sorted(RECOVERY.iterdir()):
        match = re.fullmatch(r'proof-([1-9][0-9]*)', directory.name)
        if match is None or live(int(match[1])):
            continue
        try:
            copies = dict(directories(directory, {Path('symlink-parent'), Path('symlink-root')}))
            observed = {path.relative_to(directory): sha(path) for path in copies}
            if observed != expected:
                continue
            ignored(directory)
            GUARD['idle'](directory)
        except (OSError, ValueError):
            continue
        yield directory, copies


def dead_marker(directory, checkout):
    file = directory / '.linkedspec-run'
    regular(file)
    marker = dict(line.split('=', 1) for line in file.read_text().splitlines())
    if (marker.get('version') != '2' or marker.get('checkout_id') != checkout or
            marker.get('run_name') != directory.name or
            marker.get('run_token') != directory.name.rsplit('.', 1)[-1] or
            marker.get('state') not in ('active', 'failed', 'succeeded') or
            marker.get('failure_policy') not in ('delete', 'retain') or
            (marker.get('state'), marker.get('failure_policy')) == ('failed', 'retain')):
        return False
    wrapper, child, group = (int(marker[key]) for key in
                             ('wrapper_pid', 'child_pid', 'process_group_id'))
    return wrapper > 0 and child > 0 and group == child and not any(map(live, (wrapper, child, -group)))


def abandoned():
    marker = DATA / 'checkout-id'
    regular(marker)
    checkout = marker.read_text().strip()
    require(re.fullmatch(r'checkout-[A-Za-z0-9._-]+', checkout), 'invalid checkout marker')
    runs = DATA / 'scratch/runs' / checkout
    GUARD['directory'](runs)
    for directory in sorted(runs.iterdir()):
        try:
            if not dead_marker(directory, checkout):
                continue
        except (OSError, ValueError, KeyError):
            continue
        try:
            copies = dict(directories(directory, allow_history_links=True))
            ignored(directory)
            GUARD['idle'](directory)
        except (OSError, ValueError) as error:
            print(f'Preserved {directory.name}: {error}', file=sys.stderr)
            continue
        if dead_marker(directory, checkout):
            yield directory, copies


def superseded_logs():
    subprocess.run(['bash', 'tools/verification_receipt.sh', 'check-head'], check=True,
                   stdout=subprocess.DEVNULL)
    for label, ending in {
        'callbacks': b'[cli-conformance] 1/1 case(s) failed',
        'carriers': b'public-aggregate-selector-surface:',
        'phase0': b'Result: FAIL',
        'signed': b'Result: FAIL',
    }.items():
        path = DATA / 'logs' / f'receiver-guard-canonical-{label}.log'
        if not path.exists():
            continue
        ignored(path)
        info = regular(path)
        with path.open('rb') as stream:
            require(stream.readline().startswith(b'[ci] repo root: '), f'unexpected log: {path}')
            stream.seek(max(0, info.st_size - 4096))
            require(ending in stream.read(), f'missing superseded outcome: {path}')
        idle_file(path)
        yield path, info


def remove_file(path, info):
    current = regular(path)
    require((current.st_ino, current.st_size, current.st_ctime_ns) ==
            (info.st_ino, info.st_size, info.st_ctime_ns), f'candidate changed: {path}')
    path.unlink()
    require(not os.path.lexists(path), f'file residue: {path}')


def remove_directory(directory):
    GUARD['directory'](directory)
    before = directory.lstat()
    parent = os.open(directory.parent, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    try:
        current = os.stat(directory.name, dir_fd=parent, follow_symlinks=False)
        require((current.st_dev, current.st_ino, current.st_ctime_ns) ==
                (before.st_dev, before.st_ino, before.st_ctime_ns),
                f'candidate directory changed: {directory}')
        shutil.rmtree(directory.name, dir_fd=parent)
    finally:
        os.close(parent)
    require(not os.path.lexists(directory), f'directory residue: {directory}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    files = {'aliases': aliases, 'superseded-logs': superseded_logs}
    trees = {'replays': complete_replays, 'abandoned': abandoned}
    parser.add_argument('scope', choices=(*files, *trees))
    parser.add_argument('--apply', action='store_true')
    args = parser.parse_args()
    require(Path.cwd().resolve() == ROOT, 'run from the LinkedSpec root')
    require(shutil.rmtree.avoids_symlink_attacks, 'secure directory removal unavailable')
    totals = Counter()
    if args.scope in files:
        for path, info in files[args.scope]():
            if args.apply:
                remove_file(path, info)
            totals.update(files=1, allocated_file_bytes=info.st_blocks * 512)
    else:
        for directory, copies in trees[args.scope]():
            if args.apply:
                remove_directory(directory)
            totals.update(directories=1, files=len(copies),
                          allocated_file_bytes=sum(info.st_blocks * 512 for info in copies.values()))
    print(json.dumps(dict(scope=args.scope, applied=args.apply, **totals), sort_keys=True))


if __name__ == '__main__':
    main()
