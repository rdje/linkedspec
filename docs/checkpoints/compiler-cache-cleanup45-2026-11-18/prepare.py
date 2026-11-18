"""Adapt only the allowed roots of the accepted pure cleanup guard."""
from pathlib import Path

base = Path(__file__).resolve().parent
source = (base / 'accepted_support.py').read_text()
source = source.replace("SOURCE='.linkedspec-data/scratch/ls004-adoption26/pre-adoption-rust-target'\nQUARANTINE=SOURCE+'-cleanup46-3-quarantine'", "SOURCES=('rust/target/debug/incremental', '.linkedspec-data/cache/nested-tree-rust-emitted-target/debug/incremental')")
source = source.replace("if relative not in (SOURCE,QUARANTINE):", "if relative not in SOURCES + tuple(path+'-cleanup45-quarantine' for path in SOURCES):")
assert 'QUARANTINE=' not in source and 'wrong disposal root' in source
target = base / 'support.py'
assert not target.exists()
target.write_text(source)
