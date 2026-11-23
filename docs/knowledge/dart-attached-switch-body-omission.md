---
id: dart-attached-switch-body-omission
title: Dart attached switches retain complete bodies and reject malformed branches
answers:
  - "can Dart attached switch silently discard a trailing statement"
  - "why does Dart switch lose unknown helper diagnostics after a case"
  - "does Dart reject duplicate default blocks"
  - "which task owns Dart attached switch body validation"
date: 2026-11-20
status: repaired under DART-STARTUP-READING.2.1.2; focused checks passing
tags: [dart, actionir, switch, validation, diagnostics, startup, defect]
evidence: "DART-STARTUP-READING.2.1.2 replaces partial branch authority with complete-body parsing/resolution/execution. The authored26-case oracle is GREEN after16 RED gaps; focused52 regression/control groups pass with source spans, normal/reconstructed/generated/CLI/emitted and effect/deferred/return controls. Broad admission remains deferred; historical intake evidence follows below."
reverify: "bash tools/run_dart_project_data.sh run dart/tool/check_attached_switch_contract.dart && (cd dart && bash ../tools/run_dart_project_data.sh test test/attached_switch_body_test.dart test/action_ast_parser_test.dart test/action_contracts_test.dart)"
---

# Attached-switch body omission

## Implemented repair, November20

DART-STARTUP-READING.2.1.2 makes the complete retained body authoritative. The
internal `attached_switch_body.dart` view groups attached and plain marker bodies,
keeps ordinary statement nodes and their authored metadata, and ignores nested
marker-switch branch labels when grouping the enclosing switch. Parser extraction
now derives descriptive cases/default from that same typed body. Duplicate defaults,
malformed branch arity and unfinished nested marker switches produce structural
errors before execution; caller-constructed bodies are also checked by dependency
resolution and by runtime before evaluating the selector.

The initial switch26 replay is RED with16 gaps. The first repair exposed five
additional failures hidden by the old projection: adjacent `case/default` blocks
were retained as Raw text in the full body, while the separate brace scanner had
reparsed their branches successfully. `_splitTopLevelStatements` now recognizes
case/default after a completed brace beside its existing if-family continuations.
The frozen oracle then passes all26 cases. This was an implementation dependency,
fixed in this leaf, not a separate cleanup diversion. The intermediate working
tree was not retained; its five-gap observation is not a replayable historical
snapshot.

The resolver visits the original body exactly once instead of the projection;
callable literals remain deferred. Statement and value-block execution share the
same complete-body dispatcher and existing statement evaluators. It evaluates the
selector once, evaluates case matches lazily in order with preceding ordinary
effects intact, runs only the first matching branch, and uses the single default
as fallback. A default before later cases waits until the last case has been
considered; subsequent ordinary statements retain their order. Legacy caller IR
with only cases/default and no complete body keeps its existing execution path.
No AST or generated format fields are added. The distinct marker-outer attached-case
selection and existing value-return composition limitations remain with2.9; see
`docs/knowledge/dart-mixed-control-value-block-gap.md`.

Focused proof:48 tests (35 new regression groups plus13 parser/contracts), four
selected existing runtime control tests, and the final35-group rerun after two
sharper assertions pass. Controls cover native and SpecFile-JSON reconstruction,
generated plans, exact diagnostic offsets, typed reached-unknown-helper errors,
selector/ordinary/match effects, empty/default/first-match and nested controls,
local versus rule returns, inert callable dependencies and contextual final blocks.
Misleading caller projections cannot replace the body; duplicate caller bodies
fail before a missing selector helper can execute. The normal file CLI returns8,
its duplicate-default input rejects, and two independently loaded emitted modules
return `[8,42,8,42]` on reuse. Generated-plan errors retain their existing generated
wrapper around the runtime detail. Analysis passes. Broad verification remains
owned by deferred startup51.1/54.3; this is focused implementation proof only.

## Complete-body contract intake, November20

`DART-STARTUP-READING.2.1.1` freezes authored input and independent expected
results in `dart/test/fixtures/attached_switch_contract.json`. The Dart producer
`dart/tool/check_attached_switch_contract.dart` compares the complete expectation,
including diagnostics, offsets and ordinary compilation/execution. It began as an
explicitly RED intake tool;2.1.2 makes it GREEN and adds the carrier/side-effect
regressions described above. It is an authored oracle, not a generated snapshot.

