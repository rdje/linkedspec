"""Consume the reviewed Git-source declaration; keep all proof output ignored."""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import shutil
import stat
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[3]
OWNER = 'GENERATED-TASK-INDEX.0'
TREE = 'JULIA-STARTUP-READING'
DECLARATION = Path('docs/history/task-narrative-epochs') / (OWNER + '.json')
ENV = dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1', GIT_NO_REPLACE_OBJECTS='1')
sys.path.insert(0, str(ROOT / 'tools'))
import task_narrative as subject

spec = importlib.util.spec_from_file_location(
    'verification_field_oracle', ROOT / 'docs/checkpoints/task-capacity44-fields-2026-11-18/oracle.py')
oracle = importlib.util.module_from_spec(spec)
spec.loader.exec_module(oracle)


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def temporary_root():
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed wrapper')
    path = Path(os.environ['TMPDIR']).resolve()
    require(path.is_relative_to(ROOT) and path.stat().st_dev == ROOT.stat().st_dev,
            'temporary storage must stay on the repository volume')
    return path


def native(argv):
    return subprocess.run(argv, cwd=ROOT, env=ENV, capture_output=True)


def projection():
    declaration = (ROOT / DECLARATION).read_bytes()
    row, before = subject.epoch_source(OWNER)
    require(row['tree'] == TREE, 'unreviewed source tree')
    prefix, old, tail = oracle.split(before)
    require(subject.nodes(before) == (prefix, old), 'independent source boundaries')
    rendered = {}
    for key, body in old.items():
        candidate = body
        if key in row['selected']:
            subject.compact_epoch(body, TREE, key, OWNER)  # Existing source preconditions only.
            value = subject.fields(body).get('Verification')
            span = oracle.verification_span(body)
            require(value and span and body[span[0]:span[1]] == value and body.count(value) == 1,
                    'ambiguous Verification interval')
            require(not re.search(rb'^\s*- ID:', value, re.M), 'nested definitions in narrative')
            candidate = body[:span[0]] + body[span[1]:] + subject.epoch_pointer(TREE, key, OWNER)
        rendered[key] = candidate
    after = prefix + b''.join(rendered.values()) + tail
    report = oracle.verify(before, after, TREE, OWNER, row['selected'])
    require(report['renewed_bytes'] > 30000, 'insufficient qualified capacity')
    return row, declaration, before, after, old, rendered, report


def preservation_controls(row, before, after, old, rendered):
    prefix, _, tail = oracle.split(before)
    selected = row['selected']
    controls = []

    def refuses(label, candidate):
        require(candidate != after, 'ineffective preservation control')
        try:
            oracle.verify(before, candidate, TREE, OWNER, selected)
        except AssertionError as error:
            controls.append(dict(control=label, refusal=str(error)))
        else:
            raise ValueError('surviving preservation fault: ' + label)

    generic = prefix + b''.join(subject.compact_epoch(body, TREE, key, OWNER)
                               if key in selected else body for key, body in old.items()) + tail
    refuses('actual generic projector loses operative bytes', generic)
    scope_key = next(key for key in selected if b'  Scope:' in old[key])
    for label, marker in (('Scope', b'  Scope:'), ('Goal', b'  Goal:')):
        changed = rendered[scope_key].replace(marker, marker + b' CHANGED', 1)
        refuses(label, after.replace(rendered[scope_key], changed, 1))
    reading = next((key for key in selected if b'  Reading evidence:' in old[key]), None)
    if reading:
        changed = rendered[reading].replace(b'  Reading evidence:', b'  Reading evidence: CHANGED', 1)
        refuses('reading evidence', after.replace(rendered[reading], changed, 1))
    unselected = next(key for key in old if key not in selected)
    refuses('unselected body', after.replace(old[unselected], old[unselected] + b'  Unexpected: change\n', 1))
    first = selected[0]
    refuses('missing epoch pointer', after.replace(subject.epoch_pointer(TREE, first, OWNER), b'', 1))
    refuses('missing selected ID', after.replace(rendered[first], b'', 1))
    refuses('complete prefix', b'CHANGED\n' + after)
    refuses('complete frontier/tail', after + b'CHANGED\n')
    return controls


