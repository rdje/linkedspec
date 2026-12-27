---
id: rust-body-parser-lexical-boundary-defects
title: Compact/header repairs and shared rule-block regex-brace capture
answers:
  - why did Rust contextual codeblock provenance truncate after a successful parse
  - how does Rust resolve newline division beside brace patterns
  - why do nested brace boundaries need combined statement parser choices
  - does Rust reject net-zero malformed brace prefixes
  - how does Rust preserve regex braces in outer rule blocks
  - why does Rust newline division before a brace pattern still fail
  - how does Perl preserve regex braces in outer rule blocks
  - why does Rust reject I.return with a space before parentheses
  - how are Rust unfinished fluent call parse errors propagated
  - how do Rust compact calls preserve quoted regex parentheses and division calls
  - why does Perl compact return matches fail while its braced twin works
  - what source provenance do compact Rust lifecycle calls retain
  - why does a quoted closing parenthesis fail in a Rust lifecycle fluent call
  - why does Rust accept an invalid suffix only on a rule header line
  - how does Rust reject unsupported text after an ordinary rule member
  - why does a regex closing brace truncate Perl lifecycle code
  - why does Rust reject a regex closing brace inside a lifecycle block
  - which tasks own compact fluent header suffix and outer regex brace repairs
date: 2026-11-26
status: Compact/header, Rust ordinary suffix97 and brace capture54.2 repairs focused. Full51.1 and parity54.3 remain.
tags: [rust, perl, parser, lifecycle, fluent, regex, diagnostics, SESSION-STARTUP-READING]
evidence: "Historical .3.3.9 establishes the September baseline. Current52.1/52.2 authored core/runtime literal, spacing and source-fidelity tests plus the public emitted example pass with actual CLI RED controls. Perl52.5 public capture/normal/emitted recurrence repairs literal boundaries including attached conditions. Full admission remains51.1-owned."
reverify:
  - "CARGO_BUILD_JOBS=1 bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline -j 1 -p linkedspec-core -p linkedspec-runtime --test regex_brace_rule_blocks -- --test-threads=1"
  - "bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/regex_brace_rule_blocks.t t/standalone_lifecycle_block_perl_contract.t t/compact_fluent_literals.t"
  - "CARGO_BUILD_JOBS=1 bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline -j 1 -p linkedspec-core -p linkedspec-runtime --test header_lifecycle_remainder -- --test-threads=1"
  - "CARGO_BUILD_JOBS=1 bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline -j 1 -p linkedspec-core -p linkedspec-runtime --test member_suffix_remainder --test spec_loader -- --test-threads=1"
  - "bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/compact_fluent_literals.t t/actionir_ast_parser.t"
  - "bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline -j 1 -p linkedspec-core -p linkedspec-runtime --test fluent_argument_literals --test fluent_argument_whitespace --test action_source_fidelity -- --test-threads=1"
  - "CARGO_BUILD_JOBS=1 bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline -j 1 -p linkedspec-runtime --test source_emitter emitted_compact_fluent_literal_example_preserves_boundaries -- --exact --test-threads=1"
---

## Current Rust compact-argument repairs

SESSION-STARTUP-READING.52.1 preserves horizontal argument spacing and propagates
unfinished-list Parse errors through private helpers. Compact lifecycle provenance
remains the marker plus line; normalized statements retain their argument text.

52.2 shares one literal-aware parenthesis scanner between completeness, argument
extraction and attached conditions. Strings and regex literals cannot prematurely
close a call or cause empty-argument substitution. Existing expression-parser
lookahead distinguishes division symbol calls before regex skipping, so a slash
cannot hide a later fluent method. The normal CLI first reproduces quoted-close
compile failure and quoted-open null; the authored CLI test is actual RED. Braced
controls work. A direct dependent division-chain control also distinguishes null
from its braced3 oracle before the disambiguation repair.

Core tests preserve argument bytes, markers/lines, multiline remainders and typed
unfinished-list errors. Runtime tests cover actual outer callers, primary inline
and file CLI, native/reconstructed/generated plans and attached conditions. The
public example examples/compact-fluent-literals.spec also compiles and executes as
independent emitted Rust. Existing spacing/source-fidelity checks protect direct
dependents. Full admission is separate51.1; no proof archives are tracked.

