"""One-shot documentation publication for the completed bounded source slice."""
import gzip
import hashlib
import json
from pathlib import Path
import re
import stat
import tarfile
import review

BASE=Path(__file__).resolve().parent.relative_to(Path.cwd())
OWNER='TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.1'
NEXT=OWNER[:-1]+'2'
HEAD='193cf737dc4de027728146ab7bbdf7687cf2d0a7'
BOOK=Path('docs/linkedspec-book/src/development/documentation-workflow.md')
assert not (BASE/'publication-before.tar.gz').exists()
paths=[Path(n) for n in ('MEMORY.md','LIVE_ACHIEVEMENT_STATUS.md','CHANGES.md','DEVELOPMENT_NOTES.md','ROADMAP_V2.md','docs/TASK_TREE.md','docs/tasks/TYPE-REFERENCE-BOOK.md','docs/tasks/TYPE-REFERENCE-BOOK.overview.md')]+[BOOK,Path(__file__).resolve().relative_to(Path.cwd())]
with tarfile.open(BASE/'publication-before.tar.gz','x:gz') as tar:
    for p in paths:tar.add(p,arcname=str(p),recursive=False)
(BASE/'publication-before-identities.json').write_text(json.dumps({str(p):dict(bytes=p.stat().st_size,sha256=hashlib.sha256(p.read_bytes()).hexdigest(),mode=stat.S_IMODE(p.stat().st_mode)) for p in paths},sort_keys=True,indent=2)+'\n')
r=review.report(True)
summary='Bounded single-my literal source pass:159 sources/322 IO sites/192 opens/3218 quoted variable statements/188 literal declarations; no new nonadjacent binding, one adjacent baseline preserved and122 unresolved file operands retained. Eight source specimens, actual intervening-write RED, eight evidence controls and current160 input identities pass. No source program executes; broader semantics/native/registration admission remains open.'
action='Activate '+NEXT+': qualify file-read helper formals and finite literal/constructed caller paths across all159 retained sources; split before implementation if needed.'
path=Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md');s=path.read_text();a=s.index('- ID: `'+OWNER+'`');b=s.index('\n- ID:',a+1);node=s[a:b]
assert 'Status: `active`' in node
node=node.replace('Status: `active`','Status: `completed`')+'  Outcome: Bounded188 literals add no nonadjacent binding; adjacent1/sites322/unresolved122 preserved. Eight specimens/write RED/eight controls/current160 PASS. Evidence: docs/checkpoints/perl-nonadjacent-literals-2026-11-17/REVIEW.md. Broader scope/callee/alias forms remain3.2; helper2 next.\n'
path.write_text(s[:a]+node+s[b:])
path=Path('docs/tasks/TYPE-REFERENCE-BOOK.md');s=path.read_text();lines=s.splitlines();row=next(i for i,line in enumerate(lines) if line.startswith('| 1 |'))
lines[row]='| 1 | `'+NEXT+'` | `pending` | Nonadjacent source slice is focused-verified; qualify helper/caller paths. Native/registration and guard39 remain open. |'
path.write_text('\n'.join(lines)+'\n')
for name in ('ROADMAP_V2.md','docs/TASK_TREE.md'):
    p=Path(name);s=p.read_text();a=s.index('November17 current PNT frontier:');b=s.index('\n',a)
    p.write_text(s[:a]+'November17 current PNT frontier: Published checkpoint3e04f083/outcome14faadc4 and capacity38 retained. Nonadjacent literal source slice adds no new binding under its bounded grammar; existing adjacent baseline/all unresolved sites remain. Helper/caller source qualification is next; broader semantics/native/registration admission and dependency guard39 stay open.'+s[b:])
for name,title,body in (
    ('CHANGES.md','qualify nonadjacent Perl literal source candidates',summary),
    ('DEVELOPMENT_NOTES.md','preserve negative source results and dynamic quote context',summary+' The retained wide declaration census preserves841 raw symbol cooccurrences; these are deliberately not bindings. A quoted key inside an INC lookup remains a dynamic expression. The original verbose reader/result and exact bounded-output delta are retained; result values remain identical.')):
    p=Path(name);s=p.read_text();a=s.index('\n## ')
    p.write_text(s[:a]+'\n## 2026-11-17 — '+title+'\n\n'+OWNER+': '+body+' Evidence: `'+str(BASE/'REVIEW.md')+'`.\n'+s[a:])
