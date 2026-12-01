---
id: lua-startup-reading-coverage
title: Lua startup reading owns every baseline byte in 51 bounded children
answers:
  - how is Lua startup reading decomposed
  - how do I verify exact Lua reading coverage
  - which baseline and digests govern Lua source reading
  - how are oversized Lua source lines split for reading
  - which owner handles Lua reading evidence capacity
  - how much evidence did the comparable Julia reading run add
date: 2026-09-12
status: exact plan frozen; physical reading pending; capacity disposition next
tags: [lua, startup, reading, coverage, capacity, continuity]
evidence: "Startup .3.6.0 owns 99 baseline-identical files / 71268 physical lines / 2732450 bytes in 51 children and 149 ranges. Two byte windows split one generated MCP line, producing 71269 fragments without overlap. Lua .4.1 owns activity-sized capacity disposition before source reading."
reverify:
  - "Run LUA_READING_COVERAGE and LUA_COMPARABLE_READING_GROWTH below through the repository-managed wrappers."
  - "bash tools/project_data_run.sh perl scripts/check_readme_routing_pressure.pl --report"
---

# Exact Lua reading ownership

Startup `SESSION-STARTUP-READING.3.6.0` activates from clean Julia reading closeout
`9824c097148235268964acbdf47984d9933753a8`. The execution tree is
`docs/tasks/LUA-STARTUP-READING.md`: 51 pending reading children under .1,
repair intake .2, independent closeout .3 and coherent capacity assessment .4.1.
Startup .3.6 remains the prerequisite owner. ADR0117 closes only Julia reading.

All 99 baseline entries, modes, blobs and current bytes match
`baeb984e36a94a15951cd23d4c52def5064cdaca`. There are 71,268 LF physical lines and
2,732,450 bytes. Generated tables, native adapters, both-ABI consumers and the
9,517-line test runner all remain in scope. Enumeration grants no comprehension.

Ordered greedy packing bounds each child to 1,500 fragments / 65,536 bytes.
The 82,904-byte generated line in `lua/src/linkedspec/mcp_contract.lua` is
isolated into absolute byte ranges 261–65,796 and 65,797–83,164. Both decode as
UTF-8; their concatenation reproduces the original line exactly. The preceding
and following physical lines retain line coordinates. Splitting adds one
fragment: 71,269 per-window fragments still cover exactly 71,268 physical lines.
No file is empty. Actual viewing must use smaller untruncated windows and retain
continuation context across the generated line; hashes do not replace reading.

Inventory SHA-256: `6906b93bb89cf5c03764ad0cd0d934f107f0e6d6c9a85f9529d22fcccbbde304`.
Range SHA-256: `81c58b8319def28af518fb134a3787513fe746f0f0f73bcacb0e20b9ede1c9d6`.
Child-summary SHA-256: `f56ecac262800bd3cc1e6bba0cc25bfe22f095c3dfee41f1c6595d4200145290`.

# Capacity finding and next owner

The new bounded tree is 638 lines / 43,517 bytes. It fits the task collection's
unchanged 88,000-line ceiling, while retaining startup member space. Capacity is
measured on the entire resulting candidate before commit, including this card.
No root README, registry, verifier, source, historical decision or archive changes.

At activation, Knowledge uses 73,733 / 79,000 lines. The exact 52 Julia reading
commits add 6,615 Knowledge lines / 402,364 bytes / 27 files, excluding separate
capacity and audit commits. This comparable workload exceeds the available
5,267 lines even before adding Lua decomposition and support work. It is a
forecast of future pressure, not a claim that the current candidate is over cap.
Lua .4.1 therefore prepares a complete activity-sized disposition before reading
activation, following ADR0115's proportionate planning principle.

| Surface | Comparable 52-child growth: lines | Bytes | New files |
| --- | ---: | ---: | ---: |
| Knowledge cards | 6615 | 402364 | 27 |
| Task evidence | 1458 | 272319 | 0 |
| Derived map | 378 | 68286 | 0 |
| New change-history records | 364 | 21462 | 0 |
| New engineering-note records | 365 | 20301 | 0 |

History rows measure each newly prepended complete record. Net hot-root diffs
would incorrectly subtract rollover history, so they are not a growth forecast.
The replay below derives these values from committed bytes, not saved scratch.
Per-child maxima and exact commit identities are also reproduced for .4.1.
Reference-record SHA-256: `5443fea728d96f58f3d647128e53d80ca3711c527b9389dfaced81f77a79ba1d`.

The complete future plan must consider cards, task evidence, decisions, map and
history membership/rollover limits together. Existing Julia allowances are finite
and grant no Lua capacity or canonical exception. Preserve unique readable
information; splitting members cannot lower aggregate volume. No Lua runtime gate,
new source-reading credit, repair completion or dependency build is claimed here.

# Independent reconstruction of declared scopes

This reader parses the actual task declarations independently of the packing
algorithm. Later legitimate source changes require an explicit delta audit.

```bash
bash tools/project_data_run.sh python3 - <<'LUA_READING_COVERAGE'
from pathlib import Path
import subprocess,re,hashlib,json
BASE='baeb984e36a94a15951cd23d4c52def5064cdaca'
q=chr(96)
def git(*args):return subprocess.check_output(['git',*args])
def digest(value):return hashlib.sha256(json.dumps(value,ensure_ascii=False,separators=(',',':')).encode()).hexdigest()
def entries(ref):
 result={}
 for row in git('ls-tree','-rz',ref,'--','lua').split(b'\0'):
  if not row:continue
  meta,path=row.split(b'\t',1);result[path.decode()]=tuple(meta.decode().split())
 return result
baseline=entries(BASE);assert len(baseline)==99 and entries('HEAD')==baseline
paths=sorted(baseline);source={}
request=b''.join((baseline[p][2]+'\n').encode() for p in paths)
batch=subprocess.check_output(['git','cat-file','--batch'],input=request);offset=0
for p in paths:
 end=batch.index(b'\n',offset);oid,kind,size=batch[offset:end].split();size=int(size)
 assert kind==b'blob' and oid.decode()==baseline[p][2]
 raw=batch[end+1:end+1+size];offset=end+1+size+1
 assert batch[offset-1:offset]==b'\n' and raw==Path(p).read_bytes(),p
 raw.decode('utf-8');source[p]=raw
assert offset==len(batch)
assert not git('diff','--name-only',BASE,'--','lua')
assert not git('ls-files','--others','--exclude-standard','--','lua').strip()
def count(raw):return raw.count(b'\n')+int(bool(raw) and not raw.endswith(b'\n'))
assert sum(map(len,source.values()))==2732450
assert sum(count(v) for v in source.values())==71268
inventory=[(p,*baseline[p],len(source[p]),hashlib.sha256(source[p]).hexdigest()) for p in paths]
assert digest(inventory)=='6906b93bb89cf5c03764ad0cd0d934f107f0e6d6c9a85f9529d22fcccbbde304'
tree=Path('docs/tasks/LUA-STARTUP-READING.md').read_text()
nodes=re.findall(r'^- ID: '+q+r'LUA-STARTUP-READING\.1\.(\d+)'+q+r'\n(.*?)(?=^- ID: |^## |\Z)',tree,re.M|re.S)
assert [int(n) for n,_ in nodes]==list(range(1,52))
covered={p:0 for p in paths};ranges=[];totals=[];done=0
for number,node in nodes:
 scope=re.search(r'^  Scope: (.+)$',node,re.M)[1]
 expected=re.search(r'^  Baseline evidence: (\d+) fragments / (\d+) bytes; ordered range SHA-256 '+q+'([0-9a-f]{64})'+q+r'\.$',node,re.M)
 assert expected is not None
 rows=[];fragments=size=0
 for field in scope.split('; '):
  m=re.fullmatch(q+'([^'+q+']+)'+q+r' (lines|bytes|empty) (\d+)-(\d+)',field);assert m,field
  p,kind,a,b=m.groups();a,b=int(a),int(b);raw=source[p]
  if kind=='lines':
   lines=raw.splitlines(keepends=True);assert len(lines)==count(raw)
   assert 1<=a<=b<=len(lines);begin=sum(map(len,lines[:a-1]));part=b''.join(lines[a-1:b])
  elif kind=='bytes':
   assert 1<=a<=b<=len(raw);begin=a-1;part=raw[begin:b]
  else:
   assert a==b==0 and not raw;begin=0;part=b''
  part.decode('utf-8');assert begin==covered[p],(number,p,begin,covered[p])
  covered[p]+=len(part);fragments+=count(part);size+=len(part)
  rows.append([p,kind,a,b,len(part),hashlib.sha256(part).hexdigest()])
 assert (fragments,size,digest(rows))==(int(expected[1]),int(expected[2]),expected[3]),number
 assert fragments<=1500 and size<=65536
 ranges.extend(rows);totals.append([int(number),fragments,size,len(rows),digest(rows)])
 done+=bool(re.search(r'^  Status: '+q+'done'+q+r'$',node,re.M))
assert all(covered[p]==len(source[p]) for p in paths)
assert len(ranges)==149 and sum(row[1]=='bytes' for row in ranges)==2
assert sum(t[1] for t in totals)==71269 and sum(t[2] for t in totals)==2732450
assert digest(ranges)=='81c58b8319def28af518fb134a3787513fe746f0f0f73bcacb0e20b9ede1c9d6'
assert digest(totals)=='f56ecac262800bd3cc1e6bba0cc25bfe22f095c3dfee41f1c6595d4200145290'
print(json.dumps({'baseline':BASE,'paths':99,'physical_lines':71268,'bytes':2732450,'groups':51,'ranges':149,'fragments':71269,'done':done,'inventory_sha256':digest(inventory),'range_sha256':digest(ranges),'child_summary_sha256':digest(totals)},indent=2))
print('PASS exact current Lua baseline identity, independent owned-range reconstruction and every child bound/digest; reading credit stays in child records.')
LUA_READING_COVERAGE
```

