"""One-shot strict qualification of six historical task-data sources."""
import gzip
import hashlib
import json
from pathlib import Path
import re
import stat
import subprocess
import sys
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
HEAD = 'b22c39a0620024b49561a883de44048bf8afc310'
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.42'
TREES = ['METHOD-LIKE-DSL-MIGRATION', 'MDBOOK-FORMAT-CORRECTNESS', 'MEMORY-ARCHITECTURE-DOC',
         'PHASE1-PARSER-CORE-ISOLATION', 'CONSUMER-REPORT-DELIVERY', 'PLUGIN-ACTION-MIGRATION']
CORE = ('Status', 'Goal', 'Acceptance', 'Dependencies', 'Children', 'Parent', 'Verification tier',
        'Focused checks', 'Canonical trigger', 'Claim verification', 'Commit', 'Commit subject',
        'Planned verification tier', 'Planned focused checks', 'Planned canonical trigger',
        'Planned claim verification', 'Superseded by')
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'qualification-before.tar.gz').exists(), 'one-shot qualifier'


def sha(body):
    return hashlib.sha256(body).hexdigest()


def freeze(paths):
    identities = {}
    with tarfile.open(BASE / 'qualification-before.tar.gz', 'x:gz') as archive:
        for path in sorted(set(paths)):
            assert not path.is_symlink() and path.stat().st_dev == Path.cwd().stat().st_dev
            body = path.read_bytes()
            identities[str(path)] = dict(bytes=len(body), sha256=sha(body), mode=stat.S_IMODE(path.stat().st_mode))
            archive.add(path, arcname=str(path), recursive=False)
    (BASE / 'qualification-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')


def split_source(body):
    assert body.count(b'## Current Frontier\n') == 1, 'exact frontier boundary required'
    content, tail = body.split(b'## Current Frontier\n')
    starts = []
    offset = 0
    for line in content.splitlines(keepends=True):
        if line.lstrip(b' \t').startswith(b'- ID: '):
            assert line.startswith(b'- ID: '), 'indented definition excluded under41'
            match = re.fullmatch(rb'- ID: `([^`\n]+)`\n', line)
            assert match, 'unqualified definition spelling'
            starts.append((match[1].decode(), offset))
        offset += len(line)
    assert starts and len({key for key, offset in starts}) == len(starts), 'unique complete ID population'
    nodes = {key: content[offset: starts[index + 1][1] if index + 1 < len(starts) else len(content)]
             for index, (key, offset) in enumerate(starts)}
    return content[:starts[0][1]], nodes, b'## Current Frontier\n' + tail


def fields(node):
    rows = []
    for line in node.splitlines(keepends=True)[1:]:
        match = re.match(rb'^  ([A-Za-z][A-Za-z /()-]*):', line)
        if match:
            rows.append((match[1].decode(), line))
        elif line.startswith((b'    ', b'\t')):
            assert rows, 'continuation before field'
            rows[-1] = (rows[-1][0], rows[-1][1] + line)
        else:
            assert not line.strip(), 'unqualified node content'
    for label in CORE:
        assert sum(name == label for name, value in rows) <= 1, 'duplicate contract field'
    return rows


def verify(before, after, tree, epoch, selected):
    prefix, old, tail = split_source(before)
    after_prefix, current, after_tail = split_source(after)
    assert list(old) == list(current), 'ordered complete ID population'
    assert prefix == after_prefix, 'complete prefix'
    assert tail == after_tail, 'complete frontier and tail'
    for key, node in old.items():
        old_fields = fields(node)
        if key not in selected:
            assert current[key] == node, 'complete unselected body'
            continue
        assert {name for name, value in old_fields} - set(CORE) == {'Verification'}, 'commentary-only selection'
        current_fields = fields(current[key])
        for label in CORE:
            assert [value for name, value in old_fields if name == label] == [value for name, value in current_fields if name == label], 'contract ' + label
        pointer = (f'  Narrative epoch: `{epoch}`; exact accepted source via '
                   f'`bash tools/run_python_project_data.sh tools/read_task_narrative.py '
                   f'--tree {tree} --epoch {epoch} --id {key}`.\n\n').encode()
        expected = node.splitlines(keepends=True)[0] + b''.join(value for name, value in old_fields if name in CORE) + pointer
        assert current[key] == expected, 'exact selected pointer'
    return dict(ids=len(old), selected=len(selected), unselected=len(old) - len(selected), tail_bytes=len(tail))


