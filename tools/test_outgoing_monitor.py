"""Recurring native monitor retention, stream framing and publication regression.

Only output namespaces are isolated. Git refs/config/serialization remain real;
no extra Git repository or fabricated operational measurement is used.
"""
from contextlib import redirect_stdout
import hashlib
import importlib.util
import io
import json
import os
from pathlib import Path
import struct
import subprocess
import sys
import uuid

ROOT = Path(__file__).resolve().parent.parent
PRODUCER = ROOT / 'docs/checkpoints/publication-size-monitor-2026-11-12/measure.py'
spec = importlib.util.spec_from_file_location('tested_outgoing_monitor', PRODUCER)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)


def refused(label, callback, reason):
    try:
        callback()
    except (ValueError, OSError) as error:
        m.require(reason in str(error), 'wrong refusal for ' + label + ': ' + str(error))
    else:
        raise ValueError('accepted negative control: ' + label)


def invoke(retain):
    before = list(sys.argv)
    try:
        sys.argv = [str(PRODUCER)] + (['--retain-pack'] if retain else [])
        console = io.StringIO()
        with redirect_stdout(console):
            m.main()
        return json.loads(console.getvalue())
    finally:
        sys.argv = before


def main():
    os.chdir(ROOT)
    run = m.managed_run()
    root = run / ('outgoing-monitor-test-' + uuid.uuid4().hex)
    root.mkdir(mode=0o700)
    m.LEGACY_ROOT = (root / 'explicit-captures').relative_to(ROOT)
    m.LATEST_ROOT = (root / 'latest').relative_to(ROOT)
    fields = {'.monitor-schema', '.publish-lock', 'latest.json'}
    reports = []
    for _ in range(2):
        report = invoke(False)
        reports.append(report)
        m.require(report['raw_pack_retained'] is False and report['raw_pack_path'] is None
                  and report['diagnostics_retained'] is False, 'default retained raw diagnostics')
        m.require(not os.path.lexists(ROOT / m.LEGACY_ROOT), 'default created a persistent capture')
        m.require(set(os.listdir(ROOT / m.LATEST_ROOT)) == fields, 'latest store accumulated files')
        m.require(json.loads((ROOT / m.LATEST_ROOT / 'latest.json').read_bytes()) == report, 'latest differs')
    retained = invoke(True)
    reports.append(retained)
    pack = ROOT / retained['raw_pack_path']
    m.require(retained['raw_pack_retained'] is True and retained['diagnostics_retained'] is True
              and pack.parent.parent == ROOT / m.LEGACY_ROOT, 'explicit capture missing')
    digest = hashlib.sha256()
    with pack.open('rb') as stream:
        header = stream.read(12)
        digest.update(header)
        while chunk := stream.read(1024 * 1024):
            digest.update(chunk)
    m.require(struct.unpack('>4sII', header)[0] == b'PACK'
              and pack.stat().st_size == retained['estimated_non_thin_pack_bytes']
              and digest.hexdigest() == retained['pack_sha256'], 'explicit bytes differ')
    for key in ('head', 'cached_origin_main', 'ahead', 'packed_objects', 'object_rows', 'unique_object_ids'):
        m.require(len({report[key] for report in reports}) == 1, 'Git measurement scope changed: ' + key)

    algorithm = retained['object_format']
    empty = subprocess.check_output(['git', 'pack-objects', '--revs', '--stdout', '--threads=1'],
             cwd=ROOT, input=(retained['head'] + '\n^' + retained['head'] + '\n').encode())
    for width in (1, 7, len(empty)):
        accumulator = m.PackAccumulator(algorithm)
        for offset in range(0, len(empty), width):
            accumulator.update(empty[offset:offset + width])
        checked = accumulator.finish()
        m.require(checked['bytes'] == len(empty) and checked['packed_objects'] == 0
                  and checked['sha256'] == hashlib.sha256(empty).hexdigest(), 'native framing changed')
    def finish(raw):
        accumulator = m.PackAccumulator(algorithm)
        accumulator.update(raw)
        accumulator.finish()
    refused('footer corruption', lambda: finish(empty[:-1] + bytes([empty[-1] ^ 1])), 'footer checksum')
    refused('truncated pack', lambda: finish(empty[:-1]), 'truncated pack')
    refused('source destination', lambda: m.directory(Path('README.md'), create=True), 'project data storage')
    symbolic = root / 'symbolic'
    symbolic.symlink_to(ROOT.parent, target_is_directory=True)
    refused('symbolic destination', lambda: m.directory(symbolic.relative_to(ROOT), create=True), 'boundary')
    symbolic.unlink()
    marked = root / 'marked'
    marked.mkdir()
    (marked / '.git').mkdir()  # Empty rejection marker; no Git repository.
    refused('repository destination', lambda: m.directory(marked.relative_to(ROOT)), 'boundary')
    (marked / '.git').rmdir()

    slot = m.Latest((root / 'publication').relative_to(ROOT))
    try:
        slot.publish(reports[0])
        prior = (root / 'publication/latest.json').read_bytes()
        original = m.os.replace
        def fail_replace(*arguments, **keywords):
            raise OSError('owned replacement failure')
        try:
            m.os.replace = fail_replace
            refused('publication failure', lambda: slot.publish(reports[1]), 'owned replacement failure')
        finally:
            m.os.replace = original
        m.require((root / 'publication/latest.json').read_bytes() == prior
                  and set(os.listdir(root / 'publication')) == fields, 'failed publication changed receipt')
    finally:
        slot.close()

    crash_root = root / 'publication'
    environment = os.environ.copy()
    for name in ('LINKEDSPEC_RUN_ACTIVE', 'LINKEDSPEC_RUN_DIR', 'LINKEDSPEC_RUN_TOKEN', 'LINKEDSPEC_CHECKOUT_ID'):
        environment.pop(name, None)
    scratch = root / 'crash-scratch'
    scratch.mkdir()
    environment['LINKEDSPEC_SCRATCH_ROOT'] = str(scratch)
    environment['LINKEDSPEC_FAILED_RUN_POLICY'] = 'delete'
    child = subprocess.run(['bash', 'tools/run_python_project_data.sh', 'tools/test_outgoing_monitor.py',
                            '--crash-child', crash_root.relative_to(ROOT).as_posix()],
                           cwd=ROOT, env=environment, capture_output=True)
    m.require(child.returncode == 71 and (crash_root / 'latest.json').read_bytes() == prior
              and set(os.listdir(crash_root)) == fields and not list(scratch.rglob('.linkedspec-run')),
              'abrupt publication left persistent residue or lost old data')
    print(json.dumps(dict(result='PASS', native_measurements=3, default_raw_captures=0,
          explicit_capture=True, latest_files=3, chunk_widths=[1, 7, len(empty)],
          negative_controls=6, abrupt_exit=71,
          limits='Private output namespaces and real current Git scope; no extra native-origin admission.'), sort_keys=True))


if __name__ == '__main__':
    if len(sys.argv) == 3 and sys.argv[1] == '--crash-child':
        slot = m.Latest(Path(sys.argv[2]))
        existing = json.loads((ROOT / Path(sys.argv[2]) / 'latest.json').read_bytes())
        def stop_before_replace(*arguments, **keywords):
            os._exit(71)
        m.os.replace = stop_before_replace
        slot.publish(existing)
        raise ValueError('abrupt exit did not occur')
    main()
