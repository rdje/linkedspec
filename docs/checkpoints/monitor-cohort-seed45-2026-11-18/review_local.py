"""Run the sealed monitor reviewer with its original relative input layout."""

import json
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

from evidence import BASE, PRIOR, ROOT

LOCAL = ROOT / '.linkedspec-data' / 'historical-artifacts'
IDENTITIES = BASE / 'review-input-identities.json'


def review_local():
    inputs = set(json.loads(IDENTITIES.read_bytes()))
    inputs.update(str(path) for path in (
        IDENTITIES, PRIOR / 'codec_qualified.py', PRIOR / 'recover_qualified.py',
    ))
    run = Path(os.environ['LINKEDSPEC_RUN_DIR']).resolve()
    if not run.is_relative_to(ROOT) or run.stat().st_dev != ROOT.stat().st_dev:
        raise ValueError('Historical review scratch must be on the project volume')

    with TemporaryDirectory(prefix='seed-review-', dir=run) as scratch:
        view = Path(scratch)
        for name in sorted(inputs):
            path = Path(name)
            if path.is_absolute() or '..' in path.parts:
                raise ValueError(f'Invalid historical input path: {name}')
            relocated = path.parent == BASE and (path.name == 'manifest.json' or path.suffix == '.part')
            source = (LOCAL if relocated else ROOT) / path
            if not source.is_file() or source.resolve() != source:
                raise ValueError(f'Unavailable local historical input: {source.relative_to(ROOT)}')
            target = view / path
            target.parent.mkdir(parents=True, exist_ok=True)
            target.hardlink_to(source)

        result = subprocess.run([sys.executable, str(BASE / 'review.py')], cwd=view)
        return result.returncode


if __name__ == '__main__':
    sys.exit(review_local())
