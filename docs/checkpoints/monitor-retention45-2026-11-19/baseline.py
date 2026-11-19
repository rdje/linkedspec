"""Capture one real legacy monitor call after validating its output ancestors."""
import hashlib
import json
import os
from pathlib import Path
import stat
import subprocess

ROOT = Path(__file__).resolve().parents[3]
DATA = ROOT / '.linkedspec-data/monitor-retention45-2026-11-19'
MONITOR = Path('.linkedspec-data/push-monitor')
PRODUCER = Path('docs/checkpoints/publication-size-monitor-2026-11-12/measure.py')
ACTIVATION = '1c8a64295f27dd8a04abb434159bb40c2b0afe41'


def require(ok, message):
    if not ok:
        raise ValueError(message)


def directory(relative):
    require(not relative.is_absolute() and '..' not in relative.parts, 'noncanonical directory')
    path = ROOT
    for part in relative.parts:
        path /= part
        row = path.lstat()
        require(stat.S_ISDIR(row.st_mode) and row.st_uid == os.getuid()
                and row.st_dev == ROOT.stat().st_dev and not os.path.lexists(path / '.git'),
                'output directory boundary')
    return path


def save(name, raw):
    directory(DATA.relative_to(ROOT))
    with (DATA / name).open('xb') as stream:
        stream.write(raw)
        stream.flush()
        os.fsync(stream.fileno())


def main():
    os.chdir(ROOT)
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use the managed Python wrapper')
    head = subprocess.check_output(['git', 'rev-parse', 'HEAD']).decode().strip()
    require(head == ACTIVATION, 'activation moved')
    directory(MONITOR)
    directory(DATA.parent.relative_to(ROOT))
    require(not os.path.lexists(DATA), 'baseline output already exists')
    DATA.mkdir(mode=0o700)
    before = {path.name for path in (ROOT / MONITOR).iterdir()}
    source = (ROOT / PRODUCER).read_bytes()
    committed = subprocess.check_output(['git', 'show', head + ':' + PRODUCER.as_posix()])
    require(source == committed, 'baseline producer is not the exact Git preimage')
    command = ['bash', 'tools/run_python_project_data.sh', PRODUCER.as_posix()]
    save('before.json', (json.dumps(dict(head=head, source_sha256=hashlib.sha256(source).hexdigest(),
         monitor_names=sorted(before), command=command), sort_keys=True) + '\n').encode())
    result = subprocess.run(command, cwd=ROOT, capture_output=True)
    save('stdout.json', result.stdout)
    save('stderr.txt', result.stderr)
    save('exit.txt', (str(result.returncode) + '\n').encode())
    require((ROOT / PRODUCER).read_bytes() == source, 'producer changed during baseline')
    require(result.returncode == 0 and not result.stderr, 'baseline failed; inspect actual channels')
    report = json.loads(result.stdout)
    path = Path(report['evidence'])
    require(not path.is_absolute() and '..' not in path.parts and path.parent == MONITOR,
            'unexpected generated output path')
    directory(path)
    after = {item.name for item in (ROOT / MONITOR).iterdir()}
    require(after - before == {path.name} and not before - after, 'baseline namespace changed unexpectedly')
    pack = ROOT / path / 'outgoing-estimate.pack'
    row = pack.lstat()
    require(stat.S_ISREG(row.st_mode) and row.st_nlink == 1 and row.st_uid == os.getuid()
            and row.st_dev == ROOT.stat().st_dev, 'unsafe new baseline pack')
    digest = hashlib.sha256()
    with pack.open('rb') as stream:
        while chunk := stream.read(1024 * 1024):
            digest.update(chunk)
    require(row.st_size == report['estimated_non_thin_pack_bytes']
            and digest.hexdigest() == report['pack_sha256'], 'baseline pack identity mismatch')
    observed = dict(result='PASS', head=head, ahead=report['ahead'], evidence=path.as_posix(),
         pack_bytes=row.st_size, pack_sha256=digest.hexdigest(), created_raw_packs=1,
         source_sha256=hashlib.sha256(source).hexdigest(),
         limits='One real dated retained output, not a growth-rate or wire-size projection. Existing outputs unchanged.')
    save('result.json', (json.dumps(observed, sort_keys=True, indent=2) + '\n').encode())
    print(json.dumps(observed, sort_keys=True))


if __name__ == '__main__':
    main()
