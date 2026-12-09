---
id: perl-lifecycle-final-value-e-drift
title: Current Perl generated-handler shapes can leak lifecycle final statement values and can omit direct default-rule E finalization
answers:
  - "why did a lifecycle block without return produce not_a_return"
  - "does Perl direct Top I regex E run the E block"
  - "can I rely on E finalization in a default regex rule"
  - "why should lifecycle examples use explicit return"
  - "can Perl lifecycle blocks leak the final statement value"
  - "is Perl lifecycle final-value drift a docs caveat or implementation task"
  - "which startup repair owns Perl direct default E finalization"
  - "why did the book division example need a distinct action return"
  - "can a Perl OR LX fallback report a false recognition match"
  - "does Perl repeated OR run E once after meeting the minimum"
  - "can a partial Perl repeated choice report successful recognition"
  - "does a Perl repeated OR without E stop on zero progress"
  - "does Perl repeated AND retain a group's recognition after trailing exhaustion"
  - "why did freshly emitted Perl repeated AND fail with regex_slot_identity_invalid"
  - "does a bare Perl Default rule scan its regexes without E"
  - "does Rust repeated regex AND run E at the maximum with one or more slots"
date: 2026-09-24
status: current
tags: [perl-reference, lifecycle, generated-handlers, mdbook, SPEC-LANG-REFERENCE]
evidence: "SPEC-LANG-REFERENCE.10.5.9 used the LinkedSpec TOOLBOX while fixing `docs/linkedspec-book/src/dsl/action-and-lifecycle-placement.md`. Runtime probes showed `Top:: I { set(out,\"from_i\"); set(ignored,\"not_a_return\") } /x/ E { return(hash(...)) }` returns `\"not_a_return\"` on the Perl reference. `dump_parser_source` for that shape emitted only the `I` block body; the `/x/` regex and `E` finalization path were absent from the generated default handler. A dispatched `Example: /x/ I { set(...); set(...) }` with no explicit return likewise surfaced `[\"not_a_return\"]`, while the same child with explicit `return(hash(...))` surfaced the intended hash. The mdBook page now warns that public lifecycle examples must use explicit `return(...)` and must not depend on host final-statement leakage or direct `E` finalization in handler-sensitive shapes."
evidence_update_2026_07_08_10520: "SPEC-LANG-REFERENCE.10.5.20 reverified the drift and recorded ADR 0020: this remains a documented current Perl-reference caveat for the language-reference closeout, not an implicit Perl engine-change authorization. Any behavior normalization for lifecycle final-value or direct-default-rule `E` handling needs a separately-owned implementation/parity leaf with focused locks."
reverify: "Run the focused Default and AND finalizer tests and the managed lifecycle checkpoint below."
---

# Perl Lifecycle Final-Value / E Drift

## December 8 repeated AND finalization

`.27.2.10.5` keeps `E` at rule scope in Perl repeated AND. For
`AND{1,2}` with `/x/` and `/y/`, the original adjacent E became a slot
action and returned after the first `x`. The prefix form with zero edges
selected no repeated handler. Both forms now match the required slots and
give `E` the last actual local match. On `xyx`, the single completed group
meets the minimum, and the trailing `x` remains visible in `E` at cursor 3.

The first native fix still failed in emitted Perl with
`regex_slot_identity_invalid` on slot 0. `Compiler.pm` emitted local rows
in `dependency_slot_map` for non-repeating AND, but omitted them for a
`REP_AND_ACODE` rule with no edges. The private slot map now includes
those same required local rows. The generated plan retains `{label,family}`.

The ordered worker reports a real miss on an incomplete group. Previously
this cleared the acceptance left by a completed group, so `recognize_once`
returned false on `xy` for a child requiring one `Left`/`Right` group.
The repetition now publishes its completed-group outcome before the final
hooks. Recognition reports true for a completed group and false below the
minimum, with the authored rollback restoring the entry cursor.

At a completed maximum in the repeated AND action fixture, Perl enters
`E` directly. Dart and Julia previously ran `EX` before `E`.
`.27.2.10.7` reconciles the ordered-mode exits with ADR 0045.

