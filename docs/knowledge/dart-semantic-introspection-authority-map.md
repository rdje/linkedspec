---
id: dart-semantic-introspection-authority-map
title: Dart semantic introspection must compose typed compiler authorities after Unicode label closure
answers:
  - "which Dart authorities can build the semantic index"
  - "can Dart parse the semantic privacy fixture Töp"
  - "does Dart silently truncate Unicode action or blind targets"
  - "does Dart validate rule labels in deserialized ASTs"
  - "where do Dart semantic source spans need to come from"
  - "what Dart failure does failed.spec report"
  - "does Dart already have a semantic observation sink"
  - "where can Dart semantic slot events be captured"
  - "are the spec_spec corpus fixtures current with specs/spec.spec"
  - "does the Dart 105 fixture corpus prove the current self-hosted grammar"
  - "does Dart execute freshness-locked current specs/spec.spec"
  - "can Dart generated metadata reconstruct a semantic index"
  - "does Dart compiled state preserve Unicode rule labels"
  - "which Dart routes prove exact Unicode rule label identity"
  - "are Dart function helper lifecycle fluent and mark identifiers widened by Unicode labels"
  - "is the Dart Unicode rule-label prerequisite complete"
  - "is specs/spec.spec aligned with Unicode rule labels"
  - "what are the Dart semantic introspection implementation leaves"
  - "how is the Dart semantic source foundation split"
  - "does Dart have a semantic source index"
  - "how does Dart map semantic UTF-8 byte and Unicode scalar positions"
  - "does Dart semantic index construction parse and compile source"
  - "what does Dart semantic compilation snapshot expose"
  - "what happens when Dart semantic compilation fails"
  - "how does Dart infer the default shape of mixed action branches"
  - "how does Dart retain generated semantic plan input"
  - "does Dart semantic index construction execute target spec"
  - "is the Dart semantic source outcome foundation complete"
  - "which authorities own the Dart semantic static projection"
  - "how many exact Dart static construction targets exist"
  - "how is the Dart static semantic projection split"
  - "how must Dart normalize the failed semantic fixture"
  - "does Dart have an exact private compiled static semantic graph"
  - "how does Dart correlate repeated lifecycle markers with compiled payloads"
  - "does Dart static projection enforce text and identity privacy ceilings"
  - "does Dart normalize static failure while preserving the native foundation diagnostic"
  - "does the Dart runtime fixture have a static projection before observations"
  - "does Dart private semantic projection leak host objects or mutable owner state"
  - "is the Dart private static semantic projection composition-closed"
  - "which Dart authorities own semantic calls and staged projection"
  - "does Dart CompiledSpec definition order include function shells"
  - "are Dart function definition source spans exact character ranges"
  - "how must Dart correlate ActionIR call spans to authored source"
  - "how is Dart semantic calls projection split"
  - "does Dart semantic introspection project typed functions helpers calls and bindings"
  - "how many records and relations are in the Dart non-staged calls core"
  - "how does Dart semantic call projection resolve user functions before helpers"
  - "does Dart typed call projection preserve Unicode byte and scalar source evidence"
  - "does Dart semantic introspection distinguish staged payload parse job and result"
  - "how does Dart project generated handler plan provenance"
  - "is the Dart private calls projection exact at 22 records and 25 relations"
  - "does Dart staged semantic projection expose body AST or generated source"
  - "is the Dart calls staged generated semantic parent composition closed"
  - "which fact card owns the Dart semantic query authority split"
