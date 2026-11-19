"""Pure path/ownership refusals and an exclusive report-write check.

Outside/source destinations are only passed to validators, never writers.
All created fixtures and report bytes live in the declared ignored namespace.
"""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import stat

ROOT = Path(__file__).resolve().parents[3]
producer = ROOT / 'tools/test_document_history_rollover.py'
spec = importlib.util.spec_from_file_location('history_paths', producer)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--final', action='store_true')
args = parser.parse_args()
DATA = ROOT / '.linkedspec-data/repo-hygiene24-2026-11-18' / ('path-controls-final' if args.final else 'path-controls')
if os.path.lexists(DATA):
    raise ValueError('existing path-control output; inspect before retry')
m.project_directory(DATA.parent)
DATA.mkdir(mode=0o700)
readme_hash = hashlib.sha256((ROOT / 'README.md').read_bytes()).hexdigest()
results = []


def denied(label, callback, message):
    try:
        callback()
    except (ValueError, OSError) as error:
        if message not in str(error):
            raise
        results.append(dict(control=label, result='RED', reason=str(error)))
    else:
        raise ValueError('accepted control: ' + label)


fresh = DATA / 'preserved-report.json'
m.write_report(fresh, {'fixture': 'preserve this output'})
original = fresh.read_bytes()
if json.loads(original) != {'fixture': 'preserve this output'} or stat.S_IMODE(fresh.stat().st_mode) != 0o600:
    raise ValueError('fresh ignored report did not write correctly')
denied('existing report validation', lambda: m.project_report_path(fresh.relative_to(ROOT)), 'already exists')
denied('existing report writer', lambda: m.write_report(fresh, {'changed': True}), 'already exists')
if fresh.read_bytes() != original:
    raise ValueError('existing report was overwritten')
denied('authored source destination', lambda: m.project_report_path('README.md'), '.linkedspec-data')
denied('lexical directory escape', lambda: m.project_directory(ROOT / '..'), 'leaves this checkout')
denied('traversal destination', lambda: m.project_report_path('../outside.json'), '.linkedspec-data')
denied('absolute destination', lambda: m.project_report_path('/dev/null'), '.linkedspec-data')
denied('Git metadata destination', lambda: m.project_report_path('.git/report.json'), '.linkedspec-data')
run = m.managed_fixture_root()
denied('ephemeral report destination', lambda: m.project_report_path((run / 'report.json').relative_to(ROOT)),
       'survive outside')
link = DATA / 'symbolic-parent'
link.symlink_to(ROOT, target_is_directory=True)
denied('symbolic report parent', lambda: m.project_report_path((link / 'report.json').relative_to(ROOT)), 'boundary')
link.unlink()
nested = DATA / 'nested-marker'
nested.mkdir()
(nested / '.git').mkdir()  # Only a rejection marker, never a Git repository or implementation.
denied('nested repository report', lambda: m.project_report_path((nested / 'report.json').relative_to(ROOT)), 'boundary')
(nested / '.git').rmdir()
nested.rmdir()
prior = dict(os.environ)
try:
    os.environ.pop('LINKEDSPEC_RUN_ACTIVE', None)
    denied('unwrapped fixture allocation', m.managed_fixture_root, 'run this regression through')
    os.environ.clear()
    os.environ.update(prior)
    os.environ['LINKEDSPEC_RUN_DIR'] = str(ROOT.parent)
    denied('outside fixture root', m.managed_fixture_root, 'leaves this checkout')
    os.environ.clear()
    os.environ.update(prior)
    os.environ['LINKEDSPEC_RUN_TOKEN'] = 'owned-wrong-token-control'
    denied('wrong managed ownership token', m.managed_fixture_root, 'ownership')
finally:
    os.environ.clear()
    os.environ.update(prior)
if hashlib.sha256((ROOT / 'README.md').read_bytes()).hexdigest() != readme_hash:
    raise ValueError('authored source changed')
with (DATA / 'result.json').open('x') as stream:
    json.dump(dict(result='PASS', controls=results, source_unchanged=True,
                   producer_sha256=hashlib.sha256(producer.read_bytes()).hexdigest()), stream, indent=2)
    stream.write('\n')
print(json.dumps(dict(result='PASS', refusals=len(results), ignored_report_preserved=True,
                      source_unchanged=True), sort_keys=True))
