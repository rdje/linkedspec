---
id: rust-semantic-runtime-observation
title: Rust runtime semantic observations are typed caller-owned evidence captured during normal execution
answers:
  - "how do I capture Rust semantic runtime events"
  - "what is RuntimeSemanticObservationSink"
  - "what does Rust with_execution_observation do"
  - "does a semantic query execute the Rust parser"
  - "where does exact Rust runtime regex slot identity come from"
  - "how does Rust infer compatible observed action and lifecycle shapes"
  - "how does Rust observe the exact matcher on a direct action edge"
  - "why does a Rust named selector appear direct in semantic observations"
  - "how does Rust observe structural matcher slots and incomplete AND groups"
  - "how is the Rust semantic runtime input identity hashed"
  - "are Rust semantic observations separate from trace and diagnostics"
  - "does a Rust observer panic preserve exact identity"
  - "which Rust runtime semantic routes are equivalent"
  - "what is the twentieth Rust semantic response digest"
  - "does failed Rust execution emit a completed semantic result"
  - "when does Rust emit the entry result relative to staged AST enrichment"
  - "is Rust semantic introspection admitted after runtime observations"
  - "does a Perl repeated edge with no body collect the child result"
  - "how do I replay empty single-choice action results across the primary commands"
date: 2026-09-08
status: current exact runtime observation/query surface; subsequently composed into admitted Rust surface
tags: [rust, semantic-introspection, runtime, observation, immutability, generated-source, trace, diagnostics]
evidence: rust/linkedspec-runtime/src/semantic_observation.rs; rust/linkedspec-runtime/src/semantic_index/runtime_projection.rs; rust/linkedspec-runtime/src/engine.rs; rust/linkedspec-runtime/src/runtime.rs; rust/linkedspec-runtime/tests/semantic_index_runtime_observation.rs; FUTURE-PARITY-BACKLOG.10.4.5
reverify: bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline -p linkedspec-runtime --test semantic_index_runtime_observation
---

One Rust parser invocation may install a `RuntimeSemanticObservationSink` in `ExecutionOptions`. The synchronous
typed callback receives `RuntimeSemanticObservationEvent` values. Exact `regex_slot_selected` executing rule,
authored target rule, zero-based regex index, and post-match Unicode-scalar position come from the shared direct and
generated selected-slot seams. One final successful entry `rule_result` comes from each option-bearing execution
wrapper. With no sink, the runtime returns before event allocation or input hashing. A sink panic unwinds with the
caller's exact payload identity rather than becoming a parser, trace, or diagnostic failure.

After successful execution, `SemanticIndex::with_execution_observation(&events)` validates the contract, typed
field combinations, exactly one final succeeded entry result, selected rule-to-slot topology, and stable input
identity. It clones the base normalized projection, adds canonical execution/event records and `observed_as`
relations, and returns a new opaque immutable index. The base remains static; later caller mutation of the event
vector or query response cannot alter either snapshot. Querying receives only cloned projection data and never
compiles or executes.

The canonical `runtime.input` bytes are `ab\n`. Slot 0/1 appear at scalar positions 1/2, the final result appears at
position 2, and its exact input identity is
`input:sha256:a63d8014dba891345b30174df2b2a57efbb65b4f9f09b98f245d1b3192277ece`. The direct-observation derivation test checks the
`runtime_events` response against digest `36897041c6f71b95b577ce7b38f42d3649c6adffc6c37c069944a90f6eb65887`.
A separate route test requires exact typed event equality across eight direct, loaded, reconstructed,
generated-plan and traced/diagnostic combinations. The independently compiled emitted module checks a narrower
result/event projection, described below. The consumer also covers malformed rejection, trace/diagnostic
neutrality, Unicode positions, exact observer panic identity, quiet execution and failed-entry observations.

This observation leaf did not itself promote Rust. `FUTURE-PARITY-BACKLOG.10.4.6` subsequently composes it with
the source/static/calls/query owners through one exact consumer and advances only Rust to rollout 3/9 and native
admission 2/6.

