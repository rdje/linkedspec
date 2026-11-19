"""Observe one real regression invocation and its managed-run disposition.

Native reports/logs and fault shims stay ignored on this volume. No old view is
removed here; explicit retained-failure purge uses an isolated owned namespace.
"""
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

ROOT = Path(__file__).resolve().parents[3]
DATA = Path('.linkedspec-data/repo-hygiene24-2026-11-18')
LEGACY = Path('.linkedspec-data/scratch/history-rollover-eof')
SOURCE = Path('tools/test_document_history_rollover.py')
ACTIVATION = '288a450e13dc27457a56e2d901aca2aace7722e4'


def require(ok, message):
    if not ok:
        raise ValueError(message)


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def directory(relative):
    require(not relative.is_absolute() and '..' not in relative.parts, 'unsafe directory')
    current = ROOT
    for name in relative.parts:
        current /= name
        row = current.lstat()
        require(stat.S_ISDIR(row.st_mode) and row.st_dev == ROOT.stat().st_dev
                and row.st_uid == os.getuid() and not os.path.lexists(current / '.git'), 'unsafe directory boundary')
    return current


def mkdir(relative):
    current = ROOT
    for name in relative.parts:
        current /= name
        if not os.path.lexists(current):
            current.mkdir(mode=0o700)
        directory(current.relative_to(ROOT))
    return current


def write(relative, raw):
    directory(relative.parent)
    with (ROOT / relative).open('xb') as stream:
        stream.write(raw)
        stream.flush()
        os.fsync(stream.fileno())


def save(relative, value):
    write(relative, (json.dumps(value, sort_keys=True, indent=2) + '\n').encode())


