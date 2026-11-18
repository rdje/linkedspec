"""One-shot census. Preserve originals and record exact dated receipt identities."""
import hashlib
import json
from pathlib import Path
import subprocess
from evidence import BASE, CURRENT, ENV, HEAD, archive, identity, save

assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], env=ENV, text=True).strip() == HEAD
root = Path('.linkedspec-data/push-monitor')
paths = sorted(root.glob('*/outgoing-estimate.pack'))
assert len(paths) == 53 and paths[-1].parent.name == CURRENT
older = paths[:-1]
assert len(older) == 52 and all(path.parent.name < CURRENT for path in older)
other_packs = sorted(path for path in root.glob('*/*.pack') if path not in paths)
inputs = list(BASE.glob('*.py')) + [BASE / 'PLAN.md']
inputs += [path.parent / 'result.json' for path in paths]
inputs += [Path(name) for name in ('tools/run_python_project_data.sh', 'tools/project_data_run.sh',
                                  'tools/project_data_env.sh', 'tools/host_ram_usage.sh')]
archive('freeze', inputs)
rows = []
for path in older:
    before = identity(path)
    receipt = json.loads((path.parent / 'result.json').read_bytes())
    with path.open('rb') as stream:
        digest = hashlib.file_digest(stream, 'sha256').hexdigest()
    assert identity(path) == before, 'source changed during census'
    assert digest == receipt['pack_sha256'] and before['size'] == receipt['estimated_non_thin_pack_bytes']
    rows.append(dict(path=str(path), bytes=before['size'], sha256=digest, identity=before))
    print(json.dumps(dict(frozen=len(rows), path=str(path), bytes=before['size'])), flush=True)
for row in rows:
    assert identity(Path(row['path'])) == row['identity'], 'cohort movement during census'
excluded = [dict(path=str(path), reason='current operational estimate' if path in paths else
                 'separate native no-sparse proof; owner30 retained', identity=identity(path))
            for path in paths[-1:] + other_packs]
save('cohort.json', dict(activation=HEAD, sources=rows, excluded_packs=excluded,
                         bytes=sum(row['bytes'] for row in rows),
                         selected=max(rows, key=lambda row: row['bytes'])['path']))
print(json.dumps(dict(result='PASS', cohort=len(rows), bytes=sum(row['bytes'] for row in rows),
                      selected=max(rows, key=lambda row: row['bytes'])['path'])), flush=True)