## September 7 entry-result ordering reading

`SESSION-STARTUP-READING.3.3.16` confirms the option-bearing engine wrappers
emit `rule_result` only after successful parent rule execution, then call staged-AST
completion. It records parent-entry success; it is not a guarantee that later enrichment
or trace delivery succeeds. Failed entry selection returns before that event. The July
native assertions above remain dated; no combined observation/enrichment failure is
freshly executed here. Fresh neutral proof passes six fixture groups, twenty exact
queries, 128 mutations and all nine rollout/six admission legs.

See [[rust-semantic-query-evaluator]], [[rust-semantic-static-projection]],
[[rust-semantic-call-staged-projection]], [[perl-semantic-runtime-observation]], and
[[semantic-introspection-neutral-contract]], and [[rust-semantic-introspection-admission]].

## September 7 complete derivation reading

`SESSION-STARTUP-READING.3.3.32` reads all 273 lines of runtime_projection.rs. It requires a compiled
static snapshot with no prior execution, validates each typed event, and accepts exactly one final succeeded
entry-rule result with a lowercase 64-hex SHA-256 input identity. Slot events cannot carry result identity/status;
result events cannot carry slot identity. Selected rule/slot pairs must exist in the static selects_regex topology.
The first matching selecting edge supplies that event's static value shape; final result shape comes from the
entry rule. The cloned model gains one execution plus ordered event records and observed_as relations with
static evidence ids, then canonicalizes. Caller-supplied positions are retained as typed values; this projector
does not possess input bytes to re-verify a digest or replay the observed execution. This source reading does not
claim fresh execution of the seven historical native tests. Current neutral 6/20/128 remains green.

## December 7 observed result shapes

At `63d662510`, native `graph.spec` on input `a` returns the string `"first"`
but the execution and final event copy the array of strings declared by `E`.
Early `I`, `LE`, and blind returns, misses below the minimum action count,
and shared target slots reproduce the other shape disagreements.
`JULIA-STARTUP-READING.2.16.8.4.2` compares the shapes of compatible selecting
edges and folds the static default with lifecycle and early action returns.
Fewer observed entry slots than required give `unknown`. Ordinary choice
can run a known `E` even with no selected slot.

The same native probe found separate topology issues scheduled before the
broader proof. `.4.3` owns filtered `Child[1]`, which runs correctly for `y`
but fails static projection because `project_regex_slots` compares the
filtered `/y/` row to the compiled `/x/` at position 0. `.4.4` owns direct
edges whose real slot events lack an indexed relation. `.4.5` owns structural
self-slot events from regex-only AND rules.

## December 7 direct action slot observations

At `9f4edcb61`, `/x/ -> Child { return(7) }` with `Child:OR` and `/x/`,
`/y/` on separate lines returns 7 and emits `Top` selecting `Child[0]`.
The public index reports the authored rule dispatch, but the observation
builder formerly required a `selects_regex` relation. `.2.16.8.4.4` retains
the exact compiled child matcher for each direct action edge in the private
projection. It joins that evidence to a published slot. Indexed and direct
edges sharing a slot both contribute to shape inference. The public direct
edge and its `dispatches_to` relation remain stable.

`direct_edge_observations_require_the_exact_compiled_matcher` exercises
anchored and edge-only selection, the edge-only miss, shared-slot shape
disagreement, and rejection of forged owners, siblings, and other targets.

The named-selector book example exposed a separate gap repaired by `.4.7`.
`Child[second]` and `Child[1]` both return 7 on `y` and emit `Child[1]`.
The old projector labeled the named edge direct and rejected its observation.
The numeric twin retained its indexed relation. The repair uses the compiled
selector kind and resolved index. See [[rust-semantic-static-projection]].

## December 8 structural slot observations