date: 2026-07-22
status: current
tags: [dart, semantic-introspection, unicode, rule-labels, source-map, diagnostics, runtime, generated-source]
evidence: docs/tasks/FUTURE-PARITY-BACKLOG.md leaves .10.5.0, .10.5.0.2.0-.4, .10.5.1.0-.3, .10.5.2.0-.3, and .10.5.3.0-.3; docs/decisions/0012-staged-linked-parsing-architecture.md; docs/decisions/0049-versioned-semantic-introspection-model-and-thin-mcp.md; docs/decisions/0051-unicode-17-xid-continue-rule-labels.md; capability_conformance/semantic_introspection_model.json; capability_conformance/unicode_rule_label_contract.json; specs/spec.spec; tools/gen_oracle_corpus.pl; rust/linkedspec-runtime/tests/corpus/spec_spec_*/input.spec; dart/lib/src/semantic/semantic_index.dart; dart/lib/src/semantic/semantic_static_projection.dart; dart/lib/src/semantic/semantic_call_projection.dart; dart/lib/src/semantic/sha256.dart; dart/test/semantic_index_source_foundation_test.dart; dart/test/semantic_index_compilation_foundation_test.dart; dart/test/semantic_index_static_graph_test.dart; dart/test/semantic_index_call_projection_test.dart; perl/LinkedSpec/SemanticStaticProjection.pm; rust/linkedspec-runtime/src/semantic_index/static_projection.rs; rust/linkedspec-runtime/src/semantic_index/call_projection.rs; dart/lib/src/parser/unicode_rule_label.dart; dart/lib/src/parser/spec_parser.dart; dart/lib/src/parser/user_function_definition_parser.dart; dart/lib/src/validation/spec_validator.dart; dart/test/unicode_rule_label_routes_test.dart; dart/test/unicode_rule_label_identity_routes_test.dart; dart/test/unicode_rule_label_negative_isolation_test.dart; dart/lib/src/compiler/compiled_spec.dart; dart/lib/src/action; dart/lib/src/parser/staged_parser_registry.dart; dart/lib/src/io/spec_loader.dart; dart/lib/src/source_emitter.dart; dart/lib/src/runtime/interpreter.dart
reverify: "shasum -a 256 specs/spec.spec rust/linkedspec-runtime/tests/corpus/spec_spec_*/input.spec; bash tools/run_python_project_data.sh tools/check_semantic_introspection_contract.py; bash tools/run_python_project_data.sh tools/check_unicode_rule_label_contract.py; cd dart && bash ../tools/run_dart_project_data.sh test test/semantic_index_source_foundation_test[.]dart test/semantic_index_compilation_foundation_test[.]dart test/semantic_index_static_graph_test[.]dart test/semantic_index_call_projection_test[.]dart test/action_contracts_test[.]dart test/user_function_definition_shell_test[.]dart test/staged_parser_registry_test[.]dart test/unicode_rule_label_identity_routes_test[.]dart test/unicode_rule_label_negative_isolation_test.dart && cd ..; bash tools/run_dart_local.sh; rg -n '\\\\w|isRuleLabel|takeRuleLabelPrefix|RuleHeader.fromJson|EdgeTarget.fromJson|BareEdgeTarget.fromJson|traceRegexSlotSelected|compiledRuleOrder|buildGeneratedRulePlan|sourceText' specs/spec.spec dart/lib/src -g '*.dart' -g '*.spec'"
---

Dart already owns most semantic meaning in typed, reusable layers. Staged parsing produces `SpecFile` rules and
function sidecars; validation owns accepted topology and `SpecPortableDiagnostic`; `CompiledSpec` owns definition
and compiled order, entry selection, exact rule keys, families/cursor policy, authored regex slots, normalized
action/blind edges, lifecycle payloads, typed ActionIR, and the function registry. `buildGeneratedRulePlan` owns
the existing generated-v2 ordered `{label, family}` plan. Descriptor JSON is a compatibility projection, not the
semantic schema, and neither AST JSON nor emitted Dart implementation source may cross the semantic API.

The behavior-free `.10.5.0` probe established these exact audit-time boundaries:

- `graph`, `calls_and_staging`, and `runtime` parse, validate, compile, rebuild through `SpecFile` JSON, and retain
  ordered generated plans; the runtime fixture returns `["A","B"]`;
- `failed.spec` reports `bare_edge_target_undefined` at `normalize_edges`, so Dart needs the same deliberate
  `unknown_rule_reference` / `compile` semantic normalization already required on Rust;
- `privacy.spec` fails before validation at `Töp::` because `spec_parser.dart` uses host `\w` for declarations;
- action and blind references are worse than a clean rejection: `-> Töp` and `=> Töp` parse as target `T`, while
  a bare `Töp` line remains raw; and
- a deserialized/programmatic AST containing invalid label `Top-Rule` passes `validateSpec` and compiles. The
  validator checks existence/collisions but does not apply ADR `0051` to declarations or references.

