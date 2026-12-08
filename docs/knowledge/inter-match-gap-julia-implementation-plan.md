---
id: inter-match-gap-julia-implementation-plan
title: Julia inter-match gap capture extends existing recognition and source authorities in five implementation leaves
answers:
  - "how will Julia implement inter match gap capture"
  - "which Julia task implements named regex slots and capture_gaps"
  - "where does Julia gap state belong"
  - "does Julia gap capture widen RecognitionFrameState"
  - "when must Julia select a match relative to LS for capture_gaps"
  - "how does Julia convert UTF-8 code unit registers to gap scalar spans"
  - "what carries Julia gap metadata through reconstruction"
  - "does the Julia generated plan change for capture_gaps"
  - "which Julia descriptor fields will expose gap metadata"
  - "how will emitted Julia gap execution be proved"
  - "how many Julia temporary workspace owners are expected after emitted gap proof"
  - "which Julia primary command implements capture_gaps"
  - "what are the Julia gap admission roles"
  - "how does Julia gap admission change rollout and mutations"
  - "is Julia capture_gaps implemented now"
  - "how does Julia keep loaded gap metadata from leaking absolute paths"
  - "do Julia private gap helpers widen the supported ActionIR call inventory"
  - "how does loaded source identity affect Julia descriptor equality"
  - "which Julia descriptor tests changed for gap metadata"
  - "does Julia run EX or E at the repeated choice maximum"
date: 2026-08-16
status: Julia private gap path admitted through exact nine-role primary composition; shared Lua has since advanced governance to 7 complete / 2 pending while public rows remain pending
tags: [julia, capture, segmentation, named-slots, recognition, source-location, generated-source, emitted-source, primary, plan]
evidence: "INTER-MATCH-GAP-CAPTURE.5.1-.5.5 implement and privately admit logical source identity and exact authored/static/compiled provenance; existing-recognition-authority native state/accessors/lifecycle; normalized SpecFile JSON reconstruction; compatible detached descriptors; same-runtime generated-v2 execution; independently loaded emitted direct/traced proof; and the existing primary CLI adapter. The permanent consumer retains 105 metadata + 33 native + 46 carrier + 105 emitted assertions and adds 30 exact admission assertions. Its nine declared roles execute once in order and register once in ordinary Julia discovery, canonical CI, and the rooted route after Dart. Julia alone advances to rollout 5/4/58; ten dormancy mutations become ten admission mutations. Storage stays 20 owners / 5 packages, ActionIR stays 246, and generated format 2 ordered {label,family} remains exact."
reverify: "bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no -e 'include(\"julia/test/inter_match_gap_capture_contract_test.jl\")' && bash tools/run_python_project_data.sh tools/check_inter_match_gap_capture_contract.py && bash tools/check_inter_match_gap_capture_six_runtime.sh && bash tools/run_julia_local.sh"
---

# Julia inter-match gap implementation plan

## December 8 maximum exit repair

`SESSION-STARTUP-READING.27.2.10.4.3` restores ADR 0045's `E` route at the
maximum of a repeated regex choice. Julia previously returned
`["EX","-tail"]` on `xx-tail` with maximum two and an explicit `EX` return.
It also entered `LX` at the maximum when `EX` was absent. The interpreter
now selects `E` directly and installs the committed tail first, including
the whole input at maximum zero. A satisfied exhaustion on `x-tail` still
returns `["EX","-tail"]` at cursor 1. The native and generated-plan
fixtures distinguish both phases, bounds and actual selected slots.

`INTER-MATCH-GAP-CAPTURE.5.0` is behavior-free. It confirms that Julia currently accepts numeric selectors but
treats named declarations, named selectors, and `@capture_gaps` as raw invalid rule-body syntax. The four future
accessors parse as ordinary action calls and fail at runtime with structured `unknown_helper` diagnostics. A
legacy `@move_pos` member survives as a split-marker body element but has no compiled metadata or native execution
effect. The existing primary adapter likewise reports parser compilation failure for the complete future syntax.

