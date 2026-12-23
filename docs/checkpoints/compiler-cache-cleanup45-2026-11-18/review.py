"""Readonly recovery of the finite compiler-cache disposal."""
import argparse
import copy
import gzip
import hashlib
import json
from pathlib import Path
import stat
import struct
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
EXECUTABLE_CAPTURE = Path('.linkedspec-data/historical-artifacts') / BASE / 'actual-test-executable.gz'


def load(name):
    body = (BASE / name).read_bytes()
    return json.loads(gzip.decompress(body) if name.endswith('.gz') else body)


def identity(info):
    return [info.st_mode, info.st_dev, info.st_ino, info.st_size, info.st_mtime_ns,
            info.st_ctime_ns, info.st_blocks, info.st_nlink]


def snapshot(plan):
    import os
    found = {}
    for index, root in enumerate(plan['roots']):
        path = Path(root['path'])
        assert identity(path.lstat())[:3] == root['identity'][:3], 'original root identity'
        assert not os.path.lexists(root['path'] + '-cleanup45-quarantine'), 'no quarantine residue'
        rows = {}
        for directory, children, files in os.walk(path, followlinks=False):
            assert '.git' not in children + files, 'repository boundary'
            for name in children + files:
                child = Path(directory) / name
                rows[child.relative_to(path).as_posix()] = identity(child.lstat())
            children[:] = [name for name in children if not (Path(directory) / name).is_symlink()]
        found[str(index)] = rows
    return found


def kind(header):
    if header.startswith(b'RSIC'):
        return 'incremental'
    if header.startswith(b'rust\0\0\0'):
        return 'metadata'
    if header.startswith((b'BC\xc0\xde', b'\xde\xc0\x17\x0b')):
        return 'bitcode'
    if len(header) >= 16 and ((header[:4] in (b'\xcf\xfa\xed\xfe', b'\xce\xfa\xed\xfe') and struct.unpack('<I', header[12:16])[0] == 1)
                              or (header[:4] in (b'\xfe\xed\xfa\xcf', b'\xfe\xed\xfa\xce') and struct.unpack('>I', header[12:16])[0] == 1)):
        return 'object'
    if len(header) >= 18 and header.startswith(b'\x7fELF') and header[5] in (1, 2) and struct.unpack('<H' if header[5] == 1 else '>H', header[16:18])[0] == 1:
        return 'object'
    return None


def verify(plan, headers, epoch, observed, journal, disposal):
    original = {(row['root'], row['path']): row for row in plan['entries']}
    assert len(original) == len(plan['entries']), 'unique original namespace'
    selected = {}
    assert len(headers) == len(plan['selected']), 'complete selected headers'
    aliases = {}
    for row in plan['entries']:
        if row['kind'] == 'file':
            key = tuple(row['identity'][1:3])
            aliases[key] = aliases.get(key, 0) + 1
    for group, header in zip(plan['selected'], headers):
        info = group['identity']
        assert group['names'] == header['names'], 'header cohort'
        assert len(group['names']) == info[7] == aliases[tuple(info[1:3])], 'closed original hardlink group'
        assert stat.S_ISREG(info[0]) and not info[0] & 0o111 and info[4] < plan['cutoff_ns'], 'old regular nonexecutable cache'
        actual_kind = kind(bytes.fromhex(header['header_hex']))
        assert actual_kind == group['header_kind'] and actual_kind is not None, 'opaque compiler class'
        for index, relative in group['names']:
            key = (index, relative)
            assert key not in selected and original[key]['identity'] == info, 'original selected identity'
            assert info[1] == plan['roots'][index]['identity'][1], 'same-volume selected group'
            assert not any(row['root'] == index and (not row['relative'] or relative == row['relative'] or row['subtree'] and relative.startswith(row['relative'] + '/')) for row in plan['namespace']['bindings']), 'unbound selected group'
            name = Path(relative).name
            expected = 'incremental' if name in ('dep-graph.bin', 'query-cache.bin', 'work-products.bin') else 'metadata' if name.endswith('.rmeta') else 'object' if name.endswith('.o') else 'bitcode' if name.endswith('.bc') else None
            assert expected == actual_kind or expected == 'object' and actual_kind == 'bitcode', 'class agrees with cache name'
            selected[key] = group
    assert len(epoch) == len(plan['entries']), 'complete post-Rust epoch'
    changes = 0
    for before, after in zip(plan['entries'], epoch):
        key = (before['root'], before['path'])
        assert all(before[field] == after[field] for field in ('root', 'path', 'kind')), 'ordered retained namespace'
        old, new = before['identity'], after['identity']
        if before['kind'] != 'dir' and old != new:
            assert key not in selected, 'selected identity changed'
            assert all(old[i] == new[i] for i in (0, 1, 2, 3, 4, 6)), 'original payload stat identity'
            assert old[7] > new[7] >= aliases[tuple(old[1:3])] and new[5] >= old[5], 'qualified external-link loss'
            changes += 1
        if key in selected:
            assert before == after, 'selected original epoch'
            assert before['path'] not in observed[str(before['root'])], 'selected absence'
        else:
            actual = observed[str(before['root'])][before['path']]
            assert (actual[:3] == new[:3] if before['kind'] == 'dir' else actual == new), 'retained post-Rust identity'
    for index in range(len(plan['roots'])):
        expected = {relative for root, relative in original if root == index and (root, relative) not in selected}
        assert set(observed[str(index)]) == expected, 'complete final namespace'
    assert changes == 8, 'qualified transition cohort'
    journal_names = [tuple(name) for row in journal for name in row['names']]
    assert len(journal) == len(plan['selected']) and len(journal_names) == len(set(journal_names)), 'complete unique removal journal'
    assert set(journal_names) == set(selected) and all(row['final_links'] == 0 for row in journal), 'actual selected inode unlink completion'
    totals = dict(names=len(selected), inodes=len(plan['selected']), logical_bytes=sum(row['identity'][3] for row in plan['selected']),
                  allocated_bytes=sum(row['identity'][6] * 512 for row in plan['selected']), retained_entries=len(original) - len(selected))
    assert totals == plan['totals'] == disposal['totals'] and disposal['result'] == 'PASS' and disposal['quarantine_absent'], 'actual disposal totals'
    return totals


