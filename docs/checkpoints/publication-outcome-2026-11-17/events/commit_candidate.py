"""Land the unchanged canonical candidate through the normal hooks, once."""
from datetime import datetime, timezone
import json
from pathlib import Path
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
assert (BASE / 'ci-exit.txt').read_text() == '0\n', 'canonical CI has not passed'
assert not (BASE / 'commit-command.json').exists(), 'one-shot commit already attempted'
assert subprocess.check_output(['bash', 'tools/verification_receipt.sh', 'fingerprint'], text=True).strip() == '9b54456a4bf2588526943a2208094de428ef4e28 66171f208ce60e807d7a33365c7d1b71f2250100453134825083ed0bbe4dfa6a'
with tarfile.open(BASE / 'commit-before.tar.gz', 'x:gz') as archive:
    for path in (Path(__file__).relative_to(ROOT), Path('git_message_brief.txt'),
                 Path('.githooks/pre-commit'), Path('.githooks/post-commit'),
                 Path('tools/verification_receipt.sh')):
        archive.add(path, arcname=str(path), recursive=False)
receipt = Path('.linkedspec-data/verification/canonical-v1.receipt')
(BASE / 'staged.receipt').write_bytes(receipt.read_bytes())
check = subprocess.run(['bash', 'tools/verification_receipt.sh', 'check-staged'], capture_output=True)
(BASE / 'commit-receipt-check.stdout').write_bytes(check.stdout)
(BASE / 'commit-receipt-check.stderr').write_bytes(check.stderr)
assert check.returncode == 0, 'exact staged receipt check failed'
argv = ['git', '--no-pager', 'commit', '-F', 'git_message_brief.txt']
context = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat(),
               limits='Normal hooks; native/physical/toolchain and complete input-origin closure remain4.2/SESSION5.')
(BASE / 'commit-command.json').write_text(json.dumps(context, indent=2) + '\n')
with (BASE / 'commit-stdout.log').open('xb') as output, (BASE / 'commit-stderr.log').open('xb') as error:
    child = subprocess.run(argv, cwd=ROOT, stdout=output, stderr=error)
if child.returncode == 0:
    Path('git_message_brief.txt').write_bytes(b'')
context.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
(BASE / 'commit-result.json').write_text(json.dumps(context, indent=2) + '\n')
if child.returncode == 0:
    (BASE / 'committed.receipt').write_bytes(receipt.read_bytes())
    print(subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip(), flush=True)
print('Normal commit exit: ' + str(child.returncode), flush=True)
raise SystemExit(child.returncode)