## Implemented `.5.1` metadata boundary

Julia now accepts spacing-insensitive named regex declarations beside anonymous declarations in one authored
order. Slot identity reuses the generated pinned Unicode-17 scanner without normalization or case folding;
ASCII-digit-only names remain reserved for numeric selectors. Action-edge AST and compiled state preserve
unindexed, numeric, named, and malformed authored selectors, while compilation resolves the exact target index
and nullable stable name. A dedicated directive body kind retains `@capture_gaps` and validates duplicate,
ineligible ownership/mode, and anonymous legacy-marker boundaries before generic mixed-edge diagnostics.

`SpecFile.source_id` is the single logical static-source carrier. It defaults to `inline` for legacy constructors
and JSON, survives both staged layers and private primary parsing, and supplies every slot/directive/edge row and
portable diagnostic. Loaded relative requests retain their caller spelling; absolute host requests reduce to the
basename. The complete Julia gate exposed the otherwise-hidden risk that compiled metadata would persist a
scratch absolute path; the corrected production loader now keeps the established compiled/descriptor path-opacity
contract while retaining logical source provenance.

The final consumer is permanent and admitted. Its retained stages pass 105 metadata, 33 native, 46 carrier, and
105 emitted assertions; its final role ledger adds 30 admission assertions. Ordinary package discovery includes it
once, canonical CI executes it once explicitly, and the rooted recurring driver runs it once after Dart. The Julia
facade still gains no gap token. Ten reason-checked mutations independently reject consumer identity, role-ledger
order, ordinary/canonical/rooted omission or duplication, primary ownership, later-runtime skips, and facade drift.
`.5.4` advanced storage from the pre-emitted 19-owner boundary to exactly 20 temporary-workspace owners while
retaining five package trees; `.5.5` adds no new storage owner.

## Implemented `.5.2` native boundary

The existing recognition invocation/token now owns capture activation, immutable input and invocation identity,
detached selected-entry identity, committed gap cursor, accepted-edge count, and current candidate or tail. Its
existing transaction snapshot restores every mutable gap field on rollback. Detached `RecognitionFrameState`
remains exactly cursor/boundary/marks, so Julia gains no parallel stack, cursor, token, or observed-frame field.

Capture-enabled repetitions alone preselect and install the candidate before `LS`. That candidate remains visible
through the edge action, child target, and `LE`; the child-extended post-`LE` cursor commits before `IT`. Successful
terminal tails are installed before `LX`, `EX`, or `E`. The permanent consumer proves prefix/interstitial/tail and
empty gaps, Unicode scalar spans, falsey and whole-rule results, child cursor extension, entry identity, nesting,
rollback, terminal modes, failed minimums, direct entry, and unchanged legacy behavior.

`entry_slot()`, `gap_span()`, `gap_text()`, and `gap_kind()` are private zero-argument runtime helpers. They are
accepted by the resolver through a dedicated private family and are deliberately absent from the supported
ActionIR call-name inventory. The duplicate-slot matrix caught the first implementation widening that inventory;
the corrected boundary keeps it exactly 246 while retaining exact arity, unavailable-context, and cursor-
regression diagnostics. UTF-8 code-unit registers cross the existing immutable `SourceAuthority` only when a
detached zero-based Unicode-scalar span or text value is requested.

## Implemented `.5.3` carrier boundary

Normalized `SpecFile` JSON is the sole reconstruction carrier and recompiles through the ordinary compiler. Rule
descriptor metadata now returns fresh detached `regex_slots`, nullable `capture_gaps`, and five-field
`resolved_slot_edges` projections. The pre-existing `resolved_edges` shape and `{label,idx}` dependency references
remain byte-for-byte compatible; mutating a returned projection cannot alter compiled state or a later descriptor.