Once a valid Unicode label is supplied programmatically, current compiled maps, descriptor output, generated plan,
emitted source, and explicit selector preserve `Töp` exactly. That proves these consumers should compare immutable
strings, not reclassify them. The generated Dart Unicode 17 classifier/complete validator/prefix scanner now exists
and is independently locked, including supplementary-safe UTF-16 slicing. Native header/action/blind/bare parsing
consumes it, prevents invalid suffix truncation, and validation rejects invalid declarations/targets from parsed,
JSON-reconstructed, and programmatic ASTs with one portable diagnostic. Function/helper identifiers, lifecycle
markers, fluent methods, and mark names remain separate grammars. All nine positive fixtures and both distinct
pairs now retain exact identity through compiled maps/order, descriptors, generated plans, reconstruction,
isolated emitted-package execution, selectors, diagnostics, traces, strict loading, and primary commands. The
negative/isolation routes now pass all eight contract fixtures across every programmatic and reconstructed
declaration/target role, source/no-prefix boundaries, and primary compilation. Function names and parameters,
helpers, lifecycle markers, fluent methods, and named-mark variables remain on their existing narrower grammars.
Composed complete Dart/package/primary/corpus and canonical proof now close the label prerequisite without semantic
promotion. Behavior-free `.10.5.1.0` freezes the opaque source/outcome boundary and splits it in dependency order:
`.10.5.1.1` owns strict copied decoded/byte input plus the private Unicode source map, `.10.5.1.2` owns the staged
compiled-or-failed authority and generated-plan input, and `.10.5.1.3` owns composed omission-safe proof and parent
closure. No child may infer identity from `LoadedSpec`, because that existing owner couples text to a resolved host
path; the constructor instead requires a caller logical name and invokes no runtime engine.

The audit also found a neutral authority conflict outside Dart's hardcoded parser. ADR `0012` makes
`specs/spec.spec` the first authoritative `.spec` grammar, but its rule-header and edge productions embedded host
`\w`. Shared leaves `.10.5.0.1.0-.1` now resolve that conflict: one generated literal class is independently
checked and consumed at all 12 declaration/reference sites, while Dart derives that atom in its bounded structural
bridge and directly executes current canonical source. The native Dart parser/validator now follow that shared
closure rather than claiming parity from grammar alone.

The earlier apparently green self-hosted corpus did not cover current authority: all four `spec_spec_*` inputs were
stale identical copies. Shared closeout `.10.5.0.1.2` regenerated them verbatim from canonical `specs/spec.spec`,
added byte/hash freshness enforcement, and composed current grammar across Perl, Rust, Dart, Julia, and Lua under
both command environments. Corpus 105/105 now refers to freshness-locked current source rather than the former
snapshot.

Exact source evidence is adapter work. Ordinary Dart rule headers/body elements retain one-based lines, while
`ActionSourceSpan` is local to normalized action text rather than a general source map. Function-definition
sidecars are richer and retain source/body spans, payload/job/result policy, and typed body AST. A semantic
constructor must copy accepted decoded text/canonical UTF-8 bytes plus a caller logical name, build zero-based
half-open byte and one-based Unicode-scalar coordinates, and correlate typed owners without exposing AST layout.
`LoadedSpec` retains exact strict-decoded source but also a resolved host path, so it cannot supply semantic identity
implicitly.

Dart now has the source-and-outcome `SemanticIndex.fromSource` / `SemanticIndex.fromUtf8` foundation. It copies decoded
Unicode scalar text or validated 0..255 bytes, rejects unpaired UTF-16 and malformed UTF-8 before language work,
retains canonical strict bytes plus a private byte/scalar boundary map, and exposes only ceiling-checked immutable
identity, spans, excerpts, and ordered exact lookup. Coordinates are zero-based half-open UTF-8 bytes with one-based
line and Unicode-scalar columns; mid-scalar byte boundaries are typed errors. `none`/`identity`/`span`/`text` are
applied before values leave, source text/bytes/map stay private, and debug output omits caller logical identity.
Construction then invokes staged parsing, validation, compilation with duplicate validation disabled, exact entry
selection, and generated-v2 plan construction exactly once. It retains the typed AST and compiled authority only
privately while exposing detached immutable compilation state/authority/diagnostic, selected-entry identity, and
ordered generated-plan input. Parse, validation, compile, and entry-selection failures are values in a failed
snapshot; portable Dart diagnostics remain exact rather than being prematurely normalized across backends. That
foundation layer adds no target/emitted execution, runtime sinks, trace, records, or query; public static query is
now a separate detached-projection layer under `.10.5.4.3`. Runtime already exposes
authoritative internal evidence:
`_traceRegexSlotSelected` runs after accepted structural slot selection and the entry wrapper constructs the final
`RuntimeParseResult`. Text trace and `RuntimeDiagnosticOutputSink` are different products. A later leaf must add an
optional invocation-local typed semantic sink at those seams and derive a new immutable observed index; query must
remain unable to execute.

