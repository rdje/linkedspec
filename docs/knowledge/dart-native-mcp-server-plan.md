---
id: dart-native-mcp-server-plan
title: Dart MCP will use one generated private-part library around native SemanticIndex values
answers:
  - "how will the Dart MCP server be implemented"
  - "how do I register a Dart SemanticIndex with MCP"
  - "which Dart files will own MCP"
  - "will Dart MCP read contract files at runtime"
  - "does Dart jsonDecode reject duplicate keys"
  - "does Dart jsonEncode produce canonical JSON"
  - "how will Dart MCP generate secure handles"
  - "how will Dart MCP measure handle expiry"
  - "will Dart MCP add a crypto or MCP SDK dependency"
  - "how will Dart MCP serve stdio"
  - "will Dart MCP add a CLI mode or executable"
  - "what are the Dart MCP implementation leaves"
  - "when will Dart MCP advance the implementation ledger"
  - "where is the exact closed startup reading 1.40 narrative"
  - "where is the exact closed startup reading 1.41 narrative"
date: 2026-07-29
status: complete; generated binding/runtime, decoded server, strict stdio, admission, and parent closeout complete
tags: [dart, mcp, semantic-introspection, embedding, handles, json, stdio, security, generated-data]
evidence: docs/decisions/0059-dart-native-mcp-server-seams.md; docs/tasks/FUTURE-PARITY-BACKLOG.md leaves .10.9.4.0-.4; dart/lib/src/mcp/mcp_contract.dart; dart/lib/src/mcp/mcp_contract_runtime.dart; dart/lib/src/mcp/mcp_server.dart; dart/lib/src/mcp/mcp_wire.dart; dart/test/mcp_contract_dart_binding_test.dart; dart/test/mcp_server_dart_dispatch_test.dart; dart/test/mcp_server_dart_stdio_test.dart; dart/test/mcp_server_dart_admission_test.dart; capability_conformance/mcp_implementation_admission.json
reverify: "bash tools/run_python_project_data.sh tools/materialize_mcp_semantic_transport_contract.py && bash tools/run_python_project_data.sh tools/check_mcp_semantic_transport_contract.py && bash tools/run_python_project_data.sh tools/generate_perl_mcp_contract.py && bash tools/run_python_project_data.sh tools/generate_rust_mcp_contract.py && bash tools/run_python_project_data.sh tools/generate_dart_mcp_contract.py && bash tools/run_python_project_data.sh tools/check_mcp_implementation_admission.py && cd dart && bash ../tools/run_dart_project_data.sh test test/mcp_contract_dart_binding_test.dart test/mcp_server_dart_dispatch_test.dart test/mcp_server_dart_stdio_test.dart test/mcp_server_dart_admission_test.dart && bash ../tools/run_dart_project_data.sh analyze --fatal-infos --fatal-warnings"
---

# Dart Native MCP Server Plan

Behavior-free leaf `FUTURE-PARITY-BACKLOG.10.9.4.0` and ADR `0059` freeze Dart as the third native MCP
implementation. Leaf `.10.9.4.1` now implements `McpServer` around caller-created immutable Dart `SemanticIndex`
objects in the same process, registers 43-character opaque handles against out-of-band authorization and
lowering-only policy, calls only `capabilities` and `queryNeutral`, and exposes decoded dispatch. It does not
load paths, compile source, execute parsers, enable trace, cache semantic responses, add a primary-CLI mode, or use
an MCP/network SDK.

All four private-part owners now live under `dart/lib/src/mcp/`: generated `mcp_contract.dart`, frozen
`mcp_contract_runtime.dart`, public-host `mcp_server.dart`, and strict transport `mcp_wire.dart`.
The shared-bundle consumer generates the 82,875-byte data-only Dart part after neutral materialization/validation
and preserves the Perl/Rust files byte-identically. Runtime contract behavior is filesystem-free. The package
umbrella exports only supported server/value types; deterministic entropy/time/failure seams remain in an
unexported package-internal test harness.

The repository-managed Dart 3.9.2 probe establishes that stock `jsonDecode` overwrites both literal and escape-
equivalent duplicate keys and that `jsonEncode` preserves insertion order. Consequently the wire owner must scan
strict UTF-8 JSON tokens before decoding and recursively sort map keys before encoding. Core `Random.secure()` is
documented cryptographic and fail-closed, core `Stopwatch` is monotonic, core base64url yields the required handle
encoding, and the existing package-internal SHA-256 implementation can digest authorization bytes. No production
dependency is needed.

The omission-safe split is complete: `.10.9.4.1` owns the generated binding/runtime/registry/decoded dispatch;
`.2` owns strict stdio and lifecycle; `.3` alone advances Dart to 3/5 implementations and 3/6 runtimes while
rollout stays pending; and no-change `.4` recomposes those committed owners without replacement behavior or
status movement, closes the Dart parent, and hands the exact contract to Julia `.10.9.5`.