At `a4e19501a`, `Top::AND` with `/a/`, `/b/` and an `E` return emits two
structural events and returns `"done"` on `ab`. The old projection rejects
the events and reports the E shape for a complete miss on `z`. `.4.5` uses
the native `and_required_steps`, whole choice catalogues without actions,
and positive compiled child entry selectors for mixed choice. Evidence
attaches only to published slots eligible for a same-rule match.

Structural events carry exact slot source and an unknown action shape.
The final shape requires enough entry events for the ordered steps and
declared minimum. Partial matches on `a` and the second group of `aba`
for `AND{2}` retain their source and report `unknown`.
`structural_observations_follow_native_slots_and_ordered_completion`
also exercises inactive choice, sparse actions, and a nested indexed entry.

`.2.16.11` owns a separate completion drift after startup `.27.1`. On
`bb`, `Top::|` dispatches `-> Child[1]` to `Child:OR` with `/a/`, `/b/`,
`-> Child[0] { return("edge") }` and `E { return("exit") }`. Compare that
edge to `-> Child[1] { return(call(Child)) }`. Rust returns null then
`"exit"`; PUC Lua and LuaJIT return `"exit"` in both cases; the original
Perl replay returned null in both. Rust retains the child value in `retv` and requires its own
return channel. Lua's ordinary completion calls `finish_value` with
`ctx.retv` as fallback. Perl `dump_parser_source` retains both slot rows
but builds the Child body matcher from `/a/` alone. Its `rep_acode` miss
returns undef below the minimum before the emitted `E` can run.

`.2.16.11.2.1` repairs unflagged Perl repeated choice in native and emitted
parsers. The selected action scopes its resolved target and positive index
to the immediate child invocation. The child uses the exact local pattern on
its first attempt and resumes normal choices thereafter. A structural hit
contributes a slot event and an iteration without appending an action value.
In the `bb` example, both Perl callers now reach `E` at cursor 2 and expose
its `"exit"` value. The zero-index bare control has the same return behavior.
Flagged repetition follows under `.2.16.11.2.2` and single choice under
`.2.16.11.2.3`. The bare versus explicit return comparison remains separately owned.
The Perl SDK admits the structural choice from the compiled entry target or
the local catalogue of an action-free repeated choice. It resolves the regex
source with an unknown action shape and rejects slots from zero-cap rules.
Reverify these Perl routes with `prove -Iperl t/default_finalization.t
t/semantic_index_perl_runtime_observation.t`.

The focused sparse follow-up observes `Child:OR{2}` with `/a/`, `/b/`, `/c/`
and only a `Child[1]` action. A `Child[2]` entry on `ccb` produces the same
value and cursor on both routes. After the pinned slot 2, native reports slot
1 and the original emitted route reported slot 0. `.2.16.11.2.4` retains the
action-order rows for emitted choices. Both routes now report slots 2 and 1.
See [[perl-duplicate-regex-slot-identity-admission]] for Perl verification.

The December 9 return comparison at `d3b25da50` confirms the empty pipe
action returns the child value in Perl and both Lua hosts, and leaves the
result null in Dart and Rust. The explicit `return(call(Child))` produces
`"exit"` in those five routes. Julia initially skipped the child slot even
in the explicit form. `.2.16.11.3.1` repairs Julia's index forwarding.
After the repair, both Julia routes reach cursor 2. The empty edge returns
null and the explicit return produces `"exit"`.
The director selected null on December 10. [ADR0144](../decisions/0144-single-choice-empty-action-null-result.md)
defines the empty single-choice result. Perl formerly ended the selected
action arm on the child handler expression. `.2.16.11.3.3` passes the existing
entry-only ordinals to the single-choice emitter and makes those arms fall
through to undef when the parent has no `E`. Native and independently emitted
parsers keep the slots and cursor for unindexed, numeric and named edges.
Explicit parent returns and `E` retain their existing results. Lua's original
completion fell back to the child `retv`. `.2.16.11.3.4` carries the selected
empty action through the ordinary match attempt and returns null for `Pipe`
without a parent `E`. Native and emitted results agree on Lua 5.4 and LuaJIT.
An explicit `return(call(Child))` or `E { return(cat("parent-", retv)) }`
continues to read the child result. `.27.3` owns shared carrier verification.

