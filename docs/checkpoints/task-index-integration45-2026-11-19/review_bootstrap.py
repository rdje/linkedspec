"""Native task lookup and updater checks with generated outputs absent."""
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import shutil
import stat
import subprocess

ROOT = Path(__file__).resolve().parents[3]
BASE = 'fa808b5042afabca693f710f5feee1e66ad22c8b'
TREES = ('TYPE-REFERENCE-BOOK', 'FUTURE-PARITY-BACKLOG', 'SESSION-STARTUP-READING')
EXPECTED = {
    'TYPE-REFERENCE-BOOK': '96860cf0a743580f786f678795d918500845ce5a2562cec33acd23114efd7197',
    'FUTURE-PARITY-BACKLOG': '12fcda55d3978de7ab3854461f914323183f3d983c5b0b92f16be8b69214d126',
    'SESSION-STARTUP-READING': 'a2d631c9dae7b6206089344aa711ba893cdb8c804e689db68c31cae48b600b72',
}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def native(arguments, root=ROOT, environment=None):
    return subprocess.run(arguments, cwd=root, env=environment, capture_output=True)


def git(*args):
    result = native(['git', '-C', str(ROOT), *args])
    require(result.returncode == 0, 'Git source read failed')
    return result.stdout


def main():
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed wrapper')
    run = Path(os.environ['TMPDIR']).resolve()
    require(run.is_relative_to(ROOT) and run.stat().st_dev == ROOT.stat().st_dev, 'unsafe run storage')
    view = run / 'task-index-bootstrap'
    view.mkdir()
    git_dir = Path(git('rev-parse', '--absolute-git-dir').decode().strip())
    index = Path(git('rev-parse', '--git-path', 'index').decode().strip())
    if not index.is_absolute():
        index = ROOT / index
    index_before = digest(index.read_bytes())
    environment = dict(os.environ, GIT_DIR=str(git_dir), GIT_WORK_TREE=str(view),
                       GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1', GIT_NO_REPLACE_OBJECTS='1')
    names = {'.gitignore', 'tools/task_tree_index.py', 'tools/read_task_tree.pl', 'tools/update_task_tree_index.pl'}
    declarations, expected = {}, {}
    for tree in TREES:
        path = 'doctrine/task_partitions/' + tree + '.json'
        declarations[tree] = json.loads((ROOT / path).read_bytes())
        names.add(path)
        names.add('docs/tasks/' + tree + '.md')
        names.update(member['path'] for member in declarations[tree]['members'])
    witness = {}
    for name in sorted(names):
        source = ROOT / name
        require(source.is_file() and not source.is_symlink() and source.stat().st_dev == ROOT.stat().st_dev,
                'unsafe authored fixture source')
        target = view / name
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, target)
        witness[name] = (digest(source.read_bytes()), stat.S_IMODE(source.stat().st_mode))
    old = view / 'tools/read_old_task_tree.pl'
    old.write_bytes(git('show', BASE + ':tools/read_task_tree.pl'))
    paths = {tree: view / ('docs/tasks/' + tree + '.index.jsonl') for tree in TREES}
    for tree, path in paths.items():
        generated = native(['python3', '-I', '-B', 'tools/task_tree_index.py', '--tree', tree], view, environment)
        require(generated.returncode == 0 and not generated.stderr and digest(generated.stdout) == EXPECTED[tree],
                'source regeneration differs from dated accepted output identity')
        expected[tree] = generated.stdout
        path.write_bytes(expected[tree])
    cases = []
    for tree, config in declarations.items():
        for member in config['members']:
            if not member['mutable']:
                continue
            body = (view / member['path']).read_bytes()
            identity = member.get('lookup_id')
            if identity is None:
                match = re.search(rb'^- ID: ' + bytes([96]) + rb'(' + tree.encode() +
                                  rb'(?:\.[0-9]+)+)' + bytes([96]), body, re.M)
                require(match is not None, 'no representative stable ID')
                identity = match[1].decode()
            arguments = ['perl', 'tools/read_old_task_tree.pl', '--tree', tree, '--id', identity]
            healthy = native(arguments, view, environment)
            require(healthy.returncode == 0 and not healthy.stderr and healthy.stdout == body,
                    'old healthy lookup differs')
            cases.append((tree, member['path'], identity, body))
    for path in paths.values():
        path.unlink()  # Only the private copies of these verified generated outputs.
    controls = []
    for tree, name, identity, body in cases:
        old_result = native(['perl', 'tools/read_old_task_tree.pl', '--tree', tree, '--id', identity], view, environment)
        require(old_result.returncode != 0 and b'cannot read docs/tasks/' in old_result.stderr,
                'old absent-output lookup did not refuse specifically')
        current = native(['perl', 'tools/read_task_tree.pl', '--tree', tree, '--id', identity], view, environment)
        require(current.returncode == 0 and not current.stderr and current.stdout == body,
                'new absent-output lookup differs')
        require(all(not path.exists() for path in paths.values()), 'lookup materialized an index')
        controls.append(dict(tree=tree, id=identity, old_absent_exit=old_result.returncode, new_absent_exit=0))
    regenerated = []
    for tree, path in paths.items():
        result = native(['perl', 'tools/update_task_tree_index.pl', '--tree', tree], view, environment)
        require(result.returncode == 0 and not result.stderr, 'native index bootstrap failed: ' + result.stderr.decode())
        require(path.read_bytes() == expected[tree] and stat.S_IMODE(path.stat().st_mode) == 0o644,
                'regenerated output differs')
        path.write_bytes(b'NOT AN INDEX\n')
        result = native(['perl', 'tools/update_task_tree_index.pl', '--tree', tree], view, environment)
        require(result.returncode == 0 and not result.stderr and path.read_bytes() == expected[tree],
                'updater depends on its old output')
        require(not list(path.parent.glob(path.name + '.task-tree-update.*')), 'atomic temporary residue')
        regenerated.append(dict(tree=tree, bytes=len(expected[tree]), sha256=digest(expected[tree])))

    spec = importlib.util.spec_from_file_location('task_index_under_test', ROOT / 'tools/task_tree_index.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    output = view / 'docs/tasks/unsafe.index.jsonl'
    sentinel = view / 'sentinel'
    sentinel.write_bytes(b'authored fixture sentinel\n')
    sentinel_before = sentinel.read_bytes()
    publication_controls = []
    for kind in ('symlink', 'hardlink'):
        if kind == 'symlink':
            output.symlink_to(sentinel)
        else:
            os.link(sentinel, output)
        try:
            module.publish(view, output.relative_to(view).as_posix(), b'generated\n')
        except (ValueError, OSError):
            publication_controls.append(kind)
        else:
            raise ValueError('unsafe output was overwritten: ' + kind)
        require(sentinel.read_bytes() == sentinel_before, 'sentinel changed')
        output.unlink()
    collision = output.with_name(output.name + '.task-tree-update.fixed')
    collision.write_bytes(b'pre-existing fixture\n')
    original_token = module.secrets.token_hex
    module.secrets.token_hex = lambda _: 'fixed'
    try:
        try:
            module.publish(view, output.relative_to(view).as_posix(), b'generated\n')
        except FileExistsError:
            publication_controls.append('temporary collision')
        else:
            raise ValueError('temporary collision was accepted')
        require(collision.read_bytes() == b'pre-existing fixture\n' and not output.exists(),
                'pre-existing collision file was removed')
    finally:
        module.secrets.token_hex = original_token
    for name, identity in witness.items():
        require((digest((view / name).read_bytes()), stat.S_IMODE((view / name).stat().st_mode)) == identity,
                'authored fixture source changed')
        require((digest((ROOT / name).read_bytes()), stat.S_IMODE((ROOT / name).stat().st_mode)) == identity,
                'real authored source changed')
    require(digest(index.read_bytes()) == index_before, 'real index changed')
    print(json.dumps(dict(result='PASS', base=BASE, controls=controls, regenerated=regenerated,
        unsafe_publication_refusals=publication_controls, authored_witnesses=len(witness),
        real_index_unchanged=True, view=view.relative_to(ROOT).as_posix(),
        producer_sha256=digest(Path(__file__).read_bytes()),
        current_generator_sha256=digest((ROOT / 'tools/task_tree_index.py').read_bytes())),
        indent=2, sort_keys=True))


if __name__ == '__main__':
    main()
