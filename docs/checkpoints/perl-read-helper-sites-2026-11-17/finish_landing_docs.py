"""One-shot landing pointer/claim alignment; all earlier drafts remain archived."""
import gzip
import hashlib
import json
from pathlib import Path
import re
import stat
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.1'
CLAIM = Path('docs/claims/' + OWNER + '.json')
cards = [Path('docs/knowledge/' + name + '.md') for name in
    ('perl-read-helper-source-relations','perl-source-location-helper-pos-collision','ppi-sub-query-scheduled-source-heads')]
paths = [Path(__file__).resolve().relative_to(Path.cwd()), BASE/'REVIEW.md', Path('MEMORY.md'),
    Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md'), Path('CHANGES.md'), Path('DEVELOPMENT_NOTES.md'), CLAIM] + cards
assert not (BASE/'landing-docs-before.tar.gz').exists()
with tarfile.open(BASE/'landing-docs-before.tar.gz','x:gz') as packed:
    for path in paths:
        packed.add(path,arcname=str(path),recursive=False)
(BASE/'landing-docs-before-identities.json').write_text(json.dumps({str(p):dict(bytes=p.stat().st_size,
    sha256=hashlib.sha256(p.read_bytes()).hexdigest(),mode=stat.S_IMODE(p.stat().st_mode)) for p in paths},indent=2,sort_keys=True)+'\n')
for p in [Path('MEMORY.md')] + cards:
    text = p.read_text()
    assert 'review_qualified.py' in text
    p.write_text(text.replace('review_qualified.py','review_landing.py'))
p = cards[0]
p.write_text(p.read_text()+'\nCurrent landing forms remove exactly one blank EOF LF from each lexer and\nuse an equivalent zero-context diff. The exact native-used producer/diff\nbytes remain archived; readonly landing recovery checks the three-member\nbridge, two native output identities and three effective corruption controls.\n')
p = BASE/'REVIEW.md'
text = p.read_text().replace('review_qualified.py','review_landing.py')
text = text.replace('Use the qualified readonly reader; original review.py deliberately retains its\nsource-head refusal:',
    'Use the landing-qualified readonly reader. Prior reader bodies and their\nrecorded source-head and landing refusals remain historical:')
p.write_text(text+'\nThe staged whitespace check rejects one blank EOF LF in each lexer and three\nspace-only unified-diff context lines before any commit hook runs. Actual\nRED2/stdout/stderr and exact native-used sources/diff remain retained. Current\nlexer forms remove only that final LF; the current diff is the equivalent\nzero-context form. Landing recovery first validates original archive members,\nthen uses the exact declared landing forms only for live-file comparison.\nEvery other frozen input stays exact. Both old-location and twelve-specimen\nstatic lexer outputs match their earlier channels byte for byte; three\nnormalization population/EOF/diff corruptions reject. No original producer\nidentity/result is refreshed and no whitespace rule or hook is bypassed.\n')
p = Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
text = p.read_text()
a = text.index('- ID: `'+OWNER+'`')
b = text.index('\n- ID:',a+1)
node = re.sub(r'^  Instrument corrections \(fixed\):.*$',
    '  Instrument corrections (fixed): Native pos/location, Scheduled source-head and staged EOF/diff whitespace refusals retain old bytes/channels and qualified recoveries. Evidence records RED/GREEN, exact landing bridge and native output identity.',text[a:b],flags=re.M)
p.write_text(text[:a]+node+text[b:])
for name in ('CHANGES.md','DEVELOPMENT_NOTES.md'):
    p = Path(name)
    text = p.read_text()
    a = text.index(OWNER+':')
    b = text.index('\n## ',a)
    entry = text[a:b]
    assert ' Evidence:' in entry
    entry = entry.replace(' Evidence:', ' Staged whitespace repair uses an exact archived-source landing bridge; controlled native outputs remain identical. Evidence:',1)
    p.write_text(text[:a]+entry+text[b:])
result = json.loads(gzip.decompress((BASE/'landing-review-stdout.gz').read_bytes()))
assert result['result']=='PASS' and result['current_source_inputs']==159
record = json.loads(CLAIM.read_bytes())
command = 'bash tools/run_python_project_data.sh '+str(BASE/'review_landing.py')
record['claims'][0]['rederive']['command'] = command+' --current'
record['claims'][0]['rederive']['result'] = json.dumps(result,sort_keys=True)
record['claims'][1]['rederive']['command'] = command
record['claims'][1]['statement'] += ' Three landing controls reject and both normalized lexer control outputs match retained native channels byte for byte.'
controls = json.loads(record['claims'][1]['rederive']['result'])
controls.update(landing_controls=result['landing_controls'],native_landing_equivalence='original location and twelve-specimen outputs byte-identical')
record['claims'][1]['rederive']['result'] = json.dumps(controls,sort_keys=True)
record['claims'][1]['falsify']['red_control'] += ' Normalization population/EOF-only/diff-equivalence corruptions separately reject.'
for claim in record['claims']:
    claim['durability']['reason'] += ' Exact native-used sources/diff remain archived; two EOF-LF removals and equivalent zero-context diff have a strict current-comparison bridge and observed controlled output identity. No original hash/result is refreshed.'
CLAIM.write_text(json.dumps(record,indent=2)+'\n')
print('landing pointers/claims: PASS')
