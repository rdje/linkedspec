"""Exercise real historical publication readers in a small managed fixture."""
import argparse
import gzip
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
READER = Path('docs/checkpoints/lua-transitive-selection-2026-11-17/review_publication.py')
ORIGINAL = '3e04f0830abb0338542027d7bf2d2634c34596e7'
ORIGINAL_SHA = '88d58986b97523f93f07cb289ee94117a81fca57df131cf9b398fbcbedf0db9c'
PRIMITIVES = Path('docs/checkpoints/generated-monitor-telemetry45-2026-11-19/audit.py')


def require(value, message):
    if not value:
        raise ValueError(message)


def helper():
    spec = importlib.util.spec_from_file_location('availability_primitives', ROOT / PRIMITIVES)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def fixture(directory, names):
    directory.mkdir()
    relative = directory.relative_to(ROOT)
    name = (relative / 'commands/qualified-stdout.gz').as_posix()
    body = b'authored synthetic publication fixture\n'
    info = tarfile.TarInfo(name)
    info.size, info.mode = len(body), 0o644
    with tarfile.open(directory / 'publication-before.tar.gz', 'w:gz') as archive:
        archive.addfile(info, io.BytesIO(body))
    identities = {name: dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=0o644)}
    (directory / 'publication-before-identities.json').write_text(json.dumps(identities))
    (directory / 'publication-bindings.json').write_text(json.dumps([dict(mode='historical')]))
    log = b'authored synthetic log fixture\n'
    (directory / 'fixture-log.gz').write_bytes(gzip.compress(log))
    (directory / 'log-copies.json').write_text(json.dumps([dict(
        target=(relative / 'fixture-log.gz').as_posix(), bytes=len(log),
        sha256=hashlib.sha256(log).hexdigest())]))
    telemetry(directory, names)


def telemetry(directory, names):
    output = directory / 'telemetry'
    output.mkdir(exist_ok=True)
    rows = []
    for name in sorted(names):
        body = ('authored synthetic telemetry:' + name + '\n').encode()
        path = output / name
        path.write_bytes(body)
        path.chmod(0o644)
        rows.append(dict(source='.linkedspec-data/push-monitor/20261117T014942.580797Z/' + name,
            target=path.relative_to(ROOT).as_posix(), bytes=len(body),
            sha256=hashlib.sha256(body).hexdigest(), mode=0o644))
    (directory / 'telemetry-copies.json').write_text(json.dumps(rows, indent=2) + '\n')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--old-only', action='store_true')
    args = parser.parse_args()
    os.chdir(ROOT)
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed wrapper')
    h = helper()
    monitor = h.monitor()
    run = monitor.managed_run()
    names = frozenset(name for name in h.NAMES if name != 'pack-stderr.log'
                      and not name.startswith(('objects-', 'object-metadata-')))
    require(len(names) == 52, 'independent publisher profile changed')
    directory = run / 'publication-availability'
    fixture(directory, names)
    old = h.git('show', ORIGINAL + ':' + READER.as_posix())
    require(hashlib.sha256(old).hexdigest() == ORIGINAL_SHA, 'original reader source changed')
    current = h.read(READER)[0]
    for name, body in (('old.py', old), ('current.py', current)):
        (directory / name).write_bytes(body)
    observations = []

    def invoke(label, program, arguments=(), code=0, result=None, error=None):
        observed = subprocess.run([sys.executable, '-P', str(directory / program), *arguments],
                                  cwd=ROOT, capture_output=True)
        require(observed.returncode == code, label + ': unexpected exit ' +
                str(observed.returncode) + ': ' + observed.stderr.decode())
        parsed = None
        if code == 0:
            require(not observed.stderr, label + ': unexpected stderr')
            parsed = json.loads(observed.stdout)
            require(parsed['result'] == result, label + ': wrong result')
        if error:
            require(error.lower() in observed.stderr.decode().lower(), label + ': unrelated refusal')
        observations.append(dict(label=label, exit=observed.returncode,
                                 result=None if parsed is None else parsed['result']))
        return observed.stdout, parsed

    old_healthy, _ = invoke('old healthy', 'old.py', result='PASS')
    if not args.old_only:
        healthy, _ = invoke('current healthy', 'current.py', result='PASS')
        require(healthy == old_healthy, 'healthy default output changed')
    (directory / 'telemetry-copies.json').write_text('[]\n')
    invoke('old accepts empty manifest', 'old.py', result='PASS')
    if not args.old_only:
        invoke('current refuses empty manifest', 'current.py', code=1, error='telemetry population')
        invoke('option cannot hide empty manifest', 'current.py', ('--allow-unavailable-telemetry',),
               code=1, error='telemetry population')
    telemetry(directory, names)
    duplicate = json.loads((directory / 'telemetry-copies.json').read_bytes())
    duplicate[-1] = dict(duplicate[0])
    (directory / 'telemetry-copies.json').write_text(json.dumps(duplicate))
    invoke('old accepts duplicate target', 'old.py', result='PASS')
    if not args.old_only:
        invoke('option cannot hide duplicate target', 'current.py', ('--allow-unavailable-telemetry',),
               code=1, error='telemetry population')
    if args.old_only:
        print(json.dumps(dict(result='PASS', old_empty_manifest_false_success=True,
            old_duplicate_target_false_success=True,
            controls=observations, original_source_sha256=ORIGINAL_SHA,
            run=run.relative_to(ROOT).as_posix(),
            limits='Native original-reader counterexample in an authored synthetic fixture; no original observation replay.')))
        return
    telemetry(directory, names)
    (directory / 'telemetry-copies.json').unlink()
    invoke('present copies without manifest', 'current.py', ('--allow-unavailable-telemetry',),
           code=2, error='incomplete historical telemetry')
    shutil.rmtree(directory / 'telemetry')  # Only this freshly created fixture subtree.
    invoke('old missing outputs', 'old.py', code=1, error='FileNotFoundError')
    invoke('current strict missing outputs', 'current.py', code=2,
           error='historical telemetry unavailable')
    _, partial = invoke('explicit unavailable outputs', 'current.py',
        ('--allow-unavailable-telemetry',), result='PARTIAL')
    require(partial['unavailable_outputs'] == [
        (directory / 'telemetry-copies.json').relative_to(ROOT).as_posix(),
        (directory / 'telemetry').relative_to(ROOT).as_posix()], 'unavailable population changed')
    telemetry(directory, names)
    healthy_option, _ = invoke('available outputs with option', 'current.py',
        ('--allow-unavailable-telemetry',), result='PASS')
    require(healthy_option == old_healthy, 'available option output changed')
    selected = directory / 'telemetry' / sorted(names)[0]
    selected.write_bytes(b'corrupt fixture payload\n')
    invoke('option cannot hide corrupted copy', 'current.py', ('--allow-unavailable-telemetry',),
           code=1, error='AssertionError')
    selected.unlink()
    invoke('option cannot hide missing copy', 'current.py', ('--allow-unavailable-telemetry',),
           code=1, error='FileNotFoundError')
    print(json.dumps(dict(result='PASS', healthy_default_exact=True, controls=observations,
        original_source_sha256=ORIGINAL_SHA, current_source_sha256=hashlib.sha256(current).hexdigest(),
        run=run.relative_to(ROOT).as_posix(),
        limits='Actual old/current reader entrypoints in a small authored fixture; no original native/OS/input-custody replay.')))


if __name__ == '__main__':
    main()
