"""Finalize the lossless-channel disclosure and live dates before the retry."""
from datetime import datetime, timezone
import gzip
import json
from pathlib import Path
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.42'
CLAIM = Path('docs/claims') / (OWNER + '.json')
CARD = Path('docs/knowledge/six-source-task-data-epoch-boundary.md')
BOOK = Path('docs/linkedspec-book/src/development/documentation-workflow.md')
PART = Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
assert not (BASE / 'channel-docs-before.tar.gz').exists(), 'one-shot documentation finish'
assert not subprocess.check_output(['git', 'diff', '--cached', '--name-only']), 'refresh maintained scope before staging'
paths = [Path(__file__).relative_to(Path.cwd()), BASE / 'REVIEW.md', CLAIM, CARD, BOOK, PART,
         Path('MEMORY.md'), Path('CHANGES.md'), Path('DEVELOPMENT_NOTES.md'), Path('ROADMAP_V2.md'),
         BASE / 'landing-historical-stdout.gz', BASE / 'landing-historical-result.json', BASE / 'channel-representation.json']
with tarfile.open(BASE / 'channel-docs-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        archive.add(path, arcname=str(path), recursive=False)
assert json.loads((BASE / 'landing-historical-result.json').read_bytes())['exit'] == 0
result = json.loads(gzip.decompress((BASE / 'landing-historical-stdout.gz').read_bytes()))
claims = json.loads(CLAIM.read_bytes())
data_fields = {key: value for key, value in result.items() if key != 'channel_representation'}
assert json.loads(claims['claims'][0]['rederive']['result']) == data_fields, 'old data observations must stay exact'
command = 'bash tools/run_python_project_data.sh ' + str(BASE / 'review_landing.py')
claims['claims'][0]['rederive']['command'] = command
claims['claims'][0]['rederive']['granularity'] += ' The existing data result fields remain exact; the additional channel_representation output has its own claim below.'
gap = dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2',
    reason='Actual original channel/producer/checker/first failed hook/old claim inputs are retained before the representation repair, with the original full-index candidate patch and actual RED/GREEN channels. The independent landing reader is separately frozen before use. Full wildcard/native/transitive/OS/cache/physical/per-read/outer-first-use/source-origin custody remains4.2/SESSION5; this logical bridge does not close it.')
claims['claims'].append(dict(name='native-channel-lossless-representation',
    statement='The original publication traceback is retained byte-for-byte as gzip with relative metadata. The unchanged portability gate rejects the indexed raw channel and accepts the repaired indexed candidate; data-epoch observations are unchanged.',
    scope='One exact historical native stderr channel and the real focused gate observations, plus independent logical identity controls. No physical reclamation, all-input custody or complete normal-hook/canonical admission is asserted.',
    rederive=dict(status='checked', command=command, granularity='Independent original archive body/mode versus decompressed native channel and declared byte/SHA256 identity; original RED1/repaired GREEN0 and unchanged checker source.', result=json.dumps(result['channel_representation'], sort_keys=True)),
    falsify=dict(status='checked', hypothesis='Changed native bytes or a refreshed identity could pass, or a policy exception could hide the original path failure.',
        oracle='Original before-use archive body compared directly with the current decompressed channel, independently of the conversion producer; unchanged real portability checker.',
        red_control='Original indexed raw channel genuinely fails the existing gate. Wrong recovered body and wrong declared hash independently reject; the repaired indexed candidate exits0 with no checker change.'), durability=gap))
CLAIM.write_text(json.dumps(claims, indent=2) + '\n')
path = BASE / 'REVIEW.md'
text = path.read_text()
text = text.replace(str(BASE / 'review_qualified.py'), str(BASE / 'review_landing.py'))
text += ('\nThe first normal commit is rejected by the portability gate because the raw\n'
         'publication traceback contains the observed checkout identity. Its dedicated\n'
         'pre-commit process group is stopped after that known failure; the partial\n'
         'normal log and original indexed candidate survive in channel-before.tar.gz\n'
         'and channel-staged-before.patch.gz. The exact raw stderr is now retained as\n'
         'publication-stderr.txt.gz, with its original relative filename, bytes, mode\n'
         'and SHA256 in channel-representation.json. Compression is verified before\n'
         'removing only the redundant raw representation. No diagnostic text is\n'
         'rewritten. The actual unchanged path checker gives RED1/GREEN0; independent\n'
         'recovery verifies the original archive body and rejects two body/identity\n'
         'corruptions. Six-source data result fields remain exactly unchanged. This\n'
         'is representation repair, not a global artifact-retention review or native\n'
         'input-origin closeout. Normal hooks must pass on the final restaged candidate.\n')