Startup `.27.3.1` isolates the Perl case with
`E { return(cat("parent-", retv)) }` on the same `bb` input. The primary
CLI and both Perl parser routes returned null. `LinkedSpec::Get` reported
slot 1 in the parent and child at positions 1 and 2. `dump_parser_source`
showed a child call with no assignment before E read `$retv`. The
entry-only bridge now assigns to the parent's per-invocation binding when
the single-choice rule has E. An authored top-level initializer can supply
that binding. Reverify with `prove -Iperl t/default_finalization.t`.

Startup `.27.3.2` retains `examples/single-choice-empty-actions.spec` and
`tests/lifecycle/empty-single-choice.json`. The latter selects each parent
through `--top-rule` and guards the exact CLI result for the three forms of
empty single choice, explicit return, parent E and repeated collection.
Run the manifest via `tools/run_cli_conformance.pl` using the command in
`cli_conformance/README.md`. All six primary commands pass in the default
environment. This fixture asserts the process result. Lifecycle carrier
observations remain under `.27.3`.

`.2.16.11.3.2` carries Perl's entry-only action ordinals into the repeated
choice handler. A selected empty edge calls its child, counts toward the bound
and skips default append. Previously the unconditional append read the
unassigned package slot, producing null or a value from a preceding action.
Native and freshly emitted runs on `bbzn` and `zbbn` retain `[0, null]`
and reach cursor 4. Explicit returns, child slots and custom IT are preserved.
Reverify with `prove -Iperl t/default_finalization.t
t/repeated_action_result_perl_contract.t`. Startup .14.2 owns result isolation.

## September 7 complete event/sink definition reading

`SESSION-STARTUP-READING.3.3.33` reads all 133 lines of semantic_observation.rs. Constructors separate
selected-slot fields from final succeeded-result fields; final identity hashes the exact UTF-8 input bytes to
lowercase SHA-256. The synchronous FnMut sink is shared by Rc/RefCell clones, compares callback allocation
identity, and hides callback details in Debug. Emit invokes the borrowed callback directly, with no error
translation; this is source confirmation, not a new native panic/reentrancy execution result.

## September 8 complete runtime consumer reading and evidence correction

Startup .3.3.61 reads all 636 consumer lines, unchanged from the baseline. The prior claim of complete
query-digest verification in the independent emitted module was too broad. Its generated assertions at
517–524 require value ["A", "B"], exactly three events, positions 1/2/2, first kind RegexSlotSelected and
last kind RuleResult. They do not compare the middle event kind, complete event fields, input digest or a
SemanticIndex query response. Its direct and traced entrypoints run with trace disabled; child process
success is checked separately. Full typed-event equality and the twentieth query digest belong to the
other tests described above. No new runtime execution is inferred from this source-level correction.

The remaining consumer cases reject malformed/rederived observations, preserve exact Arc panic identity,
trace/diagnostic/Unicode neutrality and omit a final event for failed selection or entry-finalizer failure.
Parent success before staged enrichment remains the earlier qualified boundary. The authored Cargo manifest
is one of the nine absolute writers owned by [[rust-emitted-cargo-manifest-path-portability-gap]].
Fresh neutral proof passes 6 fixture groups / 20 queries / 128 mutations, rollout 9/0 and admission 6/0.

The mdBook Rust authority-map paragraph at public-api/semantic-introspection.md 1354–1357 carries
the corresponding broad twentieth-response wording. Existing public alignment repair
SESSION-STARTUP-READING.41.3 owns its precise correction and recurrence after .3/.4/.5; this reading
checkpoint records that dependency instead of activating public implementation ahead of required reading.