Rust's native and generated-plan regex loops now check every repetition's
bound before matching. The old pre-match guard missed the single local slot
with a zero upper bound. Both exits route a completed maximum to `E`, using
`EX` on exhaustion after the minimum. The native and generated-plan test
covers ordered groups with and without actions. The rebuilt command replays
the book, including `["E",0]` for a one-regex zero bound.
Reverify `.27.2.10.7.4` with `bash tools/run_cargo_local.sh test -j1 --locked
--offline --manifest-path rust/Cargo.toml -p linkedspec-runtime --test
inter_match_gap_capture_contract maximum -- --test-threads=1`.

## December 8 repeated OR finalization

`.27.2.10.3` owns repeated-choice finalization. With `Top::OR{2,3}`, a local
`/x/` followed by `E { return([match_text(),cursor_pos()]) }` now returns
`["x",2]` on `xx` in either placement, with two selected slots. Originally
Perl RuleIR lowered adjacent E to an action and returned two iteration
values. Prefix E without edges selected no repeated handler and returned `0`
without choosing any slots. Both forms now match the tested Dart and Julia
outcomes. The finalizer retains the last selected match.

Through a separate `Child:OR{2,3} -> Part` with `Part: /x/`, Perl returns a
failed `recognize_once` on `x`, like Dart. The original below-minimum exit
left the first slot's acceptance set, so the recognized result was true
despite the direct parse's null result. The accepted slot observation and
its consumed cursor are retained before any authored rollback.

An authored `E` now follows `EX` on a qualifying exhaustion when `EX` falls
through. The old fallthrough added a fake third slot at cursor 2 on `xx`.
At a finite maximum, Perl enters `E` directly. Dart, Julia, Rust and PUC
Lua all originally entered `EX` in the same probe. ADR 0045 assigns `EX`
to exhaustion and `E` to the maximum. `.27.2.10.4.2`, `.27.2.10.4.3` and
`.27.2.10.4.5` restore that route in Dart, Julia and Lua. `.27.2.10.4.4`
restores the same regex-choice route in Rust.

The older Dart and Julia admitted lifecycle fixtures put their event-log
return in `LX` at maximum one. The direct replay returns an empty
collection after the interpreter fixes. `.27.2.10.4.6` moves the return to
`E` and includes an explicit unexpected-`LX` sentinel. The fixture retains
exact LS, action, LE and IT order plus the committed tail in `E`.

## December 8 exhaustion without E in Perl repeated choice

Before `.27.2.10.4.1`, `OR{1,2}` with `/x/` and an `EX` that changed the
action's marker returned `["ACTION","EXIT"]` on `x`. The second result and
second slot event came from falling into the action after a matcher miss.
The repaired handler stops the loop before EX and returns `["ACTION"]`.

With `/x?/` on `y`, native and freshly emitted word `OR` previously
selected at positions 0 and 1 and returned two items. The loop retried
`LinkedRE::or` after a successful zero-width match, and its Perl `/gcp`
matcher could advance the next empty search. The runtime now stops after
the first non-advancing iteration. Its accepted slot remains visible;
its value contributes only if the minimum is met. A zero maximum bypasses
the loop and returns an empty collection for the action-rule fixture.

## December 9 regex-only repeated choice prerequisite

`SESSION-STARTUP-READING.22.3.1.1` follows a discrepancy in the generated
plan for the graph fixture. At `16282340f`, the bare `Top::OR{2}` rule with
`/x/` and `/y/` returned 0 at cursor 0 on `xy` and `y`. Dart returned null
at cursors 2 and 1 respectively. Adding `E { return("E") }` let Perl match
both inputs and return `"E"` on `xy`. A bare Default rule also matched both.

RuleIR chooses a repeated handler for a regex-only choice. SpecEntry now
builds the selected handler with those local regexes even when the rule has
no lifecycle block. The repeated local emitter already owns the null result,
real slot evidence and minimum and maximum behavior.

