---
id: dart-startup-reading-coverage
title: Bounded Dart startup reading covers every baseline byte through 55 owned children
answers:
  - how are the Dart startup reading children scoped
  - how do I verify exact Dart startup reading coverage
  - which baseline and digests govern Dart source reading
  - how are oversized Dart source lines split for reading
  - does Dart reading decomposition count as source comprehension
date: 2026-09-09
status: exact scopes frozen under DART-STARTUP-READING.0; current physical-reading progress lives in the owning tree
tags: [dart, startup, reading, task-tree, coverage, continuity]
evidence: "Clean canonical admission a67a18bf precedes decomposition. The 115 baseline paths / 80296 physical lines / 2471305 bytes remain current-identical. Fifty-five owned children declare 169 ranges with 80297 fragments, including two UTF-8-safe byte windows for one oversized physical line. Every child is at most 1500 fragments and 65536 bytes. Parsing the actual task scopes independently reconstructs each byte exactly once and checks per-child and aggregate digests. Decomposition grants no source-reading or repair-completion credit."
reverify:
  - "Run the repository-managed DART_READING_COVERAGE block below."
  - "bash scripts/check_task_tree_metadata.sh"
  - "bash tools/project_data_run.sh perl scripts/check_readme_routing_pressure.pl --report"
---

# Exact owned Dart reading scopes

`docs/tasks/DART-STARTUP-READING.md` owns `.1.1-.1.55` in numeric order.
The source baseline is `baeb984e36a94a15951cd23d4c52def5064cdaca`; decomposition
activates from the clean canonical admission `a67a18bf8222bbc0bc63748f598d3a12a8191850`.
Startup `.3.4` remains pending until the separate Dart reading closeout `.3`.

Every `Scope` uses one-based inclusive LF-line coordinates or absolute file-byte
coordinates. The two byte windows cover one oversized physical line, so the
80,297 per-window fragments exceed the 80,296 physical source lines by one.
Both byte windows decode as complete UTF-8; no source byte is lost or repeated.
No baseline entry is empty; the recipe explicitly handles an empty entry.

Inventory SHA-256 is `34ab5a05c63525c7c7537332e71ce8104c83b5efe2a7413714923a8745d35425`.
Ordered range SHA-256 is `68844356bf68df29531e689ff80fd06be16059621c678c4c8dbaa0b9adcb398f`.
Each child retains its own fragment/byte counts and ordered range digest.
The separately demonstrated 56-group control remains a conservative planning
allowance; the actual owned plan has 55 children.

Reading each child still requires physical source reading, comprehension,
current-delta review, Knowledge reconciliation, confirmed repair ownership,
focused proof and a clean commit. The decomposition audit establishes coverage
of the declared plan only. It does not establish source comprehension, feature
completeness or defect remediation.

The audit reuses the canonical inventory recipe in
`docs/knowledge/startup-task-chronology-compaction.md`, then independently parses
the actual task declarations, reconstructs their coordinates and checks disjoint
coverage through every EOF. Current Dart edits intentionally make the historical
identity assertion fail; record and reconcile a delta before granting new credit.
Capacity controls remain owned by `docs/knowledge/dart-reading-capacity-controls.md`.

```bash
bash tools/project_data_run.sh python3 - <<'DART_READING_COVERAGE'
from pathlib import Path
import contextlib,hashlib,io,json,re
card=Path('docs/knowledge/startup-task-chronology-compaction.md').read_text()
start="bash tools/project_data_run.sh python3 - <<'DART_CAPACITY_AUDIT'\n"
recipe=card.split(start,1)[1].split('\nDART_CAPACITY_AUDIT',1)[0]
ns={}
with contextlib.redirect_stdout(io.StringIO()):
    exec(compile(recipe,'DART_CAPACITY_AUDIT','exec'),ns)
source=ns['source']; q=chr(96)
text=Path('docs/tasks/DART-STARTUP-READING.md').read_text()
nodes=re.findall(r'^- ID: '+q+r'DART-STARTUP-READING\.1\.(\d+)'+q+r'\n(.*?)(?=^- ID: |^## |\Z)',text,re.M|re.S)
assert [int(i) for i,_ in nodes]==list(range(1,56))
covered={p:0 for p in source}; ordered=[]; totals=[]; read_count=0
for number,node in nodes:
    scope=re.search(r'^  Scope: (.+)$',node,re.M).group(1)
    expected=re.search(r'^  Baseline evidence: (\d+) fragments / (\d+) bytes; ordered range SHA-256 '+q+r'([0-9a-f]{64})'+q+r'\.$',node,re.M)
    assert expected is not None
    records=[]; fragments=0; size=0
    for field in scope.split('; '):
        match=re.fullmatch(q+r'([^'+q+r']+)'+q+r' (lines|bytes|empty) (\d+)-(\d+)',field)
        assert match is not None,field
        path,kind,start,end=match.groups(); start,end=int(start),int(end)
        assert path in source
        raw=source[path]
        if kind=='lines':
            lines=raw.splitlines(keepends=True)
            assert 1<=start<=end<=len(lines)
            begin=sum(map(len,lines[:start-1])); part=b''.join(lines[start-1:end])
        elif kind=='bytes':
            assert 1<=start<=end<=len(raw)
            begin=start-1; part=raw[begin:end]
        else:
            assert start==end==0 and raw==b''
            begin=0; part=b''
        part.decode('utf-8')
        assert begin==covered[path],(number,path,begin,covered[path])
        covered[path]+=len(part)
        fragments+=ns['line_count'](part); size+=len(part)
        records.append([path,kind,start,end,len(part),hashlib.sha256(part).hexdigest()])
    actual=(fragments,size,ns['digest'](records))
    assert actual==(int(expected[1]),int(expected[2]),expected[3]),number
    assert fragments<=1500 and size<=65536
    read_count+=bool(re.search(r'^  Status: '+q+r'done'+q,node,re.M))
    totals.append([int(number),fragments,size,len(records),actual[2]])
    ordered.extend(records)
assert all(covered[p]==len(source[p]) for p in source)
assert len(ordered)==169 and sum(r[1]=='bytes' for r in ordered)==2
assert sum(t[1] for t in totals)==80297 and sum(t[2] for t in totals)==2471305
assert ns['digest'](ordered)=='68844356bf68df29531e689ff80fd06be16059621c678c4c8dbaa0b9adcb398f'
assert ns['report']['inventory']['inventory_sha256']=='34ab5a05c63525c7c7537332e71ce8104c83b5efe2a7413714923a8745d35425'
print(json.dumps({'baseline':ns['BASE'],'paths':len(source),'physical_lines':80296,
    'bytes':2471305,'children':len(nodes),'ranges':len(ordered),'fragments':80297,
    'byte_ranges':2,'empty_paths':sum(not b for b in source.values()),
    'reading_children_done':read_count,'child_summary_sha256':ns['digest'](totals),
    'range_sha256':ns['digest'](ordered)},indent=2))
print('PASS independently reconstructed declared Dart scopes, exact current baseline identity and every child bound/digest')
DART_READING_COVERAGE
```

