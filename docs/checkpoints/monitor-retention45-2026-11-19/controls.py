"""Native empty-pack framing and private publication/path/source-binding controls."""
import argparse
import copy
import errno
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import struct
import subprocess

ROOT = Path(__file__).resolve().parents[3]
CASE = Path(__file__).resolve().parent
DATA = ROOT / '.linkedspec-data/monitor-retention45-2026-11-19'


def module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    value = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(value)
    return value


m = module('current_outgoing_monitor', ROOT / 'docs/checkpoints/publication-size-monitor-2026-11-12/measure.py')
h = module('historical_outgoing_sources', CASE / 'historical_sources.py')
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--case', required=True)
args = parser.parse_args()
m.require(args.case.isalnum(), 'control case must be alphanumeric')
BASE = DATA / args.case
m.directory(DATA.relative_to(ROOT))
m.require(not os.path.lexists(BASE), 'existing control case; inspect before retry')
BASE.mkdir(mode=0o700)
report = json.loads((ROOT / '.linkedspec-data/generated-artifact-repair/monitor-retention45-default1.json').read_bytes())
results = []
readme_hash = hashlib.sha256((ROOT / 'README.md').read_bytes()).hexdigest()


def red(label, callback, expected):
    try:
        callback()
    except (ValueError, OSError) as error:
        if isinstance(expected, int):
            m.require(isinstance(error, OSError) and error.errno == expected, 'wrong OS refusal: ' + label)
        else:
            m.require(expected in str(error), 'wrong refusal: ' + label + ': ' + str(error))
        results.append(dict(control=label, result='RED', reason=str(error)))
    else:
        raise ValueError('accepted control: ' + label)


algorithm = subprocess.check_output(['git', '-C', str(ROOT), 'rev-parse', '--show-object-format']).decode().strip()
head = subprocess.check_output(['git', '-C', str(ROOT), 'rev-parse', 'HEAD']).decode().strip()
native = subprocess.run(['git', '-C', str(ROOT), 'pack-objects', '--revs', '--stdout', '--threads=1'],
                        input=(head + '\n^' + head + '\n').encode(), capture_output=True, check=True)
raw = native.stdout
m.require(not native.stderr and struct.unpack('>4sII', raw[:12]) == (b'PACK', 2, 0), 'native empty pack')
for width in (1, 7, len(raw)):
    accumulator = m.PackAccumulator(algorithm)
    for start in range(0, len(raw), width):
        accumulator.update(raw[start:start + width])
    facts = accumulator.finish()
    m.require(facts['bytes'] == len(raw) and facts['sha256'] == hashlib.sha256(raw).hexdigest()
              and facts['packed_objects'] == 0 and facts['footer'] == raw[-accumulator.digest_size:].hex(),
              'native framing differs across chunk boundaries')


def framed(body):
    return body + hashlib.new(algorithm, body).digest()


def finish(payload):
    accumulator = m.PackAccumulator(algorithm)
    accumulator.update(payload)
    return accumulator.finish()


red('actual native footer corrupted', lambda: finish(raw[:-1] + bytes([raw[-1] ^ 1])), 'footer checksum')
red('native stream truncated', lambda: finish(raw[:-1]), 'truncated pack')
red('wrong magic with valid checksum', lambda: finish(framed(b'XXXX' + raw[4:12])), 'invalid pack header')
red('wrong version with valid checksum', lambda: finish(framed(struct.pack('>4sII', b'PACK', 9, 0))), 'invalid pack header')
red('unsupported hash algorithm', lambda: m.PackAccumulator('md5'), 'unsupported Git object format')

relative = (BASE / 'output').relative_to(ROOT)
m.directory(relative, create=True)
out = m.Output(relative)
try:
    out.write('preserved', b'owned output')
    red('exclusive output refuses overwrite', lambda: out.write('preserved', b'changed'), errno.EEXIST)
    m.require(out.read('preserved') == b'owned output', 'existing output changed')
    red('output write traversal', lambda: out.write('../outside', b'no'), 'noncanonical output')
    red('output read traversal', lambda: out.read('../outside'), 'noncanonical output')
    red('Git marker output name', lambda: out.write('.git', b'no'), 'noncanonical output')
finally:
    out.close()
red('authored output directory', lambda: m.directory(Path('README.md'), create=True), 'project data storage')
red('absolute output directory', lambda: m.directory(ROOT.parent, create=True), 'project data storage')
link = BASE / 'symbolic-parent'
link.symlink_to(ROOT.parent, target_is_directory=True)
red('symbolic output parent', lambda: m.directory(link.relative_to(ROOT), create=True), 'boundary')
link.unlink()
nested = BASE / 'nested-marker'
nested.mkdir()
(nested / '.git').mkdir()  # Empty rejection marker; never a Git repository.
red('nested repository output', lambda: m.directory(nested.relative_to(ROOT), create=True), 'boundary')
(nested / '.git').rmdir()
root = BASE / 'replaced-root'
root.mkdir()
out = m.Output(root.relative_to(ROOT))
saved = root.with_name('held-root')
root.rename(saved)
root.mkdir()
try:
    red('named root replaced after opening', lambda: out.write('probe', b'no'), 'root identity changed')
    m.require(not (root / 'probe').exists() and not (saved / 'probe').exists(), 'root refusal wrote a probe')
