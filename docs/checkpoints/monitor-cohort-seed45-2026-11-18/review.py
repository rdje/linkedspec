"""Readonly seed recovery. Work indexes and encoder caches are not inputs."""
import argparse
import gzip
import json
from pathlib import Path
import stat
import tarfile
from evidence import BASE, HEAD, PRIOR, identity, load_prior, sha


def review(originals=False):
    sealed = json.loads((BASE / 'review-input-identities.json').read_bytes())
    for name, expected in sealed.items():
        path = Path(name)
        current = identity(path)
        body = path.read_bytes()
        assert (len(body), sha(body), stat.S_IMODE(current['mode'])) == (expected['bytes'], expected['sha256'], expected['mode']), 'sealed input identity'
    captured = {}
    for label in ('freeze', 'encode', 'control'):
        identities = json.loads((BASE / (label + '-input-identities.json')).read_bytes())
        seen = set()
        with tarfile.open(BASE / (label + '-inputs.tar.gz'), 'r:gz') as archive:
            for item in archive:
                assert item.isfile() and item.name not in seen and not Path(item.name).is_absolute() and '..' not in Path(item.name).parts
                body = archive.extractfile(item).read()
                row = identities[item.name]
                assert (len(body), sha(body), stat.S_IMODE(item.mode)) == (row['bytes'], row['sha256'], row['mode']), 'phase input identity'
                if label == 'freeze':
                    captured[item.name] = body
                seen.add(item.name)
        assert seen == set(identities), 'phase input population'
    cohort = json.loads((BASE / 'cohort.json').read_bytes())
    assert cohort['activation'] == HEAD and len(cohort['sources']) == 52
    assert cohort['bytes'] == sum(row['bytes'] for row in cohort['sources'])
    for row in cohort['sources']:
        receipt = json.loads(captured[str(Path(row['path']).parent / 'result.json')])
        assert (row['bytes'], row['sha256']) == (receipt['estimated_non_thin_pack_bytes'], receipt['pack_sha256']), 'frozen operational receipt'
    selected = max(cohort['sources'], key=lambda row: row['bytes'])
    manifest = json.loads((BASE / 'manifest.json').read_bytes())
    assert cohort['selected'] == selected['path'] and len(manifest['sources']) == 1
    assert {key: manifest['sources'][0][key] for key in selected} == selected
    assert manifest['activation'] == HEAD
    for path in BASE.glob('*-command.json'):
        label = path.name.removesuffix('-command.json')
        # These audit receipts complete after this readonly reviewer returns.
        if label in ('historical', 'originals'):
            continue
        command = json.loads(path.read_bytes())
        result = json.loads((BASE / (label + '-result.json')).read_bytes())
        assert result['exit'] == 0 and result['argv'] == command['argv'], 'native command outcome'
    index = json.loads((BASE / 'index-command.json').read_bytes())
    assert '--threads=1' in index['argv'] and index['argv'][-1] == selected['path']
    reader = load_prior('review_inverse', 'recover_qualified.py')
    for name in ('codec_qualified.py', 'recover_qualified.py'):
        source = PRIOR / name
        assert source.read_bytes() == tar_body(BASE / 'encode-inputs.tar.gz', str(source)), 'accepted helper source identity'
    dictionary_rows = json.loads((BASE / 'dictionary-inputs.json').read_bytes())
    reachable = {line.split()[0] for line in gzip.decompress((BASE / 'reachable-stdout.gz').read_bytes()).decode().splitlines()}
    checked = 0
    for oid, row in dictionary_rows.items():
        assert oid in reachable
        if 'skipped' in row:
            assert row['bytes'] > reader.MAX_RANGE
            continue
        body = reader.dictionary(oid, manifest['object_format'])
        assert len(body) == row['bytes'] and sha(body) == row['sha256'], 'logical dictionary input'
        native = json.loads((BASE / ('dictionary-' + oid + '-stdout-object.json')).read_bytes())
        assert native == dict(git_blob=oid, algorithm=manifest['object_format'], bytes=len(body), sha256=sha(body)), 'exact native stdout recovery'
        metadata = json.loads((BASE / ('metadata-' + oid + '-result.json')).read_bytes())
        body_command = json.loads((BASE / ('dictionary-' + oid + '-command.json')).read_bytes())
        assert metadata['ended_utc'] <= body_command['started_utc'], 'metadata before body'
        checked += 1
    controls = json.loads((BASE / 'controls-result.json').read_bytes())
    assert controls['result'] == 'PASS' and len(controls['controls']) == 8
    assert controls['ordering']['healthy'] == 'GREEN' and controls['ordering']['valid_range_reorder'].startswith('RED')
    assert controls['ordering']['original_sha256'] == selected['sha256'] and controls['ordering']['original_modified'] is False
    preserved = json.loads((BASE / 'preservation.json').read_bytes())
    assert preserved == dict(result='PASS', original_stat_identities=52, excluded_stat_identities=len(cohort['excluded_packs']))
    actual = reader.verify(BASE, originals=originals)
    actual.pop('limits')
    assert actual['payload_bytes'] <= 768 * 1024 * 1024
    if originals:
        for row in cohort['sources'] + cohort['excluded_packs']:
            assert identity(Path(row['path'])) == row['identity'], 'current original preservation'
    return dict(result='PASS', census=dict(sources=52, bytes=cohort['bytes'], selected=selected['path']),
                recovery=actual, logical_stdout_objects=checked, corruptions=8,
                valid_range_reorder='RED against original bytes', originals_preserved=preserved,
                limits='One selected source recovered; census is not full-cohort recovery. Payload excludes supporting metadata and existing Git dictionaries. No native/physical/net-space/source-origin or disposal admission. Outer/per-read/native closure remains4.2/SESSION5; native-pack owner30 unchanged.')


def tar_body(path, name):
    with tarfile.open(path, 'r:gz') as archive:
        return archive.extractfile(name).read()


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--originals', action='store_true')
    args = parser.parse_args()
    print(json.dumps(review(args.originals), sort_keys=True))