The safe split is shared executable-label authority, Dart Unicode-label parity, opaque source/outcome foundation,
static projection, call/staged/generated projection, immutable query, typed runtime observation, and one composed
admission consumer. All of those leaves now pass. Dart admission advances governance to 6 fixture groups / 20 exact
queries / 81 rejected mutations, rollout 4 complete / 5 pending, and native admission 3 complete / 3 pending. See
[[unicode-rule-label-contract]], [[semantic-introspection-neutral-contract]],
[[outward-descriptor-is-not-semantic-wire-model]], [[dart-compiled-spec-state]],
[[dart-function-definition-shell-projection]], [[dart-generated-source-v2-rule-local-cursor]],
[[dart-runtime-structured-diagnostics]], [[dart-native-spec-resolution]], and
[[dart-offline-generated-callers-require-dependency-free-package]].

The opaque source/outcome foundation is now composition-closed through `.10.5.1.3`. Exact combined proof covers
strict copied inputs, byte/scalar mapping and ceilings, graph/privacy/failure outcomes, entries and generated plan,
clone/caller isolation, and negative host-state/execution/trace/query topology. Complete Dart remains 308 package,
primary 66x2, and corpus 105/105; rollout/admission deliberately remain 3/9 and 2/6. Static normalized projection
begins independently at `.10.5.2` rather than being inferred from foundation closure.

Behavior-free leaf `.10.5.2.0` freezes the static projection boundary across five exact construction variants:
graph, privacy at `text`, privacy at `identity`, failed compilation, and runtime without execution/event records.
The projection must compose parsed authored order/member intent, typed compiled order/mode/slot/edge/lifecycle
authority, selected-entry identity, accepted source plus exact UTF-8/scalar mapping, and the native portable
diagnostic. It must not serialize `SpecFile.toJson()`, `CompiledSpec.toJson()`, descriptor state, ActionIR, compiled
regexes, generated Dart source, object identity, or paths.

Source correlation groups parsed body elements by authored line and scans the complete trimmed member, converting
Dart UTF-16 code-unit boundaries through the retained scalar/UTF-8 map exactly once. Neutral ids percent-escape
strict UTF-8 bytes. Duplicate authored slots stay distinct; parent matchers attached to cross-rule edges are not
invented as target slots; self-indexed matchers remain structural slots. The foundation's exact native
`bare_edge_target_undefined` / `normalize_edges` diagnostic is deliberately normalized only here to
`unknown_rule_reference` / `compile`, neutral ids/fields, and the ordered dependency decision/explanation.

Implementation is dependency-ordered: `.10.5.2.1` owns compiled graph records/relations/source/evidence,
`.10.5.2.2` owns both privacy ceilings, normalized failure, runtime-static, clone isolation, and host-leak denial,
and `.10.5.2.3` owns composed signoff and parent closure. Query, execution observations, trace, and semantic
rollout/admission remain later leaves.

Leaf `.10.5.2.1` now implements that compiled graph owner. `SemanticIndex` builds one private immutable projection
after its staged outcome, using the accepted source map plus typed `SpecFile`, `CompiledSpec`, and entry selection.
The graph target deep-equals the neutral records, relations, source references, shapes, and entry explanation after
source-reference materialization. A package-internal exact-oracle extension returns only detached plain data and is
omitted from `linkedspec_dart.dart`; public callers still have no record accessor or query. Repeated lifecycle
markers correlate to compiled payloads by source occurrence, not marker-name lookup, so same-marker blocks retain
their distinct value shapes. Descriptor/AST JSON, compiled regex objects, generated implementation, paths,
execution, trace, diagnostic sinks, and runtime observers remain outside the projector. Privacy, normalized
failure, runtime-static, and exhaustive host-leak proof remain owned by `.10.5.2.2`.

