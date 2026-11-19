"""Measure committed outgoing Git data; retain one receipt and no raw pack by default."""
import argparse
from contextlib import ExitStack
from datetime import datetime, timezone
import fcntl
import gzip
import hashlib
import io
import json
import os
from pathlib import Path
import re
import shutil
import stat
import struct
import subprocess
import tarfile
import uuid

ROOT = Path(__file__).resolve().parents[3]
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
LEGACY_ROOT = Path('.linkedspec-data/push-monitor')
LATEST_ROOT = Path('.linkedspec-data/push-monitor-v2')
ENVIRONMENT = dict(GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1', LC_ALL='C')
MARKER = b'LinkedSpec outgoing Git monitor, latest receipt schema 2\n'


def require(condition, message):
    if not condition:
        raise ValueError(message)


def directory(relative, create=False):
    """Only owned same-device directories in project data; never cross a link/repo."""
    relative = Path(relative)
    require(not relative.is_absolute() and relative.parts and '..' not in relative.parts
            and relative.parts[0] == '.linkedspec-data', 'output requires project data storage')
    current = ROOT
    for part in relative.parts:
        current /= part
        if create and not os.path.lexists(current):
            current.mkdir(mode=0o700)
        row = current.lstat()
        require(stat.S_ISDIR(row.st_mode) and row.st_uid == os.getuid()
                and row.st_dev == ROOT.stat().st_dev and not os.path.lexists(current / '.git'),
                'output directory symlink/device/owner/repository boundary')
    return current


def managed_run():
    raw = os.environ.get('LINKEDSPEC_RUN_DIR')
    runs = os.environ.get('LINKEDSPEC_RUNS_ROOT')
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1' and raw and runs,
            'use tools/run_python_project_data.sh')
    run = Path(raw)
    directory(run.relative_to(ROOT))
    require(run.is_relative_to(Path(runs)) and run != Path(runs), 'unowned run namespace')
    descriptor = os.open(run / '.linkedspec-run', os.O_RDONLY | os.O_NOFOLLOW)
    with os.fdopen(descriptor, 'rb') as stream:
        row = os.fstat(stream.fileno())
        require(stat.S_ISREG(row.st_mode) and row.st_uid == os.getuid() and row.st_nlink == 1
                and row.st_dev == ROOT.stat().st_dev and row.st_size <= 32768, 'invalid run marker')
        fields = {}
        for line in stream.read().decode().splitlines():
            key, separator, value = line.partition('=')
            require(separator and key not in fields, 'invalid run marker fields')
            fields[key] = value
    require(fields.get('version') == '2' and fields.get('state') in ('starting', 'active')
            and fields.get('run_token') == os.environ.get('LINKEDSPEC_RUN_TOKEN')
            and bool(fields.get('run_token'))
            and fields.get('checkout_id') == os.environ.get('LINKEDSPEC_CHECKOUT_ID')
            and fields.get('wrapper_pid', '').isdigit() and int(fields['wrapper_pid']) > 0,
            'run ownership mismatch')
    os.kill(int(fields['wrapper_pid']), 0)
    return run


