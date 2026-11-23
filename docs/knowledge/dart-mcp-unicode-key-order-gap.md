---
id: dart-mcp-unicode-key-order-gap
title: Dart MCP canonical JSON sorts supplementary-plane keys differently from the neutral owner
answers:
  - why does the Dart CLI order supplementary JSON keys differently
  - does the Dart corpus diagnostic formatter use portable Unicode key ordering
  - which Dart canonical serializers already use Unicode scalar order
  - does Dart MCP canonical JSON sort Unicode keys in neutral order
  - do astral Unicode keys change Dart canonical JSON bytes
  - does SplayTreeMap preserve the LinkedSpec canonical key order
  - where is the Dart MCP Unicode serialization repair owned
date: 2026-11-22
status: implemented2.5.2 with focused62/neutral28 proof; exact canonical gate governs landing
tags: [dart, mcp, unicode, canonical-json, defect, startup]
evidence: "DART-STARTUP-READING.2.5.1 freezes six literal/neutral profiles and three affected serializers.2.5.2 observes three permanent REDs, implements one shared scalar comparator and passes62 focused tests plus all28 independent production-route observations in repaired mode. Native Unicode keys remain unproven; the exact canonical receipt is required before landing."
reverify: "Prepare the ignored fixture under Current replay, run tools/probe_dart_canonical_unicode.dart and tools/verify_dart_canonical_unicode.py --expect repaired. The historical inventory remains below."
---

# Unicode key-order mismatch

The following diagnosis and September recipes retain the historical intake.
The November22 section below supersedes their older route-coverage limits.

The generated MCP contract requires canonical JSON identity. The actual neutral byte owner,
`tools/check_mcp_semantic_transport_contract.py::canonical_bytes`, recursively sorts object keys.
The Dart production path `_mcpCanonicalJson` calls `_canonicalJsonValue` in
`dart/lib/src/mcp/mcp_contract_runtime.dart`; its map branch uses
`SplayTreeMap<String, Object?>()` without a comparator.

The direct LinkedSpec test seam calls that production serializer. ASCII and BMP-only controls agree.
With keys U+E000 and U+10000, Dart emits U+10000 first; the neutral owner emits U+E000 first.
The same mismatch occurs inside an object nested in an array. Values and decoded JSON remain equal,
but canonical bytes differ. Default Dart string ordering uses UTF-16 code units at this boundary;
the supplementary character begins with U+D800, before U+E000.

This confirms the helper's mismatch. It does not yet establish a public native SemanticIndex payload
that carries these keys, an emitted/wire outcome, or another backend's behavior. Those paths and other
Dart serializers belong to `DART-STARTUP-READING.2.5.1`; `.2.5.2` owns repair and recurring byte proof
after startup reading/policy gates. Existing finite canonical fixtures do not close this gap.

## Historical September9 replay

This calls the production Dart serializer through the existing package-internal LinkedSpec harness,
then compares with the actual neutral checker function. All project outputs stay under managed scratch.

