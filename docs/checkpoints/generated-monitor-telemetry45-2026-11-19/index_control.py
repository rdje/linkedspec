"""Force a telemetry output into a private index/worktree, preserving the real index."""
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[3]


def require(ok, message):
    if not ok:
        raise ValueError(message)


def main():
    os.chdir(ROOT)
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed wrapper')
    spec = importlib.util.spec_from_file_location('telemetry_family', Path(__file__).with_name('audit.py'))
    family = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(family)
    run = family.monitor().managed_run()
    scratch = run / 'telemetry-index-control'
    scratch.mkdir()
    git_dir = subprocess.check_output(['git', 'rev-parse', '--absolute-git-dir']).decode().strip()
    index = (ROOT / subprocess.check_output(['git', 'rev-parse', '--git-path', 'index']).decode().strip()).resolve()
    objects = (ROOT / subprocess.check_output(['git', 'rev-parse', '--git-path', 'objects']).decode().strip()).resolve()
    require(index.stat().st_dev == objects.stat().st_dev == ROOT.stat().st_dev, 'Git storage volume')
    before = index.read_bytes()
    alternate = scratch / 'index'
    shutil.copyfile(index, alternate)
    private_objects = scratch / 'objects'
    (private_objects / 'info').mkdir(parents=True)
    relative = os.path.relpath(objects, private_objects)
    require('\n' not in relative, 'unsupported object path')
    (private_objects / 'info/alternates').write_text(relative + '\n')
    view = scratch / 'worktree'
    (view / family.TARGET).mkdir(parents=True)
    output = family.TARGET / 'revisions.txt'
    (view / output).write_bytes(b'regeneratable telemetry fixture\n')
    ignore = subprocess.check_output(['git', 'show', ':.gitignore'])
    rule = ('/' + family.TARGET.as_posix() + '/').encode()
    require(rule in ignore.splitlines(), 'indexed family ignore rule missing')
    (view / '.gitignore').write_bytes(ignore)
    env = dict(os.environ, GIT_DIR=git_dir, GIT_WORK_TREE=str(view), GIT_INDEX_FILE=str(alternate),
               GIT_OBJECT_DIRECTORY=str(private_objects), GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1')
    env.pop('GIT_ALTERNATE_OBJECT_DIRECTORIES', None)

    def git(*args):
        return subprocess.run(['git', *args], cwd=view, env=env, capture_output=True)

    def guard(code):
        result = subprocess.run(['python3', '-P', str(ROOT / 'tools/check_generated_artifacts.py')],
                                cwd=view, env=env, capture_output=True)
        require(result.returncode == code, 'unexpected guard result: ' + result.stderr.decode())
        if code:
            require(output.as_posix().encode() in result.stderr, 'unrelated forced-output rejection')

    try:
        guard(0)
        ignored = git('check-ignore', '--no-index', '-v', '--', output.as_posix())
        require(ignored.returncode == 0 and rule in ignored.stdout, 'family is not actually ignored')
        require(git('add', '--', output.as_posix()).returncode == 1, 'ordinary ignored addition accepted')
        require(git('add', '--force', '--', output.as_posix()).returncode == 0, 'forced addition failed')
        guard(1)
        require(git('update-index', '--force-remove', '--', output.as_posix()).returncode == 0,
                'private removal failed')
        guard(0)
    finally:
        require(index.read_bytes() == before, 'real index changed')
    print(json.dumps(dict(result='PASS', actual_force_add=True, ordinary_add_refused=True,
          guard_exits=[0, 1, 0], real_index_preserved=True, run=run.relative_to(ROOT).as_posix(),
          limits='Private index, object storage and worktree view; no extra Git repository or local telemetry mutation.'),
          sort_keys=True))


if __name__ == '__main__':
    main()
