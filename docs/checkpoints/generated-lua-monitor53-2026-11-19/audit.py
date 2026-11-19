"""Audit only the Lua transitive monitor copies and their generated manifest."""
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
FROZEN_SHA = '765f426b0346db1d7ea1e4621d242ff82033eadfd8b149fead876ee8fbfba1a1'
CASE = Path('docs/checkpoints/lua-transitive-selection-2026-11-17')
TARGET = CASE / 'telemetry'
MANIFEST = CASE / 'telemetry-copies.json'
ORIGINAL = Path('.linkedspec-data/push-monitor/20261117T014942.580797Z')
REVISION = '7553dbde0a380fc94d1f150899a91dfd448d74ae'
DECLARATION = Path('doctrine/generated_artifacts/lua-transitive-monitor.json')


def load(path, name):
    spec = importlib.util.spec_from_file_location(name, ROOT / path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def readers():
    h = load(PRIMITIVES, 'lua_monitor_primitives')
    body, _ = h.read(FROZEN)
    h.require(hashlib.sha256(body).hexdigest() == FROZEN_SHA, 'frozen auditor source changed')
    audit = load(FROZEN, 'lua_monitor_copy_auditor')
    h.require(h.ROOT == audit.ROOT == ROOT and h.NAMES == audit.SIDECARS, 'source boundary changed')
    names = frozenset(name for name in audit.SIDECARS if name != 'pack-stderr.log'
                      and not name.startswith(('objects-', 'object-metadata-')))
    h.require(len(names) == 52, 'publisher profile changed')
    # Configure data in a fresh imported instance; keep the historical source and
    # its original CLI unchanged. These functions already accept per-cohort data.
    audit.COHORTS = (dict(target=TARGET.as_posix(), stamp=ORIGINAL.name,
                          revision=REVISION, names=names, manifest=False),)
    return h, audit, names


def source_record(h, path, committed):
    body, mode = h.read(path)
    if committed:
        entry = h.git('ls-tree', '-z', 'HEAD', '--', path.as_posix()).split(b'\0')
        h.require(len(entry) == 2 and entry[0], 'authored source missing from HEAD')
        header, name = entry[0].split(b'\t', 1)
        git_mode, kind, blob = header.decode().split()
        h.require(name.decode() == path.as_posix() and kind == 'blob'
                  and git_mode in ('100644', '100755') and int(git_mode, 8) & 0o777 == mode
                  and h.git('cat-file', 'blob', blob) == body, 'authored source differs from HEAD')
    return dict(bytes=len(body), mode=mode, sha256=hashlib.sha256(body).hexdigest())


def manifest_bytes(rows, original, target):
    values = [dict(source=(original / row['name']).as_posix(),
        target=(target / row['name']).as_posix(), bytes=row['bytes'],
        sha256=row['sha256'], mode=row['mode']) for row in sorted(rows, key=lambda row: row['name'])]
    return (json.dumps(values, indent=2) + '\n').encode()


def manifest(h, path, rows, original=ORIGINAL, target=TARGET):
    body, mode = h.read(path)
    h.require(body == manifest_bytes(rows, original, target), 'generated copy manifest differs')
    return dict(path=path.as_posix(), bytes=len(body), mode=mode, sha256=hashlib.sha256(body).hexdigest())


def inspect(h, audit, after):
    result = audit.inspect(h, after)
    row = manifest(h, MANIFEST, result['cohorts'][0]['files'])
    entries = h.git('ls-files', '--stage', '-z', '--', MANIFEST.as_posix()).split(b'\0')[:-1]
    h.require(len(entries) == (0 if after else 1), 'manifest index membership differs')
    if not after:
        header, path = entries[0].split(b'\t', 1)
        mode, blob, stage = header.decode().split()
        h.require(path.decode() == MANIFEST.as_posix() and stage == '0'
                  and mode in ('100644', '100755') and int(mode, 8) & 0o777 == row['mode']
                  and h.git('cat-file', 'blob', blob) == h.read(MANIFEST)[0], 'indexed manifest differs')
    row['index_files'] = len(entries)
    result['generated_manifest'] = row
    result['files'] += 1
    result['bytes'] += row['bytes']
    for path in (FROZEN, CASE / 'publish.py'):
        result['authored_inputs'][path.as_posix()] = source_record(h, path, True)
    # This consumer is deliberately repaired in this leaf. Bind its actual
    # working source before/after, then compare that identity with final staging.
    result['consumer_source'] = source_record(h, CASE / 'review_publication.py', False)
    result['limits'] = ('Only the exact52 monitor copies and their generated manifest; local bytes/modes '
                        'and authored inputs preserved. Published blobs remain. '
                        'No old raw/native/physical/input-custody replay claim.')
    return result


def copy_controls(h, audit, monitor):
    result = audit.copy_controls(h, monitor)
    directory = monitor.managed_run().relative_to(ROOT) / 'lua-monitor-manifest-control'
    (ROOT / directory).mkdir()
    rows = audit.inspect(h, False)['cohorts'][0]['files']
    path = directory / 'telemetry-copies.json'
    body = h.read(MANIFEST)[0]
    (ROOT / path).write_bytes(body)
    manifest(h, path, rows)
    changed = json.loads(body)
    changed[0]['sha256'] = '0' * 64
    (ROOT / path).write_text(json.dumps(changed, indent=2) + '\n')
    audit.must_refuse(h, lambda: manifest(h, path, rows), 'generated copy manifest differs')
    result['controls'][0]['manifest_change_refused'] = True
    return result


def regenerate(h, audit, monitor, names):
    result = audit.regenerate(h, monitor)
    run = monitor.managed_run()
    target = (run / 'review-monitor-profile-0').relative_to(ROOT)
    original = Path(result['native_generation']['managed_output'])
    rows = [h.copied(target / name, original / name) for name in sorted(names)]
    path = run.relative_to(ROOT) / 'current-telemetry-copies.json'
    (ROOT / path).write_bytes(manifest_bytes(rows, original, target))
    result['generated_manifest'] = manifest(h, path, rows, original, target)
    result['selected_files'] = len(rows) + 1
    return result


def paths(names):
    return [(TARGET / name).as_posix() for name in sorted(names)] + [MANIFEST.as_posix()]


def index_controls(h, audit, monitor, names):
    configuration = load(audit.CONFIG_HELPER, 'lua_monitor_configuration').configuration
    run = monitor.managed_run()
    scratch = run / 'lua-monitor-index-controls'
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
            h.require(output.as_posix().encode() in observed.stderr, 'unrelated forced-add rejection')

    controls, configurations = [], {}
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
        h.require(git('update-index', '--force-remove', '--', *paths(names)).returncode == 0,
                  'private candidate removal failed')
        for output, rule in ((TARGET / 'revisions.txt', '/' + TARGET.as_posix() + '/'),
                             (MANIFEST, '/' + MANIFEST.as_posix())):
            h.require(rule.encode() in ignore.splitlines(), 'reviewed ignore rule missing')
            (view / output.parent).mkdir(parents=True, exist_ok=True)
            (view / output).write_bytes(b'regeneratable monitor fixture\n')
            guard(0, output)
            ignored = git('check-ignore', '--no-index', '-v', '--', output.as_posix())
            h.require(ignored.returncode == 0 and rule.encode() in ignored.stdout, 'not actually ignored')
            h.require(git('add', '--', output.as_posix()).returncode == 1, 'ordinary ignored add accepted')
            h.require(git('add', '--force', '--', output.as_posix()).returncode == 0, 'force add failed')
            guard(1, output)
            h.require(git('update-index', '--force-remove', '--', output.as_posix()).returncode == 0,
                      'private removal failed')
            guard(0, output)
            controls.append(dict(output=output.as_posix(), ordinary_add_refused=True,
                                 actual_force_add=True, guard_exits=[0, 1, 0]))
    finally:
        h.require(index.read_bytes() == before and h.git('rev-parse', 'HEAD') == head,
                  'real index or HEAD changed')
    return dict(result='PASS', controls=controls, configuration_inputs=configurations,
                real_index_preserved=True, run=run.relative_to(ROOT).as_posix())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode', choices=('inspect', 'copies', 'regenerate', 'index', 'paths'))
    parser.add_argument('--after-untrack', action='store_true')
    args = parser.parse_args()
    os.chdir(ROOT)
    h, audit, names = readers()
    h.require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed wrapper')
    h.require(not args.after_untrack or args.mode == 'inspect', 'after-untrack is inspect-only')
    monitor = h.monitor()
    monitor.managed_run()
    if args.mode == 'paths':
        inspect(h, audit, False)
        sys.stdout.buffer.write(b''.join(path.encode() + b'\0' for path in paths(names)))
        return
    if args.mode == 'inspect':
        result = inspect(h, audit, args.after_untrack)
    elif args.mode == 'copies':
        result = copy_controls(h, audit, monitor)
    elif args.mode == 'regenerate':
        result = regenerate(h, audit, monitor, names)
    else:
        result = index_controls(h, audit, monitor, names)
    print(json.dumps(result, sort_keys=True, indent=2))


if __name__ == '__main__':
    main()
