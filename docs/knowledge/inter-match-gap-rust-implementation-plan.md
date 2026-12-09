---
id: inter-match-gap-rust-implementation-plan
title: Rust gap parity is split across authored metadata, native state, generated carriers, emitted proof, and admission
answers:
  - "what is the Rust implementation plan for inter match gap capture"
  - "which Rust files parse named regex slots and capture_gaps"
  - "does Rust now parse named regex declarations and selectors"
  - "what Rust gap metadata is current before runtime execution"
  - "why did the Rust baseline Rule name selector fall back to slot zero"
  - "why is the Rust inter match gap consumer ignored"
  - "how is package wide canonical Rust dormancy enforced"
  - "where will Rust inter match gap invocation state live"
  - "does Rust gap capture add a second invocation stack"
  - "how will Rust gap state join recognition rollback"
  - "is Rust native inter match gap execution implemented"
  - "what mutable Rust gap state is checkpointed"
  - "does Rust capture gaps change LS ordering for unflagged rules"
  - "where are Rust gap candidate commit and tail lifecycle hooks inserted"
  - "how does entry_slot reach a Rust action edge target"
  - "does Rust gap capture change generated plan v2"
  - "which Rust descriptor fields expose regex slots capture gaps and resolved slot edges"
  - "is Rust inter match gap generated plan execution implemented"
  - "how does emitted Rust gap proof keep project data on the repository volume"
  - "which Rust inter match gap roles are required"
  - "which leaf admits the Rust inter match gap consumer"
  - "is the Rust inter match gap consumer admitted"
  - "does Rust gap admission change recognition 137 246 58"
  - "what does Rust gap admission change in the rollout mutation ledger"
  - "how can inter match gap capture preserve lists with mixed separators"
  - "does Rust run E with the final gap at a repeated regex choice maximum"
date: 2026-09-07
status: Rust authored, native, reconstructed, descriptor, generated-plan, emitted, primary-command, and private admission roles are signoff-complete under .3.1-.3.5; parent .3 is closed for intended atomic 232
tags: [capture, segmentation, rust, parser, lifecycle, transaction, generated-source, emitted-source, admission]
evidence: "INTER-MATCH-GAP-CAPTURE.3.5 starts from clean atomic-231 commit c3326f6d. Primary-first RED is Rust E0425 for the absent primary_command_gap_contract owner; admission RED reports rust_runtime rollout drift before promotion. GREEN uses the existing run_with_context adapter on alpha, beta | gamma\\n- delta and returns exact item/gap pairs for empty prefix, comma, pipe, and bullet/newline separators. The ordinary consumer validates the nine contract roles in declared order and completes each once. Neutral governance passes 3 complete + 6 pending / 56 semantic mutations plus 10 Rust admission mutations; the rooted driver passes neutral, Perl 124, Rust 1/1, then four exact later-runtime skips. Runtime 170/170, recognition 12/12, recursive observation 7/7, cursor, duplicate-slot, source-emitter, typed-source, and recognition ledgers remain green. Generated plan v2, recognition 137/246/58, public helpers 122, typed source 9/5/114, outward surfaces, later runtimes, and recurring/public rows do not move. Definitive signoff passes the 17-owner Rust storage oracle, rendered book 79 files / 14,732 KiB, Knowledge 835 facts / 7,020 keys, all eight doctrines, canonical containment/relocation, CLI 66/66 twice, RAM 73%, Phase 0 1,031/1,031, exact rooted routing, and local-CI exit 0; the sandboxed precursor stops only at expected nested-sandbox status 71."
reverify: "bash tools/run_python_project_data.sh tools/check_inter_match_gap_capture_contract.py && bash tools/run_cargo_local.sh test --locked --offline --manifest-path rust/Cargo.toml -p linkedspec-runtime --test inter_match_gap_capture_contract contract_declared_rust_roles_execute_once_and_only_once -- --exact && bash tools/check_inter_match_gap_capture_six_runtime.sh"
---

# Rust implementation freeze

`INTER-MATCH-GAP-CAPTURE.3.0` assigns five non-overlapping leaves before behavior changes. `.3.1` owns authored
syntax, exact static diagnostics, slot/directive compiled metadata, and final-consumer staging. `.3.2` owns native
invocation state, lifecycle, accessors, recognition rollback, recursion, and entry-slot propagation. `.3.3` owns
ordinary reconstruction, descriptors, and generated-plan execution over the same compiled payload. `.3.4` owns an
independently compiled emitted-source proof. `.3.5` owns primary-command proof, canonical/recurring registration,
Rust-only rollout promotion, mutation replacement, live ledgers, and parent closeout.

## Verified baseline

