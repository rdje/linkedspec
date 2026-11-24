---
id: dart-regex-quantifier-literal-corruption
title: Dart lower-unbounded regex normalization preserves escaped literals and character classes
answers:
  - "where are the exact Dart startup reading 1.23 findings"
  - why does Dart change literal regex braces comma two into braces zero comma two
  - does Dart regex quantifier normalization respect character classes
  - why does a Dart character class unexpectedly accept zero
  - which task owns Dart regex quantifier literal corruption
date: 2026-11-24
status: focused-repaired2.16.1; broader carrier admission2.16.2 deferred
tags: [dart, regex, normalization, literal, character-class, startup, defect]
evidence: "DART-STARTUP-READING.2.16.1; unchanged80 tests GREEN after29 RED/51 controls, direct88 and Perl6 PASS, original6/book identity retained. Only lexical lower-bound normalization changes; current source observer checks three named emitted-map roles. Historical1.23 intake remains below; broader2.16.2 is deferred."
reverify:
  - "cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 test/regex_quantifier_literal_test.dart test/runtime_matching_test.dart"
  - "bash tools/project_data_run.sh prove -Iperl t/dart_quantifier_literal_reference.t"
  - "Run the retained DART_QUANTIFIER_INTAKE_AND_BOOK fence below for original source and exact book-example identity."
---

# November24 — literal-safe lower bounds, focused proof

DART-STARTUP-READING.2.16.1 replaces the global replacement in matching.dart's
_normalizeLowerUnboundedQuantifiers with an escape/class-aware scan. Only complete
unescaped `{,ASCII-digits}` tokens outside classes gain the zero lower bound;
digit text is copied without numeric conversion. Escape parity, escaped class
ends, literal brackets and incomplete/non-digit braces retain their context.
Malformed outside-class quantifiers still reach the existing host error boundary.
That2.16.1 slice left the other passes unchanged. Subsequent named2.28.1 shares
_replaceRegexTokensOutsideClasses with recognized nested POSIX token boundaries;
the same lower80 pass again in selected153. Public/schema fields stay unchanged.

Authored tests/fixtures/dart_quantifier_literal_cases.json retains the original
six ids/patterns/inputs exactly, plus18 directed lexical cases and4 invalid forms.
The new Dart producer has80 tests: each of24 patterns independently exercises the
public alternation, native parser and actual JSON-restored SpecFile; four public
error cases, alternative-order/scalar-offset identity and three option/capture
controls complete the selection. All80 pass unchanged after29 RED/51 controls.
Eight existing matcher regressions also pass, as do fatal selected analysis and
nonmutating formatting. No full component/canonical or new plan/emitted/primary
admission is claimed;2.16.2 retains that deferred work.

Independent Perl regex/Get values agree on all six original cases, with no handler
errors. The old global source-occurrence assertion expected2 but current public
Get source has3 distinct roles: dependency_regex_map, dependency_slot_map and
recognition_regex_map. Public source probe2570 confirms those roles. The corrected
authored t/dart_quantifier_literal_reference.t checks each named map for the exact
authored pattern; all6 pass. The initial6 failures were solely that source observer,
not reference matching defects. No fresh standalone Perl execution is inferred.

Required adjacent inspection also confirms a separate Python-named-capture class
rewrite defect. Authored tools/probe_dart_regex_literal_context.dart retains the
actual public producer and three inputs; final rerun58365 is byte-identical to
initial56590/66168 output. POSIX/possessive literal controls remain healthy, while
`P` was lost from `^[(?P<word>)]$` at that epoch. Focused2.28.1 now repairs it
with65/153 and Perl19 passing; wider2.28.2 stays deferred. Exact history and
current scope: [[dart-regex-dialect-bridge]].

The source/identity fence below reads the committed pre-repair intake recipe,
compares every original tuple and couples the public book example to the exact
source exercised by the retained native/restored tests. Generated logs and source
dumps stay ignored; tests, fixture, producer and concise outcomes are retained.