paths = [Path(__file__).relative_to(Path.cwd()), Path('tools/task_narrative.py'), Path('tools/migrate_task_narrative.py'),
         Path('tools/read_task_narrative.py'), Path('tools/run_python_project_data.sh'), Path('tools/project_data_run.sh'),
         Path('tools/project_data_env.sh'), Path('docs/decisions/0139-approved-archive-reference-contracts.md'),
         Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md'), Path('MEMORY.md')]
paths += [Path('docs/tasks') / (tree + '.md') for tree in TREES]
for path in sorted(Path('docs/history/task-narrative-epochs').glob('*.json')):
    row = json.loads(path.read_bytes())
    paths += [path, Path(row['source_path'])]
freeze(paths)
sys.path.insert(0, 'tools')
import task_narrative as native
assert tuple(native.CORE) == CORE, 'adopted contract population'

results = []
for number, tree in enumerate(TREES, 1):
    epoch = OWNER + '.' + str(number)
    native.epoch_path(epoch)
    path = Path('docs/tasks') / (tree + '.md')
    assert not path.with_suffix('.index.jsonl').exists(), 'partitioned source excluded'
    body = path.read_bytes()
    metadata, name = subprocess.check_output(['git', 'ls-tree', '-z', HEAD, '--', str(path)])[:-1].split(b'\t')
    mode, kind, blob = metadata.split()
    assert name.decode() == str(path) and kind == b'blob'
    assert subprocess.check_output(['git', 'cat-file', 'blob', blob.decode()]) == body, 'clean source bytes'
    assert stat.S_IMODE(path.stat().st_mode) == int(mode, 8) & 0o777
    prefix, old, tail = split_source(body)
    native_prefix, native_nodes = native.nodes(body)
    assert native_prefix == prefix and native_nodes == old, 'independent complete source boundaries'
    rendered = {}
    selected = []
    for key, node in old.items():
        values = dict(fields(node))
        closed = re.match(rb'  Status: `(done|completed|closed|superseded)`', values.get('Status', b''))
        candidate = node
        if closed and b'  Narrative:' not in node and b'  Narrative epoch:' not in node:
            assert set(values) - set(CORE) <= {'Verification'}, 'operative or unknown field excluded under39'
            candidate = native.compact_epoch(node, tree, key, epoch)
        if len(candidate) < len(node):
            selected.append(key)
            rendered[key] = candidate
        else:
            rendered[key] = node
    assert selected, 'positive qualified capacity required'
    after = prefix + b''.join(rendered.values()) + tail
    result = verify(body, after, tree, epoch, selected)
    for label, value in [('source', body), ('proposal', after)]:
        (BASE / (tree + '-' + label + '.md.gz')).write_bytes(gzip.compress(value, mtime=0))
    result.update(tree=tree, epoch=epoch, source_path=str(path), source_commit=HEAD, source_blob=blob.decode(),
                  source_sha256=sha(body), source_bytes=len(body), mode=int(mode, 8) & 0o777,
                  after_sha256=sha(after), after_bytes=len(after), renewed_bytes=len(body) - len(after), selected_ids=selected)
    assert path.read_bytes() == body, 'qualification must not mutate target'
    results.append(result)
report = dict(result='PASS', owner=OWNER, source_commit=HEAD, qualification_only=True, sources=results,
              limits='Pure independently qualified proposals only. No epoch applied or public query executed. Original dated audits/tests/retirement/publication claims stay historical; no new runtime/native/physical admission. Guard39/41 and legacy8 remain open.')
(BASE / 'qualification.json').write_text(json.dumps(report, indent=2, sort_keys=True) + '\n')
print(json.dumps(dict(result='PASS', qualified_sources=len(results), proposed_renewed_bytes=sum(row['renewed_bytes'] for row in results),
                      targets_unchanged=True, qualification_only=True), sort_keys=True))
