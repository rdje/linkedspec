---
id: dart-regex-dialect-bridge
title: Dart bridges the basic shipped regex dialect before RegExp compilation
answers:
  - "does Dart support POSIX regex classes"
  - "does Dart support inline regex flags"
  - "does Dart support possessive regex quantifiers"
  - "what does DART-BACKEND-PARITY.6.2.4.1 prove"
  - "why do Dart regex FormatExceptions remain after the regex bridge"
  - "which Dart leaf closed the structural regex FormatExceptions"
  - "why does a Dart regex class lose literal P"
  - "which task owns Dart named-capture class corruption"
  - "does Dart preserve escaped Python capture text"
  - "which Python named capture names does the Dart bridge accept"
  - "why does a compound POSIX class enable Dart regex flags"
  - "which task owns compound inline flag literal corruption"
date: 2026-11-24
status: current
tags: [dart, regex, corpus, DART-BACKEND-PARITY]
evidence: "Basic normalizer DART6.2.4.1 and bounded structural6.2.4.6; TYPE23.2.12 adds literal x/unknown/invalid helper boundaries. Full prior record at Gitd08fb16f5d709964351903c32fce6cfadcaa4dbe for this path."
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 test/regex_inline_flag_literal_test.dart test/regex_named_capture_literal_test.dart test/regex_quantifier_literal_test.dart test/runtime_matching_test.dart && cd .. && bash tools/project_data_run.sh prove -Iperl t/dart_inline_flag_literal_reference.t"
---

The bridge is deliberately a dialect normalizer, not a replacement regex engine.
It is enough to move the final shipped-smoke corpus past the basic Dart `RegExp`
syntax gaps:

- POSIX classes such as `[[:alpha:]]`.
- Inline flag groups such as `(?i)`, `(?m)`, and `(?is)`.
- Scoped flag groups such as `(?s:...)`, accepted by lifting the option to the
  compiled Dart `RegExp` rather than preserving PCRE-local flag scope.
- Possessive quantifier markers such as `++`, `*+`, `?+`, and `{m,n}+`.
- Lower-bound quantifier shorthand such as `{,2}`.
- Python-style named capture syntax.

The remaining regex failures after this bridge were structural PCRE features
that Dart cannot emulate by simple normalization: `\K`, recursive named
subpatterns, and `(?(DEFINE)...)`. `DART-BACKEND-PARITY.6.2.4.6` later closed
the exact shipped structural forms with bounded matchers.

Related facts: [[dart-shipped-corpus-smoke-split]],
[[dart-structural-pcre-parser-smoke-parity]], [[dart-runtime-matching-state]],
[[rust-perl-output-oracle]].

## 2026-09-09 — lower-bound normalization literal corruption

[[dart-regex-quantifier-literal-corruption]] establishes three false match decisions
with three controls. _normalizeLowerUnboundedQuantifiers at matching.dart 1619
rewrites {,2} even after an escaped opening brace or inside a character class.
Raw Dart and Perl preserve the intended literal meaning; public Dart alternation,
authored native and SpecFile-JSON parsers execute the altered pattern. Actual
a{,2} support remains a successful bridge control. Focused .2.16.1 now repairs the lower-bound pass with80 new tests,88 selected and Perl6
passing; .2.16.2 retains broader carrier/public proof. This historical finding
changes neither the documented scoped-flag/
possessive limits nor the separately owned regex-brace scanners.

TYPE23.2.12 extends action suffix ims to x: class/escape/comment-aware ASCII preprocessing, go no-ops, unknown suffixes fail closed. _callMatches now catches FormatException like contextual split/filter. Native/restored/plan and direct String checks pass27 tests after lost-x/ignored-q/throwing-invalid RED; Unicode escaped-space and significant non-ASCII whitespace are distinguished. No inline-x/scoped semantics, public regex type or schema expansion.

