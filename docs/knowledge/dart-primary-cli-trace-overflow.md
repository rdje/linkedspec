---
id: dart-primary-cli-trace-overflow
title: Dart resolves numeric trace thresholds before trace-file mutation
answers:
  - why can a large Dart CLI trace level throw StateError
  - does Dart validate trace integer range before resetting the file
  - which task owns Dart numeric trace overflow
  - how can I reproduce Dart trace reset before a configuration failure
date: 2026-11-20
status: repaired under DART-STARTUP-READING.2.3; focused checks passing
tags: [dart, cli, trace, validation, defects, startup]
evidence: "Pre-repair b48863d5c reproduces six failures: adjacent signed overflow, long signed values and default/POSIX process exits255. ADR0024 and four exact Perl reference controls resolve threshold semantics. Repair passes36 focused Dart tests, changed-file analysis and four selected shared CLI cases in each option environment; full CI remains deferred."
reverify:
  - "cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 test/primary_cli_trace_levels_test.dart test/primary_cli_test.dart"
  - "Run the bounded Perl reference recipe below; the original diagnostic probe remains historical."

---

# Trace validation and reset ordering

## Current repair — November20

ADR0024 defines decimal levels by thresholds, without a signed-64-bit range
restriction. Four reference controls below agree: the positive endpoint and its
successor emit exactly debug bytes, and the negative endpoint and predecessor
emit exactly none bytes, with result `"trace"`, exit0 and empty stderr.

`_parseTraceLevel` validates once in argument parsing, uses arbitrary-precision
decimal conversion and retains only the observable0..500 threshold. Invalid text
returns usage2 before a selected file is touched. `_CanonicalTrace.create` uses
that resolved value; it no longer converts text after resetting the file. Named
aliases, silent valid reset, routing and help/error ordering remain unchanged.
There is no new shared protocol, CLI option or native trace-emitter change.

The authored `dart/test/primary_cli_trace_levels_test.dart` reproduces six RED
cases on b48863d5c, including uncaught process exit255. Its25 tests plus the existing
primary11 now pass36. They cover signed endpoints/overflow,1000-character signed
and leading-zero levels, every threshold boundary, aliases, malformed values,
help/file preservation, and file-source/input/phase failures in fresh default and
POSIX processes. Four unchanged shared cases also pass in both environments:
`trace_stdout_numeric_250`, `trace_mirror_low_reset`, `trace_route_low_append`, and
`trace_stdout_file_without_reset`. Changed-file analysis passes. Full CI and
other-backend range behavior are not inferred; startup51.1 retains full verification.

Run the actual bounded Perl reference producer from the repository root:

```bash
bash tools/project_data_run.sh python3 - <<'TRACE_REFERENCE'
import subprocess, tempfile, pathlib
source='Top::\n /x/ -> Done { return("trace") }\n\nDone::\n /x/\n'
with tempfile.TemporaryDirectory(prefix='dart-trace-reference-') as scratch:
    path=pathlib.Path(scratch)/'trace.log'
    for level,alias in [('9223372036854775807','debug'),('9223372036854775808','debug'),
                        ('-9223372036854775808','none'),('-9223372036854775809','none')]:
        rows=[]
        for value in (level,alias):
            path.write_text('sentinel\n')
            p=subprocess.run(['perl','bin/linkedspec','--inline-spec',source,'--input','x',
                              '--trace',value,'--trace-file',str(path),'--trace-reset'],capture_output=True)
            rows.append((p.returncode,p.stdout,p.stderr,path.read_bytes()))
        assert rows[0]==rows[1], (level,rows)
        assert rows[0][0:3]==(0,b'"trace"\n',b'')
        print(level,'equals',alias,'with exit0, clean channels and exact routed bytes')
TRACE_REFERENCE
```

The selected byte-compatibility producer (run from the repository root) is:

```bash
bash tools/project_data_run.sh perl tools/run_cli_conformance.pl --case trace_stdout_numeric_250 --case trace_mirror_low_reset --case trace_route_low_append --case trace_stdout_file_without_reset --display-command 'dart run bin/linkedspec_dart.dart' -- bash '{{REPO_ROOT}}/tools/run_dart_project_data.sh' '--packages={{REPO_ROOT}}/dart/.dart_tool/package_config.json' '{{REPO_ROOT}}/dart/bin/linkedspec_dart.dart'
# Repeat with `env POSIXLY_CORRECT=1` between project_data_run.sh and perl.
```