At `.52.2`, both compact and braced CLI routes retained the backslash in the
escaped-quote control. `SUPPORTING-SOURCE-READING.2.21` repairs the subsequently
reproduced Rust value defect in the expression parser. The boundary logic still
preserves the full quoted token before its three documented escape pairs decode.

## Perl compact-regex capture repair

SESSION-STARTUP-READING.52.5 repairs compact Perl capture and rendering. Before the
repair, public Get accepts a parser coderef but invocation records handler EOF for
`I.return(matches(")", /\)/))`; the braced twin returns1. Direct lowering of the
complete return succeeds, while the public source dump shows a truncated expression.
The authored recurrence is RED before the repair (14 of27 top-level checks fail).

BootstrapSpec::Core's four CHAIN patterns and `_parse_method_call_chain` used
literal-blind recursive parentheses. The grammar now recognizes the fluent head;
a shared prefix reader retains complete arguments using MethodExpr's existing
length-preserving helper-pattern view. It slices the original source, retains line
metadata and rejects unfinished lists rather than substituting a parameterless call.
Optional attached-if parentheses use that same view; brace collection remains separate.

The earlier empty-prefix attribution was wrong: that closure only reads optional
attached-if tails, and cannot explain plain return capture. The initial combined
dump/descriptor probe exits255 after printing source and gets no producer-exit
credit. An independent normal Get control reproduces native0/context failure.

An attached regex-condition recurrence exposed another concrete blocker. FlowRules
truncated the condition before lowering; the contract extractor and control/AST
brace locators also counted regex parentheses as nesting. Those if/elseif boundaries
now scan the existing helper-pattern view and retain exact source slices. Contract
callbacks still receive one authored match; no masked text becomes argument authority.
`inspect_spec_codegen.pl` now shows IF/ELSE with zero raw fallback/unresolved helpers
for the previously raw `when(matches(...))` control. Braced conditions with that regex
also failed before this repair; simple numeric conditions already worked.

`t/compact_fluent_literals.t` covers public bootstrap arguments, normal Get/context
and independently loaded emitted-source reuse. It includes lifecycle/action/blind/bare
callers, escaped strings, parenthesized/class regexes, division, multiline Unicode,
operand effects, true/false/elseif conditions and source-line malformed diagnostics.
The same authored example is consumed by Rust and Perl; predicate representations
remain true/false versus1/0. `t/generated_source_contract.t` includes this recurrence
for canonical selection. Full admission remains51.1-owned; no fresh-process/full-CI
claim follows from emitted packages loaded independently in one process.
Header53, outer-regex-brace54 and existing Rust escape decoding remain separate.

The following tables are dated September pre-repair observations, not current
Rust compact-call acceptance criteria.

## Current Rust header-suffix repair

SESSION-STARTUP-READING.53 made inline header parsing retain the unsupported suffix
already retained by body-line lifecycle parsing. Both paths call one narrow
retainer after lifecycle I. Other legacy Raw compatibility
keeps its previous behavior. Before repair, normal CLI accepts header `@unexpected`
and returns"ok", while its body-line twin fails compilation. The authored core test
is RED because the element after the header block is already the following regex,
not the required Raw suffix. Initial test compile failure is a harness correction,
not behavior RED; the initial runtime-output filter failure earns no complete proof.

A final normal CLI and authored core RED also reproduce multiline compact I.return
followed by `@unexpected` returning"ok". Compact CodeBlock source remains the marker
at its opening line while the Raw suffix is on its closing line. The shared retainer
now returns a typed Parse error with that actual line and complete unsupported text
when retained source cannot represent the closing-line span. Valid marker-only
provenance and serialized AST fields stay unchanged. Invalid compact multiline source
cannot reach AST reconstruction, compilation or emission; braced tails retain exact
Raw source for validation after AST JSON reconstruction.

Multiline braced I also exposed a direct validation blocker: the Raw suffix retains
its actual closing-line origin, but `check_raw_body_elements` compared it only with
the preceding block's opening line. Validation now derives that closing line from
the retained complete block source. Header/body and explicit/standalone twins reject
with the exact authored suffix and closing line after AST JSON reconstruction too.
No AST field, serialized format or unrelated Raw policy changes.