```python
# DART_QUANTIFIER_INTAKE_AND_BOOK
import ast
import json
import re
import subprocess
from pathlib import Path

old = subprocess.check_output(['git', 'show',
    '8b72c83ecc88cc67e4f0d0caff6b20830fc264df:docs/knowledge/dart-regex-quantifier-literal-corruption.md'], text=True)
body = re.search(r"python3 - <<'DART_REGEX_LITERAL'\n(.*?)\nDART_REGEX_LITERAL", old, re.S)[1]
writer = next(node.value for node in ast.parse(body).body
    if isinstance(node, ast.Expr) and isinstance(node.value, ast.Call)
    and 'dart123-regex-cases.json' in ast.unparse(node.value.func))
original = json.loads(ast.literal_eval(writer.args[0]))
fixture = json.loads(Path('tests/fixtures/dart_quantifier_literal_cases.json').read_text())
current = fixture['intake']
assert [[row['id'], row['pattern'], row['input']] for row in current] == original
assert [row['matches'] for row in current] == [True, False, False, True, True, True]
book = Path('docs/linkedspec-book/src/user-model/regex-in-spec.md').read_text()
section = book.split('## Dart lower-bound shorthand\n', 1)[1].split('## Keep regexes', 1)[0]
example = re.search(r'^```text\n(.*?)^```', section, re.M|re.S)[1]
expected = 'Top::\n -> Done { return("hit") }\n\nDone:\n /'+current[0]['pattern']+'/\n'
assert example == expected
print('PASS original six source tuples, reference targets and exact public book example')
```

# Historical September9 intake — literal corruption before repair

# Regex text is changed outside quantifiers

The public RuntimeRegexAlternation facade exposes the compiled pattern. Its
lower-unbounded quantifier adapter rewrites {,2} to {0,2} even inside an escaped
literal or a character class. The same altered pattern executes through normal
authored-source compilation and SpecFile-JSON reconstruction.

| Pattern | Input | Raw Dart RegExp | Dart bridge/parser match | Perl regex/Get match |
| --- | --- | --- | --- | --- |
| ^\\{,2}$ | {,2} | true | false | true |
| ^\\{,2}$ | {0,2} | false | true | false |
| ^[{,2}]+$ | 0 | false | true | false |
| ^[{,2}]+$ | 2 | true | true | true |
| ^a{,2}$ | aa | false | true | true |
| ^\\{0,2}$ | {0,2} | true | true | true |

The actual quantifier control proves that removing normalization altogether
would lose supported dialect behavior. The three first cases instead prove
corrupted literal meaning: one false negative and two false positives.
The raw Dart host has the same intended literal behavior as Perl.

Every parser source is Top:: -> Done { return("hit") }, with the tested pattern
as Done's regex. A match returns "hit" and advances to input length; a miss returns
null with matched=false/cursor=0. Native and reconstructed results are identical.
Perl Get has no context last_error in any case; its generated source retains the
authored pattern in both the combined selection and the required-slot record.
The verifier checks both exact source occurrences. This is inspected generated
source, not a separate emitted execution.

## Mechanism and ownership

dart/lib/src/runtime/matching.dart 1417 composes regex normalization passes.
_normalizeLowerUnboundedQuantifiers at 1619 applies replaceAllMapped with a
global {,digits} pattern. It carries no escape or character-class state, so it
rewrites the escaped opening brace and the characters inside [{,2}] alike.
The public facade exports RuntimeRegexAlternation; compileRuntimeRegex itself
is internal. The replay uses the public facade to inspect the resulting regex.

DART-STARTUP-READING.2.16.1 owns lexical-context-aware normalization and the exact
six controls; .2.16.2 owns carrier/public closeout after startup .3/.4/.5.
Adjacent rewrite passes require inspection, but no additional literal corruption
is inferred here. Existing scoped-flag lifting and possessive-marker removal
remain the separately documented dialect limits in [[dart-regex-dialect-bridge]].
The regex-brace scanners under .2.2/startup .54 are different mechanisms.

All 99 selected matcher/interpreter/recognition/observation/gap/self-hosted/source
tests pass, including existing emitted/CLI consumers. The new defect evidence
covers the public alternation API, authored native and SpecFile-JSON Dart plus
Perl regex/Get/source. It does not establish fresh Dart emitted defect behavior
or another backend's output, and no executable repair is made.

## Historical intake recipe