Direct and trace-disabled generated-v2 entrypoints receive that reconstructed `CompiledSpec`, build the unchanged
ordered `{label,family}` plan, and spend the same runtime authority as native execution. The permanent proof covers
values, child-extended cursors, nesting, rollback, unavailable-context and cursor-regression failures, and exact
generated source identity while retaining source format 2.

Descriptor provenance is deliberately logical-source-sensitive. A source parsed inline projects `inline`; the same
text loaded as `descriptor.spec`, `marked.spec`, or `markerless.spec` projects that basename. Complete package proof
therefore corrected two direct dependents: exact rule-meta key inventories now require the three additive fields,
and loaded-vs-inline comparisons rewrite only expected logical source IDs instead of erasing provenance. Runtime
semantics, generated plans, and all legacy descriptor rows remain identical.

## Implemented `.5.4` emitted boundary

The dormant consumer calls `emit_julia_source_v2` without changing production emission. One caller-owned host is
created under the repository-routed temporary root; its private writable depot is layered before the retained
repository depot and Julia system depots, package access is offline, and compiled modules are disabled. Ten value
modules and two typed-error modules are each included into their own fresh host module, then executed through both
direct and traced entrypoints against the native result or diagnostic authority.

The value matrix covers Unicode and empty spans, falsey accepted child payloads, child cursor extension, detached
entry identity, nesting, rollback, exact lifecycle order, terminal/no-match behavior, failed minimum, direct entry,
and unflagged legacy behavior. The error modules retain generated execute stage/code, their emitted source identity,
and the exact native unavailable-context or cursor-regression marker. All twelve trace files retain generated rule
entry and source identity. Recursive cleanup removes the host, private depot, modules, manifest, runner, and traces;
the storage oracle rejects the unregistered owner at 19→20 before accepting this exact twentieth path.

## Implemented `.5.5` primary and admission boundary

The admitted consumer reads Julia's nine-role array from the neutral contract, requires exact declared order and
unique identity, dispatches each role once, and requires the completed set to equal the declared map. The primary
role reuses `run_cli` with the ordinary `--inline-spec` and `--input` options. Input
`alpha, beta | gamma\n- delta` returns four recognized words paired with exact separators `""`, `", "`,
`" | "`, and `"\n- "`; no new command or secondary execution path exists.

Ordinary `julia/test/runtests.jl`, canonical `tools/run_ci_local.sh`, and the rooted recurring driver each register
the consumer exactly once. The rooted order is neutral, Perl, Rust, Dart, Julia, then explicit PUC Lua and LuaJIT
skips. Only `julia_runtime` becomes complete. The semantic ledger appends only
`julia_runtime_regression`, reaching 58; ten Julia admission mutations replace the former ten dormancy mutations.
All facade, schema, semantic/MCP, capability, CLI-manifest, README, later-runtime, and public rows remain unchanged.

## Five dependency-ordered leaves

1. `.5.1` adds authored/static/compiled identity. `SpecFile` gains a defaulted logical `source_id`; named and
   anonymous regex declarations share one order through the pinned Unicode-17 label scanner; all-digit names are
   rejected; unindexed/numeric/named selector provenance and the dedicated directive survive compilation. The
   exact nine static diagnostics are source-aware. The permanent final consumer is created at
   `julia/test/inter_match_gap_capture_contract_test.jl` but ten checker-local mutations keep it absent from
   ordinary, canonical, and rooted execution.
2. `.5.2` extends only the private recognition authority. The existing invocation/token now owns activation,
   immutable input and invocation identity, detached entry identity, committed gap cursor, accepted-edge count,
   and current gap. Token rollback restores mutable gap state. Detached `RecognitionFrameState` remains exactly
   cursor, boundary, and marks; there is no second stack, cursor, or token family. Private zero-argument
   `entry_slot()`, `gap_span()`, `gap_text()`, and `gap_kind()` use existing action dispatch, remain outside the
   supported ActionIR inventory, and retain exact arity, unavailable-context, and cursor-regression diagnostics.