Leaf `.10.5.2.2` completes all remaining static construction variants. The `text` and `identity` privacy snapshots
apply their ceiling before projected source evidence leaves the owner. Failed compilation keeps the native Dart
diagnostic intact on the foundation and normalizes only the private projection into the neutral diagnostic,
decision, explanation, ids, fields, and source. The runtime fixture initially contains only static records with
`has_execution: false`; typed observations remain a later immutable derivation. Every oracle result is a fresh
JSON-compatible clone, while recursive tests and static topology deny host objects, owner mutation, public export,
AST/ActionIR/descriptor/regex leakage, execution, paths, trace, diagnostic sinks, and runtime observers.

Composed closeout `.10.5.2.3` proves the private static owner as one surface rather than a collection of passing
leaves. The six-test suite jointly covers all five construction targets and repeated-lifecycle occurrence
isolation. Complete Dart/public/canonical gates pass on the exact final code, including concurrent selector-probe
admission after repair child `.10.5.2.3.0`. Parent `.10.5.2` is therefore closed without exposing a projection or
query, executing a target, enabling trace, deriving runtime observations, or advancing rollout/native admission.
Calls/bindings/staged/generated provenance begins independently at `.10.5.3`.

Behavior-free audit `.10.5.3.0` freezes the next authority boundary. The neutral calls target contains 22 records
and 25 relations. Dart's ordered `UserFunctionRegistry` retains exact shell/body source and staged payload/job/
result sidecars; compiled edge `actionPayload.actionAst` and contract resolution retain typed calls; selected entry
plus the foundation's generated-v2 plan own handler provenance. Staged `body_ast` is exactly reproduced by typed
`parseActionBlock(bodySource)` and is only an internal consistency input, never the semantic wire schema.

Two source traps prevent a direct structural projection. `CompiledSpec.definitionOrder` contains rule labels but
not top-level function shells, and `FunctionDefinition.sourceSpan` / `bodySpan` retain lines rather than exact
character offsets. Exact authored order and function shell range must locate the shell occurrence that encloses the
staged payload's decoded-scalar body span. Rule/function ActionIR spans are local to normalized action text, so the
projector must walk typed outer-before-inner preorder while correlating each occurrence back to the complete
authored edge/shell range; it may not add local offsets blindly. Implementation is split into typed functions/
helpers/calls/bindings `.10.5.3.1`, staged/generated exact 22/25 completion `.10.5.3.2`, and closeout `.10.5.3.3`.

Leaf `.10.5.3.1` now implements the private typed core and deep-equals the neutral 18-record / 16-relation subset
after staged and generated artifact records are deliberately filtered out. Registry functions and parsed rules
merge by exact authored byte start. Typed function-body and compiled-edge ActionIR drive function/helper/call/
binding meaning; contract resolution validates the same bodies; occurrence-safe scanning maps typed outer-before-
inner calls back into each bounded shell or edge. User-function registry resolution precedes the governed helper
fallback, and conservative shapes derive only from typed literals, current bindings, registered returns, and the
three fixture helper contracts.

The interleaved Unicode proof locks the two subtle boundaries together: `Top`, `normalize`, and `Done` keep exact
authored definition order, the function shell creates no false rule edge, and `trim("é")` has distinct correct
UTF-8 byte width and Unicode-scalar column width. Binding occurrence ids remain stable, all records/relations/
source evidence/decisions/explanations/shapes match the oracle, and results are fresh JSON-compatible clones. The
test-only projection extension remains package-internal; AST/ActionIR, descriptors, regex objects, paths,
executors, trace, diagnostic sinks, and runtime observers do not cross it. Public query, runtime observation,
rollout, and admission remain unchanged.