At clean `eceb15ac`, the neutral checker is 8 positive + 10 negative fixtures, 3 sources, 16 transitions, 10
segmentation cases, 9 diagnostics, 2 complete + 7 pending, and 56 mutations. The rooted route runs neutral and the
124-test Perl consumer, then skips Rust and four later runtimes.

Exact Rust primary probes show numeric selectors working, named declarations becoming raw text with no compiled
regex, named selectors defaulting to numeric zero while their bracket suffix remains unconsumed, `@capture_gaps`
being ignored, and the four private accessors reaching generic unknown-helper behavior. The causes are
`parser.rs::parse_single_element`, digit-only `parse_index_at`, numeric-only AST targets, `compile_rule` reducing
regexes/edges to patterns and indexes, and compiled/runtime state lacking directive or gap fields.

Native `Engine` and `GeneratedPlanExecutor` are separate execution loops. Both preserve structural duplicate-slot
identity, but both currently execute `LS` before selection. Capture-enabled rules alone must select/install the
candidate first, keep it visible through target/action/`LE`, commit the post-`LE` cursor before `IT`, and install
successful tail context before terminal `LX`/`EX`/`E`. Legacy unflagged ordering cannot move.

## `.3.1`: authored identity and compiled provenance

`ast.rs`, `parser.rs`, `validation.rs`, `types.rs`, and `compiler.rs` gain one explicit declaration/selector model:
named and anonymous slots share authored index order; selectors retain unindexed/numeric/named provenance; resolved
edges retain `selector_kind`, `authored_selector`, `target_rule`, `regex_index`, and nullable `target_slot_id`.
Unicode names reuse the pinned Unicode-17 rule-label table while rejecting ASCII-digit-only names. A dedicated
directive record retains source/line identity, duplicate evidence, and legacy-marker evidence; validation enforces
the exact seek/OR-default/loop/action-owner eligibility matrix. Serde defaults preserve reconstruction compatibility.
The final consumer path is staged but neither gap execution nor rollout moves.

### Verified `.3.1` state

From clean `4a95e02a`, Rust now implements that authored/static/compiled layer. `SpecFile.source_id` supplies the
logical diagnostic/provenance identity; every authored regex contributes one `RegexSlot` row; named selectors are
resolved against those rows before dependency expansion; action/dependency entries retain selector kind, authored
selector, resolved index, and nullable target slot id; and the directive retains source/line evidence. Validation
preserves existing undefined-target precedence and emits the frozen ten static diagnostics/controls without
enabling a runtime accessor.

The 105-source generated manifest exposed one compatibility ambiguity: an anonymous `/=/ /next/` pair was being
classified as a malformed named declaration. Anonymous slash syntax now has explicit priority and a focused unit
guard. The complete manifest, source emitter, rule-local cursor, core, Unicode, duplicate-slot, recognition,
typed-source, and repository-storage proofs pass after that repair.

The final consumer is an explicit ignored integration test until `.3.5`. This matters because
`tools/run_rust_local.sh` runs the complete runtime package; checking only for an explicit `--test` registration
would not prevent implicit execution. The checker requires the ignore owner and rejects its deletion as one of ten
Rust dormancy mutations, while separately rejecting explicit canonical/recurring registration and facade tokens.
Rollout remains 2/7/56 and no native gap state, generated/emitted/primary execution, or outward surface is current.

## `.3.2`: one recognition authority and native lifecycle

`recognition_transaction.rs` remains the only invocation stack and transaction-token owner. Its private current
frame receives gap activation/state plus detached entry-slot identity; its existing checkpoint snapshot adds only
`committed_gap_cursor`, `accepted_edge_count`, and `current_gap`. Existing public recognition snapshots keep their
cursor/boundary/marks shape.

`runtime.rs` uses the existing immutable input `SourceAuthority` to convert engine byte offsets to decoded Unicode
scalar spans and materialize exact gap text. `entry_slot()` returns a fresh ordinary hash or `undef` on direct
entry. `gap_span()`, `gap_text()`, and `gap_kind()` return detached current context or the exact typed
`gap_capture_context_unavailable` diagnostic. `engine.rs` propagates resolved entry identity and applies the frozen
candidate/commit/tail lifecycle on the native executor without changing falsey acceptance or return authority.

The neutral recognition contract already contains the four Perl-established gap nodes as `source_read`; Rust
private helper handling consumes that authority without adding canonical public call rows. Recognition stays
137/246/58 and the public helper inventory stays 122.

### Verified `.3.2` state

From clean `95127e1d`, that native layer is now implemented. The existing recognition frame owns gap activation,
source/invocation identity, and detached entry identity; its token snapshots only committed gap cursor,
accepted-edge count, and current gap alongside the unchanged public cursor/boundary/marks snapshot. Rollback
restores both authorities without broadening the public record.

