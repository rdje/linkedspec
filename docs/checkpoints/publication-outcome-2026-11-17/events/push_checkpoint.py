"""One-shot authorized checkpoint publication and dated read-back."""
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
assert not (BASE / 'push-command.json').exists(), 'do not replay a publication attempt'
assert not (BASE / 'push-before.tar.gz').exists(), 'one-shot capture already exists'
paths = [Path(__file__).relative_to(ROOT), BASE / 'remote_probe.py',
         Path('.githooks/pre-push'), Path('tools/verification_receipt.sh'),
         Path('tools/project_data_env.sh'), Path('tools/project_data_run.sh'),
         Path('tools/run_python_project_data.sh'), Path('tools/host_ram_usage.sh'),
         Path('docs/checkpoints/publication-size-monitor-2026-11-12/measure.py'),
         Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md'), Path('MEMORY.md'),
         Path('docs/knowledge/publication-approximate-budget.md'),
         Path('docs/knowledge/github-size-safe-publication.md'),
         Path('.github/workflows/ci.yml'),
         Path('docs/decisions/0004-hosted-ci-disabled-local-gate.md'),
         BASE / 'ci-command.json', BASE / 'ci-result.json',
         BASE / 'prepush-size.stdout', BASE / 'prepush-size.stderr',
         BASE / 'committed.receipt']
inputs = []
with tarfile.open(BASE / 'push-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        data = path.read_bytes()
        inputs.append(dict(path=str(path), bytes=len(data), sha256=hashlib.sha256(data).hexdigest(),
                           mode=oct(path.stat().st_mode & 0o7777)))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'push-inputs.json').write_text(json.dumps(inputs, indent=2) + '\n')
overrides = dict(GIT_TERMINAL_PROMPT='0', CARGO_BUILD_JOBS='1', RUST_TEST_THREADS='1')
environment = dict(os.environ, **overrides)

def run(argv, label):
    context = dict(argv=argv, cwd='.', environment_overrides=overrides,
                   started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(context, indent=2) + '\n')
    with (BASE / (label + '-stdout.log')).open('xb') as out, (BASE / (label + '-stderr.log')).open('xb') as err:
        child = subprocess.run(argv, cwd=ROOT, env=environment, stdout=out, stderr=err)
    context.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(context, indent=2) + '\n')
    assert child.returncode == 0, label + ' failed; actual channels retained'
    return (BASE / (label + '-stdout.log')).read_bytes()

head = '3e04f0830abb0338542027d7bf2d2634c34596e7'
old = '4683555ec51f04b8977812ce4e984c5cc6e6f42c'
assert run(['git', 'status', '--porcelain=v1'], 'prepush-status') == b''
assert run(['git', 'symbolic-ref', '--short', 'HEAD'], 'prepush-branch').strip() == b'main'
refs = run(['git', 'rev-parse', 'HEAD', 'refs/remotes/origin/main', 'HEAD^{tree}'], 'prepush-refs').decode().splitlines()
assert refs[:2] == [head, old]
run(['bash', 'tools/verification_receipt.sh', 'check-head'], 'prepush-receipt')
assert Path('git_message_brief.txt').read_bytes() == b''
size = json.loads((BASE / 'prepush-size.stdout').read_text())
assert size['head'] == head and size['cached_origin_main'] == old
assert size['estimated_non_thin_pack_bytes'] < 2_000_000_000
ram = int(run(['bash', 'tools/host_ram_usage.sh'], 'prepush-ram'))
assert ram < 90, 'defer transfer and assess available host headroom'
probe = ['bash', 'tools/run_python_project_data.sh', str(BASE / 'remote_probe.py')]
run(probe + ['before-push'], 'prepush-probe')
assert json.loads((BASE / 'before-push-remote-result.json').read_text())['head'] == old
argv = ['git', '-c', 'pack.threads=1', '-c', 'pack.windowMemory=64m',
        '-c', 'push.followTags=false', 'push', '--porcelain', '--progress',
        '--recurse-submodules=no', 'origin', 'HEAD:refs/heads/main']
run(argv, 'push')
run(probe + ['after-push'], 'postpush-probe')
ssh = json.loads((BASE / 'after-push-remote-result.json').read_text())
assert ssh['head'] == head
api = json.loads(run(['gh', 'api', 'repos/rdje/linkedspec/git/ref/heads/main',
                     '--jq', '{ref,object:{sha:.object.sha,type:.object.type}}'], 'postpush-api-ref'))
assert api['ref'] == 'refs/heads/main' and api['object']['sha'] == head
runs = json.loads(run(['gh', 'api', 'repos/rdje/linkedspec/actions/runs?head_sha=' + head + '&per_page=20',
                      '--jq', '{total_count,workflow_runs:[.workflow_runs[]|{id,status,conclusion,head_sha,html_url}]}'], 'postpush-actions'))
assert all(row['head_sha'] == head for row in runs['workflow_runs'])
after = run(['git', 'rev-parse', 'HEAD', 'refs/remotes/origin/main'], 'postpush-refs').decode().splitlines()
assert after == [head, head]
assert run(['git', 'status', '--porcelain=v1'], 'postpush-status') == b''
run(['bash', 'tools/verification_receipt.sh', 'check-head'], 'postpush-receipt')
result = dict(result='PASS', published_head=head, previous_remote=old,
              ssh_head=ssh['head'], api_head=api['object']['sha'], local_refs=after,
              hosted_runs=runs['total_count'], observed_utc=datetime.now(timezone.utc).isoformat(),
              estimated_non_thin_pack_bytes=size['estimated_non_thin_pack_bytes'],
              limits='Dated publication/read-back and default canonical proof only. Estimate is not wire size. Optional expanded matrices, source discovery/registration and full native/physical/input-origin admission remain separately open.')
(BASE / 'publication-result.json').write_text(json.dumps(result, indent=2) + '\n')
print(json.dumps(result, sort_keys=True), flush=True)
