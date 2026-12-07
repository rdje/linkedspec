---
id: perl-semantic-static-projection
title: Perl semantic static records compose descriptor, source, and failure authorities
answers:
  - "does the Perl semantic index retain static records"
  - "which authority owns Perl semantic rule and edge records"
  - "how are Perl semantic regex slot ids kept distinct"
  - "how does Perl semantic introspection normalize unknown rule failures"
  - "does a self-indexed semantic edge dispatch to its own rule"
  - "are Perl semantic capabilities and query public yet"
  - "what does semantic_index_perl_static_projection test"
  - "how does Perl infer the default result shape of mixed action branches"
date: 2026-09-07
status: current private static foundation; public query/runtime layers and composed admission added separately
tags: [perl, semantic-introspection, records, relations, source-map, diagnostics, immutability]
evidence: perl/LinkedSpec/SemanticStaticProjection.pm; perl/LinkedSpec/SemanticCallProjection.pm; perl/LinkedSpec/SemanticIndex.pm; t/semantic_index_perl_static_projection.t; t/semantic_index_perl_calls_projection.t; FUTURE-PARITY-BACKLOG.10.3.2.1; FUTURE-PARITY-BACKLOG.10.3.3.1.1
reverify: bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/semantic_index_perl_static_projection.t && bash tools/run_python_project_data.sh tools/check_semantic_introspection_contract.py
---

`LinkedSpec::semantic_index(...)` now retains a private clone-safe static projection. The descriptor owns compiled
rule order, family/cursor/repetition, edge ownership, and resolved topology; accepted decoded source plus
`SemanticSourceMap` owns authored direct/indexed forms and exact UTF-8 ranges; runtime context owns failed-
compilation fields. The projector normalizes those authorities into v1 spec/source/rule/regex-slot/edge/lifecycle/
diagnostic/decision/explanation records and static relations without serializing coderefs, compiled regexes, AST/
IR layouts, object identities, or paths.

Duplicate regex patterns retain separate zero-based authored slot ids. Indexed edges select the named slot; a
self-indexed edge has `selects_regex` but no redundant `dispatches_to` self-relation. Failed default-family bare
edges retain `action` intent and normalize `bare_edge_target_undefined` to portable `unknown_rule_reference` with
source-aware decision/explanation evidence. Neutral booleans remain `JSON::PP::Boolean` values through immutable
copying.

The focused static test deep-compares graph, privacy full/limited, failed compilation, and the runtime fixture's
static half with `linkedspec-semantic-model-v1` after materializing source refs. Compiled sources with functions now
delegate their typed call/binding/staged/generated rows to the separately tested call projection. Public
`capabilities`/`query` are supplied by `.10.3.4`; execution observations are an additive derived layer supplied by
`.10.3.5`; one exact consumer admits their composition in `.10.3.6`. MCP and later backends remain separate. See
[[perl-semantic-index-source-foundation]], [[perl-semantic-query-evaluator]],
[[perl-semantic-runtime-observation]],
[[perl-semantic-introspection-admission]],
[[perl-semantic-call-staged-projection]], [[semantic-introspection-static-rule-authority]], and
[[semantic-introspection-neutral-contract]].

## September 6 complete static-owner reading

`SESSION-STARTUP-READING.3.2.44` reads all 1,067 source lines (34,029 bytes) at unchanged baseline
baeb984e, plus the complete 155-line static test. The preceding canonical static suite passes five
top-level tests with unchanged inputs. Descriptor/source joining, exact duplicate/indexed slot identity,
canonical records/relations, function masking, and detached source authority retain their existing owners.

The supported unknown-rule fixture does not prove all failed-compilation causes: the actual diagnostic
survives, but unrelated failures acquire a fabricated dependency decision and explanation. Two exact public
controls clarify this boundary in [[perl-semantic-compile-failure-diagnostic-drift]], owned by .23.
The empty-function call gate remains .22, and explicit header-inline lifecycle loss remains .43 in
[[perl-semantic-inline-header-lifecycle-loss]]. Four earlier inline/bare controls and two descriptors
remain exact unchanged evidence; no bare-marker inference or unmeasured backend behavior is added.
The separate API/runtime/MCP owners above are implementation boundaries, not claims of current
unimplemented rollout; current semantic admission is complete while these specific defects remain open.

## September 7 grouped source/selector evidence

`SESSION-STARTUP-READING.3.3.33` records five paired public queries and three paired Get/CLI controls
in [[semantic-grouped-edge-source-correlation-gaps]]. Rust substring matching loses an explicit Child selector
after ChildLong; Perl joins flattened grouped edges to physical members and loses the second source/index.
All shared-selector execution controls still return b. Task .70 owns correlation and the separately observed
Rust per-target-selector prefix acceptance. No runtime repair or other-backend outcome is inferred.

## December 7 action-derived defaults

At `774da8c6d`, a Perl choice with `/x/ -> Top[0] { return("one") }`
and `/y/ -> Top[1] { return(7) }` returned `7` on y. The static rule,
execution and final event reported `string`. Explicit `OR{2}` on yy
returned `[7,7]` and reported an array of strings. An action returning
`[1, 2]` supplies an unknown edge shape in the current call projector.
That branch also inherited the sibling's string default.

`JULIA-STARTUP-READING.2.16.8.1` compares the complete v1 action shape records
in `perl/LinkedSpec/SemanticStaticProjection.pm`. The rule retains a known
authored E shape. With no known E shape, differing action records give unknown.
A repetition with mixed shapes retains its array with unknown elements.
`t/semantic_index_perl_runtime_observation.t` exercises each result and cursor
alongside its static and observed shape. Leaf `.2.16.8.2` owns the distinct
case where an observed early exit preempts the known default.
