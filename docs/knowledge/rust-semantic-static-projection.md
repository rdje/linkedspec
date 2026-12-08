---
id: rust-semantic-static-projection
title: Rust SemanticIndex retains an exact clone-safe private static v1 projection
answers:
  - "does Rust semantic introspection have static v1 records"
  - "which Rust authorities build semantic rule regex edge and lifecycle records"
  - "how does Rust normalize failed semantic compilation"
  - "does the Rust semantic static projection expose a query API"
  - "how are Rust semantic source references correlated"
  - "does Rust semantic static projection leak CompiledSpec or paths"
  - "what proves Rust graph privacy failed and runtime-static semantics"
  - "can Rust explain entry selection for a single rule or a spec with functions"
  - "how does Rust correlate filtered compiled matchers to public regex slots"
  - "why does Rust omit regex declarations that share a source line"
  - "how does Rust retain the byte range of each grouped regex declaration"
  - "how does Rust link a named selector to the compiled matcher"
date: 2026-09-07
status: current private static foundation consumed through admitted public static/runtime query
tags: [rust, semantic-introspection, records, relations, source-map, diagnostics, privacy, immutability]
evidence: rust/linkedspec-runtime/src/semantic_index.rs; rust/linkedspec-runtime/src/semantic_index/static_projection.rs; docs/tasks/FUTURE-PARITY-BACKLOG.md leaf .10.4.2
reverify: "bash tools/run_cargo_local.sh test --locked --offline --manifest-path rust/Cargo.toml -p linkedspec-runtime semantic_index::static_projection::tests; bash tools/run_cargo_local.sh test --locked --offline --manifest-path rust/Cargo.toml -p linkedspec-runtime --test semantic_index_foundation; bash tools/run_python_project_data.sh tools/check_semantic_introspection_contract.py"
---

`linkedspec_runtime::semantic_index::SemanticIndex` now builds and retains a private static projection after its
source/outcome snapshot is fixed. Parsed authored source supplies line-aware rule, slot, edge, and lifecycle
correlation; typed `CompiledSpec` plus effective-entry and generated-plan authority supplies canonical root,
family, cursor, repetition, slot ownership, resolved topology, lifecycle presence, value shapes, and order. The
projector combines those owners into plain serializable v1 spec/source/rule/regex-slot/edge/lifecycle records and
static relations. It does not serialize parsed nodes, compiled regexes, `CompiledSpec`, object identity, or paths.

Source correlation reuses the foundation's immutable accepted text, canonical UTF-8 bytes, and exact source map.
Projection retains complete private references so the `.10.4.4` query evaluator can apply the caller's immutable
`none`/`identity`/`span`/`text` ceiling structurally. No public projection accessor exists: capabilities and query
consume only a fresh private clone and cannot bypass the construction ceiling. Returned response values are owned,
and mutation does not alter the index.

Failure normalization is explicit rather than accidental. Rust validation can report
`bare_edge_target_undefined` at `normalize_edges`, while direct compiled validation can report
`regex_slot_identity_invalid`. When either seam represents the accepted failed fixture's unknown authored target,
the projector emits neutral `unknown_rule_reference` at phase `compile`, retains exact rule/missing-rule fields and
source evidence, and adds the canonical dependency-resolution decision and ordered explanation relations.

Five internal exact-oracle tests materialize private source keys and deep-compare the entire graph fixture,
Unicode privacy fixture at text and identity construction ceilings, failed compilation, and the runtime fixture's
static half with `linkedspec-semantic-model-v1`. A fifth boundary test proves clone isolation and rejects host
objects and paths. Calls/staged/generated detail beyond static plan identity is composed by `.10.4.3`; public
static query is exact under `.10.4.4`, runtime derivation is exact under `.10.4.5`, and composed Rust admission
`.10.4.6` subsequently advances only Rust to rollout 3/9 and admission 2/6. See [[rust-semantic-query-evaluator]],
[[rust-semantic-runtime-observation]], [[rust-semantic-call-staged-projection]],
[[rust-semantic-index-source-foundation]],
[[rust-semantic-introspection-authority-map]], [[semantic-introspection-neutral-contract]], and
[[perl-semantic-static-projection]].

## September 7 static prefix and actual failure controls

`SESSION-STARTUP-READING.3.3.32` reads static_projection.rs 1–808. Compiled projection cross-correlates
parsed/scanned/compiled rule and edge owners, registers retained source references, derives shapes, and emits
canonical contains/dispatches_to/selects_regex relations before call/staged extension. Failed construction retains
parsed rules and raw diagnostic facts, with dependency explanations gated specifically by unknown_rule_reference.

Four fresh native public constructor/query controls distinguish the real paths. Bare Missing maps correctly
to unknown_rule_reference with its exact source and dependency explanation. Child[5] with a declared one-slot
Child instead fails earlier at resolve_selector with regex_slot_index_out_of_range; projection preserves that
code, fields, exact arrow excerpt and no false dependency explanation. Child[0] compiles. The source-only concern
that this authored invalid slot would reach the broad regex_slot_identity_invalid mapping is therefore ruled
out for this normal constructor path; no repair to that mapping is justified by this control.

