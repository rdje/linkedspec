"""Resolve only the two evolved historical monitor sources through exact Git bytes.

The original sealed observations and identities are unchanged. This helper does
not treat the current monitor or reviewer as their historical producer bodies.
"""
import hashlib
from pathlib import Path
import subprocess

REVISION = '1c8a64295f27dd8a04abb434159bb40c2b0afe41'
EVOLVED = frozenset('docs/checkpoints/publication-size-monitor-2026-11-12/' + name
                    for name in ('measure.py', 'review.py'))


def preimage(root, name, identity):
    if name not in EVOLVED:
        raise ValueError('source is not admitted to this historical binding')
    if set(identity) != {'bytes', 'sha256', 'mode'}:
        raise ValueError('historical source identity schema')
    if (type(identity['bytes']) is not int or identity['bytes'] < 0
            or type(identity['mode']) is not int):
        raise ValueError('historical source numeric identity')
    root = Path(root)
    subprocess.run(['git', '-C', str(root), 'merge-base', '--is-ancestor', REVISION, 'HEAD'], check=True,
                   stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    entry = subprocess.check_output(['git', '-C', str(root), 'ls-tree', '-z', REVISION, '--', name])
    if entry.count(b'\0') != 1:
        raise ValueError('historical source membership')
    header, path = entry[:-1].split(b'\t', 1)
    mode, kind, blob = header.decode().split()
    if path.decode() != name or kind != 'blob' or mode not in ('100644', '100755'):
        raise ValueError('historical source kind/path')
    body = subprocess.check_output(['git', '-C', str(root), 'cat-file', 'blob', blob])
    if (len(body) != identity['bytes'] or hashlib.sha256(body).hexdigest() != identity['sha256']
            or int(mode, 8) & 0o777 != identity['mode']):
        raise ValueError('historical source bytes/mode differ')
    return body
