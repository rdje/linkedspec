---
id: dart-spec-lexical-boundary-defects
title: Dart compact argument and outer-block literal boundaries
answers:
  - why does Dart I.return with a quoted opening parenthesis return null
  - why does Dart reject a quoted closing parenthesis in a compact lifecycle call
  - does Dart outer spec parsing truncate regex closing braces
  - which task owns Dart compact fluent argument corruption
  - why is a detached Dart .return not an initializer
date: 2026-11-20
status: compact2.7 and outer2.2.2 repaired with focused checks; broader admission deferred
tags: [dart, parser, fluent, regex, lexical, source, DART-STARTUP-READING]
evidence: "DART2.7: initial3 RED, closing-origin2 and bounded-slash2 RED, plus braced literal-space CLI loss; final78 focused tests PASS. Native/restored/generated plans, independently executed emitted modules/reuse and the ordinary file CLI retain authored values. Full51.1/54.3 and unrelated suffix2.6 stay deferred."
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 test/compact_fluent_literals_test.dart test/regex_brace_blocks_test.dart. DART_SPEC_LEXICAL below retains superseded pre-repair assertions."
---

## Current compact and block repair

DART2.7 replaces literal-blind parenthesis counting and the separate completeness
scanner with one extractor using the shared action literal boundaries. Complete
source lookahead preserves genuine multiline grouped/class operands. A regex-first
candidate with incomplete argument syntax retries earlier closes against bounded
argument grammar, so numeric division cannot borrow a later rule operand's slash.
Bare/empty calls and detached statement boundaries remain distinct; existing action
continuation collection still owns continuation lines. Unknown helper/arity errors
stay at compilation; lexical disambiguation evaluates no argument effects.

The two body loops separate each remainder's closing-line origin from the next
unread-line floor. This preserves successive multiline compact elements and the
source lines of their closing-line successors. Attached lifecycle/action conditions
collect their complete argument before reading the body and otherwise branch.
Tests assert the full attached AST and both branch outcomes, preventing an ignored
condition with an independently executed body from appearing to pass.

Malformed argument lists throw `SpecParseException` at the opening call's line,
including an unfinished second call or action continuation. They cannot lower into
empty calls. `dart/test/compact_fluent_literals_test.dart` covers quote/escape/regex
parentheses, nesting, division, Unicode, horizontal spacing, LF/CRLF, multiline
arguments/conditions, exact arguments and source lines, and normal carriers. A fresh
process executes independently emitted example/division modules with distinct results
and repeated use. The file CLI runs `examples/compact-fluent-literals.spec` and returns
`[")","(",")(","é🦀)(",")(",true,true]`.

The braced control exposed meaningful whitespace loss from per-line code trimming:
`I { return("a` followed by a physical newline and `  (") }` returned `"a\n("`.
The shared literal end reader now lets block normalization trim indentation outside
literals while preserving literal bytes. The compact and braced forms both return
`"a\n  ("`; multiline regex whitespace has independent mode controls. String escape
interpretation is unchanged: these newline controls use physical newlines.
With .58.2.7 and .58.2.9, braced edges and plain lifecycle bodies keep
authored line breaks and interior indentation when compiling ActionIR.
.58.2.10 preserves attached conditional source and accepts dotted
`otherwise` directly in typed lowering. Detached
body fluents have AST-only coverage here: the compiler
`FluentChainBodyElementKind` switch arm is inert. The ordinary detached `.return("ok")`
reference/Dart controls produce no `"ok"` result. This does not admit them as lifecycle
helpers or change their execution. The separate invalid-suffix repair stays2.6-owned.

Final78 focused tests (compact22/direct56), changed-file analysis, normal file CLI
and emitted reuse pass. Initial3, closing-origin2 and bounded-slash2 RED controls
retain their own scopes; the braced-space CLI loss is separate. No complete historical
working-tree replay is claimed. Broad2.2.1/54.3/full51.1 admission remains deferred.
Outer regex-brace repair2.2.2 and its historical controls remain in
`docs/knowledge/dart-regex-brace-scanner-defects.md`. The observations and replay below
are historical and their old failure assertions no longer describe current acceptance.

The detached control uses the same exact source layout on both primary commands:

```sh
perl bin/linkedspec --inline-spec 'Top::
 .return("ok")
 /x/' --input x
bash tools/run_dart_project_data.sh run dart/bin/linkedspec_dart.dart --inline-spec 'Top::
 .return("ok")
 /x/' --input x
```

The reference returns `0` and Dart returns `null`; neither returns `"ok"`.
The compact repair preserves the detached AST boundary rather than treating this
surface as an initializer. This bounded control does not classify all body fluents.

## Historical compact fluent argument corruption (superseded)

`I.return("(")` becomes lifecycle code `return()` with no Raw suffix, compiles, and returns
null with `matched=false`. The braced twin `I { return("(") }` returns `"("` with
`matched=true`. A closing parenthesis inside the quoted argument instead ends extraction
too early: `I.return(")")` produces partial code `return(")` plus Raw `")` and fails
ordinary validation at line 2. Its braced twin returns `")"` successfully. Plain and
horizontally spaced `I.return("ok")` controls both return `"ok"`.

In `dart/lib/src/parser/spec_parser.dart`, the completeness scanner at line 1313 skips
quoted/regex literals, but `_extractParenContentWithEnd` at line 1459 counts every parenthesis.
`_parseFluentChainWithRemainder` at line 1425 turns failed extraction into empty arguments
and clears the remainder, explaining the silent opening-parenthesis rewrite. The separate
closing-parenthesis case retains a suffix and reaches Raw validation. `.2.7` owns full
lexical extraction and malformed-input preservation, coordinated with Rust startup `.52.2`.
The six compact/braced controls establish Dart behavior without a fresh other-backend run.