The current body loop already uses `consumed_line` to advance once; the old task's
unreachable-branch observation does not warrant a new mechanical cleanup.
`header_lifecycle_remainder.rs` in core/runtime covers retained bytes/lines, valid
same-line successors/comments, following rule origins, normal CLI rejection, restored
AST/compiled carriers and generated-plan execution. The included public multiline
example returns"header-tail" through the file CLI and runtime carriers. Full51.1
remains deferred; emitted source format is unchanged and no new independent emitted
crate/full-CI proof is claimed for this slice. Outer regex-brace54 stays separate.

The November 25 counterpart census under `JULIA-STARTUP-READING.2.19.2` used
the normal Rust binary from the canonical build. `Top:: /x/ @unexpected`
and its separate body-line twin both exited 0 with `null`. The corresponding
tail after an explicit lifecycle I exited 1. The baseline also accepted tails
after a multiline action, a standalone fluent call and a continued chain.

## Ordinary Rust member suffixes (SESSION-STARTUP-READING.97)

`parse_inline_body` and `parse_body_elements` share
`handle_unrecognized_remainder`. Once a physical line has produced a recognized
member, a failed next-element parse yields a typed `LinkedSpecError::Parse`
with the actual suffix line and text. Leading and trailing whitespace delimits
the diagnostic text, while internal whitespace and Unicode stay intact. The
existing I Raw carrier and compact multiline I diagnostic keep their contracts.
Legacy Raw before a recognized member and AST JSON validation stay compatible.

A standalone fluent chain passes remaining text back to the ordinary member
loop. The common scanner leaves a dot without a method name in the remainder.
This also catches an incomplete continuation following an action edge. A valid
next member or comment is still handled by the ordinary parser. The focused
core tests exercise both layouts, CRLF, closing-line positions, and same-line
siblings. The runtime file loader reports `SpecParseFailed` with the exact
detail. Both CLI source options exit 1 with the existing summary and empty
stdout for malformed source. The positive twin returns `"ok"` in all three.
Five authored test groups failed on the preimage. Selected integration suites
then passed 40 groups, including direct action source, fluent literal/spacing and
I Raw compatibility. The core parser unit filter passed 32. Both book examples
were run verbatim with the normal CLI and the public page rendered successfully.

## Compact calls and header suffixes

Before re-running these diagnostics after a source change, build the current CLI with
`bash tools/run_cargo_local.sh build --manifest-path rust/Cargo.toml --locked --offline -p linkedspec-runtime`.
The recorded September runs used the existing managed build against unchanged source.

Each case uses the same remaining grammar, `/x/ -> Done` followed by `Done: /[a-z]+/`,
with input `xhello`. The successful initialization controls establish that the action executes.

| Top rule initialization | Rust CLI | Perl public Get |
| --- | --- | --- |
| `I.return("ok")` | `"ok"` | `"ok"` |
| `I.return ("ok")` | compile failure | `"ok"` |
| `I.return\t("ok")` (actual tab) | compile failure | `"ok"` |
| `I { return ("ok") }` | `"ok"` | `"ok"` |
| `I.return(")")` | compile failure | `")"` |
| `I { return(")") }` | `")"` | `")"` |
| `I { out = "}"; return("ok") }` | `"ok"` | `"ok"` |
| `I { out = /}/; return("ok") }` | compile failure | null; handler compilation error |
| body-line `I { return("ok") } @unexpected` | compile failure | DSL validation failure |
| header-line `Top:: I { return("ok") } @unexpected` | `"ok"` | DSL validation failure |

Rust failures exit one with compile:error; successful Rust cases exit zero and report
compile:ok/invoke:ok. Perl subprocesses all exit zero; compilation, runtime result and
last_error are checked separately. Successful Perl cases have no exceptions or last_error.
The invalid suffixes report `Unsupported lifecycle block remainder` on both Perl layouts.

Source mechanisms in `rust/linkedspec-core/src/parser.rs`:

- `.52.1`: `parse_fluent_chain_with_remainder` (1313) reads the method name and
  checks for `(` immediately, before horizontal whitespace. It emits an empty call and
  leaves the actual arguments as a suffix. The lifecycle-I raw-suffix validator rejects
  them. The separate completeness scanner already skips whitespace.