p=Path('LIVE_ACHIEVEMENT_STATUS.md');s=p.read_text()
for heading,body in {'Current Activity':'PNT: bounded nonadjacent source qualification complete; helper/caller paths next.','Latest Completed Slice':OWNER+' — '+summary,'Next Action':action}.items():
    s,n=re.subn(r'(## '+heading+r'\n\n).*?(?=\n## )',lambda m:m[1]+body+'\n',s,count=1,flags=re.S);assert n==1
a=s.index('## Recent Completions\n');b=s.index('\n## History',a);recent=[x for x in s[a:b].splitlines() if x.startswith('- ')]
p.write_text(s[:a]+'## Recent Completions\n\n- '+OWNER+' — bounded188 literals/no new nonadjacent binding; adjacent1/IO322/unresolved122 retained; eight specimens/write RED/eight controls/current160.\n'+'\n'.join(recent[:15])+'\n\n'+s[b:])
Path('MEMORY.md').write_text('# MEMORY\n\n'+
    '- activation_commit: `'+HEAD+'` — clean nonadjacent source activation; derive current HEAD from Git.\n'+
    '- latest_completed_leaf: `'+OWNER+'` — bounded nonadjacent literal source qualification.\n'+
    '- active_work_unit: `'+OWNER+'` (completed); task_owner: docs/tasks/TYPE-REFERENCE-BOOK.overview.md.\n'+
    '- run_state: PNT; continue after each clean commit.\n- next_action: '+action+'\n'+
    '- in_flight_uncommitted: none; no required background job.\n'+
    '- evidence: '+str(BASE/'REVIEW.md')+'; readonly review.py and optional --current. Full159/IO322/open192/quoted3218/bounded188; no new binding/adjacent1/unresolved122/eight specimens/write RED/eight controls/current160.\n'+
    '- limits: Restricted source form only, no application execution. Broader scope/callee/alias/phase and helper/library/generated forms stay owned. Native4.2/SESSION5 and registration admission remain open; guard39/P2 precedes affected epochs.\n'+
    '- publication: Checkpoint3e04f083 published and outcome14faadc4 retained. Post193cf737 estimate11334895 non-thin bytes/two ahead versus cached3e04f083 excludes this slice; independent pack30/native4.2 remain open. Later focused records need exact canonical proof before next push.\n'+
    '- locality: Only this repository writable; submodules black boxes. Same-volume/shared24GB, serial. Latest retention review2026-11-17T10:26:54.898807+00:00 removed nothing.\n')
