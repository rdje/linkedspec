"""Audit two publisher-verified monitor-copy cohorts; never delete local files."""
import argparse
import hashlib
import importlib.util
import io
import json
import os
from pathlib import Path
import shutil
import stat
import subprocess
import sys
import tarfile

ROOT = Path(__file__).resolve().parents[3]
HELPER = Path('docs/checkpoints/generated-monitor-telemetry45-2026-11-19/audit.py')
DECLARATION = Path('doctrine/generated_artifacts/perl-plan-monitor-copies.json')
COHORTS = (
    ('perl-direct-paths-2026-11-18', '20261117T234916.217656Z'),
    ('perl-root-qualification-plan-2026-11-18', '20261118T013356.173765Z'),
)
TAGS = ('memory', 'head', 'base', 'ahead', 'git-version', 'object-format',
        'pack-config', 'objects', 'object-metadata', 'empty-range',
        'head-after', 'base-after', 'pack-config-after')
NAMES = frozenset(tag + suffix for tag in TAGS for suffix in
                  ('-command.json', '-exit.txt', '-stdout.gz', '-stderr.gz')) | frozenset((
    'object-metadata-stdin.gz', 'empty-range-stdin.gz', 'producer-input-identities.json',
    'producer-inputs.tar.gz', 'revisions.txt', 'result.json',
    'pack-command.json', 'pack-exit.txt', 'pack-stderr.gz'))


def helper():
    spec = importlib.util.spec_from_file_location('verified_monitor_copies', ROOT / HELPER)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    module.require(module.ROOT == ROOT and len(NAMES) == 61
                   and module.NAMES == NAMES | {'pack-stderr.log'}, 'source profile changed')
    return module


def target(name):
    return Path('docs/checkpoints') / name / 'telemetry'


