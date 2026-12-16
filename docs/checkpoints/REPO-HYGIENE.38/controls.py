"""Exercise the cleanup guard without putting real output at risk."""

import os
from pathlib import Path
import runpy


module = runpy.run_path('docs/checkpoints/REPO-HYGIENE.38/copies_cleanup.py')
scratch = Path(os.environ['TMPDIR']).relative_to(Path.cwd())
control = scratch / 'cleanup-control'
control.mkdir()
outside = scratch / 'keep.txt'
outside.write_text('keep exactly')


def refuses(message):
    try:
        dict(module['directories'](control))
    except ValueError as error:
        assert message in str(error), error
    else:
        raise AssertionError(f'cleanup accepted {message}')


(control / 'unknown-link').symlink_to('../keep.txt')
refuses('unexpected link')
assert outside.read_text() == 'keep exactly'
(control / 'unknown-link').unlink()
(control / '.git').write_text('simulated boundary')
refuses('nested Git repository')
(control / '.git').unlink()
(control / 'symlink-target').mkdir()
(control / 'symlink-parent').symlink_to('symlink-target', target_is_directory=True)
assert dict(module['directories'](control, {Path('symlink-parent')})) == {}
module['remove_directory'](control)
assert outside.read_text() == 'keep exactly'
assert module['live'](os.getpid())
print('Cleanup controls passed for unknown links, repository boundaries, scoped removal and live PIDs.')