## September 11 physical reading plan completed

DART-STARTUP-READING.1.55 finishes all55 scoped children and all115 baseline files.
All80297 fragments /2471305 bytes are physically read, with per-child comprehension
and focused proof recorded in the tree. The independent declared-range recipe
still reproduces every byte once, all bounds/digests and exact baseline identity.
Formal .3 remains pending: it must verify every child commit and satisfy canonical
milestone proof before the reading parent and startup .3.4 close. Pending repairs
keep their exact owners; source comprehension does not establish zero defects.

## Verbatim closed1.54 reading fields — shared diagnostic adoption

  Comprehension: Unicode route tail rejects whole malformed declarations/targets and exact programmatic/JSON roles. Uniform binding rejects retired exact selectors even in dead/unused code and caller-constructed generated payloads, retains constructors, detached mutation results, rule-call precedence, pure/mutable split, kind diagnostics, recursive local bindings and empty rule accumulators on native/generated-plan routes. Function parser tests execute the owning spec, normalize wrappers and compose staged bodies; shell tests retain source lines and job identity, reject drift and do not raw-scan absent definition nodes. Variadic tests preserve exact fixed-v1/variadic-v2 records, fresh rest arrays, once-only left-to-right arguments, distinct arity failures and keyword rejection. Their emitted proof decodes/recompiles payload JSON rather than executing a separate module. Write prefix defines neutral literal/effect/diagnostic adapters, constructs an empty-segment malformed carrier and checks five typed AST cases through292; remaining syntax/runtime assertions belong to .1.55.

  Verification: Physically read Unicode routes71-259 EOF, binding1-165/166-330/331-487 EOF, function parser1-93 EOF, shell1-210 EOF, variadic1-229 EOF and write1-146/147-292 in untruncated output. Exact1500 fragments/44403 bytes and digest pass; all115 baseline paths remain identical. All43 tests in six selected files pass, including the complete existing emitted write-vivification consumer; no unread write suffix credit. Neutral Unicode806/9/8/2, binding11/7/6/8, callable3/9/7 and write5/7/11/16/3/3/8 with105 mutations pass. Coverage/preservation, Knowledge/book/memory/histories, diff hygiene and all doctrines govern the focused commit. No new runtime defect, repair or other-backend execution claim.

Only these two closed narrative fields move for required task capacity. Original
contracts, approvals, scope, digests, other fields and all limits remain exact.

```python
# SHARED_DIAGNOSTIC_ADOPTION_HEADROOM
from pathlib import Path
import re,subprocess
base='b3dca2ae6eccc4eadb0fa4d7c155b50dcf3bc3a2'
tree='docs/tasks/DART-STARTUP-READING.md'
home='docs/knowledge/dart-startup-reading-coverage.md'
git=lambda name:subprocess.check_output(['git','show',base+':'+name]).decode()
def node(text,identity):
    start=text.index('- ID: `'+identity+'`')
    return text[start:text.index('\n- ID:',start+1)]
closed=node(git(tree),'DART-STARTUP-READING.1.54')
fields=[line for line in closed.splitlines() if line.startswith(('  Comprehension:','  Verification:'))]
assert len(fields)==2
expected=closed
for field in fields:
    expected=expected.replace(field,field.split(':',1)[0]+
        ': Exact historical field: docs/knowledge/dart-startup-reading-coverage.md.',1)
def verify(tree_text,home_text):
    assert node(tree_text,'DART-STARTUP-READING.1.54')==expected
    assert home_text.startswith(git(home))
    assert all(home_text.splitlines().count(field)==1 for field in fields)
current,card=Path(tree).read_text(),Path(home).read_text()
verify(current,card)
corruptions=[(current,card.replace(field,field+'!',1)) for field in fields]
corruptions.append((current.replace('  Activation: `0b06ccdc','  Activation: `0b06ccdd',1),card))
for bad_tree,bad_card in corruptions:
    try:verify(bad_tree,bad_card)
    except AssertionError:pass
    else:raise AssertionError('changed closed reading record accepted')
for name in [tree,'docs/tasks/JULIA-STARTUP-READING.md','docs/tasks/LUA-STARTUP-READING.md']:
    contracts=lambda text:[line for line in text.splitlines() if re.match(r'  (?:Goal|Acceptance):',line)]
    assert contracts(Path(name).read_text())==contracts(git(name))
print('PASS exact two closed1.54 fields/whole node,3 corruptions and all original contracts')
```
