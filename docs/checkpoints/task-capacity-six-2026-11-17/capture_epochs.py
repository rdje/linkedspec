"""Apply the qualified data epochs once, retaining each actual input epoch."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
HEAD = 'b22c39a0620024b49561a883de44048bf8afc310'
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'epoch-01-before.tar.gz').exists(), 'one-shot epoch capture'
qualification = json.loads((BASE / 'qualification.json').read_bytes())
assert qualification['result'] == 'PASS' and qualification['source_commit'] == HEAD


def sha(body):
    return hashlib.sha256(body).hexdigest()


def freeze(label):
    paths = list(BASE.glob('*.py'))
    paths += [BASE / 'qualification.json', BASE / 'qualification-identities.json', BASE / 'qualification-before.tar.gz',
              Path('tools/migrate_task_narrative.py'), Path('tools/task_narrative.py'), Path('tools/read_task_narrative.py'),
              Path('tools/run_python_project_data.sh'), Path('tools/project_data_run.sh'), Path('tools/project_data_env.sh')]
    for row in qualification['sources']:
        paths += [Path(row['source_path']), BASE / (row['tree'] + '-source.md.gz'), BASE / (row['tree'] + '-proposal.md.gz')]
    for path in sorted(Path('docs/history/task-narrative-epochs').glob('*.json')):
        row = json.loads(path.read_bytes())
        paths += [path, Path(row['source_path'])]
    identities = {}
    with tarfile.open(BASE / (label + '.tar.gz'), 'x:gz') as archive:
        for path in sorted(set(paths)):
            assert not path.is_symlink() and path.stat().st_dev == Path.cwd().stat().st_dev
            body = path.read_bytes()
            identities[str(path)] = dict(bytes=len(body), sha256=sha(body), mode=stat.S_IMODE(path.stat().st_mode))
            archive.add(path, arcname=str(path), recursive=False)
    (BASE / (label + '-identities.json')).write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')


def run(label, argv):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    result = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(result, channel), mtime=0))
    record.update(exit=result.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert result.returncode == 0 and not result.stderr, label + ' failed; original channels retained'
    return result.stdout


def source_nodes(body):
    content = body.split(b'## Current Frontier\n')[0]
    starts = []
    offset = 0
    for line in content.splitlines(keepends=True):
        if line.startswith(b'- ID: `'):
            starts.append((line[len(b'- ID: `'):-2].decode(), offset))
        offset += len(line)
    return {key: content[offset: starts[index + 1][1] if index + 1 < len(starts) else len(content)]
            for index, (key, offset) in enumerate(starts)}


results = []
queries = []
for number, row in enumerate(qualification['sources'], 1):
    label = f'epoch-{number:02d}'
    path = Path(row['source_path'])
    before = gzip.decompress((BASE / (row['tree'] + '-source.md.gz')).read_bytes())
    expected = gzip.decompress((BASE / (row['tree'] + '-proposal.md.gz')).read_bytes())
    assert path.read_bytes() == before and sha(before) == row['source_sha256']
    freeze(label + '-before')
    run(label, ['bash', 'tools/run_python_project_data.sh', 'tools/migrate_task_narrative.py', '--apply',
                '--epoch', row['epoch'], '--tree', row['tree'], '--source-commit', HEAD])
    after = path.read_bytes()
    assert after == expected and stat.S_IMODE(path.stat().st_mode) == row['mode'], 'exact qualified after-image/mode'
    manifest_path = Path('docs/history/task-narrative-epochs') / (row['epoch'] + '.json')
    manifest = manifest_path.read_bytes()
    decoded = json.loads(manifest)
    assert decoded['source_commit'] == HEAD and decoded['sha256'] == sha(before)
    assert decoded['selected'] == sorted(row['selected_ids'])
    (BASE / (label + '-after.md.gz')).write_bytes(gzip.compress(after, mtime=0))
    (BASE / (label + '-manifest.json')).write_bytes(manifest)
    # This snapshot includes the new target/manifest and all earlier results
    # before the public reader cohort or next mutation can consume them.
    freeze(label + '-after')
    nodes = source_nodes(before)
    assert len(nodes) == row['ids']
    for query_number, key in enumerate([None, *nodes]):
        query_label = f'{label}-query-{query_number:03d}'
        argv = ['bash', 'tools/run_python_project_data.sh', 'tools/read_task_narrative.py',
                '--tree', row['tree'], '--epoch', row['epoch']]
        argv += ['--all'] if key is None else ['--id', key]
        output = run(query_label, argv)
        assert output == (before if key is None else nodes[key]), 'exact public source recovery'
        queries.append(dict(label=query_label, epoch=row['epoch'], tree=row['tree'], id=key, bytes=len(output), sha256=sha(output)))
    results.append(dict(row, native_exit=0, manifest_path=str(manifest_path), manifest_sha256=sha(manifest), public_queries=1 + len(nodes)))
report = dict(result='PASS', owner=qualification['owner'], source_commit=HEAD, sources=results,
              renewed_bytes=sum(row['renewed_bytes'] for row in results), public_queries=len(queries),
              limits='Existing data interface only. Original dated audits/tests/publications remain historical. No tool/cap change, runtime/semantic/native/physical admission or guard39/41 repair. Legacy8 remains open.')
(BASE / 'queries.json').write_text(json.dumps(queries, indent=2, sort_keys=True) + '\n')
(BASE / 'epoch-results.json').write_text(json.dumps(report, indent=2, sort_keys=True) + '\n')
print(json.dumps(dict(result='PASS', sources=len(results), ids=sum(row['ids'] for row in results),
                      selected=sum(row['selected'] for row in results), renewed_bytes=report['renewed_bytes'], public_queries=len(queries)), sort_keys=True))
