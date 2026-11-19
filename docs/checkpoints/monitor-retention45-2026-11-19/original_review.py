"""Run the exact old read-only reviewer against the evolved working sources."""
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[3]
NAME = 'docs/checkpoints/publication-size-monitor-2026-11-12/review.py'
REVISION = '1c8a64295f27dd8a04abb434159bb40c2b0afe41'
body = subprocess.check_output(['git', '-C', str(ROOT), 'show', REVISION + ':' + NAME])
exec(compile(body, str(ROOT / NAME), 'exec'), {'__file__': str(ROOT / NAME), '__name__': '__main__'})