```bash
bash tools/project_data_run.sh python3 - <<'DART_MCP_UNICODE_ORDER'
from pathlib import Path
Path('.linkedspec-data/scratch/dart110-canonical-probe.dart').write_text("import 'dart:convert';\nimport '../../dart/lib/src/mcp/mcp_server.dart';\nvoid main() {\n  final cases = <String, Object?>{\n    'ascii': {'z': 1, 'a': 2},\n    'bmp': {'\\u{E000}': 1, '\\u{D7FF}': 2},\n    'bmp_astral': {'\\u{E000}': 1, '\\u{10000}': 2},\n    'nested_bmp_astral': {'outer': [{'\\u{10000}': 2, '\\u{E000}': 1}]},\n  };\n  for (final entry in cases.entries) {\n    final text = McpServerTestHarness.canonicalJson(entry.value);\n    print(jsonEncode({'case': entry.key, 'json': text, 'runes': text.runes.toList()}));\n  }\n}\n")
DART_MCP_UNICODE_ORDER
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart110-canonical-probe.dart > .linkedspec-data/scratch/dart110-canonical-probe.log
bash tools/project_data_run.sh python3 - <<'DART_MCP_UNICODE_COMPARE'
from pathlib import Path
import json,sys
sys.path.insert(0,str(Path('tools').resolve()))
from check_mcp_semantic_transport_contract import canonical_bytes
cases={
'ascii':{'z':1,'a':2},
'bmp':{chr(0xe000):1,chr(0xd7ff):2},
'bmp_astral':{chr(0xe000):1,chr(0x10000):2},
'nested_bmp_astral':{'outer':[{chr(0x10000):2,chr(0xe000):1}]},
}
rows=[json.loads(line) for line in Path('.linkedspec-data/scratch/dart110-canonical-probe.log').read_text().splitlines()]
assert [r['case'] for r in rows]==list(cases)
for row in rows:
    expected=canonical_bytes(cases[row['case']]).decode()
    row['neutral']=expected
    row['equal']=row['json']==expected
    print(json.dumps(row,ensure_ascii=True))
assert [row['equal'] for row in rows]==[True,True,False,False]

DART_MCP_UNICODE_COMPARE
```


## Controlled decoded-dispatch reach

A fifth probe registers a real source-built index, then uses the existing `queryIndex` test seam to
supply a schema-valid semantic rejection payload whose diagnostic fields contain U+E000 and U+10000.
The public `McpServer.dispatch` returns `isError=false` and unchanged structured JSON values, but
its text payload orders U+10000 first and differs from the neutral canonical bytes. This is an
injected query-result proof, not a claim that normal native index construction produces those keys.
The 11 existing binding/decoded-dispatch tests pass and therefore do not close this mismatch.

```bash
bash tools/project_data_run.sh python3 - <<'DART_MCP_UNICODE_DISPATCH'
from pathlib import Path
Path('.linkedspec-data/scratch/dart110-dispatch-canonical-probe.dart').write_text("import 'dart:convert';\nimport 'dart:io';\nimport '../../dart/lib/linkedspec_dart.dart';\nimport '../../dart/lib/src/mcp/mcp_server.dart' show McpServerTestHarness;\nvoid main() {\n  final index = SemanticIndex.fromUtf8(\n    File('capability_conformance/semantic_introspection/graph.spec').readAsBytesSync(),\n    options: const SemanticIndexOptions(logicalName: 'graph.spec', sourceDetailCeiling: SemanticSourceDetail.text),\n  );\n  final payload = ((McpServerTestHarness.frame('semantic_ok_false_response')!['result']\n    as Map)['structuredContent'] as Map).cast<String, Object?>();\n  ((payload['diagnostics'] as List).first as Map)['fields'] = {\n    'reason': 'operation_combination', '\\u{E000}': 1, '\\u{10000}': 2,\n  };\n  final server = McpServerTestHarness.create(\n    entropy: () => List<int>.filled(32, 7),\n    nowMs: () => 0,\n    queryIndex: (_, _) => payload,\n  );\n  final authorization = utf8.encode('controlled-principal');\n  final handle = server.registerIndex(index, authorization);\n  final request = McpServerTestHarness.frame('query_call_request')!;\n  ((request['params'] as Map)['arguments'] as Map)['handle'] = handle;\n  final response = server.dispatch(request, authorization)!;\n  final result = response['result'] as Map;\n  print(jsonEncode({\n    'case': 'injected_query_dispatch',\n    'payload_schema_valid': McpServerTestHarness.validateNamed('semanticQueryResponse', payload),\n    'is_error': result['isError'],\n    'text': ((result['content'] as List).first as Map)['text'],\n    'structured': result['structuredContent'],\n  }));\n  server.shutdown();\n}\n")
DART_MCP_UNICODE_DISPATCH
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart110-dispatch-canonical-probe.dart > .linkedspec-data/scratch/dart110-dispatch-canonical-probe.log
bash tools/project_data_run.sh python3 - <<'DART_MCP_UNICODE_DISPATCH_COMPARE'
from pathlib import Path
import json,sys
sys.path.insert(0,str(Path('tools').resolve()))
from check_mcp_semantic_transport_contract import canonical_bytes
row=json.loads(Path('.linkedspec-data/scratch/dart110-dispatch-canonical-probe.log').read_text())
assert row['payload_schema_valid'] is True and row['is_error'] is False
assert json.loads(row['text'])==row['structured']
expected=canonical_bytes(row['structured']).decode()
assert row['text']!=expected
print('PASS controlled injected dispatch reproduces canonical byte mismatch with equal JSON values')

DART_MCP_UNICODE_DISPATCH_COMPARE
```

