"""Opaque content anchors retain useful matches across arbitrary literal gaps."""
ANCHOR = 64
MAX_COPY = 65536
MAX_DICTIONARY = 64 * 1024 * 1024
MIN_RANGE = 256 * 1024
MAX_ANCHORS = 250000
MAX_SCANNED_ANCHORS = 1000000


def anchors(dictionary):
    result = {}
    position = dictionary.find(b'\0')
    scanned = 0
    while 0 <= position <= len(dictionary) - ANCHOR:
        result.setdefault(dictionary[position:position + ANCHOR], position)
        scanned += 1
        if len(result) >= MAX_ANCHORS or scanned >= MAX_SCANNED_ANCHORS:
            break
        position = dictionary.find(b'\0', position + 1)
    return result


def recipe(raw, dictionary, index=None):
    import base64
    if len(raw) < MIN_RANGE or len(dictionary) > MAX_DICTIONARY:
        return None
    index = anchors(dictionary) if index is None else index
    operations = []
    cursor = copied = 0
    marker = raw.find(b'\0')
    while 0 <= marker <= len(raw) - ANCHOR:
        position = index.get(raw[marker:marker + ANCHOR])
        if position is None:
            marker = raw.find(b'\0', marker + 1)
            continue
        low, high = 0, min(marker - cursor, position, MAX_COPY)
        while low < high:
            middle = (low + high + 1) // 2
            if raw[marker-middle:marker] == dictionary[position-middle:position]:
                low = middle
            else:
                high = middle - 1
        backward = low
        low, high = ANCHOR, min(MAX_COPY, len(raw) - marker, len(dictionary) - position)
        while low < high:
            middle = (low + high + 1) // 2
            if raw[marker:marker + middle] == dictionary[position:position + middle]:
                low = middle
            else:
                high = middle - 1
        start, count = marker - backward, backward + low
        if start > cursor:
            operations.append(['literal', base64.b64encode(raw[cursor:start]).decode('ascii')])
        source = position - backward
        if operations and operations[-1][0] == 'copy' and operations[-1][1] + operations[-1][2] == source:
            operations[-1][2] += count
        else:
            operations.append(['copy', source, count])
        cursor = marker + low
        copied += count
        marker = raw.find(b'\0', cursor)
    if cursor < len(raw):
        operations.append(['literal', base64.b64encode(raw[cursor:]).decode('ascii')])
    return operations if copied else None