class Output:
    """Exclusive file creation through a checked directory handle."""
    def __init__(self, relative):
        self.relative = Path(relative)
        path = directory(self.relative)
        self.descriptor = os.open(path, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
        row = os.fstat(self.descriptor)
        self.identity = row.st_mode, row.st_dev, row.st_ino, row.st_uid
        try:
            self.guard()
        except BaseException:
            os.close(self.descriptor)
            raise

    def guard(self):
        named = directory(self.relative).stat()
        held = os.fstat(self.descriptor)
        require((named.st_mode, named.st_dev, named.st_ino, named.st_uid) == self.identity
                == (held.st_mode, held.st_dev, held.st_ino, held.st_uid), 'output root identity changed')
        try:
            os.stat('.git', dir_fd=self.descriptor, follow_symlinks=False)
        except FileNotFoundError:
            return
        raise ValueError('output root became a repository')

    def open(self, name):
        require(isinstance(name, str) and Path(name).name == name and name not in ('', '.', '..', '.git'),
                'noncanonical output filename')
        self.guard()
        descriptor = os.open(name, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW,
                             0o600, dir_fd=self.descriptor)
        return os.fdopen(descriptor, 'wb')

    def write(self, name, raw):
        with self.open(name) as stream:
            stream.write(raw)
            stream.flush()
            os.fsync(stream.fileno())

    def json(self, name, value):
        self.write(name, (json.dumps(value, indent=2, sort_keys=True) + '\n').encode())

    def read(self, name, limit=None):
        require(isinstance(name, str) and Path(name).name == name and name not in ('', '.', '..', '.git'),
                'noncanonical output filename')
        self.guard()
        descriptor = os.open(name, os.O_RDONLY | os.O_NOFOLLOW, dir_fd=self.descriptor)
        with os.fdopen(descriptor, 'rb') as stream:
            row = os.fstat(stream.fileno())
            require(stat.S_ISREG(row.st_mode) and row.st_uid == os.getuid() and row.st_nlink == 1
                    and row.st_dev == self.identity[1] and stat.S_IMODE(row.st_mode) == 0o600,
                    'unsafe output file identity')
            if limit is not None:
                require(row.st_size <= limit, 'output file exceeds its bound')
            return stream.read()

    def close(self):
        os.close(self.descriptor)


class Latest:
    """One owned metadata slot, atomically published; no raw or growing receipt cohort."""
    def __init__(self, relative=None):
        relative = LATEST_ROOT if relative is None else relative
        directory(relative, create=True)
        self.output = Output(relative)
        try:
            names = os.listdir(self.output.descriptor)
            if '.monitor-schema' not in names:
                require(not names, 'unmarked latest directory is not empty')
                self.output.write('.monitor-schema', MARKER)
            require(self.output.read('.monitor-schema', 1024) == MARKER, 'unknown latest directory marker')
        except BaseException:
            self.output.close()
            raise

    def publish(self, result):
        require(self.recognized(result), 'unrecognized new latest receipt')
        raw = (json.dumps(result, indent=2, sort_keys=True) + '\n').encode()
        require(len(raw) <= 131072, 'latest receipt exceeds its bound')
        output = self.output
        output.guard()
        descriptor = os.open('.publish-lock', os.O_RDWR | os.O_CREAT | os.O_NOFOLLOW,
                             0o600, dir_fd=output.descriptor)
        with os.fdopen(descriptor, 'r+b') as lock:
            row = os.fstat(lock.fileno())
            require(stat.S_ISREG(row.st_mode) and row.st_uid == os.getuid() and row.st_nlink == 1
                    and row.st_dev == output.identity[1] and row.st_size == 0
                    and stat.S_IMODE(row.st_mode) == 0o600, 'unsafe publication lock')
            fcntl.flock(lock.fileno(), fcntl.LOCK_EX)
            try:
                previous = output.read('latest.json', 131072)
            except FileNotFoundError:
                pass
            else:
                previous = json.loads(previous)
                require(self.recognized(previous), 'refuse to overwrite unrecognized latest data')
            temporary_relative = managed_run().relative_to(ROOT) / ('monitor-publish-' + uuid.uuid4().hex)
            (ROOT / temporary_relative).mkdir(mode=0o700)
            temporary = Output(temporary_relative)
            try:
                temporary.write('latest.json', raw)
                temporary.guard()
                output.guard()
                os.replace('latest.json', 'latest.json', src_dir_fd=temporary.descriptor,
                           dst_dir_fd=output.descriptor)
                os.fsync(output.descriptor)
            finally:
                temporary.close()

    def close(self):
        self.output.close()

    @staticmethod
    def recognized(value):
        return (isinstance(value, dict) and type(value.get('monitor_schema_version')) is int
                and value['monitor_schema_version'] == 2
                and value.get('record_type') == 'outgoing-git-estimate'
                and isinstance(value.get('pack_sha256'), str)
                and re.fullmatch(r'[0-9a-f]{64}', value['pack_sha256']) is not None)


class PackAccumulator:
    """Checksum the full stream while retaining only its header and trailing digest."""
    def __init__(self, algorithm):
        require(algorithm in ('sha1', 'sha256'), 'unsupported Git object format')
        self.digest_size = hashlib.new(algorithm).digest_size
        self.checksum = hashlib.new(algorithm)
        self.sha256 = hashlib.sha256()
        self.count, self.header, self.tail = 0, b'', b''

    def update(self, chunk):
        self.count += len(chunk)
        self.sha256.update(chunk)
        self.header = (self.header + chunk)[:12]
        buffered = self.tail + chunk
        if len(buffered) > self.digest_size:
            self.checksum.update(buffered[:-self.digest_size])
        self.tail = buffered[-self.digest_size:]

    def finish(self):
        require(self.count >= 12 + self.digest_size, 'truncated pack stream')
        magic, version, objects = struct.unpack('>4sII', self.header)
        require(magic == b'PACK' and version in (2, 3), 'invalid pack header')
        require(self.tail == self.checksum.digest(), 'pack footer checksum mismatch')
        return dict(bytes=self.count, sha256=self.sha256.hexdigest(), footer=self.tail.hex(),
                    packed_objects=objects, version=version)


def measure(output, retain_pack, policy):
    environment = dict(os.environ, **ENVIRONMENT)
    exits = {}

    def run(tag, command, data=None, accepted=(0,)):
        record = dict(argv=command, cwd='.', environment=ENVIRONMENT)
        if data is not None:
            output.write(tag + '-stdin.gz', gzip.compress(data, mtime=0))
            record['stdin'] = tag + '-stdin.gz'
        output.json(tag + '-command.json', record)
        actual = subprocess.run(command, input=data, cwd=ROOT, env=environment, capture_output=True)
        for channel in ('stdout', 'stderr'):
            output.write(tag + '-' + channel + '.gz', gzip.compress(getattr(actual, channel), mtime=0))
        output.write(tag + '-exit.txt', (str(actual.returncode) + '\n').encode())
        exits[tag] = actual.returncode
        require(actual.returncode in accepted, 'actual measurement failure: ' + tag)
        return actual.stdout

    paths = [Path(__file__).relative_to(ROOT), BASE / 'policy.json']
    paths += [Path('tools') / name for name in ('project_data_run.sh', 'project_data_env.sh', 'run_python_project_data.sh')]
    identities, buffer = {}, io.BytesIO()
    with tarfile.open(fileobj=buffer, mode='w:gz') as archive:
        for path in paths:
            full = ROOT / path
            require(full.is_file() and not full.is_symlink() and full.stat().st_dev == ROOT.stat().st_dev,
                    'unsafe producer input')
            body = full.read_bytes()
            identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(),
                                         mode=full.stat().st_mode & 0o777)
            member = tarfile.TarInfo(str(path))
            member.size, member.mode = len(body), identities[str(path)]['mode']
            archive.addfile(member, io.BytesIO(body))
    output.write('producer-inputs.tar.gz', buffer.getvalue())
    output.json('producer-input-identities.json', identities)
    memory = run('memory', ['bash', 'tools/project_data_run.sh', 'memory_pressure'])
    free = re.search(rb'System-wide memory free percentage: (\d+)%', memory)
    require(free and int(free[1]) >= policy['minimum_free_memory_percent'],
            'need conservative headroom before the single pack worker')
    head = run('head', ['git', 'rev-parse', 'HEAD']).decode().strip()
    base = run('base', ['git', 'rev-parse', 'refs/remotes/origin/main']).decode().strip()
    require(re.fullmatch(r'[0-9a-f]{40,64}', head) and re.fullmatch(r'[0-9a-f]{40,64}', base), 'invalid Git refs')
    ahead = int(run('ahead', ['git', 'rev-list', '--count', base + '..' + head]))
    git_version = run('git-version', ['git', '--version']).decode().strip()
    algorithm = run('object-format', ['git', 'rev-parse', '--show-object-format']).decode().strip()
    config_command = ['git', 'config', '--get-regexp', r'^(core\.compression|pack\.(window|depth|compression|usesparse|reusedeltas|reuseobjects|windowmemory|threads))$']
    config = run('pack-config', config_command, accepted=(0, 1))
    revisions = (head + '\n^' + base + '\n').encode()
    output.write('revisions.txt', revisions)
    objects = run('objects', ['git', 'rev-list', '--objects', '--no-object-names', head, '^' + base])
    metadata = run('object-metadata', ['git', 'cat-file', '--batch-check=%(objectname) %(objecttype) %(objectsize)'], objects)
    rows = [line.split() for line in metadata.decode().splitlines()]
    require(all(len(row) == 3 and row[1] in ('commit', 'tree', 'blob', 'tag') for row in rows), 'invalid object metadata')
    blobs = [(int(row[2]), row[0]) for row in rows if row[1] == 'blob']
    command = ['git', 'pack-objects', '--revs', '--stdout', '--delta-base-offset', '--no-sparse',
               '--threads=' + str(policy['threads']), '--window-memory=' + policy['window_memory'], '--progress']
    output.json('pack-command.json', dict(argv=command, cwd='.', environment=ENVIRONMENT,
                stdin='revisions.txt', scope='Non-thin committed range; negotiated upload can differ.'))
    accumulator = PackAccumulator(algorithm)
    with ExitStack() as stack:
        errors = stack.enter_context(output.open('pack-stderr.log'))
        destination = stack.enter_context(output.open('outgoing-estimate.pack')) if retain_pack else None
        process = subprocess.Popen(command, cwd=ROOT, env=environment, stdin=subprocess.PIPE,
                                   stdout=subprocess.PIPE, stderr=errors)
        try:
            process.stdin.write(revisions)
            process.stdin.close()
            while chunk := process.stdout.read(1024 * 1024):
                accumulator.update(chunk)
                if destination is not None:
                    destination.write(chunk)
            code = process.wait()
        except BaseException:
            if process.poll() is None:
                process.terminate()
            process.wait()
            raise
        finally:
            process.stdout.close()
            if not process.stdin.closed:
                process.stdin.close()
    output.write('pack-exit.txt', (str(code) + '\n').encode())
    exits['pack'] = code
    require(code == 0, 'actual pack producer failed')
    facts = accumulator.finish()
    if retain_pack:
        require(os.stat('outgoing-estimate.pack', dir_fd=output.descriptor, follow_symlinks=False).st_size
                == facts['bytes'], 'actual producer/stat byte count')
    with output.open('pack-stderr.gz') as compressed:
        with gzip.GzipFile(fileobj=compressed, mode='wb', mtime=0) as zipped:
            source = os.open('pack-stderr.log', os.O_RDONLY | os.O_NOFOLLOW, dir_fd=output.descriptor)
            with os.fdopen(source, 'rb') as stream:
                shutil.copyfileobj(stream, zipped, 1024 * 1024)
    empty = run('empty-range', command[:-1], (head + '\n^' + head + '\n').encode())
    empty_accumulator = PackAccumulator(algorithm)
    empty_accumulator.update(empty)
    empty_facts = empty_accumulator.finish()
    require(empty_facts['packed_objects'] == 0 and empty_facts['bytes'] == 12 + accumulator.digest_size,
            'invalid empty-range control')
    require(run('head-after', ['git', 'rev-parse', 'HEAD']).decode().strip() == head, 'HEAD changed')
    require(run('base-after', ['git', 'rev-parse', 'refs/remotes/origin/main']).decode().strip() == base, 'base changed')
    require(run('pack-config-after', config_command, accepted=(0, 1)) == config, 'pack config changed')
    for name, row in identities.items():
        path = ROOT / name
        require(hashlib.sha256(path.read_bytes()).hexdigest() == row['sha256']
                and path.stat().st_mode & 0o777 == row['mode'], 'producer input changed')
    count = facts['bytes']
    evidence = output.relative if retain_pack else LATEST_ROOT
    return dict(monitor_schema_version=2, record_type='outgoing-git-estimate', head=head,
        cached_origin_main=base, ahead=ahead, estimated_non_thin_pack_bytes=count,
        decimal_gb=count / 1_000_000_000, gib=count / (1024 ** 3), packed_objects=facts['packed_objects'],
        pack_sha256=facts['sha256'], pack_footer=facts['footer'], object_format=algorithm,
        object_rows=len(rows), unique_object_ids=len({row[0] for row in rows}),
        largest_outgoing_blob_bytes=max(blobs, default=(0, ''))[0], largest_outgoing_blob_oid=max(blobs, default=(0, ''))[1],
        early_push_trigger_bytes=policy['early_push_trigger_bytes'], trigger_reached=count >= policy['early_push_trigger_bytes'],
        preparation_threshold_bytes=policy['preparation_threshold_bytes'], preparation_due=count >= policy['preparation_threshold_bytes'],
        remaining_to_trigger_bytes=policy['early_push_trigger_bytes'] - count, evidence=str(evidence),
        result_path=str(evidence / ('result.json' if retain_pack else 'latest.json')),
        raw_pack_retained=retain_pack, raw_pack_path=str(output.relative / 'outgoing-estimate.pack') if retain_pack else None,
        diagnostics_retained=retain_pack, measured_utc=datetime.now(timezone.utc).isoformat(),
        producer_inputs=identities, git_version=git_version, pack_command=command,
        command_exits=exits,
        limits='Committed HEAD against cached origin/main only; uncommitted changes excluded. No remote refresh, wire/server/future-size promise or native/physical closure. Default diagnostics use managed scratch; one latest metadata receipt replaces its predecessor. Raw bytes persist only with explicit --retain-pack. Preparation100MB remains advisory.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--retain-pack', action='store_true', help='keep raw pack and diagnostics for a necessary local consumer')
    args = parser.parse_args()
    os.chdir(ROOT)
    run = managed_run()
    policy = json.loads((ROOT / BASE / 'policy.json').read_bytes())
    latest = Latest()
    try:
        stamp = datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S.%fZ')
        parent = LEGACY_ROOT if args.retain_pack else run.relative_to(ROOT)
        directory(parent, create=args.retain_pack)
        relative = parent / ('outgoing-' + stamp if not args.retain_pack else stamp)
        (ROOT / relative).mkdir(mode=0o700)
        output = Output(relative)
        try:
            result = measure(output, args.retain_pack, policy)
            output.json('result.json', result)
            latest.publish(result)
        finally:
            output.close()
    finally:
        latest.close()
    print(json.dumps(result, sort_keys=True))


if __name__ == '__main__':
    main()
