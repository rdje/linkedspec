---
id: dart-staged-ast-enrichment-recursive-authority
title: Dart privately schedules staged-AST markers breadth-first under one bounded source-aware authority
answers:
  - "does Dart recursively schedule staged AST parse jobs"
  - "where is Dart staged AST enrichStagedRecursively implemented"
  - "how does Dart order recursively returned staged markers"
  - "what is in the Dart staged AST active chain"
  - "how does Dart detect a staged parse cycle"
  - "when may the same Dart staged parser and top rule recur"
  - "are Dart staged parse budgets reset at a new depth"
  - "how do Dart staged child safe points observe cancellation and deadlines"
  - "how are Dart staged child diagnostics rebased to original source"
  - "does Dart invent a contiguous span for a derived staged payload"
  - "how are Dart staged result nodes and diagnostic bytes bounded"
  - "why does Dart staged complete-depth preflight reserve result targets"
  - "can two Dart staged jobs claim the same result field"
  - "is Dart general staged AST enrichment admitted"
  - "what does FUTURE-PARITY-BACKLOG 14.7.5.3 implement"
date: 2026-08-27
status: current private recursive authority; fresh carriers, admission, and Dart rollout complete under FUTURE-PARITY-BACKLOG.14.7.5.4
tags: [dart, staged-parsing, recursive-queue, breadth-first, cancellation, budgets, diagnostics, source-location, preflight, private]
evidence: "FUTURE-PARITY-BACKLOG.14.7.5.3 extends private staged_ast_enrichment.dart with enrichStagedRecursively while preserving enrichStagedCurrentDepth. Each complete depth resolves, authority-checks, target-validates, and typed-sorts before callbacks; returned markers enter only the next depth. Active tuples bind normalized parser, selected top, the SHA-256 of exact UTF-8 payload text, and full provenance. Exact repeats are staged_cycle; repeated parser/top lineage requires strict segment containment and smaller total Unicode-scalar extent. One caller cancellation identity/probe, clock/deadline, remaining steps, total calls, depth, cumulative result nodes, and diagnostic bytes spend monotonically. Callback contexts expose safePoint plus direct/ordered-derived position, span, and diagnostic rebasing, then expire. Review also found that one-depth preflight validated targets only against the initial AST; the shared depth validator now rejects duplicate non-append target claims, mixed replace/append claims, and targets that overwrite queued markers before callback one, while ordered multiple appends remain valid. The dormant consumer is +18/-1 and only .14.7.5.4 fresh carriers/production seam/admission/rollout remain RED. Fatal analysis, 102 direct dependents, and all 416 ordinary Dart tests pass while discovery, canonical references, rollout, formats, v1, public, and outward truth remain unchanged."
evidence_update_2026_08_27_admission: "FUTURE-PARITY-BACKLOG.14.7.5.4 adds StagedAstEnrichmentSeed and starts this recursive authority fresh after each complete parent parse across native, reconstructed, generated-plan, and emitted routes. The final-path consumer is 19/19, ordinary Dart is 435/435, canonical topology requires/invokes it exactly once, and only Dart rollout advances under 90 neutral mutations."
root_cause: "The current-depth API deliberately fixed stage_depth to one, emitted an empty stage_chain, and never rescanned returned markers. StagedRuntimeContext had only sibling-local registers, so no invocation-wide lineage, cancellation/clock/counters, callback lifetime, or provenance projector existed. Separately, its per-plan target check could not see conflicts between two prepared plans because every target was checked against the unchanged initial AST."
last_verified: 2026-08-27
reverify:
  - "cd dart && bash ../tools/run_dart_project_data.sh analyze --fatal-infos --fatal-warnings"
  - "cd dart && bash ../tools/run_dart_project_data.sh test --reporter failures-only test/staged_ast_enrichment_contract_test.dart"
  - "cd dart && bash ../tools/run_dart_project_data.sh test --reporter failures-only test/staged_parser_registry_test.dart test/progressive_span_dispatch_contract_test.dart test/typed_source_location_contract_test.dart test/runtime_matching_test.dart test/compiled_spec_test.dart test/source_emitter_test.dart test/runtime_interpreter_test.dart test/action_contracts_test.dart"
  - "rg -n 'enrichStagedRecursively|StagedRecursiveAuthority|safePoint|evaluateStagedChainCase|_validatePreparedDepth|_rebaseDiagnostic' dart/lib/src/runtime/staged_ast_enrichment.dart dart/test/staged_ast_enrichment_contract_test.dart"
