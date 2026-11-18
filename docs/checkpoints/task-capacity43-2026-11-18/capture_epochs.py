"""Apply only the ten qualified data epochs and retain their public queries."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
HEAD = '4f721495bfd12cc40f58c6d9545c0050d0711ef6'
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'epoch-01-before.tar.gz').exists(), 'one-shot epoch capture'
qualification = json.loads((BASE / 'qualification.json').read_bytes())
assert qualification['result'] == 'PASS' and qualification['source_commit'] == HEAD
assert len(qualification['sources']) == 10


def sha(body):
    return hashlib.sha256(body).hexdigest()


def freeze(label):
    paths = list(BASE.glob('*.py')) + [BASE / 'qualification.json', BASE / 'selection-before-identities.json',
        Path('tools/migrate_task_narrative.py'), Path('tools/task_narrative.py'), Path('tools/read_task_narrative.py'),
        Path('tools/run_python_project_data.sh'), Path('tools/project_data_run.sh'), Path('tools/project_data_env.sh'),
        Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md'), Path('docs/tasks/TYPE-REFERENCE-BOOK.index.jsonl'), Path('MEMORY.md')]
    for row in qualification['sources']:
        paths += [Path(row['source_path']), BASE / row['source_packet'], BASE / row['proposal_packet']]
    for path in sorted(Path('docs/history/task-narrative-epochs').glob('*.json')):
        row = json.loads(path.read_bytes())
        paths += [path, Path(row['source_path'])]
    ids = {}
    with tarfile.open(BASE / (label + '.tar.gz'), 'x:gz') as archive:
        for path in sorted(set(paths)):
            assert not path.is_absolute() and '..' not in path.parts
            assert not path.is_symlink() and path.stat().st_dev == ROOT.stat().st_dev
            body = path.read_bytes()
            ids[str(path)] = dict(bytes=len(body), sha256=sha(body), mode=stat.S_IMODE(path.stat().st_mode))
            archive.add(path, arcname=str(path), recursive=False)
    (BASE / (label + '-identities.json')).write_text(json.dumps(ids, indent=2, sort_keys=True) + '\n')


def run(label, argv):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    child = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert child.returncode == 0 and not child.stderr, label + ' failed; full channels retained'
    return child.stdout


import oracle
results, queries = [], []
for number, row in enumerate(qualification['sources'], 1):
    label = f'epoch-{number:02d}'
    path = Path(row['source_path'])
    source = gzip.decompress((BASE / row['source_packet']).read_bytes())
    expected = gzip.decompress((BASE / row['proposal_packet']).read_bytes())
    assert path.read_bytes() == source and sha(source) == row['source_sha256']
    oracle.verify(source, expected, row['tree'], row['epoch'], row['selected_ids'])
    freeze(label + '-before')
    run(label, ['bash', 'tools/run_python_project_data.sh', 'tools/migrate_task_narrative.py', '--apply',
                '--epoch', row['epoch'], '--tree', row['tree'], '--source-commit', HEAD])
    after = path.read_bytes()
    assert after == expected and stat.S_IMODE(path.stat().st_mode) == row['mode'], 'exact qualified after-image/mode'
    manifest_path = Path('docs/history/task-narrative-epochs') / (row['epoch'] + '.json')
    manifest = manifest_path.read_bytes()
    metadata = json.loads(manifest)
    assert metadata['source_commit'] == HEAD and metadata['sha256'] == sha(source)
    assert metadata['selected'] == sorted(row['selected_ids'])
    (BASE / (label + '-after.md.gz')).write_bytes(gzip.compress(after, mtime=0))
    (BASE / (label + '-manifest.json')).write_bytes(manifest)
    freeze(label + '-after')
    nodes = oracle.split_source(source)[1]
    assert len(nodes) == row['ids']
    for query_number, key in enumerate([None, *nodes]):
        query_label = f'{label}-query-{query_number:03d}'
        argv = ['bash', 'tools/run_python_project_data.sh', 'tools/read_task_narrative.py',
                '--tree', row['tree'], '--epoch', row['epoch']]
        argv += ['--all'] if key is None else ['--id', key]
        output = run(query_label, argv)
        assert output == (source if key is None else nodes[key]), 'exact public source recovery'
        queries.append(dict(label=query_label, epoch=row['epoch'], tree=row['tree'], id=key, bytes=len(output), sha256=sha(output)))
    results.append(dict(row, native_exit=0, manifest_path=str(manifest_path), manifest_sha256=sha(manifest), public_queries=1 + len(nodes)))
selection_ids = json.loads((BASE / 'selection-before-identities.json').read_bytes())
rejected = Path('docs/tasks/CONFORMANCE-SOURCE-READING.md')
assert sha(rejected.read_bytes()) == selection_ids[str(rejected)]['sha256']
assert stat.S_IMODE(rejected.stat().st_mode) == selection_ids[str(rejected)]['mode']
report = dict(result='PASS', owner=qualification['owner'], source_commit=HEAD, sources=results,
              renewed_bytes=sum(row['renewed_bytes'] for row in results), public_queries=len(queries),
              rejected_conformance='unchanged bytes/mode; scope-bearing projection excluded',
              limits='Approved data interface only. Original audits/tests/retirement stay historical. No tool/cap change, new reading/runtime/native/physical admission, or guard39/41 repair. Further safe capacity is owned44.')
(BASE / 'queries.json').write_text(json.dumps(queries, indent=2, sort_keys=True) + '\n')
(BASE / 'epoch-results.json').write_text(json.dumps(report, indent=2, sort_keys=True) + '\n')
print(json.dumps(dict(result='PASS', sources=len(results), ids=sum(row['ids'] for row in results),
                      selected=sum(row['selected'] for row in results), renewed_bytes=report['renewed_bytes'], public_queries=len(queries),
                      rejected_conformance=report['rejected_conformance']), sort_keys=True))