path.write_text(text)
text = CARD.read_text()
assert text.count('date: 2026-11-17') == 1
text = text.replace('date: 2026-11-17', 'date: 2026-11-18')
text = text.replace('  - "where are the six historical task sources recovered"',
    '  - "where are the six historical task sources recovered"\n  - "why is the native publication traceback compressed"')
text = text.replace(str(BASE / 'review_qualified.py'), str(BASE / 'review_landing.py'))
text += ('\nNovember18 landing recovery also preserves the exact historical native traceback\n'
         'as gzip with repository-relative metadata. The real path gate rejects the\n'
         'raw indexed form and accepts the lossless representation under unchanged\n'
         'rules. The independent old-body/decompressed-body oracle and two effective\n'
         'corruptions protect byte identity. Original six-source values stay exact;\n'
         'complete wildcard/native/physical custody remains4.2/SESSION5.\n')
CARD.write_text(text)
text = BOOK.read_text()
marker = '\nThe qualified Phase6 documentation epoch keeps'
assert text.count(marker) == 1
paragraph = '\nPreserve actual native diagnostics as lossless compressed evidence with repository-relative filenames and byte identities. Observed machine paths remain historical payload data; relative metadata locates the artifact. The six-source landing retains its original traceback bytes and an independent recovery check while satisfying the unchanged portability gate. This logical representation proof leaves native-input custody under task 4.2.\n'
BOOK.write_text(text.replace(marker, paragraph + marker, 1))
text = PART.read_text()
old = '- Last updated: `2026-11-17`'
assert text.count(old) == 1
text = text.replace(old, '- Last updated: `2026-11-18`', 1)
old = 'Reader-name/legacy-owner draft refusals corrected with originals retained; legacy8/wildcard4.2 scheduled.'
assert text.count(old) == 1
text = text.replace(old, 'Reader/owner/path draft refusals corrected with originals and lossless channel retained; legacy8/wildcard4.2 scheduled.', 1)
PART.write_text(text)
path = Path('MEMORY.md')
text = path.read_text()
assert text.count('use readonly review_qualified.py') == 1
path.write_text(text.replace('use readonly review_qualified.py', 'use readonly review_landing.py', 1))
path = Path('ROADMAP_V2.md')
text = path.read_text()
assert text.count('November17 current PNT frontier:') == 1
path.write_text(text.replace('November17 current PNT frontier:', 'November18 current PNT frontier:', 1))
for name, title in [('CHANGES.md', 'preserve six historical task sources within existing limits'),
                    ('DEVELOPMENT_NOTES.md', 'separate task-data recovery from wildcard input custody')]:
    path = Path(name)
    text = path.read_text()
    old = '## 2026-11-17 — ' + title
    assert text.count(old) == 1
    text = text.replace(old, '## 2026-11-18 — ' + title, 1)
    old = ' Evidence: `' + str(BASE / 'REVIEW.md') + '`.'
    assert text.count(old) == 1
    text = text.replace(old, ' The original native traceback is preserved losslessly after an actual portability refusal; the unchanged focused path gate and independent channel bridge pass.' + old, 1)
    path.write_text(text)


def run(label, argv):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    result = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(result, channel), mtime=0))
    record.update(exit=result.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert result.returncode == 0, result.stderr.decode(errors='replace')


run('landing-index', ['perl', 'tools/update_task_tree_index.pl', '--tree', 'TYPE-REFERENCE-BOOK'])
run('landing-knowledge', ['bash', 'knowledge-map/scripts/gen_knowledge_map.sh'])
run('landing-book', ['bash', 'tools/run_mdbook_local.sh', '--dest-dir', 'book'])
run('landing-memory', ['bash', 'scripts/check_memory_architecture.sh'])
run('landing-changes', ['perl', 'tools/roll_document_history.pl', '--surface', 'change_history', '--check'])
run('landing-notes', ['perl', 'tools/roll_document_history.pl', '--surface', 'engineering_notes', '--check'])
run('landing-scope', ['bash', 'tools/run_python_project_data.sh', 'tools/update_reference_scope.py', '--owner', OWNER])
run('landing-diff', ['git', 'diff', '--check'])
print('Repaired recovery disclosures and November18 live documents PASS; normal commit retry remains.')