# Comparable committed reading growth

```bash
bash tools/project_data_run.sh python3 - <<'LUA_COMPARABLE_READING_GROWTH'
from pathlib import Path
import subprocess,json,re,hashlib
CHECKPOINT='2c70957a26a4ae6066bc8d80f2aa7a6791a3f953'
def git(*args):return subprocess.check_output(['git',*args])
def digest(value):return hashlib.sha256(json.dumps(value,ensure_ascii=False,separators=(',',':')).encode()).hexdigest()
commits={}
for line in git('log',CHECKPOINT,'--format=%H%x09%s','--fixed-strings','--grep=JULIA-STARTUP-READING.1.').decode().splitlines():
 m=re.fullmatch(r'([0-9a-f]+)\tJULIA-STARTUP-READING\.1\.(\d+) - .+',line)
 if m:
  number=int(m[2]);assert number not in commits;commits[number]=m[1]
assert sorted(commits)==list(range(1,53))
records=[]
for number,commit in sorted(commits.items()):
 growth={k:{'lines':0,'bytes':0,'new_files':0} for k in ['knowledge','tasks','map','changes','notes']}
 for line in git('diff','--numstat',commit+'^',commit).decode().splitlines():
  added,removed,path=line.split('\t')
  category='knowledge' if path.startswith('docs/knowledge/') else 'tasks' if path.startswith('docs/tasks/') else {'KNOWLEDGE_MAP.md':'map'}.get(path)
  if category is None:continue
  before=subprocess.run(['git','cat-file','blob',commit+'^:'+path],capture_output=True)
  after=git('cat-file','blob',commit+':'+path)
  growth[category]['lines']+=int(added)-int(removed)
  growth[category]['bytes']+=len(after)-len(before.stdout)
  growth[category]['new_files']+=int(before.returncode!=0)
 for key,path in [('changes','CHANGES.md'),('notes','DEVELOPMENT_NOTES.md')]:
  raw=git('show',commit+':'+path);heads=list(re.finditer(rb'^## ',raw,re.M))
  record=raw[heads[0].start():heads[1].start()]
  assert b'2026-09-11' in record.splitlines()[0]
  growth[key]={'lines':record.count(b'\n'),'bytes':len(record),'new_files':0}
 records.append({'number':number,'commit':commit,'growth':growth})
assert digest(records)=='5443fea728d96f58f3d647128e53d80ca3711c527b9389dfaced81f77a79ba1d'
for name in records[0]['growth']:
 total={k:sum(r['growth'][name][k] for r in records) for k in ['lines','bytes','new_files']}
 maximum={k:max(r['growth'][name][k] for r in records) for k in ['lines','bytes','new_files']}
 print(name,json.dumps({'total':total,'maximum_per_child':maximum},sort_keys=True))
print('PASS exact 52-commit comparable growth; first new history records exclude rollover subtraction; SHA',digest(records))
LUA_COMPARABLE_READING_GROWTH
```

## Verbatim closed3.2 candidate verification — November24

  Candidate verification: Both exact committed audit recipes pass again. Preservation verifies 1428 prior files and 2586/2590 prior task nodes, exactly four intended reading closures and no new task nodes; all 145 pending Lua repair nodes, 92 Known headings, historical audit/proposal/recipes and chronology bytes remain exact. Knowledge generation is 1138 facts/9086 keys; memory is 60 lines; histories are 368/298 lines with no rollover. Book build and exact rendered reading/failed-result/authorization text pass; normal doctrine hooks govern landing.

The diagnostic native repair routes only this narrative field for required capacity.
All other closed3.2 fields, approvals, Goal/Acceptance contracts and limits stay exact.
This replay reads its working files at the repair revision
`b3dca2ae6eccc4eadb0fa4d7c155b50dcf3bc3a2`.

```python
# LUA_DIAGNOSTIC_REPAIR_HEADROOM
from pathlib import Path
import subprocess,re
base='76284d789b1eaa28d1322e041363b0825036ac21'
tree='docs/tasks/LUA-STARTUP-READING.md'
home='docs/knowledge/lua-startup-reading-coverage.md'
git=lambda name:subprocess.check_output(['git','show',base+':'+name]).decode()
def node(text,identity):
    a=text.index('- ID: `'+identity+'`')
    return text[a:text.index('\n- ID:',a+1)]
closed=node(git(tree),'LUA-STARTUP-READING.3.2')
field=next(line for line in closed.splitlines() if line.startswith('  Candidate verification:'))
pointer='  Candidate verification: Exact historical field: docs/knowledge/lua-startup-reading-coverage.md.'
def verify(tree_text,home_text):
    assert node(tree_text,'LUA-STARTUP-READING.3.2')==closed.replace(field,pointer,1)
    assert home_text.startswith(git(home))
    assert home_text.splitlines().count(field)==1
current,card=Path(tree).read_text(),Path(home).read_text()
verify(current,card)
for bad_tree,bad_card in [(current,card.replace(field,field+'!',1)),
    (current.replace('  Dependencies: .3.1 committed;','  Dependencies: changed .3.1 committed;',1),card)]:
    try:verify(bad_tree,bad_card)
    except AssertionError:pass
    else:raise AssertionError('changed closed Lua history accepted')
for name in [tree,'docs/tasks/JULIA-STARTUP-READING.md','docs/tasks/DART-STARTUP-READING.md']:
    fields=lambda text:[line for line in text.splitlines() if re.match(r'  (?:Goal|Acceptance):',line)]
    assert fields(Path(name).read_text())==fields(git(name))
print('PASS closed Lua3.2 field/whole-node preservation,2 corruptions and all original contracts')
```

# Exact closed .3.2 verification field

