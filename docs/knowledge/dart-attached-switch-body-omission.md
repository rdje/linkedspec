---
id: dart-attached-switch-body-omission
title: Dart attached switches can omit body statements and overwrite an earlier default
answers:
  - "can Dart attached switch silently discard a trailing statement"
  - "why does Dart switch lose unknown helper diagnostics after a case"
  - "does Dart reject duplicate default blocks"
  - "which task owns Dart attached switch body validation"
date: 2026-11-20
status: contract intake complete; implementation pending under DART-STARTUP-READING.2.1.2
tags: [dart, actionir, switch, validation, diagnostics, startup, defect]
evidence: "DART-STARTUP-READING.1.3 reads the parser and resolver, then probes their public APIs and native/SpecFile-reconstructed execution. The full body retains two statements, but extracted cases/default omit trailing non-branches or replace the earlier default. Resolution and execution prefer the extracted branches. Five controlled cases reproduce the behavior; no other backend or emitted-carrier result is claimed."
reverify: "perl tools/check_attached_switch_reference.pl && bash tools/run_dart_project_data.sh run dart/tool/check_attached_switch_contract.dart (Dart exits1 with16 known gaps until2.1.2)."
---

# Attached-switch body omission

## Complete-body contract intake, November20

`DART-STARTUP-READING.2.1.1` freezes authored input and independent expected
results in `dart/test/fixtures/attached_switch_contract.json`. The Dart producer
`dart/tool/check_attached_switch_contract.dart` compares the complete expectation,
including diagnostics, offsets and ordinary compilation/execution. It is an
explicitly RED intake tool, not a passing conformance test or generated snapshot.
The next implementation leaf must turn it GREEN and add carrier/side-effect proof.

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
The Dart tool currently reports16 gaps: lost statements/dependencies, marker/mixed
execution, and missing structural rejection. Ten controls already pass. This
is baseline diagnosis, not implemented repair or whole-backend verification.
No fresh reconstructed/generated/emitted Dart proof is claimed by this intake.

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
malformed `case()` / `default(1)` can silently return0. Those are peer defects,
not normative acceptance. `DART-STARTUP-READING.2.1.3` owns their product repair
after2.1.2; reproduction is the fixture plus public facade/normal recipe above.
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
