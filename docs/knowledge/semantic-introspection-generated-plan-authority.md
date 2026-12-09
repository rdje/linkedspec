---
id: semantic-introspection-generated-plan-authority
title: Semantic generated-plan facts come from the actual generated-source-v2 family authority
answers:
  - what independently validates semantic introspection generated plan families
  - why did the semantic calls snapshot incorrectly say and_acode
  - what generated plan family does the calls and staging fixture use
  - is and_acode a valid LinkedSpec generated source v2 family
  - can semantic model and response hashes hide generated plan family drift
  - which task corrected the semantic generated plan oracle
date: 2026-07-21
status: current corrected neutral authority boundary; private Perl, Rust, Dart, and Julia projectors consume retained owners
tags: [semantic-introspection, generated-source, handler-family, oracle, mutations, parity]
evidence: "FUTURE-PARITY-BACKLOG.10.3.3.0 compared exact LinkedSpec::Get(return_descriptor) selected_handler_variant and independently loaded emit_generated_source metadata with linkedspec-rule-local-cursor-v1 generated_source_v2 before adapter implementation. The calls fixture selects _default and emits default; and_acode is absent from the ten-family v2 vocabulary. FUTURE-PARITY-BACKLOG.10.3.3.1.1 moves handler-variant classification and contract identity behind LinkedSpec::GeneratedSource owners shared by Compiler and the private semantic projector."
reverify: "bash tools/run_python_project_data.sh tools/check_semantic_introspection_contract.py && perl -Iperl -MLinkedSpec -e 'print q{use TOOLBOX emit_generated_source metadata probe for calls_and_staging.spec}'"
---

# Semantic Introspection Generated-Plan Authority

The semantic model describes a generated artifact; it does not get to invent that artifact's family. For
`calls_and_staging.spec`, the exact Perl descriptor selects `_default` for `Top`, and independently loaded
generated-source-v2 metadata reports the plan row family `default`. The admitted rule-local contract identifies
`default` as one of the five seek families in the exact ten-family v2 vocabulary.

The original neutral row said `and_acode`. That spelling is not a v2 family at all (`and_acode_seq` is the valid
sequential-AND family), and the default source header does not select an AND handler. The checker now reads the
external generated-source-v2 authority, requires the exact default entry header and artifact contract/format,
checks membership in the ten-family vocabulary, and rejects both the old illegal value and a coordinated valid-
but-wrong family even if response hashes are refreshed.

The private Perl calls/staging projector now consumes this correction without duplicating the family table:
`LinkedSpec::GeneratedSource` owns both contract identity and handler-variant classification, while `Compiler` and
`SemanticCallProjection` delegate to it. This refactor preserves emitted behavior and keeps implementation source
outside the semantic record. The later Perl query leaf exposes that record through the public immutable evaluator;
runtime observation is now supplied separately by `.10.3.5`. Rollout and backend admission remain pending.

Rust and Dart retain the same exact family through their typed generated-plan authorities. Julia `.10.6.4.2`
validates `GENERATED_SOURCE_CONTRACT`, `GENERATED_SOURCE_FORMAT`, caller logical identity, complete compiled label
order, and one selected entry row directly on its retained `SemanticGeneratedPlanInput`; it emits only the selected
`default` family. It does not rerun the plan builder or source emitter, so the semantic model cannot silently
reclassify the plan or acquire generated implementation text.

## December 9 rule-only plans

Startup .22.3.1 exposes the selected native plan in compiled snapshots.
Perl's independently loaded emitted metadata and Dart's public plan
accessor report `and_acode_seq` for the graph's marked `Top`, `rep_acode`
for the runtime fixture, and `default` for the privacy fixture. For graph
`Child`, prerequisite .22.3.1.1 restores the Perl regex-only handler so its
actual emitted family agrees with Dart's `rep_acode`.

The rule-only projections add one `generated:handler_plan:0` and one
`generated_as` relation from `spec:0`. Their source fields are null.
Selecting an entry publishes that row's family. The failed projection
retains its diagnostic-only behavior. The four exact static or observed
model snapshots add the plan, and the 20 existing query digests stay exact.

Related facts: [[semantic-introspection-neutral-contract]], [[semantic-introspection-static-rule-authority]],
[[perl-semantic-introspection-authority-map]], [[perl-generated-source-contract-v2]].
