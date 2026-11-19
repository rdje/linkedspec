"""Retire only this case's two consumed packs and completed native index."""
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import stat

ROOT = Path(__file__).resolve().parents[3]
DATA = ROOT / '.linkedspec-data/monitor-retention45-2026-11-19'
spec = importlib.util.spec_from_file_location('accepted_cleanup_access',
        ROOT / 'docs/checkpoints/REPO-HYGIENE.24.2/cleanup.py')
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
m.DATA = DATA


def digest(descriptor):
    os.lseek(descriptor, 0, os.SEEK_SET)
    result = hashlib.sha256()
    while chunk := os.read(descriptor, 1024 * 1024):
        result.update(chunk)
    return result.hexdigest()


def main():
    os.chdir(ROOT)
    m.require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed wrapper')
    m.require(not (DATA / 'raw-retirement-plan.json').exists(), 'retirement already started')
    baseline = json.loads((DATA / 'result.json').read_bytes())
    retained = json.loads((DATA / 'retained1/stdout.json').read_bytes())
    verified = json.loads((DATA / 'native-validation/recovered-result.json').read_bytes())
    latest = json.loads((ROOT / '.linkedspec-data/push-monitor-v2/latest.json').read_bytes())
    m.require(latest['raw_pack_retained'] is False and latest['raw_pack_path'] is None,
              'current measurement still needs a raw capture')
    m.require(verified['result'] == 'PASS' and verified['native_index_exit'] == verified['native_verify_exit'] == 0,
              'raw consumer has not completed')
    selected = [
        (Path(baseline['evidence']) / 'outgoing-estimate.pack', baseline['pack_bytes'], baseline['pack_sha256']),
        (Path(retained['raw_pack_path']), verified['pack_bytes'], verified['pack_sha256']),
        (Path(verified['index']), verified['index_bytes'], verified['index_sha256']),
    ]
    m.require(len({path for path, _, _ in selected}) == 3, 'duplicate retirement member')
    rows = []
    for path, size, expected in selected:
        m.require(not path.is_absolute() and '..' not in path.parts
                  and path.parent.parent == Path('.linkedspec-data/push-monitor')
                  and path.name in ('outgoing-estimate.pack', 'outgoing-estimate.idx'), 'unexpected raw path')
        m.directory(path.parent)
        m.SOURCE = path.parent.as_posix()
        lib = m.support()
        info = (ROOT / path).lstat()
        m.require(stat.S_ISREG(info.st_mode) and info.st_uid == os.getuid()
                  and info.st_dev == ROOT.stat().st_dev and info.st_nlink == 1
                  and info.st_size == size, 'unsafe or changed raw identity')
        descriptor = os.open(ROOT / path, os.O_RDONLY | os.O_NOFOLLOW)
        try:
            m.require(digest(descriptor) == expected and m.logical(lib.identity(os.fstat(descriptor)))
                      == m.logical(lib.identity(info)), 'raw payload or identity differs')
        finally:
            os.close(descriptor)
        rows.append(dict(path=path.as_posix(), identity=lib.identity(info), uid=info.st_uid, sha256=expected))
    m.output('raw-retirement-plan.json', dict(selected=rows, latest_head=latest['head'],
             limits='Only current-case consumed outputs; all pre-existing monitor artifacts remain untouched.'))
    with (ROOT / rows[0]['path']).open('rb'):
        try:
            m.idle(rows, 'raw-held-inode-control', source=DATA.relative_to(ROOT).as_posix())
        except ValueError as error:
            m.require('active liveness observation' in str(error), 'unrelated held-inode refusal')
            control = m.load('raw-held-inode-control.json')
            m.require(any(hit['inode_match'] for hit in control['hits']), 'held inode was not observed')
        else:
            raise ValueError('held raw inode incorrectly declared idle')
    for index, parent in enumerate(sorted({Path(row['path']).parent for row in rows})):
        m.idle(rows, 'raw-idle-' + str(index), source=parent.as_posix())
    removed = []
    for row in rows:
        path = Path(row['path'])
        m.SOURCE = path.parent.as_posix()
        lib = m.support()
        root_info = (ROOT / path.parent).lstat()
        root = dict(identity=lib.identity(root_info), uid=root_info.st_uid)
        access = lib.ConfinedTree(ROOT, m.SOURCE, root['identity'], {})
        try:
            m.root_check(lib, access, root)
            descriptor = access.open(path.name)
            try:
                m.file_check(lib, descriptor, dict(row, path=path.name))
                m.require(m.logical(lib.identity(access.stat(path.name))) == m.logical(row['identity']),
                          'raw name replaced before unlink')
                access.unlink(path.name)
            finally:
                os.close(descriptor)
        finally:
            access.close()
        m.require(not os.path.lexists(ROOT / path), 'retired raw output remains')
        removed.append(path.as_posix())
    result = dict(result='PASS', removed=removed, logical_bytes=sum(row['identity'][3] for row in rows),
                  allocated_file_bytes=sum(row['identity'][6] * 512 for row in rows),
                  held_inode_refused=True, native_liveness_passed=True, latest_metadata_preserved=True,
                  limits='File accounting only; no physical-space or exact historical raw replay claim.')
    m.output('raw-retirement-result.json', result)
    print(json.dumps(result, sort_keys=True))


if __name__ == '__main__':
    main()