Complete grouped dotted literals have TYPE23.3.10.6 priority. Separate nested malformed /(/ becomes raw (scanner rejects slash-before-parenthesis), versus a** reaching regex compilation; the public probe in docs/checkpoints/type-operation-inventory/probe_dart_grouped_invalid_pattern.dart retains AST/source and division controls. TYPE23.3.10.7 now recognizes complete grouped/whitespace operands with following delimiter/end, preserving escapes, source spans and adjacent/nested/continued symbolic division. Native/restored/plan invalid-group false/empty and direct parser/mode/String checks pass44 tests/fatal analysis; broader grouped-brace inventory/validator DART2.2.1/.2.2.2 remain open.

## Historical November24 intake — named-capture rewriting changes class literals

The required adjacent-pass inspection for DART2.16.1 confirms a separate defect:
`^[(?P<word>)]$` accepts `P` in raw Dart RegExp, but public
RuntimeRegexAlternation compiles `^[(?<word>)]$` and rejects it. The named-capture
normalizer applies a global replacement inside literal class data. Existing
POSIX and possessive passes already track escapes/classes; `^\++$` still matches
`+++`, and `^\[:alpha:\]$` still matches `[:alpha:]` unchanged.

DART-STARTUP-READING.2.28 owns this repair after clean lower-bound2.16.1;
focused implementation is recorded below. The quantifier slice did not change
this pass or claim its repair. Authored
`tools/probe_dart_regex_literal_context.dart` retains the actual public producer
and all three inputs. Run from dart with managed project data:
`bash ../tools/run_dart_project_data.sh run ../tools/probe_dart_regex_literal_context.dart`.
Its stdout is diagnostic JSON; any saved output stays under ignored
.linkedspec-data/regex-quantifier. These observations cover the public facade,
not new parser/emitted/carrier admission. No new capture syntax is adopted.

## Initial named-capture selection — before compound extension

From clean activation43854712beb2, `_normalizePythonNamedCaptureSyntax` now
recognizes tokens outside escaped text and character classes. It shares the
private `_replaceRegexTokensOutsideClasses` walk with the lower-bound pass;
each pass retains its own token grammar and replacement. The supported name
grammar remains `[A-Za-z_][A-Za-z0-9_]*`. Unsupported Python-style names remain
host errors, while existing Dart `(?<name>...)` syntax is unchanged. POSIX,
possessive and flag normalization are untouched; scoped flags still lift to the
whole compiled regex.

Authored `tests/fixtures/dart_named_capture_literal_cases.json` has16 cases and
four malformed-pattern controls. Before the runtime change,
`dart/test/regex_named_capture_literal_test.dart` reports25 failures/31 passing
controls: lost literal P, negated-class false acceptance, escaped-parenthesis
corruption and consequent capture/tie changes. Native and actual JSON-restored
parser tests execute independently of public matcher tests. Independent target
SDK oracles, real capture-only cases, explicit-option/error and name-grammar controls passed.
No RED expectations were changed. The unchanged56 now pass, as do the retained
lower-bound80 and direct matcher8 (144 selected), fatal selected analysis and
nonmutating format. Original patterns, body source and SpecFile JSON are retained;
public matches also check authored index, named/positional captures and scalar
versus UTF-16 offsets.

`t/dart_named_capture_literal_reference.t` passes all16 cases through independent
Perl regexes and actual public Get/value/context/source. Each of dependency,
slot and recognition maps must contain the original host-compiled regex text.
Its first observer assumed ASCII `(?^:)` for the Unicode-prefix source; the
actual public dump has `(?^u:)` in all three roles. All16 original regex/value/
context expectations already passed. The observer now stringifies its independent
host regex instead of hard-coding the wrapper, preserving pattern-byte checks.
That source-observer correction is not a Perl product defect.

The original three-row public probe now retains `^[(?P<word>)]$` and matches P;
its escaped-plus/POSIX neighbors remain byte-identical. Run the retained producer
as above. All saved logs/dumps remain ignored repository-local data. No benchmark
or performance claim is made. Broader generated/emitted/primary execution,
recurrence, Perl CI registration and canonical admission remain deferred under
`.2.28.2`; focused proof does not close the parent or extend other backends.

This fence binds the original public witness and the complete public book example
to the authored fixture and native/restored test scaffold:

```python
# DART_NAMED_CAPTURE_INTAKE_AND_BOOK
import hashlib
import json
import re
from pathlib import Path

probe = Path('tools/probe_dart_regex_literal_context.dart').read_text()
assert "['named_literal', r'^[(?P<word>)]$', 'P']" in probe
fixture = json.loads(Path('tests/fixtures/dart_named_capture_literal_cases.json').read_text())
original = {'cases': fixture['cases'][:16], 'invalid': fixture['invalid']}
original_bytes = (json.dumps(original, ensure_ascii=False, indent=2)+'\n').encode()
assert hashlib.sha256(original_bytes).hexdigest() == '8fe41f027fa767b5ede1389b92645cb27dd05080ef8687c19dc4bf9fa29a0416'
first = fixture['cases'][0]
assert [first[k] for k in ['id', 'pattern', 'input', 'matches', 'normalized', 'raw_host_matches']] == [
    'class_literal_P', '^[(?P<word>)]$', 'P', True, '^[(?P<word>)]$', True]
book = Path('docs/linkedspec-book/src/user-model/regex-in-spec.md').read_text()
section = book.split('## Dart named-capture syntax\n', 1)[1].split('## Keep regexes', 1)[0]
example = re.search(r'^```text\n(.*?)^```', section, re.M|re.S)[1]
expected = 'Top::\n -> Done { return("hit") }\n\nDone:\n /'+first['pattern']+'/\n'
assert example == expected
print('PASS original public witness, authored target and exact named-capture book example')
```

## Commit-review extension — compound POSIX class boundary

The initial56/144 passing selection did not cover a recognized POSIX token
inside a larger class. Before landing, public probe92963 shows
`^[[:digit:](?P<word>)]$` becomes `^[0-9(?<word>)]$` and rejects P, while the
independent explicit target `^[0-9(?P<word>)]$` accepts it. Digit3 and a real
capture around `[[:digit:]]` remain controls. Named normalization precedes POSIX
normalization; the shared scanner mistakes the inner POSIX `]` for the outer
class close. This is an incomplete integration repair owned by2.28.1.

Only the verified owned hook group4502 was stopped; native50234 returned1,
HEAD stayed43854712beb2, and no partial all11 success is claimed. Original16
fixture rows/four errors and test producer remain unchanged. Three authored
compound-class extensions retain the witness, digit control and a real capture
after the compound class. Expanded RED/GREEN and the final outcome follow below.

## Named-capture2.28.1 outcome before inline successor

The shared walk now recognizes an existing supported POSIX class token through
`_posixCharacterClassAt` while inside an outer class. It copies that token's
original bytes and skips its inner close; POSIX replacement still belongs to the
unchanged later pass. Neither normalizer order nor the accepted POSIX/name/flag
grammars change. A real capture following the complete outer class still rewrites.

The three new fixture cases give7 RED/58 passing controls before this correction;
all original56 remain GREEN. The unchanged expanded65 now pass, with lower80 and
direct matcher8 (153 selected), fatal selected analysis and format. Independent
Perl19 regex/Get/value/context/source checks pass. The source fence above retains
byte-exact original16/four-error inputs and the complete book example; closed
reading preservation extends to75 controls with original contracts/caps unchanged.

Authored `tools/probe_dart_compound_regex_context.dart` retains the three actual
exploratory inputs and public matcher/explicit SDK target mechanism, adapting
only the import path from its ignored prototype, plus two neighboring inline
controls. Managed run8861 and fatal analysis return0: all three named/POSIX rows
agree after repair. The fourth row identifies a separate unfixed inline-pass
problem: `^[[:digit:](?i)]$` becomes `^[0-9]$`, loses literal i and wrongly sets
caseSensitive=false. Its explicit literal target matches i with caseSensitive=true;
actual `(?i)^[[:digit:]]a$` still matches3A correctly. Inline scanning precedes POSIX
normalization and has the same inner-close assumption. DART2.29.1 owns the next
P2 implementation;2.29.2 owns broader admission. This public-only probe does not
claim native/restored/emitted recurrence for that distinct defect. Run from dart:
`bash ../tools/run_dart_project_data.sh run ../tools/probe_dart_compound_regex_context.dart`.
Saved stdout stays ignored under .linkedspec-data/regex-named-capture.

That named-capture slice did not repair inline flag scanning; the successor
below now supplies its focused implementation.
Existing scoped-flag lifting remains unchanged. Broader named2.28.2 and lower2.16.2
carrier/CI admission remain deferred. The first normal commit was stopped on the
confirmed incomplete candidate; only a subsequent complete normal hook run may
establish landing. No earlier partial hook run is credited as all11 passing.

## Current inline flag repair2.29.1

From clean aaad14ba7, `_normalizeInlineFlagGroups` delegates to the existing
`_replaceRegexTokensOutsideClasses` instead of maintaining a separate scanner.
Its token grammar remains `[ims]+` followed by `:` or `)`; real flags accumulate
into the same booleans, a scoped header becomes `(?:`, and the existing whole-
regex lifting policy remains. The obsolete `_isInlineRegexFlag` predicate is
removed. Normalizer order, SDK option merging and public/schema fields do not
change. All three named/lower/inline passes now share the recognized POSIX token
boundary, escape parity and class handling.

Authored `tests/fixtures/dart_inline_flag_literal_cases.json` has13 patterns and
three malformed-pattern controls. The unchanged Dart producer's44 tests move
from26 RED/18 passing controls to44 GREEN: public pattern/options/capture identity,
native and actual JSON-restored parser values/source, i/m/s and scoped lookalike
class text, negative classes, real flags, escaped/even-backslash contexts,
Unicode/dotAll, explicit caller options and tie/scalar offsets. SDK targets are
authored independently. Named65/lower80/direct8 remain unchanged (197 selected);
fatal selected analysis and nonmutating format pass.

`t/dart_inline_flag_literal_reference.t` passes13 public Perl regex/Get/value/
context/source cases. Twelve have shared expected outcomes. The retained scoped
contrast `^(?i:a)b$` on AB matches in Dart because flags lift globally, while Perl
keeps the scoped modifier and rejects it. `reference_matches=false` records that
existing difference explicitly; no local flag-scope adoption or parity claim is
made. All three emitted map roles retain the host-compiled original regex text;
no new standalone emitted execution is inferred.

The retained compound public probe now has all five rows agreeing with their
explicit SDK pattern/match targets and both declared case-sensitivity values.
The original three-row adjacent probe stays byte-identical to the clean named
checkpoint. Run them from dart with the managed wrapper as above; saved stdout
and logs stay ignored under .linkedspec-data/regex-inline-flags. Tests, fixture,
instruments and source recipes remain tracked. Broader2.29.2/2.28.2/2.16.2 carrier,
recurrence and canonical admission remain deferred under22/24. Next product2.17.1
reconciles diagnostic byte accounting; no new accounting decision is adopted here.

```python
# DART_INLINE_FLAG_BOOK_AND_REFERENCE
import hashlib
import json
import re
from pathlib import Path

raw = Path('tests/fixtures/dart_inline_flag_literal_cases.json').read_bytes()
assert hashlib.sha256(raw).hexdigest() == 'f5d9d54c5fca5072717f123d87265a1c98c80a561d85651ad24b535e1ee65499'
fixture = json.loads(raw)
assert len(fixture['cases']) == 13 and len(fixture['invalid']) == 3
contrast = [row for row in fixture['cases'] if 'reference_matches' in row]
assert len(contrast) == 1
assert [contrast[0][k] for k in ['id', 'pattern', 'input', 'matches', 'reference_matches']] == [
    'real_scoped_global_policy', '^(?i:a)b$', 'AB', True, False]
first = fixture['cases'][0]
assert [first[k] for k in ['pattern', 'input', 'normalized', 'matches']] == [
    '^[[:digit:](?i)]$', 'i', '^[0-9(?i)]$', True]
book = Path('docs/linkedspec-book/src/user-model/regex-in-spec.md').read_text()
section = book.split('## Dart inline flag literals\n', 1)[1].split('## Keep regexes', 1)[0]
example = re.search(r'^```text\n(.*?)^```', section, re.M|re.S)[1]
assert example == 'Top::\n -> Done { return("hit") }\n\nDone:\n /'+first['pattern']+'/\n'
print('PASS exact frozen inline inputs, existing Perl scoped contrast and public book source')
```
