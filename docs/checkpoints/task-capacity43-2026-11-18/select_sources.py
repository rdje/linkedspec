"""Inspect task-data capacity candidates without mutating any task source."""
import gzip
import hashlib
import json
from pathlib import Path
import re
import stat
import subprocess
import sys
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
HEAD = '4f721495bfd12cc40f58c6d9545c0050d0711ef6'
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.43'
EPOCH = OWNER + '.1'
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'selection-before.tar.gz').exists(), 'one-shot resource selection'
names = subprocess.check_output(['git', 'ls-files', '-z', '--', 'docs/tasks/*.md']).split(b'\0')
sources = [Path(name.decode()) for name in names if name and re.fullmatch(rb'docs/tasks/[A-Z][A-Z0-9-]*\.md', name)]
sources = [path for path in sources if not path.with_suffix('.index.jsonl').exists()]
inputs = [Path(__file__).relative_to(ROOT), BASE / 'oracle.py', Path('tools/task_narrative.py'),
          Path('tools/migrate_task_narrative.py'), Path('tools/read_task_narrative.py'),
          Path('tools/run_python_project_data.sh'), Path('tools/project_data_run.sh'), Path('tools/project_data_env.sh'),
          Path('docs/decisions/0139-approved-archive-reference-contracts.md'),
          Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md'), Path('MEMORY.md')] + sources
ids = {}
with tarfile.open(BASE / 'selection-before.tar.gz', 'x:gz') as archive:
    for path in sorted(set(inputs)):
        assert not path.is_symlink() and path.stat().st_dev == ROOT.stat().st_dev
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'selection-before-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')

import oracle
sys.path.insert(0, 'tools')
import task_narrative as native
assert tuple(native.CORE) == oracle.CORE, 'adopted contract population'
results = []
for path in sorted(sources):
    body = path.read_bytes()
    assert hashlib.sha256(body).hexdigest() == ids[str(path)]['sha256']
    row = dict(tree=path.stem, source_path=str(path), source_bytes=len(body))
    try:
        prefix, old, tail = oracle.split_source(body)
        native_prefix, native_nodes = native.nodes(body)
        assert native_prefix == prefix and native_nodes == old, 'independent source boundaries'
        rendered, selected = {}, []
        for key, node in old.items():
            assert re.fullmatch(re.escape(path.stem) + r'(?:\.[0-9]+)*', key), 'source tree identity'
            values = dict(oracle.fields(node))
            closed = re.match(rb'  Status: `(done|completed|closed|superseded)`', values.get('Status', b''))
            candidate = node
            if closed and b'  Narrative:' not in node and b'  Narrative epoch:' not in node:
                candidate = native.compact_epoch(node, path.stem, key, EPOCH)
            if len(candidate) < len(node):
                extras = set(values) - set(oracle.CORE)
                assert extras == {'Verification'}, 'selected fields beyond Verification: ' + ', '.join(sorted(extras))
                selected.append(key)
                rendered[key] = candidate
            else:
                rendered[key] = node
        assert selected, 'no commentary-only capacity'
        proposal = prefix + b''.join(rendered.values()) + tail
        measured = oracle.verify(body, proposal, path.stem, EPOCH, selected)
        metadata, name = subprocess.check_output(['git', 'ls-tree', '-z', HEAD, '--', str(path)])[:-1].split(b'\t')
        mode, kind, blob = metadata.split()
        assert name.decode() == str(path) and kind == b'blob'
        assert subprocess.check_output(['git', 'cat-file', 'blob', blob.decode()]) == body, 'clean source bytes'
        assert int(mode, 8) & 0o777 == ids[str(path)]['mode']
        row.update(result='qualified-proposal', **measured, selected_ids=selected, renewed_bytes=len(body) - len(proposal),
                   source_commit=HEAD, source_blob=blob.decode(), source_sha256=hashlib.sha256(body).hexdigest(), mode=int(mode, 8) & 0o777,
                   proposal_sha256=hashlib.sha256(proposal).hexdigest(), proposal_bytes=len(proposal), epoch=EPOCH)
        for label, value in [('source', body), ('proposal', proposal)]:
            (BASE / (path.stem + '-' + label + '.md.gz')).write_bytes(gzip.compress(value, mtime=0))
    except (AssertionError, ValueError) as error:
        row.update(result='excluded', reason=str(error))
    assert path.read_bytes() == body, 'selection cannot mutate a source'
    results.append(row)
qualified = sorted([row for row in results if row['result'] == 'qualified-proposal'], key=lambda row: (-row['renewed_bytes'], row['tree']))
(BASE / 'selection.json').write_text(json.dumps(dict(result='PASS', owner=OWNER, source_commit=HEAD, sources=results,
    qualified=qualified, source_mutation=False,
    scope='Metadata resource selection only; no source-reading, historical-code audit, runtime or native admission. Strict commentary-only route excludes operative/unknown fields and guard39/41 cases.'), sort_keys=True, indent=2) + '\n')
print(json.dumps(dict(result='PASS', best=qualified[:5], conformance=next(row for row in results if row['tree'] == 'CONFORMANCE-SOURCE-READING'),
                     targets_unchanged=True), sort_keys=True))