## November22 — contract and pre-repair route inventory

The following inventory precedes repair2.5.2. Owner: `DART-STARTUP-READING.2.5.1`,
from clean6fd927d. The existing neutral
`tools/check_mcp_semantic_transport_contract.py::canonical_bytes` sorts valid
Unicode keys lexicographically by scalar values at every map level. Shorter
prefixes come first. U+E000 precedes U+10000. Arrays retain authored order;
composed `é` and decomposed `e` plus U+0301 remain distinct keys and values.
Non-ASCII scalar text is UTF-8; MCP text has no trailing LF, stdio and CLI add
one LF. This resolves existing key-order meaning, without a new format or DSL.

The authored `tools/probe_dart_canonical_unicode.dart` observes six independent
input profiles: ASCII, BMP, supplementary-only, mixed BMP/supplementary, nested
maps in an ordered array, and normalization-distinct keys. The separate
`tools/verify_dart_canonical_unicode.py` contains literal expected JSON strings,
an explicit UTF-8 byte literal for the mixed pair, and the actual neutral owner.
It derives SHA-256 from those authored expectations at verification time; no
captured report, expected snapshot or digest table is tracked.

All28 probe rows have unchanged values. Mixed and nested keys differ in each of
the helper, normal CLI, controlled decoded-dispatch and controlled stdio routes.
Every stdio profile produces two responses with correct ids, LF framing, silent
logs, borrowed sinks and released handles. ASCII, BMP, supplementary-only and
normalization controls agree. The normal CLI exits0 with empty stderr, proving
its mismatch is formatting rather than source compilation or execution failure.

The actual source-built graph index has a logical source name containing both
normalization forms, U+E000 and U+10000. Its native response, public constructor
MCP dispatch and repeated strict stdio agree with neutral bytes. These are
Unicode **values** under the current schema keys. Native-produced supplementary
object keys remain unproven; injected diagnostic fields are explicitly separate.
No emitted-library or other-backend result is inferred.

| Canonical consumer | Pre-repair finding | Repair owner |
| --- | --- | --- |
| MCP `_canonicalJsonValue` in dart/lib/src/mcp/mcp_contract_runtime.dart | Default SplayTreeMap reverses the mixed keys; helper and injected public dispatch/stdio reproduce it. |2.5.2 |
| CLI `_canonicalJson` in dart/lib/src/cli/primary_cli.dart | Normal inline-source execution preserves values but emits the mixed/nested keys in UTF-16 order. |2.5.2 |
| Corpus `_canonicalJson` in dart/lib/src/corpus/manifest_runner.dart | Normal failure diagnostics render a nested actual result in the same wrong order. |2.5.2 |
| Staged `_canonicalValue` in dart/lib/src/runtime/staged_ast_enrichment.dart | Source already uses `_compareUnicodeScalarStrings`, including prefix handling. It owns staged digest/byte calculations. |Existing staged owners; unchanged, no new runtime admission. |

The source inventory covers every non-generated dart/lib jsonEncode call. Source
emission serializes program/AST data, and bounded diagnostics quote text or count
JSON bytes; they do not declare another recursively canonical key-order encoder.
Structured semantic field copying alone is not a separate canonical byte API.
Test-local digest helpers remain consumers to review where affected during2.5.2;
language sorting/comparison helpers retain their independent2.13 owners.