3. `.5.3` uses normalized `SpecFile` JSON as the sole reconstruction carrier and recompiles normally. Descriptor
   rule metadata adds separate fresh `regex_slots`, `capture_gaps`, and five-field `resolved_slot_edges` values,
   preserving legacy `resolved_edges` and `{label,idx}` references. Direct and traced generated execution spend
   the same runtime; source format 2 and ordered `{label,family}` plan rows remain exact. This leaf is complete.
4. `.5.4` calls `emit_julia_source_v2` and independently loads ten value plus two typed-error modules from one
   repository-routed offline host project. A private writable depot is layered only over the retained repository
   depot and Julia system depots. This exact consumer is expected to advance the Julia temporary-workspace oracle
   from 19 to 20 owners while keeping the five locked package trees and proving complete cleanup. This leaf is complete.
5. `.5.5` reuses the existing primary CLI adapter, removes dormancy, and executes the nine contract roles exactly
   once: `native_execution`, `ordinary_reconstruction`, `descriptor`, `generated_plan`, `emitted_source`,
   `target_lifecycle`, `recursion_and_rollback`, `portable_diagnostics`, and `primary_command`. Ordinary,
   canonical, and rooted registration are each exact once. Only `julia_runtime` advances, from 4/5/57 to
   5/4/58 by appending `julia_runtime_regression`; ten dormancy mutations become ten admission mutations. This
   leaf is complete.

## Existing authorities to preserve

The runtime already owns a private recognition transaction with per-invocation state and token snapshots. Gap
state attaches there, not to a second stack and not to detached observed frame state. Candidate context remains
visible through action, target entry, and enclosing `LE`; an accepted child-extended post-`LE` cursor commits
before `IT`. Successful terminal tails are installed before existing `LX`, `EX`, or `E`; falsey accepted results,
whole-rule returns, failed minimums, rollback, nesting, direct entry, and legacy marker behavior retain their
neutral meanings.

Runtime registers are zero-based UTF-8 code-unit offsets. The current immutable input `SourceAuthority` is the
only permitted bridge to detached Unicode-scalar gap spans and exact text. Static provenance uses the separate
logical spec identity. Generated, descriptor, primary, semantic/MCP, capability, facade/schema/README, public
helper, and typed-source outward surfaces do not gain authority during the private rollout.

## Links

- Neutral contract and current rollout: [[inter-match-gap-executable-contract-plan]]
- Existing Julia transaction authority: [[julia-recognition-transaction-integration]]
- Existing Julia source authority: [[julia-runtime-matching-state]]
- Existing Julia generated-source authority: [[julia-generated-source-v2-rule-local-cursor]]
- Existing Julia storage boundary: [[julia-project-data-ssd-storage]]
- Decision: ADR `0045`
- Task owner: `docs/tasks/INTER-MATCH-GAP-CAPTURE.md`

## 2026-09-11 — complete consumer source reading

Julia reading .1.35 completes `julia/test/inter_match_gap_capture_contract_test.jl`
with lines320-1623:1,304 fragments /41,294 baseline-identical bytes, raw SHA-256
1d72252b917043300ea0a1c27eddcae4d04151dc2204034d58fd2f7fbf1db850.
Together with logical-helper1-196, the group reads1,500 fragments /48,303 bytes;
ordered range SHA607ea66a1461b2b143e4b7715c52a12da5ed7ad85949c26f61b0c34e37e7f080.
Cumulative credit is35/52 groups,50,925 lines /1,769,789 bytes and48 complete files.

The completed source separately asserts logical loaded/primary identities and ten
static diagnostic cases; native prefix/interstitial/tail and empty scalar spans;
child-extended cursor commitment, nested state, rollback, terminal modes, failed
minimums, direct-entry absence, arity and unavailable/regressing context. Detached
descriptor mutation cannot change compiled metadata. Normalized reconstruction and
generated direct/traced routes preserve values and generated diagnostic identity.