```text
  Verification: Lua reading closes under the director-authorized ADR0119 disposition. Both exact .3.1 recipes pass again: 51 unique reading commits/activations, 149 ranges, 99 baseline-identical files, 71,269 fragments /2,732,450 bytes and 51 unchanged comprehension cards. All 35 repair roots/145 pending nodes remain exact. Known PUC5.5 native120/121 and generated79/80 failures, four native-error exclusions, absent full Lua/PUC5.4 proof and startup .28.7 remain explicit. Close only Lua .1/.3/.3.2 and startup .3.6; no canonical CI/receipt or dependency build. The requirement is reuse of compatible unchanged RGX/PGEN products, not a restriction on reading. Next startup .3.7 inventories and bounds remaining supporting ranges; all repairs, later verification, formal book/policy and parked features remain.
```

## Verbatim September verification log rows .1.48 through .1.51

```text
- `2026-09-13` .1.51: Lua .1.51 reads the final two exact ranges in five complete windows: 729 fragments /28,118 bytes. Physical Lua source reading reaches 51/51 groups, all 99 baseline-identical files, 71,269 fragments /2,732,450 bytes. Full write 438 and dormant progressive authority 273 pass per installed host, 1,422 ordinary assertions total; write and progressive/public neutral checkers pass. All nineteen wrong expected_binding records individually survive the complete write consumer per host (38 full-suite mutations), extending existing .2.35 coverage evidence without establishing incorrect runtime state. Authority non-discovery is intentional; its healthy nested-budget and disconnected parent-state fixtures do not close earlier integration defects. Existing .2.1 owns dated progressive guidance qualifications. All 35 repair roots, known PUC5.5 failures and native-error exclusions remain open. Next .3 independently audits coverage, comprehension, commits/activations and closeout prerequisites; the reading parent and startup .3.6 remain open pending their canonical proof or a newly explicit scoped exception. Named arguments, supporting-code reading and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.50: Lua .1.50 reads four exact ranges in eleven complete windows: 1,500 fragments /61,835 bytes; cumulative 50/51, 70,540 fragments /2,704,332 bytes. All 99 Lua sources remain baseline-identical; 97 files are fully read. Full Unicode identity 359/negative isolation 1542/routes 179 and exact write prefix 408 pass per installed host, 4,976 assertions total; Unicode and write neutral checkers pass. Nineteen individually changed expected_binding fixture records still pass that unchanged prefix on each host (38 surviving mutations), locating a post-failure state-oracle gap in the sixteen structural and three expression-failure loops. New .2.35/.1/.2 own assertion and mutation repairs; no runtime-state defect is inferred. Existing .2.1 gains precise write-admission and coverage qualifications. All 35 repair roots, earlier failures and native-error exclusions remain open. Next .1.51 completes write tests and reads the dormant progressive consumer; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.49: Lua .1.49 reads five exact ranges in eleven complete windows: 1,500 fragments /57,785 bytes; cumulative 49/51, 69,040 fragments /2,642,497 bytes. All 99 Lua sources remain baseline-identical; 94 files are fully read. Full staged 890/lifecycle 109/typed-source 240/classifier 1706 and exact identity prefix 341 pass per installed host, 6,572 assertions total. Staged production runs use fresh state in the current host; the identity prefix independently executes a fresh emitted process and both primary source forms, ending before later selector diagnostics. Lifecycle/typed/Unicode neutral checkers pass; current typed rollout is 14/0/231. Existing .2.1 gains a dated typed-admission guidance qualification; no new repair node. All 34 repair roots, known runtime failures and native-error exclusions remain open. Next .1.50 completes identity and reads Unicode negative/routes plus write-vivification ranges; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.48: Lua .1.48 reads staged-enrichment 241-1740 in eight complete windows: 1,500 fragments /62,275 bytes; cumulative 48/51, 67,540 fragments /2,584,712 bytes. All 99 Lua sources remain baseline-identical; 90 files remain fully read. The unchanged test prefix 1-1728, with its existing IIFE closed at that complete statement boundary, passes 704 assertions per host, 1408 total. This covers declaration/provenance, frozen current-depth policies and recursion through cumulative node limits; later rebasing and fresh production-carrier checks remain unexecuted. Neutral staged proof retains 9/9/123 plus public 6/17/10/129. No new defect or repair node; all 34 repair roots, known runtime failures and native-error exclusions remain open. Next .1.49 completes staged reading and reads lifecycle, typed-source and Unicode-label test ranges; named arguments and startup/ADR0118 prerequisites remain unchanged.
```

## Verbatim September verification log rows .1.47, .1.46

```text
- `2026-09-13` .1.47: Lua .1.47 reads four exact ranges in ten complete windows: 1,500 fragments /58,749 bytes; cumulative 47/51, 66,040 fragments /2,522,437 bytes. All 99 Lua sources remain baseline-identical; 90 files are fully read. Remaining-static 122/admission 408/source-alias 638 pass per installed host, 2,336 assertions total, with two staged helper loads and no later staged behavior credit. Neutral semantic proof is 6/20/128 with rollout 9/9 and admission 6/6; typed-source proof is 14/0/231. Existing .2.1 gains exact admission-stage and alias-count/typed-source qualifications; no repair node is added. All thirty-four repair roots, known PUC5.5 nil failures, fixture .2.34 and prior exclusions remain open. Next .1.48 reads staged-enrichment 241-1740; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.46: Lua .1.46 reads five exact ranges in eleven complete windows: 1,500 fragments /62,032 bytes; cumulative 46/51, 64,540 fragments /2,463,688 bytes. All 99 Lua sources remain baseline-identical; 87 files are fully read. Projection 269/source 382/graph 64 pass per host; native observation passes 121/121 on LuaJIT and remains PUC5.5 FAIL 120/121 exit1 for known nil identity. Full-suite proof totals 1,671/1,672. Complete static helper prefixes load without behavior assertions. Forty-eight exact observations confirm six table-valued missing-field fixtures and correct actual-absence rejection; new .2.34/.1/.2 owns the test repair. Existing .2.1/.2.2 gain qualifications; all thirty-four repair roots remain open. The required notes rollover preserves exact history. Next .1.47 reads remaining-static, admission, source-alias and staged-test ranges; named arguments and startup/ADR0118 prerequisites remain unchanged.
```

## Verbatim September verification log rows .1.45, .1.44

```text
- `2026-09-13` .1.45: Lua .1.45 reads three exact ranges in nine complete windows: 1,500 fragments /59,366 bytes; cumulative 45/51, 63,040 fragments /2,401,656 bytes. All 99 Lua sources remain baseline-identical; 83 files are fully read. Query 571 and native-prefix 41 assertions pass per installed host; generated observation passes 80/80 on LuaJIT and remains FAIL 79/80, exit1, on PUC5.5 for the known nil-error identity difference. Total proof is 1,383/1,384, with the failure retained under .2.2. Existing .2.1 gains exact observation-stage/identity qualifications; no new repair node. All thirty-three repair roots and earlier exclusions/failures remain open. Next .1.46 reads the native-observation suffix and four semantic-test ranges, including the required notes rollover; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.44: Lua .1.44 reads five exact ranges in eight complete windows: 1,500 fragments /58,471 bytes; cumulative 44/51, 61,540 fragments /2,342,290 bytes. All 99 Lua sources remain baseline-identical; 81 files are fully read, including the package runner. Each installed host passes seven package groups with the embedded 392 gap consumer, semantic core 136/staged 97/foundation 122 assertions, and 12 independent SHA-prefix vectors. These are 1,518 counted assertions/vectors plus 14 package groups with overlap explicit; no full-query claim. Existing .2.1 gains precise semantic-stage/count and prior-defect qualifications; no new repair node. All thirty-three repair roots, native-error exclusions and earlier failures remain open. Next .1.45 reads the query-kernel suffix, generated-observation test and native-observation prefix; named arguments and startup/ADR0118 prerequisites remain unchanged.
```

## Verbatim September verification log rows .1.43, .1.42

