"""Abruptly exit an owned publisher before rename; inspect only its private store."""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[3]
DATA = ROOT / '.linkedspec-data/monitor-retention45-2026-11-19'
PRODUCER = ROOT / 'docs/checkpoints/publication-size-monitor-2026-11-12/measure.py'
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--case', required=True)
parser.add_argument('--child', action='store_true')
parser.add_argument('--expected-temporaries', type=int, choices=(0, 1), required=True)
args = parser.parse_args()
if not re.fullmatch('[a-z0-9-]+', args.case):
    raise ValueError('unsafe case')
os.chdir(ROOT)
spec = importlib.util.spec_from_file_location('crash_monitor_publisher', PRODUCER)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
case = DATA / args.case
report = json.loads((ROOT / '.linkedspec-data/generated-artifact-repair/monitor-retention45-default1.json').read_bytes())
if args.child:
    latest = m.Latest((case / 'store').relative_to(ROOT))
    latest.publish(report)
    def abrupt_exit(*arguments, **keywords):
        os._exit(71)
    m.os.replace = abrupt_exit
    latest.publish(dict(report, private_crash_probe='No new Git measurement is claimed.'))
    raise ValueError('abrupt exit did not occur')
m.directory(DATA.relative_to(ROOT))
m.require(not os.path.lexists(case), 'existing crash case; inspect before retry')
case.mkdir(mode=0o700)
scratch = case / 'isolated-scratch'
scratch.mkdir(mode=0o700)
environment = os.environ.copy()
for name in ('LINKEDSPEC_RUN_ACTIVE', 'LINKEDSPEC_RUN_DIR', 'LINKEDSPEC_RUN_TOKEN', 'LINKEDSPEC_CHECKOUT_ID'):
    environment.pop(name, None)
environment['LINKEDSPEC_SCRATCH_ROOT'] = str(scratch)
environment['LINKEDSPEC_FAILED_RUN_POLICY'] = 'delete'
source_hash = hashlib.sha256(PRODUCER.read_bytes()).hexdigest()
command = ['bash', 'tools/run_python_project_data.sh', Path(__file__).relative_to(ROOT).as_posix(),
           '--case', args.case, '--expected-temporaries', str(args.expected_temporaries), '--child']
actual = subprocess.run(command, cwd=ROOT, env=environment, capture_output=True)
for name, body in [('stdout.txt', actual.stdout), ('stderr.txt', actual.stderr),
                   ('exit.txt', (str(actual.returncode) + '\n').encode())]:
    with (case / name).open('xb') as stream:
        stream.write(body)
m.require(actual.returncode == 71, 'wrong native abrupt exit; inspect channels')
m.require(PRODUCER.read_bytes() and hashlib.sha256(PRODUCER.read_bytes()).hexdigest() == source_hash,
          'producer changed during crash control')
m.require(json.loads((case / 'store/latest.json').read_bytes()) == report, 'old complete receipt changed')
names = sorted(path.name for path in (case / 'store').iterdir())
temporary = [name for name in names if name.startswith('.latest-')]
m.require(len(temporary) == args.expected_temporaries, 'unexpected persistent crash residue')
runs = [path for path in scratch.rglob('.linkedspec-run')]
m.require(not runs, 'default failed managed run survived group drain')
result = dict(result='PASS', native_exit=71, old_complete_receipt_preserved=True,
              persistent_temporaries=temporary, store_files=names, managed_run_absent=True,
              source_sha256=source_hash, limits='Owned pre-rename abrupt-exit injection only; no filesystem crash guarantee.')
with (case / 'result.json').open('x') as stream:
    json.dump(result, stream, indent=2, sort_keys=True)
    stream.write('\n')
print(json.dumps(result, sort_keys=True))
