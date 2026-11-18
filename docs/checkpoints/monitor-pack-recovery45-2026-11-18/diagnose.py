"""Explain exact conservative refusals without interpreting program bytes."""
import gzip
import hashlib
import json
from pathlib import Path
import re
import stat
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
WORK = Path('.linkedspec-data/verification/monitor-pack-prototype45')
source = (BASE / 'codec.py').read_text()
source = source.replace('return None\n', "return {'refusal': 'range/dictionary bounds'}\n", 1)
source = source.replace('return None\n', "return {'refusal': 'literal gap', 'raw_offset': cursor, 'source_position': position, 'gap': gap}\n", 1)
source = source.replace('return operations if copied * 4 >= len(raw) * 3 else None', "return operations if copied * 4 >= len(raw) * 3 else {'refusal': 'copy coverage', 'copied': copied, 'raw_bytes': len(raw)}")
(BASE / 'diagnostic_codec.py').write_text(source)
inputs = [BASE / name for name in ('diagnose.py', 'diagnostic_codec.py', 'codec.py', 'manifest.json', 'source-before.json')]
inputs += sorted(BASE.glob('verify-*-stdout.gz'))
ids = {}
with tarfile.open(BASE / 'diagnostic-inputs.tar.gz', 'x:gz') as archive:
    for path in inputs:
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'diagnostic-input-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')
import diagnostic_codec

manifest = json.loads((BASE / 'manifest.json').read_bytes())
results = []
for index, packet in enumerate(manifest['sources']):
    hints = {}
    for line in gzip.decompress((BASE / ('verify-' + str(index) + '-stdout.gz')).read_bytes()).decode().splitlines():
        fields = line.split()
        if fields and re.fullmatch(r'[0-9a-f]{40,64}', fields[0]):
            hints[int(fields[4])] = fields
    offset = 0
    with Path(packet['path']).open('rb') as stream:
        for identifier in packet['ranges']:
            row = manifest['records'][identifier]
            size = row['raw_bytes']
            hint = hints.get(offset)
            if row['kind'] != 'literal' or size < 1024 * 1024 or not hint or hint[1] != 'blob':
                offset += size
                continue
            oid = hint[0]
            body_path = WORK / (oid + '.body')
            if not body_path.exists():
                offset += size
                continue
            body = body_path.read_bytes()
            stream.seek(offset)
            raw = stream.read(size)
            assert hashlib.sha256(raw).hexdigest() == identifier
            refusal = diagnostic_codec.recipe(raw, body)
            assert isinstance(refusal, dict)
            first = None
            for start in range(min(257, len(raw) - 63)):
                position = body.find(raw[start:start + 64])
                if position >= 0:
                    first = dict(raw_offset=start, dictionary_offset=position)
                    break
            # Content anchors are opaque byte equalities, not decoded source.
            anchors = {}
            at = body.find(b'\0')
            while 0 <= at <= len(body) - 64:
                anchors.setdefault(body[at:at + 64], at)
                at = body.find(b'\0', at + 1)
            matches, examples = 0, []
            at = raw.find(b'\0')
            while 0 <= at <= len(raw) - 64:
                position = anchors.get(raw[at:at + 64])
                if position is not None:
                    matches += 1
                    if len(examples) < 4:
                        examples.append(dict(raw_offset=at, dictionary_offset=position))
                at = raw.find(b'\0', at + 1)
            results.append(dict(source=packet['path'], source_offset=offset, raw_bytes=size, oid=oid,
                                resolved_bytes=len(body), native_fields=hint, refusal=refusal,
                                first_global_prefix_match=first, exact_zero_anchor_matches=matches, examples=examples))
            offset += size
(BASE / 'diagnostic-result.json').write_text(json.dumps(results, sort_keys=True, indent=2) + '\n')
print(json.dumps(results, sort_keys=True), flush=True)