---

# Dart recursive staged-AST authority

`enrichStagedRecursively(...)` preserves the one-depth API and repeatedly
prepares and settles complete breadth-first depths. Every depth is ordered by
typed parent path, provenance, and job id. A marker returned by one callback
cannot execute until every sibling at the producing depth has settled.

The lineage frame contains normalized resolved parser identity, selected top,
the digest of exact payload bytes, and complete typed provenance. An exact
tuple repeat is `staged_cycle`. Reusing a parser/top pair with another tuple is
allowed only when every child source segment is contained by an active segment
and total scalar extent strictly decreases.

One recursive invocation owns cancellation identity/probe, an absolute
deadline and caller clock, shared steps, total calls, maximum depth/calls,
cumulative result nodes, and diagnostic bytes. Dispatch entry and callback
safe points spend the same authority. Callback context methods expire on every
return or throw, so retained contexts cannot spend work or project source.

Child-local positions and spans project through direct or ordered-derived
provenance. A range crossing derived segments remains `derived_text` under
`concatenate_in_order`; no false contiguous span is invented. Retained
diagnostics use that projection and the shared UTF-8 byte ceiling.

Complete-depth validation also reserves every result target before callbacks.
Multiple `append_child` jobs may share one list because their ordered effects do
not invalidate each other. Duplicate replace/sibling claims, mixed append and
replacement claims, and a replacement target containing another queued marker
are `staged_stitch_target_collision` before callback one.

This remains private backend behavior. `.14.7.5.4` now supplies fresh native,
reconstructed, generated-plan, and emitted authority, production integration,
ordinary/canonical admission, and Dart rollout promotion.

Related: [[dart-staged-ast-enrichment-current-depth-authority]],
[[dart-staged-ast-enrichment-marker-provenance]],
[[general-staged-ast-enrichment-neutral-contract]],
[[typed-source-location-cursor-algebra-direction]],
[[dart-staged-ast-enrichment-carriers-admission]], and ADR `0088`.

## 2026-09-10 — recursive preparation and dispatch reconciled

`DART-STARTUP-READING.1.25` reads staged_ast_enrichment.dart 307–1806.
The recursive scheduler prepares, typed-sorts and reserves each complete depth.
A static lineage failure with policy `fail` rejects before callback one. Target
reservation rejects duplicate non-append destinations, overlapping replacement
claims and replacement of queued markers; compatible ordered appends remain valid.

The per-plan loop checks shared resources before dispatch, verifies cached plan
identity and expires callback context in `finally`. Typed callback errors become
portable diagnostics; successful callbacks undergo a second resource check and
plain-data detachment under the smaller per-entry and remaining node ceilings.
Bounded failures settle through the selected policy. Successful results spend
cumulative nodes and queue nested markers with extended lineage for the next
depth before stitching. This range stops after that loop; .1.26 owns its return
and the resource/projection helper bodies. The existing 44-test selection passes,
including recursive guards, cancellation/deadlines/steps, cumulative nodes and
diagnostic bytes, source rebasing and four production routes. No new defect is
established; earlier authority evidence and pending repairs remain intact.

## 2026-09-10 — helper audit and confirmed resource boundary gaps

`DART-STARTUP-READING.1.26` reads staged_ast_enrichment.dart 1807–3306.
Resource callbacks sanitize failure, safe points consume shared and per-job
steps, and expired contexts reject access. Failure diagnostics preserve portable
identity, recursively rebase local source fields and explicitly label invalid
local ranges. Returned markers carry their producing lineage and stitch paths;
ordered provenance containment and smaller scalar extent govern recurrence.
Detachment and exact-target stitching preserve the existing plain-data boundary.

The earlier finite green cases do not prove every resource boundary. Eleven
private scheduler controls establish diagnostic fallback-byte overruns and
signed-maximum call-count wrap. Tiny positive diagnostic allowances can retain
more canonical UTF-8 bytes than granted, and a second sibling can emit another
sentinel after remaining capacity reaches zero. An exhausted call counter at
9223372036854775807 wraps and admits a child. Seven ordinary/boundary controls
remain valid. See [[dart-staged-resource-boundary-gaps]] for the exact recipes,
numbers and .2.17/.2.18 repair decomposition. All 44 selected tests and neutral
123/129 mutations pass; no other-backend or fresh production-carrier defect proof
is established. Repairs remain behind startup gates.