Reverify with `bash tools/project_data_run.sh env PERL5LIB= prove -Iperl
t/default_finalization.t t/recognition_rep_handler_effects.t`. The new
subtests check native and fresh source, exhaustion, bounds, slot identity
and exact `REP_ACODE` selection.

## December 8 single-choice OR finalization

`.27.2.10.1` keeps `E` at rule scope for Perl `|` rules. Local regexes
supply the candidates for a rule with zero edges. When action edges exist,
their selected slots drive the choice. A match runs its action and `LE`
before `E`. A miss runs `LX` before `E`. An explicit action or `LX` return
ends the rule at that point.

The original route made a missed `/x/` publish slot `0` at position `0`
after `LX` fell through, then dispatched regex-adjacent `E` as an action.
The repaired E route emits a slot event only after an actual match.

## December 8 single-choice LX fallback evidence

`.27.2.10.2` keeps action zero as the no-`E` fallback when `LX` runs without
returning. On `y`, the local `/x/` fixture still returns `2` at cursor `0`.
The legacy emitter previously published slot `0` at position `0` and
called `note_match` with an undefined match record. In a separate parent
fixture, `recognize_once(tx, call(Child))` on `y` therefore returned `1` and
reported Child's `Part[0]` edge, even though its `/x/` did not match.
The same native and fresh generated probes now return `0` with no slot
selection. On `x`, they select `Part[0]` at position `1` and return `1`.
Rollback restores the cursor to `0` in both cases. Both fixtures are in
`t/default_finalization.t`.

## December 8 rule end after non-repeating AND regex declarations

`.27.2.8` keeps `E` at rule scope in explicit and compact non-repeating Perl
AND. A local sequence can run its required regex slots for an end block
even when the rule has zero edges. Placing `E` before or after a regex gives
the same explicit value. Misses finish through `LX` at the retained cursor,
and per-regex `I` keeps its own slot captures and order.

Before the repair, `Top::AND /x/ E { return("PRIOR_VALUE") }` assigned the
result to the shared Perl scalar `$Top`. In the same process, compiling
`Top::AND /x/ E { set(out, "CURRENT_VALUE") }` made the second parser
read `$Top` and return `["PRIOR_VALUE"]`. The source dump showed the two
collection writes. A side-effect-only `E` now yields null when the rule
has only structural slots. `.14.2` continues to own the shared scalar
scope in genuine per-regex `I` handlers.

## December 8 entry-only Default fallthrough

`.27.2.7` restores null fallthrough for Perl Default rules whose only
executed body is `I`. These rules have zero regexes and edges. The old
handler ended on the generated assignment, so `set(out, "INITIAL_VALUE")`
returned that value. A caller also received its child's final assignment.
The compiled suffix returns null on fallthrough and preserves an explicit
`I` return, including zero. The selected handler metadata and generated
Default family remain stable. Native and emitted tests retain the `I`
diagnostic effect and agree with the Julia and Dart values.

## December 8 finalization with local regex declarations

`.27.2.6` restores the Perl Default scan for local regexes with `E` and
zero outgoing edges. The handler retains authored tie order, records the
chosen local slot and runs `LS` per attempt, `LE` and `IT` on matches, then
`EX`, `LX`, and `E` on completion. The last local registers remain visible
through `E`. A zero-width match at the cursor records one selection, then
finishes without advancing in an ordinary run. Recognition rejects the
zero-progress iteration with `recognition_zero_progress_repetition` and
the unchanged offsets, as checked in native and fresh source.

The indexed child fixture enters `Part` at slot `1` on `bab` and returns
`["b",["a","b"],"b",3]`. The parent's entry observation remains slot `1` at
position `1`. The child records its own slot `0` at `2` and slot `1` at `3`.
On input `b`, the child receives the same entry and returns
`["b",[],null,1]`. Perl native and emitted handlers agree with Dart and Julia.
The original Perl handler stopped after `I` and omitted the child matches.