Leaf `.10.5.3.2` completes the private target at exact 22 records / 25 relations. For each function, the projector
validates the staged registry's native decoded body payload, ActionIR parser/top-rule job, success result, parent
path, and result/failure policies, then maps them to three distinct neutral `staged_artifact` records. Exact
directions are preserved: the function contains all three, the job consumes the payload and produces the result,
and the result is staged by the job and lowered from the payload. Body source, payload/job maps, the body AST, and
ActionIR never leave the adapter.

The same leaf consumes rather than rebuilds the foundation's retained generated-v2 plan. Contract, format, source
identity, row order, and families are checked against compiled authority; only the selected entry row becomes one
separate `generated_artifact` handler-plan record connected by `generated_as`. No emitter, generated parser, or
target runtime is invoked. Full equality, staging-role/direction assertions, fresh-clone proof, and recursive
privacy denial passed while public query was still absent from that projection leaf; `.10.5.4.3` now supplies the
separate public static query layer. Runtime observation, semantic rollout, and native admission remain absent.

Documentation-only closeout `.10.5.3.3` recomposes the final projection rather than adding behavior. One 22-test
suite jointly covers the exact calls/staged/generated target, all five static construction targets, strict source
and compilation outcomes, Unicode/interleaved and repeated-lifecycle occurrence isolation, no-execution staged
construction, fresh clones, and public omission. Complete Dart/public/canonical gates pass on the same code, so
parent `.10.5.3` is composition-closed. Immutable query `.10.5.4.1-.3` exposes public typed capabilities/query plus
raw-neutral validation over one detached-projection evaluator at all 19 static digests and 26 malformed-request
boundaries; `.10.5.4.4` composition-closes that parent on committed code. Runtime observation `.10.5.5` is next;
rollout and native admission remain unchanged.

Query authority, exact static/boundary counts, the fresh detached-clone rule, and the `.10.5.4.1-.4` dependency
split are now canonical in [[dart-semantic-query-authority-map]]; public use is recorded in
[[dart-semantic-query-public-api]].

## 2026-09-10 — bounded Dart call-projector reading

`DART-STARTUP-READING.1.29` physically reads semantic_call_projection.dart
1-347 with exact baseline identity. Typed function and rule owners merge by
authored UTF-8 start; bounded call cursors advance monotonically through named
source occurrences. Function parameters seed conservative shapes, and typed
body/edge traversal begins owner-specific call and binding construction.
The remaining traversal, inference, staged and generated implementations belong
to .1.30; this range alone does not establish complete arbitrary-action coverage.

Four existing call tests and six static tests pass in the fresh eleven-test
selection (the eleventh runs twelve Unicode casing fixtures). Neutral semantic
checking passes six fixture groups, twenty exact queries and 128 rejected
mutations; rollout/admission counts remain 9/0 and 6/0. The pre-existing
empty-function guard remains owned by startup .22, as recorded in
[[semantic-rule-calls-empty-function-gate]]. No new defect, projection exposure,
runtime repair, MCP capability or generated-format change is established.

## 2026-09-10 — call-projector completion and index value prefix

`DART-STARTUP-READING.1.30` finishes call projection and reads semantic_index.dart
1-399. The projector checks typed staged bodies and emits distinct neutral
payload/job/result and selected generated-plan records. The index prefix defines
immutable caller-policy, source/span, compilation, entry and generated-plan
values; constructor/source-map reading remains in .1.31.

All 28 call/static/source/compilation/query tests and neutral 6/20/128 checks
pass. Nine public-query/typed-runtime controls independently establish the Dart
array omission and regex-source miscorrelation, with seven valid/arity-rejection
controls. Exact reproduction and scope belong to
[[dart-semantic-call-projection-counterexamples]]. Existing startup .67 owns
container traversal; new Dart .2.20 owns regex correlation. Earlier source,
staged, query and runtime authorities remain distinct; no API or MCP change lands.

## 2026-09-10 — index construction and typed query prefix

`DART-STARTUP-READING.1.31` completes semantic_index.dart and reads semantic_query.dart
through 668. Strict copied source maps preserve UTF-8/scalar/code-unit boundaries;
index construction captures staged compilation outcomes and detached static
projection. Source ceilings govern disclosure; derived observation does not make
query evaluation execute a target. Typed query values and neutral validation
are read through cursor rejection; remaining evaluation belongs to .1.32.

