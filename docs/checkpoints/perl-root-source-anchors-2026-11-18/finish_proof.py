"""Bind authored checks to actual request text, retaining both refused attempts."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE / 'final-before.tar.gz').exists(), 'one-shot final proof'
source = (BASE / 'oracle_qualified.py').read_text()
source = source.replace('def validate_specimens(specimens, native):', 'def validate_specimens(specimens, native, actual_sources=None):')
source = source.replace('for expected, document in zip(specimens, native[\'documents\']):', "for position, (expected, document) in enumerate(zip(specimens, native['documents'])):")
source = source.replace("nodes, source = document['nodes'], expected['source']", "nodes, source = document['nodes'], actual_sources[position] if actual_sources is not None else expected['source']\n        assert hashlib.sha256(source.encode()).hexdigest() == document['source_sha256'], 'authored actual-source identity'")
(BASE / 'oracle_final.py').write_text(source)
source = (BASE / 'review_qualified.py').read_text().replace('import oracle_qualified as oracle', 'import oracle_final as oracle')
source = source.replace('oracle.validate_specimens(specimens, changed_native)', "oracle.validate_specimens(specimens, changed_native, [row['source'] for row in changed_request['documents']])")
source = source.replace('inputs = retained()', '''inputs = retained()
    final_ids = json.loads((BASE / 'final-before-identities.json').read_bytes())
    with tarfile.open(BASE / 'final-before.tar.gz', 'r:gz') as archive:
        final_names = []
        for item in archive:
            body = archive.extractfile(item).read()
            row = final_ids[item.name]
            assert (len(body), hashlib.sha256(body).hexdigest(), stat.S_IMODE(item.mode)) == (row['bytes'], row['sha256'], row['mode']), 'final instrument archive'
            assert Path(item.name).read_bytes() == body and stat.S_IMODE(Path(item.name).stat().st_mode) == row['mode'], 'final instrument bytes'
            final_names.append(item.name)
    assert set(final_names) == set(final_ids), 'final instrument population' ''')
source = source.replace("damaged['documents'][0]['tokens'].pop()", "damaged['documents'][0]['tokens'].pop()")
(BASE / 'review_final.py').write_text(source)
inputs = [BASE / name for name in ('finish_proof.py', 'oracle_final.py', 'review_final.py')]
ids = {}
with tarfile.open(BASE / 'final-before.tar.gz', 'x:gz') as archive:
    for path in inputs:
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'final-before-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')
command = dict(argv=['bash', 'tools/run_python_project_data.sh', str(BASE / 'review_final.py'), '--current'], cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
(BASE / 'final-review-command.json').write_text(json.dumps(command, indent=2) + '\n')
child = subprocess.run(command['argv'], capture_output=True)
for channel in ('stdout', 'stderr'):
    (BASE / ('final-review-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
command.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
(BASE / 'final-review-result.json').write_text(json.dumps(command, indent=2) + '\n')
assert child.returncode == 0, child.stderr.decode()
print(child.stdout.decode())