Capture-enabled native rules select and install LMATCH plus the candidate before `LS`, retain it through the
target/action and `LE`, commit the child-extended cursor before `IT`, and expose successful tails through existing
`LX`/`EX`/`E` hooks. Unflagged rules preserve LS-before-selection. Private accessors return detached five-field
entry slots, Unicode-scalar gap spans/text/kind, and typed unavailable-context or cursor-regression errors. Nested
invocations isolate their state and restore the parent candidate on return.

The final consumer remains explicitly ignored under `.3.5`; focused `--ignored --exact` native proof passes, but
ordinary package discovery executes 0 tests and reports 1 ignored. At this boundary `.3.3` still owns
reconstruction, descriptors, and the separate generated-plan executor. Therefore generated plan v2, rollout
2/7/56, recurring/canonical routes, and all facade/schema/semantic/MCP/CLI/README/public surfaces remain unchanged.

## `.3.3-.3.4`: reconstructed, generated, and emitted carriers

`descriptor.rs` projects slot rows, directive state, and five-field resolved edges. Ordinary serialized
`CompiledSpec` reconstructs those fields and native behavior. `GeneratedPlanExecutor` applies the same runtime gap
frame and lifecycle. `source_emitter.rs` already embeds the serialized compiled payload, so the static generated
plan remains exactly `{label,family}` under `linkedspec-generated-source-v2`.

### Verified `.3.3` state

From clean `5c4e9d50`, the combined RED first proved ordinary reconstructed execution already worked, while all
three descriptor fields were absent and generated-plan access failed with exact
`gap_capture_context_unavailable`. Rust now projects declaration-order `regex_slots`, source/line-aware
`capture_gaps`, and separate five-field `resolved_slot_edges` from the same compiled values. The established
five-field semantic `resolved_edges` and legacy `{label,idx}` dependency references remain unchanged.

The generated-plan executor now reads capture activation from `CompiledSpec`, enters the same recognition frame,
propagates active action-edge entry slots, and applies candidate-before-`LS`, commit-after-`LE`, and
tail-before-terminal timing. Its focused consumer compares native and generated-plan values and structured
diagnostics across Unicode/empty spans, falsey returns, child-extended cursors, nested invocation isolation,
rollback, terminal routes, failed minimums, and direct entry. Generated source still embeds serialized compiled
state; neither `source_emitter.rs` nor the static v2 `{label,family}` plan gains a gap field. Ordinary discovery
remains 0/1 ignored, rooted governance remains neutral + Perl 124 + five skips at 2/7/56 plus ten local Rust
dormancy mutations, and the Rust storage oracle remains 17-owner green.

The emitted-source role compiles offline and executes in a repository-derived scratch/target workspace. It proves
direct/traced values, lifecycle, typed diagnostics, rollback, recursion, direct entry, and legacy controls without
using `std::env::temp_dir()`, `/tmp`, home caches, or off-volume storage.

### Verified `.3.4` state

From clean `9e6ade98`, the final ignored consumer now creates one managed project below
`rust/target/test-workspaces`, emits fifteen isolated modules through the unchanged v2 emitter, and compiles/tests
that crate with `cargo test --offline` and a workspace-local target. The workspace is deleted by its scoped drop
owner.

Thirteen value modules compare direct and traced outputs for heterogeneous list separators, Unicode/empty spans,
falsey values, selection and terminal lifecycle, child cursor extension, nested isolation, recognition rollback,
failed minimum, direct entry, and an unflagged legacy control. Two diagnostic modules compare direct and traced
typed generated-source failures for unavailable gap context and cursor regression. Trace files remain inside the
managed emitted workspace and prove the generated-plan role plus exact emitted source identity.

No production repair was required: emitted source already reconstructs the serialized `CompiledSpec`, and the
`.3.3` generated-plan lifecycle was the only missing runtime mechanism. The emitter, generated-source contract,
and v2 `{label,family}` plan are unchanged. The consumer remains ignored ordinarily and rollout remains 2/7/56;
`.3.5` alone owns primary execution and admission.

### List-shaped streams with heterogeneous separators

Inter-match gap capture is especially useful when one repeated item shape is separated by nonuniform source text.
The item regex still selects each item; the gap candidate preserves every scalar between the prior accepted item
boundary and the next match. An input such as `alpha, beta | gamma\n- delta` can therefore yield item matches
`alpha`, `beta`, `gamma`, and `delta` while retaining `", "`, `" | "`, and `"\n- "` as exact interstitial gaps.
Nothing is blindly accepted: each next item must match its declared slot, and rollback/lifecycle rules decide
whether its candidate commits. This separates item recognition from separator preservation and permits exact
reconstruction or later normalization without inventing a separator grammar.

## Verified `.3.5`: exact private admission