All 18 selected tests and neutral 6/20/128 checks pass. Eight native raw-query
controls establish a separate rejection-evidence boundary:
[[dart-semantic-native-rejection-immutability-gap]]. Four non-JSON cases retain
host identity, permit serialization changes or fail JSON encoding; four ordinary
JSON controls remain detached and serializable. Dart .2.21 and two children own
the repair and shared-constructor census. These controls do not establish an
MCP defect, change source authority or expose the private staged validator.
Earlier call-projection evidence and all prior owners remain intact.

## 2026-09-10 — query/runtime projection complete, static failure prefix

`DART-STARTUP-READING.1.32` completes query and runtime projection and reads
semantic_static_projection.dart 1-381. The static prefix owns canonical kind
order, detached internal oracle access and failed-compilation rule/diagnostic
records, including the start of unknown-target decision evidence. Remaining
failed/compiled projection and lexical correlation belong to .1.33.

All 21 selected query/runtime/static/observation tests and neutral 6/20/128
checks pass. Query uses copied projection data; observation derivation validates
caller-retained events against static topology and creates a new index without
executing a parser. Shapes come from static facts, not a host result object.
Existing [[dart-semantic-native-rejection-immutability-gap]],
[[dart-semantic-call-projection-counterexamples]] and observer error-identity
findings retain their separate owners. No new defect or repair lands.

## 2026-09-10 — static projection complete and indexed-target failures

`DART-STARTUP-READING.1.33` completes static projection and SHA-256, then reads
source_emitter.dart through 55. Static projection correlates compiled rule,
edge, slot and lifecycle owners with source members, normalizes failed targets
and emits canonical graph/decision evidence before call/staged extension.
Source identities retain exact UTF-8 escaping and source-map coordinates.

All 28 selected semantic tests and neutral 6/20/128 checks pass. Eight public
native compiled/index/runtime controls establish four constructor failures and
four successful controls, with all runtime values correct. Exact reproduction:
[[dart-semantic-indexed-edge-correlation-gaps]]. Existing startup .70 owns the
Dart grouped-selector recurrence; new .2.22 owns regex-arrow target scanning.
The strict compiled-identity guard detects the earlier source-correlation error;
weakening it is not the repair. Prior .2.20/.2.21 and other owners remain intact.

## September 11 compilation, projection and query consumer reading

Dart .1.47 reads the complete call-projection, compilation-foundation and query
consumer files. Call projection compares the private detached oracle and exact
staged/generated roles without treating generated-plan metadata as execution.
Compilation preserves parse/validation/compile/entry failure stages and source
ceilings; textual topology assertions supplement those executable fixtures.
Public typed/raw query proof locks 19 static digests and 26 malformed JSON cases.
Those JSON cases do not close .2.21 non-JSON rejection evidence; earlier .2.20
and startup .67/.70 keep separate call/source-correlation ownership. All 30
selected tests and neutral semantic 6/20/128 pass; no API or MCP change lands.

## September 11 source and static consumer completion

Dart .1.48 reads semantic_index_source_foundation_test.dart and
semantic_index_static_graph_test.dart through EOF. Strict copied input,
UTF-8/scalar/CRLF boundaries, ordered lookup, ceilings and early malformed-input
and options diagnostics are executable checks. Static oracle comparisons keep
native foundation failure distinct from normalized projection, remove runtime
records before observation and distinguish repeated lifecycle occurrences.
Detached mutation and textual forbidden-owner assertions supplement those fixtures.
All 24 selected tests and semantic 6/20/128 pass; prior query and source-correlation
defects remain open, with no new API claim.

## December 8 Dart action defaults

At `91d7bbb7c`, mixed native action branches can return 7 while the
static rule reports a string. `_semanticRuleValueShape` formerly took the
first known action value. `.2.16.8.5.1` uses `_semanticCommonShape` across
all actions. It compares nested descriptors and retains the explicit
repetition array and known `E` default. The static graph suite's
`Dart rule defaults compare every compatible action shape` test compares
nine native results with their public shapes.

The paired runtime probe also confirmed wrong observed lifecycle/shared-slot
shapes, static constructor rejection for named and filtered positions, and
derivation rejection for direct, structural, and grouped observations. The
individual repairs are assigned in `.2.16.8.5.2` through `.5.7`.