- `.52.2`: `extract_paren_content_with_end` (1349) counts every parenthesis
  without quote or regex state. A `)` in the string ends extraction prematurely.
  The braced form reaches the independent expression parser with intact arguments.
- `.53`: `parse_inline_body` (263) breaks on an unrecognized suffix without
  retaining it. `parse_body_elements` (373) retains such a suffix after lifecycle I
  as Raw, and `check_raw_body_elements` in `rust/linkedspec-core/src/validation.rs` (1058) rejects it.
  Header/body equivalence therefore fails before complete compilation. The neighboring
  `advanced && !consumed_line` branch is unreachable after setting consumed_line true;
  `.53` owns reviewing that line-advancement cleanup without inventing a runtime outcome.

These controls do not establish complete fluent, comment, legacy Raw, or other-backend
behavior. `call_spec_handler_subst` independently lowers both quoted-parenthesis and
spaced return forms correctly; their Perl runtime controls also succeed.

```bash
bash tools/project_data_run.sh env PYTHONDONTWRITEBYTECODE=1 python3 - <<'BODY_SOURCE_DETAILS'
import subprocess,json
actions=['out = /}/; return("ok")','out = /x/; return("ok")','return(")")','return ("ok")']
for action in actions:
 p=subprocess.run(['perl','-Iperl','-MLinkedSpec','-e','print LinkedSpec::call_spec_handler_subst("Top",$ARGV[0]);',action],capture_output=True,text=True,timeout=30)
 print(json.dumps({'action':action,'exit':p.returncode,'lowered':p.stdout,'stderr':p.stderr}),flush=True)
BODY_SOURCE_DETAILS
```

```bash
bash tools/project_data_run.sh env PYTHONDONTWRITEBYTECODE=1 python3 - <<'RUST_BODY_BOUNDARIES'
import subprocess,json
perl_program=r'''use JSON::PP; my $s=$ARGV[0]; my %ctx; my $p=eval { LinkedSpec::Get(\$s,runtime_ctx_ref=>\%ctx) }; my $ce="$@"; my $in="xhello"; my $v; my $ie=""; if(ref($p) eq "CODE") {$v=eval {$p->(\$in)};$ie="$@"} print JSON::PP->new->canonical->allow_nonref->encode({compiled=>ref($p) eq "CODE" ? 1:0,value=>$v,compile_exception=>$ce,invoke_exception=>$ie,last_error=>$ctx{last_error}}),"\n";'''
cases=[
 ('compact_plain','Top::\n I.return("ok")\n'),
 ('compact_space','Top::\n I.return ("ok")\n'),
 ('compact_tab','Top::\n I.return\t("ok")\n'),
 ('braced_space','Top::\n I { return ("ok") }\n'),
 ('compact_quoted_close','Top::\n I.return(")")\n'),
 ('braced_quoted_close','Top::\n I { return(")") }\n'),
 ('braced_quoted_brace','Top::\n I { out = "}"; return("ok") }\n'),
 ('braced_regex_brace','Top::\n I { out = /}/; return("ok") }\n'),
 ('body_invalid_suffix','Top::\n I { return("ok") } @unexpected\n'),
 ('header_invalid_suffix','Top:: I { return("ok") } @unexpected\n'),
]
for name,prefix in cases:
 source=prefix+' /x/ -> Done\nDone:\n /[a-z]+/\n'
 row={'case':name,'source':source}
 for route,args in [('rust',['rust/target/debug/linkedspec-rust','--inline-spec',source,'--input','xhello','--trace','low']),('perl',['perl','-Iperl','-MLinkedSpec','-e',perl_program,source])]:
  try:
   p=subprocess.run(args,capture_output=True,text=True,timeout=30)
   row[route]={'exit':p.returncode,'stdout':p.stdout,'stderr':p.stderr}
  except subprocess.TimeoutExpired as e:
   row[route]={'timeout_seconds':30,'stdout':str(e.stdout),'stderr':str(e.stderr)}
 print(json.dumps(row),flush=True)
RUST_BODY_BOUNDARIES
```

## Current Perl outer regex-brace repair

