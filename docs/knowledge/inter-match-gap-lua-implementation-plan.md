---
id: inter-match-gap-lua-implementation-plan
title: Lua inter-match gap capture extends one dual-ABI recognition authority in five implementation leaves
answers:
  - "how will Lua implement inter match gap capture"
  - "how will LuaJIT implement inter match gap capture"
  - "which Lua task implements named regex slots and capture_gaps"
  - "does capture_gaps use Lua rule slot events"
  - "when must Lua select a match relative to LS for capture_gaps"
  - "where does Lua gap state belong"
  - "does Lua gap capture widen detached recognition frame state"
  - "why does Lua gap execution use internal module methods instead of more local functions"
  - "how does Lua carry logical spec source identity"
  - "what carries Lua gap metadata through normalized reconstruction"
  - "does the Lua generated plan change for capture_gaps"
  - "which Lua descriptor fields will expose gap metadata"
  - "how will emitted Lua gap execution be proved"
  - "how many Lua temporary workspace owners are expected after emitted gap proof"
  - "which Lua primary command implements capture_gaps"
  - "what are the Lua gap admission roles"
  - "how does Lua gap admission change rollout and mutations"
  - "is Lua capture_gaps implemented now"
  - "does Lua run EX or E at the repeated choice maximum"
date: 2026-08-16
status: shared implementation admitted at .6.5; recurring and public rollout complete through .7.3
tags: [lua, luajit, capture, segmentation, named-slots, recognition, source-location, generated-source, emitted-source, primary, plan]
evidence: "INTER-MATCH-GAP-CAPTURE.6.1-.6.5 implement and privately admit one shared PUC-Lua/LuaJIT authored/static/compiled, private native, carrier, independently emitted, and existing-primary path. The existing recognition invocation frame/checkpoint owns activation, committed gap cursor, accepted count, phase, candidate/tail, and detached child entry identity while detached frame state stays cursor/boundary/marks. Capture-only preselection precedes LS; child-extended commit precedes IT; successful tails precede LX/EX/E; legacy slot events retain post-action/pre-LE timing. Normalized SpecFile JSON is the sole reconstruction and emitted carrier. Descriptor rule meta adds detached regex_slots, capture_gaps, and five-field resolved_slot_edges while legacy fields stay exact. Direct/traced generated-v2 execution reuses the same engine with format 2 and {label,family} plans unchanged. Unchanged emitted output is independently loaded as ten value and two typed-error modules in fresh PUC-Lua and LuaJIT children below routed TMPDIR. The admitted consumer passes 392 assertions per ABI: 178 metadata + 33 native + 46 carrier + 105 emitted + 30 admission. It executes the exact neutral nine-role ledger once per ABI in explicit, ordinary, canonical, and rooted routes; primary_command reuses linkedspec.run_primary_cli. Complete Lua is 178 tests per ABI, primary 66x2, corpus 105, storage 19 owners/three native modules; gap is 7/2/60 plus sixteen Lua admission mutations."
reverify: "bash tools/run_lua_local.sh && bash tools/check_inter_match_gap_capture_six_runtime.sh && bash tools/run_python_project_data.sh tools/check_recognition_transaction_contract.py && bash tools/run_python_project_data.sh tools/check_duplicate_regex_slot_identity_contract.py && perl tools/check_generated_source_contract.pl && bash tools/test_lua_project_data_storage.sh"
---

# Lua inter-match gap implementation plan

## December 8 maximum exit repair

`SESSION-STARTUP-READING.27.2.10.4.5` selects `E` at the regex-choice
maximum on PUC Lua and LuaJIT. The shared interpreter previously entered
`EX` at that bound. The corrected route installs the tail for `E`, including
the whole input at maximum zero. A satisfied exhaustion on `x-tail` still
returns `["EX","-tail"]`, and a failed minimum keeps the miss result.

The admitted lifecycle fixture previously returned its event log from `LX`
at maximum one. It now verifies the same LS, action, LE and IT order plus
the tail in `E`. Native, plan and independently emitted execution pass
the complete Lua gap consumer. Dart and Julia's corresponding older role
fixtures are owned by `SESSION-STARTUP-READING.27.2.10.4.6`.

