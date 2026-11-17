"""Capture the actual canonical invocation without changing its staged candidate."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
assert not (BASE / 'ci-exit.txt').exists()
fingerprint = subprocess.check_output(['bash', 'tools/verification_receipt.sh', 'fingerprint'], text=True).strip()
assert fingerprint == '9b54456a4bf2588526943a2208094de428ef4e28 66171f208ce60e807d7a33365c7d1b71f2250100453134825083ed0bbe4dfa6a'
patch = subprocess.check_output(['git', 'diff', '--cached', '--binary', '--full-index', '--no-ext-diff', 'HEAD'])
assert hashlib.sha256(patch).hexdigest() == fingerprint.split()[1]
(BASE / 'candidate.patch.gz').write_bytes(gzip.compress(patch, mtime=0))
with tarfile.open(BASE / 'producer-before.tar.gz', 'x:gz') as archive:
    for path in (Path(__file__).relative_to(ROOT), Path('tools/run_ci_local.sh'),
            Path('tools/verification_receipt.sh'), Path('tools/project_data_env.sh'),
            Path('tools/run_python_project_data.sh'), Path('tools/project_data_run.sh'),
            Path('.githooks/pre-commit'), Path('.githooks/post-commit'), Path('.githooks/pre-push')):
        archive.add(path, arcname=str(path), recursive=False)
argv = ['bash', 'tools/run_ci_local.sh']
overrides = dict(CARGO_BUILD_JOBS='1', RUST_TEST_THREADS='1')
context = dict(argv=argv, cwd='.', environment_overrides=overrides, fingerprint=fingerprint,
    started_utc=datetime.now(timezone.utc).isoformat(),
    scope='Canonical driver for exact staged candidate, serial Rust scheduling. Discovery/registration/native admission remains separately open.',
    limits='Project sources recover through committed base plus exact staged patch. Full native/cache/toolchain/OS/outer-first-use/per-read/source-origin/physical input closure remains4.2/SESSION5.')
(BASE / 'ci-command.json').write_text(json.dumps(context, indent=2) + '\n')
environment = dict(os.environ, **overrides)
print('Starting canonical gate for exact staged candidate ' + fingerprint, flush=True)
with (BASE / 'ci-stdout.log').open('xb') as output, (BASE / 'ci-stderr.log').open('xb') as error:
    child = subprocess.run(argv, cwd=ROOT, env=environment, stdout=output, stderr=error)
(BASE / 'ci-exit.txt').write_text(str(child.returncode) + '\n')
context['ended_utc'] = datetime.now(timezone.utc).isoformat()
context['exit'] = child.returncode
(BASE / 'ci-result.json').write_text(json.dumps(context, indent=2) + '\n')
print('Canonical gate exit: ' + str(child.returncode), flush=True)
raise SystemExit(child.returncode)