## September 11 recursive authority consumer reading

Dart .1.51 reads exact neutral chain cases, breadth-first roots-before-children,
shared steps/token/deadline/cache, revoked retained contexts, entry and callback
safe points, atomic result limits and direct/derived diagnostic rebasing. Rebased
concatenated spans retain ordered source segments. All19 staged tests and direct
neutral authorities pass. Normal64-byte diagnostic truncation and ordinary call
limits do not resolve .2.17 tiny-allowance overruns or .2.18 wrapped admission.
Physical reading ends at1791 inside emitted production admission setup; .1.52
owns the remainder. No scheduler, introspection or MCP behavior changes.

## Historical task record .1.25 — routed November23

Exact closed reading narrative; relocation only. The dates, limits and prior
observations below retain their historical meaning.

  Comprehension: Execution state consumes completion before dispatch, rejects live recognition transactions and sanitizes outcome-sink failures. Frozen snapshots require exact opaque callback bindings and replace logical callback names before hashing. Resolution rejects alias/relative collisions and ambiguities, then uses ordered frozen roots/providers without loading. Effective authority checks versions/top, intersects capabilities/policies and narrows all ceilings; cache keys normalize the eight identity fields and cache callbacks only. Both schedulers prepare and reserve a complete depth before callbacks. Recursive dispatch checks shared resources, expires callback contexts on return/throw, detaches and node-bounds success, settles bounded failures, and queues returned markers with their full lineage for the next depth. This range ends after the per-plan recursive loop; .1.26 resumes its return and resource/projection helpers.
  Findings: No new confirmed defect in this range. The compatible one-depth API and production recursive authority remain distinct; reading does not admit dynamic loading, parser builders or a new serialization route. Existing Dart .2.1-.2.16 and startup owners retain their evidence.
  Verification: Physically read staged_ast_enrichment.dart 307-1806 in six complete, untruncated 250-line outputs: 1,500 fragments / 47,254 baseline-identical bytes with unchanged ordered digest. All 44 selected tests pass, including exact recursive predicates, breadth-first execution, shared bounds, diagnostic rebasing and existing four-route carrier proof. Full plan reconstruction retains 115 paths / 169 ranges / all 55 child bounds. Prior-record retention, doctrines, both histories, Knowledge and rendered-book results belong to this commit.

## Historical task record .1.26 — routed November23

Its three exact narrative fields move for required product-commit capacity; all
other closed task fields and historical qualifications remain unchanged.

  Comprehension: Resource admission sanitizes cancellation/clock callbacks, rechecks post-callback authority and spends shared/job steps only after validation. Failure policies copy portable diagnostics and settle fail/text/node outcomes; local source positions/spans rebase through ordered scalar provenance, with invalid local ranges explicitly marked. Returned markers retain full lineage and mapped stitch paths; recurrence requires exact tuple uniqueness and strictly smaller contained source extent. Plain detachment rejects live/cyclic/nonfinite values under node bounds. Marker discovery, exact-target matching and result-policy stitching are separate validations. Typed path/canonical JSON ordering uses Unicode scalars; snapshot helpers enforce positive ceilings and immutable ordered candidates. The range ends after _deepEqual's Map branch; .1.27 owns the final 15 lines before EOF.

  Findings: Eleven exact private recursive scheduler controls confirm two defects: tiny positive diagnostic allowances retain fallback records larger than their remaining ceiling, including a second sentinel at zero (.2.17); a seeded exhausted signed-maximum call counter wraps and admits a callback (.2.18). Seven boundary/ordinary controls remain valid. Both repairs are decomposed, gated and reproduced in docs/knowledge/dart-staged-resource-boundary-gaps.md. No other-backend or fresh production-carrier defect proof is claimed; prior findings remain intact.
  Verification: Physically read staged_ast_enrichment.dart 1807-3306 in six complete untruncated 250-line windows: 1,500 fragments / 43,782 baseline-identical bytes with unchanged ordered digest. All 44 selected tests pass; neutral governance passes 123 semantic/129 public mutations. The durable generator and independent byte/callback/counter assertions reproduce all eleven controls. Full 115-path/169-range/55-child reconstruction, prior-record retention, doctrines, both histories, Knowledge and rendered-book proof belong to this commit.