At the behavior-free `.6.0` checkpoint, numeric `Rule[0]` selected normally on PUC Lua and LuaJIT, while
named declarations, named selectors, and `@capture_gaps` remained raw invalid body syntax. The four accessors
parsed as ordinary action calls and failed as unsupported helpers. The primary adapter reported compilation
failure for the unimplemented syntax.

The runtime ordering establishes one critical boundary. Existing anonymous split markers and named `@mark(...)`
compile as rule-slot events attached to the preceding regex index, then fire after its accepted action or target
and before `LE`. That timing is a compatibility contract and cannot expose the candidate during `LS`.
`@capture_gaps` is therefore a dedicated rule-level directive, not a new rule-slot event and not an alias for any
legacy marker. Capture-enabled rules alone preselect and install their candidate before `LS`; unflagged rules
retain their current `LS`-before-selection order.

## Five dependency-ordered leaves

1. `.6.1` adds authored/static/compiled identity and a dormant final consumer. `SpecFile` gains a defaulted
   logical `source_id`; named and anonymous declarations share one authored order through the generated pinned
   Unicode-17 rule-label scanner; ASCII-digit-only names are rejected; selector provenance and the dedicated
   directive survive compilation. The exact nine diagnostics become source-aware. The consumer lives at
   `lua/test/inter_match_gap_capture_contract_test.lua`, while ten checker-local mutations keep it absent from
   ordinary, canonical, and rooted execution on both ABIs.
2. `.6.2` extends the existing recognition runtime authority. Its invocation frame owns activation,
   immutable input and invocation identity, detached entry-slot identity, committed gap cursor, accepted-edge
   count, and current gap. Existing token records snapshot the mutable gap members for rollback; the underlying
   detached transaction state remains exactly cursor, boundary, and marks. Private accessors use ordinary action
   dispatch without enlarging the 246-name supported ActionIR inventory. Candidate context spans action/target
   execution and `LE`; child-extended cursor state commits before `IT`; successful tails precede `LX`, `EX`, or
   `E`. Nested frames hide and restore parent candidates, and rollback restores the same checkpointed owner.
   There is no second stack, cursor, token family, or ABI-specific path. PUC Lua rejected a first version at its
   chunk-local-variable ceiling; semantic-slot emission and candidate preparation therefore live as internal
   module-table methods instead of new top-level locals. They are not facade exports, and this retains Lua-5.1/
   LuaJIT compatibility without changing authority.
3. `.6.3` keeps normalized `SpecFile` JSON as the sole reconstruction carrier and recompiles normally. Descriptor
   rule metadata adds fresh detached `regex_slots`, `capture_gaps`, and five-field `resolved_slot_edges` values,
   preserving legacy `resolved_edges` and `{label,idx}` references. Direct and traced generated execution spend
   the same interpreter; source format 2 and ordered `{label,family}` plan rows remain exact.
4. `.6.4` calls `emit_lua_source_v2` unchanged and independently loads ten value plus two typed-error modules in
   fresh PUC-Lua and LuaJIT child processes. All modules, runners, traces, and cleanup stay below the existing
   repository-routed `TMPDIR`. The exact Lua workspace oracle advances from 18 to 19 owners while its three
   dual-ABI native modules remain exact.
5. `.6.5` reuses the existing primary CLI adapter, removes dormancy, and executes the nine roles exactly once on
   each ABI: `native_execution`, `ordinary_reconstruction`, `descriptor`, `generated_plan`, `emitted_source`,
   `target_lifecycle`, `recursion_and_rollback`, `portable_diagnostics`, and `primary_command`. Ordinary,
   canonical, and rooted registration are each exact once per ABI. Only `puc_lua_runtime` and `luajit_runtime`
   advance, taking governance from 5/4/58 to 7/2/60 by appending their two runtime regressions. Ten dormancy
   mutations became sixteen admission mutations. The subsequent `.7` leaves completed recurring and public admission.

## Historical `.6.5` admission boundary

