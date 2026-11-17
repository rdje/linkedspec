"""Extend immutable eligibility proposals after the first sources prove too small."""
import gzip
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
HEAD = '14faadc4af41ef84216ebe7001a1eb68c3ce06da'
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.38'
TEMPLATE = Path('docs/checkpoints/task-headroom-staged-2026-11-17/scan.py')
assert not (BASE / 'larger-qualification.json').exists()
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
with tarfile.open(BASE / 'larger-producers.tar.gz', 'x:gz') as archive:
    for path in (Path(__file__).relative_to(ROOT), TEMPLATE,
                 Path('tools/task_narrative.py'), Path('tools/migrate_task_narrative.py'),
                 Path('tools/run_python_project_data.sh'), Path('tools/project_data_run.sh'),
                 Path('tools/project_data_env.sh')):
        archive.add(path, arcname=str(path), recursive=False)
tree_path = BASE / 'qualification-tree-stdout.gz'
tree_raw = gzip.decompress(tree_path.read_bytes())
(BASE / 'larger-context.json').write_text(json.dumps(dict(
    owner=OWNER, activation=HEAD, prior_proposal='qualification.json',
    reason='The first safe proposals renew at most1412 bytes before continuity updates; inspect remaining unpartitioned source data for a useful epoch.',
    tree_input=dict(path=str(tree_path), sha256=hashlib.sha256(tree_raw).hexdigest(), bytes=len(tree_raw)),
    helper=dict(path=str(TEMPLATE), sha256=hashlib.sha256(TEMPLATE.read_bytes()).hexdigest(),
                call='propose only; original main is not invoked', owner_parameter_before='TYPE-REFERENCE-BOOK.1.2.23.4.36', owner_parameter_after=OWNER),
    limits='Immutable task-data eligibility only, not source-code reading or a verification campaign. No migration/capacity credit yet; native/full input-origin custody remains4.2/SESSION5.'), indent=2) + '\n')
tree = {}
for cell in tree_raw.split(b'\0'):
    if cell:
        header, name = cell.split(b'\t', 1)
        mode, kind, blob = header.decode().split()
        if kind == 'blob':
            tree[name.decode()] = dict(mode=mode, blob=blob)
names = [name for name in sorted(tree)
         if re.fullmatch(r'docs/tasks/[A-Z][A-Z0-9-]*\.md', name)
         and name[:-3] + '.index.jsonl' not in tree and tree[name]['mode'] == '100644']
request = ''.join(tree[name]['blob'] + '\n' for name in names).encode()
argv = ['git', 'cat-file', '--batch']
(BASE / 'larger-blobs-command.json').write_text(json.dumps(dict(argv=argv, cwd='.'), indent=2) + '\n')
(BASE / 'larger-blobs-stdin.gz').write_bytes(gzip.compress(request, mtime=0))
child = subprocess.run(argv, input=request, capture_output=True)
for channel in ('stdout', 'stderr'):
    (BASE / ('larger-blobs-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
(BASE / 'larger-blobs-exit.txt').write_text(str(child.returncode) + '\n')
assert child.returncode == 0 and child.stderr == b''
spec = importlib.util.spec_from_file_location('retained_epoch_proposals', ROOT / TEMPLATE)
helper = importlib.util.module_from_spec(spec)
spec.loader.exec_module(helper)
assert helper.OWNER == 'TYPE-REFERENCE-BOOK.1.2.23.4.36'
helper.OWNER = OWNER
reports, identities, offset = [], {}, 0
for name in names:
    end = child.stdout.index(b'\n', offset)
    blob, kind, count = child.stdout[offset:end].decode().split()
    count = int(count)
    body = child.stdout[end + 1:end + 1 + count]
    assert kind == 'blob' and blob == tree[name]['blob']
    assert hashlib.sha1(b'blob ' + str(len(body)).encode() + b'\0' + body).hexdigest() == blob
    assert child.stdout[end + 1 + count:end + 2 + count] == b'\n'
    offset = end + 2 + count
    assert Path(name).read_bytes() == body
    identity = Path(name).stem
    identities[identity] = dict(path=name, revision=HEAD, **tree[name], bytes=len(body), sha256=hashlib.sha256(body).hexdigest())
    proposal = helper.propose(identity, body)
    if proposal.get('compatible'):
        content = body.split(b'## Current Frontier\n', 1)[0]
        starts = list(re.finditer(rb'^- ID: `([^`\n]+)`\n', content, re.M))
        nodes = {match[1].decode(): content[match.start():starts[index + 1].start() if index + 1 < len(starts) else len(content)]
                 for index, match in enumerate(starts)}
        unsafe, noncore = [], set()
        for selected in proposal['selected']:
            key = selected['id']
            if not re.fullmatch(re.escape(identity) + r'(?:\.[0-9]+)*', key):
                unsafe.append(dict(id=key, reason='unsupported native ID'))
            labels = [label for label, value in helper.fields(nodes[key])]
            contracts = [label for label in labels if label in ('Scope', 'Depends on', 'Requires', 'Preconditions', 'Contract', 'Authority')]
            if contracts:
                unsafe.append(dict(id=key, contracts=contracts))
            noncore.update(label for label in labels if label not in helper.CORE)
        proposal.update(compatible=not unsafe, extra_contract_exclusions=unsafe,
                        selected_noncore_labels=sorted(noncore))
    reports.append(proposal)
assert offset == len(child.stdout)
choices = sorted((row for row in reports if row.get('compatible')), key=lambda row: -row['proposed_saved_bytes'])
assert choices
(BASE / 'larger-source-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')
(BASE / 'larger-qualification.json').write_text(json.dumps(dict(
    owner=OWNER, activation=HEAD, sources=reports, proposed_tree=choices[0]['tree'],
    limits='Proposed current-text reduction only; actual writer and independent preservation remain required. Original small proposals and alias diagnostic stay unchanged.'), indent=2, sort_keys=True) + '\n')
print(json.dumps([dict(tree=row['tree'], selected=len(row['selected']), saved=row['proposed_saved_bytes'],
                       noncore=row['selected_noncore_labels']) for row in choices[:10]], indent=2))
