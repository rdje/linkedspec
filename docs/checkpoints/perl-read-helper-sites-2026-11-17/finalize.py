"""One-shot review notes and final book vocabulary; original drafts remain retained."""
import hashlib
import json
from pathlib import Path
import stat
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
BOOK = Path('docs/linkedspec-book/src/development/documentation-workflow.md')
assert not (BASE / 'finalize-before.tar.gz').exists()
paths = [Path(__file__).resolve().relative_to(Path.cwd()), BOOK]
with tarfile.open(BASE / 'finalize-before.tar.gz', 'x:gz') as packed:
    for path in paths:
        packed.add(path, arcname=str(path), recursive=False)
(BASE / 'finalize-before-identities.json').write_text(json.dumps({str(p): dict(bytes=p.stat().st_size,
    sha256=hashlib.sha256(p.read_bytes()).hexdigest(), mode=stat.S_IMODE(p.stat().st_mode)) for p in paths}, indent=2) + '\n')
s = BOOK.read_text()
old = 'The seven observed helper-name tails delimit this source vocabulary; unknown library and generated loaders remain separate.'
new = 'The observed tails are `bytes`, `load_json`, `packet`, `read_file`, `read_fixture`, `read_json` and `slurp`. They delimit this source vocabulary; unknown library and generated loaders remain separate.'
assert s.count(old) == 1
BOOK.write_text(s.replace(old, new))
(BASE / 'REVIEW.md').write_text('''# Perl read-helper formal and caller source qualification

Owner: `TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.1`.
Activation: `48daa024ba9b51ca45dec54499f3a377d34bfd3a`.

Use the qualified readonly reader; original review.py deliberately retains its
source-head refusal:

```sh
bash tools/run_python_project_data.sh docs/checkpoints/perl-read-helper-sites-2026-11-17/review_qualified.py
bash tools/run_python_project_data.sh docs/checkpoints/perl-read-helper-sites-2026-11-17/review_qualified.py --current
```

Never replay capture, qualifier, publication or validation writers. Default
recovery reads retained source/observations, without a live MEMORY/task status
predicate. Optional --current checks159 current source bodies/modes/locality;
it is a dated source boundary, not a new runtime verdict. Native instruments
consume source strings; inspected LinkedSpec test/support/application bodies
remain inert. No source helper or child executes.

All159 original/named source bytes and modes recover through exact clean-base
Git revision/blob/SHA256 references to the accepted request and source identity
ledger. New instruments are retained before their semantic uses. PPI1.270
round-trips all sources without unknown tokens or stderr. All322 previous IO
site identities/modes/operands/roles remain exact. Definitions and caller Words
are bound to physical source slices, locations and guards; full source slices
preserve heredoc payloads that token content alone omits.

The128 file-read source routes retain83 named read-helper definitions. There
are81 adjacent leading tuple/shift formal-to-open source relations and one
direct $_[0] relation in bytes;45 reads have no named-helper context. The packet
helper concatenates a fixed prefix, its name formal and a suffix; its operand
stays explicitly constructed for finite-path child2. Neither source grammar
nor a matching formal symbol proves actual Perl scope, value or dispatch.

The bounded vocabulary contains seven observed helper-name tails: bytes,
load_json, packet, read_file, read_fixture, read_json and slurp. Every342 matching
Word remains:83 declaration Words,14 hash keys,243 same-source named call forms
and two without a bounded formal/open relation. Every source argument group
and caller guard survives. Of243 relations,172 have a syntactically scalar
prefix and71 remain missing/list-expansion unqualified. These source ordinals
are not evaluated argument counts/values. Anonymous, namespace, alias,
prototype, library and phase semantics retain their separate owners.

Twelve independent source specimens distinguish tuple/shift/implicit-argument
forms, bare calls, actual intervening writes, anonymous/guarded/duplicate/
package/method/key/namespace contexts, scalar/list/constructed argument groups
and inert heredoc text. A real formal-order swap changes the source slot and
selected group, producing RED at native lexer0. Nine separate evidence
corruptions reject definition/read/caller population, slot, qualification,
caller identity/context/group and definition-body faults. Current159 bodies/
modes/locality pass. No input path or target body is newly resolved here.

The first extractor defines a helper named pos. Unqualified calls select the
Perl regex-position operation and return null; the native process exits0 with
empty stderr, then the Python summary stops with TypeError. Its original
producer/input/native channels survive; the first outer exception was observed
without a separate complete outer-channel capture. A native minimal diagnostic
and B::Concise expose pos versus entersub. An exact helper/call rename alone
gives old-null RED/new-[1,1,1] GREEN at both native exits0. All prior source/IO
roles remain unchanged. The original lexer is historical; use lexer-qualified.pl.

The preliminary projection retains bytes as outside its leading-declaration
grammar. A distinct frozen relations.py adds the actual direct $_[0] source
form before final qualification. The original logic.py/projection remain
unchanged. No old source/result hash is refreshed.

The first recovery reader independently rejects two non-sub source heads.
Actual scalar_numeric_contract.t/scalar_text_contract.t BEGIN entries are
PPI::Statement::Scheduled objects satisfying isa(Sub). A controlled inert BEGIN
and named sub reproduce the public class distinction. Original reader RED1,
qualified recovery GREEN and scheduled-row-to-helper promotion RED are separate
retained observations. The wrapper checks every exact raw source head and
requires sub for named helpers; unnamed phase rows remain without helper
credit. Source input bodies, native observations and roles are unchanged.

Finite literal/root/File::Spec caller/direct-open paths and the constructed
packet body remain child2; reconciliation3, library/process sibling3, generated/
inline sibling3.1.2 and broader independent semantics3.2 remain open. Full
external Perl/PPI/Python/debugger/library/cache/toolchain/OS/inherited environment,
outer-first-use/per-read/source-origin/physical and inherited native custody
remain4.2/SESSION5. No complete graph, resolved callee/phase, evaluated argument
or path, reached IO, runtime/backend parity, registration or canonical admission.

Actual post48daa024 monitor metadata estimates13600490 non-thin bytes/four
ahead versus cached published3e04f083. This slice, fresh remote, wire/server and
future bounds are excluded. Selected monitor/preceding-normal metadata is
copied after use; raw pack stays ignored on this volume. Independent actual-
file falsification30 and native4.2 remain open. Earlier publication3e04f083
stays separate from these later focused records requiring fresh canonical
proof before their next actual push.

Focused validation records cover historical/current qualified recovery, the
changed book/rendered paragraph, memory, both histories, routing pressure and
whitespace. Task index/maintained scope/Knowledge are refreshed; normal hooks
govern landing. Shared runtime/tool/checker/policy/storage defaults, dependency
pins, caps and application/test source remain unchanged.
''')