def consumer(view):
    require(not view.is_absolute() and '..' not in view.parts, 'unsafe view argument')
    work = (ROOT / view).resolve()
    require(work.is_relative_to(temporary_root()) and work.is_dir(), 'view is outside this leased run')
    calls = []

    def read_only_git(*arguments):
        require(arguments and arguments[0] in ('merge-base', 'rev-parse', 'cat-file', 'ls-tree', 'show'),
                'unexpected Git operation')
        calls.append(arguments[0])
        return subprocess.check_output(['git', '-C', str(ROOT), *arguments], env=ENV,
                                       stderr=subprocess.PIPE)

    subject.ROOT = work
    subject.git = read_only_git
    count = subject.verify_epochs()
    print(json.dumps(dict(result='PASS', selections=count, git_root='.', git_reads=len(calls))))


def private_qualification(row, declaration, before, after):
    work = temporary_root() / 'task-capacity-view'
    work.mkdir()
    inputs = sorted(set((ROOT / 'docs/tasks').glob('*.md')) |
                    set((ROOT / 'docs/tasks').glob('*.index.jsonl')) |
                    set((ROOT / subject.EPOCH_DIRECTORY).glob('*.json')))
    for path in inputs:
        relative = path.relative_to(ROOT)
        subject.epoch_local_file(relative.as_posix())
        require(not path.is_symlink() and path.stat().st_dev == ROOT.stat().st_dev, 'unsafe fixture input')
        destination = work / relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(path, destination)
    source = work / row['source_path']
    manifest = work / DECLARATION
    command = [sys.executable, '-P', str(Path(__file__).resolve()), 'consumer',
               '--view', work.relative_to(ROOT).as_posix()]
    source.write_bytes(before)
    manifest.unlink()  # Only this generated private copy, never the authored declaration.
    baseline = native(command)
    require(baseline.returncode == 0 and not baseline.stderr, 'private baseline refused')
    baseline_report = json.loads(baseline.stdout)
    manifest.write_bytes(declaration)
    source.write_bytes(after)
    healthy = native(command)
    require(healthy.returncode == 0 and not healthy.stderr, 'private proposal refused')
    healthy_report = json.loads(healthy.stdout)
    require(healthy_report['selections'] == baseline_report['selections'] + len(row['selected']),
            'native selection delta')

    native_controls = []
    bad = dict(row, sha256='0' * 64)
    manifest.write_bytes(subject.canonical(bad))
    rejected = native(command)
    require(rejected.returncode == 1 and b'epoch source identity' in rejected.stderr,
            'source pin control did not reject specifically')
    native_controls.append('source SHA256 pin')
    manifest.write_bytes(declaration)
    first = row['selected'][0]
    selected_body = subject.nodes(after)[1][first]
    changed = after.replace(selected_body, selected_body.replace(b'  Goal:', b'  Goal: CHANGED', 1), 1)
    require(changed != after, 'ineffective native Goal fault')
    source.write_bytes(changed)
    rejected = native(command)
    require(rejected.returncode == 1 and b'epoch current contract changed' in rejected.stderr,
            'native current contract control did not reject specifically')
    native_controls.append('current Goal')
    source.write_bytes(after)
    restored = native(command)
    require(restored.returncode == 0 and not restored.stderr
            and json.loads(restored.stdout) == healthy_report, 'native healthy restoration')
    return dict(baseline=baseline_report, proposal=healthy_report, controls=native_controls,
                restored=True, view=work.relative_to(ROOT).as_posix())