def configuration(h, path):
    if path.parent.parts:
        return h.read(path)
    # The older copy reader intentionally accepts nested paths only. Handle
    # this one root configuration explicitly, without weakening that contract.
    h.require(path == Path('.gitignore'), 'unapproved root configuration')
    root = os.open(ROOT, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    try:
        descriptor = os.open(path.name, os.O_RDONLY | os.O_NOFOLLOW, dir_fd=root)
    finally:
        os.close(root)
    with os.fdopen(descriptor, 'rb') as stream:
        before = os.fstat(stream.fileno())
        h.require(stat.S_ISREG(before.st_mode) and before.st_uid == os.getuid()
                  and before.st_dev == ROOT.stat().st_dev and before.st_size <= 65536,
                  'unsafe root configuration')
        body = stream.read()
        after = os.fstat(stream.fileno())
    fields = ('st_mode', 'st_dev', 'st_ino', 'st_size', 'st_mtime_ns', 'st_ctime_ns')
    h.require(all(getattr(before, field) == getattr(after, field) for field in fields),
              'root configuration changed during read')
    return body, stat.S_IMODE(before.st_mode)


def inspect(h, after):
    cohorts = []
    for name, stamp in COHORTS:
        destination = target(name)
        original = Path('.linkedspec-data/push-monitor') / stamp
        h.require(set(os.listdir(h.directory(destination))) == NAMES, 'copy namespace differs')
        indexed = {}
        for item in h.git('ls-files', '--stage', '-z', '--', destination.as_posix()).split(b'\0'):
            if not item:
                continue
            header, raw_path = item.split(b'\t', 1)
            mode, blob, stage = header.decode().split()
            path = Path(raw_path.decode())
            h.require(stage == '0' and mode in ('100644', '100755')
                      and path.parent == destination and path.name not in indexed,
                      'unsafe indexed copy')
            indexed[path.name] = mode, blob
        h.require(not indexed if after else indexed.keys() == NAMES, 'index membership differs')
        files = []
        for child in sorted(NAMES):
            expected = None if after else h.git('cat-file', 'blob', indexed[child][1])
            row = h.copied(destination / child, original / child, expected)
            if not after:
                h.require(int(indexed[child][0], 8) & 0o777 == row['mode'], 'index mode differs')
            files.append(row)
        inputs = h.source_inputs(destination, h.PREIMAGE)
        old_report = json.loads(h.read(destination / 'result.json')[0])
        cohorts.append(dict(destination=destination.as_posix(), original=original.as_posix(),
            files=files, count=len(files), bytes=sum(row['bytes'] for row in files),
            index_files=len(indexed), source_preimage=h.PREIMAGE, source_inputs=inputs,
            historical_head=old_report['head']))
    return dict(result='PASS', cohorts=cohorts,
        files=sum(row['count'] for row in cohorts), bytes=sum(row['bytes'] for row in cohorts),
        limits='Only the two exact copied profiles; local files and authored inputs preserved. '
               'No old native, whole-input, physical-space or published-history closure.')


def copy_controls(h, monitor):
    scratch = monitor.managed_run().relative_to(ROOT) / 'two-cohort-copy-controls'
    (ROOT / scratch).mkdir()
    rows = []
    for number, (name, _) in enumerate(COHORTS):
        directory = scratch / str(number)
        (ROOT / directory).mkdir()
        body = h.read(target(name) / 'revisions.txt')[0]
        (ROOT / directory / 'source').write_bytes(body)
        (ROOT / directory / 'copy').write_bytes(body)
        h.copied(directory / 'copy', directory / 'source', body)
        (ROOT / directory / 'copy').write_bytes(b'changed:' + body)
        try:
            h.copied(directory / 'copy', directory / 'source', body)
        except ValueError as error:
            h.require(str(error) == 'copy bytes/mode differ', 'unrelated copy refusal')
        else:
            raise ValueError('changed copy accepted')
        capsule = directory / 'source-capsule'
        (ROOT / capsule).mkdir()
        for child in ('producer-inputs.tar.gz', 'producer-input-identities.json'):
            (ROOT / capsule / child).write_bytes(h.read(target(name) / child)[0])
        h.source_inputs(capsule, h.PREIMAGE)
        identities = json.loads(h.read(capsule / 'producer-input-identities.json')[0])
        altered = h.PRODUCER.with_name('policy.json').as_posix()
        replacement = io.BytesIO()
        with tarfile.open(fileobj=io.BytesIO(h.read(capsule / 'producer-inputs.tar.gz')[0]),
                          mode='r:gz') as source, tarfile.open(fileobj=replacement, mode='w:gz') as output:
            for member in source:
                body = source.extractfile(member).read()
                if member.name == altered:
                    body += b'\n'
                    identities[altered]['bytes'] = len(body)
                    identities[altered]['sha256'] = hashlib.sha256(body).hexdigest()
                item = tarfile.TarInfo(member.name)
                item.mode, item.size = member.mode, len(body)
                output.addfile(item, io.BytesIO(body))
        (ROOT / capsule / 'producer-inputs.tar.gz').write_bytes(replacement.getvalue())
        (ROOT / capsule / 'producer-input-identities.json').write_text(json.dumps(identities))
        try:
            h.source_inputs(capsule, h.PREIMAGE)
        except ValueError as error:
            h.require(str(error) == 'source Git bytes/mode differ', 'unrelated authored-input refusal')
        else:
            raise ValueError('coherently changed authored input accepted')
        rows.append(dict(destination=target(name).as_posix(), healthy=True, changed_copy_refused=True,
                         healthy_source_capsule=True, changed_authored_input_refused=True))
    return dict(result='PASS', controls=rows, run=monitor.managed_run().relative_to(ROOT).as_posix())


def regenerate(h, monitor):
    result = h.regenerate(monitor)
    output = Path(result['managed_output'])
    h.require(set(os.listdir(h.directory(output))) ==
              NAMES | {'pack-stderr.log', 'outgoing-estimate.pack'}, 'fresh source profile differs')
    result['selected_profile_files'] = len(NAMES)
    result['cohorts_supported'] = len(COHORTS)
    result['run'] = monitor.managed_run().relative_to(ROOT).as_posix()
    return result


def index_controls(h, monitor):
    run = monitor.managed_run()
    scratch = run / 'two-cohort-index-controls'
    scratch.mkdir()
    index = (ROOT / h.git('rev-parse', '--git-path', 'index').decode().strip()).resolve()
    objects = (ROOT / h.git('rev-parse', '--git-path', 'objects').decode().strip()).resolve()
    h.require(index.stat().st_dev == objects.stat().st_dev == ROOT.stat().st_dev, 'Git volume')
    before = index.read_bytes()
    alternate = scratch / 'index'
    shutil.copyfile(index, alternate)
    private_objects = scratch / 'objects'
    (private_objects / 'info').mkdir(parents=True)
    relative = os.path.relpath(objects, private_objects)
    h.require('\n' not in relative, 'unsupported object path')
    (private_objects / 'info/alternates').write_text(relative + '\n')
    view = scratch / 'worktree'
    view.mkdir()
    ignore = configuration(h, Path('.gitignore'))[0]
    (view / '.gitignore').write_bytes(ignore)
    env = dict(os.environ, GIT_INDEX_FILE=str(alternate), GIT_OBJECT_DIRECTORY=str(private_objects),
        GIT_DIR=h.git('rev-parse', '--absolute-git-dir').decode().strip(), GIT_WORK_TREE=str(view),
        GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1')
    env.pop('GIT_ALTERNATE_OBJECT_DIRECTORIES', None)

    def git(*arguments, data=None):
        return subprocess.run(['git', *arguments], cwd=view, env=env, input=data, capture_output=True)

    def guard(code, output):
        result = subprocess.run([sys.executable, '-P', str(ROOT / 'tools/check_generated_artifacts.py')],
                                cwd=view, env=env, capture_output=True)
        h.require(result.returncode == code, 'unexpected guard exit: ' + result.stderr.decode())
        if code:
            h.require(output.as_posix().encode() in result.stderr, 'unrelated forced-add rejection')

    rows = []
    try:
        # Build the reviewed future candidate privately, before touching the
        # real index. Later staging must retain these exact configuration bytes.
        configurations = {}
        for path in (Path('.gitignore'), DECLARATION):
            body, mode = configuration(h, path)
            h.require(mode in (0o644, 0o755), 'configuration mode')
            blob = git('hash-object', '-w', '--stdin', data=body)
            h.require(blob.returncode == 0, 'private configuration object failed')
            staged = git('update-index', '--add', '--cacheinfo',
                         f'100{mode:03o},{blob.stdout.decode().strip()},{path.as_posix()}')
            h.require(staged.returncode == 0, 'private configuration stage failed')
            configurations[path.as_posix()] = dict(bytes=len(body), mode=mode,
                                                  sha256=hashlib.sha256(body).hexdigest())
        removed = git('update-index', '--force-remove', '--',
                      *((target(name) / child).as_posix() for name, _ in COHORTS for child in sorted(NAMES)))
        h.require(removed.returncode == 0, 'private candidate removal failed')
        for name, _ in COHORTS:
            directory = target(name)
            rule = ('/' + directory.as_posix() + '/').encode()
            h.require(rule in ignore.splitlines(), 'reviewed ignore rule missing')
            (view / directory).mkdir(parents=True)
            output = directory / 'revisions.txt'
            (view / output).write_bytes(b'regeneratable monitor fixture\n')
            guard(0, output)
            ignored = git('check-ignore', '--no-index', '-v', '--', output.as_posix())
            h.require(ignored.returncode == 0 and rule in ignored.stdout, 'not actually ignored')
            h.require(git('add', '--', output.as_posix()).returncode == 1, 'ordinary ignored add accepted')
            h.require(git('add', '--force', '--', output.as_posix()).returncode == 0, 'force add failed')
            guard(1, output)
            h.require(git('update-index', '--force-remove', '--', output.as_posix()).returncode == 0,
                      'private removal failed')
            guard(0, output)
            rows.append(dict(destination=directory.as_posix(), ordinary_add_refused=True,
                             actual_force_add=True, guard_exits=[0, 1, 0]))
    finally:
        h.require(index.read_bytes() == before, 'real index changed')
    return dict(result='PASS', cohorts=rows, configuration_inputs=configurations, real_index_preserved=True,
                run=run.relative_to(ROOT).as_posix())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode', choices=('inspect', 'copies', 'regenerate', 'index', 'paths'))
    parser.add_argument('--after-untrack', action='store_true')
    args = parser.parse_args()
    os.chdir(ROOT)
    h = helper()
    h.require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed wrapper')
    monitor = h.monitor()
    monitor.managed_run()
    h.require(not args.after_untrack or args.mode == 'inspect', 'after-untrack is inspect-only')
    if args.mode == 'paths':
        inspect(h, False)
        sys.stdout.buffer.write(b''.join((target(name) / child).as_posix().encode() + b'\0'
                                for name, _ in COHORTS for child in sorted(NAMES)))
        return
    if args.mode == 'inspect':
        result = inspect(h, args.after_untrack)
    elif args.mode == 'copies':
        result = copy_controls(h, monitor)
    elif args.mode == 'regenerate':
        result = regenerate(h, monitor)
    else:
        result = index_controls(h, monitor)
    print(json.dumps(result, sort_keys=True, indent=2))


if __name__ == '__main__':
    main()