s=BOOK.read_text();marker='\nResolve an unresolved input cohort in bounded stages:';assert s.count(marker)==1
paragraph='\nA nonadjacent declaration pass retains the same159 sources and322 IO sites. It examines3218 quoted variable statements, including188 restricted single-my literal declarations, and adds no binding beyond the adjacent baseline. The122 unresolved file operands stay explicit. A quoted path used as an `INC` lookup key is part of a dynamic expression, rather than a fixed initializer. Raw symbol cooccurrence across scopes is not binding evidence.\n\nFor this bounded source shape, an unrelated literal declaration can separate a path declaration from an open:\n\n```perl\nmy $path = \'tests/input.json\';\nmy $marker = \'unchanged\';\nopen my $fh, \'<:raw\', $path or die $!;\n```\n\nReplacing the middle statement with `$path = \'tests/changed.json\';` excludes that source binding. Opaque intervening calls, outer-scope lookup and shadowing also need explicit treatment. These examples test source classification without opening a file; complete Perl scope, alias, callee and phase semantics remain separate verification work.\n'
BOOK.write_text(s.replace(marker,paragraph+marker,1))
card='''---
id: perl-nonadjacent-literal-source-boundary
title: Nonadjacent Perl literal source pass preserves a negative bounded result
answers:
  - "where are nonadjacent Perl literal declarations qualified"
  - "does a quoted INC key establish a fixed file path"
  - "does variable symbol cooccurrence prove a binding across scopes"
  - "did the nonadjacent pass resolve the122 file operands"
date: 2026-11-17
status: focused bounded source qualification; broader semantics and native admission open
tags: [perl, ppi, io, literals, scope, provenance]
evidence: "'''+OWNER+'''; docs/checkpoints/perl-nonadjacent-literals-2026-11-17/REVIEW.md. Sources159/sites322/open192/quoted3218/bounded188/new0/adjacent1/unresolved122; eight specimens/write RED/eight controls/current160."
reverify:
  - "bash tools/run_python_project_data.sh docs/checkpoints/perl-nonadjacent-literals-2026-11-17/review.py"
  - "bash tools/run_python_project_data.sh docs/checkpoints/perl-nonadjacent-literals-2026-11-17/review.py --current"
---

The complete retained source population from [[perl-other-io-source-forms]]
has no additional match under the restricted single-my/simple quoted ASCII
initializer/same-PPI-parent guarded-open grammar. All188 such declarations are
retained among3218 quoted variable statements. The one adjacent baseline from
[[perl-adjacent-literal-variable-bindings]] and all122 unresolved file operands
remain exact. This negative source result is not complete Perl binding analysis.

A quoted key inside `$INC{...}` does not make the enclosing initializer literal.
The diagnostic retains841 raw symbol cooccurrences across quoted statements and
scopes; these are candidate context, never resolved bindings. Every original
source/site survives, including unresolved constructed, helper and library forms.

Eight independent source specimens distinguish nonadjacent unrelated declarations,
intervening writes, opaque calls, outer scope, quoted-only source, INC expressions,
inert BEGIN and shadowing. An actual changed-source path write produces RED at
both native parser exits0. Eight altered-evidence controls reject. No inspected
program, test or helper executes. PPI1.270 is a source instrument, not an evaluator.

Default recovery reads the retained epoch; optional --current tests160 current
source/target identities. Original verbose reader/result and its exact bounded
presentation delta stay retained with identical results. Broader independent
scope/callee/alias/phase proof remains3.2; native/external/outer-first-use/per-read/
source-origin/physical closure remains4.2/SESSION5. Helper/caller2 follows.
'''
Path('docs/knowledge/perl-nonadjacent-literal-source-boundary.md').write_text(card)
small=dict(r)
for k in ('candidates','unresolved','plain_declarations'):small.pop(k)
small['quoted_symbol_cooccurrences']=len(small.pop('quoted_operand_relations'))
gap=dict(status='gap',repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2',reason='Actual project producers/input modes, source requests and all command channels are retained before use or recovered through exact Git/blob/SHA256 references. Original reader/result and qualified before-use epoch remain distinct. External PPI/Perl/Python/library/toolchain/OS, inherited environment, outer-first-use/per-read/source-origin/physical and original baseline custody remain4.2/SESSION5. No program execution or canonical admission.')
claims=[dict(name='bounded-nonadjacent-perl-source-forms',statement=summary,scope='Only restricted source grammar over retained159 originals/named contexts; no complete Perl binding, scope, alias, phase, callee, path evaluation, reached IO or dependency-graph closure.',
    rederive=dict(status='checked',command='bash tools/run_python_project_data.sh '+str(BASE/'review.py'),granularity='Every source and322 IO/192 open identities, all3218 quoted-variable records/188 bounded declarations, exact adjacent declaration/baseline target and122 unresolved file operands.',result=json.dumps(small,sort_keys=True)),
    falsify=dict(status='gap',repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.2',reason='Eight independent source specimens, actual intervening-write RED and eight reason-sensitive evidence mutations establish the bounded source rule. Full independent Perl/callee/alias/scope/phase/interpolation semantics remain broader3.2; raw841 symbol cooccurrences are deliberately not bindings.'),durability=gap),
    dict(name='nonadjacent-source-and-evidence-controls',statement='Eight independent source specimens pass; replacing an unrelated literal declaration with a path write rejects the original binding oracle at both lexer exits0. Eight evidence corruptions reject, current160 source/target identities pass.',scope='Exact retained source requests and observations, scoped grammar and evidence oracles; no inspected source execution.',
    rederive=dict(status='checked',command='bash tools/run_python_project_data.sh '+str(BASE/'review.py')+' --current',granularity='Each specimen, changed-source request/output and separate altered-evidence victim; exact160 current source/target bodies/modes.',result=json.dumps(dict(specimens=8,changed_source=r['actual_changed_source'],rejected_controls=r['rejected_controls'],current_inputs=160),sort_keys=True)),
    falsify=dict(status='checked',hypothesis='Intervening mutation, shadowing, outer scope, opaque calls or quoted expressions could be accepted as a fixed nonadjacent binding, or missing/altered retained evidence could pass.',oracle='Independent source expectations plus actual source substitution; earlier IO and adjacent ledgers and baseline target archive; independent raw-quote/source-slice checks.',red_control='Actual path-write substitution causes RED at parser exits0; document/source/site/role/operand/quote/qualification/target alterations reject.'),durability=gap)]
Path('docs/claims/'+OWNER+'.json').write_text(json.dumps(dict(version=1,owner=OWNER,claims=claims),indent=2)+'\n')
print(summary)