SESSION-STARTUP-READING.54.1 repairs the shared bootstrap brace-token path. The
public bootstrap/Get control first reproduces a truncated ICODE payload and a
`rule_handler_compile` failure for `matches("}", /}/)`; quoted-pattern and /x/
controls return1. Authored native/emitted assertions are RED before repair. The
initial probe's q-brace delimiter and the first test's uncaught emitter exception
are harness failures, not complete baseline proof; the first two cases still
show exact capture and runtime failure, with the baseline file abort disclosed.

Core's CURLY_BRACE scanner now recognizes slash candidates and comments while
keeping existing open/close indices. `_next_rule_brace_token` uses operand context,
the established MethodExpr slash-call decision and literal-end reader to skip a
complete regex. Division calls stay structural, not swallowed into a later pattern. Quote-like
word boundaries exclude variable sigils and namespace suffixes: single divisions
through `$m` and `$qr` before a later regex are actual RED before that guard.
Paired divisions can mask the wrong slash pairing, so each variable is tested alone. A separate
existing Validation whitespace branch also misclassifies sigiled variable division,
even with quoted-pattern controls; a narrow completed-variable exclusion fixes that
blocking compatibility case. Numeric calls before closing braces or new statements
need a real operand terminator: a later rule regex or quoted slash cannot end their
candidate pattern. Existing final-call/full-source regex-first controls distinguish
both choices without weakening the shared MethodExpr closing-brace safeguard.
Quoted token alternatives retain escapes and multiline text. Payloads and metadata
always slice original source. Action, lifecycle, standalone, blind and recursive
curly handlers share this token path. The separate bare-edge block regex previously
captured a whole literal-blind block; it now recognizes its head and reads the same
balanced tokens, preserving targets, opening lines and its closing-line remainder
restriction. No public/serialized format or dependency changes.

`t/regex_brace_rule_blocks.t` exercises normal Get and independently loaded emitted
reuse across the actual block callers, nested bodies, pattern bindings, quantifiers,
classes/escaped slashes, false predicates and division. It locks all explicit marker
source/line metadata, Unicode/CRLF, quotes/comments and malformed structured rejection.
The shared authored example also runs in a fresh Perl process using emitted source
passed over stdin, without a generated file. `t/generated_source_contract.t` includes
this recurrence in its existing canonical selection. Direct standalone and compact
fluent compatibility remain selected; full51.1/parity54.3 stay deferred.

This repair does not admit Rust54.2 or the distinct optional attached-tail scanner9;
those owners retain their own acceptance. The following outer-collection observations
are the dated pre-repair baseline, not current Perl acceptance criteria.

## Rust ordinary repair and compound intake (54.2.1)

SESSION-STARTUP-READING.54.2.1 shares a private rule_block lexical scanner between
capture and brace-depth validation. Quoted escapes and complete regex operands
are skipped before structural braces; existing expression slash-call lookahead
preserves numeric calls. The compact-argument path reuses the same delimited readers.
SourceLines retains borrowed complete source plus line offsets, so multiline state
and lookahead do not require joining the remaining file at every block. Capture
slices original text and derives its closing-line cursor without changing public
AST fields or serialized formats. Independent legacy/programmatic code validation
uses the same literal rules, not an inference from successful source parsing.

Core7 authored groups are RED before repair: truncated lifecycle/edge/nested payload,
lost multiline quote state, incorrect independent brace counts and missing-close
diagnostics. That failed Cargo invocation stops before running runtime tests. After
repair, core7/runtime5 pass for actual callers, LF/CRLF/Unicode source origins,
numeric calls, exact normal/restored/generated-plan values, the shared public file
example and genuine missing closes. Initial tests assumed unsupported infix `8 / 2`
and same-line bare-edge regex followers; public controls preserve those existing
restrictions. They are test assumptions, not new language admissions. The independently
compiled emitted example/reuse passes1 group; source-fidelity8, compact10 and header9
direct compatibility pass27. Book rendering and package-scoped formatting pass.

At54.2.1 the parent54.2 stayed open for next54.2.2. This complete flat action was
accepted by public `CodeBlock::parse`, but outer capture truncated it:

```text
Top::
 I { a = /(8, 2)
 pattern = /}/; return([a, matches("}", pattern)]) }
 /x/
```

