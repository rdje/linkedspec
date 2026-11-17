"""Readonly recovery of the actual dependency-field projection diagnostic."""
import gzip
import hashlib
import json
from pathlib import Path
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent
with tarfile.open(BASE / 'qualification-producers.tar.gz') as archive:
    for name, identity in json.loads((BASE / 'qualification-producers.json').read_text()).items():
        member = archive.getmember(name)
        body = archive.extractfile(member).read()
        assert len(body) == identity['bytes'] and hashlib.sha256(body).hexdigest() == identity['sha256']
        assert member.mode == identity['mode']
source = gzip.decompress((BASE / 'source-REPO-ROOT-PATH-PORTABILITY.md.gz').read_bytes())
identity = json.loads((BASE / 'qualification-sources.json').read_text())['REPO-ROOT-PATH-PORTABILITY']
assert subprocess.check_output(['git', 'cat-file', 'blob', identity['blob']]) == source
assert hashlib.sha256(source).hexdigest() == identity['sha256']
alias_before = gzip.decompress((BASE / 'dependency-alias-before.md.gz').read_bytes())
canonical_before = gzip.decompress((BASE / 'dependency-canonical-before.md.gz').read_bytes())
assert alias_before in source
assert alias_before.replace(b'  Depends on:', b'  Dependencies:', 1) == canonical_before
for case, expected_exit, preserved in [('alias', 1, False), ('canonical', 0, True)]:
    before = gzip.decompress((BASE / ('dependency-' + case + '-before.md.gz')).read_bytes())
    after = gzip.decompress((BASE / ('dependency-' + case + '-after.md.gz')).read_bytes())
    expected = b'  Depends on: `.0`' if case == 'alias' else b'  Dependencies: `.0`'
    assert expected in before.splitlines() and (expected in after.splitlines()) == preserved
    assert int((BASE / ('dependency-' + case + '-exit.txt')).read_text()) == expected_exit
    observation = json.loads(gzip.decompress((BASE / ('dependency-' + case + '-stdout.gz')).read_bytes()))
    assert observation['preserved'] == preserved
    error = gzip.decompress((BASE / ('dependency-' + case + '-stderr.gz')).read_bytes())
    assert (b'dependency contract removed by closed narrative projection' in error) if case == 'alias' else error == b''
intake = json.loads((BASE / 'dependency-intake.json').read_text())
assert intake['repair_owner'] == 'TYPE-REFERENCE-BOOK.1.2.23.4.39'
print(json.dumps(dict(result='PASS', actual_alias='RED1', canonical_spelling='GREEN0',
                      source='unchanged retained14faadc4 node', repair_owner=intake['repair_owner'],
                      scope='One actual dependency declaration and one spelling control; shared guard repair remains pending.'), sort_keys=True))
