"""Verify five exact loader-monitor copy profiles; never delete local inputs."""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[3]
PRIMITIVES = Path('docs/checkpoints/generated-monitor-telemetry45-2026-11-19/audit.py')
FROZEN = Path('docs/checkpoints/generated-review-monitors45-2026-11-19/audit.py')
PROJECTION = Path('docs/checkpoints/generated-lua-monitor53-2026-11-19/audit.py')
PINS = {FROZEN: '765f426b0346db1d7ea1e4621d242ff82033eadfd8b149fead876ee8fbfba1a1',
        PROJECTION: 'd322cfe86234859044d73a0b9f2a2419a2856f5a57cb8d39503838ef8764a4fa'}
DECLARATION = Path('doctrine/generated_artifacts/loader-monitors.json')
CASES = (
    ('dart-array-loader-qualification', '20261116T200917.490374Z', '54f374727558365d616ce6a8539f9ddd02a8e88d', 'review_qualified.py'),
    ('dart-ordinary-loader-qualification', '20261116T204051.758633Z', 'ea23e100a021c7561b133de0d98b2d27919350d2', 'review.py'),
    ('julia-loader-qualification', '20261116T222311.531391Z', '53a7df83a8019a800ff80dc64dce66746059b7e8', 'review_qualified.py'),
    ('lua-loader-qualification', '20261116T194006.431077Z', '341f488d36b15cb39069db32a74e3dc5d82a70d8', 'review.py'),
    ('lua-ordinary-loader-qualification', '20261116T213608.629171Z', 'fb6f74f9842891394cba80e7ea05ab7016e41be3', 'review_qualified.py'),
)