The existing normative contract is `USER_GUIDE.md`'s outer attached-switch and
mixed per-branch carrier discussion, plus formal grammar section7.6/9. The public
Perl lowering facade and normal `Get` probes settle ordinary statement placement:

- Preserve leading, interleaved and trailing ordinary statements in source order.
  They execute outside an attached branch's braces; inside a plain marker branch,
  they belong to that branch until its closing marker or next branch.
- Preserve plain marker, attached and mixed branches, explicit/implicit endcase,
  nested switches, empty switches, early returns and first matching case. A single
  default is fallback even when authored before an attached case. Evaluate the
  selector once; unselected branch bodies stay lazy.
- Resolve all authored statement dependencies, including unknown helpers after
  attached branches and inside unselected branches. Dependency diagnostics do not
  by themselves imply eager execution or a new global compile-rejection policy.
  Preserve deferred callable-body handling separately.
- Reject duplicate defaults with `duplicate_switch_default` on the complete second
  default expression. Reject malformed `case()` / `default(1)` headers with
  `invalid_switch_branch` on that header. These are `ActionParseException` errors
  at `action_parse`, with authored Unicode-scalar half-open offsets. Existing
  `ActionContractDiagnostic` offsets retain their AST UTF-16 convention; the
  fixture names both units explicitly and includes supplementary Unicode controls.
  Reached unknown helpers must still raise Dart's existing typed runtime error;
  Perl's unsupported-helper sentinel is not an oracle for that error policy.

`perl tools/check_attached_switch_reference.pl` passes107 assertions over the
authored26-case fixture: independent offset slicing, public Perl lowering,
execution of valid lowered actions and retained unsupported-helper sentinels.
At c36e795ab the Dart tool reported16 gaps: lost statements/dependencies, marker/mixed
execution, and missing structural rejection. Ten controls passed. That
intake was baseline diagnosis; it claimed no reconstructed/generated/emitted
repair proof. The implemented repair and its limits are recorded separately above.

The corrected normal Perl probe used the following recipe over the16 original
body inputs represented by fixture rows `case` through `nested`:

```perl
my $spec = "Top::\n /x/ -> Top { result = 0; $action; return(result) }\n";
my %ctx;
my $parser = LinkedSpec::Get(\$spec, runtime_ctx_ref => \%ctx);
my $input = 'x';
my $value = $parser->(\$input);
```

The first diagnostic attempt incorrectly kept `local $/` in scope while calling
`Get`; its uniform zero results are discarded. Scope slurping only around input
loading, as the retained reference producer does. `dump_parser_source` is a
terminal diagnostic surface, not a normal execution comparison.

Normal Perl returns7 for case/leading/interleaved/marker/mixed/nested controls,
8 for trailing assignment and0
for the empty body. Unknown helper lowering retains an unsupported sentinel;
this does not establish successful helper execution. Duplicate-default probes
produce `runtime_handler` errors with host-shaped residual default text, while
malformed `case()` / `default(1)` can silently return0. Those were peer defects,
not normative acceptance. `DART-STARTUP-READING.2.1.3` now rejects those headers and
duplicate defaults before lowering/emission; current proof is in
`docs/knowledge/perl-actionir-ast-switch-control-lowering.md`. The separate callable
literal branch gap is owned by2.1.4 next; see `docs/knowledge/perl-switch-callable-literal-gap.md`.
Existing Julia counterparts remain with `JULIA-STARTUP-READING.2.2.1/.2`.

The following September observations remain historical, with their original
reconstructed-route evidence and recipe; line numbers are dated coordinates.

The parser keeps two representations: the complete typed body and an extracted
case list plus one default. In `dart/lib/src/action/action_parser.dart:564`,
`_parseSwitchBranches` stops when no following top-level brace is found, skips
unrecognized branch expressions, and assigns `defaultCase = expr` each time.
It does not require the extracted branches to cover the complete body.

At `dart/lib/src/action/action_contracts.dart:969`, the resolver visits the
extracted cases/default whenever either exists; the complete body is visited
only when neither exists. Consequently a trailing call can remain visible in
`body.statements` but disappear from contract diagnostics. This is separate
from intentional deferred callable-body handling.

Runtime statement selection at `dart/lib/src/runtime/interpreter.dart:1831`
and `_selectSwitchBody` at line 2667 use those extracted branches. Native and
SpecFile-JSON reconstruction therefore reproduce the omission. These are
bounded diagnostic source reads outside the .1.3 reading group, not whole-file
runtime reading credit. The selected 45 existing tests pass despite this gap.