This original recipe asserts the then-current corrupted bridge results and two
Perl source occurrences. It is retained as historical authored evidence, not a
current reverify command. This slice does not replay the original emitter epoch;
use the current producers above for present behavior and three map roles.

```bash
bash tools/project_data_run.sh python3 - <<'DART_REGEX_LITERAL'
from pathlib import Path
Path(".linkedspec-data/scratch/dart123-regex-cases.json").write_text("[[\"escaped_literal\",\"^\\\\{,2}$\",\"{,2}\"],[\"changed_literal\",\"^\\\\{,2}$\",\"{0,2}\"],[\"class_added_zero\",\"^[{,2}]+$\",\"0\"],[\"class_original_digit\",\"^[{,2}]+$\",\"2\"],[\"lower_unbounded\",\"^a{,2}$\",\"aa\"],[\"explicit_literal\",\"^\\\\{0,2}$\",\"{0,2}\"]]\n")
Path(".linkedspec-data/scratch/dart123-regex-probe.dart").write_text("import 'dart:convert';\nimport 'dart:io';\nimport '../../dart/lib/linkedspec_dart.dart';\nvoid main() {\n  final cases=jsonDecode(File('.linkedspec-data/scratch/dart123-regex-cases.json').readAsStringSync()) as List;\n  for(final entry in cases) {\n    final pattern=entry[1] as String;\n    final input=entry[2] as String;\n    final source='Top::\\n -> Done { return(\"hit\") }\\n\\nDone:\\n /$pattern/\\n';\n    final row=<String,Object?>{'case':entry[0],'pattern':pattern,'input':input};\n    try {\n      row['host_match']=RegExp(pattern).hasMatch(input);\n      final regex=RuntimeRegexAlternation.compile([pattern]).alternatives.single.regex;\n      row['bridge_pattern']=regex.pattern;\n      row['bridge_match']=regex.hasMatch(input);\n      final spec=parseSpec(source);\n      for(final carrier in ['native','spec_json']) {\n        try {\n          final r=LinkedSpecRuntimeEngine(compileSpec(carrier=='native' ? spec : SpecFile.fromJson(spec.toJson()))).parse(input);\n          row[carrier]={'value':r.value,'matched':r.matched,'cursor':r.cursorCodeUnit};\n        } catch(error) { row[carrier]={'error':error.toString()}; }\n      }\n    } catch(error) { row['error']=error.toString(); }\n    print(jsonEncode(row));\n  }\n}\n")
Path(".linkedspec-data/scratch/dart123-regex-probe.pl").write_text("use strict;\nuse warnings;\nuse JSON::PP;\nuse LinkedSpec;\nmy $J=JSON::PP->new->canonical(1)->allow_nonref(1);\nopen my $fh,'<','.linkedspec-data/scratch/dart123-regex-cases.json' or die $!;\nmy $raw; { local $/; $raw=<$fh>; } close $fh;\nfor my $item (@{$J->decode($raw)}) {\n  my ($name,$pattern,$input)=@$item;\n  my $source=\"Top::\\n -> Done { return(\\\"hit\\\") }\\n\\nDone:\\n /$pattern/\\n\";\n  my $row={case=>$name,pattern=>$pattern,input=>$input};\n  my %ctx;\n  eval {\n    $row->{host_match}=($input =~ qr/$pattern/) ? JSON::PP::true : JSON::PP::false;\n    my $emitted;\n    my $parser=LinkedSpec::Get(\\$source,runtime_ctx_ref=>\\%ctx,dump_parser_source=>1,parser_source_ref=>\\$emitted);\n    open my $out,'>',\".linkedspec-data/scratch/dart123-regex-$name.pl\" or die $!;\n    print $out $emitted; close $out;\n    my $copy=$input; $row->{value}=$parser->(\\$copy);\n    $row->{context_error}=$ctx{last_error};\n    1;\n  } or $row->{exception}=\"$@\";\n  print $J->encode($row),\"\\n\";\n}\n")
DART_REGEX_LITERAL
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart123-regex-probe.dart > .linkedspec-data/scratch/dart123-regex-dart.log 2>&1
bash tools/project_data_run.sh perl -Iperl .linkedspec-data/scratch/dart123-regex-probe.pl > .linkedspec-data/scratch/dart123-regex-perl.log 2>&1
bash tools/project_data_run.sh python3 - <<'DART_REGEX_LITERAL_VERIFY'
from pathlib import Path
import json
cases=json.loads(Path('.linkedspec-data/scratch/dart123-regex-cases.json').read_text())
dart=[json.loads(x) for x in Path('.linkedspec-data/scratch/dart123-regex-dart.log').read_text().splitlines()]
perl=[json.loads(x) for x in Path('.linkedspec-data/scratch/dart123-regex-perl.log').read_text().splitlines()]
expected=[(True,True,False),(False,False,True),(False,False,True),(True,True,True),(False,True,True),(True,True,True)]
assert len(cases)==len(dart)==len(perl)==len(expected)==6
for (name,pattern,input),d,p,(host,reference,bridge) in zip(cases,dart,perl,expected):
    assert set(d)=={'case','pattern','input','host_match','bridge_pattern','bridge_match','native','spec_json'},d
    assert set(p)=={'case','pattern','input','host_match','value','context_error'},p
    assert d['case']==p['case']==name and d['pattern']==p['pattern']==pattern and d['input']==p['input']==input
    assert d['host_match'] is host and d['bridge_match'] is bridge and p['host_match'] is reference
    assert d['bridge_pattern']==pattern.replace('{,2}','{0,2}')
    assert d['native']==d['spec_json']=={'value':'hit' if bridge else None,'matched':bridge,'cursor':len(input) if bridge else 0},d
    assert p['value']==('hit' if reference else None) and p['context_error'] is None,p
    emitted=Path(f'.linkedspec-data/scratch/dart123-regex-{name}.pl').read_text()
    quoted=pattern.replace('\\','\\\\').replace("'","\\'")
    assert emitted.count("'(?^:"+quoted+")'")==2,name
print('PASS six public Dart alternation/native/reconstructed and Perl facade/source controls: three literal corruptions and three agreements')
DART_REGEX_LITERAL_VERIFY
```

