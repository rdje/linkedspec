"""Recover bounded original publication images and after-use log/telemetry copies."""
import argparse
import copy
import gzip
import hashlib
import json
from pathlib import Path
import stat
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
TELEMETRY_TAGS = ('memory', 'head', 'base', 'ahead', 'git-version', 'object-format',
                  'pack-config', 'empty-range', 'head-after', 'base-after', 'pack-config-after')
TELEMETRY_NAMES = frozenset(tag + suffix for tag in TELEMETRY_TAGS for suffix in
                           ('-command.json', '-exit.txt', '-stdout.gz', '-stderr.gz')) | frozenset((
    'empty-range-stdin.gz', 'producer-input-identities.json', 'producer-inputs.tar.gz',
    'revisions.txt', 'result.json', 'pack-command.json', 'pack-exit.txt', 'pack-stderr.gz'))


def validate(sources, identities):
    assert set(sources) == set(identities), 'publication population'
    for name, body in sources.items():
        row = identities[name]
        assert len(body) == row['bytes'] and hashlib.sha256(body).hexdigest() == row['sha256'], 'publication body'
        assert row['mode'] == row['archive_mode'], 'publication mode'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--allow-unavailable-telemetry', action='store_true',
                        help='report partial recovery when the entire local telemetry cohort is absent')
    args = parser.parse_args()
    identities = json.loads((BASE / 'publication-before-identities.json').read_bytes())
    sources = {}
    with tarfile.open(BASE / 'publication-before.tar.gz') as archive:
        assert len(archive.getmembers()) == len(identities)
        for member in archive:
            path = Path(member.name)
            assert member.isfile() and not path.is_absolute() and '..' not in path.parts and member.name not in sources
            sources[member.name] = archive.extractfile(member).read()
            identities[member.name]['archive_mode'] = stat.S_IMODE(member.mode)
    validate(sources, identities)
    controls = {}
    name = str(BASE / 'commands/qualified-stdout.gz')
    for label in ('publication population', 'publication body', 'publication mode'):
        changed, modes = dict(sources), copy.deepcopy(identities)
        if label == 'publication population':
            changed.pop(name)
        elif label == 'publication body':
            changed[name] += b'\n'
        else:
            modes[name]['mode'] ^= 0o100
        try:
            validate(changed, modes)
        except AssertionError as error:
            assert str(error) == label
            controls[label] = 'RED'
        else:
            raise AssertionError('publication corruption accepted')
    bindings = json.loads((BASE / 'publication-bindings.json').read_bytes())
    assert all(row['mode'] == 'historical' for row in bindings)
    for row in json.loads((BASE / 'log-copies.json').read_bytes()):
        body = gzip.decompress(Path(row['target']).read_bytes())
        assert len(body) == row['bytes'] and hashlib.sha256(body).hexdigest() == row['sha256']
    manifest = BASE / 'telemetry-copies.json'
    telemetry = BASE / 'telemetry'
    available = manifest.exists() or manifest.is_symlink()
    if available:
        rows = json.loads(manifest.read_bytes())
        if not isinstance(rows, list) or len(rows) != len(TELEMETRY_NAMES):
            raise ValueError('telemetry population')
        targets = [row.get('target') if isinstance(row, dict) else None for row in rows]
        if (any(not isinstance(name, str) for name in targets)
                or set(targets) != {str(telemetry / name) for name in TELEMETRY_NAMES}):
            raise ValueError('telemetry population')
        for row in rows:
            path = Path(row['target'])
            body = path.read_bytes()
            assert len(body) == row['bytes'] and hashlib.sha256(body).hexdigest() == row['sha256']
            assert stat.S_IMODE(path.stat().st_mode) == row['mode']
    else:
        if ((telemetry.exists() or telemetry.is_symlink())
                and (telemetry.is_symlink() or not telemetry.is_dir() or any(telemetry.iterdir()))):
            parser.error('incomplete historical telemetry: copied payloads exist without their manifest')
        if not args.allow_unavailable_telemetry:
            parser.error('historical telemetry unavailable; --allow-unavailable-telemetry reports partial recovery')
    result = dict(result='PASS', publication_inputs=len(sources), historical_bindings=len(bindings), controls=controls,
        limits='Bounded original publication image and after-use copies only. Missing reader first-use/first setup raw channels/separate outer producer exit remain explicit; full closure4.2/SESSION5.')
    if not available:
        result['result'] = 'PARTIAL'
        result['unavailable_outputs'] = [str(manifest), str(telemetry)]
        result['limits'] += ' Generated telemetry is unavailable; only remaining publication inputs and log copies were checked.'
    print(json.dumps(result, sort_keys=True))


if __name__ == '__main__':
    main()