def load(path, name):
    spec = importlib.util.spec_from_file_location(name, ROOT / path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def readers():
    h = load(PRIMITIVES, 'loader_monitor_primitives')
    for path, expected in PINS.items():
        h.require(hashlib.sha256(h.read(path)[0]).hexdigest() == expected, 'frozen source changed')
    audit = load(FROZEN, 'loader_monitor_copies')
    projection = load(PROJECTION, 'loader_monitor_projection')
    h.require(h.ROOT == audit.ROOT == projection.ROOT == ROOT and h.NAMES == audit.SIDECARS,
              'source boundary changed')
    names = frozenset(name for name in audit.SIDECARS if name != 'pack-stderr.log'
                      and not name.startswith(('objects-', 'object-metadata-')))
    h.require(len(names) == 52, 'publisher profile changed')
    # Only per-cohort data changes in this fresh module instance. The retained
    # historical implementation and its CLI are neither rewritten nor invoked.
    audit.COHORTS = tuple(dict(target=f'docs/checkpoints/{name}-2026-11-16/telemetry',
        stamp=stamp, revision=revision, names=names, manifest=False)
        for name, stamp, revision, _ in CASES)
    return h, audit, projection, names


def paths(audit):
    return [name for cohort in audit.COHORTS for name in
            ([str(Path(cohort['target']) / item) for item in sorted(cohort['names'])]
             + [str(Path(cohort['target']).parent / 'telemetry-copies.json')])]


def inspect(h, audit, projection, after):
    result = audit.inspect(h, after)
    manifests = []
    for cohort in result['cohorts']:
        target, original = Path(cohort['destination']), Path(cohort['original'])
        path = target.parent / 'telemetry-copies.json'
        row = projection.manifest(h, path, cohort['files'], original, target)
        entries = h.git('ls-files', '--stage', '-z', '--', str(path)).split(b'\0')[:-1]
        h.require(len(entries) == (0 if after else 1), 'manifest index membership differs')
        if not after:
            header, encoded = entries[0].split(b'\t', 1)
            mode, blob, stage = header.decode().split()
            h.require(encoded.decode() == str(path) and stage == '0' and mode in ('100644', '100755')
                      and int(mode, 8) & 0o777 == row['mode']
                      and h.git('cat-file', 'blob', blob) == h.read(path)[0], 'indexed manifest differs')
        row['index_files'] = len(entries)
        manifests.append(row)
    result['generated_manifests'] = manifests
    result['files'] += len(manifests)
    result['bytes'] += sum(row['bytes'] for row in manifests)
    sources = set(PINS)
    for name, _, _, reader in CASES:
        base = Path(f'docs/checkpoints/{name}-2026-11-16')
        sources.update((base / 'publish.py', base / 'review.py', base / reader))
    sources.add(Path('docs/checkpoints/lua-ordinary-loader-qualification-2026-11-16/probe.py'))
    for path in sorted(sources):
        result['authored_inputs'][str(path)] = projection.source_record(h, path, True)
    result['limits'] = ('Only five exact52-copy profiles and five derived manifests; all local bytes/modes '
        'and authored inputs preserved. Published blobs remain. No original raw/native/OS/custody replay.')
    h.require(result['files'] == 265 and len(set(paths(audit))) == 265, 'selected population changed')
    return result


def copies(h, audit, projection, monitor):
    result = audit.copy_controls(h, monitor)
    snapshot = inspect(h, audit, projection, False)
    directory = monitor.managed_run().relative_to(ROOT) / 'loader-manifest-controls'
    (ROOT / directory).mkdir()
    for number, (cohort, control) in enumerate(zip(snapshot['cohorts'], result['controls'], strict=True)):
        target, original = Path(cohort['destination']), Path(cohort['original'])
        path = directory / f'{number}.json'
        body = h.read(target.parent / 'telemetry-copies.json')[0]
        (ROOT / path).write_bytes(body)
        projection.manifest(h, path, cohort['files'], original, target)
        changed = json.loads(body)
        changed[0]['sha256'] = '0' * 64
        (ROOT / path).write_text(json.dumps(changed, indent=2) + '\n')
        audit.must_refuse(h, lambda: projection.manifest(h, path, cohort['files'], original, target),
                         'generated copy manifest differs')
        control['manifest_change_refused'] = True
    return result


def regenerate(h, audit, projection, monitor, names):
    result = audit.regenerate(h, monitor)
    run = monitor.managed_run()
    original = Path(result['native_generation']['managed_output'])
    manifests = []
    for number in range(len(CASES)):
        target = (run / f'review-monitor-profile-{number}').relative_to(ROOT)
        rows = [h.copied(target / name, original / name) for name in sorted(names)]
        path = run.relative_to(ROOT) / f'current-telemetry-copies-{number}.json'
        (ROOT / path).write_bytes(projection.manifest_bytes(rows, original, target))
        manifests.append(projection.manifest(h, path, rows, original, target))
    result['generated_manifests'] = manifests
    result['selected_files'] = sum(row['files'] for row in result['profiles']) + len(manifests)
    h.require(result['selected_files'] == 265, 'regenerated population changed')
    return result


def index_controls(h, audit, monitor):
    configuration = load(audit.CONFIG_HELPER, 'loader_monitor_configuration').configuration
    scratch = monitor.managed_run() / 'loader-monitor-index-controls'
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
        observed = subprocess.run([sys.executable, '-P', str(ROOT / 'tools/check_generated_artifacts.py')],
                                  cwd=view, env=env, capture_output=True)
        h.require(observed.returncode == code, 'unexpected guard exit: ' + observed.stderr.decode())
        if code:
            h.require(str(output).encode() in observed.stderr, 'unrelated forced-add rejection')

    controls, configurations = [], {}
    try:
        for path in (Path('.gitignore'), DECLARATION):
            body, mode = configuration(h, path)
            h.require(mode in (0o644, 0o755), 'configuration mode')
            blob = git('hash-object', '-w', '--stdin', data=body)
            h.require(blob.returncode == 0, 'private configuration object failed')
            h.require(git('update-index', '--add', '--cacheinfo',
                f'100{mode:03o},{blob.stdout.decode().strip()},{path}').returncode == 0, 'private stage failed')
            configurations[str(path)] = dict(bytes=len(body), mode=mode, sha256=hashlib.sha256(body).hexdigest())
        h.require(git('update-index', '--force-remove', '--', *paths(audit)).returncode == 0,
                  'private candidate removal failed')
        for cohort in audit.COHORTS:
            target = Path(cohort['target'])
            manifest = target.parent / 'telemetry-copies.json'
            for output, rule in ((target / 'revisions.txt', '/' + str(target) + '/'),
                                 (manifest, '/' + str(manifest))):
                h.require(rule.encode() in ignore.splitlines(), 'reviewed ignore rule missing')
                (view / output.parent).mkdir(parents=True, exist_ok=True)
                (view / output).write_bytes(b'regeneratable monitor fixture\n')
                guard(0, output)
                ignored = git('check-ignore', '--no-index', '-v', '--', str(output))
                h.require(ignored.returncode == 0 and rule.encode() in ignored.stdout, 'not actually ignored')
                h.require(git('add', '--', str(output)).returncode == 1, 'ordinary ignored add accepted')
                h.require(git('add', '--force', '--', str(output)).returncode == 0, 'force add failed')
                guard(1, output)
                h.require(git('update-index', '--force-remove', '--', str(output)).returncode == 0,
                          'private removal failed')
                guard(0, output)
                controls.append(dict(output=str(output), ordinary_add_refused=True,
                                     actual_force_add=True, guard_exits=[0, 1, 0]))
    finally:
        h.require(index.read_bytes() == before and h.git('rev-parse', 'HEAD') == head,
                  'real index or HEAD changed')
    return dict(result='PASS', controls=controls, configuration_inputs=configurations,
        real_index_preserved=True, run=monitor.managed_run().relative_to(ROOT).as_posix())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode', choices=('inspect', 'copies', 'regenerate', 'index', 'paths'))
    parser.add_argument('--after-untrack', action='store_true')
    args = parser.parse_args()
    os.chdir(ROOT)
    h, audit, projection, names = readers()
    h.require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed wrapper')
    h.require(not args.after_untrack or args.mode == 'inspect', 'after-untrack is inspect-only')
    monitor = h.monitor()
    monitor.managed_run()
    if args.mode == 'paths':
        inspect(h, audit, projection, False)
        sys.stdout.buffer.write(b''.join(path.encode() + b'\0' for path in paths(audit)))
        return
    if args.mode == 'inspect':
        result = inspect(h, audit, projection, args.after_untrack)
    elif args.mode == 'copies':
        result = copies(h, audit, projection, monitor)
    elif args.mode == 'regenerate':
        result = regenerate(h, audit, projection, monitor, names)
    else:
        result = index_controls(h, audit, monitor)
    print(json.dumps(result, sort_keys=True, indent=2))


if __name__ == '__main__':
    main()
