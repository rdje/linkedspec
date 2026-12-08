---
id: parser-authoring-dbinp-intake
title: Parser authoring and spec-backed service workflows have deferred design owners
answers:
  - are generic or parameterized LinkedSpec rules planned
  - can reusable rule libraries be shared between spec files
  - is a programmatic parser builder already implemented
  - does LinkedSpec require a physical spec file
  - can an agent create and debug a parser entirely through MCP
  - where are the DBINP parser authoring ideas tracked
  - where is the spec backed parsing service proposal tracked
  - can callers walk and rewrite the AST returned by a spec
  - how should post parse refinement preserve source provenance
  - what operational guarantees does the parser service proposal need
  - where is the structured format parse to consumption workflow planned
  - is a graphical UX for reviewing or authoring spec files planned
date: 2026-11-24
status: proposed investigations; no implementation activation
tags: [authoring, generics, libraries, builder, mcp, roadmap, discussion, ast, service, provenance]
evidence: "Director DBINP discussion preserved in commit d6f37492505661c87c06c112126da101308ec6e4; SESSION-STARTUP-READING.3.3.43 routes three proposals to PARSER-AUTHORING-APIS. Existing foundations are ADR 0013 design-only composition, ADR 0022 native in-memory source, ADR 0037 construction/runtime observability and ADR 0054 thin read-only MCP."
evidence_update_2026_11_24: "PARSER-AUTHORING-APIS.7 records the director's DBIQNP service/AST discussion after clean arity checkpoint2700aaff9. Assessments .8-.12 are deferred; DART-STARTUP-READING.2.15.4 remains the next product repair. No runtime, API, schema, transport or performance claim is added."
reverify: "rg -n 'PARSER-AUTHORING-APIS|proposed|DBINP|in-memory|read-only' docs/tasks/PARSER-AUTHORING-APIS.md docs/knowledge/spec-import-composition-contract.md docs/knowledge/native-in-memory-backend-contract.md docs/knowledge/mcp-native-server-topology.md"
---

# Three related proposals, with distinct existing foundations

`PARSER-AUTHORING-APIS` captures the director's brainstorming without activating implementation. Its three
investigations are proposed; approval of the separate format/language coverage matrix does not adopt these APIs.

| Owner | Proposal | Existing foundation and boundary |
| --- | --- | --- |
| `.1` | Reusable rule libraries and static rule parameters across specifications | ADR `0013` accepts the design of aliased imports and structured includes; those directives remain unimplemented. Parameterization adds specialization, naming, hygiene, state/result contracts and bounded recursion questions. |
| `.2` | Idiomatic native builders for dynamically assembled parser descriptions | ADR `0022` already permits in-memory source on all five backends without a physical `.spec` file. Public AST/compiler seams are structural foundations; they do not establish a stable cross-backend fluent builder. |
| `.3` | An agent constructs, inspects, executes and debugs parsers through native APIs and MCP | Current MCP exposes capabilities/query on host-registered immutable semantic indexes. Authoring, compilation, execution and complete debugger sessions are separate proposed capabilities. |

Illustrative generic factories such as `Separated<Item, Separator>` or `Delimited<Open, Body, Close>` are
discussion notation only. Investigation must distinguish static rule parameters from runtime value arguments,
preserve ordinary rule-entry and outgoing-edge semantics, define exports/private helpers and invocation-local
state, and retain result/capture/span contracts plus reproducible dependency and specialization fingerprints.

A builder would feed the same validated logical specification model as text parsing. Potential uses include
schema/configuration-derived grammars, protocol dialects, visual editors, grammar transformations and reusable
rule factories. Preserve full `.spec` support, portable actions, logical source/node identity and immutable
compiled snapshots. Semantic source export may aid review; objects without original source cannot promise exact
original formatting. No performance or hot-mutation guarantee is adopted.

The proposed agent loop is construct, validate, inspect, run, diagnose and revise. Native APIs would own every
operation, with thin MCP transport, separate operation capabilities, resource bounds and explicit revision/node/
run identity. Construction and execution tracing are valuable existing directions, but debugger stepping,
breakpoints and session lifecycle require their own defined semantics. A physical spec file need not be the
authoring input; this does not waive repository-local storage policy for any generated data a workflow creates.

Related: [[spec-import-composition-contract]], [[native-in-memory-backend-contract]],
[[mcp-native-server-topology]], [[post-parity-structured-text-program]].

## Graphical spec review and authoring — December 8

The director raised a long-term graphical `.spec` review and authoring
experience, after the current roadmap. A review example could link
the source, a rule graph around the selected rule, diagnostics, and one
sample input. Selecting an observed match would highlight its exact
matcher in the source. Real structured-format specs can ground that design.

Later graphical editing could use narrowly scoped changes, with `.spec`
as the authoritative source and a preview of the source diff. Preserve
comments, formatting, and constructs the editor does not directly edit.
This discussion records a possible direction alongside the deferred
authoring agenda. No implementation or roadmap change is adopted.

