---
id: dart-primary-cli-native-execution-canonical-json
title: Dart primary CLI uses native execution and direct canonical JSON values
answers:
  - does the Dart primary CLI execute through LinkedSpecRuntimeEngine
  - does Dart primary CLI return RuntimeParseResult value or output
  - are Dart primary CLI nested JSON keys canonical
  - does Dart primary CLI support top rule after global parse mode removal
  - how many shared primary CLI cases does Dart pass after 1.5.3.2
date: 2026-11-22
status: current
tags: [dart, cli, runtime, json, unicode, parity, FUTURE-PARITY-BACKLOG]
evidence: "FUTURE-PARITY-BACKLOG.1.5.3.2 composes compiled requests through LinkedSpecRuntimeEngine and historically reaches 41/61; .1.5.3.3 adds canonical trace and reaches 61/61. Rule-local cursor .9.1.5.5 later removes global mode while retaining top-rule selection/direct values and reaches 63/63 twice."
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test test/primary_cli_test.dart && cd .. && perl tools/run_cli_conformance.pl --display-command 'bash ../tools/run_dart_project_data.sh run bin/linkedspec_dart.dart' --case success_file_source_file_input_nested_json --case success_explicit_top_rule --case success_input_file_unicode_bom_newlines -- bash {{REPO_ROOT}}/tools/run_dart_project_data.sh --packages={{REPO_ROOT}}/dart/.dart_tool/package_config.json {{REPO_ROOT}}/dart/bin/linkedspec_dart.dart"
---

After strict source compilation and deferred input loading, the Dart primary adapter constructs
`LinkedSpecRuntimeEngine` without a global cursor option and calls `execute(...)` with the optional entry rule.
Every entered rule derives policy from its family. It serializes `RuntimeParseResult.value`, the direct selected-rule value. It deliberately does not use
the legacy `RuntimeParseResult.output` projection, which wraps that value as `[value]` for corpus compatibility.

Canonical rendering recursively preserves array order, sorts every map level by stringified key, encodes compact
JSON as UTF-8, and appends exactly one newline. Inline/file/named source, literal/file input, explicit entry, both
parse modes, nested maps, composed/decomposed Unicode, leading input U+FEFF, and CRLF/LF are exercised by the
unchanged shared fixtures. Backend exceptions and JSON encoding failures stay behind the stable parser-invocation
failure heading.

The 11 direct result cases pass in default and POSIX environments. The quiet-trace case also passes because it
requires no records, advancing the full unchanged Dart baseline from 29/61 to 41/61. The remaining 20 cases are
only ADR `0024` canonical trace records, sinks, reset/append, emoji, escaping, byte counts, and traced failures;
`.1.5.3.3` has since closed them at 61/61.

Related facts: [[dart-primary-cli-boundary]], [[canonical-primary-cli-trace-protocol]],
[[native-in-memory-backend-contract]], [[user-observable-backend-cli-parity-contract]],
[[dart-canonical-primary-cli-trace]].

## November22 — Unicode scalar key ordering

DART-STARTUP-READING.2.5.1 proves the normal CLI's UTF-16 mixed-key ordering
mismatch with equal decoded values.2.5.2 replaces only the key comparison with
the shared internal scalar comparator. Nested objects, supplementary keys,
prefixes and normalization-distinct keys retain the neutral order. Arrays and
values stay unchanged; stdout still has exactly one LF and stderr stays empty.
The new permanent CLI regression is observed RED before repair and passes after.
Six-file focused proof passes62 tests, and the independent retained probe agrees
on all28 helper/CLI/MCP/native/corpus observations. The visible primary-command
example returns `{"Ａ":1,"𝄞":2}`. Generated data and public command options
are unchanged; exact canonical verification governs landing.

Current recipe, literal/neutral oracles, native/injected limits and complete
serializer ownership: [[dart-mcp-unicode-key-order-gap]]. Native-produced Unicode
semantic object keys and broader project admission remain separately qualified.