finally:
    out.close()
root.rmdir()
saved.rename(root)


def slot(label):
    path = BASE / label
    latest = m.Latest(path.relative_to(ROOT))
    latest.publish(report)
    return latest, path


latest, path = slot('atomic')
try:
    previous = (path / 'latest.json').read_bytes()
    second = dict(report, private_control='second complete receipt; no new measurement claimed')
    latest.publish(second)
    m.require(json.loads((path / 'latest.json').read_bytes()) == second
              and set(os.listdir(path)) == {'.monitor-schema', '.publish-lock', 'latest.json'},
              'atomic publication left a cohort or partial output')
    previous = (path / 'latest.json').read_bytes()
    red('unrecognized new receipt', lambda: latest.publish({'authored': True}), 'unrecognized new latest')
    red('oversized new receipt', lambda: latest.publish(dict(report, padding='x' * 131072)), 'exceeds its bound')
    replace = m.os.replace
    def unavailable(*arguments, **keywords):
        raise OSError('owned replacement-unavailable control')
    try:
        m.os.replace = unavailable
        red('injected atomic replacement failure', lambda: latest.publish(report), 'replacement-unavailable')
    finally:
        m.os.replace = replace
    m.require((path / 'latest.json').read_bytes() == previous
              and set(os.listdir(path)) == {'.monitor-schema', '.publish-lock', 'latest.json'},
              'failed publication lost old data or left temporary output')
finally:
    latest.close()
for label, bad in [('unknown', {'authored': 'preserve'}), ('wrongtype', dict(report, monitor_schema_version=2.0))]:
    latest, path = slot(label)
    try:
        (path / 'latest.json').write_text(json.dumps(bad))
        previous = (path / 'latest.json').read_bytes()
        red('preserve existing ' + label + ' receipt', lambda: latest.publish(report), 'unrecognized latest data')
        m.require((path / 'latest.json').read_bytes() == previous, 'unknown data overwritten')
    finally:
        latest.close()
latest, path = slot('linked')
alias = BASE / 'outside-receipt-alias'
os.link(path / 'latest.json', alias)
try:
    previous = alias.read_bytes()
    red('multiply linked previous receipt', lambda: latest.publish(report), 'unsafe output file identity')
    m.require(alias.read_bytes() == (path / 'latest.json').read_bytes() == previous, 'linked data changed')
finally:
    alias.unlink()
    latest.close()
unmarked = BASE / 'unmarked'
unmarked.mkdir()
(unmarked / 'source').write_bytes(b'preserve source input')
red('unmarked nonempty output namespace', lambda: m.Latest(unmarked.relative_to(ROOT)), 'not empty')
m.require((unmarked / 'source').read_bytes() == b'preserve source input'
          and not (unmarked / '.monitor-schema').exists(), 'unmarked source changed')

prior = dict(os.environ)
try:
    os.environ['LINKEDSPEC_RUN_TOKEN'] = 'wrong-owned-token'
    red('wrong managed token', m.managed_run, 'ownership mismatch')
    os.environ.clear()
    os.environ.update(prior)
    os.environ.pop('LINKEDSPEC_RUN_ACTIVE', None)
    red('unwrapped monitor allocation', m.managed_run, 'use tools/run_python_project_data.sh')
finally:
    os.environ.clear()
    os.environ.update(prior)

identities = json.loads((ROOT / 'docs/checkpoints/publication-size-monitor-2026-11-12/sealed-identities.json').read_bytes())
for name in sorted(h.EVOLVED):
    body = h.preimage(ROOT, name, identities[name])
    m.require(hashlib.sha256(body).hexdigest() == identities[name]['sha256'], 'historical preimage differs')
    bad = dict(identities[name], sha256='0' * 64)
    red('historical source digest ' + Path(name).name, lambda: h.preimage(ROOT, name, bad), 'bytes/mode differ')
    bad = dict(identities[name], mode=identities[name]['mode'] ^ 0o100)
    red('historical source mode ' + Path(name).name, lambda: h.preimage(ROOT, name, bad), 'bytes/mode differ')
red('foreign historical source', lambda: h.preimage(ROOT, 'AGENTS.md', {}), 'not admitted')
m.require(hashlib.sha256((ROOT / 'README.md').read_bytes()).hexdigest() == readme_hash, 'authored source changed')
result = dict(result='PASS', native_empty_pack=True, chunk_widths=[1, 7, len(raw)], controls=results,
              latest_files_bounded=3, authored_source_unchanged=True,
              limits='Owned storage and native empty-pack controls only; no extra Git repository or outside write.')
(BASE / 'result.json').write_text(json.dumps(result, indent=2, sort_keys=True) + '\n')
print(json.dumps(dict(result='PASS', refused=len(results), native_empty_pack=True, latest_files=3), sort_keys=True))