## Historical September9 diagnosis (before repair)


The callable adapter `runLinkedSpecDartPrimaryCli` lives in
`dart/lib/src/cli/primary_cli.dart`; it is not exported by the package facade.
The reproduction imports that adapter directly, as its existing tests do.

`_validTraceLevel` accepts any decimal matching `^-?\d+$`, but
`_traceLevelNumber` subsequently uses `int.tryParse`. If conversion returns
null, it falls through the named-alias switch and throws `StateError`.
`_CanonicalTrace.create` resets the selected file before that conversion;
its `FileSystemException` catch covers the reset, not this host state error.
The adapter calls trace construction before its compilation/invocation handlers.
Source locations: validation at line 436, conversion at 453, construction at
482, reset at 495 and conversion call at 502; the adapter enters it at 140.

| Trace level | Observed adapter result | Trace file after reset request |
| --- | --- | --- |
| `0` | exit 0, result `"trace"` | empty |
| `100` | exit 0, result `"trace"` | low phase records |
| `9223372036854775807` | exit 0, result `"trace"` | records through debug threshold |
| `9223372036854775808` | `StateError`; no command-output object | empty |
| `-9223372036854775808` | exit 0, result `"trace"` | empty |
| `-9223372036854775809` | `StateError`; no command-output object | empty |
| `invalid` | usage exit 2 | original `sentinel\n` preserved |

This is a validation/order defect even before choosing portable overflow
semantics. ADR 0024 and the neutral CLI manifest own the shared numeric
contract; the repair must reconcile reference behavior and resolve bounded
rejection versus threshold normalization there. No new numeric contract is
invented by this finding. No process exit status, emitted carrier or
other-backend overflow behavior is inferred from these adapter calls.

`DART-STARTUP-READING.2.3` owns validation before file mutation, signed boundary
and invalid controls, API/process proof and any necessary shared follow-up.
At intake implementation remained gated by startup `.3/.4/.5`. Those prerequisites
are satisfied for the current repair above; valid silent reset remains intact. Historical shared-suite success is narrower than total
argument coverage; see [[dart-canonical-primary-cli-trace]].

The script resets only its own sentinel under the project-managed scratch
directory. Run from the repository root. Each output line is one JSON record;
the large integers remain exact strings in the `level` field.

```bash
bash tools/project_data_run.sh python3 - <<'DART_TRACE_LEVEL_PROBE'
from pathlib import Path
Path('.linkedspec-data/scratch/dart16-trace-level-probe.dart').write_text("import 'dart:convert';\nimport 'dart:io';\nimport '../../dart/lib/src/cli/primary_cli.dart';\n\nvoid main() {\n  const source = 'Top::\\n /x/ -> Done { return(\"trace\") }\\n\\nDone::\\n /x/\\n';\n  final file = File('.linkedspec-data/scratch/dart16-trace-level-reset.log');\n  for (final level in ['0', '100', '9223372036854775807', '9223372036854775808',\n      '-9223372036854775808', '-9223372036854775809', 'invalid']) {\n    file.writeAsStringSync('sentinel\\n');\n    final row = <String, Object?>{'level': level, 'parsed_int': int.tryParse(level)};\n    try {\n      final output = runLinkedSpecDartPrimaryCli([\n        '--inline-spec', source, '--input', 'x', '--trace', level,\n        '--trace-file', file.path, '--trace-reset',\n      ]);\n      row.addAll({'exit': output.exitCode, 'stdout': utf8.decode(output.stdoutBytes),\n        'stderr': utf8.decode(output.stderrBytes)});\n    } on Object catch (error) {\n      row.addAll({'exception_type': error.runtimeType.toString(), 'exception': error.toString()});\n    }\n    row['file_after'] = file.readAsStringSync();\n    print(jsonEncode(row));\n  }\n}\n")
DART_TRACE_LEVEL_PROBE
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart16-trace-level-probe.dart
```
