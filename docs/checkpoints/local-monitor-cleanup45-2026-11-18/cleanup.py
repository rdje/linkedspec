"""Retire the dated older diagnostic PACK cohort; never archive its payloads.

Run through tools/run_python_project_data.sh. Plans and the crash-recovery
journal are ignored local output. Current estimates and the native proof PACK
are outside this one-shot selection. This does not establish native Git or
physical/APFS reclamation provenance.
"""
import argparse
from contextlib import contextmanager
from datetime import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import stat
import struct
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parents[3]
NAMESPACE = Path('.linkedspec-data/push-monitor')
DATA = Path('.linkedspec-data/local-monitor-cleanup45-2026-11-18')
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.45.2.0'
CUTOFF = '20261118T092858.330138Z'
EXPECTED_COUNT = 52
EXPECTED_BYTES = 55471996809
IDENTITY = ('dev', 'ino', 'mode', 'uid', 'nlink', 'size', 'mtime_ns', 'ctime_ns')
PRODUCER_SHA256 = hashlib.sha256(Path(__file__).read_bytes()).hexdigest()


class Refusal(ValueError):
    pass


def require(condition, message):
    if not condition:
        raise Refusal(message)


def git(*args):
    return subprocess.check_output(['git', '-C', str(ROOT), *args]).decode().strip()


def context(expected=None):
    overrides = ('GIT_DIR', 'GIT_COMMON_DIR', 'GIT_WORK_TREE', 'GIT_INDEX_FILE',
                 'GIT_OBJECT_DIRECTORY', 'GIT_ALTERNATE_OBJECT_DIRECTORIES', 'GIT_NAMESPACE')
    require(not any(os.environ.get(key) for key in overrides), 'Git namespace override')
    require(Path(git('rev-parse', '--show-toplevel')).resolve() == ROOT, 'wrong project checkout')
    require((ROOT / '.git').is_dir() and not (ROOT / '.git').is_symlink(), 'use the primary checkout')
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use the project-data wrapper')
    source_hash()
    if expected:
        require(git('rev-parse', 'HEAD') == expected, 'HEAD moved; review cleanup ownership')


def identity(row):
    return {key: getattr(row, 'st_' + key) for key in IDENTITY}