def legacy_names():
    if not os.path.lexists(ROOT / LEGACY):
        directory(LEGACY.parent)
        return set()
    return {path.name for path in directory(LEGACY).iterdir()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--kind', choices=('before', 'after', 'failure', 'retained'), required=True)
    parser.add_argument('--case', required=True)
    args = parser.parse_args()
    require(re.fullmatch(r'[a-z0-9-]+', args.case) is not None, 'unsafe case label')
    os.chdir(ROOT)
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use project-data wrapper')
    require(subprocess.check_output(['git', 'rev-parse', 'HEAD']).decode().strip() == ACTIVATION, 'activation moved')
    original = subprocess.check_output(['git', 'show', ACTIVATION + ':' + SOURCE.as_posix()])
    current = (ROOT / SOURCE).read_bytes()
    if args.kind == 'before':
        require(current == original, 'before producer is not the exact committed source')
    mkdir(DATA)
    case = DATA / args.case
    require(not os.path.lexists(ROOT / case), 'existing case; inspect before retry')
    mkdir(case)
    legacy_before = legacy_names()
    environment = os.environ.copy()
    for name in ('LINKEDSPEC_RUN_ACTIVE', 'LINKEDSPEC_RUN_DIR', 'LINKEDSPEC_RUN_TOKEN', 'LINKEDSPEC_CHECKOUT_ID'):
        environment.pop(name, None)
    scratch = case / 'isolated-scratch'
    mkdir(scratch)
    environment['LINKEDSPEC_SCRATCH_ROOT'] = str(ROOT / scratch)
    environment['LINKEDSPEC_FAILED_RUN_POLICY'] = 'retain' if args.kind == 'retained' else 'delete'
    if args.kind in ('failure', 'retained'):
        fake_bin = case / 'fault-bin'
        mkdir(fake_bin)
        script = b'''#!/usr/bin/env python3
import os,sys
args=sys.argv[1:]
command=args[2] if len(args)>2 and args[0]=='-C' else args[0] if args else ''
if command=='diff' and '--no-index' in args:
    sys.stderr.write('owned post-fixture command failure control\\n')
    raise SystemExit(3)
if command not in ('show','rev-parse','version','--version'):
    raise SystemExit('fault shim permits only public source reads')
os.execv(os.environ['LINKEDSPEC_CONTROL_REAL_GIT'], ['git', *args])
'''
        write(fake_bin / 'git', script)
        (ROOT / fake_bin / 'git').chmod(0o700)
        actual_git = shutil.which('git')
        require(actual_git is not None, 'native Git missing')
        environment['LINKEDSPEC_CONTROL_REAL_GIT'] = actual_git
        environment['PATH'] = str(ROOT / fake_bin) + os.pathsep + environment['PATH']
    report, pointer = case / 'report.json', case / 'run-path.txt'
    command = ['bash', 'tools/project_data_run.sh', 'bash', 'docs/checkpoints/REPO-HYGIENE.24/launch.sh',
               report.as_posix(), pointer.as_posix()]
    save(case / 'before.json', dict(activation=ACTIVATION, source_sha256=sha(current),
         runner_sha256=sha(Path(__file__).read_bytes()), legacy_names=sorted(legacy_before), command=command,
         kind=args.kind, scratch=scratch.as_posix()))
    with (ROOT / case / 'stdout.txt').open('xb') as out, (ROOT / case / 'stderr.txt').open('xb') as err:
        result = subprocess.run(command, cwd=ROOT, env=environment, stdout=out, stderr=err)
    require((ROOT / SOURCE).read_bytes() == current, 'producer changed during invocation')
    expected_exit = 1 if args.kind in ('failure', 'retained') else 0
    require(result.returncode == expected_exit, 'unexpected native exit; inspect channels')
    run = Path((ROOT / pointer).read_text().strip())
    require(not run.is_absolute() and '..' not in run.parts and run.is_relative_to(scratch), 'unsafe run pointer')
    actual_report = json.loads((ROOT / report).read_bytes())
    require(actual_report['complete'] is True and actual_report['instrument_sha256'] == sha(current), 'report/source identity')
    healthy = all(row['ok'] for row in actual_report['results'])
    require(healthy == (expected_exit == 0), 'report/native result mismatch')
    legacy_after = legacy_names()
    created = sorted(legacy_after - legacy_before)
    removed = sorted(legacy_before - legacy_after)
    require(not removed, 'preexisting legacy view disappeared')
    if args.kind == 'before':
        require(len(created) == 1, 'old producer did not exhibit the named leak')
    else:
        require(not created, 'new producer still creates legacy views')
    retained = os.path.lexists(ROOT / run)
    require(retained == (args.kind == 'retained'), 'managed lifetime mismatch')
    report_hash = sha((ROOT / report).read_bytes())
    if retained:
        directory(run)
        marker = ROOT / run / '.linkedspec-run'
        require(marker.is_file() and not marker.is_symlink(), 'retained run marker missing')
        run_parent = directory(run.parent)
        require([path.name for path in run_parent.iterdir()] == [run.name], 'unrelated run in isolated purge namespace')
        purge = subprocess.run(['bash', 'tools/project_data_run.sh', '--purge-failed'], cwd=ROOT,
                               env=environment, capture_output=True)
        write(case / 'purge-stdout.txt', purge.stdout)
        write(case / 'purge-stderr.txt', purge.stderr)
        require(purge.returncode == 0 and not os.path.lexists(ROOT / run), 'isolated owned purge failed')
    require(sha((ROOT / report).read_bytes()) == report_hash, 'explicit report lost/changed after lifetime cleanup')
    observation = dict(kind=args.kind, exit=result.returncode, semantic_results=actual_report['results'],
        report_sha256=report_hash, report_bytes=(ROOT / report).stat().st_size, report_preserved=True,
        created_legacy=created, removed_legacy=removed, run=run.as_posix(), run_retained_before_purge=retained,
        run_absent_at_end=not os.path.lexists(ROOT / run), source_sha256=sha(current))
    save(case / 'result.json', observation)
    print(json.dumps({key: value for key, value in observation.items() if key != 'semantic_results'}, sort_keys=True))


if __name__ == '__main__':
    main()
