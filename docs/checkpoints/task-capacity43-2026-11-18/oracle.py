"""Independent, commentary-only closed-task data qualification."""
import re

CORE = ('Status', 'Goal', 'Acceptance', 'Dependencies', 'Children', 'Parent', 'Verification tier',
        'Focused checks', 'Canonical trigger', 'Claim verification', 'Commit', 'Commit subject',
        'Planned verification tier', 'Planned focused checks', 'Planned canonical trigger',
        'Planned claim verification', 'Superseded by')


def split_source(body):
    assert body.count(b'## Current Frontier\n') == 1, 'one exact frontier boundary required'
    content, tail = body.split(b'## Current Frontier\n')
    starts, offset = [], 0
    for line in content.splitlines(keepends=True):
        if line.lstrip(b' \t').startswith(b'- ID: '):
            assert line.startswith(b'- ID: '), 'indented definitions excluded under41'
            match = re.fullmatch(rb'- ID: `([^`\n]+)`\n', line)
            assert match, 'unqualified definition spelling'
            starts.append((match[1].decode(), offset))
        offset += len(line)
    assert starts and len({key for key, offset in starts}) == len(starts), 'complete unique ID population'
    nodes = {key: content[offset:starts[index + 1][1] if index + 1 < len(starts) else len(content)]
             for index, (key, offset) in enumerate(starts)}
    return content[:starts[0][1]], nodes, b'## Current Frontier\n' + tail


def fields(node):
    rows = []
    for line in node.splitlines(keepends=True)[1:]:
        match = re.match(rb'^  ([A-Za-z][A-Za-z /()-]*):', line)
        if match:
            rows.append((match[1].decode(), line))
        elif line.startswith((b'    ', b'\t')):
            assert rows, 'continuation before field'
            rows[-1] = (rows[-1][0], rows[-1][1] + line)
        else:
            assert not line.strip(), 'unqualified node content'
    for label in CORE:
        assert sum(name == label for name, value in rows) <= 1, 'duplicate contract field'
    return rows


def verify(before, after, tree, epoch, selected):
    prefix, old, tail = split_source(before)
    new_prefix, current, new_tail = split_source(after)
    assert list(old) == list(current), 'ordered complete IDs'
    assert prefix == new_prefix, 'complete prefix'
    assert tail == new_tail, 'complete frontier and tail'
    assert selected and set(selected) <= set(old), 'selected population'
    for key, node in old.items():
        rows = fields(node)
        if key not in selected:
            assert current[key] == node, 'complete unselected body'
            continue
        assert {name for name, value in rows} - set(CORE) == {'Verification'}, 'commentary-only selection'
        observed = fields(current[key])
        for label in CORE:
            assert [value for name, value in rows if name == label] == [value for name, value in observed if name == label], 'contract ' + label
        pointer = (f'  Narrative epoch: `{epoch}`; exact accepted source via '
                   f'`bash tools/run_python_project_data.sh tools/read_task_narrative.py '
                   f'--tree {tree} --epoch {epoch} --id {key}`.\n\n').encode()
        expected = node.splitlines(keepends=True)[0] + b''.join(value for name, value in rows if name in CORE) + pointer
        assert current[key] == expected, 'exact selected pointer'
    return dict(ids=len(old), selected=len(selected), unselected=len(old) - len(selected), tail_bytes=len(tail))
