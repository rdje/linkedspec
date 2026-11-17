"""Preserve the raw native channel as lossless evidence; verify the real gate."""
import argparse
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
ORIGINAL = BASE / 'publication-stderr.txt'
COMPRESSED = BASE / 'publication-stderr.txt.gz'
CHECKER = Path('scripts/check_repo_root_path_portability.sh')
parser = argparse.ArgumentParser()
parser.add_argument('--verify', action='store_true')
args = parser.parse_args()


def sha(body):
    return hashlib.sha256(body).hexdigest()


def run(label, expected):
    argv = ['bash', str(CHECKER)]
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    result = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(result, channel), mtime=0))
    record.update(exit=result.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert result.returncode == expected, label + ' unexpected result; complete channels retained'
    return result


if not args.verify:
    assert not (BASE / 'channel-before.tar.gz').exists(), 'one-shot representation repair'
    paths = [Path(__file__).relative_to(Path.cwd()), ORIGINAL, CHECKER,
             Path('docs/claims/TYPE-REFERENCE-BOOK.1.2.23.4.42.json'), Path('.linkedspec-data/task-capacity42-commit.log')]
    identities = {}
    with tarfile.open(BASE / 'channel-before.tar.gz', 'x:gz') as archive:
        for path in paths:
            assert not path.is_symlink() and path.stat().st_dev == Path.cwd().stat().st_dev
            body = path.read_bytes()
            identities[str(path)] = dict(bytes=len(body), sha256=sha(body), mode=stat.S_IMODE(path.stat().st_mode))
            archive.add(path, arcname=str(path), recursive=False)
    (BASE / 'channel-before-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')
    patch = subprocess.check_output(['git', 'diff', '--cached', '--binary', '--full-index'])
    (BASE / 'channel-staged-before.patch.gz').write_bytes(gzip.compress(patch, mtime=0))
    red = run('channel-RED', 1)
    assert str(ORIGINAL).encode() in red.stderr and b'current checkout identity' in red.stderr
    raw = ORIGINAL.read_bytes()
    mode = stat.S_IMODE(ORIGINAL.stat().st_mode)
    assert not COMPRESSED.exists()
    COMPRESSED.write_bytes(gzip.compress(raw, mtime=0))
    COMPRESSED.chmod(mode)
    assert gzip.decompress(COMPRESSED.read_bytes()) == raw, 'lossless channel bytes'
    assert ORIGINAL.read_bytes() == raw and sha(raw) == identities[str(ORIGINAL)]['sha256']
    ORIGINAL.unlink()
    (BASE / 'channel-representation.json').write_text(json.dumps(dict(
        original_path=str(ORIGINAL), compressed_path=str(COMPRESSED), encoding='gzip',
        bytes=len(raw), sha256=sha(raw), mode=mode, compressed_sha256=sha(COMPRESSED.read_bytes()),
        staged_before_patch_sha256=sha(patch), reason='Keep actual native traceback bytes without treating its observed checkout path as a portable project operand.',
        limits='Logical representation only. No checker/policy exemption or path substitution; no complete native/physical custody or global artifact-cleanup census.'), indent=2) + '\n')
    print('Original native channel preserved byte-for-byte in gzip; run --verify after staging the repaired candidate.')
else:
    row = json.loads((BASE / 'channel-representation.json').read_bytes())
    assert row['original_path'] == str(ORIGINAL) and row['compressed_path'] == str(COMPRESSED)
    assert not ORIGINAL.exists() and not COMPRESSED.is_symlink()
    raw = gzip.decompress(COMPRESSED.read_bytes())
    assert (len(raw), sha(raw), stat.S_IMODE(COMPRESSED.stat().st_mode)) == (row['bytes'], row['sha256'], row['mode'])
    identities = json.loads((BASE / 'channel-before-identities.json').read_bytes())
    assert sha(CHECKER.read_bytes()) == identities[str(CHECKER)]['sha256'], 'checker unchanged'
    assert sha(Path(__file__).read_bytes()) == identities[str(Path(__file__).relative_to(Path.cwd()))]['sha256'], 'producer unchanged'
    run('channel-GREEN', 0)
    print('Unchanged portability gate GREEN; lossless native channel identity verified.')
