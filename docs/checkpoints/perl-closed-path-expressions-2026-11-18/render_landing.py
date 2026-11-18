"""Verify the final readable book wording without rerunning source proofs."""
from datetime import datetime, timezone
import gzip
import hashlib
import html
import json
from pathlib import Path
import re
import stat
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.1'
BOOK = Path('docs/linkedspec-book/src/development/documentation-workflow.md')
assert not (BASE / 'book-landing-before.tar.gz').exists(), 'one-shot book landing'
paths = [Path(__file__).relative_to(ROOT), BOOK, BASE / 'REVIEW.md', BASE / 'validation.json',
         Path('docs/knowledge/perl-closed-path-expression-boundaries.md'),
         Path('tools/run_mdbook_local.sh'), Path('tools/update_reference_scope.py'),
         Path('tools/reference_scope.py'), Path('knowledge-map/scripts/gen_knowledge_map.sh')]
ids = {}
with tarfile.open(BASE / 'book-landing-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'book-landing-before-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')


def run(label, argv):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    child = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert child.returncode == 0, label + ' failed; channels retained'


assert json.loads((BASE / 'validation.json').read_bytes())['result'] == 'PASS'
run('book-landing-knowledge', ['bash', 'knowledge-map/scripts/gen_knowledge_map.sh'])
run('book-landing-render', ['bash', 'tools/run_mdbook_local.sh', '--dest-dir', 'book'])
rendered = Path('docs/linkedspec-book/book/development/documentation-workflow.html').read_bytes()
plain = re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]+>', '', rendered.decode())))
assert 'The actual corpus has 34 closed direct source expressions: 32 inputs and two outputs.' in plain
assert 'The 33 conditional target files exactly match the earlier 32 literal inputs plus one historical baseline' in plain
assert 'Every variable binding remains unqualified.' in plain
assert 'These source checks do not execute the inspected programs or helpers.' in plain
(BASE / 'book-landing.html.gz').write_bytes(gzip.compress(rendered, mtime=0))
run('book-landing-scope', ['bash', 'tools/run_python_project_data.sh', 'tools/update_reference_scope.py', '--owner', OWNER])
run('book-landing-diff', ['git', 'diff', '--check'])
(BASE / 'book-landing.json').write_text(json.dumps(dict(result='PASS', scope='Final book/card wording, rendering, Knowledge/scope and whitespace. Earlier source/model/probe/recovery/syntax results remain unchanged; mandatory normal hooks still govern landing.'), indent=2) + '\n')
print('Final readable book and scope checks PASS.')
