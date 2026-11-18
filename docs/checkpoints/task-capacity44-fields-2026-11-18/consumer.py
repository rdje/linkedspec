"""One-shot direct-dependent metadata parser check, without a fresh source audit."""
import gzip
import hashlib
import json
from pathlib import Path
import stat
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
CARD = Path('docs/knowledge/conformance-source-reading-coverage.md')
paths = [BASE / name for name in ('consumer.py', 'scope_consumer.py', 'source.md.gz', 'proposal.md.gz')]
paths += [CARD, Path('docs/tasks/CONFORMANCE-SOURCE-READING.md'),
          Path('tools/run_python_project_data.sh'), Path('tools/project_data_run.sh'), Path('tools/project_data_env.sh')]
identities = {}
with tarfile.open(BASE / 'consumer-inputs.tar.gz', 'x:gz') as archive:
    for path in paths:
        assert not path.is_symlink() and path.stat().st_dev == Path.cwd().stat().st_dev
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'consumer-input-identities.json').write_text(json.dumps(identities, sort_keys=True, indent=2) + '\n')
from scope_consumer import scopes
before = gzip.decompress((BASE / 'source.md.gz').read_bytes())
after = gzip.decompress((BASE / 'proposal.md.gz').read_bytes())
card = CARD.read_bytes()
assert Path('docs/tasks/CONFORMANCE-SOURCE-READING.md').read_bytes() == after
original, current = scopes(before, card), scopes(after, card)
assert original == current and len(current) == 143
damaged = after.replace(b'  Scope: ', b'  Scope: CHANGED ', 1)
assert scopes(damaged, card) != original, 'effective Scope change RED'
result = dict(result='PASS', groups=143, canonical_scope_inputs_unchanged=True,
              scope_change='RED', card_sha256=hashlib.sha256(card).hexdigest(),
              limits='Task parser inputs only; no current source-identity/range audit, new reading credit or runtime proof.')
(BASE / 'consumer-result.json').write_text(json.dumps(result, sort_keys=True, indent=2) + '\n')
print(json.dumps(result, sort_keys=True))