All five implementation/admission leaves are complete. `SpecFile.source_id` is the sole logical static-source carrier and
defaults to `inline` for legacy constructors/JSON. Direct parsing, both staged layers, normalized JSON, and the
effective spec embedded by source emission retain it. A relative loaded request retains caller spelling; an
absolute request reduces to its basename, so resolved repository or scratch paths cannot leak into compiled
provenance.

Named and anonymous regex declarations now share one authored order on both Lua ABIs. The parser retains
unindexed, numeric, named, and malformed selector authorship; validation resolves names exactly and reports the
neutral source-aware declaration, selector, directive, eligibility, and legacy-conflict boundaries. Compiled
rule JSON adds ordered slot rows and nullable directive evidence, while compiled edge JSON adds the five-field
selector identity. Descriptor rule metadata now adds fresh detached `regex_slots`, nullable `capture_gaps`, and
five-field `resolved_slot_edges`; descriptor action edges, `resolved_edges`, `{label,idx}` dependency refs,
rule-slot events, generated format 2, and `{label,family}` plans stay byte/shape compatible. Loaded descriptor
rows truthfully retain their caller-logical source id, while an inline reconstruction uses `inline`; mutating
either detached projection cannot mutate compiled state.

The permanent consumer passed 392 assertions on both PUC Lua and LuaJIT at this checkpoint, explicitly and
through every admitted route: 178 metadata assertions, 33 private native assertions, 46 carrier
assertions, 105 independently emitted assertions, and 30 admission assertions. The carrier group
round-trips normalized `SpecFile` JSON, checks descriptor detachment and provenance, and executes Unicode,
child-extended, nested, recursive, rollback, and typed-error cases through direct and traced generated entrypoints
on the same engine. The emitted group calls unchanged `emit_lua_source_v2`, independently loads ten value and two
typed-error modules in fresh children for each ABI, compares native/direct/traced outcomes and exact plans, and
retains generated trace/source identity. Its workspace, runner, manifest, traces, and child output stay below
repository-routed `TMPDIR`; the child consumes trace bytes before recursive cleanup and returns them in its JSON
envelope. The checkpoint's storage census recorded 19 owners with three dual-ABI native modules. Sixteen checker-
local admission mutations require consumer identity, exact role order, primary composition, ordinary/canonical/
rooted multiplicity and order, later-public ownership, and facade absence. Native, carrier, independently emitted,
and primary roles execute through the same invocation/token authority. Private admission recorded 7/2/60.
[[inter-match-gap-recurring-public-closeout-plan]] records the subsequent recurring and public rollout,
which reached 9 complete / 0 pending with 63 mutations at closeout.

## Existing authorities to preserve

The current recognition frame/token stack is the sole live-state owner. Nested calls naturally hide the parent
candidate and exact rollback restores the committed cursor, accepted count, and current gap alongside ordinary
cursor/boundary/marks state. Entry-slot identity is passed directly into a child invocation; direct entry uses
`nil`. The immutable input `SourceAuthority` remains the only bridge from zero-based UTF-8 byte registers to
detached Unicode-scalar spans and exact text. Runtime spans retain input source id `input`; static provenance uses
the separate logical spec identity, where inline parsing is `inline` and loaded requests retain a caller-logical,
path-opaque identity.

The emitted module already embeds normalized `SpecFile` JSON as ASCII hex, reconstructs it, recompiles it, and
uses the shared interpreter for direct and traced entrypoints. Gap support therefore needs no production emitter
fork, plan field, ABI branch, or generated-format revision. Facade/schema/MCP/capability/CLI/README surfaces do
not gain gap authority during the private rollout.

## Links

- Neutral contract and current rollout: [[inter-match-gap-executable-contract-plan]]
- Existing Lua rule-slot timing: [[lua-rule-slot-marker-execution]]
- Existing Lua transaction authority: [[lua-recognition-transaction-integration]]
- Existing Lua source authority: [[lua-runtime-matching-state]]
- Existing Lua generated-source authority: [[lua-generated-source-v2-rule-local-cursor]]
- Existing Lua storage boundary: [[lua-project-data-ssd-storage]]
- Decision: ADR `0045`
- Task owner: `docs/tasks/INTER-MATCH-GAP-CAPTURE.md`