def apply_source(row, declaration, before, after):
    target = subject.epoch_local_file(row['source_path'])
    descriptor = os.open(target, os.O_RDONLY | os.O_NOFOLLOW)
    with os.fdopen(descriptor, 'rb') as stream:
        start = os.fstat(stream.fileno())
        require(stat.S_ISREG(start.st_mode) and start.st_uid == os.getuid()
                and start.st_dev == ROOT.stat().st_dev, 'unsafe authored source')
        current = stream.read()
        end = os.fstat(stream.fileno())
    fields = ('st_mode', 'st_dev', 'st_ino', 'st_size', 'st_mtime_ns', 'st_ctime_ns')
    require(all(getattr(start, key) == getattr(end, key) for key in fields), 'source changed during read')
    require(current in (before, after), 'current source differs from reviewed states')
    require((ROOT / DECLARATION).read_bytes() == declaration, 'authored declaration changed')
    if current == after:
        return False
    temporary = temporary_root() / 'authored-task-projection.md'
    with temporary.open('xb') as stream:
        stream.write(after)
        stream.flush()
        os.fsync(stream.fileno())
    os.chmod(temporary, stat.S_IMODE(start.st_mode))
    named = target.lstat()
    require(all(getattr(start, key) == getattr(named, key) for key in fields), 'source changed before replacement')
    os.replace(temporary, target)
    require(target.read_bytes() == after and stat.S_IMODE(target.stat().st_mode) == stat.S_IMODE(start.st_mode),
            'authored projection differs')
    return True


def public_queries(row, before, old):
    prefix = ['bash', 'tools/run_python_project_data.sh', 'tools/read_task_narrative.py',
              '--tree', TREE, '--epoch', OWNER]
    whole = native(prefix + ['--all'])
    require(whole.returncode == 0 and not whole.stderr and whole.stdout == before, 'whole public source query')
    for key in row['selected']:
        child = native(prefix + ['--id', key])
        require(child.returncode == 0 and not child.stderr and child.stdout == old[key],
                'selected original-node public query')
    check = native(['bash', 'tools/run_python_project_data.sh', 'tools/check_task_narrative.py'])
    require(check.returncode == 0 and not check.stderr, 'native task narrative validation')
    return dict(original_node_queries=len(row['selected']), whole_source_exact=True,
                native_check=check.stdout.decode().strip())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode', choices=('qualify', 'apply', 'review', 'consumer'))
    parser.add_argument('--view', type=Path)
    args = parser.parse_args()
    os.chdir(ROOT)
    temporary_root()
    if args.mode == 'consumer':
        require(args.view is not None, 'consumer requires a leased private view')
        consumer(args.view)
        return
    require(args.view is None, 'view is internal to consumer')
    type_paths = [Path('docs/tasks/TYPE-REFERENCE-BOOK.index.jsonl')] + [
        Path('docs/tasks/TYPE-REFERENCE-BOOK.' + kind + '.md') for kind in subject.PARTS]
    type_before = {path: (path.read_bytes(), stat.S_IMODE(path.stat().st_mode)) for path in type_paths}
    row, declaration, before, after, old, rendered, report = projection()
    require((ROOT / row['source_path']).read_bytes() in (before, after), 'unexpected current source')
    report.update(result='PASS', source_commit=row['source_commit'], source_blob=row['source_blob'],
                  declaration_sha256=digest(declaration), producer_sha256=digest(Path(__file__).read_bytes()))
    if args.mode in ('qualify', 'apply'):
        report['preservation_controls'] = preservation_controls(row, before, after, old, rendered)
        report['native_private'] = private_qualification(row, declaration, before, after)
    if args.mode == 'apply':
        report['source_changed'] = apply_source(row, declaration, before, after)
        report['public'] = public_queries(row, before, old)
    elif args.mode == 'review':
        require((ROOT / row['source_path']).read_bytes() == after, 'projection not applied')
        report['public'] = public_queries(row, before, old)
    require(all((path.read_bytes(), stat.S_IMODE(path.stat().st_mode)) == value
                for path, value in type_before.items()), 'TYPE parts/index changed')
    report['type_parts_and_index_unchanged'] = True
    print(json.dumps(report, indent=2, sort_keys=True))


if __name__ == '__main__':
    try:
        main()
    except (AssertionError, ValueError, OSError, subprocess.CalledProcessError) as error:
        print(str(error), file=sys.stderr)
        raise SystemExit(1)
