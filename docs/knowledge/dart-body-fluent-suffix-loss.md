---
id: dart-body-fluent-suffix-loss
title: Dart standalone body fluent suffixes reach default validation
answers:
  - why does Dart accept .Töp as fluent method T
  - does Dart body fluent parsing discard invalid suffixes
  - where is the Dart standalone fluent remainder lost
  - which repair owns Dart body fluent whole-token parsing
  - where is the exact Dart reading child 13 narrative
date: 2026-11-21
status: normal source acceptance repaired with focused checks under DART-STARTUP-READING.2.6
tags: [dart, parser, fluent, unicode, diagnostics, DART-STARTUP-READING]
evidence: "DART2.6 forwards standalone fluent remainders and preserves failed suffixes in both body loops. The three previously accepted malformed fluent forms now retain Raw and reject; all7 original fluent controls are frozen in body_suffix_retention_test.dart. Selected69 focused tests pass."
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 test/body_suffix_retention_test.dart; full selection and limits: docs/knowledge/dart-body-suffix-omission.md"
---

## Current repair

DART2.6 forwards the fluent parser's remainder to the body loops. Those loops
retain unsupported text for ordinary validation. `.Töp()`, `.Top-Rule()` and
`.Top() @unexpected` now reject instead of compiling a recognized prefix. Raw
keeps the unsupported fragment, its source and actual line, including after
multiline arguments. The ASCII method grammar and Unicode rule-label tables stay
unchanged. `parseSpec` can still expose a recognized prefix plus Raw for inspection;
whole-token acceptance is enforced by validation/default compilation.

ASCII/comment controls remain accepted. This does not activate detached body
fluents as lifecycle helpers. Exact normal/restored/CLI controls, RED/GREEN and
valid native/plan/emitted proof are retained in
`docs/knowledge/dart-body-suffix-omission.md` and
`dart/test/body_suffix_retention_test.dart`. Broad verification stays deferred
under startup51.1; the historical replay below describes the superseded failure.

## Historical September9 source boundary (superseded)

The generated Unicode rule-label table is not the cause. Standalone body fluents use their
separate ASCII method grammar. In `dart/lib/src/parser/spec_parser.dart:766`, the adapter
takes only `_parseFluentChainWithRemainder(trimmed).calls` and hardcodes `remainder: ''`.
The helper at line 1425 returns a suffix after the ASCII method prefix, but that suffix
never reaches body parsing or validation.

Seven direct source/AST/validation/ordinary compilation controls show:

- `.Töp()` becomes method `T` with empty arguments and source `.T`; compilation accepts.
- `.Top-Rule()` and `.Top() @unexpected` produce the same body AST as `.Top()` and compile.
- The ASCII `.Top()` and comment twin are accepted controls.
- Moving `@unexpected` to its own line retains Raw and rejects at line 3.
- `.öp()` has no ASCII method prefix, remains Raw and rejects at line 2.

These are parser/validation/compiler outcomes; accepting the AST does not establish that
the body fluent executes as a runtime helper. The fresh 25-test registry/Unicode/function
selection and neutral 806-range check pass, but do not close this additional boundary.
Existing rule-label identity evidence and unrelated identifier policies remain intact.

`DART-STARTUP-READING.2.6` already owns complete invalid-suffix retention through the two
body loops. It now also owns this earlier adapter loss. Merely forwarding its remainder
would still meet those loops' limited retention conditions, so the complete repair must
cover both boundaries without widening ASCII method syntax. The existing fourteen-case
regex/E suffix proof remains in [[dart-body-suffix-omission]]. The analogous repaired
Lua mechanism in [[lua-body-fluent-suffix-loss]] motivated these fresh Dart controls;
no new Lua result is claimed. Startup `.3/.4/.5` remain prerequisites.

## Exact managed replay

```bash
bash tools/project_data_run.sh python3 - <<'DART_BODY_FLUENT'
from pathlib import Path
Path('.linkedspec-data/scratch/dart113-body-fluent-probe.dart').write_text(r'''import 'dart:convert';
import '../../dart/lib/linkedspec_dart.dart';
void main() {
  final cases = <String, String>{
    'ascii_control': '.Top()',
    'unicode_suffix': '.Töp()',
    'hyphen_suffix': '.Top-Rule()',
    'unexpected_suffix': '.Top() @unexpected',
    'comment_control': '.Top() # comment',
    'suffix_own_line': '.Top()\n @unexpected',
    'no_ascii_prefix': '.öp()',
  };
  for (final entry in cases.entries) {
    final source = 'Top::\n ' + entry.value + '\n /x/';
    final row = <String, Object?>{'case':entry.key,'source':source};
    try {
      final spec = parseSpec(source);
      row['body'] = spec.topRule!.body.map((element) => element.toJson()).toList();
      try { validateSpec(spec); row['validation']='accepted'; }
      catch (error) { row['validation']=error.toString(); }
      try { compileSpec(spec); row['compilation']='accepted'; }
      catch (error) { row['compilation']=error.toString(); }
    } catch(error) { row['parse_error']=error.toString(); }
    print(jsonEncode(row));
  }
}
''', encoding='utf-8')
DART_BODY_FLUENT
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart113-body-fluent-probe.dart > .linkedspec-data/scratch/dart113-body-fluent-probe.log 2>&1
```

