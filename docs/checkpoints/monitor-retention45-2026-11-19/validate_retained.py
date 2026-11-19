"""Independently index/verify the explicit capture through public Git commands."""
import argparse
import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import stat
import subprocess

ROOT = Path(__file__).resolve().parents[3]
DATA = ROOT / '.linkedspec-data/monitor-retention45-2026-11-19'
OUT = DATA / 'native-validation'


def require(ok, message):
    if not ok:
        raise ValueError(message)


def directory(relative):
    require(not relative.is_absolute() and '..' not in relative.parts, 'noncanonical directory')
    cursor = ROOT
    for part in relative.parts:
        cursor /= part
        row = cursor.lstat()
        require(stat.S_ISDIR(row.st_mode) and row.st_uid == os.getuid()
                and row.st_dev == ROOT.stat().st_dev and not os.path.lexists(cursor / '.git'), 'directory boundary')
    return cursor


def logical(info):
    return (info.st_mode, info.st_dev, info.st_ino, info.st_uid, info.st_gid,
            info.st_nlink, info.st_size, info.st_mtime_ns, info.st_ctime_ns)


def save(name, raw):
    directory(OUT.relative_to(ROOT))
    with (OUT / name).open('xb') as stream:
        stream.write(raw)
        stream.flush()
        os.fsync(stream.fileno())


def run(tag, command, recover):
    if recover:
        recorded = json.loads((OUT / (tag + '-command.json')).read_bytes())
        require(recorded == dict(argv=command, cwd='.'), 'completed command identity differs')
        require((OUT / (tag + '-exit.txt')).read_text() == '0\n'
                and gzip.decompress((OUT / (tag + '-stderr.gz')).read_bytes()) == b'',
                'completed native command was not healthy')
        return gzip.decompress((OUT / (tag + '-stdout.gz')).read_bytes())
    save(tag + '-command.json', (json.dumps(dict(argv=command, cwd='.'), sort_keys=True) + '\n').encode())
    result = subprocess.run(command, cwd=ROOT, env=dict(os.environ, GIT_OPTIONAL_LOCKS='0',
                            GIT_NO_LAZY_FETCH='1', LC_ALL='C'), capture_output=True)
    save(tag + '-stdout.gz', gzip.compress(result.stdout, mtime=0))
    save(tag + '-stderr.gz', gzip.compress(result.stderr, mtime=0))
    save(tag + '-exit.txt', (str(result.returncode) + '\n').encode())
    require(result.returncode == 0 and not result.stderr, 'native validation failed: ' + tag)
    return result.stdout


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--recover', action='store_true', help='read completed native channels without re-indexing or re-verifying')
    args = parser.parse_args()
    os.chdir(ROOT)
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed wrapper')
    directory(DATA.relative_to(ROOT))
    if args.recover:
        directory(OUT.relative_to(ROOT))
    else:
        require(not os.path.lexists(OUT), 'native validation already exists')
        OUT.mkdir(mode=0o700)
    report = json.loads((DATA / 'retained1/stdout.json').read_bytes())
    require(report['raw_pack_retained'] is True, 'explicit raw capture required')
    evidence = Path(report['evidence'])
    require(evidence.parent == Path('.linkedspec-data/push-monitor'), 'unexpected raw namespace')
    directory(evidence)
    pack = Path(report['raw_pack_path'])
    require(pack == evidence / 'outgoing-estimate.pack', 'unexpected raw filename')
    info = (ROOT / pack).lstat()
    require(stat.S_ISREG(info.st_mode) and info.st_uid == os.getuid() and info.st_nlink == 1
            and info.st_dev == ROOT.stat().st_dev, 'unsafe raw identity')
    digest = hashlib.sha256()
    with (ROOT / pack).open('rb') as stream:
        while chunk := stream.read(1024 * 1024):
            digest.update(chunk)
    require(info.st_size == report['estimated_non_thin_pack_bytes']
            and digest.hexdigest() == report['pack_sha256'], 'retained pack digest')
    index = pack.with_suffix('.idx')
    if not args.recover:
        require(not os.path.lexists(ROOT / index), 'existing native index; refuse overwrite')
        save('pack-before.json', (json.dumps(dict(identity=logical(info), sha256=digest.hexdigest()),
                                                sort_keys=True) + '\n').encode())
    footer = run('index', ['git', 'index-pack', '--index-version=2', '--threads=1', '-o',
                          index.as_posix(), pack.as_posix()], args.recover).decode().strip()
    require(footer == report['pack_footer'], 'native index footer differs')
    verified = run('verify', ['git', 'verify-pack', '-v', index.as_posix()], args.recover)
    width = 40 if report['object_format'] == 'sha1' else 64
    indexed = []
    for line in verified.decode().splitlines():
        fields = line.split()
        if fields and re.fullmatch('[0-9a-f]{' + str(width) + '}', fields[0]):
            indexed.append(fields[0])
    logical_ids = gzip.decompress((ROOT / evidence / 'objects-stdout.gz').read_bytes()).decode().splitlines()
    require(len(indexed) == len(set(indexed)) == report['packed_objects'], 'native packed-object count')
    require(len(logical_ids) == report['object_rows'] and len(set(logical_ids)) == report['unique_object_ids']
            and set(logical_ids) <= set(indexed), 'native logical-object coverage')
    require(logical((ROOT / pack).stat()) == logical(info), 'input changed during this reader')
    after = hashlib.sha256()
    with (ROOT / pack).open('rb') as stream:
        while chunk := stream.read(1024 * 1024):
            after.update(chunk)
    require(after.hexdigest() == digest.hexdigest(), 'native validation changed input bytes')
    index_info = (ROOT / index).lstat()
    require(stat.S_ISREG(index_info.st_mode) and index_info.st_uid == os.getuid()
            and index_info.st_nlink == 1 and index_info.st_dev == ROOT.stat().st_dev, 'unsafe native index')
    index_digest = hashlib.sha256((ROOT / index).read_bytes()).hexdigest()
    result = dict(result='PASS', native_index_exit=0, native_verify_exit=0,
                  pack=pack.as_posix(), pack_bytes=info.st_size, pack_sha256=digest.hexdigest(),
                  packed_objects=len(indexed), logical_objects=len(set(logical_ids)),
                  extra_objects=len(set(indexed) - set(logical_ids)), index=index.as_posix(),
                  index_bytes=index_info.st_size, index_sha256=index_digest,
                  reused_completed_native=args.recover,
                  original_post_identity_check_available=(OUT / 'pack-before.json').exists(),
                  limits='Actual completed Git validation and current byte/index recovery. First post-check failed from name shadowing; its missing stat preimage is not invented. No wire/native-origin admission.')
    save('recovered-result.json' if args.recover else 'result.json',
         (json.dumps(result, indent=2, sort_keys=True) + '\n').encode())
    print(json.dumps(result, sort_keys=True))


if __name__ == '__main__':
    main()
