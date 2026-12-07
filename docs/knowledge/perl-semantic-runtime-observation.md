---
id: perl-semantic-runtime-observation
title: Perl runtime semantic observations are typed caller-owned evidence captured during normal parsing
answers:
  - "how do I capture Perl semantic runtime events"
  - "what is semantic_observation_sink"
  - "what does with_execution_observation do"
  - "does a semantic query execute the Perl parser"
  - "where does exact runtime regex slot identity come from"
  - "how is the semantic runtime input identity hashed"
  - "does the runtime input digest include a trailing newline"
  - "are semantic observations separate from trace and diagnostic output"
  - "does observer failure preserve exact exception identity"
  - "which Perl runtime semantic routes are equivalent"
  - "what is the twentieth Perl semantic response digest"
  - "is Perl semantic introspection admitted after runtime observations"
  - "how does Perl derive an observed result or shared slot shape"
  - "why can a Perl direct edge produce a rejected native observation"
date: 2026-12-07
status: observed shapes and direct, named, filtered, and same-line slot correlation pass focused checks
tags: [perl, semantic-introspection, runtime, observation, immutability, generated-source, trace, diagnostics]
evidence: perl/LinkedSpec/RuntimeSemanticObservation.pm; perl/LinkedSpec/SemanticRuntimeProjection.pm; perl/LinkedSpec/HandlerVariantEmitter.pm; perl/LinkedSpec/Compiler.pm; t/semantic_index_perl_runtime_observation.t; FUTURE-PARITY-BACKLOG.10.3.5
reverify: bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/semantic_index_perl_runtime_observation.t
---

Normal Perl parser invocation may receive `{semantic_observation_sink => sub { ... }}`. The callback synchronously
receives native `LinkedSpec::RuntimeSemanticObservationEvent` objects. Exact `regex_slot_selected` target rule,
authored regex index, and post-match position come from `HandlerVariantEmitter`'s shared selected-slot identity
seam; one final `rule_result` comes from the live or generated entry wrapper. Semantic delivery has descriptor
slots and exact control-error marking separate from both text trace and `diagnostic_sink`. With no sink, emitters
return without event allocation or input hashing. A sink exception is rethrown with exact caller object identity.

After successful parsing, `$index->with_execution_observation(\@events)` validates native type/schema, final entry
identity, and selected rule-to-slot topology, then returns a new opaque immutable index. It clones the base static
projection, adds `execution`/`event` records plus `observed_as` relations, and reuses static rule/edge value shapes
and canonical ordering. It never infers facts from host return types. The base index stays static; later event or
response mutation cannot alter the derived snapshot; querying never compiles or executes.

The canonical `runtime.input` bytes are `ab\n`. Slot 0/1 appear at positions 1/2, the final result appears at
position 2, and the input identity hashes all three bytes as
`input:sha256:a63d8014dba891345b30174df2b2a57efbb65b4f9f09b98f245d1b3192277ece`. The derived
`runtime_events` response matches digest `36897041c6f71b95b577ce7b38f42d3649c6adffc6c37c069944a90f6eb65887`
through direct, loaded-spec, portable-loader, captured generated direct/Get, independently loaded generated
direct/traced, and validated reconstructed-plan roles. The focused test has 106 assertions and proves malformed/
foreign rejection plus trace/diagnostic neutrality. Composed Perl admission `.10.3.6` reuses those owners across
its direct/loaded/generated/traced roles and initially advances only Perl to 2/9 rollout and 1/6 admission.
That historical milestone is now followed by complete 9/9 rollout and 6/6 admission, verified by the current
neutral checker at the September 6 `.3.2.41` checkpoint.

Related facts: [[perl-semantic-query-evaluator]], [[perl-semantic-introspection-authority-map]],
[[perl-semantic-introspection-admission]],
[[perl-duplicate-regex-slot-identity-admission]], [[diagnostic-output-neutral-contract]],
[[trace-cross-variant-capability-contract]].

The complete RuntimeSemanticObservation 1–174 reading confirms separate sink/error slots, strict option
validation, UTF-8 encoding of decoded text versus exact bytes for unflagged input, and early no-sink returns
before event construction. Event constructors supply native typed fields; derived-index validation owns
trust and immutable snapshot admission. The focused semantic suite is included in four managed Perl runtime
suites passing 137 tests collectively. Neutral semantic proof passes six fixture groups / twenty exact queries /
128 mutations / 9 complete rollout rows / 6 complete admission rows; other runtime execution is not rerun.

## September 6 derived-projection reading

`SESSION-STARTUP-READING.3.2.43` reads SemanticRuntimeProjection 1–214 completely. Admission requires
exact native event fields, a single final successful entry-rule result, and existing selecting-rule/slot
topology before cloning the static projection and adding ordered execution/event records. Event value
shapes come from static evidence. Source-query privacy remains the evaluator boundary. The unchanged
106-test runtime suite passed in the preceding canonical gate; the broader Unicode-digit validation
question remains owned by startup `.20`, not closed by this passing fixture set.

