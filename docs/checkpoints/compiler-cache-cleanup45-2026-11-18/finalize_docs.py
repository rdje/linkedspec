"""Route cleanup explanation within the existing CI chapter's strict budget."""
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
CI = Path('docs/linkedspec-book/src/development/local-ci-and-regression.md')
WORKFLOW = Path('docs/linkedspec-book/src/development/documentation-workflow.md')
assert not (BASE / 'book-routing-inputs.tar.gz').exists()
ids = {}
with tarfile.open(BASE / 'book-routing-inputs.tar.gz', 'x:gz') as archive:
    for path in (Path(__file__).resolve().relative_to(Path.cwd()), CI, WORKFLOW):
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'book-routing-input-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')
text = CI.read_text()
start = text.index('An explicitly requested November18 cleanup removes only')
end = text.index('Existing project-owned data outside the repository filesystem', start)
note = text[start:end]
CI.write_text(text[:start] + text[end:])
assert CI.read_bytes() == subprocess.check_output(['git', 'show', 'HEAD:' + str(CI)]), 'CI chapter unchanged at its exact existing bound'
WORKFLOW.write_text(WORKFLOW.read_text().rstrip() + '\n\n## Safe artifact cleanup\n\n' + note)
(BASE / 'book-routing.json').write_text(json.dumps(dict(result='PASS', scope='Cleanup explanation routed to Documentation Workflow; CI chapter returns byte-exact to activation HEAD and its existing strict bound. Actual first candidate inputs retained.'), indent=2) + '\n')
print('Cleanup explanation routed; CI chapter is activation-exact.')