## Spec-backed parsing service and returned-data agenda — November24

The director's north star is a useful, trustworthy parsing service derived from authored specifications.
The assessment must judge the complete caller workflow, including returned data and later refinement,
rather than treating a feature inventory as proof of a production-ready experience. The director explicitly
expects critical, objective, honest engineering judgment and proactive ideas: challenge assumptions,
distinguish implementation from proof and proposals, and own concrete follow-up work. These are deferred
design questions, not adopted interfaces or permission to interrupt current product repairs.

Current foundations must retain their boundaries. A specification returns its authored value; an AST is one
possible result. Host callers can operate returned data. The documented Hash/Array leaf helpers recurse into
their own container kind and treat the other aggregate as a leaf; that is not a general mixed semantic-node
visitor. Public exact `parse_job(...)` assignment already requests source-bound child work after a parent AST
returns, using caller-frozen compiled authority. Its inert markers do not grant authority or retain a live cursor.
See `docs/linkedspec-book/src/dsl/values-containers-and-flow-helpers.md` (tree section) and
`docs/linkedspec-book/src/compiler/staged-ast-enrichment.md` for these existing contracts.

Each owner below must inventory current entry points and known repairs, produce accepted/rejected worked
examples, settle decisions it can justify, and split agreed implementation/proof into bounded leaves.
Ask the director only for unresolved product choices. Existing behavior must remain distinct from proposals.

| Deferred owner | Assessment and required decisions |
| --- | --- |
| `PARSER-AUTHORING-APIS.8` — lifecycle/results | Describe prepare/compile/invoke/result through current native APIs. Resolve reusable program versus fresh invocation state, parser/version/capability identity, acceptance versus payload and full consumption, result kinds and diagnostic channels. Propose one small caller flow; optional output descriptions must preserve arbitrary existing return values. No universal AST schema or concrete API names are selected. |
| `.9` — mixed AST operations | Assess mixed Array/Hash traversal and semantic-node/child adapters, enter/leave/skip/stop, path/parent/kind context, selection and explicit replacement/publication. Settle mutation, ownership and source origins before efficiency claims. Produced-data ASTs differ from the grammar semantic index. Closures are not an assumed prerequisite. |
| `.10` — provenance/refinement | Build on exact `parse_job`, frozen compiled authority, typed spans and deterministic scheduling. Resolve retaining inert provenance/sidecars and requesting later bounded refinement; specify source units, derived text, child diagnostic rebasing and transformed-node origins. Preserve exclusions on live cursors, transactions, ambient loading and marker-forged authority. |
| `.11` — guarantees | Map current admissions and repair owners before promising reuse, concurrency, cancellation, resource ceilings, determinism or isolation. Distinguish trusted-spec/raw-host execution and cooperative versus hard bounds. Define compatibility and minimal overhead measurements with existing benchmark/resource owners. No sandbox, streaming, incremental parsing or universal timeout guarantee follows from this proposal. |
| `.12` — worked workflow | Select one bounded structured-format objective under existing readiness gates: parse a mixed AST, retain source/provenance, refine an actual embedded region, query/rewrite nodes, and check rejection/child diagnostics and later healthy reuse. Judge spec clarity, useful output, source fidelity and measured costs. Reuse `STRUCTURED-TEXT-FORMAT-PROGRAM.1` and existing readiness ownership; do not duplicate or activate the full catalog. |

For example, a future assessment could follow a document containing an embedded expression from preparation
through parsing, finding that region, child refinement, selecting a semantic node and producing a changed tree.
It must distinguish a changed tree from regenerated source text and specify where source origins remain valid.
This is a proposed workflow to prove, not a claim that a current single API supplies all those operations.
Native APIs should own parsing semantics; business logic, storage, hosting and orchestration remain caller or
adapter responsibilities unless a later requirement explicitly changes that boundary.

The two original queued DBIQNP records are preserved below by intake `.7`.

- DBIQNP2026-11-24 service direction: .spec-backed reusable parsing services should make prepare/parse/result/AST-refinement workflows simple. Director requests proactive useful ideas. Assess prepared-parser interfaces, provenance-preserving results and mixed AST operations with worked examples, tradeoffs, bounded slices and measured costs. Structured formats are the intended proving ground. No concrete API/transport/schema or implementation is adopted; current product work continues.

- DBIQNP2026-11-24, discussion only; no pivot/API approval: assess post-return AST consumption under future PARSER-AUTHORING-APIS intake after a clean handoff. Current leaf helpers traverse only same-kind containers (book values-containers-and-flow-helpers, tree section); public staged parse_job refines source-bound islands after parent AST return (compiler/staged-ast-enrichment). Proposed assessment: mixed-container traversal with semantic-node adapters, enter/leave/skip/stop, kind/path selection, explicit rewrites and retained provenance/caller-frozen parser authority. Prove one parse/find/refine/query/transform workflow and measure costs before claiming elegance/efficiency; closures are not selected as a prerequisite. Current arity repair continues.
