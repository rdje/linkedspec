"""One-shot primary Rust target cleanup; use the project-data Python wrapper.

Prepare only quarantines; build separately runs an existing offline smoke test.
Dispose requires that success and rechecks both namespaces before public Cargo
clean. State/logs are ignored local output; this is not a cold bootstrap proof.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import stat
import subprocess

ROOT = Path(__file__).resolve().parents[3]
DATA = Path('.linkedspec-data/rust-target-cleanup45-2026-11-18')
TARGET = Path('rust/target')
OLD = DATA / 'old-target'
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.45.2.1'
SOURCE = hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
CARGO = ['bash', 'tools/run_cargo_local.sh']
COMMON = ['--manifest-path', 'rust/Cargo.toml', '--locked', '--offline']


def require(ok, message):
    if not ok:
        raise ValueError(message)


def context(head):
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use the project-data wrapper')
    require(not any(value for key, value in os.environ.items() if key.startswith('GIT_')
                    and key in ('GIT_DIR', 'GIT_COMMON_DIR', 'GIT_WORK_TREE', 'GIT_INDEX_FILE',
                                'GIT_OBJECT_DIRECTORY', 'GIT_ALTERNATE_OBJECT_DIRECTORIES', 'GIT_NAMESPACE')),
            'Git namespace override')
    require(subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT).decode().strip() == head, 'HEAD moved')
    require(Path(subprocess.check_output(['git', 'rev-parse', '--show-toplevel'], cwd=ROOT).decode().strip()) == ROOT,
            'wrong repository')
    require((ROOT / '.git').is_dir() and not (ROOT / '.git').is_symlink(), 'primary checkout only')
    require(not subprocess.check_output(['git', 'ls-files', '--', TARGET.as_posix()], cwd=ROOT), 'tracked target input')
    require(hashlib.sha256(Path(__file__).read_bytes()).hexdigest() == SOURCE, 'cleanup source changed')
    # The product/test source must still be the activated Git source. Continuity
    # edits for this owning leaf are intentionally allowed.
    changed = subprocess.check_output(['git', 'diff', 'HEAD', '--name-only', '--',
                                      'rust', 'tests/fixtures', 'tools/run_cargo_local.sh',
                                      'tools/project_data_env.sh', 'tools/project_data_run.sh'], cwd=ROOT)
    require(not changed, 'build input changed since activation')


def directory(path):
    cursor = ROOT
    for component in path.parts:
        require(component not in ('..', '.') and not path.is_absolute(), 'unsafe relative directory')
        cursor /= component
        row = cursor.lstat()
        require(stat.S_ISDIR(row.st_mode) and row.st_dev == ROOT.stat().st_dev
                and row.st_uid == os.getuid(), 'unsafe directory boundary')
        require(not os.path.lexists(cursor / '.git'), 'nested Git repository')
    return cursor


def census(path):
    root = directory(path)
    device = root.stat().st_dev
    rows, inodes, directories = hashlib.sha256(), {}, 0
    for current, children, files in os.walk(root, followlinks=False):
        children.sort()
        files.sort()
        for name in children + files:
            item = Path(current) / name
            row = item.lstat()
            require(name != '.git' and row.st_dev == device and row.st_uid == os.getuid()
                    and (stat.S_ISDIR(row.st_mode) or stat.S_ISREG(row.st_mode)),
                    'unexpected target link/type/device/owner/repository marker: ' + item.relative_to(ROOT).as_posix())
            relative = item.relative_to(root).as_posix()
            values = [relative, row.st_dev, row.st_ino, row.st_mode, row.st_uid,
                      row.st_nlink, row.st_size, row.st_mtime_ns, row.st_ctime_ns, row.st_blocks]
            rows.update(json.dumps(values, separators=(',', ':')).encode() + b'\n')
            if stat.S_ISDIR(row.st_mode):
                directories += 1
            else:
                key = (row.st_dev, row.st_ino)
                value = inodes.setdefault(key, dict(names=0, links=row.st_nlink, size=row.st_size,
                                                   blocks=row.st_blocks * 512))
                require((value['links'], value['size'], value['blocks']) ==
                        (row.st_nlink, row.st_size, row.st_blocks * 512), 'inode changed during census')
                value['names'] += 1
    require(all(value['names'] <= value['links'] for value in inodes.values()), 'link census changed')
    return dict(root=[root.stat().st_dev, root.stat().st_ino], fingerprint=rows.hexdigest(),
                names=sum(value['names'] for value in inodes.values()), directories=directories,
                unique_files=len(inodes), logical_unique=sum(value['size'] for value in inodes.values()),
                allocated_file_bytes=sum(value['blocks'] for value in inodes.values()),
                outside_link_inodes=sum(value['links'] > value['names'] for value in inodes.values()),
                exclusive_allocated_file_bytes=sum(value['blocks'] for value in inodes.values()
                                                   if value['links'] == value['names']))


def idle(path):
    directory(path)
    result = subprocess.run(['lsof', '-nP', '+D', path.as_posix()], cwd=ROOT, capture_output=True)
    require(result.returncode == 1 and not result.stdout and not result.stderr,
            'target is busy or host process observation is ambiguous')


def save(value):
    directory(DATA)
    temporary = ROOT / DATA / 'state.new'
    with temporary.open('x') as stream:
        json.dump(value, stream, indent=2, sort_keys=True)
        stream.write('\n')
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temporary, ROOT / DATA / 'state.json')
    descriptor = os.open(ROOT / DATA, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    try:
        os.fsync(descriptor)
    finally:
        os.close(descriptor)


def load(head):
    directory(DATA)
    path = ROOT / DATA / 'state.json'
    require(stat.S_ISREG(path.lstat().st_mode) and path.stat().st_nlink == 1, 'unsafe state file')
    value = json.loads(path.read_bytes())
    require(value['owner'] == OWNER and value['head'] == head and value['source_sha256'] == SOURCE,
            'state/source/activation mismatch')
    return value


def rename(source, target):
    source_root = directory(source)
    target_parent = directory(target.parent)
    require(not os.path.lexists(ROOT / target), 'rename destination exists')
    before = source_root.stat()
    source_fd = os.open(source_root.parent, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    target_fd = os.open(target_parent, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    try:
        now = os.stat(source.name, dir_fd=source_fd, follow_symlinks=False)
        require((now.st_dev, now.st_ino) == (before.st_dev, before.st_ino), 'root changed before rename')
        os.rename(source.name, target.name, src_dir_fd=source_fd, dst_dir_fd=target_fd)
        os.fsync(source_fd)
        os.fsync(target_fd)
    finally:
        os.close(source_fd)
        os.close(target_fd)


def command(name, arguments, env=None):
    if arguments[:3] == CARGO + ['clean']:
        env = dict(os.environ if env is None else env, CARGO_CACHE_RUSTC_INFO='0')
    path = ROOT / DATA / name
    with path.open('xb') as stream:
        result = subprocess.run(arguments, cwd=ROOT, stdout=stream, stderr=subprocess.STDOUT, env=env)
        stream.flush()
        os.fsync(stream.fileno())
    return result.returncode


def prepare(head):
    context(head)
    require(not os.path.lexists(ROOT / DATA), 'existing cleanup state; inspect before resuming')
    parent = directory(DATA.parent)
    (parent / DATA.name).mkdir(mode=0o700)
    original = census(TARGET)
    idle(TARGET)
    require(census(TARGET) == original, 'target changed during liveness check')
    require(command('dry-run.log', CARGO + ['clean', *COMMON, '--target-dir', TARGET.as_posix(), '--dry-run']) == 0,
            'public Cargo preview failed')
    require(census(TARGET) == original, 'preview changed target')
    value = dict(owner=OWNER, head=head, source_sha256=SOURCE, phase='quarantine-intent', original=original)
    save(value)
    idle(TARGET)
    require(census(TARGET) == original, 'target changed before quarantine')
    context(head)
    rename(TARGET, OLD)
    require(census(OLD) == original, 'quarantined descendants changed')
    value['phase'] = 'quarantined'
    save(value)
    print(json.dumps(value, sort_keys=True), flush=True)


def build(head):
    context(head)
    value = load(head)
    require(value['phase'] == 'quarantined', 'target not quarantined')
    require([directory(OLD).stat().st_dev, directory(OLD).stat().st_ino] == value['original']['root'],
            'old target root changed')
    replacement = census(TARGET)
    require(replacement['names'] == 0 and replacement['directories'] == 0
            and replacement['root'] != value['original']['root'], 'replacement target is not empty/new')
    value['phase'] = 'building'
    save(value)
    environment = os.environ.copy()
    environment.update(CARGO_BUILD_JOBS='1', RUST_TEST_THREADS='1')
    arguments = CARGO + ['test', *COMMON, '--target-dir', TARGET.as_posix(),
                         '-p', 'linkedspec-runtime', '--test', 'rule_call_result_selection']
    code = command('fresh-tests.log', arguments, environment)
    value['build_exit'] = code
    if code != 0:
        idle(OLD)
        if os.path.lexists(ROOT / TARGET):
            idle(TARGET)
            census(TARGET)
            rename(TARGET, DATA / 'failed-new-target')
        rename(OLD, TARGET)
        value['phase'] = 'restored-after-build-failure'
        save(value)
        raise ValueError('fresh build failed; original target restored, failed output retained locally')
    require(b'test result: ok. 6 passed; 0 failed;' in (ROOT / DATA / 'fresh-tests.log').read_bytes(),
            'six-test completion missing; old target retained')
    require(census(OLD) == value['original'], 'old target changed during build; retain for review')
    value.update(phase='fresh-build-passed', replacement=census(TARGET))
    save(value)
    print(json.dumps(value, sort_keys=True), flush=True)


def dispose(head):
    context(head)
    value = load(head)
    require(value['phase'] == 'fresh-build-passed' and value['build_exit'] == 0, 'fresh build not admitted')
    require(census(OLD) == value['original'], 'old target identity changed')
    require(census(TARGET) == value['replacement'], 'replacement target changed')
    idle(OLD)
    require(census(OLD) == value['original'], 'old target changed before disposal')
    context(head)
    value['phase'] = 'clean-intent'
    save(value)
    code = command('clean.log', CARGO + ['clean', *COMMON, '--target-dir', OLD.as_posix()])
    value['clean_exit'] = code
    require(code == 0 and not os.path.lexists(ROOT / OLD), 'Cargo cleanup incomplete; preserve state for review')
    require(census(TARGET) == value['replacement'], 'replacement target changed during cleanup')
    value['phase'] = 'done'
    save(value)
    print(json.dumps(dict(phase='done', old_target_absent=True, original=value['original'],
                          replacement=value['replacement'], limits='Namespace/metadata outcome; not physical/APFS net free space.'), sort_keys=True))


def control(head):
    context(head)
    fixture = Path(os.environ['LINKEDSPEC_RUN_DIR']).relative_to(ROOT) / 'rust-target-control'
    directory(fixture.parent)
    (ROOT / fixture).mkdir()
    def preview_count(cache=False):
        environment = os.environ.copy()
        if cache:
            environment.pop('CARGO_CACHE_RUSTC_INFO', None)
        else:
            environment['CARGO_CACHE_RUSTC_INFO'] = '0'
        result = subprocess.run(CARGO + ['clean', *COMMON, '--target-dir', fixture.as_posix(), '--dry-run'],
                                cwd=ROOT, capture_output=True, env=environment)
        text = result.stdout + result.stderr
        require(result.returncode == 0, 'control Cargo preview failed: ' + repr(text))
        import re
        match = re.search(rb'Summary (\d+) files?,', text)
        if match is None and b'Summary 1 directory\n' in text:
            return 0
        require(match is not None, 'unrecognized Cargo summary: ' + repr(text))
        return int(match[1])
    require(preview_count(cache=True) == 1, 'default compiler-cache control count')
    cached = ROOT / fixture / '.rustc_info.json'
    require(list((ROOT / fixture).iterdir()) == [cached] and stat.S_ISREG(cached.lstat().st_mode)
            and cached.stat().st_nlink == 1 and isinstance(json.loads(cached.read_bytes()), dict),
            'default preview did not create the expected compiler-information cache')
    cache_bytes = cached.stat().st_size
    cached.unlink()
    empty_count = preview_count()
    require(census(fixture)['names'] == 0, 'cache-disabled preview created an input')
    first, second = ROOT / fixture / 'one.bin', ROOT / fixture / 'two.bin'
    payload = b'generated hardlink accounting control\n' * 64
    first.write_bytes(payload)
    before = census(fixture)
    one_count = preview_count()
    require(census(fixture) == before, 'preview mutated its one-file fixture')
    os.link(first, second)
    after = census(fixture)
    require(before['names'] == 1 and after['names'] == 2 and after['unique_files'] == 1
            and before['logical_unique'] == after['logical_unique'] == len(payload)
            and before['allocated_file_bytes'] == after['allocated_file_bytes'], 'hardlink accounting control')
    def du(extra):
        return int(subprocess.check_output(['du', '-x', '-s', '-B1', '--apparent-size', *extra,
                                           fixture.as_posix()], cwd=ROOT).split()[0])
    unique, repeated = du([]), du(['--count-links'])
    require(repeated - unique == len(payload), 'independent repeated-link oracle')
    two_count = preview_count()
    require(census(fixture) == after, 'preview mutated its two-name fixture')
    require((empty_count, one_count, two_count) == (0, 1, 2), 'Cargo cache-disabled name population control')
    def denied(label, callback):
        try:
            callback()
        except ValueError:
            return
        raise ValueError('control accepted: ' + label)
    with first.open('rb'):
        denied('held target file', lambda: idle(fixture))
    idle(fixture)
    symbolic = ROOT / fixture / 'symbolic'
    symbolic.symlink_to('one.bin')
    denied('symbolic target child', lambda: census(fixture))
    symbolic.unlink()
    marker = ROOT / fixture / '.git'
    marker.mkdir()
    denied('nested repository marker', lambda: census(fixture))
    marker.rmdir()
    second.unlink()
    require(first.read_bytes() == payload and census(fixture)['names'] == 1, 'alias removal preserved original')
    print(json.dumps(dict(controls='PASS', default_preview_cache_bytes=cache_bytes, cargo_entry_counts=[empty_count, one_count, two_count], unique_files=1,
                          naive_unique_byte_claim='RED', apparent_repeat_excess=repeated - unique,
                          held_file='RED/closed GREEN', symbolic='RED', repository_marker='RED',
                          original_after_alias_unlink='exact'), sort_keys=True))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group(required=True)
    modes.add_argument('--prepare', action='store_true')
    modes.add_argument('--dispose', action='store_true')
    modes.add_argument('--build', action='store_true')
    modes.add_argument('--control', action='store_true')
    parser.add_argument('--expected-head', required=True)
    args = parser.parse_args()
    os.chdir(ROOT)
    (control if args.control else prepare if args.prepare else build if args.build else dispose)(args.expected_head)


if __name__ == '__main__':
    main()
