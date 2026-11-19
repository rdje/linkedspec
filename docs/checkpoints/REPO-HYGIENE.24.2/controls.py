"""Distinguishing cleanup refusals on small, owned same-volume specimens only."""
import copy
import importlib.util
import json
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
spec = importlib.util.spec_from_file_location('history_copy_cleanup', Path(__file__).with_name('cleanup.py'))
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
BASE = m.DATA / 'controls-qualified'
require = m.require
require(not os.path.lexists(BASE), 'existing controls; inspect before retry')
m.directory(m.DATA.relative_to(ROOT))
BASE.mkdir(mode=0o700)
m.DATA = BASE
revision, inputs = m.canonical_inputs()
source, expected = min(((path, item) for path, item in inputs.items()
                        if path.startswith('docs/history/changes/')), key=lambda item: item[1]['bytes'])
raw = m.git('cat-file', 'blob', expected['blob'])
results = []


def refused(label, callback, reason):
    try:
        callback()
    except (ValueError, OSError) as error:
        require(reason in str(error), 'wrong refusal for ' + label + ': ' + str(error))
        results.append(dict(control=label, result='RED', reason=str(error)))
    else:
        raise ValueError('accepted control: ' + label)


def fixture(label):
    root = BASE / label
    path = root / 'repaired-controls/change_history-fresh' / source
    path.parent.mkdir(parents=True)
    with path.open('xb') as stream:
        stream.write(raw)
    path.chmod(0o644)
    m.SOURCE = root.relative_to(ROOT).as_posix()
    rows = m.census()
    row = next(item for item in rows if item['kind'] == 'file')
    require(m.classify(row, inputs) == source, 'healthy canonical copy did not qualify')
    lib = m.support()
    root_row = next(item for item in rows if item['path'] == '.')
    directories = {item['path']: item['identity'] for item in rows if item['kind'] == 'dir'}
    return root, path, rows, row, lib, root_row, directories


def access_for(lib, root_row, directories):
    return lib.ConfinedTree(ROOT, m.SOURCE, root_row['identity'], directories)


def check_file(lib, root_row, directories, row):
    access = access_for(lib, root_row, directories)
    try:
        descriptor = access.open(row['path'])
        try:
            m.file_check(lib, descriptor, row)
        finally:
            os.close(descriptor)
    finally:
        access.close()


root, path, rows, row, lib, root_row, directories = fixture('healthy')
check_file(lib, root_row, directories, row)
bad = copy.deepcopy(row)
bad['sha256'] = '0' * 64
refused('incorrect expected payload digest', lambda: check_file(lib, root_row, directories, bad),
        'candidate payload changed')
bad_path = dict(row, path='authored-input/change_history-fresh/' + source)
require(m.classify(bad_path, inputs) is None, 'authored-looking namespace qualified')
results.append(dict(control='unrecognized fixture namespace', result='RED'))
require(path.read_bytes() == raw, 'healthy source copy changed')
refused('lexical directory escape', lambda: m.directory('..'), 'noncanonical directory')

root, path, rows, row, lib, root_row, directories = fixture('payload-change')
changed = bytes([raw[0] ^ 1]) + raw[1:]
path.write_bytes(changed)
bad = dict(row, identity=lib.identity(path.stat()))
refused('actual changed payload with current metadata',
        lambda: check_file(lib, root_row, directories, bad), 'candidate payload changed')
require(path.read_bytes() == changed, 'refusal removed changed input')

root, path, rows, row, lib, root_row, directories = fixture('replacement')
replacement = path.with_name(path.name + '.replacement')
replacement.write_bytes(raw)
os.replace(replacement, path)
refused('actual replaced candidate inode', lambda: check_file(lib, root_row, directories, row),
        'candidate identity changed')
require(path.read_bytes() == raw, 'replacement was removed')

root, path, rows, row, lib, root_row, directories = fixture('outside-link')
alias = BASE / 'held-outside-alias'
os.link(path, alias)
refused('actual added outside hardlink', lambda: check_file(lib, root_row, directories, row),
        'candidate identity changed')
linked_row = dict(row, identity=lib.identity(path.stat()))
require(m.classify(linked_row, inputs) is None, 'multiply-linked copy qualified')
require(alias.read_bytes() == path.read_bytes() == raw, 'hardlink payload changed')
alias.unlink()

root, path, rows, row, lib, root_row, directories = fixture('symbolic-file')
target = BASE / 'symbolic-target'
target.write_bytes(raw)
path.unlink()
path.symlink_to(target)
refused('actual symbolic candidate file', lambda: check_file(lib, root_row, directories, row),
        'Too many levels')
require(target.read_bytes() == raw, 'symlink target changed')

root, path, rows, row, lib, root_row, directories = fixture('repository-marker')
marker = root / 'repaired-controls/change_history-fresh/.git'
marker.mkdir()  # Empty rejection marker only; no Git repository is created.
refused('actual nested repository marker', lambda: check_file(lib, root_row, directories, row),
        'repository boundary')
require(path.read_bytes() == raw, 'marked subtree changed')
marker.rmdir()

root, path, rows, row, lib, root_row, directories = fixture('root-replacement')
access = access_for(lib, root_row, directories)
saved = root.with_name(root.name + '-original')
root.rename(saved)
root.mkdir()
m.directory(m.SOURCE)
lib.ConfinedTree.no_repository(access.fd)
results.append(dict(control='old active-root conditions accept actual replacement', result='RED',
                    no_unlink_attempted=True))
refused('actual replaced fixture root', lambda: access_for(lib, root_row, directories),
        'root identity changed')
refused('active handle after actual root replacement', lambda: m.root_check(lib, access, root_row),
        'active fixture root identity changed')
access.close()
root.rmdir()
saved.rename(root)
require(path.read_bytes() == raw, 'original root payload changed')

root, path, rows, row, lib, root_row, directories = fixture('live-alias')
alias = BASE / 'live-outside-alias'
os.link(path, alias)
with alias.open('rb'):
    refused('actual open inode alias', lambda: m.idle(rows, 'live-alias-refusal', source=m.SOURCE),
            'active liveness observation')
alias.unlink()
m.idle(rows, 'closed-alias-idle', source=m.SOURCE)
require(path.read_bytes() == raw, 'liveness control changed payload')

m.output('result.json', dict(result='PASS', controls=results, canonical_revision=revision,
         canonical_source=source, positive_copy_accepted=True, positive_idle_accepted=True,
         limits='Small owned specimens and same-user lsof observation only; no outside writes or adversarial guarantee.'))
print(json.dumps(dict(result='PASS', controls=len(results),
                      refusals=sum('reason' in row for row in results),
                      healthy_copy_and_idle=True), sort_keys=True))
