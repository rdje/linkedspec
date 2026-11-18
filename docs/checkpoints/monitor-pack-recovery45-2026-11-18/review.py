"""Readonly dated two-epoch review; never replay prototype writers."""
import argparse
import gzip
import hashlib
import json
from pathlib import Path
import stat
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())


def unpack(path, identities):
    result = {}
    with tarfile.open(path, 'r:gz') as archive:
        for item in archive:
            assert item.isfile() and item.name not in result and not Path(item.name).is_absolute() and '..' not in Path(item.name).parts
            body = archive.extractfile(item).read()
            row = identities[item.name]
            assert (len(body), hashlib.sha256(body).hexdigest(), stat.S_IMODE(item.mode)) == (row['bytes'], row['sha256'], row['mode']), 'retained input identity'
            result[item.name] = body
    assert set(result) == set(identities), 'retained input population'
    return result


def report(originals=False):
    identities = json.loads((BASE / 'review-input-identities.json').read_bytes())
    for name, row in identities.items():
        path = Path(name)
        assert not path.is_symlink() and path.is_file()
        body = path.read_bytes()
        assert (len(body), hashlib.sha256(body).hexdigest(), stat.S_IMODE(path.stat().st_mode)) == (row['bytes'], row['sha256'], row['mode']), 'frozen review input'
    actual = {}
    for folder in (BASE, BASE / 'qualified'):
        ids = json.loads((folder / 'before-identities.json').read_bytes())
        actual[str(folder)] = unpack(folder / 'before.tar.gz', ids)
    for phase in ('diagnostic', 'control', 'order'):
        unpack(BASE / (phase + '-inputs.tar.gz'), json.loads((BASE / (phase + '-input-identities.json')).read_bytes()))
    for label in ('index-0', 'index-1', 'verify-0', 'verify-1'):
        result = json.loads((BASE / (label + '-result.json')).read_bytes())
        command = json.loads((BASE / (label + '-command.json')).read_bytes())
        assert result['exit'] == 0 and result['argv'] == command['argv']
    source_before = json.loads((BASE / 'source-before.json').read_bytes())
    for row in source_before:
        name = str(Path(row['path']).parent / 'result.json')
        original = json.loads(actual[str(BASE)][name])
        assert row['sha256'] == original['pack_sha256'] and row['bytes'] == original['estimated_non_thin_pack_bytes'], 'original operational identity'
    controls = json.loads((BASE / 'controls-result.json').read_bytes())
    ordering = json.loads((BASE / 'order-result.json').read_bytes())
    assert controls['result'] == ordering['result'] == 'PASS' and len(controls['controls']) == 8
    resource = controls['resource_ordering']
    assert resource['private_cap_bytes'] == 8 and resource['original'].startswith('RED') and resource['qualified'].startswith('GREEN')
    assert any(row['argv'][2] == 'blob' and row['exit'] == 0 for row in resource['original_native_calls'])
    assert resource['qualified_native_calls'] and not any(row['argv'][2] == 'blob' for row in resource['qualified_native_calls'])
    assert ordering['valid_range_reorder'].startswith('RED') and ordering['original_modified'] is False
    import recover_qualified as reader
    reports = []
    for folder in (BASE, BASE / 'qualified'):
        result = reader.verify(folder, originals=originals)
        assert result['sources'] == [{key: row[key] for key in ('path', 'bytes', 'sha256')} for row in source_before], 'complete named source scope'
        reports.append(result)
    assert reports[0]['payload_bytes'] == 111443113 and reports[0]['recipe_ranges'] == 3
    assert reports[1]['payload_bytes'] == 47583349 and reports[1]['recipe_ranges'] == 121
    diagnostics = json.loads((BASE / 'diagnostic-result.json').read_bytes())
    assert diagnostics and any(row['exact_zero_anchor_matches'] and row['refusal']['refusal'] == 'literal gap' for row in diagnostics), 'actual conservative-gap mechanism'
    return dict(result='PASS', original_epoch=reports[0], qualified_epoch=reports[1],
                semantic_corruptions=8, native_resource_ordering='Original RED / qualified GREEN at private8-byte cap',
                whole_source_ordering='Valid-range reorder RED against actual original bytes', original_comparison=originals,
                limits='Exactly two dated byte inputs; payload figures exclude supporting packet and existing Git dictionary bodies. No whole-cohort/future/net-space, native validity, source-origin/physical or disposal admission. Preparation/outer/per-read/native closure remains4.2/SESSION5.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--originals', action='store_true')
    args = parser.parse_args()
    print(json.dumps(report(args.originals), sort_keys=True))