```text
- `2026-09-13` .1.43: Lua .1.43 reads package lines 7853-9352 in eight complete windows: 1,500 fragments /52,604 bytes; cumulative 43/51, 60,040 fragments /2,283,819 bytes. All 99 Lua sources remain baseline-identical; 77 files are fully read. Both installed hosts pass 28 complete selected package groups each, 56 total: inline/statement/while controls, scalar numeric and logical contracts, selector rejection, uniform bindings, child push and copied collections. Existing .2.1 gains precise direct-write/numeric and historical control-stage qualifications; no new repair node. All thirty-three repair roots, native-error exclusions and earlier failures remain open. Next .1.44 completes the package runner and reads the four owned semantic-test ranges; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.42: Lua .1.42 reads package lines 6353-7852 in eight complete windows: 1,500 fragments /61,135 bytes; cumulative 42/51, 58,540 fragments /2,231,215 bytes. All 99 Lua sources remain baseline-identical; 77 files are fully read. Both installed hosts pass 17 safe complete selected package groups each, 34 total: boundary/named captures, marker timing, scalar text, child reuse, punctuation aliases and copied scoped/tree callbacks. Three malformed-native-regex groups 6820-6977 stay unexecuted under .2.3; no failure is induced. Existing .2.1 gains exact stage and receiver-kind qualifications; no new repair node. All thirty-three repair roots and earlier failures remain open. Next .1.43 reads package lines 7853-9352; named arguments and startup/ADR0118 prerequisites remain unchanged.
```

## Verbatim September verification log rows .1.41, .1.40

```text
- `2026-09-13` .1.41: Lua .1.41 reads package lines 4853-6352 in eight complete windows: 1,500 fragments /64,241 bytes; cumulative 41/51, 57,040 fragments /2,170,080 bytes. All 99 Lua sources remain baseline-identical; 77 files are fully read. Both installed hosts pass 25 safe complete selected package groups each, 50 total: fresh all-family and accepted-eight generated children, compiled/matching/runtime diagnostics, cursor views and anonymous captures. The entire native malformed-regex group 5193-5215 stays unexecuted under existing .2.3; no failure is induced. Existing .2.1 gains exact matching/status/trace qualifications; no new repair node. All thirty-three repair roots and earlier failures remain open. Next .1.42 reads package lines 6353-7852; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.40: Lua .1.40 reads package lines 3353-4852 in eight complete windows: 1,500 fragments /62,438 bytes; cumulative 40/51, 55,540 fragments /2,105,839 bytes. All 99 Lua sources remain baseline-identical; 77 files are fully read. Both installed hosts pass 22 complete selected package groups each, 44 total: staged dispatch, function execution, compiled descriptors and generated modules. Ten generated families match native values in process; fresh valid and malformed-payload children verify exact output, typed failures and cleanup. Existing .2.1 gains precise runtime/generated stage-pointer qualifications; no new repair node. All thirty-three repair roots and earlier failures remain open. Next .1.41 reads package lines 4853-6352; named arguments and startup/ADR0118 prerequisites remain unchanged.
```

## Verbatim September verification log rows .1.39, .1.38

```text
- `2026-09-13` .1.39: Lua .1.39 reads package lines 1956-3352 in eight complete windows: 1,397 fragments /65,503 bytes; cumulative 39/51, 54,040 fragments /2,043,401 bytes. All 99 Lua sources remain baseline-identical; 77 files are fully read. Both installed hosts pass 34 complete selected package groups each, 68 total: source validation, fixed/variadic/final-codeblock records, ActionIR and registry behavior. All 102 rule-only corpus sources validate; exact 250 names and seven named-mark helpers pass. Existing .2.1 gains precise validation/count and nested-copy qualifications; no new repair node. All thirty-three repair roots and earlier failures remain open. Next .1.40 reads package lines 3353-4852; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.38: Lua .1.38 reads package lines 464-1955 in eight complete windows: 1,492 fragments /65,483 bytes; cumulative 38/51, 52,643 fragments /1,977,898 bytes. All 99 Lua sources remain baseline-identical; 77 files are fully read. Both installed hosts pass 36 complete selected package groups each, 72 total, including all 105 corpus cases through the library and developer runner. Native resolution, trace identity, strict IO, AST roundtrips and frontend parsing pass. Existing .2.1 gains exact stale CLI/status/core-endpoint guidance; no new repair node. All thirty-three repair roots and earlier failures remain open. Next .1.39 reads package lines 1956-3352; named arguments and startup/ADR0118 prerequisites remain unchanged.
```

## Verbatim September verification log rows .1.37, .1.36

```text
- `2026-09-13` .1.37: Lua .1.37 completes cursor-execution, generated-source, normalization and option-removal tests and reads package lines 1-463 in eleven complete windows: 1,500 fragments /59,736 bytes; cumulative 37/51, 51,151 fragments /1,912,415 bytes. All 99 Lua sources remain baseline-identical; 77 files are fully read. Both installed hosts pass 1,136 assertions: execution108, generated106, normalization258 and removal96 each, plus five complete package-prefix groups each. Fresh child processes verify generated-v2 execution and version-before-payload rejection; current generated ledger passes and prior cursor-neutral inputs remain exact. No new repair node or guidance extension; all thirty-three repair roots and earlier failures remain open. Next .1.38 reads package lines 464-1955; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.36: Lua .1.36 completes root-core, root-routes, cursor-admission and cursor-descriptor tests and reads cursor-execution lines 1-327 in ten complete windows: 1,500 fragments /55,300 bytes; cumulative 36/51, 49,651 fragments /1,852,679 bytes. All 99 Lua sources remain baseline-identical; 73 files are fully read. Both installed hosts pass 2,662 assertions: root99, routes106, cursor119, descriptor912 and execution-prefix95 each. Root routes execute current-host emitted modules; cursor admission checks emitted text, and descriptor equivalence accounts for logical source identity. Fresh cursor8/0/60/public30/28 passes; prior root-neutral inputs remain byte-identical. Existing .2.1 owns precise count, identity and stage guidance qualification; all thirty-three repair roots and earlier failures remain open. Next .1.37 completes cursor execution and reads generated/normalization/removal/package ranges; named arguments and startup/ADR0118 prerequisites remain unchanged.
```

## Verbatim September verification log rows .1.35, .1.34

```text
- `2026-09-13` .1.35: Lua .1.35 completes recursive-observation, repeated-action and root-selection admission tests and reads root-core lines 1-204 in eight complete windows: 1,500 fragments /55,021 bytes; cumulative 35/51, 48,151 fragments /1,797,379 bytes. All 99 Lua sources remain baseline-identical; 69 files are fully read. Both installed hosts pass 828 assertions: recursive43, repeated175, root-admission139 and root-core-prefix57 each. Loaded emitted modules execute in the current host; observation binds rejected/aborted records before propagating typed errors. Neutral typed14/0/231, repeated8/0/54 and root7/0/54 pass. Existing .2.1 owns precise public-closeout guidance qualification; all thirty-three repair roots and earlier failures remain open. Next .1.36 completes root core/routes and reads rule-local cursor ranges; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.34: Lua .1.34 completes stdio, progressive-span, storage and recognition tests and reads recursive-observation lines 1-142 in ten complete windows: 1,500 fragments /59,616 bytes; cumulative 34/51, 46,651 fragments /1,742,358 bytes. All 99 Lua sources remain baseline-identical; 66 files are fully read. Both installed hosts pass 1,352 assertions: stdio247, progressive178, recognition246 and recursive-lowering5 each. Full stdio executes pre-emission cancellation; storage passes 19 owners and three native modules per ABI with exact cleanup. Neutral progressive9/9/116/public6/12/10/60 and recognition138/250/58 pass. Existing .2.1 owns precise stage/count/module guidance qualification; all thirty-three repair roots and earlier failures remain open. Next .1.35 completes recursive observation and reads repeated-action and root-selection ranges; named arguments and startup/ADR0118 prerequisites remain unchanged.
```

## Verbatim September verification log rows .1.33, .1.32