The corpus fixture deliberately expects0 so the existing mismatch diagnostic is
reached. That value mismatch is instrument setup, not product RED evidence. Its
actual runtime output equals the authored nested value; only the diagnostic's
key-order bytes are the additional defect.2.5.2 owns all three concrete serializers
before parent/public closeout. Preserve duplicate/string validation, array order,
normalization distinctions and the existing generated binding bytes.

The retained verifier accepts exactly the known defects in inventory mode.
`--expect repaired` is observed RED on the same output, and an independently
corrupted helper value is rejected. A passing inventory mode does not claim repair.
Initial fatal analysis found an instrument-only indirect BytesBuilder export
warning; its direct dart:typed_data import corrects it. No product RED is assigned
to that warning or to an unsupported syntax-check wrapper invocation.

## November22 — implemented scalar ordering

`DART-STARTUP-READING.2.5.2` starts from clean67c2fff. Three new permanent tests
first fail on exact MCP, primary-CLI and corpus diagnostic ordering differences,
with values intact. One internal comparator in dart/lib/src/unicode_scalar_order.dart
compares scalar iterators and handles prefixes without normalization. MCP's
SplayTreeMap, CLI entry comparison and corpus key sorting use it. Existing
validation, arrays, generated MCP data, public exports and the already-correct
staged encoder are unchanged.

All62 tests in six directly affected files pass, including the original tests,
nine scalar/equality/prefix controls and a recurring decoded/repeated-stdio test.
The latter checks literal semantic text, actual structured JSON key order,
normalization-distinct keys, nested array order and EOF/sink/handle cleanup. Its
diagnostic keys are injected; the native profile remains separate. Fatal
analysis covers all ten changed Dart files. The unchanged independent verifier
passes all28 rows in repaired mode with zero mismatches and the same literal
UTF-8 expectations/digests. The primary CLI also emits `{"Ａ":1,"𝄞":2}`
with one LF and empty stderr through its normal executable.

Canonical landing requires the exact staged CI receipt with complete Dart and
the MCP composition selected. Broad54.3/full3.2/51.1 remain separately owned;
there is no new minimum-SDK, other-platform, performance or native-Unicode-key
claim. Historical known-defects mode describes the pre-repair inventory, while
current revalidation requires repaired mode.

## Current replay

Run from repository root. Only the authored fixture recipe and instruments are
tracked; the fixture, stdout, stderr and reports below are ignored local data.

```sh
bash tools/project_data_run.sh python3 - <<'DART_CANONICAL_FIXTURE'
from pathlib import Path
import json
root=Path('.linkedspec-data/scratch/dart2-5-1-corpus')
case=root/'unicode_diagnostic';case.mkdir(parents=True,exist_ok=True)
(root/'manifest.json').write_text(json.dumps({'format':1,'case_count':1,'cases':['unicode_diagnostic']})+'\n')
value={'outer':[{chr(0x10000):2,chr(0xe000):1},{'z':3,'a':4}]}
(case/'input.spec').write_text('Top:: I { return('+json.dumps(value,ensure_ascii=False)+') }\n')
(case/'input.txt').write_text('x')
(case/'expected.json').write_text('0\n')
DART_CANONICAL_FIXTURE
bash tools/run_dart_project_data.sh run tools/probe_dart_canonical_unicode.dart .linkedspec-data/scratch/dart2-5-1-corpus > .linkedspec-data/dart2-5-1-probe.jsonl 2> .linkedspec-data/dart2-5-1-probe.stderr
bash tools/run_python_project_data.sh tools/verify_dart_canonical_unicode.py .linkedspec-data/dart2-5-1-probe.jsonl --expect repaired
```

Current repaired mode requires zero mismatches with unchanged neutral and literal
expectations. Historical known-defects mode describes2.5.1. The older
September recipes above preserve the pre-repair observations and their limits.