Normal CLI exits1; the /x/ pattern/subject twin exits0 with `[4,true]`, and the genuine
multiline grouped pattern `rx = /(8, 2) }` newline `text/; return(7)` exits0 with7.
An independent complete-expression probe returns `inner_ok=true`; public parse
capture retains only `a = /(8, 2)` newline `pattern = /`, and validation identifies
the remaining `/; return(...)` at line3. A newline-only call is speculative in the
expression parser until its complete continuation succeeds; the outer scanner's
single slash lookahead cannot reproduce that retry. Reuse the established regex-first
continuation contract in54.2.2, keep malformed balance rejection, and lock native,
restored/generated/CLI recurrence before parent completion. A semicolon after the
division call is the tested current workaround. This is product work, not deferred
artifact or historical maintenance. These are dated intake observations; the repair follows.

## Current compound repair (54.2.2)

`BlockBoundarySearch` retains regex-first lexical capture and enumerates only alternative
parenthesized-slash boundaries. It shares visited scanner states and end positions on the heap.
The rule parser accepts an alternative only when the complete body parses and the existing
rule-item grammar recognizes its closing-line continuation. Total failure keeps the original
boundary and diagnostics. SourceLines still borrows exact source and physical line offsets.

Nested `CodeBlock::parse` had a second literal-blind boundary in `matching_closing_brace`:
the first compound test is RED there even though its flat body is accepted. Expression parsing
now retains alternative brace ends alongside the existing newline slash-call choices. Complete
statement retries keep dependent choices together; two ambiguous bodies in one when/otherwise
statement require both choices. Defaults remain regex-first, single existing alternatives keep
their discovery order, and exhausted suffixes remain memoized. Normal statements allocate no
alternative queue/set storage. Public AST fields, emitted formats and helper syntax stay unchanged.

Contextual argument reconstruction must copy the selected choices into its temporary Parser.
Its targeted RED otherwise replaces a correct eager block with truncated default provenance.
The regression checks complete body/source metadata and Unicode character spans, with normal
eager-argument execution covered separately.

Independent balance validation uses complete body parsing only when lexical balance is uncertain.
It preserves authored outer-brace checking and legacy interior-code carriers. A separate authored
negative is RED for legacy `code = "}{"`, `source = "I"`: validation returned success from a zero
net count although expression parsing rejected it. The scanner now retains negative prefix depth,
so a later opening cannot cancel an earlier unmatched close. Genuine missing outer closes and
malformed compound bodies retain rejection through normal compilation and CLI execution.

Authored core intake records four failures (capture, provenance, independent validation and nested
parsing); Cargo stops before the runtime file. The prefix-balance control adds its own observed RED.
Final core14/runtime10, direct27 and expression controls5 PASS, including exact LF/CRLF/Unicode
payloads/origins, contextual projection, all actual block callers, both dependent nested choices,
32 preceding calls, genuine grouped-pattern values and the shared file example. Independent emitted1
compiles flat/eager modules with distinct[4,true]/[3,true] values and reuse. No broader
backend/full51.1/54.3 admission is inferred. The next product dependency is Dart2.2.2 outer/balance
repair; its grouped action parser is already partially repaired by the recorded44-test leaf.

## Historical outer regex-brace collection

To isolate the accepted regex helper surface from the initial raw regex assignment,
three explicit lifecycle-I `return(matches(...))` cases use the same grammar/input:

| Expression | Rust value/outcome | Perl value/outcome |
| --- | --- | --- |
| `matches("}", "}")` | true | 1 |
| `matches("}", /}/)` | compilation fails, exit one | null; `rule_handler_compile`, `Top`, `_default` |
| `matches("x", /x/)` | true | 1 |

The Perl failure still returns a parser coderef before invocation; subprocess exit zero
does not imply successful handler construction. The controls' true/1 values are recorded
as observed and do not open a separate representation investigation.

Direct `LinkedSpec::BootstrapSpec::run_bootstrap_parse` with the diagnostic secondary
parser suppressed returns `ok=1`, no error, and position 67 for all three sources.
The regex-brace case's ICODE payload is only ` return(matches("}", /`, and its retained
source ends `I { return(matches("}", /}`. Both controls retain their complete payloads.
`perl/LinkedSpec/BootstrapSpec/Core.pm::_build_curly_brace_rule` (1079) provides brace and quoted-string
alternatives without a regex alternative; `_build_non_action_code_block_rule` (734)
stops on that closing-brace token. `.54.1` owns this concrete bootstrap repair.

