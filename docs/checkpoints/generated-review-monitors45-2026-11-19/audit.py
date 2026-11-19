"""Verify two historical monitor-copy profiles without deleting local files."""
import argparse
import hashlib
import importlib.util
import io
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tarfile

ROOT = Path(__file__).resolve().parents[3]
HELPER = Path('docs/checkpoints/generated-monitor-telemetry45-2026-11-19/audit.py')
CONFIG_HELPER = Path('docs/checkpoints/generated-monitor-copies45-2026-11-19/audit.py')
DECLARATION = Path('doctrine/generated_artifacts/artifact-review-monitors.json')
TAGS = ('memory', 'head', 'base', 'ahead', 'git-version', 'object-format',
        'pack-config', 'objects', 'object-metadata', 'empty-range',
        'head-after', 'base-after', 'pack-config-after')
SIDECARS = frozenset(tag + suffix for tag in TAGS for suffix in
                    ('-command.json', '-exit.txt', '-stdout.gz', '-stderr.gz')) | frozenset((
    'object-metadata-stdin.gz', 'empty-range-stdin.gz', 'producer-input-identities.json',
    'producer-inputs.tar.gz', 'revisions.txt', 'result.json', 'pack-command.json',
    'pack-exit.txt', 'pack-stderr.log', 'pack-stderr.gz'))
COHORTS = (
    dict(target='docs/checkpoints/artifact-review-2026-11-16/push-monitor-current',
         stamp='20261116T105751.125946Z', revision='b3ab04a22019bd8e95fcba47d278b95bb401d709',
         names=SIDECARS | {'identities.json'}, manifest=True),
    dict(target='docs/checkpoints/artifact-review-2026-11-17/telemetry',
         stamp='20261117T102230.796772Z', revision='36428fa1288d9da3fe00628ca0ab734b940bc023',
         names=frozenset(name for name in SIDECARS if name != 'pack-stderr.log'
                         and not name.startswith(('objects-', 'object-metadata-'))), manifest=False),
)