## Historical outer regex-brace truncation (superseded)

Two additional sources, `I { return(matches("}", /}/)) }` and
`I { return(matches("}", /(})/)) }`, become partial lifecycle code ending respectively
`return(matches("}", /` and `return(matches("}", /(`. Their retained outer source ends
at the regex's `}`; Raw tails `/)) }` and `)/)) }` fail validation at line 2.
Ordinary `/x/` and quoted `"}"` pattern controls compile and execute true.

`_consumeBlockFromRest` (line 1092) uses `_scanLineForBraces` (line 1381), whose quote-aware
brace depth has no regex state. It therefore closes the outer block at the regex brace.
This is fresh authored-source evidence for existing `.2.2.2`, which already owns lifecycle
validation and auditing outer collectors. The earlier five-case programmatic/ActionIR
probe remains intact in [[dart-regex-brace-scanner-defects]]; it established independent
inner-parser/validator failures, whereas these four controls locate source truncation.
Startup `.54.3` still owns broad public/cross-backend recurrence.

All repairs remain behind startup `.3/.4/.5`. No generated/emitted carrier or fresh
other-backend outcome is inferred. Successful normal compilation precedes every reported
native value; rejected cases do not claim a runtime result.

## Exact managed replay

```bash
bash tools/project_data_run.sh python3 - <<'DART_SPEC_LEXICAL'
from pathlib import Path
Path('.linkedspec-data/scratch/dart112-lexical-probe.dart').write_text(r'''import 'dart:convert';
import '../../dart/lib/linkedspec_dart.dart';

void main() {
  final cases = <String, String>{
    'compact_plain': 'I.return("ok")',
    'compact_space': 'I.return ("ok")',
    'compact_quoted_close': 'I.return(")")',
    'braced_quoted_close': 'I { return(")") }',
    'compact_quoted_open': 'I.return("(")',
    'braced_quoted_open': 'I { return("(") }',
    'braced_regex_close': 'I { return(matches("}", /}/)) }',
    'braced_grouped_regex_close': 'I { return(matches("}", /(})/)) }',
    'braced_regex_control': 'I { return(matches("x", /x/)) }',
    'braced_quoted_brace_control': 'I { return(matches("}", "}")) }',
  };
  for (final entry in cases.entries) {
    final source = 'Top::\n ' + entry.value + '\n /x/ -> Done\nDone: /[a-z]+/\n';
    final row = <String, Object?>{'case': entry.key, 'source': source};
    try {
      final spec = parseSpec(source);
      row['body'] = spec.topRule!.body.map((element) => element.toJson()).toList();
      try {
        final compiled = compileSpec(spec);
        row['compiled'] = true;
        final result = LinkedSpecRuntimeEngine(compiled).parse('xhello');
        row['value'] = result.value;
        row['matched'] = result.matched;
      } catch (error) {
        row['error'] = error.toString();
      }
    } catch (error) {
      row['parse_error'] = error.toString();
    }
    print(jsonEncode(row));
  }
}
''', encoding='utf-8')
DART_SPEC_LEXICAL
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart112-lexical-probe.dart > .linkedspec-data/scratch/dart112-lexical-probe.log 2>&1
```

```bash
bash tools/project_data_run.sh python3 - <<'DART_SPEC_LEXICAL_VERIFY'
from pathlib import Path
import json
rows=[json.loads(line) for line in Path('.linkedspec-data/scratch/dart112-lexical-probe.log').read_text().splitlines()]
by={row['case']:row for row in rows}
controls={'compact_plain':'ok','compact_space':'ok','braced_quoted_close':')','braced_quoted_open':'(','braced_regex_control':True,'braced_quoted_brace_control':True}
failures={
    'compact_quoted_close':('return(")', '")'),
    'braced_regex_close':('return(matches("}", /', '/)) }'),
    'braced_grouped_regex_close':('return(matches("}", /(', ')/)) }'),
}
assert len(rows)==len(by)==10 and set(by)==set(controls)|set(failures)|{'compact_quoted_open'}
for name,row in by.items():
    assert 'parse_error' not in row,(name,row)
    first=row['body'][0]
    assert first['kind']['kind']=='code_block' and first['kind']['lifecycle']=='I' and first['line']==2
    if name in controls:
        assert row['compiled'] is True and row['matched'] is True and row['value']==controls[name] and 'error' not in row,(name,row)
        assert all(item['kind']['kind']!='raw' for item in row['body'])
    elif name in failures:
        code,tail=failures[name]
        assert first['kind']['code']==code,(name,row)
        raw=[item for item in row['body'] if item['kind']['kind']=='raw']
        assert len(raw)==1 and raw[0]['kind']['text']==tail and raw[0]['line']==2,(name,row)
        assert row['error']=="SpecValidationException: rule 'Top': unrecognized body syntax at line 2: "+tail
        assert 'compiled' not in row and 'value' not in row,(name,row)
    else:
        assert first['kind']['code']=='return()' and row['compiled'] is True and row['matched'] is False and row['value'] is None and 'error' not in row,(name,row)
        assert all(item['kind']['kind']!='raw' for item in row['body'])
print('PASS 10 pre-repair controls: 6 successful values, 1 silent empty-call rewrite, 3 truncated/rejected payloads')
DART_SPEC_LEXICAL_VERIFY
```

Related: [[dart-core-spec-parser]], [[dart-body-suffix-omission]],
[[rust-body-parser-lexical-boundary-defects]], [[standalone-lifecycle-block-audit]].
