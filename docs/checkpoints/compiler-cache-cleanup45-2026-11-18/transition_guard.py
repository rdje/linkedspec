"""Permit only observed external-link loss for retained, unchanged payloads."""


def qualify(original, current, observed_names, selected):
    if original == current:
        return 'exact'
    assert not selected, 'selected inode changed'
    assert all(original[i] == current[i] for i in (0, 1, 2, 3, 4, 6)), 'payload stat identity changed'
    assert original[7] > current[7] >= observed_names > 0, 'not a closed-scope external-link decrease'
    assert current[5] >= original[5], 'ctime moved backward'
    return 'outside alias removed; payload stat identity unchanged'


def validate_epoch(plan, current):
    selected = {tuple(name) for group in plan['selected'] for name in group['names']}
    observed = {}
    for row in plan['entries']:
        if row['kind'] == 'file':
            key = tuple(row['identity'][1:3])
            observed[key] = observed.get(key, 0) + 1
    assert len(current) == len(plan['entries']), 'complete after-Rust epoch'
    for old, new in zip(plan['entries'], current):
        assert all(old[key] == new[key] for key in ('root', 'path', 'kind')), 'same ordered namespace'
        if old['kind'] == 'dir':
            assert old['identity'][:3] == new['identity'][:3], 'directory identity changed'
        else:
            qualify(old['identity'], new['identity'], observed.get(tuple(old['identity'][1:3]), 1),
                    (old['root'], old['path']) in selected)
