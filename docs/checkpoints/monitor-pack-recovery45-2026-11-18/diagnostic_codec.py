"""Bounded opaque byte matching; no compression-format or program interpretation."""
import base64

ANCHOR = 64
WINDOW = 65536
MAX_GAP = 256
MAX_COPY = 65536
MAX_DICTIONARY = 64 * 1024 * 1024
MIN_RANGE = 256 * 1024


def recipe(raw, dictionary):
    if len(raw) < MIN_RANGE or len(dictionary) > MAX_DICTIONARY:
        return {'refusal': 'range/dictionary bounds'}
    operations, literal = [], bytearray()
    cursor = position = copied = gap = 0

    def flush():
        if literal:
            operations.append(['literal', base64.b64encode(literal).decode('ascii')])
            literal.clear()

    while cursor < len(raw):
        candidate = -1
        if len(raw) - cursor >= ANCHOR:
            candidate = dictionary.find(raw[cursor:cursor + ANCHOR], max(0, position - 4096),
                                        min(len(dictionary), position + WINDOW))
        if candidate < 0:
            literal.append(raw[cursor])
            cursor += 1
            gap += 1
            if gap > MAX_GAP:
                return {'refusal': 'literal gap', 'raw_offset': cursor, 'source_position': position, 'gap': gap}
            continue
        low, high = ANCHOR, min(MAX_COPY, len(raw) - cursor, len(dictionary) - candidate)
        while low < high:
            middle = (low + high + 1) // 2
            if raw[cursor:cursor + middle] == dictionary[candidate:candidate + middle]:
                low = middle
            else:
                high = middle - 1
        flush()
        if operations and operations[-1][0] == 'copy' and operations[-1][1] + operations[-1][2] == candidate:
            operations[-1][2] += low
        else:
            operations.append(['copy', candidate, low])
        cursor += low
        position = candidate + low
        copied += low
        gap = 0
    flush()
    return operations if copied * 4 >= len(raw) * 3 else {'refusal': 'copy coverage', 'copied': copied, 'raw_bytes': len(raw)}
