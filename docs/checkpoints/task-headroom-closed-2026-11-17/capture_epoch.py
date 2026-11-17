"""Run the qualified existing data interface once and retain its public queries."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import re
import stat
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
HEAD = '14faadc4af41ef84216ebe7001a1eb68c3ce06da'
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.38'
TREE = 'MDBOOK-VARIANT-AGNOSTIC'
TARGET = Path('docs/tasks') / (TREE + '.md')
MANIFEST = Path('docs/history/task-narrative-epochs') / (OWNER + '.json')
PART = Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
assert not (BASE / 'epoch-before.tar.gz').exists()
assert not MANIFEST.exists()
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
report = json.loads((BASE / 'larger-qualification.json').read_text())
proposal = next(row for row in report['sources'] if row['tree'] == TREE)
assert proposal['compatible'] and proposal['selected_noncore_labels'] == ['Verification']
assert not proposal['extra_contract_exclusions']
source_record = json.loads((BASE / 'larger-source-identities.json').read_text())[TREE]
before = TARGET.read_bytes()
assert hashlib.sha256(before).hexdigest() == source_record['sha256']
assert stat.S_IMODE(TARGET.stat().st_mode) == 0o644
selection = dict(owner=OWNER, tree=TREE, source=source_record, proposal=proposal,
                 reason='Closed proof commentary only; every non-CORE selected field is Verification. The slightly larger MEDIUM-IMPACT proposal also has Decision/Investigation labels and is not selected.',
                 limits='Text-capacity renewal only; original book audit dates/counts remain historical. Current AGENTS/locality/dependency authority is unchanged.')
(BASE / 'selection.json').write_text(json.dumps(selection, indent=2, sort_keys=True) + '\n')
paths = [Path(__file__).relative_to(ROOT), TARGET, PART, Path('MEMORY.md'), BASE / 'selection.json',
         Path('tools/task_narrative.py'), Path('tools/migrate_task_narrative.py'),
         Path('tools/read_task_narrative.py'), Path('tools/update_task_tree_index.pl'),
         Path('tools/run_python_project_data.sh'), Path('tools/project_data_run.sh'),
         Path('tools/project_data_env.sh')]
prior_refs = []
for path in sorted(Path('docs/history/task-narrative-epochs').glob('*.json')):
    row = json.loads(path.read_text())
    paths.extend([path, Path(row['source_path'])])
    prior_refs.append(dict(manifest=str(path), source_commit=row['source_commit'],
                           source_path=row['source_path'], source_blob=row['source_blob'],
                           sha256=row['sha256'], bytes=row['bytes']))
identities = {}
with tarfile.open(BASE / 'epoch-before.tar.gz', 'x:gz') as archive:
    for path in dict.fromkeys(paths):
        assert not path.is_symlink() and path.stat().st_dev == ROOT.stat().st_dev
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(),
                                     mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'epoch-inputs.json').write_text(json.dumps(dict(project_inputs=identities,
    reused_historical_sources=prior_refs,
    limits='All currently declared epoch manifests/target bodies and selected project producers are frozen before the call. Explicit historical Git source references are retained. Native/toolchain/OS/outer-first-use/per-read/source-origin/physical closure remains4.2/SESSION5.'), indent=2, sort_keys=True) + '\n')
(BASE / 'target-before.md.gz').write_bytes(gzip.compress(before, mtime=0))

def run(label, argv):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    child = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert child.returncode == 0, label + ' failed; before-images and full channels retained; inspect actual state before any continuation'
    return child.stdout

path = Path('MEMORY.md')
text = path.read_text()
text = re.sub(r'(?m)^- next_action:.*$', '- next_action: Finish retained native epoch/public queries and independent preservation; update docs and commit38 before original source work.', text)
text = re.sub(r'(?m)^- in_flight_uncommitted:.*$', '- in_flight_uncommitted: Owned38 epoch invocation for MDBOOK-VARIANT-AGNOSTIC; inspect actual target/manifest and retained native channels before any retry.', text)
path.write_text(text)
run('migration', ['bash', 'tools/run_python_project_data.sh', 'tools/migrate_task_narrative.py',
                  '--apply', '--epoch', OWNER, '--tree', TREE, '--source-commit', HEAD])
after = TARGET.read_bytes()
manifest = MANIFEST.read_bytes()
saved = len(before) - len(after)
assert saved == proposal['proposed_saved_bytes']
(BASE / 'target-after.md.gz').write_bytes(gzip.compress(after, mtime=0))
(BASE / 'epoch-manifest.json').write_bytes(manifest)
row = json.loads(manifest)
assert row['source_commit'] == HEAD and row['source_blob'] == source_record['blob']
assert row['selected'] == sorted(item['id'] for item in proposal['selected'])
content = before.split(b'## Current Frontier\n', 1)[0]
matches = list(re.finditer(rb'^- ID: `([^`\n]+)`\n', content, re.M))
originals = {match[1].decode(): content[match.start():matches[index + 1].start() if index + 1 < len(matches) else len(content)]
             for index, match in enumerate(matches)}
queries = []
argv = ['bash', 'tools/run_python_project_data.sh', 'tools/read_task_narrative.py', '--tree', TREE, '--epoch', OWNER]
for index, identity in enumerate([None, *originals]):
    label = 'query-' + str(index).zfill(3)
    output = run(label, argv + (['--all'] if identity is None else ['--id', identity]))
    assert output == (before if identity is None else originals[identity]), label + ' does not recover exact source bytes'
    queries.append(dict(label=label, id=identity, bytes=len(output), sha256=hashlib.sha256(output).hexdigest()))
(BASE / 'queries.json').write_text(json.dumps(queries, indent=2) + '\n')
text = PART.read_text()
start = text.index('- ID: `' + OWNER + '`\n')
end = text.index('\n- ID:', start + 1)
node = text[start:end]
node += '  Progress: Existing MDBOOK epoch applied; exact public source/node queries retained. Independent preservation and landing checks pending.\n'
PART.write_text(text[:start] + node + text[end:])
run('epoch-index', ['perl', 'tools/update_task_tree_index.pl', '--tree', 'TYPE-REFERENCE-BOOK'])
path = Path('MEMORY.md')
text = path.read_text()
text = re.sub(r'(?m)^- in_flight_uncommitted:.*$', '- in_flight_uncommitted: Owned38 MDBOOK epoch and exact public queries complete; independent preservation, live docs/book/claims and commit remain.', text)
path.write_text(text)
result = dict(owner=OWNER, tree=TREE, source_commit=HEAD, before_bytes=len(before), after_bytes=len(after),
              renewed_bytes=saved, ids=len(originals), selected=len(row['selected']), public_queries=len(queries),
              source_sha256=hashlib.sha256(before).hexdigest(), after_sha256=hashlib.sha256(after).hexdigest(),
              manifest_sha256=hashlib.sha256(manifest).hexdigest(), mode=stat.S_IMODE(TARGET.stat().st_mode),
              limits='Exact task-data/public-query observations only. No fresh book audit, runtime/parity, physical reclamation or native/full input-origin admission.')
(BASE / 'epoch-result.json').write_text(json.dumps(result, indent=2, sort_keys=True) + '\n')
print(json.dumps(result, sort_keys=True))