def load(path, name):
    spec = importlib.util.spec_from_file_location(name, ROOT / path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def manifest_bytes(rows):
    # qualify.py inserts names in sorted source order, then writes these two fields.
    values = {row['name']: dict(sha256=row['sha256'], mode=row['mode'])
              for row in sorted(rows, key=lambda row: row['name'])}
    return (json.dumps(values, indent=2) + '\n').encode()


def manifest(h, path, rows):
    body, mode = h.read(path)
    h.require(body == manifest_bytes(rows), 'generated identities bytes differ')
    return dict(name=path.name, bytes=len(body), mode=mode, sha256=hashlib.sha256(body).hexdigest())


def authored(h):
    paths = h.INPUTS | {HELPER.as_posix(), CONFIG_HELPER.as_posix(),
        'docs/checkpoints/artifact-review-2026-11-16/qualify.py',
        'docs/checkpoints/artifact-review-2026-11-17/publish.py',
        'docs/checkpoints/artifact-review-2026-11-16/review.py',
        'docs/checkpoints/artifact-review-2026-11-17/review.py'}
    rows = {}
    for name in sorted(paths):
        body, mode = h.read(Path(name))
        entry = h.git('ls-tree', '-z', 'HEAD', '--', name).split(b'\0')
        h.require(len(entry) == 2 and entry[0], 'authored input missing from HEAD')
        header, encoded = entry[0].split(b'\t', 1)
        git_mode, kind, blob = header.decode().split()
        h.require(encoded.decode() == name and kind == 'blob'
                  and git_mode in ('100644', '100755') and int(git_mode, 8) & 0o777 == mode
                  and h.git('cat-file', 'blob', blob) == body, 'authored input differs from HEAD')
        rows[name] = dict(bytes=len(body), mode=mode, sha256=hashlib.sha256(body).hexdigest())
    return rows


def inspect(h, after):
    cohorts = []
    for cohort in COHORTS:
        target = Path(cohort['target'])
        original = Path('.linkedspec-data/push-monitor') / cohort['stamp']
        names = cohort['names']
        h.require(set(os.listdir(h.directory(target))) == names, 'copy namespace differs')
        source_names = {path.name for path in h.directory(original).iterdir()
                        if path.suffix not in ('.pack', '.idx', '.rev')}
        h.require(source_names == SIDECARS, 'original sidecar namespace differs')
        indexed = {}
        for item in h.git('ls-files', '--stage', '-z', '--', target.as_posix()).split(b'\0'):
            if not item:
                continue
            header, raw_path = item.split(b'\t', 1)
            mode, blob, stage = header.decode().split()
            path = Path(raw_path.decode())
            h.require(stage == '0' and mode in ('100644', '100755') and path.parent == target
                      and path.name not in indexed, 'unsafe indexed copy')
            indexed[path.name] = mode, blob
        h.require(not indexed if after else indexed.keys() == names, 'index membership differs')
        rows = [h.copied(target / name, original / name,
                        None if after else h.git('cat-file', 'blob', indexed[name][1]))
                for name in sorted(names - {'identities.json'})]
        if cohort['manifest']:
            row = manifest(h, target / 'identities.json', rows)
            if not after:
                h.require(h.read(target / row['name'])[0] ==
                          h.git('cat-file', 'blob', indexed[row['name']][1]), 'indexed manifest differs')
            rows.append(row)
        if not after:
            h.require(all(int(indexed[row['name']][0], 8) & 0o777 == row['mode'] for row in rows),
                      'indexed mode differs')
        sources = h.source_inputs(target, cohort['revision'])
        report = json.loads(h.read(target / 'result.json')[0])
        h.require(report['head'] == cohort['revision'] and report['evidence'] == original.as_posix(),
                  'historical measurement identity differs')
        cohorts.append(dict(destination=target.as_posix(), original=original.as_posix(),
            files=rows, count=len(rows), bytes=sum(row['bytes'] for row in rows),
            index_files=len(indexed), source_revision=cohort['revision'], source_inputs=sources))
    return dict(result='PASS', cohorts=cohorts, authored_inputs=authored(h),
        files=sum(row['count'] for row in cohorts), bytes=sum(row['bytes'] for row in cohorts),
        limits='Only the exact two profiles; local payloads/modes and authored inputs preserved. '
               'Published blobs remain. No historical raw/native/physical replay claim.')


def must_refuse(h, operation, message):
    try:
        operation()
    except ValueError as error:
        h.require(str(error) == message, 'unrelated refusal: ' + str(error))
    else:
        raise ValueError('expected refusal: ' + message)


def copy_controls(h, monitor):
    scratch = monitor.managed_run().relative_to(ROOT) / 'review-monitor-copy-controls'
    (ROOT / scratch).mkdir()
    rows = []
    for number, cohort in enumerate(COHORTS):
        directory = scratch / str(number)
        (ROOT / directory).mkdir()
        body = h.read(Path(cohort['target']) / 'revisions.txt')[0]
        for name in ('source', 'copy'):
            (ROOT / directory / name).write_bytes(body)
        copied = h.copied(directory / 'copy', directory / 'source', body)
        (ROOT / directory / 'copy').write_bytes(b'changed:' + body)
        must_refuse(h, lambda: h.copied(directory / 'copy', directory / 'source', body),
                    'copy bytes/mode differ')
        manifest_control = False
        if cohort['manifest']:
            path = directory / 'identities.json'
            (ROOT / path).write_bytes(manifest_bytes([copied]))
            manifest(h, path, [copied])
            changed = json.loads(manifest_bytes([copied]))
            changed[copied['name']]['sha256'] = '0' * 64
            (ROOT / path).write_text(json.dumps(changed, indent=2) + '\n')
            must_refuse(h, lambda: manifest(h, path, [copied]), 'generated identities bytes differ')
            manifest_control = True
        capsule = directory / 'source-capsule'
        (ROOT / capsule).mkdir()
        for child in ('producer-inputs.tar.gz', 'producer-input-identities.json'):
            (ROOT / capsule / child).write_bytes(h.read(Path(cohort['target']) / child)[0])
        h.source_inputs(capsule, cohort['revision'])
        identities = json.loads(h.read(capsule / 'producer-input-identities.json')[0])
        altered = h.PRODUCER.with_name('policy.json').as_posix()
        replacement = io.BytesIO()
        with tarfile.open(fileobj=io.BytesIO(h.read(capsule / 'producer-inputs.tar.gz')[0]),
                          mode='r:gz') as source, tarfile.open(fileobj=replacement, mode='w:gz') as output:
            for member in source:
                body = source.extractfile(member).read()
                if member.name == altered:
                    body += b'\n'
                    identities[altered].update(bytes=len(body), sha256=hashlib.sha256(body).hexdigest())
                item = tarfile.TarInfo(member.name)
                item.mode, item.size = member.mode, len(body)
                output.addfile(item, io.BytesIO(body))
        (ROOT / capsule / 'producer-inputs.tar.gz').write_bytes(replacement.getvalue())
        (ROOT / capsule / 'producer-input-identities.json').write_text(json.dumps(identities))
        must_refuse(h, lambda: h.source_inputs(capsule, cohort['revision']), 'source Git bytes/mode differ')
        rows.append(dict(destination=cohort['target'], healthy_copy=True, changed_copy_refused=True,
            healthy_source_capsule=True, coherent_source_change_refused=True,
            manifest_change_refused=manifest_control))
    return dict(result='PASS', controls=rows, run=monitor.managed_run().relative_to(ROOT).as_posix())


def regenerate(h, monitor):
    result = h.regenerate(monitor)
    output = Path(result['managed_output'])
    run = monitor.managed_run()
    profiles = []
    for number, cohort in enumerate(COHORTS):
        target = (run / ('review-monitor-profile-' + str(number))).relative_to(ROOT)
        (ROOT / target).mkdir()
        rows = []
        for name in sorted(cohort['names'] - {'identities.json'}):
            body, mode = h.read(output / name)
            (ROOT / target / name).write_bytes(body)
            (ROOT / target / name).chmod(mode)
            rows.append(h.copied(target / name, output / name, body))
        if cohort['manifest']:
            (ROOT / target / 'identities.json').write_bytes(manifest_bytes(rows))
            rows.append(manifest(h, target / 'identities.json', rows))
        h.require(set(os.listdir(h.directory(target))) == cohort['names'], 'regenerated profile differs')
        inputs = h.source_inputs(target, result['current_head'])
        profiles.append(dict(destination=cohort['target'], files=len(rows), authored_sources=len(inputs)))
    return dict(result='PASS', native_generation=result, profiles=profiles,
                run=run.relative_to(ROOT).as_posix())


def index_controls(h, monitor, configuration):
    run = monitor.managed_run()
    scratch = run / 'review-monitor-index-controls'
    scratch.mkdir()
    index = (ROOT / h.git('rev-parse', '--git-path', 'index').decode().strip()).resolve()
    objects = (ROOT / h.git('rev-parse', '--git-path', 'objects').decode().strip()).resolve()
    h.require(index.stat().st_dev == objects.stat().st_dev == ROOT.stat().st_dev, 'Git volume')
    before, head = index.read_bytes(), h.git('rev-parse', 'HEAD')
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

    rows, configurations = [], {}
    try:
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
        removed = git('update-index', '--force-remove', '--', *paths())
        h.require(removed.returncode == 0, 'private candidate removal failed')
        for cohort in COHORTS:
            directory = Path(cohort['target'])
            rule = ('/' + directory.as_posix() + '/').encode()
            h.require(rule in ignore.splitlines(), 'reviewed ignore rule missing')
            (view / directory).mkdir(parents=True)
            output = directory / ('identities.json' if cohort['manifest'] else 'revisions.txt')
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
        h.require(index.read_bytes() == before and h.git('rev-parse', 'HEAD') == head,
                  'real index or HEAD changed')
    return dict(result='PASS', cohorts=rows, configuration_inputs=configurations,
                real_index_preserved=True, run=run.relative_to(ROOT).as_posix())


def paths():
    return [(Path(cohort['target']) / name).as_posix()
            for cohort in COHORTS for name in sorted(cohort['names'])]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode', choices=('inspect', 'copies', 'regenerate', 'index', 'paths'))
    parser.add_argument('--after-untrack', action='store_true')
    args = parser.parse_args()
    os.chdir(ROOT)
    h = load(HELPER, 'review_monitor_primitives')
    h.require(h.ROOT == ROOT and h.NAMES == SIDECARS
              and [len(cohort['names']) for cohort in COHORTS] == [63, 52], 'source profile changed')
    h.require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed wrapper')
    h.require(not args.after_untrack or args.mode == 'inspect', 'after-untrack is inspect-only')
    monitor = h.monitor()
    monitor.managed_run()
    if args.mode == 'paths':
        inspect(h, False)
        sys.stdout.buffer.write(b''.join(path.encode() + b'\0' for path in paths()))
        return
    if args.mode == 'inspect':
        result = inspect(h, args.after_untrack)
    elif args.mode == 'copies':
        result = copy_controls(h, monitor)
    elif args.mode == 'regenerate':
        result = regenerate(h, monitor)
    else:
        result = index_controls(h, monitor, load(CONFIG_HELPER, 'review_monitor_configuration').configuration)
    print(json.dumps(result, sort_keys=True, indent=2))


if __name__ == '__main__':
    main()