The fourth token-return source unexpectedly compiles, and paired follow-up execution isolates .68 token-use
integration from this failure projector. See [[rust-recognition-token-variable-use-gap]] and its exact artifacts.
Current semantic 6/20/128 and diagnostic3/11/6/8/20 pass; the five original static tests were not rerun here.
The scanner/shape/explanation suffix from 809 onward remained unread at that checkpoint; its completion follows.

## September 7 grouped source/selector evidence

`SESSION-STARTUP-READING.3.3.33` records five paired public queries and three paired Get/CLI controls
in [[semantic-grouped-edge-source-correlation-gaps]]. Rust substring matching loses an explicit Child selector
after ChildLong; Perl joins flattened grouped edges to physical members and loses the second source/index.
All shared-selector execution controls still return b. Task .70 owns correlation and the separately observed
Rust per-target-selector prefix acceptance. No runtime repair or other-backend outcome is inferred.

The full 1,720-line static projector is now read. Scanning groups parsed elements by authored line, handles
quoted text and a leading regex while finding member bounds, and derives source spans through the captured
byte/scalar map. Shapes use explicit non-default repetition, first known E return/edge shapes and homogeneous
array element shapes. Records sort by kind/order/id; relations by source-record rank, kind, target rank and id.
Nine current internal tests cover graph/privacy/failure/runtime-static/calls, typed order, Unicode/interleaved
source and clone isolation; they were read, not freshly run. The earlier five-test milestone remains historical.

## November 30 entry explanation coverage

`LUA-STARTUP-READING.2.19.4.3` removes the rule-count and function-registry
conditions in `build_compiled`. The existing ordered decision and steps now
use the selected rule and header for every successful compiled outcome. Before
the change, seven of ten success shapes lacked entry evidence at both text and
none. An unknown selector keeps its failed snapshot. The public regression
also checks native and raw-neutral identity, header spans and source redaction.

The four affected fixture profiles compare complete projections after adapting
the authored graph entry example to the selected rule and neutral kind order.
The native admission suite preserves all twenty frozen response digests.

## December 7 default action shapes

`JULIA-STARTUP-READING.2.16.8.4.1` reproduces the first-known-edge default through
the native Rust parser and public semantic queries. At `12bf5a63d`, the parser
returns 7 for `y` in the choice between `return("one")` and `return(7)`.
The rule query reported string. Unknown alternatives and nested collection
disagreements had the same cause.

`rule_value_shape` now compares complete descriptors using `common_shape`.
Disagreement yields unknown. Explicit repetition keeps its array, and a
known `E` return still supplies the static default. Run the
`static_rule_default_considers_every_action_branch` test in the native
`semantic_index_runtime_observation` suite to reverify the nine cases.

## December 7 filtered and grouped matchers

At `136272993`, the parser returns 7 for `Top -> Child[1]` on `y` if
`Child` has `/x/ -> Other[0]` followed by `/y/`. The public constructor
fails while comparing retained `/y/` to compiled position 0. The private
projection now binds each published slot to its compiled declaration row.
Indexed edges and observed events reuse that binding. Public slot order
stays dense. Hidden and wrong positions have no valid observation evidence.
The focused test `filtered_matchers_preserve_static_and_observed_compiled_positions`
in `semantic_index_runtime_observation` checks native and public behavior.

`JULIA-STARTUP-READING.2.16.8.4.6` owns the grouped declaration gap. Use
`Top::|\n -> Child[1] { return(7) }\nChild:OR /a/ /b/\n` and input `b`.
Both the grouped form and a separate-line control return 7 and emit
`Child[1]`. The grouped form publishes one slot and no indexed selection,
then rejects the native event. The separate-line form publishes both slots
and derives the observed index. `scan_member` retains only the first
parsed regex per physical line, omitting later declarations and their spans.

## December 8 grouped declaration ranges

At `fc7684991`, public queries fail across five grouped cases while native
execution returns 7 and records the intended matcher. `.4.6` captures
each declaration's byte range from the parser's exact remaining source.
The function-extraction mask retains scalar positions, so offsets are
mapped back to the original bytes before static projection. The projector
correlates declarations with compiled slots in authored order. For grouped
lines, each published slot gets its own range and cross-rule action anchors
filter only their owning matcher. Single-regex member excerpts keep their
prior granularity.

`grouped_regex_declarations_keep_distinct_source_ranges` covers separate
ranges for duplicate patterns, a named Unicode declaration with CRLF,
same-line and multiline lifecycle decoys, Unicode function masking, and a
filtered matcher between two retained slots. It runs the native parser
and verifies that the observed event points to the exact static range.

## December 8 typed Rust selectors

At `4c3030890`, five named selector forms run and emit the expected raw
slot, but static projection labels them `direct` and derivation rejects
the events. A numeric zero selector is the matching control. The scanner
formerly inferred selectors by matching bracketed digits after a target
substring. `.4.7` uses `AcodeEntry.selector_kind` and `child_regex_idx`
for edge form and selected-slot evidence. A same-rule named anchored edge
also retains its matcher through the compiled parent binding.

`named_selectors_use_typed_resolved_slots_in_static_and_observed_queries`
checks reordered declarations, numeric zero, same-line and self-target
forms, and a shared named selector over prefix-sharing labels. The
wider grouped parser and carrier work remains with startup `.70`.