@contextmanager
def parent(path):
    """Open each repository-derived directory without following symbolic links."""
    require(not path.is_absolute() and '..' not in path.parts
            and path.parts[0] == '.linkedspec-data', 'unsafe local output path')
    descriptor = os.open(ROOT, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    device = os.fstat(descriptor).st_dev
    try:
        for name in path.parent.parts:
            child = os.open(name, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW, dir_fd=descriptor)
            os.close(descriptor)
            descriptor = child
            require(os.fstat(descriptor).st_dev == device, 'different filesystem')
            try:
                os.stat('.git', dir_fd=descriptor, follow_symlinks=False)
            except FileNotFoundError:
                pass
            else:
                raise Refusal('nested Git repository marker')
        yield descriptor
    finally:
        os.close(descriptor)


def regular(descriptor, name):
    row = os.stat(name, dir_fd=descriptor, follow_symlinks=False)
    require(stat.S_ISREG(row.st_mode) and row.st_dev == ROOT.stat().st_dev
            and row.st_uid == os.getuid(), 'not a regular owned same-volume file')
    return row


def read_file(descriptor, name):
    before = regular(descriptor, name)
    fd = os.open(name, os.O_RDONLY | os.O_NOFOLLOW, dir_fd=descriptor)
    with os.fdopen(fd, 'rb') as stream:
        require(identity(os.fstat(stream.fileno())) == identity(before), 'input changed before read')
        raw = stream.read()
        require(identity(os.fstat(stream.fileno())) == identity(before), 'input changed while reading')
    require(identity(regular(descriptor, name)) == identity(before), 'input name changed')
    return raw


def validate_pack(path, namespace=NAMESPACE):
    require(path.parent.parent == namespace and path.name == 'outgoing-estimate.pack', 'wrong PACK namespace')
    with parent(path) as directory:
        before = regular(directory, path.name)
        require(before.st_nlink == 1, 'PACK has additional hard links')
        receipt_raw = read_file(directory, 'result.json')
        command_raw = read_file(directory, 'pack-command.json')
        receipt, command = json.loads(receipt_raw), json.loads(command_raw)
        require(command['cwd'] == '.' and command['argv'][:2] == ['git', 'pack-objects']
                and '--stdout' in command['argv'] and '--revs' in command['argv'], 'not the known Git producer')
        require(receipt['evidence'] == path.parent.as_posix(), 'receipt belongs to another output')
        require(type(receipt['estimated_non_thin_pack_bytes']) is int
                and receipt['estimated_non_thin_pack_bytes'] == before.st_size, 'receipt size mismatch')
        require(re.fullmatch(r'[0-9a-f]{64}', receipt['pack_sha256']), 'invalid receipt hash')
        require(read_file(directory, 'pack-exit.txt').strip() == b'0', 'producer did not succeed')
        fd = os.open(path.name, os.O_RDONLY | os.O_NOFOLLOW, dir_fd=directory)
        with os.fdopen(fd, 'rb') as stream:
            require(identity(os.fstat(stream.fileno())) == identity(before), 'PACK changed before hashing')
            header = stream.read(12)
            require(len(header) == 12 and header[:4] == b'PACK'
                    and struct.unpack('>I', header[4:8])[0] in (2, 3), 'invalid PACK header')
            digest = hashlib.sha256(header)
            while chunk := stream.read(1024 * 1024):
                digest.update(chunk)
            require(identity(os.fstat(stream.fileno())) == identity(before), 'PACK changed during hashing')
        require(identity(regular(directory, path.name)) == identity(before), 'PACK name changed')
        require(digest.hexdigest() == receipt['pack_sha256'], 'PACK hash mismatch')
        return dict(path=path.as_posix(), identity=identity(before), bytes=before.st_size,
                    allocated_bytes=before.st_blocks * 512, sha256=digest.hexdigest(),
                    receipt_sha256=hashlib.sha256(receipt_raw).hexdigest(),
                    command_sha256=hashlib.sha256(command_raw).hexdigest())


def idle(path):
    result = subprocess.run(['lsof', '-nP', '--', path.as_posix()], cwd=ROOT, capture_output=True)
    require(not result.stderr, 'lsof could not provide an unambiguous observation')
    if result.returncode == 0:
        return False
    require(result.returncode == 1 and not result.stdout, 'lsof failed')
    return True


def older(name):
    require(re.fullmatch(r'\d{8}T\d{6}(?:\.\d{6})?Z', name), 'unexpected estimate directory')
    def stamp(value):
        return datetime.strptime(value, '%Y%m%dT%H%M%S.%fZ' if '.' in value else '%Y%m%dT%H%M%SZ')
    return stamp(name) < stamp(CUTOFF)


def source_hash():
    require(hashlib.sha256(Path(__file__).read_bytes()).hexdigest() == PRODUCER_SHA256,
            'producer changed during execution')
    return PRODUCER_SHA256


def write_json(path, data):
    with parent(path) as directory:
        descriptor = os.open(path.name, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW,
                             0o600, dir_fd=directory)
        with os.fdopen(descriptor, 'w') as stream:
            json.dump(data, stream, indent=2, sort_keys=True)
            stream.write('\n')
            stream.flush()
            os.fsync(stream.fileno())


def plan(expected):
    context(expected)
    require(not os.path.lexists(ROOT / DATA), 'cleanup data already exists; inspect or resume it')
    # The cutoff/count/byte total are the authored dated scope, not a generated
    # Git input. Every actual stream is checked against its local producer receipt.
    paths = sorted(path.relative_to(ROOT) for path in (ROOT / NAMESPACE).glob('*/outgoing-estimate.pack')
                   if older(path.parent.name))
    require(len(paths) == EXPECTED_COUNT, 'dated cohort membership changed')
    rows = []
    for number, path in enumerate(paths, 1):
        rows.append(validate_pack(path))
        print(f'verified {number}/{len(paths)} {path}', flush=True)
    require(sum(row['bytes'] for row in rows) == EXPECTED_BYTES, 'dated cohort byte total changed')
    kept = []
    for path in sorted((ROOT / NAMESPACE).glob('*/*.pack')):
        relative = path.relative_to(ROOT)
        if relative not in paths:
            with parent(relative) as directory:
                kept.append(dict(path=relative.as_posix(), identity=identity(regular(directory, relative.name))))
    context(expected)
    with parent(DATA) as directory:
        os.mkdir(DATA.name, mode=0o700, dir_fd=directory)
    write_json(DATA / 'plan.json', dict(version=1, owner=OWNER, head=expected,
               producer_sha256=source_hash(), cutoff=CUTOFF, selected=rows, retained=kept))
    print(json.dumps(dict(planned=len(rows), bytes=sum(row['bytes'] for row in rows), retained=len(kept))))


def load_plan():
    with parent(DATA / 'plan.json') as directory:
        value = json.loads(read_file(directory, 'plan.json'))
    require(value['version'] == 1 and value['owner'] == OWNER and value['cutoff'] == CUTOFF
            and value['producer_sha256'] == source_hash(), 'cleanup plan/source mismatch')
    rows = value['selected']
    require(len(rows) == EXPECTED_COUNT and len({row['path'] for row in rows}) == len(rows)
            and sum(row['bytes'] for row in rows) == EXPECTED_BYTES, 'cleanup scope mismatch')
    for row in rows:
        path = Path(row['path'])
        require(path.parent.parent == NAMESPACE and path.name == 'outgoing-estimate.pack'
                and older(path.parent.name) and row['bytes'] == row['identity']['size'], 'unsafe plan member')
    return value


def events():
    path = ROOT / DATA / 'journal.jsonl'
    if not os.path.lexists(path):
        return []
    with parent(DATA / 'journal.jsonl') as directory:
        rows = [json.loads(line) for line in read_file(directory, 'journal.jsonl').splitlines()]
    known = {row['path']: row['sha256'] for row in load_plan()['selected']}
    for row in rows:
        require(set(row) == {'action', 'path', 'sha256'} and row['path'] in known
                and row['sha256'] == known[row['path']]
                and row['action'] in ('intent', 'removed', 'absent-after-intent', 'retained-busy'),
                'invalid retirement journal record')
    return rows


def event(action, row):
    with parent(DATA / 'journal.jsonl') as directory:
        descriptor = os.open('journal.jsonl', os.O_WRONLY | os.O_CREAT | os.O_APPEND
                             | os.O_NOFOLLOW | os.O_NONBLOCK,
                             0o600, dir_fd=directory)
        with os.fdopen(descriptor, 'a') as stream:
            row_stat = os.fstat(stream.fileno())
            require(stat.S_ISREG(row_stat.st_mode) and row_stat.st_uid == os.getuid()
                    and row_stat.st_dev == ROOT.stat().st_dev and row_stat.st_nlink == 1,
                    'journal is not an owned regular single-link output')
            stream.write(json.dumps(dict(action=action, path=row['path'], sha256=row['sha256']), sort_keys=True) + '\n')
            stream.flush()
            os.fsync(stream.fileno())


def unlink_same_file(path, expected):
    with parent(path) as directory:
        require(identity(regular(directory, path.name)) == expected, 'PACK changed before unlink')
        os.unlink(path.name, dir_fd=directory)
        os.fsync(directory)


def apply(expected):
    context(expected)
    value = load_plan()
    require(value['head'] == expected, 'plan activation differs')
    history = events()
    for row in value['selected']:
        path = Path(row['path'])
        previous = [entry['action'] for entry in history if entry['path'] == row['path']]
        if not os.path.lexists(ROOT / path):
            require('intent' in previous, 'unexplained missing source')
            if 'removed' not in previous and 'absent-after-intent' not in previous:
                event('absent-after-intent', row)
            continue
        with parent(path) as directory:
            require(identity(regular(directory, path.name)) == row['identity'], 'PACK identity changed since hashing')
            require(hashlib.sha256(read_file(directory, 'result.json')).hexdigest() == row['receipt_sha256']
                    and hashlib.sha256(read_file(directory, 'pack-command.json')).hexdigest() == row['command_sha256'],
                    'producer receipt changed')
        if not idle(path):
            event('retained-busy', row)
            continue
        context(expected)
        event('intent', row)
        unlink_same_file(path, row['identity'])
        event('removed', row)
        print('removed ' + path.as_posix(), flush=True)
    review()


def review():
    value = load_plan()
    history = events()
    removed, retained = [], []
    for row in value['selected']:
        actions = [entry['action'] for entry in history if entry['path'] == row['path']]
        if os.path.lexists(ROOT / row['path']):
            require('retained-busy' in actions, 'selected source still present without disposition')
            retained.append(row['path'])
        else:
            require('intent' in actions and any(action in actions for action in ('removed', 'absent-after-intent')),
                    'selected absence lacks a retirement record')
            removed.append(row)
    for row in value['retained']:
        path = Path(row['path'])
        with parent(path) as directory:
            require(identity(regular(directory, path.name)) == row['identity'], 'retained PACK identity changed')
    result = dict(owner=OWNER, removed=len(removed), logical_bytes=sum(row['bytes'] for row in removed),
                  allocated_metadata_bytes=sum(row['allocated_bytes'] for row in removed), retained_busy=retained,
                  retained_other_packs=len(value['retained']),
                  limits='Dated namespace/metadata outcome, not physical/APFS free-space causality. Older raw replay is not retained.')
    print(json.dumps(result, sort_keys=True))
    return result


def self_test():
    context()
    run = Path(os.environ['LINKEDSPEC_RUN_DIR'])
    require(run.is_relative_to(ROOT) and run.stat().st_dev == ROOT.stat().st_dev, 'invalid managed scratch')
    with tempfile.TemporaryDirectory(prefix='monitor-cleanup-', dir=run) as temporary:
        namespace = Path(temporary).relative_to(ROOT)
        case = ROOT / namespace / '20000101T000000Z'
        case.mkdir()
        path = (case / 'outgoing-estimate.pack').relative_to(ROOT)
        body = subprocess.check_output(['git', 'pack-objects', '--revs', '--stdout'], cwd=ROOT,
                                       input=(git('rev-parse', 'HEAD') + '\n^HEAD\n').encode())
        receipt = dict(estimated_non_thin_pack_bytes=len(body), pack_sha256=hashlib.sha256(body).hexdigest(),
                       evidence=path.parent.as_posix())
        (ROOT / path).write_bytes(body)
        (case / 'pack-command.json').write_text(json.dumps(dict(cwd='.', argv=['git', 'pack-objects', '--revs', '--stdout'])))
        (case / 'pack-exit.txt').write_text('0\n')
        def reset():
            (case / 'result.json').write_text(json.dumps(receipt))
        def denied(label, callback):
            try:
                callback()
            except (Refusal, OSError):
                return
            raise Refusal('control accepted: ' + label)
        reset()
        validate_pack(path, namespace)
        require(idle(path), 'closed control file appears open')
        receipt['pack_sha256'] = '0' * 64
        reset()
        denied('wrong hash', lambda: validate_pack(path, namespace))
        receipt['pack_sha256'] = hashlib.sha256(body).hexdigest()
        reset()
        invalid = b'NOPE' + body[4:]
        (ROOT / path).write_bytes(invalid)
        receipt['pack_sha256'] = hashlib.sha256(invalid).hexdigest()
        reset()
        denied('matching receipt but invalid header', lambda: validate_pack(path, namespace))
        (ROOT / path).write_bytes(body)
        receipt['pack_sha256'] = hashlib.sha256(body).hexdigest()
        reset()
        alias = case / 'alias.pack'
        os.link(ROOT / path, alias)
        denied('additional hard link', lambda: validate_pack(path, namespace))
        alias.unlink()
        (case / '.git').mkdir()
        denied('nested repository', lambda: validate_pack(path, namespace))
        (case / '.git').rmdir()
        (ROOT / path).rename(alias)
        (ROOT / path).symlink_to('alias.pack')
        denied('symbolic input', lambda: validate_pack(path, namespace))
        (ROOT / path).unlink()
        alias.rename(ROOT / path)
        with (ROOT / path).open('rb'):
            require(not idle(path), 'real held-file control was missed')
        require(idle(path), 'closed held-file control remains busy')
        checked = validate_pack(path, namespace)
        replacement = case / 'replacement.pack'
        replacement.write_bytes(body)
        os.replace(replacement, ROOT / path)
        denied('replaced inode', lambda: unlink_same_file(path, checked['identity']))
        require((ROOT / path).read_bytes() == body, 'replacement was damaged')
        checked = validate_pack(path, namespace)
        unlink_same_file(path, checked['identity'])
        require(not os.path.lexists(ROOT / path), 'verified fixture unlink failed')
    print('monitor-cleanup controls PASS: real PACK, wrong hash/header, hard link, nested Git, symlink, held/closed file, replacement refusal and actual descriptor unlink')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group(required=True)
    for name in ('plan', 'apply', 'review', 'self-test'):
        modes.add_argument('--' + name, action='store_true')
    parser.add_argument('--expected-head')
    args = parser.parse_args()
    os.chdir(ROOT)
    if args.self_test:
        self_test()
    elif args.review:
        context()
        review()
    else:
        require(args.expected_head is not None, 'explicit --expected-head is required')
        (plan if args.plan else apply)(args.expected_head)


if __name__ == '__main__':
    main()