A draft scan shadowed authored `__ls_local_regex`, `__ls_before_attempt`,
and `minfo` bindings. The matcher storage is now local to the match block,
and the progress variable uses an unused name. The native and fresh test
checks the three authored values and an occupied numbered suffix.

Before `.27.2.9`, the bare `Top:: /x/` rule returned `0` at cursor 0 on
`xx`, with no slot selected. Its descriptor showed `<none>` for the handler
and the emitted source omitted the local scan. The rule now selects twice
at positions `1` and `2` and returns null. Bootstrap synthesizes a call for
a plain action edge. RuleIR preserves that provenance so a Default target
that has local patterns, no outgoing edges and no `E` can run its preamble
and leave matching with the caller. Numeric arrow and bare edges keep
their original value, cursor and slot events. An explicit call enters
the target's local matcher after the selected entry.

## December 8 finalization with zero regexes and edges

`.27.2.5` restores Default rules with zero regexes and edges that author
`LS`, `EX`, `LX`, or `E`. The native and emitted handlers run `I`, then the
authored `LS`, `EX`, `LX`, and `E` in order. `LE` and `IT` require a match. Earlier explicit
returns end the rule at their own phase. Both Julia and Dart produce
`[["LS","EX","LX"],null,0]` on `x` for the worked example. Before the repair,
the Perl handler ended after `I`; an entry-only assignment could supply the
value. A sole `LS`, `EX`, `LX`, or `E` returned `0`. The same selected
sequence now drives recognition validation. The separate entry-only
fallthrough repair is recorded above.

The no-edge matcher path is distinct. With `/b/` and `/a/` as
the two local slots, Julia and Dart select slots `1`, `0`, `1` at positions
`1`, `2`, `3` for `aba`. The Perl checkpoint shows zero selected slots and
an unchanged cursor before the local scan repair above. `.27.2` retains
ownership of regex-adjacent `E`.

## December 8 Default action-edge finalization repair

`.27.2.3` restores `E` for authored Default rules with action edges. When
dispatch exhausts its candidates, the handler installs the existing tail
and runs `LX`. A fallthrough reaches `E` once. The last successful local
match is available to `E`. An explicit action or `LX` return ends the rule
immediately. A finalizer without an explicit return falls through to null.

The Perl RED showed six wrong native and fresh values. The repair matches
the tested Julia and Dart outcomes for two successive matches and zero
matches. The captured-tail case exposes `tail` at bytes `[1,5)` to `LX`
on `Htail`, then returns its authored value from `E` at cursor 1.

The selected recognition graph now follows the same exhaustion path. Before
the graph repair, the compiled descriptor rejected a valid rollback in `E`
as `recognition_terminal_required`. The regression also checks output before
the rollback and an explicit `LX` return that bypasses `E`. See
[[perl-recognition-selected-handler-flow]].

```bash
bash tools/project_data_run.sh env PERL5LIB= prove -j1 -q -Iperl \
  t/default_finalization.t t/trace_generated_nonrep_dispatch.t t/recognition_handler_effects.t
```

This checkpoint preceded the local matcher and lifecycle-only repairs above.

## December 8 single-slot AND finalization repair

`.27.2.2` retains `ecode` in the single-action builder and emits the finalizer
after the action and local end hook. In the authored `Value::AND` control,
`x` returns `["x","x",1]` in the native and fresh generated parsers. Input `y`
misses at cursor 0 and returns null. An action's explicit `BODY` return
still exits before `E`. Both value assertions failed before the repair, and
all 18 focused groups in `t/sparse_and_single_action.t` pass afterward.

## December 8 ordered AND finalization repair

`.27.2.1` restores `E` after a successful non-repeating ordered AND sequence.
The Perl emitter retains the rule's compiled end block and makes the last
accepted local match registers available to it. On `ba`, the reversed-edge
control returns `[["b","a"],"a",2]` in the native and fresh generated
parsers, matching Julia and Dart. An explicit null stays null at cursor 2.
Partial or initial misses and earlier action returns take their existing
exit path. Repeated AND runs `E` in the enclosing repetition.