```text
- `2026-09-13` .1.33: Lua .1.33 completes MCP binding, admission and dispatch tests and reads stdio lines 1-193 in nine complete windows: 1,500 fragments /63,081 bytes; cumulative 33/51, 45,151 fragments /1,682,742 bytes. All 99 Lua sources remain baseline-identical; 62 files are fully read. Both installed hosts pass 1,368 assertions: binding116, admission281, dispatch216 and stdio-prefix71 each. Generated binding remains byte-fresh at 83,166 bytes; neutral admission passes 5/5 implementations, 6/6 runtimes and 141 mutations with complete rollout. Admission marker checks are distinguished from private pre-emission execution owned by the later stdio range. Existing .2.1 gains precise bundle-size and rollout guidance qualification; all thirty-three repair roots and earlier failures remain open. Next .1.34 completes stdio and reads progressive dispatch, storage, recognition and recursive-observation ranges; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.32: Lua .1.32 completes gap-capture, logical-helper and map-leaves tests and reads the MCP-binding header in ten complete windows: 1,500 fragments /61,938 bytes; cumulative 32/51, 43,651 fragments /1,619,661 bytes. All 99 Lua sources remain baseline-identical; 59 files are fully read. Both installed hosts pass 2,562 assertions: gap392, logical359 and map530 each. Fresh gap proof includes independent emitted children and all nine admitted roles; logical/map emitted modules execute in their current host. Neutral logical8/0/26 and mutation167+592 pass; prior gap governance remains dated and input-identical. No new repair is found; all thirty-three roots and earlier failures remain open. Next .1.33 completes binding and reads MCP admission, dispatch and stdio ranges; named arguments and startup/ADR0118 prerequisites remain unchanged.
```

## Verbatim September verification log rows .1.31, .1.30, .1.29

```text
- `2026-09-13` .1.31: Lua .1.31 completes diagnostic and duplicate-slot tests and reads gap-capture lines 1-947 in eight complete windows: 1,500 fragments /54,442 bytes; cumulative 31/51, 42,151 fragments /1,557,723 bytes. All 99 Lua sources remain baseline-identical; 56 files are fully read. Both installed hosts pass 832 focused assertions: diagnostic119, duplicate-slot112 and gap-prefix185 each. Neutral duplicate-slot7/0/59 and gap9/0/63 with public8/15/10/34 pass. Gap metadata checks span two source regions, so the prefix does not rerun the earlier full392 proof. Existing .2.1 owns precise private-stage guidance qualification; all thirty-three repair roots and earlier failures remain open. Next .1.32 completes gap tests and reads logical, map-leaves and MCP-binding ranges; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.30: Lua .1.30 reads the registry suffix, complete body-fluent/callable tests and diagnostic prefix in eight complete windows: 1,500 fragments /60,799 bytes; cumulative 30/51, 40,651 fragments /1,503,281 bytes. All 99 Lua sources remain baseline-identical; 54 files are fully read. Both installed hosts pass 1,564 focused assertions and match 46 complete graph/default observations. New .2.33 owns nested runtime-array member loss; .2.8.27/.28 own active-name defaults, and existing function-option proof gains its ninth route. Prior neutral callable proof remains dated and input-identical. All thirty-three repair roots and earlier failures remain open. Next .1.31 reads remaining diagnostic and owned duplicate-slot/gap tests; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.29: Lua .1.29 reads the classifier suffix, full function parser/shell and registry prefix in eight complete windows: 1,500 fragments /50,431 bytes; cumulative 29/51, 39,151 fragments /1,442,482 bytes. All 99 Lua sources remain baseline-identical; 51 files are fully read. Eleven selected tests pass 169 assertions per installed host; 166 complete diagnostic observations match across hosts and both neutral callable checkers pass. New .2.31 owns payload versions and false line metadata; .2.32 owns caller mutation during codeblock projection. Existing .2.8 gains six default-validation children, .2.1 gains exact guidance evidence and Julia .2.22 gains a qualified counterpart link. Prior classifier proof remains dated. All thirty-two repair roots and earlier failures remain open. Next .1.30 reads the registry suffix and focused test sources; named arguments and startup/ADR0118 prerequisites remain unchanged.
```

## Verbatim September verification log rows .1.28, .1.27, .1.26

```text
- `2026-09-13` .1.28: Lua .1.28 reads every casing suffix and rule-label table line in seven complete windows: 1,500 fragments /34,274 bytes; cumulative 28/51, 37,651 fragments /1,392,051 bytes. All 99 Lua sources remain baseline-identical; 48 files are fully read. All 158 Cased, 464 Case_Ignorable and 806 XID_Continue ranges match neutral data. Both installed hosts pass 16,276 complete valid casing observations, 136 malformed UTF-8 observations and 3,412 classifier assertions; offline rule-label regeneration passes. Prior casing fixtures and generation evidence remain dated and source-identical. No new runtime defect is found; .2.1 gains precise stale-guidance evidence. All thirty repair roots and earlier failures remain open. Next .1.29 reads the classifier suffix and function-definition modules; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.27: Lua .1.27 reads all Unicode mapping lines 1670-3169 in six complete windows: 1,500 fragments /35,947 bytes; cumulative 27/51, 36,151 fragments /1,357,777 bytes. All 99 Lua sources remain baseline-identical; 47 files are fully read. Every remaining uppercase entry and all fifteen Cased prefix ranges match the neutral contract. Both installed hosts pass 2,964 complete scoped uppercase observations, including 100 expansions. Prior .1.26 proof of 198 fixture assertions and .1.25 generation proof remain source-identical and are not recounted. No new defect is found in this range; all thirty repair roots and earlier failures remain open. Next .1.28 reads the casing suffix and rule-label prefix; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.26: Lua .1.26 reads all Unicode mapping lines 170-1669 in seven complete windows: 1,500 fragments /35,080 bytes; cumulative 26/51, 34,651 fragments /1,321,830 bytes. All 99 Lua sources remain baseline-identical; 47 files are fully read. Every scoped mapping matches the neutral contract: 1,398 lower and 99 upper entries. Both installed hosts pass all 2,994 direct mapping observations and 198 existing Unicode fixture assertions. Twelve generation/proof inputs remain identical to .1.25, preserving its successful regeneration without recounting that run. No new defect is found in this range; all thirty Lua repair roots and earlier failures remain open. Next .1.27 reads Unicode lines 1670-3169; named arguments and startup/ADR0118 prerequisites remain unchanged.
```

## Verbatim September verification log rows .1.25, .1.24

```text
- `2026-09-13` .1.25: Lua .1.25 completes parse-job declarations, the narrow registry and tracing, and reads the Unicode prefix in nine complete windows: 1,500 fragments /51,794 bytes; cumulative 25/51, 33,151 fragments /1,286,750 bytes. All 99 Lua sources remain baseline-identical; 47 files are fully read. Five selected trace/registry tests pass 134 assertions per installed host, 268 total. The 164 complete observations confirm provenance type/segment admission, false options, trace error replacement and formatter cleanup gaps. New .2.29/.2.30 own provenance and trace repairs; .2.8.17-.20 own registry/trace admission and .2.1 retains guidance reconciliation. Dart .2.19 records independent Lua confirmation without new Dart execution. Neutral staged123/public129, typed231 and Unicode17/12 fixtures pass as governance. All thirty Lua repair roots and earlier failures remain open. Next .1.26 reads Unicode lines 170-1669; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.24: Lua .1.24 completes staged enrichment and capture provenance and reads the parse-job prefix in nine complete windows: 1,500 fragments /56,196 bytes; cumulative 24/51, 31,651 fragments /1,234,956 bytes. All 99 Lua sources remain baseline-identical; 43 files are fully read. Existing staged consumers pass 890 assertions per installed host, 1,780 total. The 102 boundary observations measure retained diagnostic overruns, bounded marker cycle/null handling, private capture admission and seeded defaults; the sparse-seed host difference remains explicit. New .2.26/.2.27/.2.28 own bounded repair/proof, .2.8.15/.16 own seeded-call defaults and .2.25 retains copy-before-validation scope. Shared Dart .2.17.1 records independent Lua diagnostic confirmation. Neutral staged123/public129 and typed231 mutations pass as governance. All twenty-eight Lua repair roots and earlier failures remain open. Next .1.25 reads declarations, the narrow registry, tracing and Unicode prefix; named arguments and startup/ADR0118 prerequisites remain unchanged.
```

