"""Readonly source-data recovery plus the lossless native-channel bridge."""
import argparse
import copy
import gzip
import hashlib
import json
from pathlib import Path
import stat
import review_qualified as data

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())


def identity(original, recovered, row):
    assert recovered == original, 'native channel bytes'
    assert (len(recovered), hashlib.sha256(recovered).hexdigest()) == (row['bytes'], row['sha256']), 'native channel identity'


def report(current=False):
    data.archive('landing-before')
    before = data.archive('channel-before')
    row = json.loads((BASE / 'channel-representation.json').read_bytes())
    expected_original = str(BASE / 'publication-stderr.txt')
    expected_compressed = expected_original + '.gz'
    assert row['original_path'] == expected_original and row['compressed_path'] == expected_compressed
    original, mode = before[expected_original]
    compressed = Path(expected_compressed).read_bytes()
    recovered = gzip.decompress(compressed)
    identity(original, recovered, row)
    assert stat.S_IMODE(Path(expected_compressed).stat().st_mode) == row['mode'] == mode
    assert hashlib.sha256(compressed).hexdigest() == row['compressed_sha256']
    for label, code in [('channel-RED', 1), ('channel-GREEN', 0)]:
        assert json.loads((BASE / (label + '-result.json')).read_bytes())['exit'] == code
    assert expected_original.encode() in gzip.decompress((BASE / 'channel-RED-stderr.gz').read_bytes())
    assert b'current checkout identity' in gzip.decompress((BASE / 'channel-RED-stderr.gz').read_bytes())
    assert not gzip.decompress((BASE / 'channel-GREEN-stderr.gz').read_bytes())
    controls = []
    for reason in ('native channel bytes', 'native channel identity'):
        wrong = copy.deepcopy(row)
        body = recovered
        if reason == 'native channel bytes':
            body += b'distinguishing corruption'
        else:
            wrong['sha256'] = '0' * 64
        try:
            identity(original, body, wrong)
        except AssertionError as error:
            assert str(error) == reason
            controls.append(reason)
        else:
            raise AssertionError('surviving channel control')
    if current:
        assert not Path(expected_original).exists(), 'current logical-channel representation'
        assert Path('scripts/check_repo_root_path_portability.sh').read_bytes() == before['scripts/check_repo_root_path_portability.sh'][0], 'unchanged current checker'
    result = data.report(current)
    result['channel_representation'] = dict(result='PASS', bytes=len(original), sha256=row['sha256'],
        rejected_controls=controls, native_path_gate='original RED1/repaired GREEN0',
        limits='Lossless historical channel representation only; full native/physical/namespace custody remains4.2/SESSION5. No gate exception or path substitution.')
    return result


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--current', action='store_true')
    args = parser.parse_args()
    print(json.dumps(report(args.current), sort_keys=True))