The original two focused subtests failed on both native and fresh values.
The repaired code passed the ordered and repeated Perl suites. Re-run them
through the managed entry point:

```bash
bash tools/project_data_run.sh env PERL5LIB= prove -j1 -q -Iperl \
  t/sparse_and_single_action.t t/repeated_and_falsey_group.t
```

Before `.27.2.2`, the single-slot action variant also omitted its finalizer. With
`Top::AND`, `/x/ -> Top[0] { set(out, match_text()) }`, and a separate
`E { return("END_VALUE") }`, Perl consumes `x` and returns `[]` at cursor 1.
On `y`, it returns null at cursor 0. The emitted handler has no `END_VALUE`.
No-edge Default and regex-adjacent `E` remain under
`.27.2`. The canonical carrier gate belongs to `.27.3`.

## December 8 handler reconciliation before the ordered repair

ADR 0020 calls for explicit lifecycle returns. The book defines `E` as the
finalizer for a completed handler path. The earlier outgoing-edge repair
governs action-edge candidates and explicitly excluded no-edge handlers.
Current Dart and Julia choose the same slots and return the same values for
all eight authored cases, including no-edge matching and early `I` return.
The Perl column records the checkpoint at `5d83c355c` before `.27.2.1`.

| Case | Perl | Dart and Julia |
| --- | --- | --- |
| Default with `I`, `E`, and no edges | Both `x` and `y` expose the `I` assignment. No slot is selected. | Both return `END_VALUE`. Only `x` selects the local slot. |
| Default with a non-returning self-edge | `x` selects its slot, then returns null. Neither input executes `E`. | Both return `END_VALUE`. Only `x` selects the local slot. |
| OR or AND with `E` directly after a regex | Successful matches return a collection containing `END_VALUE`. | Successful matches return `END_VALUE` directly. |
| Ordered AND with two explicit edges | `ba` selects slots 1 and 0, then returns `[]`. | `ba` selects the same slots, then returns `["END_VALUE", ["b", "a"]]`. |
| Explicit early `I` return | Both inputs return `EARLY_VALUE` before matching. | Same value and no selected slots. |

All three reject a partial ordered AND match with null at the consumed
prefix. Perl's traced and ordinary values agree.

`SpecEntry.pm` supplies `ecode` to the `and_acode_seq` builder. The builder
in `HandlerVariantEmitter.pm` discards it and
the success path returns the accumulator. Required-slot failures and
explicit action returns leave the handler earlier. `.27.2.1` owns that
bounded repair, with adjacent one-slot and repeated-handler controls.

There are two further paths under `.27.2`. The Default builder also drops
`ecode`, and a no-edge Default with only `I` and `E` has no matching handler
variant. `RuleIR.pm` sends a lifecycle immediately after a regex into action
code in OR and slot-local code in AND, even when the authored marker is `E`.
That explains the OR/AND collection result above. Those routes need separate
regressions for rule-finalization ownership and no-edge matching.

The older recipe passed `parse_mode`, which the current compiler rejects
with `parse_mode_override_removed`. These probes select the authored rule
mode and retain the actual candidate values, slot events, and emitted lines.

```bash
checkpoint=docs/checkpoints/perl-lifecycle-finalization
proof_root=.linkedspec-data/perl-lifecycle-finalization
mkdir -p "$proof_root"
bash tools/project_data_run.sh env PERL5LIB= perl -Iperl "$checkpoint/perl.pl" \
  "$checkpoint/cases.json" "$proof_root/perl.trace" > "$proof_root/perl.jsonl"
JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 \
  bash tools/run_julia_project_data.sh --project=julia --compile=min --compiled-modules=existing \
  --depwarn=error "$checkpoint/julia.jl" "$checkpoint/cases.json" > "$proof_root/julia.jsonl"
bash tools/run_dart_project_data.sh --packages=dart/.dart_tool/package_config.json \
  "$checkpoint/dart.dart" "$checkpoint/cases.json" > "$proof_root/dart.jsonl"
```

## Earlier documented cases