## Verbatim September verification log rows .1.23, .1.22

```text
- `2026-09-13` .1.23: Lua .1.23 completes the validator and reads the staged AST enrichment prefix in eight complete windows: 1,500 fragments /54,480 bytes; cumulative 23/51, 30,151 fragments /1,178,760 bytes. All 99 Lua sources remain baseline-identical; 41 files are fully read. Staged890 and gap392 assertions pass per installed host, 2,564 total. The 52 exact observations confirm false validator options and staged tagged-array member omission through private job identity and parent detachment, with zero callbacks and preserved caller inputs. .2.8.13/.14 own validator options; .2.25 owns complete staged shape validation and independent proof; .2.1 retains dated/current guidance reconciliation. Neutral staged123/public129 and gap63/public34 mutations pass as governance. All twenty-five Lua repair roots and earlier failures remain open. Next .1.24 completes staged enrichment and reads capture provenance and the parse-job prefix; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.22: Lua .1.22 completes loader and spec parser reading and reads the validator prefix in eight complete windows: 1,500 fragments /44,459 bytes; cumulative 22/51, 28,651 fragments /1,124,280 bytes. All 99 Lua sources remain baseline-identical; 40 files are fully read. Root99 and standalone109 assertions pass per installed host, 416 total. The 88 complete observations locate unfinished edge blocks, argument-erasing fluents, distinct outer/validator regex handling and multiline quote-state loss under .2.24 with six bounded repair/proof children. Parser/loaded-engine false options extend .2.8.11/.12; .2.1 retains stale guidance and shared .54.3 now includes Lua regex recurrence. Neutral root7/0/54 and standalone14 mutations pass as governance. All twenty-four Lua repair roots and earlier failures remain open. Next .1.23 reads the validator suffix and staged AST enrichment prefix; named arguments and startup/ADR0118 prerequisites remain unchanged.
```

## Verbatim September verification log rows .1.21, .1.20, .1.19, .1.18

```text
- `2026-09-13` .1.21: Lua .1.21 completes spec AST reading and reads the loader prefix in eight complete windows: 1,500 fragments /54,561 bytes; cumulative 21/51, 27,151 fragments /1,079,821 bytes. All 99 Lua sources remain baseline-identical; 38 files are fully read. Descriptor912 and root-route106 assertions pass per installed host, 2,036 total. The 208 complete observations locate native false-field defaults and typed JSON array/payload validation gaps under new .2.22/.2.23 repair/proof owners; .2.1 retains stale guidance. Startup .7 records the known process-group warning with independent matching-group and empty read-only census controls, without claiming the original group was established. Neutral resolution14/9/4 and cursor8/0/60 pass as governance. All twenty-three Lua repair roots and prior PUC observation failures remain open. Next .1.22 reads the loader suffix, spec parser and validator prefix; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.20: Lua .1.20 completes emitter and typed-source reading and reads the spec AST prefix in eight complete windows: 1,500 fragments /54,002 bytes; cumulative 20/51, 25,651 fragments /1,025,260 bytes. All 99 Lua sources remain baseline-identical; 37 files are fully read. Typed240 and generated106 assertions pass per installed host, 692 total. The 112 complete observations and six fresh Perl facade/lowering/source controls locate generated false defaults, rejected-coordinate diagnostic serialization and PUC typed-slice overflow. Lua .2.8.9/.10 and .2.13.3/.4 extend existing owners; .2.20/.2.21 add contract and diagnostic repair/proof; shared .60.2 retains floating-count policy. Neutral typed14/0/231 and generated-source governance pass without fresh six-runtime admission. All twenty-one Lua repair roots and prior PUC observation failures remain open. Next .1.21 reads the spec AST suffix and loader prefix; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.19: Lua .1.19 completes static projection and SHA reading and reads the emitter prefix in six complete windows: 1,500 fragments /52,334 bytes; cumulative 19/51, 24,151 fragments /971,258 bytes. All 99 Lua sources remain baseline-identical; 34 files are fully read. Source382, staged97 and remaining122 assertions pass per installed host, 1,202 total. Nine complete two-host observations and 18 query schemas retain the shared .22 call gate and .67.2 RHS-source omissions; Lua .2.19 owns conditional entry coverage and its impact/implementation/proof children. Missing-rule and slot-range controls retain distinct diagnostics. Neutral 6/20/128 and generated-source contract checks pass as qualified governance, not fresh runtime admission. All nineteen Lua repair roots and prior PUC observation failures remain open. Next .1.20 reads emitter, source-location and source-runtime ranges plus the spec AST prefix; named arguments and startup/ADR0118 prerequisites remain unchanged.
- `2026-09-13` .1.18: Lua .1.18 reads the runtime projector suffix and static prefix in six complete windows: 1,500 fragments /50,709 bytes; cumulative 18/51, 22,651 fragments /918,924 bytes. All 99 Lua sources remain baseline-identical; 32 files are fully read. Four selected suites pass 591 assertions per installed host, 1,182 total. Ten complete two-host semantic observations locate mixed-slot and regex-call source failures under .2.16/.2.17 and grouped-selector recurrence under shared startup .70. Sixteen native/reconstructed matcher rows per host plus eight reference Get executions locate explicit child-match divergence under .2.18; the initial ten reference cases retain nine agreements and one mismatch. Neutral 6/20/128 passes; prior PUC observation failures remain .2.2-owned. All eighteen Lua repair roots remain open. Next .1.19 reads the static projector suffix, SHA module and emitter prefix; approved named arguments and all startup/ADR0118 prerequisites remain unchanged.
```

## Verbatim September verification log rows .1.17, .1.16, .1.15

```text
- `2026-09-13` .1.17: Lua .1.17 completes semantic index, observation and query reading and reads the runtime projection prefix in twelve complete windows: 1,500 fragments /53,106 bytes; cumulative17/51,21,151 fragments /868,215 bytes. All99 Lua sources remain baseline-identical;31 files are fully read. Query571 and projection269 pass per host; LuaJIT observation121/generated80 pass. Installed PUC observation120/121 and generated79/80 retain two nil-error failures, root-caused to documented5.5 host coercion under existing .2.2. Fourteen two-host query responses match; twelve agree fully with neutral and two false-to-null evidence differences gain .2.15 ownership. Six shared budget cases gain bounded Lua repair/proof under startup .82.3.1. Neutral6/20/128 passes; no supported dual-host or full-gate pass is claimed. All fifteen Lua roots and startup .37.1/.28.7/.82 remain pending. Named arguments stay approved and parked. Next .1.18 reads the runtime projection suffix and static projection prefix under unchanged startup and ADR0118 prerequisites.
- `2026-09-12` .1.16: Lua .1.16 completes recognition adapter, scoped binding, scalar numeric and compilation outcome reading and reads the semantic index prefix in twelve complete windows: 1,500 fragments /46,858 bytes; cumulative 16/51, 19,651 fragments /815,109 bytes. All 99 Lua sources remain baseline-identical; 28 files are fully read. Both installed hosts pass source382, outcome122, scoped26 and boundary10 assertions each, 1,080 total. Nine native/reconstructed numeric cases per host and nine fresh Perl Get/lowering cases locate PUC arithmetic overflow under .2.13; isolated diagnostic null-to-object copies gain .2.14 repair/proof. Neutral numeric55/18 and semantic6/20/128 checks pass without fresh six-runtime admission. All fourteen Lua repair roots and startup .37.1/.28.7 remain pending. Named arguments remain approved and parked under PARSER-AUTHORING-APIS.4. Next .1.17 reads the semantic index suffix, observation, query and runtime projection prefix under unchanged startup and ADR0118 prerequisites.
- `2026-09-12` .1.15: Lua .1.15 completes wire, primary CLI and recognition transaction reading and reads the runtime adapter prefix in eleven complete windows: 1,500 fragments /51,908 bytes; cumulative 15/51, 18,151 fragments /768,251 bytes. All 99 Lua sources remain baseline-identical; 24 files are fully read. Both installed hosts pass 246 recognition assertions and 30 valid boundary controls each, 552 assertions total; default-environment CLI conformance separately passes 66 cases per host. Nine private non-finite observations per host gain .2.12 repair/proof ownership; stale transaction integration commentary extends .2.1. Neutral recognition validation passes 138 ActionIR rows, 250 calls and 58 mutations with existing governance checks. All twelve Lua repair roots and startup .37.1/.28.7 remain pending. Named-argument direction remains approved and parked under PARSER-AUTHORING-APIS.4. Next .1.16 reads the adapter suffix, scoped binding, scalar numeric, compilation outcome and semantic index prefix under unchanged startup and ADR0118 prerequisites.
```

