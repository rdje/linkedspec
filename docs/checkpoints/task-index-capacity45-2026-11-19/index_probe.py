"""Reproduce the dated TYPE index from authored Git inputs, then test bootstrap."""
import hashlib
import json
import os
from pathlib import Path
import stat
import subprocess

ROOT = Path(__file__).resolve().parents[3]
DECLARATION = ROOT / 'docs/history/task-narrative-epochs/GENERATED-TASK-INDEX.0.json'
TREE = 'TYPE-REFERENCE-BOOK'
ENV = dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1', GIT_NO_REPLACE_OBJECTS='1')


def git(*arguments):
    return subprocess.check_output(['git', '-C', str(ROOT), *arguments], env=ENV)


def main():
    assert os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed wrapper'
    temporary = Path(os.environ['TMPDIR']).resolve()
    assert temporary.is_relative_to(ROOT) and temporary.stat().st_dev == ROOT.stat().st_dev
    revision = json.loads(DECLARATION.read_bytes())['source_commit']
    git('merge-base', '--is-ancestor', revision, 'HEAD')
    real_index = (ROOT / git('rev-parse', '--git-path', 'index').decode().strip()).resolve()
    before_index = hashlib.sha256(real_index.read_bytes()).hexdigest()
    work = temporary / 'index-bootstrap'
    work.mkdir()
    parts = ('overview', 'helpers-01-39', 'helpers-40-59', 'helpers-60plus')
    names = ['tools/update_task_tree_index.pl'] + [
        'docs/tasks/' + TREE + '.' + kind + '.md' for kind in parts]
    bodies, modes = {}, {}
    for name in names:
        header, actual = git('ls-tree', '-z', revision, '--', name)[:-1].split(b'\t')
        mode, kind, blob = header.decode().split()
        assert actual.decode() == name and kind == 'blob' and mode in ('100644', '100755')
        body = git('cat-file', 'blob', blob)
        destination = work / name
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_bytes(body)
        modes[name] = int(mode, 8) & 0o777
        destination.chmod(modes[name])
        bodies[name] = body
    rows = [dict(authority='docs/decisions/0139-approved-archive-reference-contracts.md',
        max_member_bytes=786432, max_member_lines=5000, part_count=4, schema_version=1,
        tree=TREE, type='task_tree_index')]
    for part in parts:
        name = 'docs/tasks/' + TREE + '.' + part + '.md'
        body = bodies[name]
        assert body.endswith(b'\n')
        rows.append(dict(byte_count=len(body), line_count=body.count(b'\n'), mutable=True,
            partition_id=part, path=name, sha256=hashlib.sha256(body).hexdigest(),
            tree=TREE, type='task_tree_part'))
    raw = b''.join((json.dumps(row, sort_keys=True, separators=(',', ':')) + '\n').encode() for row in rows)
    assert len(raw) == 1294 and hashlib.sha256(raw).hexdigest() == '96860cf0a743580f786f678795d918500845ce5a2562cec33acd23114efd7197'
    index = work / ('docs/tasks/' + TREE + '.index.jsonl')
    index.write_bytes(raw)
    command = ['perl', str(work / 'tools/update_task_tree_index.pl'), '--tree', TREE]
    healthy = subprocess.run(command, cwd=ROOT, env=ENV, capture_output=True)
    assert healthy.returncode == 0 and not healthy.stderr and index.read_bytes() == raw
    index.unlink()  # This generated private fixture only.
    missing = subprocess.run(command, cwd=ROOT, env=ENV, capture_output=True)
    assert missing.returncode == 2 and b'cannot read docs/tasks/TYPE-REFERENCE-BOOK.index.jsonl' in missing.stderr
    assert not index.exists()
    assert all((work / name).read_bytes() == body
               and stat.S_IMODE((work / name).stat().st_mode) == modes[name]
               for name, body in bodies.items())
    assert hashlib.sha256(real_index.read_bytes()).hexdigest() == before_index
    print(json.dumps(dict(result='PASS', source_commit=revision, derived_index_bytes=len(raw),
        derived_sha256=hashlib.sha256(raw).hexdigest(), healthy_exit=0, missing_output_exit=2,
        authored_inputs_unchanged=True, real_index_unchanged=True,
        limits='Dated source/refresh contract; no new index workflow or physical disposal.'), sort_keys=True))


if __name__ == '__main__':
    main()