The emitted matrix uses ten value and two failure modules in a managed fresh offline
host, compares direct/traced results and plans, inspects traces, and verifies cleanup.
The separate nine-role ledger additionally checks declared order and exact-once
execution, with actual module loading and an exact primary CLI result. The existing
consumer passes105/33/46/105/30 assertions (319). Neutral governance is currently
9 complete /0 pending with63 semantic mutations and public8/15/10/34; prior rollout
counts above are dated implementation stages. Finite covered cases do not close the
known recognition-effect .2.3 or null-selector .2.23 repairs, or any other owner.
The exact shared focused command is appended to [[julia-logical-helper-execution]].

## Closed .1.35 comprehension retained for numeric-metadata activation

JULIA-STARTUP-READING.2.22.1 routes only this original field from clean
c026b28b50750bec6dc71812ab64ba319de941c3. Other closed-node fields and every Goal/Acceptance remain unchanged.

```text
  Comprehension: Complete gap metadata diagnostics, scalar spans and lifecycle/rollback/terminal controls; detached descriptors and normalized/generated carriers; fresh offline emitted ten-value/two-error matrix with exact trace/cleanup; nine ordered roles execute once. Logical prefix reconstructs emitted payloads, maps typed truth values using an explicit ActionBlock row, preserves diagnostic arity precedence and sets up primary/offline emitted execution. Logical suffix remains unread.
```

Additional original .1.35 narrative fields retained for the separately owned
numeric-audit finding (same clean activation; no credit or contract changes):

```text
  Knowledge: Append exact current source and focused evidence to docs/knowledge/inter-match-gap-julia-implementation-plan.md and docs/knowledge/julia-logical-helper-execution.md; preserve all prior dated evidence.
  Findings: No new confirmed defect or closure. Julia .2.1-.2.25, shared budget .82, book search .41.9 and all prior repairs remain pending.
```

## Numeric-metadata activation preservation recipe

This producer retains the original complete .1.35 node after restoring only its
three routed narrative fields, both prior card bodies, and every original
Goal/Acceptance. Four deliberate field/pointer/credit/intake corruptions must reject.
Run the fenced Python through the managed Python wrapper from an ignored local
script; no generated proof belongs in Git.