## Verbatim September verification log rows .1.14, .1.13, .1.12, .1.11

```text
- `2026-09-12` .1.14: Lua .1.14 reads the generated module ending, contract runtime, decoded server and wire prefix in twelve complete windows: 1,500 fragments /53,162 bytes; cumulative 14/51, 16,651 fragments /716,343 bytes. All 99 Lua sources remain baseline-identical; 21 files are fully read. Both installed hosts pass 216 decoded, 247 stdio and 33 valid boundary controls each, 992 assertions total. MCP constructor false defaults extend .2.8.7/.8; measured integer-copy loss extends .2.11 without widening request IDs. Admission141 and callable3/9/7 checks pass. Named-argument direction is approved and parked under PARSER-AUTHORING-APIS.4 with four unactivated design/planning children. All eleven Lua repair roots and startup .37.1/.28.7 remain pending; next .1.15 under unchanged startup and ADR0118 prerequisites.
- `2026-09-12` .1.13: Lua .1.13 reads generated MCP bytes 65797–83164 in three complete windows: one fragment /17,368 bytes; cumulative 13/51, 15,151 fragments /663,181 bytes. All 99 Lua sources remain baseline-identical. Independent reconciliation matches the canonical bundle, seven artifact digests, three embedded artifact values, 35 frames and four payload digests. Generator comparison and neutral transport validation pass, including 76 rejected mutations. The prior leaf retains the latest 232 native binding assertions; no new native run is counted. All eleven local repair roots and startup .37.1/.28.7 remain pending; the public-selector failure stays open. Next .1.14 reads the final module line, contract runtime, server and wire prefix; startup prerequisites and ADR0118 remain.
- `2026-09-12` .1.12: Lua .1.12 reads generated MCP bytes 261–65796 in eight complete windows: one fragment /65,536 bytes; cumulative 12/51, 15,150 fragments /645,813 bytes. All 99 Lua sources remain baseline-identical. The 83,166-byte generated module is byte-fresh; both installed hosts pass 116 binding assertions each, 232 total. Admission governance rejects 141 mutations. The stale tree aggregate is corrected from completed-node totals. All eleven local repair roots and startup .37.1/.28.7 remain pending; the public-selector failure stays open. No declared PUC 5.4, full server, full gate or corpus pass is claimed. Next .1.13 reads the remaining generated payload bytes; startup prerequisites and ADR0118 remain.
- `2026-09-12` .1.11: Lua .1.11 reads the JSON suffix, matching module and MCP header in six complete windows: 704 fragments /22,026 bytes; cumulative 11/51, 15,149 fragments /580,277 bytes. All 99 Lua sources remain baseline-identical; JSON and matching reading complete. Both installed hosts pass 60 focused and 112 duplicate-slot assertions, 344 total, plus three PUC integer-format comparisons. .2.11 owns exact represented-integer JSON encoding; .2.8.5/.6 own matching false defaults. Neutral duplicate-slot 59 mutations pass. All eleven local repair roots and startup .37.1/.28.7 remain pending; prior public-selector failure stays open. No declared PUC 5.4, full gate or corpus pass is claimed. Next .1.12; startup prerequisites and ADR0118 remain.
```

## Verbatim September verification log rows .1.10, .1.9

```text
- `2026-09-12` .1.10: Lua .1.10 reads the interpreter suffix and JSON prefix in ten complete windows: 1,500 fragments /51,687 bytes; cumulative 10/51, 14,445 fragments /558,251 bytes. All 99 Lua sources remain baseline-identical; interpreter reading is complete. Both installed hosts pass runtime/JSON 68, cursor 108 and observation 43 assertions, 438 total. Five false option-table acceptances per host extend existing .2.8 through separate repair/proof children .2.8.3/.4. Neutral cursor 60 and root 54 mutations pass. All ten local repair roots and startup .37.1/.28.7 remain pending; the earlier public-selector baseline failure stays open. No declared PUC 5.4, full gate or corpus pass is claimed. Next .1.11; startup prerequisites and ADR0118 remain.
- `2026-09-12` .1.9: Lua .1.9 reads interpreter 2917–4416 in nine complete windows: 1,500 fragments /58,443 bytes; cumulative 9/51, 12,945 fragments /506,564 bytes. All 99 Lua sources remain baseline-identical. Both installed hosts pass 449 callable assertions plus 26 valid controls, 950 total; separate false whole-child push observations gain .2.10 repair/proof. Neutral callable23 mutations and uniform11/7/6/8 checks pass. Existing .2.1 gains stale explicit-callable guidance correction. All ten local repairs and startup .37.1/.28.7 remain pending; the earlier public-selector baseline failure is still open. No declared PUC 5.4, full gate or corpus pass is claimed. Next .1.10; startup prerequisites and ADR0118 remain.
```

## Verbatim September verification log rows .1.8, .1.7, .1.6, .1.5, .1.4, .1.3, .1.2