The probe initializes `result = 0`, executes `switch(1)`, then returns result:

| Switch body | Resolver diagnostics | Native / reconstructed outcome |
| --- | --- | --- |
| `case(1) { result = 7 }` | none | 7 / 7 |
| `mystery_probe(1)` | `unknown_helper` | 0 / 0 |
| `case(1) { result = 7 }; mystery_probe(1)` | none | 7 / 7 |
| `default() { mystery_probe(1) }; default() { result = 9 }` | none | 9 / 9 |
| `default() { result = 9 }; default() { mystery_probe(1) }` | `unknown_helper` | both throw `unknown_helper` |

All five compile. Compilation acceptance alone is not proof of an empty
contract-diagnostic list: the second and fifth rows explicitly retain the
unknown-helper diagnostic. The issue is the lost authored content and its
inconsistent visibility, not a claim that every unknown helper must fail at
compile time. The semicolon is an existing statement separator in these API
probes. No valid-switch behavior change is proposed by this finding.

`DART-STARTUP-READING.2.1.1` will resolve complete body validation and duplicate
default diagnostics against the normative control contract and Perl reference.
`.2.1.2` owns implementation and supported-carrier proof after that resolution.
Both remain behind startup `.3/.4/.5`. No fix, emitted execution or cross-backend
conclusion is claimed here; the book's current limitation points to this owner.

## Reproduce the observed state

All generated inputs and logs stay under the repository's managed scratch tree.
This reproduces observations, not acceptance tests for the eventual repair.

```sh
bash tools/project_data_run.sh python3 - <<'DART_SWITCH_PROBE'
from pathlib import Path
scratch = Path('.linkedspec-data/scratch')
scratch.mkdir(parents=True, exist_ok=True)
(scratch / 'dart13-switch-runtime.dart').write_text("import 'dart:convert';\nimport '../../dart/lib/linkedspec_dart.dart';\nvoid main() {\n  for (final body in [\n    'case(1) { result = 7 }',\n    'mystery_probe(1)',\n    'case(1) { result = 7 }; mystery_probe(1)',\n    'default() { mystery_probe(1) }; default() { result = 9 }',\n    'default() { result = 9 }; default() { mystery_probe(1) }',\n  ]) {\n    final action = 'switch(1) { $body }';\n    final ast = parseActionExpression(action) as ActionControlSwitchExpr;\n    final resolution = resolveActionExpressionContracts(ast);\n    final source = 'Top::\\n E { result = 0\\n$action\\nreturn(result) }\\n';\n    final row = <String,Object?>{\n      'action': action,\n      'body_statements': ast.body!.statements.length,\n      'case_count': ast.cases.length,\n      'default_source': ast.defaultCase?.source,\n      'diagnostics': resolution.diagnostics.map((d) => d.code).toList(),\n    };\n    try {\n      final spec = parseSpec(source);\n      final compiled = compileSpec(spec);\n      row['compile'] = 'accepted';\n      try { row['native_value'] = LinkedSpecRuntimeEngine(compiled).parse('').value; }\n      catch(e) { row['native_error'] = e.toString(); }\n      try { row['reconstructed_value'] = LinkedSpecRuntimeEngine(compileSpec(SpecFile.fromJson(spec.toJson()))).parse('').value; }\n      catch(e) { row['reconstructed_error'] = e.toString(); }\n    } catch(e) { row['compile_error'] = e.toString(); }\n    print(jsonEncode(row));\n  }\n}\n")
DART_SWITCH_PROBE
(cd dart && bash ../tools/run_dart_project_data.sh run ../.linkedspec-data/scratch/dart13-switch-runtime.dart)
```

Related: [[dart-actionir-contract-resolver]], [[dart-actionir-ast-parser]],
[[dart-marker-switch-chain-selection]], [[dart-runtime-value-control-tree-helpers]].

## November23 — mixed-control repair implemented

DART-STARTUP-READING.2.9.1 now preserves local return/sibling selection in
marker value ranges and selects attached/plain marker-switch branches with
first-match/fallback semantics. Eager control operands keep value ownership.
Focused native/restored/plan/fresh-emitted proof passes; canonical/public2.9.2
remains deferred. [[dart-mixed-control-value-block-gap]] retains current scope,
authored sources, exact recipes and the separately owned Perl2.9.3 gaps.
