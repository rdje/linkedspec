"""One-shot retained review notes and after-use monitor metadata."""
import hashlib,json,shutil,stat,tarfile
from pathlib import Path
BASE=Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE/'finalize-before.tar.gz').exists()
with tarfile.open(BASE/'finalize-before.tar.gz','x:gz') as tar:
    p=Path(__file__).resolve().relative_to(Path.cwd());tar.add(p,arcname=str(p),recursive=False)
source=Path('.linkedspec-data/push-monitor/20261117T173723.167674Z')
target=BASE/'telemetry';target.mkdir()
for p in sorted(source.iterdir()):
    if p.name in ('outgoing-estimate.pack','pack-stderr.log'):continue
    assert p.is_file() and not p.is_symlink() and p.stat().st_dev==Path.cwd().stat().st_dev
    shutil.copy2(p,target/p.name)
result=json.loads((target/'result.json').read_bytes())
assert result['head']=='193cf737dc4de027728146ab7bbdf7687cf2d0a7' and result['estimated_non_thin_pack_bytes']==11334895
owner='TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.1'
p=Path('docs/claims/'+owner+'.json');record=json.loads(p.read_bytes())
record['claims'].append(dict(name='post-capacity-outgoing-estimate',statement='Actual committed193cf737 monitor estimates11334895 non-thin bytes/two ahead versus cached published3e04f083; this slice is excluded.',scope=result['limits'],
    rederive=dict(status='checked',command='bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py',granularity='Actual retained committed/cached-origin range, producer/config/ref/command channels and logical object metadata. A future monitor invocation measures a different epoch.',result=json.dumps(result,sort_keys=True)),
    falsify=dict(status='gap',repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.30',reason='Metadata/empty-range/stream/stat/footer checks remain retained; independent actual-file falsification remains30. Raw diagnostic pack stays ignored on this repository volume.'),
    durability=dict(status='gap',repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2',reason='Selected monitor metadata and producers are copied after use; no original before-use or physical/native provenance credit is added. Full external Git/compressor/library/cache/toolchain/OS/inherited environment/outer-first-use/per-read/source-origin custody remains4.2/SESSION5. No fresh remote, wire/server or future-size promise.')))
p.write_text(json.dumps(record,indent=2)+'\n')
(BASE/'REVIEW.md').write_text('''# Bounded nonadjacent Perl literal source qualification

Owner: `'''+owner+'''`.
Activation: `193cf737dc4de027728146ab7bbdf7687cf2d0a7`.

The complete retained159-source population is recovered from the immutable
original/named source archives by exact Git revision/blob/SHA256/bytes/mode.
The actual new request retains those source bytes before PPI use. No inspected
program, test, helper or BEGIN block executes.

PPI1.270 round-trips every source without unknown tokens or stderr. All322 IO
sites and192 open identities match the preceding IO ledger. The wider census
retains3218 quoted-variable statements, including188 restricted single-my
simple ASCII relative-literal declarations. The same-parent guarded-open pass
adds no nonadjacent binding; its one adjacent baseline agrees with the earlier
qualification at every declaration/use/mode/target field. The41492-byte legacy
JSON body/mode agrees with its earlier target archive. It is a historical
comparison baseline, never a new successful native observation.

All122 unresolved file operands remain explicit. The raw841 symbol
cooccurrences across quoted statements and scopes are diagnostic context, not
bindings; their full original result stays retained. A quoted INC lookup key
is an expression component. Constructed/helper/library/non-open/generated
forms, broader declaration/scope/alias/callee/phase/interpolation semantics and
independent graph closure remain with2/3/4, sibling3.1.2 and broader3.2.

Eight independent source specimens cover nonadjacent unrelated declarations,
intervening writes, opaque calls, outer scope, quoted-only source, INC lookup,
inert BEGIN and shadowing. Replacing an unrelated literal declaration with a
path write makes the independent binding oracle RED at both native lexer
exits0. Eight separate document/source/site/role/operand/quote/qualification/
target evidence changes reject. Current160 source/target bodies/modes pass.

The bounded source grammar does not evaluate Perl. Same PPI parent and allowed
intervening literal declarations are source conditions, not complete lexical
or runtime scope proof. No full dependency graph, canonical registration,
runtime/backend parity or native admission is claimed. External PPI/Perl/
Python/library/cache/toolchain/OS/inherited environment/physical/outer-first-use/
per-read/source-origin and original baseline custody stay4.2/SESSION5-owned.

Readonly historical recovery and optional current identity check:

```sh
bash tools/run_python_project_data.sh docs/checkpoints/perl-nonadjacent-literals-2026-11-17/review.py
bash tools/run_python_project_data.sh docs/checkpoints/perl-nonadjacent-literals-2026-11-17/review.py --current
```

Never replay any capture, qualifier or publication writer. The original
verbose reader/result is retained before a presentation delta: remove one
unused expression, gate both producer epochs and bound CLI output. Every
result agrees exactly after the presentation projection. Original hashes and
source observations remain unchanged. See reader-presentation.diff and
reader-qualification.json.

The first documentation publisher updates the task/root/roadmap then stops on
an assumed November17 marker absent from docs/TASK_TREE.md. The following index
refresh made the outer shell exit0; that does not mean the publisher passed.
Original producer/before-image/partial state and an honest observed failure
record remain. Separate publish_complete.py uses the actual Current frontier /
Latest PNT slice markers and completes only remaining docs. Its before-image
precedes use; original publisher is never replayed or rehashed.

Actual post193cf737 monitor telemetry estimates11334895 non-thin bytes/two
ahead against cached published3e04f083. Raw pack remains ignored on this volume;
this slice, fresh remote state, wire/server and future growth are excluded.
Selected metadata is copied after use; independent actual-file falsification30
and native4.2 remain open. The published checkpoint stays distinct from later
focused records that need exact canonical proof at their next real push.

Focused validation records cover the readonly source controls, task index,
maintained-reference scope, Knowledge, mdBook/rendered paragraph, memory,
history pressure and whitespace. Normal hooks govern landing. Full canonical
CI is deferred to its designated admission/push owners; no full gate or push
is part of this source slice.
''')