Rust's `scan_line_for_braces_chars` (1272) similarly tracks quotes and braces but
no regex state. Its collector ends inside `/}/`; `rust/linkedspec-core/src/validation.rs::brace_depth_delta`
(1081) also omits regex state. `.54.2` owns collection and validation together.
The inner expression parser is a separate boundary and cannot restore truncated outer
source. Existing `.9` concerns a different Perl attached-tail scanner; neither owner
is closed by documenting the other.

The attempted parser_source_ref collection in the native matches command produced no
source snippets, so it supplies no emitted-source evidence. The direct bootstrap dump
and inspected scanner owners establish truncation; no generated source execution is claimed.

```bash
bash tools/project_data_run.sh env PYTHONDONTWRITEBYTECODE=1 python3 - <<'MATCH_REGEX_BRACES'
import subprocess,json
perl_program=r'''use JSON::PP; my $s=$ARGV[0];my %ctx;my $src="";my $p=eval {LinkedSpec::Get(\$s,runtime_ctx_ref=>\%ctx,parser_source_ref=>\$src)};my $ce="$@";my $in="xhello";my $v;my $ie="";if(ref($p) eq "CODE"){$v=eval{$p->(\$in)};$ie="$@"}my @lines=split /\n/,$src;my @snips;for(my $i=0;$i<@lines;$i++){if($lines[$i]=~/matches|__ls_match|return\s+/){push @snips,{line=>$i+1,text=>$lines[$i]}}}print JSON::PP->new->canonical->allow_nonref->encode({compiled=>ref($p)eq"CODE"?1:0,value=>$v,compile_exception=>$ce,invoke_exception=>$ie,last_error=>$ctx{last_error},source_snippets=>\@snips}),"\n";'''
for expr in ['matches("}", "}")','matches("}", /}/)','matches("x", /x/)']:
 source='Top::\n I { return('+expr+') }\n /x/ -> Done\nDone:\n /[a-z]+/\n'
 row={'expression':expr,'source':source}
 for route,args in [('rust',['rust/target/debug/linkedspec-rust','--inline-spec',source,'--input','xhello','--trace','low']),('perl',['perl','-Iperl','-MLinkedSpec','-e',perl_program,source])]:
  try:
   p=subprocess.run(args,capture_output=True,text=True,timeout=30)
   row[route]={'exit':p.returncode,'stdout':p.stdout,'stderr':p.stderr}
  except subprocess.TimeoutExpired as e:row[route]={'timeout_seconds':30}
 print(json.dumps(row),flush=True)
MATCH_REGEX_BRACES
```

```bash
bash tools/project_data_run.sh env PYTHONDONTWRITEBYTECODE=1 python3 - <<'BOOTSTRAP_BRACE_OWNER'
import subprocess,json
program=r'''use JSON::PP; use LinkedSpec::BootstrapSpec; local $LinkedSpec::BootstrapSpec::SPEC_SPEC_BUILDING=1; my $s=$ARGV[0]; my ($ok,$v,$err)=LinkedSpec::BootstrapSpec::run_bootstrap_parse(\$s); print JSON::PP->new->canonical->allow_nonref->encode({ok=>$ok,value=>$v,error=>$err,position=>pos($s)}),"\n";'''
for expr in ['matches("}", "}")','matches("}", /}/)','matches("x", /x/)']:
 source='Top::\n I { return('+expr+') }\n /x/ -> Done\nDone:\n /[a-z]+/\n'
 p=subprocess.run(['perl','-Iperl','-MLinkedSpec','-e',program,source],capture_output=True,text=True,timeout=30)
 print(json.dumps({'expression':expr,'source':source,'exit':p.returncode,'stdout':p.stdout,'stderr':p.stderr}),flush=True)
BOOTSTRAP_BRACE_OWNER
```

Additional validation and Perl scanner reads are diagnostic coverage only, not completion
credit for queued Rust validation reading. `.54.3` owns eventual cross-backend/public
recurrence after the two repairs. No Dart/Julia/Lua outcome is inferred.

Related: [[standalone-lifecycle-block-audit]], [[bootstrap-conditional-regex-delimiters]],
[[rust-header-rest-action-edge-spacing]], [[rust-action-parser-boundary-defects]].