## December 7 observed result and slot shapes

At `35abe74d5`, the graph's input `a` returned `"first"`, `I` returned `true`
at position 0, and a repeated action's `LE` returned `true` at position 1.
The execution and final event reported the static E default, an array of
strings. A required-slot miss and `OR{2}` with zero or one selection returned
null and had the same inaccurate shape. Two ranked actions to `Child[0]`
reported the first edge's shape. Swapping the action return types changed
that reported shape while preserving the native slot event.

`JULIA-STARTUP-READING.2.16.8.2` combines all static edge descriptors that
could supply a slot event. Final shape combines the rule default, lifecycle
shapes, and potential action overrides. A completed invocation can be a miss.
An action rule needs at least one entry selection, or one per required
repetition, for the selection count to support its default. The count alone
does not identify the terminal statement or guarantee a completed iteration.
Observed shapes stay unknown when this evidence is insufficient or disagrees.

### Direct-edge slot correlation

For `Top::|` with `/x/ -> Child { return(7) }`, an array-valued E, and
`Child:OR` with `/x/`, input x returns 7 and emits `Top` selecting `Child[0]`
at position 1. At `b3f94fcd9`, `with_execution_observation` rejected the event
even though the target slot existed. The direct static edge had only
`dispatches_to`, while the runtime projector required `selects_regex`. Adding
`[0]` gave the same native result and event, and derivation succeeded.

At `b3f94fcd9` the `return_descriptor` probe identifies `Child[0]` in both
`resolved_edges` and `dependency_refs` for the direct edge. Adding `/y/` as
Child's second slot leaves the direct dispatch bound to slot 0. Input `y`
misses. Binding every child slot to the direct edge would admit a sibling
that the compiler did not select.

`.2.16.8.6` retains the compiler-resolved direct slot in private index state
when published target slots cover the compiled sequence. Runtime derivation
applies that evidence alongside authored indexed edges. The public static
projection keeps its direct edge. Native and independently emitted parsers
produce the same accepted slot, number shape and `/x/` source. A sibling,
unrelated target or filtered matcher with shifted public ordering still
returns the structured invalid-observation error.

### Named slots and selectors

At `9c9ffbe85`, `second=/y/` in Child with `-> Child[second]` returned 7 and
emitted Child slot 1. The Perl scanner's `_leading_regex` accepted only a
leading slash. `_edge_fields` saw only numeric bracket selectors. The
named slot was missing in the static graph, and derivation rejected it.

`.2.16.8.7` scans named declarations and uses the compiler-resolved slot for
the written named selector. The graph exposes the existing `indexed` form
and exact source ranges. A named declaration by itself does not become an
edge. The focused case with duplicate `/x/` patterns and distinct Unicode
spellings `é` and `e` followed by U+0301 resolves the latter to slot 1.
Separate and same-line self-edges retain the same shape and target source.

### Filtered compiled slots

With Child's `/x/ -> Other[0] { return(5) }` before `/y/`, direct dispatch
on x returns 7 and emits Child slot 0. The compiled slots are x then y.
`_compiled_components` excludes the cross-rule matcher and numbers the
remaining y as public slot 0. At `adbc5934b`, the explicit `Child[0]`
control accepted the genuine x event and attached `/y/` as source.
`Child[1]` on y produced a relation to a nonexistent public slot and
derivation rejected its genuine compiled slot 1 event. With the parent
matcher after y, a direct edge selected compiled slot 0 but was rejected.

`.2.16.8.8` records each retained slot's compiled ordinal before filtering
and publishes the structural IDs in retained order. Both indexed relations
and runtime events resolve through that private correlation. A retained
slot remains observable when an earlier or later parent matcher is filtered.
An edge to an unreported matcher reports its rule dispatch. Observation of
that matcher fails with a typed diagnostic.

### Multiple matchers on one line

At `b75a9f3a5`, putting `/x/ second=/y/` on one physical line in Child
kept both compiled slots and native selection of `Child[1]` on y. The
static source scan recorded one member for the line and published x only.
It also skipped regexes in a rule header and after a lifecycle block.
Derivation rejected the genuine slot 1 event.

`.2.16.8.9` collects regex token positions during the ordinary bootstrap
parse requested by semantic construction. It correlates them in compiler
order and maps character offsets to exact UTF-8 bytes. Multiple tokens use
separate ranges. A single leading matcher keeps the full member excerpt.
An immediately attached cross-rule action filters only its own matcher.
Focused proof covers packed named slots, headers, lifecycle operands,
CRLF, a Unicode prefix and a standalone matcher beside a filtered one.
