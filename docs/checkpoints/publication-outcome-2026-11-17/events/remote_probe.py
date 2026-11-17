"""Read the configured LinkedSpec main ref without exposing URL credentials."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
from urllib.parse import urlsplit

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
label = sys.argv[1]
assert label in ('initial', 'before-push', 'after-push')
assert not (BASE / (label + '-remote-exit.txt')).exists()
url = subprocess.check_output(['git', 'remote', 'get-url', 'origin'], text=True).strip()
if '://' in url:
    parsed = urlsplit(url); host, path = parsed.hostname, parsed.path.lstrip('/')
else:
    authority, path = url.split(':', 1); host = authority.rsplit('@', 1)[-1]
target = host + '/' + path
assert host == 'github.com' and path.lower() in ('rdje/linkedspec', 'rdje/linkedspec.git'), 'configured origin is not the expected LinkedSpec project'
argv = ['git', 'ls-remote', '--refs', 'origin', 'refs/heads/main']
overrides = dict(GIT_TERMINAL_PROMPT='0', GIT_OPTIONAL_LOCKS='0')
context = dict(argv=argv, cwd='.', environment_overrides=overrides, at_utc=datetime.now(timezone.utc).isoformat(),
    target=target, source_url_sha256=hashlib.sha256(url.encode()).hexdigest(),
    limits='Configured origin URL is sanitized; credentials/config/native/OS input custody is not claimed.')
(BASE / (label + '-remote-command.json')).write_text(json.dumps(context, indent=2) + '\n')
child = subprocess.run(argv, env=dict(os.environ, **overrides), stdout=subprocess.PIPE, stderr=subprocess.PIPE)
for channel in ('stdout', 'stderr'):
    (BASE / (label + '-remote-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
(BASE / (label + '-remote-exit.txt')).write_text(str(child.returncode) + '\n')
assert child.returncode == 0, 'remote read failed; full channels retained'
rows = child.stdout.decode().splitlines(); assert len(rows) == 1
head, ref = rows[0].split(); assert ref == 'refs/heads/main' and len(head) in (40, 64)
context.update(head=head, ref=ref, exit=child.returncode)
(BASE / (label + '-remote-result.json')).write_text(json.dumps(context, indent=2) + '\n')
print(json.dumps(dict(target=target, head=head, ref=ref, label=label), sort_keys=True))