```python JULIA_METADATA_HEADROOM
# JULIA_METADATA_HEADROOM
from pathlib import Path
import re, subprocess
base='c026b28b50750bec6dc71812ab64ba319de941c3'
task='docs/tasks/JULIA-STARTUP-READING.md'
home='docs/knowledge/inter-match-gap-julia-implementation-plan.md'
intake='docs/knowledge/julia-function-projection-metadata-gaps.md'
def original(path):
    return subprocess.check_output(['git','show',base+':'+path]).decode()
def nodes(text):
    return {m[1]:m[0] for m in re.finditer(r'^- ID: `([^`\n]+)`\n.*?(?=^- ID:|\Z)',text,re.M|re.S)}
old=original(task); before=nodes(old); closed=before['JULIA-STARTUP-READING.1.35']
fields=[line for line in closed.splitlines() if line.startswith(('  Comprehension:','  Knowledge:','  Findings:'))]
assert len(fields)==3
pointers={field:field.split(':',1)[0]+': Verbatim .1.35 field: '+home+'.' for field in fields}
parent=next(line for line in before['JULIA-STARTUP-READING.2.22'].splitlines() if line.startswith('  Evidence:'))
lua=next(line for line in before['JULIA-STARTUP-READING.2.22'].splitlines() if line.startswith('  Lua counterpart intake'))
def verify(tree, card, intake_card):
    current=nodes(tree); restored=current['JULIA-STARTUP-READING.1.35']
    for field, pointer in pointers.items():
        assert restored.count(pointer)==1 and card.splitlines().count(field)==1
        restored=restored.replace(pointer,field,1)
    assert restored==closed and intake_card.splitlines().count(parent)==1
    assert intake_card.splitlines().count(lua)==1
    old_body=original(home).split('\n---\n',1)[1]
    assert old_body in card
    assert original(intake).split("\n---\n",1)[1] in intake_card
    for key, node in before.items():
        contract=lambda text:re.findall(r'^  (?:Goal|Acceptance):.*$',text,re.M)
        assert key in current and contract(current[key])==contract(node)
tree=Path(task).read_bytes().decode(); card=Path(home).read_bytes().decode(); intake_card=Path(intake).read_bytes().decode(); verify(tree,card,intake_card)
activation=next(line for line in closed.splitlines() if line.startswith('  Activation commit:'))
controls=[
    (tree,card.replace(fields[0],fields[0]+'BROKEN',1)),
    (tree.replace(pointers[fields[1]],pointers[fields[1]]+'BROKEN',1),card),
    (tree.replace(activation,activation+'BROKEN',1),card),
]
for bad_tree,bad_card in controls:
    try:verify(bad_tree,bad_card,intake_card)
    except AssertionError:pass
    else:raise AssertionError('corruption accepted')
try:verify(tree,card,intake_card.replace(lua,lua+'BROKEN',1))
except AssertionError:pass
else:raise AssertionError('Lua intake corruption accepted')
print('PASS exact .1.35 routing/whole-node/original-card-body/contracts/intakes;4 corruption controls')
```

## Recovery producer check

This disposable fixture checks the retained replay producer itself with a mocked
Git preimage and child, including an injected child failure. It independently
checks backup/recovery persistence before the destructive source write and exact
restoration afterward; it executes no Julia workload.

```python JULIA_METADATA_RECOVERY_CHECK
from pathlib import Path
from unittest.mock import patch
from types import SimpleNamespace
import json, os, shutil
root=Path.cwd()
text=Path("docs/knowledge/julia-function-projection-metadata-gaps.md").read_text()
code=text.split("```python JULIA_METADATA_PREIMAGE_RED\n",1)[1].split("\nJULIA_METADATA_PREIMAGE_RED",1)[0]
scratch=Path(".linkedspec-data")/("julia-metadata-recovery-probe-"+str(os.getpid()))
scratch.mkdir()
write=Path.write_bytes
try:
    for fail in (False,True):
        case=scratch/("failure" if fail else "normal");case.mkdir()
        os.chdir(root/case)
        source=Path("julia/src/spec/UserFunctionDefinitionShell.jl")
        source.parent.mkdir(parents=True);source.write_bytes(b"candidate")
        Path(".linkedspec-data").mkdir()
        checked=[]
        def guarded_write(path,value):
            if path==source and value==b"preimage":
                backups=list(Path(".linkedspec-data").glob("julia-metadata-source-*.jl"))
                assert len(backups)==1 and backups[0].read_bytes()==b"candidate"
                state=json.loads(Path(".linkedspec-data/julia-metadata-replay-recovery.json").read_text())
                assert state["restoration_pending"] and Path(state["backup"]).read_bytes()==b"candidate"
                checked.append(True)
            return write(path,value)
        def child(*args,**kwargs):
            assert source.read_bytes()==b"preimage"
            if fail:raise RuntimeError("injected child failure")
            return SimpleNamespace(returncode=1)
        raised=False
        with patch("subprocess.check_output",return_value=b"preimage"),patch("subprocess.run",side_effect=child),patch.object(Path,"write_bytes",guarded_write):
            try:exec(compile(code,"retained-replay-recipe","exec"),{})
            except RuntimeError:raised=True
        assert raised==fail and checked==[True]
        assert source.read_bytes()==b"candidate"
        state=json.loads(Path(".linkedspec-data/julia-metadata-replay-recovery.json").read_text())
        assert not state["restoration_pending"] and Path(state["backup"]).read_bytes()==b"candidate"
        os.chdir(root)
    shutil.rmtree(scratch)
finally:
    os.chdir(root)
print("PASS persisted backup/recovery before source replacement and verified restoration: normal + injected failure")
```