```bash
bash tools/project_data_run.sh python3 - <<'DART_BODY_FLUENT_VERIFY'
from pathlib import Path
import json
rows=[json.loads(line) for line in Path('.linkedspec-data/scratch/dart113-body-fluent-probe.log').read_text().splitlines()]
by={row['case']:row for row in rows}
methods={'ascii_control':'Top','unicode_suffix':'T','hyphen_suffix':'Top','unexpected_suffix':'Top','comment_control':'Top'}
rejected={'suffix_own_line':(3,'@unexpected'),'no_ascii_prefix':(2,'.öp()')}
assert len(rows)==len(by)==7 and set(by)==set(methods)|set(rejected)
for name,row in by.items():
    assert 'parse_error' not in row,(name,row)
    if name in methods:
        assert row['validation']==row['compilation']=='accepted',(name,row)
        assert row['body'][0]=={'kind':{'kind':'fluent_chain','calls':[{'method':methods[name],'args':''}]},'source':'.'+methods[name],'line':2}
        assert all(item['kind']['kind']!='raw' for item in row['body'])
    else:
        line,tail=rejected[name]
        assert row['validation']==row['compilation']=="SpecValidationException: rule 'Top': unrecognized body syntax at line "+str(line)+': '+tail
        raw=[item for item in row['body'] if item['kind']['kind']=='raw']
        assert len(raw)==1 and raw[0]['line']==line and raw[0]['kind']['text']==tail
for name in ['hyphen_suffix','unexpected_suffix','comment_control']:
    assert by[name]['body']==by['ascii_control']['body']
print('PASS 7 pre-repair controls: 3 malformed suffixes discarded/accepted, 2 accepted controls, 2 exact Raw rejections')
DART_BODY_FLUENT_VERIFY
```

Related: [[unicode-rule-label-contract]], [[dart-core-spec-parser]],
[[dart-semantic-introspection-authority-map]], [[dart-spec-lexical-boundary-defects]].

## Exact reading narrative — DART-STARTUP-READING.1.13

These three historical fields are routed verbatim from the completed task leaf
to permit current blocker ownership under the unchanged task-family budget.
They describe the September9 reading checkpoint, not a new runtime replay.

  Comprehension: Completes staged v1 function-index parsing, metadata-preserving bodyAst copying, list/map/signature equality and contextual phase errors. Reads all 806 pinned Unicode ranges plus binary-search membership, nonempty complete-label validation and supplementary-safe UTF-16 prefix slicing. Completes function parser construction/execution, output-wrapper normalization, default cached parser and upward logical-spec lookup. Shell prefix covers projection/trace/error boundaries, definition node dispatch and fixed/typed-v1 versus variadic-v2 parameter metadata; .1.14 resumes arity/body/sidecar projection at line 253.
  Findings: Seven targeted controls establish standalone body-fluent suffix loss: .Töp() becomes T; .Top-Rule() and .Top() @unexpected match the accepted .Top() AST and compile. Own-line/no-ASCII-prefix controls retain Raw and reject. Existing .2.6 now owns the fluent adapter's hardcoded empty remainder before the already-owned body-loop loss. Exact replay is in docs/knowledge/dart-body-fluent-suffix-loss.md. The generated Unicode authority passes; no runtime invocation or fresh other-backend behavior is inferred from these seven probes.
  Verification: Read staged registry 678-761, all 882 Unicode classifier lines, all 282 function-parser lines and shell 1-252 in complete bounded outputs. All 1,500 fragments / 48,522 bytes remain baseline-identical with pinned digest unchanged. Twenty-five selected tests pass, including Unicode emitted execution; neutral regeneration passes 806 ranges, nine positive/eight negative fixtures and two distinct pairs. All seven pre-repair probe assertions pass. Exact range/current-delta, retained evidence, doctrines, histories, Knowledge and rendered-book proof belongs to this commit; repairs remain gated.
