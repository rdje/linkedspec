---
id: dart-semantic-query-traversal-kernel
title: Dart semantic query has exact directional traversal pages and logical budgets
answers:
  - "does Dart semantic query traverse relations now"
  - "how does Dart semantic query order breadth-first relations"
  - "how does Dart semantic query page records and relations"
  - "how does Dart semantic query apply record relation and depth budgets"
  - "how many successful static semantic query digests does Dart match"
  - "does Dart semantic query support both traversal directions"
  - "is Dart semantic relation query public yet"
date: 2026-07-22
status: current exact traversal/page/budget kernel exposed through the public typed/raw-neutral evaluator
tags: [dart, semantic-introspection, query, traversal, pagination, budgets, costs]
evidence: dart/lib/src/semantic/semantic_query.dart; dart/test/semantic_index_query_kernel_test.dart; docs/tasks/FUTURE-PARITY-BACKLOG.md leaf .10.5.4.2
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test test/semantic_index_query_kernel_test[.]dart test/semantic_index_source_foundation_test[.]dart test/semantic_index_compilation_foundation_test[.]dart test/semantic_index_static_graph_test[.]dart test/semantic_index_call_projection_test.dart && bash ../tools/run_dart_project_data.sh analyze --fatal-infos --fatal-warnings"
---

# Dart Semantic Query Traversal Kernel

The package-private Dart evaluator now implements relation-kind-filtered outgoing, incoming, and both-direction
breadth-first traversal. Each layer scans the immutable projection's canonical relation order, deduplicates by
relation id, advances only to unvisited record ids, and returns the selected relations in canonical projection
order. One independent depth-one `both` proof locks simultaneous incoming/outgoing selection, exact cost, and the
deterministic depth-limit warning.

One shared primary-stream page function serves capabilities, list, get, relations, and explanation steps. A valid
`after_id` advances after that exact record/relation id; page limits set `next_after_id` without a budget warning.
Record and relation budgets return a deterministic prefix plus `semantic_query_budget_exceeded`; a remaining
frontier beyond `max_depth` reports the same portable warning with `max_depth`. Costs count only returned primary
records/relations, and depth is the maximum returned traversal layer.

All 16 successful non-runtime neutral responses match their full canonical SHA-256 digests through immutable typed
requests and responses. This includes reverse dispatch, staged payload/result edges, generated provenance,
after-id/page boundaries, record/relation budget prefixes, depth zero, privacy, and explanations. Public completion
`.10.5.4.3` now exposes this kernel through typed and raw-neutral paths while adding the remaining static errors and
all 26 structural validation boundaries; see [[dart-semantic-query-public-api]].

Related facts: [[dart-semantic-query-record-kernel]], [[dart-semantic-query-authority-map]],
[[semantic-introspection-neutral-contract]], [[rust-semantic-query-evaluator]].

## 2026-09-10 — complete traversal and accounting reading

`DART-STARTUP-READING.1.32` reads the remaining query implementation through
EOF. Breadth-first traversal tracks the first depth for each relation, removes
visited frontier records and restores canonical relation order before paging.
Cursor lookup operates on the filtered primary stream; reported costs count
returned records/relations rather than scans, time or allocation.

Explain reserves one record for the decision and pages its owned steps.
Secondary explained_by relations and their depth-one cost follow those selected
steps under the existing neutral operation. This agrees with the bounded
accounting observation already in [[perl-semantic-query-evaluator]]; it does
not establish a new general host-resource contract or every request boundary.
All 21 selected tests and neutral 6/20/128 checks pass. No traversal defect,
contract change or fresh other-backend measurement is claimed.


## Closed reading source — DART-STARTUP-READING.1.32

Three authored fields are preserved verbatim; original scope, contracts and limits remain in the task-tree.

  Comprehension: Query validation completes exact integer bounds, source policy and operation combinations. Evaluation uses detached canonical records, rejects unknown subjects/cursors, pages the filtered primary stream and traverses relations breadth-first with relation/frontier deduplication before canonical output order. Logical costs count returned records/relations, not host work. Explain reserves one decision record and pages its steps; its secondary relations follow those steps under the existing neutral operation, not a newly inferred general resource contract. Source privacy redacts governed facts and projects identity/span/text/digest under immutable ceilings; raw rejected-cursor evidence retains the already-owned .2.21 boundary. Runtime projection validates a compiled unobserved base, typed event fields, exactly one final successful entry result, stable input identity and selector/slot membership. It copies static evidence, derives shapes from static rule/edge facts, appends execution/events/observed_as relations and preserves the base. Static prefix defines canonical kind order, detached internal oracle access and failed-compilation records, rule shape unknown, normalized diagnostics and the beginning of unknown-target explanations; remaining failed/compiled projection and lexical correlation belong to .1.33.
  Findings: No new confirmed defect. Existing .2.21 owns native non-JSON rejected-response detachment; .2.20 and startup .67 own source/container projection, and .2.8 owns action-mediated observer error identity. Older query-kernel wording is explicitly qualified with .2.21; all earlier findings and repair gates remain intact. Captured observations are caller evidence, not proof produced by query execution.
  Verification: Physically read semantic_query.dart 669-1494 through EOF in four complete untruncated outputs, semantic_runtime_projection.dart 1-293 through EOF in one complete output, and semantic_static_projection.dart 1-381 in two complete outputs: 1,500 fragments / 45,289 baseline-identical bytes with unchanged ordered digest. All 21 selected tests pass, including nineteen static typed/raw response digests, twenty-six malformed JSON boundaries and the twentieth observed-runtime digest. Neutral semantic checks pass six groups, twenty queries and 128 mutations at unchanged rollout9/0/admission6/0. Earlier native eight-case rejection and nine-case call-projection recipes remain retained evidence at unchanged source identity; no fresh counterexample/carrier/MCP rerun is claimed. Full 115-path/169-range/55-child reconstruction, prior evidence retention, doctrines, both histories, Knowledge and rendered-book proof belong to this commit.
