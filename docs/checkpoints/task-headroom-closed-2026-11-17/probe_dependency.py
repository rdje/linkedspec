"""Readonly projection probe for one retained legacy dependency declaration."""
import argparse
import gzip
import json
from pathlib import Path
import sys

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
parser = argparse.ArgumentParser()
parser.add_argument('--case', choices=('alias', 'canonical'), required=True)
args = parser.parse_args()
source = gzip.decompress((BASE / 'source-REPO-ROOT-PATH-PORTABILITY.md.gz').read_bytes())
identity = b'- ID: `REPO-ROOT-PATH-PORTABILITY.1.1`\n'
start = source.index(identity)
end = source.index(b'\n- ID:', start + 1)
body = source[start:end]
if args.case == 'canonical':
    assert body.count(b'  Depends on:') == 1
    body = body.replace(b'  Depends on:', b'  Dependencies:', 1)
label = b'  Depends on:' if args.case == 'alias' else b'  Dependencies:'
expected = next(line for line in body.splitlines() if line.startswith(label))
sys.path.insert(0, str(ROOT / 'tools'))
from task_narrative import compact_epoch

rendered = compact_epoch(body, 'REPO-ROOT-PATH-PORTABILITY',
                         'REPO-ROOT-PATH-PORTABILITY.1.1', 'TYPE-REFERENCE-BOOK.1.2.23.4.38')
for suffix, value in [('before', body), ('after', rendered)]:
    target = BASE / ('dependency-' + args.case + '-' + suffix + '.md.gz')
    assert not target.exists()
    target.write_bytes(gzip.compress(value, mtime=0))
preserved = expected in rendered.splitlines()
print(json.dumps(dict(case=args.case, expected=expected.decode(), preserved=preserved,
                      scope='One actual retained closed node; only the field spelling differs in the canonical control.'), sort_keys=True), flush=True)
assert preserved, 'dependency contract removed by closed narrative projection'
