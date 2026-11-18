"""Independent exact line-state qualification of Verification-only extraction."""
import re


def split(raw):
    assert raw.count(b'## Current Frontier\n') == 1, 'one complete frontier boundary'
    before, tail = raw.split(b'## Current Frontier\n')
    prefix, bodies, order = bytearray(), {}, []
    owner = None
    for line in before.splitlines(keepends=True):
        if line.lstrip(b' \t').startswith(b'- ID: '):
            assert line.startswith(b'- ID: '), 'indented definitions excluded'
            match = re.fullmatch(rb'- ID: `([^`\n]+)`\n', line)
            assert match, 'canonical definition'
            owner = match[1].decode()
            assert owner not in bodies, 'duplicate definition'
            bodies[owner] = bytearray()
            order.append(owner)
        if owner is None:
            prefix.extend(line)
        else:
            bodies[owner].extend(line)
    assert order
    return bytes(prefix), {key: bytes(bodies[key]) for key in order}, b'## Current Frontier\n' + tail


def verification_span(node):
    rows = node.splitlines(keepends=True)
    offset, found, end = 0, None, None
    for line in rows:
        if line.startswith(b'  Verification:'):
            assert found is None, 'duplicate Verification field'
            found, end = offset, offset + len(line)
        elif found is not None and end == offset and (line.startswith(b'    ') or line.startswith(b'\t')):
            end += len(line)
        offset += len(line)
    return None if found is None else (found, end)


def verify(before, after, tree, epoch, selected):
    prefix, old, tail = split(before)
    new_prefix, now, new_tail = split(after)
    assert prefix == new_prefix, 'complete prefix'
    assert tail == new_tail, 'complete frontier/tail'
    assert list(old) == list(now), 'ordered complete definitions'
    assert selected and len(set(selected)) == len(selected) and set(selected) <= set(old), 'selected population'
    for key, body in old.items():
        if key not in selected:
            assert now[key] == body, 'complete open/unselected body'
            continue
        assert re.search(rb'^  Status: `(done|completed|closed|superseded)`\n', body, re.M), 'closed source only'
        span = verification_span(body)
        assert span is not None, 'explicit Verification field'
        start, end = span
        pointer = (f'  Narrative epoch: `{epoch}`; exact accepted source via '
                   f'`bash tools/run_python_project_data.sh tools/read_task_narrative.py '
                   f'--tree {tree} --epoch {epoch} --id {key}`.\n\n').encode()
        assert now[key] == body[:start] + body[end:] + pointer, 'all non-Verification bytes retained'
        assert len(now[key]) < len(body), 'positive actual reduction'
    return dict(ids=len(old), selected=len(selected), unselected=len(old) - len(selected),
                renewed_bytes=len(before) - len(after), tail_bytes=len(tail))