Related facts: [[dart-semantic-query-public-api]], [[dart-semantic-introspection-admission]],
[[mcp-native-server-topology]], [[mcp-2026-07-28-stdio-contract]],
[[dart-mcp-strict-stdio]], [[mcp-implementation-admission-ledger]], and [[rust-native-mcp-server-plan]].

## 2026-09-09 — generated-file size qualification

The 82,875-byte value above records the original implementation boundary. At
`DART-STARTUP-READING.1.9` the baseline-identical generated file is 83,214 bytes and the
generator's read-only default check passes. Current bounded reading and decoded identity proof
live in [[dart-mcp-decoded-server]]; no production seam or authority is changed here.

## Closed startup reading .1.40 — preserved November24

Exact historical narrative from `2119a1c9bfb41fc7b1765150dd9cd439a1b3db79`; other fields remain in the owning task node.

  Comprehension: Mutation tests cover typed scalar spans, original-shape traversal and copied frames, shadow binding identity, six callback/one continuation compositions, detached outputs, invalid receiver and pre-effect reentrant guards across helper routes, exact diagnostic-sink error identity and corrupt serialized receiver rejection. One representative count_keys continuation traverses native/reconstructed/generated/primary and independent offline emitted direct execution after plain analyze. Binding tests verify digest isolation, closed schema/UTF-8 budgets, 28 accepted plus seven rejected canonical frames and nested key serialization. Admission reads all twelve role bodies: twenty native identities, ten raw outcomes, ten lifecycle cases, four indistinguishable handle states, policy lowering, borrowed sinks, fixed I/O sanitization, shutdown and source authority fences. Pre-emission cancellation and native hostile-failure roles additionally assert textual sentinels in separate focused consumers; they do not execute those seams here. Helpers after 705 remain .1.41.

  Findings: No new confirmed defect. MCP canonical-key ordering .2.5 and callback identity .2.10 remain open; passing representative fixtures do not close them. The mutation caller has plain analysis and direct execution only; strict/traced full-matrix emission is not claimed. Source repairs retain startup gates.

  Verification: Read mutation 177-829 through EOF in three complete outputs, binding 1-142 through EOF, and admission 1-705 in three 235-line outputs; exact 1,500 fragments / 49,088 baseline-identical bytes and ordered digest. All 16 selected tests pass. Mutation neutral passes 4 valid/14 invalid/5 exclusions/10 success/8 pre-commit failures, six callback/one continuation compositions and 167+592 mutations. MCP transport passes 35 frames/10 raw/10 lifecycle/76 mutations; admission remains 5/5 implementations, 6/6 runtimes, rollout complete/141 mutations; generated binding is byte-fresh at 83,214 bytes. These neutral ledger checks do not rerun the other runtimes. Full coverage/preservation, Knowledge/book/memory/histories, whitespace and staged scope plus commit-hook doctrines govern this focused commit.

## Closed startup reading1.41 — exact retained narrative

Required receiver-commit task-collection headroom routes only these closed fields.
Original scope, contract, activation and commit remain in the task-tree.

```text
  Comprehension: Admission helpers materialize six snapshots, including host-side parser execution with three A/B observations; this is host authority, not MCP parser authority. They bind frame order, raw encoding, response digest and borrowed sink probes. Dispatch verifies cloned requests, immutable index identity, explicit policy denial before native calls, omitted/partial overlay native diagnostics, four unavailable states, copied authorization, expiration/capacity, clock overflow, bounded entropy collisions, sanitized native failures and decoded cancellation. Stdio covers duplicate decoded keys, invalid surrogate/numeric forms, lexical IDs and safe/UTF-8 limits, exact CRLF maximum, overlong recovery/final EOF, chunked responses, injected pre-emission cancellation with zero bytes/active requests, late cancellation finality, release and I/O privacy. Sink failure uses consumer addStream; there is no separate flush-only fault injection. Native trace lines 1-3 are imports only.
  Findings: No new confirmed defect. Admission sort shares the known Unicode ordering qualification .2.5; passing fixtures add no native/wire Unicode result. Imports alone grant no native trace test-body credit. All source-repair gates remain.
  Verification: Physically read admission 706-962 through EOF, dispatch 1-665 through EOF in 222/222/221-line outputs, stdio 1-575 through EOF in 192/192/191-line outputs, and native trace 1-3: exact 1,500 fragments / 48,287 baseline-identical bytes and ordered digest. All 17 MCP binding/admission/dispatch/stdio tests pass, including cancellation and hostile-native seams referenced by admission. Neutral transport passes 35 frames/10 raw/10 lifecycle/76 mutations, admission remains 5/5 implementations plus 6/6 runtimes complete/141 mutations, and binding freshness passes at 83,214 bytes. Other runtimes are not rerun. Full coverage/preservation, Knowledge/book/memory/histories, whitespace/staged scope and commit-hook doctrines govern the focused commit.
```