## Closed reading .1.23 findings — preserved November23

DART-STARTUP-READING.2.9.1 routes only this exact field to allow its completed
verification/next-owner metadata under the existing task cap. Every other field
remains unchanged in the task tree. This is historical intake, not a new regex test.

```text
  Findings: Six exact controls prove lower-unbounded quantifier normalization rewrites escaped literal braces and character-class text: three parser-level literal corruptions and three agreements, including actual quantifier support. New .2.16 owns lexical normalization and carriers. Existing regex-brace scanners .2.2/startup .54 and disconnected recognition effect enforcement .2.4 remain distinct. No repair or fresh Dart emitted defect proof is claimed.
```

## Remaining closed reading .1.23 narrative — preserved by2.9.3

Only these exact fields from committedcd7805383 move to make room for the
owned Perl repair. The earlier Findings field remains above; all metadata and
original Goal/Acceptance stay unchanged. This is historical reading evidence.

```text
  Comprehension: Complete structural block/fluent/function/EBNF matching, immutable match/register handoff, scalar offset and line/column projections, earliest-start/authored-order seek choice, dialect normalization and bounded lexical helpers. Structural codeblocks balance quotes/braces; physical-line surfaces require suffix closure. Normalization lifts supported inline flags, maps POSIX classes, named captures and lower bounds, and removes possessive markers. Recognition begins with private detached frame state, typed diagnostics, opaque token/frame wrappers, authority/source/lineage identities and gap snapshots. Invocation entry accepts only a matching active parent gap slot; leave requires stack order and restores/invalidates an unfinished token before terminal-required rejection. .1.24 continues state synchronization and remaining authority methods.
  Verification: Read matching 901-1917 through EOF and recognition_transaction 1-483 in full bounded outputs: 1,500 fragments / 41,162 baseline-identical bytes with unchanged digest. All 99 selected tests pass, including existing emitted/CLI consumers. Final six-case probe uses public RuntimeRegexAlternation after correcting an initial harness call to internal compileRuntimeRegex; raw host, exact normalized pattern, native/reconstructed results and two Perl generated-pattern occurrences are asserted. Range/retention audits, doctrines, histories, Knowledge and rendered-book proof belong to this commit.
```