```text
- `2026-09-12` .1.8: Lua .1.8 reads interpreter1417–2916 in nine complete windows: 1,500 fragments /52,134 bytes; cumulative 8/51, 11,445 fragments /448,121 bytes. All 99 Lua sources remain baseline-identical. Corrected native helper controls pass22 per installed host, 44 total; false join/split delimiter differences gain .2.9 repair and independent proof. Named-mark7/3 and mutation-result54/12/9 checks pass. Additional public-selector checking fails on unchanged baseline inputs: 35 references against32 and one misclassified negative example; startup .28.7 owns repair/proof. All nine local repair roots and startup .37.1 remain pending; no declared PUC5.4, full gate or corpus pass is claimed. Next .1.9; startup prerequisites and ADR0118 remain.
- `2026-09-12` .1.7: Lua .1.7 reads two exact ranges in ten windows: 1,500 fragments /53,644 bytes; cumulative 7/51, 9,945 fragments /395,987 bytes. All 99 Lua sources remain baseline-identical. Native facade/runtime controls pass 27 per installed host, 54 total; both managed runs and cleanup are consumed. Explicit false max_iterations silently selects 10000; .2.8 owns absence-only defaulting and independent route proof. .2.1 also owns stale runtime-card mode/write/callable guidance. Write 105 and logical 26 mutations pass. All eight local repair roots and startup .37.1 remain pending; no declared PUC 5.4, full gate or corpus pass is claimed. Next .1.8; startup prerequisites and ADR0118 remain.
- `2026-09-12` .1.6: Lua .1.6 reads four exact ranges in ten windows: 1,500 fragments /58,462 bytes; cumulative 6/51, 8,445 fragments /342,343 bytes. All 99 Lua sources remain baseline-identical. Pure compiled-state controls pass 25 per installed runtime, 50 total; regex-slot59, cursor60 and signature3/9/7 checks pass. Independent census confirms 105 corpus directories and 315 UTF-8 files without Lua corpus execution. Existing .2.1 owns the stale corpus-card primary-scaffold sentence; all seven local repairs and startup .37.1 remain pending. No declared 5.4 conformance, native build or full gate is claimed. Next .1.7; startup prerequisites and ADR0118 remain.
- `2026-09-12` .1.5: Lua .1.5 reads two exact ranges in nine windows: 1,500 fragments /55,335 bytes; cumulative 5/51, 6,945 fragments /283,881 bytes. All 99 Lua sources remain baseline-identical. Selected authority 272 plus 17 valid controls pass per installed runtime, 578 total; the facade assertion is excluded. The zero-parent-step nested callback observation joins existing startup .37.1; the one-step control and compiled snapshots pass. Progressive 116/public60 and selector 0/20 pass. All seven Lua repair roots remain pending; no declared 5.4 conformance, native build or full gate is claimed. Next .1.6; startup prerequisites and ADR0118 remain.
- `2026-09-12` .1.4: Lua .1.4 reads two exact ranges in nine windows: 1,500 fragments /58,518 bytes; cumulative 4/51, 5,445 fragments /228,546 bytes. All 99 Lua sources remain baseline-identical. Selected authority 272 plus parser 13 controls pass per measured runtime, 570 total; the facade assertion is explicitly excluded. .2.6 owns lost pairless harray members and .2.7 incomplete switch contract diagnostics; runtime switch source separately validates the complete body. Progressive 116/public 60 and write 105 mutations pass. All seven Lua repair owners remain pending; no declared 5.4 conformance, native build or full gate is claimed. Next .1.5; startup prerequisites and ADR0118 remain.
- `2026-09-12` .1.3: Lua .1.3 reads three exact ranges in nine windows: 1,500 fragments /50,175 bytes; cumulative 3/51, 3,945 fragments /170,028 bytes. All 99 Lua sources remain baseline-identical. Pure parser/contract controls pass 32 per measured runtime (PUC 5.5.1 and LuaJIT); six malformed-string acceptances per runtime have an exact cause and .2.5 repair/verification ownership. Inventory 250/105+1/126, signature 3/9/7, callable 23 mutations and punctuation 6/4/6 pass. All five Lua repair owners remain pending; no native build, declared 5.4 conformance or full component gate is claimed. Next .1.4; startup prerequisites and ADR0118 remain.
- `2026-09-12` .1.2: Lua .1.2 reads eight exact ranges in thirteen windows: 1,500 fragments /54,321 bytes; cumulative 2/51, 2,445 fragments /119,853 bytes. All 99 Lua sources remain baseline-identical. Selector 0/20, native resolution 14/9/4 and MCP 141 pass. Exact README diagnostic failure and positive control reproduce on measured PUC 5.5.1 and LuaJIT; unsupported native error formatting loses LuaJIT detail and crashes PUC 5.5.1 with a source-attributed stack. .2.2-.2.4 own primary identity, native error safety and executable teaching; .2.1 retains stale guidance and startup .81.1 owns loader diagnosis. All probes are consumed; no declared 5.4 conformance or repair completion is claimed. Next .1.3; startup prerequisites and ADR0118 remain.
```

## Verbatim September verification log rows .1.1

```text
- `2026-09-12` .1.1: Lua .1.1 reads README lines 1–945 completely: 945 fragments /65,532 bytes across six exact windows. Root selection 139 and logical helpers 359 pass per ABI; neutral root 54 / logical 26 mutations pass. Reading is 1/51; .2.1 owns stale present-tense gate guidance with repair and independent-verification children. All 99 Lua files remain baseline-identical; .1.2 is next. ADR0118 capacity, startup prerequisites and all earlier repairs remain.
```

# Exact closed .1.2 diagnostic outcomes field

```text
  Diagnostic outcomes: Original PUC exits 139 with SIGSEGV at strlen(1) through luaO_pushvfstring/luaL_error/compile_regex; both LuaJIT probes exit 0 with lost offset/provider detail; duplicate host PUC is cancelled with exit 143. All results and cleanup are consumed. Exact OS crash report copy/verify/use/delete passes with zero matching-PID old-report residue.
```

# Exact closed .1.5 physical reading field

```text
  Physical reading: Both exact scopes in nine complete untruncated windows; authority finishes and compiled-state suffix remains .1.6-owned. Scope, comprehension, canonical reconciliation and self-contained proof: docs/knowledge/lua-authority-compiled-reading-and-nested-step-gap.md.
```

# Exact closed .1.6 physical reading field

```text
  Physical reading: All four exact scopes in ten complete untruncated windows. Compiled state and both corpus modules finish; facade suffix remains .1.7-owned. Full comprehension, canonical qualification and self-contained replay: docs/knowledge/lua-compiled-corpus-facade-reading.md.
```

# Exact closed .1.7 physical reading field

```text
  Physical reading: Both scoped ranges read in ten full untruncated windows; facade completes and interpreter prefix1416 ends at inline-if validation. Exact scope, comprehension and managed native replay: docs/knowledge/lua-interpreter-prefix-reading-and-iteration-option-gap.md.
```

# Exact closed .1.11 physical reading field

```text
  Physical reading: All 704 scoped fragments /22,026 bytes read in six complete windows. JSON and matching finish; only the six-line generated MCP header is read here. Exact scope/digests, comprehension and both replay payloads: docs/knowledge/lua-json-matching-reading-and-integer-encoding-gap.md.
```

# Exact closed .1.14 dbinp intake owner field

```text
  DBINP intake owner: Capture the director’s named function-argument discussion and subsequent approval as parked PARSER-AUTHORING-APIS.4 with bounded design follow-ups and explicit compatibility/default decisions. Preserve the active reading frontier; this is no syntax adoption or implementation authorization.
```

# Exact closed .1.15 reading checkpoint field

```text
  Reading checkpoint: All four scopes consumed in eleven complete windows: wire 233–382,383–511; CLI 1–150,151–300,301–381; transaction 1–150,151–300,301–450,451–600,601–699; adapter 1–141. Reading is complete; exact reconciliation and executed replay are in docs/knowledge/lua-wire-cli-recognition-reading-and-finite-state-gap.md.
```

# Exact closed .1.16 reading checkpoint field

```text
  Reading checkpoint: All five scopes consumed in twelve untruncated windows: adapter 142–291,292–441,442–501; scoped binding 1–102; scalar 1–150,151–192; outcome 1–150,151–253; semantic index 1–150,151–300,301–450,451–593. Reading and focused proof are complete; exact evidence and replay are in docs/knowledge/lua-recognition-numeric-semantic-reading-and-copy-gaps.md.
```

# Exact closed .1.17 reading checkpoint field

```text
  Reading checkpoint: All four scopes consumed in twelve untruncated windows: index594–743,744–753; observation1–119; query1–150,151–300,301–450,451–600,601–750,751–900,901–1050,1051–1142; runtime projection1–79. Reading and causal reconciliation are complete; exact passed and failed proof is in docs/knowledge/lua-semantic-query-observation-reading-and-evidence-gaps.md.
```

# Exact closed .1.23 comprehension field

```text
  Comprehension: Exact validator ordering, selector/gap eligibility, function/edge validation and traced strict checks; opaque staged registry snapshots, pure resolution, narrowing authority, finite plain copies and job/cache identities through typed-order prefix. See docs/knowledge/lua-validator-staged-prefix-reading-and-array-gaps.md.
```

# Exact closed .1.24 comprehension field

```text
  Comprehension: Full-depth target preparation/stitching, finite ordinary and atomic marker detachment, typed provenance rebasing, shared recursive counters/diagnostics, fresh execution seeds, separate one-depth dispatch and weak-key capture storage. Exact evidence and bounded replay: docs/knowledge/lua-staged-completion-reading-and-boundary-gaps.md.
```

# Exact closed .3.2 acceptance field

```text
  Acceptance: Reverify the committed audit and all source/repair boundaries; close only reading containers after the required disposition. Never report the known PUC5.5 component failures or excluded native regex cases as passing. Normal hooks, memory, book and continuity remain required; no runtime, gate, receipt, capacity or dependency change belongs to this closeout.
```