Current Perl generated-handler behavior is narrower than the intended portable lifecycle contract in some shapes.

- A lifecycle block that omits explicit `return(...)` can expose the host-language value of its final statement.
- A direct default-rule shape such as `Top::` + `I` + regex + `E` can generate only the `I` body, so the `E` block is not a reliable teaching example for the current Perl reference.
- Public examples should make lifecycle return-channel writes explicit. Use `return(...)` when a lifecycle block is meant to produce a parser value; otherwise write the block only for side effects and do not infer a value from its final statement.

This is a current-backend caveat, not a portable language feature.

`SPEC-LANG-REFERENCE.10.5.20` records the decision in ADR 0020: keep this as a
documented caveat until a separate implementation/parity task explicitly owns any Perl
generated-handler behavior change.

The September 6 intake at `SESSION-STARTUP-READING.31` gives that implementation/parity work an explicit
owner: `SESSION-STARTUP-READING.27`, with separate contract/mode reconciliation, Perl repair, and carrier/book
closeout children. ADR 0020 remains the historical caveat decision; this intake does not normalize behavior.

At baseline `baeb984e36a94a15951cd23d4c52def5064cdaca`, public controls with no outgoing edge and
`Top:: /x/ E { return(match_text()) }` return `0` on Perl and `"x"` on Julia. Explicit self-edge return
controls return `"x"` on both. Perl's no-edge E constant returns `0`; an I constant works; E after an edge
assignment returns null. Full generated-source inspection omits the direct regex/E path: the default builder
in `perl/LinkedSpec/HandlerVariantEmitter.pm` at 100–115 returns undef without action code, while
`perl/LinkedSpec/SpecEntry.pm` at 143–186 and 287–295 passes E code without a usable handler for that shape.
Julia's mode execution retains its own regex. These bounded observations require reconciling the intended
mode/lifecycle contract; they do not establish that Julia is wrong or authorize implicit self-matching changes.

Julia reading `.1.7` also probes a no-edge `Child:AND /x/ E { set(seen, 1); return(false) }`.
The generated Child retains its preamble and declaration but omits the authored E write/return;
`SpecEntry.pm:198` requires action code or an I body for the single-regex AND variant. This extends
the concrete mode matrix of existing startup `.27.1-.27.3`, without a new repair root or parity claim.
Exact reference and generated-source controls: [[julia-recognition-effect-integration-gap]].


## Division-example carrier correction (September 24)

`SESSION-STARTUP-READING.86.5.2.1` rechecks the omission at clean `917b4a42a`.
The permanent `docs/checkpoints/SESSION-STARTUP-READING.86.5.2.1.pl` uses public
Get and generated-source dumps: I assigns division result `7`, E explicitly
returns `42`, yet both `x` and `y` return `7` without an error. The generated
handler contains the division assignment and omits E. The earlier fifth book
example's observed `7` therefore did not establish its authored E return path.

The corrected book and final-call tests use a zero-regex parent with an explicit
edge to `Done`. Division assigns `7`; the edge returns `add(out,1)` = `8` when
Done matches `x`, while `y` returns `undef` without an error. This distinguishes
real action execution from lifecycle leakage. Exact book coverage passes 84
assertions through the public loader and fresh generated processes; restoring
the old example in isolation fails only the expected book group. `.27.1-.3`
still own lifecycle reconciliation/repair; the carrier correction changes no
production implementation or lifecycle contract.

October28 authority39.0 adds two explicit-edge plain AND controls. Reversed
dependency order consumes ba and duplicate index consumes aa, both cursor2,
but E{return(copy(seen))} is omitted and native/fresh return[]. Public source
shows the actions are present, while HandlerVariantEmitter's ordered builder
omits ecode and its emitter hardcodes collection return. This is an additional
concrete lifecycle-divergence shape, owned SESSION-STARTUP-READING.27 before
admission;39.5 classification will not normalize it. The structural authority
packet retains exact producers/source/results. Use explicit final action
returns for healthy dependency-order/effect proof until that repair lands.