The final consumer executes exactly nine roles once: native execution, ordinary reconstruction, descriptor,
generated plan, emitted source, target lifecycle, recursion/rollback, portable diagnostics, and primary command.
Admission now registers that consumer ordinarily and after Perl in the rooted route. Only `rust_runtime` becomes
complete, producing rollout 3 complete + 6 pending; four later runtime routes remain ordered skips.
`rust_runtime_premature` becomes `rust_runtime_regression`, so the total remains 56 mutations.

The primary role passes `alpha, beta | gamma\n- delta` through the existing primary adapter and returns exact
item/gap pairs `alpha/""`, `beta/", "`, `gamma/" | "`, and `delta/"\n- "`. The test therefore proves the
separator-agnostic list use through a real command path, not only an internal engine call. The admission ledger
also rejects role-order drift, missing roles, undeclared roles, and duplicate completion.

Recurring/public rows, capability admission, typed-source `lossless_gap_composition`, generated plan v2, the Rust
facade, semantic/MCP schemas, CLI surface, README, and all later runtimes remain unchanged or pending.

## September 7 validation-reading reconciliation

The rollout and native counts above are dated `.3.1-.3.5` milestone snapshots.
Fresh neutral governance in `SESSION-STARTUP-READING.3.3.12` reports nine complete /
zero pending, 63 semantic mutations and 34 public mutations; this reading leaf
does not rerun the full gap native/generated consumer.

The complete Rust validator confirms declaration-name uniqueness, ASCII-digit-only
name reservation, deferred undefined-target precedence, duplicate/legacy directive
checks and seek/repetition/action eligibility. It also exposes a composed boundary
gap: the older AND bare guard ignores typed nonnumeric selectors, so named and even
malformed brackets are discarded before blind lowering. Perl shares that guard
defect. Separately, Rust's function-name reservation list omits current `gap_text`
and `entry_slot`, allowing user-function shadowing that Perl rejects. Exact probes,
limits and repair owners `.57`/`.56` are recorded in
[[and-bare-nonnumeric-selector-loss]] and [[rust-user-function-helper-reservation-gap]].

Checkpoint `SESSION-STARTUP-READING.3.3.17` reads the complete native regex loop.
Flagged selection installs local match and gap candidate before LS; unflagged LS
still precedes selection. The candidate remains through child/action/LE, commits
before IT, and successful terminal paths install the tail. Failed repetition minima
and explicit lifecycle returns retain their distinct early exits. Each iteration
derives cursor policy from the entered rule, and ordered AND sequence progress is
tracked separately from complete repetition count. This agrees with the already-read
generated loop; it is not a new native/emitted execution measurement. Fresh neutral
proof passes 9 complete/0 pending, 63 semantic and 34 public mutations.

Related: [[inter-match-gap-executable-contract-plan]], [[inter-match-gap-recurring-governance]],
[[inter-match-gap-perl-implementation-plan]], [[rust-duplicate-regex-slot-identity-admission]],
[[recognition-transaction-neutral-contract]], and ADR `0045`.

## 2026-09-07 recognition adapter reading reconciliation

`SESSION-STARTUP-READING.3.3.28` completes the recognition runtime source and reads its RuntimeContext
connection. Checkpoints preserve the committed gap cursor, accepted-edge ordinal and detached candidate
in addition to cursor/boundary/mark authority state. Rollback restores that private gap snapshot; gap commit
rejects cursor regression before advancing the ordinal. Entry-slot lineage checks parent invocation,
active candidate and target rule. Gap helper values use the immutable source authority for typed spans/text.
The three adapter unit tests were read, not rerun. Fresh neutral gap proof remains nine complete/zero
pending, 63 semantic mutations, and public documentation 8 documents/15 denials/10 guards/34 mutations.

## December 9 repeated regex choice completion

`SESSION-STARTUP-READING.27.2.10.4.4` guards the maximum before an ordinary
regex choice attempt and exposes the final gap to `E` at the maximum.
On `x-tail`, the documented bounded choice returns `["EX","-tail"]` after
matcher exhaustion. On `xx-tail`, it returns `["E","-tail"]` at its maximum
of two. At `{0,0}`, `E` sees the entire input because no choice runs.
Previously the warm CLI consumed an `x` and returned `["EX","x-tail"]`.
The focused Rust gap consumer verifies the exact source in native and
generated-plan execution. The rebuilt primary command and separately
compiled emitted modules verify the same five gap cases. Rust ordered
maximum finalization remains owned by `.27.2.10.7.4`.

```bash
bash tools/run_cargo_local.sh test -j1 --locked --offline \
  --manifest-path rust/Cargo.toml -p linkedspec-runtime \
  --test inter_match_gap_capture_contract regex_choice_maximum_runs_end_with_tail
```
