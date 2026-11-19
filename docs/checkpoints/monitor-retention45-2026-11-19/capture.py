"""Observe a real public monitor call and managed drain in an isolated run namespace."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import stat
import subprocess

ROOT = Path(__file__).resolve().parents[3]
DATA = Path('.linkedspec-data/monitor-retention45-2026-11-19')
PRODUCER = Path('docs/checkpoints/publication-size-monitor-2026-11-12/measure.py')
LEGACY = Path('.linkedspec-data/push-monitor')
LATEST = Path('.linkedspec-data/push-monitor-v2')


def require(ok, message):
    if not ok:
        raise ValueError(message)


def directory(relative):
    require(not relative.is_absolute() and '..' not in relative.parts, 'noncanonical directory')
    current = ROOT
    for name in relative.parts:
        current /= name
        row = current.lstat()
        require(stat.S_ISDIR(row.st_mode) and row.st_uid == os.getuid()
                and row.st_dev == ROOT.stat().st_dev and not os.path.lexists(current / '.git'), 'directory boundary')
    return current


def save(path, raw):
    directory(path.parent)
    with (ROOT / path).open('xb') as stream:
        stream.write(raw)
        stream.flush()
        os.fsync(stream.fileno())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--case', required=True)
    parser.add_argument('--retain-pack', action='store_true')
    args = parser.parse_args()
    require(re.fullmatch('[a-z0-9-]+', args.case), 'unsafe case')
    os.chdir(ROOT)
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed wrapper')
    baseline = json.loads((ROOT / DATA / 'result.json').read_bytes())
    require(subprocess.check_output(['git', 'rev-parse', 'HEAD']).decode().strip() == baseline['head'], 'activation moved')
    case = DATA / args.case
    directory(DATA)
    require(not os.path.lexists(ROOT / case), 'existing case; inspect before retry')
    (ROOT / case).mkdir(mode=0o700)
    scratch = case / 'isolated-scratch'
    (ROOT / scratch).mkdir(mode=0o700)
    environment = os.environ.copy()
    for name in ('LINKEDSPEC_RUN_ACTIVE', 'LINKEDSPEC_RUN_DIR', 'LINKEDSPEC_RUN_TOKEN', 'LINKEDSPEC_CHECKOUT_ID'):
        environment.pop(name, None)
    environment['LINKEDSPEC_SCRATCH_ROOT'] = str(ROOT / scratch)
    environment['LINKEDSPEC_FAILED_RUN_POLICY'] = 'delete'
    before = {path.name for path in directory(LEGACY).iterdir()}
    source_hash = hashlib.sha256((ROOT / PRODUCER).read_bytes()).hexdigest()
    command = ['bash', 'tools/project_data_run.sh', 'bash',
               'docs/checkpoints/monitor-retention45-2026-11-19/launch.sh', (case / 'run.txt').as_posix()]
    if args.retain_pack:
        command.append('--retain-pack')
    save(case / 'before.json', (json.dumps(dict(command=command, legacy_names=sorted(before),
         source_sha256=source_hash), sort_keys=True) + '\n').encode())
    actual = subprocess.run(command, cwd=ROOT, env=environment, capture_output=True)
    save(case / 'stdout.json', actual.stdout)
    save(case / 'stderr.txt', actual.stderr)
    save(case / 'exit.txt', (str(actual.returncode) + '\n').encode())
    require(actual.returncode == 0 and not actual.stderr, 'public monitor failed; inspect channels')
    report = json.loads(actual.stdout)
    require(hashlib.sha256((ROOT / PRODUCER).read_bytes()).hexdigest() == source_hash, 'producer changed')
    run = Path((ROOT / case / 'run.txt').read_text().strip())
    require(not run.is_absolute() and '..' not in run.parts and run.is_relative_to(scratch)
            and not os.path.lexists(ROOT / run), 'managed run survived drain')
    for key, value in [('estimated_non_thin_pack_bytes', baseline['pack_bytes']), ('pack_sha256', baseline['pack_sha256']),
                       ('head', baseline['head']), ('ahead', baseline['ahead'])]:
        require(report[key] == value, 'native baseline differs: ' + key)
    require(report['raw_pack_retained'] is args.retain_pack and report['diagnostics_retained'] is args.retain_pack,
            'retention flags differ')
    after = {path.name for path in directory(LEGACY).iterdir()}
    require(not before - after, 'old monitor output removed')
    if args.retain_pack:
        evidence = Path(report['evidence'])
        require(evidence.parent == LEGACY and after - before == {evidence.name}, 'retained capture membership')
        directory(evidence)
        pack = ROOT / report['raw_pack_path']
        info = pack.lstat()
        require(stat.S_ISREG(info.st_mode) and info.st_nlink == 1 and info.st_dev == ROOT.stat().st_dev,
                'unsafe retained pack')
        digest = hashlib.sha256()
        with pack.open('rb') as stream:
            while chunk := stream.read(1024 * 1024):
                digest.update(chunk)
        require(info.st_size == baseline['pack_bytes'] and digest.hexdigest() == baseline['pack_sha256'],
                'retained raw payload differs')
    else:
        require(after == before and report['raw_pack_path'] is None and report['evidence'] == LATEST.as_posix(),
                'default accumulated a raw capture')
    require(json.loads((directory(LATEST) / 'latest.json').read_bytes()) == report, 'latest receipt differs')
    require({path.name for path in (ROOT / LATEST).iterdir()} == {'.monitor-schema', '.publish-lock', 'latest.json'},
            'latest store grew beyond its three files')
    result = dict(result='PASS', retained=args.retain_pack, pack_bytes=baseline['pack_bytes'],
                  pack_sha256=baseline['pack_sha256'], latest_files=3, run_absent=True,
                  created_legacy=sorted(after - before), old_outputs_preserved=True, source_sha256=source_hash)
    save(case / 'result.json', (json.dumps(result, indent=2, sort_keys=True) + '\n').encode())
    print(json.dumps(result, sort_keys=True))


if __name__ == '__main__':
    main()