def report(current=False):
    phases = ['inventory', 'headers', 'quarantine', 'rust', 'dispose', 'transition', 'guards', 'guards-qualified']
    for phase in phases:
        ids = load(phase + '-input-identities.json')
        found = {}
        with tarfile.open(BASE / (phase + '-inputs.tar.gz'), 'r:gz') as archive:
            for item in archive:
                assert item.isfile() and item.name not in found and not Path(item.name).is_absolute() and '..' not in Path(item.name).parts
                body = archive.extractfile(item).read()
                row = ids[item.name]
                assert (len(body), hashlib.sha256(body).hexdigest(), stat.S_IMODE(item.mode)) == (row['bytes'], row['sha256'], row['mode']), 'actual phase input identity'
                found[item.name] = body
        assert set(found) == set(ids), 'phase input population'
    plan, headers, epoch = load('plan.json.gz'), load('headers.json.gz'), load('after-rust-entries.json.gz')
    observed = load('final-namespace.json.gz')
    journal = [json.loads(line) for line in (BASE / 'removal-journal.jsonl').read_text().splitlines()]
    disposal = load('disposal.json')
    totals = verify(plan, headers, epoch, observed, journal, disposal)
    assert load('guards-qualified.json')['result'] == load('link-transition.json')['result'] == load('rust-proof.json')['result'] == 'PASS'
    assert len(load('guards-qualified.json')['controls']) == 12 and len(load('link-transition.json')['controls']) == 10
    for label in ('idle-before-quarantine', 'idle-before-disposal'):
        row = load(label + '.json')
        assert row['exit'] == 0 and not row['stderr'] and not row['hits'] and row['accepted_idle'], 'actual successful idle observation'
    row = load('guard-qualified-live-alias.json')
    assert row['exit'] == 0 and not row['stderr'] and row['hits'] and not row['accepted_idle'], 'actual alias-open refusal'
    result, command = load('rust-result.json'), load('rust-command.json')
    assert result['argv'] == command['argv'] and result['exit'] == 0
    assert b'6 passed; 0 failed' in gzip.decompress((BASE / 'rust-stdout.gz').read_bytes()), 'actual Rust6 output'
    with gzip.open(EXECUTABLE_CAPTURE, 'rb') as capture:
        executable = capture.read()
    row = load('rust-proof.json')['executable']
    assert (len(executable), hashlib.sha256(executable).hexdigest()) == (row['bytes'], row['sha256']), 'actual test executable identity'
    controls = []
    for label in ('selected link count', 'executable header', 'retained payload', 'missing keeper', 'journal omission'):
        p, h, e, o, j = copy.deepcopy((plan, headers, epoch, observed, journal))
        if label == 'selected link count':
            p['selected'][0]['identity'][7] += 1
        elif label == 'executable header':
            h[0]['header_hex'] = 'cffaedfe0c0000010000000002000000'
        elif label in ('retained payload', 'missing keeper'):
            keeper = next(row for row in e if row['kind'] == 'file' and row['path'] in o[str(row['root'])])
            if label == 'retained payload':
                o[str(keeper['root'])][keeper['path']][3] += 1
            else:
                del o[str(keeper['root'])][keeper['path']]
        else:
            j.pop()
        try:
            verify(p, h, e, o, j, disposal)
        except (AssertionError, KeyError):
            controls.append(label)
        else:
            raise AssertionError('surviving recovery control ' + label)
    if current:
        verify(plan, headers, epoch, snapshot(plan), journal, disposal)
    return dict(result='PASS', totals=totals, private_guards=12, transition_controls=10, recovery_controls=controls,
                qualified_link_losses=8, rust_tests=6, current_boundary=current,
                limits='Unique-inode logical/allocated metadata, not physical/APFS free-space causality. Original disposable payloads intentionally not archived. Warm Rust6 only; recreated cache retained. Full native/per-read/physical/source-origin custody remains4.2/SESSION5.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--current', action='store_true')
    args = parser.parse_args()
    print(json.dumps(report(args.current), sort_keys=True))
