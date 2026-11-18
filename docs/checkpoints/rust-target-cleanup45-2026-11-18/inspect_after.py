"""Read-only reconciliation after the real Cargo clean identity refusal."""
import importlib.util
import json
from pathlib import Path

producer = Path(__file__).with_name('cleanup.py')
spec = importlib.util.spec_from_file_location('cleanup_probe', producer)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
module.context('9cb37953e4020335244ecbe437c03a9183060ce1')
saved = module.load('9cb37953e4020335244ecbe437c03a9183060ce1')
current = module.census(module.TARGET)
print(json.dumps({'before': saved['replacement'], 'after': current}, sort_keys=True))
cutoff = (module.ROOT / module.DATA / 'state.json').stat().st_mtime_ns
for item in (module.ROOT / module.TARGET).rglob('*'):
    row = item.lstat()
    if row.st_ctime_ns >= cutoff:
        print(json.dumps(dict(recent_path=item.relative_to(module.ROOT).as_posix(), size=row.st_size,
                              nlink=row.st_nlink, mtime_ns=row.st_mtime_ns, ctime_ns=row.st_ctime_ns,
                              mode=oct(row.st_mode)), sort_keys=True))
print('root entries:', sorted(item.name for item in (module.ROOT / module.TARGET).iterdir()))
