"""Bind ten commentary-only proposals to their distinct actual epoch labels."""
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import sys
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
HEAD = '4f721495bfd12cc40f58c6d9545c0050d0711ef6'
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.43'
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'qualification-before.tar.gz').exists(), 'one-shot chosen qualification'
selection = json.loads((BASE / 'selection.json').read_bytes())
assert selection['result'] == 'PASS' and selection['source_commit'] == HEAD
chosen = selection['qualified'][:10]
assert len(chosen) == 10
paths = list(BASE.glob('*.py')) + [BASE / 'selection.json', BASE / 'selection-before.tar.gz',
    BASE / 'selection-before-identities.json', Path('tools/task_narrative.py'), Path('tools/migrate_task_narrative.py'),
    Path('tools/read_task_narrative.py'), Path('tools/run_python_project_data.sh'), Path('tools/project_data_run.sh'),
    Path('tools/project_data_env.sh'), Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md'), Path('MEMORY.md')]
paths += [Path(row['source_path']) for row in chosen]
paths += [BASE / (row['tree'] + '-source.md.gz') for row in chosen]
ids = {}
with tarfile.open(BASE / 'qualification-before.tar.gz', 'x:gz') as archive:
    for path in sorted(set(paths)):
        assert not path.is_symlink() and path.stat().st_dev == ROOT.stat().st_dev
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'qualification-before-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')
import oracle
sys.path.insert(0, 'tools')
import task_narrative as native
assert tuple(native.CORE) == oracle.CORE
results = []
for number, prototype in enumerate(chosen, 1):
    row = dict(prototype)
    epoch = OWNER + '.' + str(number)
    path = Path(row['source_path'])
    source = gzip.decompress((BASE / (row['tree'] + '-source.md.gz')).read_bytes())
    assert path.read_bytes() == source and hashlib.sha256(source).hexdigest() == row['source_sha256']
    prefix, nodes, tail = oracle.split_source(source)
    selected = set(row['selected_ids'])
    after = prefix + b''.join(native.compact_epoch(node, row['tree'], key, epoch) if key in selected else node
                              for key, node in nodes.items()) + tail
    proof = oracle.verify(source, after, row['tree'], epoch, row['selected_ids'])
    assert stat.S_IMODE(path.stat().st_mode) == row['mode']
    row.update(proof, epoch=epoch, proposal_bytes=len(after), proposal_sha256=hashlib.sha256(after).hexdigest(),
               renewed_bytes=len(source) - len(after), source_packet=f'chosen-{number:02d}-source.md.gz',
               proposal_packet=f'chosen-{number:02d}-proposal.md.gz')
    for packet, body in [(row['source_packet'], source), (row['proposal_packet'], after)]:
        (BASE / packet).write_bytes(gzip.compress(body, mtime=0))
    assert path.read_bytes() == source, 'qualification cannot mutate source'
    results.append(row)

# The rejected source demonstrates why the conservative field boundary matters.
rejected_path = Path('docs/tasks/CONFORMANCE-SOURCE-READING.md')
rejected = rejected_path.read_bytes()
prefix, nodes, tail = oracle.split_source(rejected)
key = 'CONFORMANCE-SOURCE-READING.1.1'
candidate = native.compact_epoch(nodes[key], 'CONFORMANCE-SOURCE-READING', key, OWNER + '.99')
damaged = prefix + b''.join(candidate if name == key else node for name, node in nodes.items()) + tail
try:
    oracle.verify(rejected, damaged, 'CONFORMANCE-SOURCE-READING', OWNER + '.99', [key])
except AssertionError as error:
    assert str(error) == 'commentary-only selection'
else:
    raise AssertionError('scope-bearing source projection accepted')
assert rejected_path.read_bytes() == rejected, 'rejected source stays unchanged'
report = dict(result='PASS', owner=OWNER, source_commit=HEAD, sources=results,
              proposed_renewed_bytes=sum(row['renewed_bytes'] for row in results),
              rejected_conformance='RED: commentary-only selection; actual source unchanged',
              resource_scope='33 alternative fixed-label proposals in retained input cohort; their15079-byte sum is not joint/future capacity. Follow-up44 owns further safe routes.',
              qualification_only=True)
(BASE / 'qualification.json').write_text(json.dumps(report, sort_keys=True, indent=2) + '\n')
print(json.dumps(dict(result='PASS', qualified_sources=len(results), proposed_renewed_bytes=report['proposed_renewed_bytes'],
                      rejected_conformance=report['rejected_conformance'], targets_unchanged=True), sort_keys=True))
