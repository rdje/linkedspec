# SESSION-STARTUP-READING: semantic part 04-49

Current task evidence; navigation and frontier: docs/tasks/SESSION-STARTUP-READING.md.
After an owned edit run: perl tools/update_task_tree_index.pl --tree SESSION-STARTUP-READING

- ID: `SESSION-STARTUP-READING.4`
  Status: `pending`
  Goal: Read the complete mdBook and check its explanations against the roadmap and codebase.
  Acceptance: Split by SUMMARY.md chapters and bounded ranges before execution; read every chapter and own any verified drift.
  Verification: Physical source reading is complete under .31/.3.2.42: 50 files / 1,956,582 bytes,
    exact baseline identity and nonoverlapping interval/hash proof. Formal codebase/roadmap reconciliation,
    subsequent deltas, and rendered inspection remain pending; .41 owns the additional verified book drift.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.5`
  Status: `pending`
  Goal: Complete supplied-policy adoption/update comparisons and the startup alignment review before implementation.
  Acceptance: Record local adoption evidence and applicable donor updates; own any required changes; confirm all
    three reading answers Yes. Review and complete `.29` as part of adoption before this closeout, then route to
    the remaining tracked startup repairs before restoring RUST-MUTATION-TESTING.1. During alignment, qualify
    ADR 0055 section 5 against the later all-twenty repair: only explicit overlay components enforce transport
    pre-dispatch denial; unsupplied components stay with native diagnostics. `.3.2.36` records matching neutral/
    embedded policy evidence; preserve historical decision evidence while making its current boundary explicit.
  Verification: `pending`
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.6`
  Status: `done`
  Goal: Reconcile managed-run liveness reporting across restricted and permitted process inspection.
  Acceptance: Use one known live controlled run and compare same-run read-only `--list`, PID/group probes, and
    permitted process inspection; record exact mechanism and locations. Any confirmed false-dead cleanup boundary
    receives a repair leaf and a non-destructive regression plan before recovery is used. No ambiguous deletion.
  Verification tier: `focused`
  Focused checks: Controlled repository-managed live-process probe; read-only restricted/permitted run and process inspection; exact liveness-owner source review; `bash scripts/check_memory_architecture.sh`; `bash scripts/check_doctrines.sh`; both `tools/roll_document_history.pl --check` surfaces; `git diff --check`.
  Canonical trigger: `none` — diagnostic evidence and startup tracking only; any repair requires a separate infrastructure leaf.
  Verification: `ed50c2014:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .6. Restricted EPERM mislabels a live run as abandoned.
  Commit: `SESSION-STARTUP-READING.6 - diagnose denied liveness probes` — Exact causal evidence and owned repair; no production change or deletion test.
- ID: `SESSION-STARTUP-READING.7`
  Status: `pending`
  Goal: Repair permission-denied liveness handling before any managed recovery or mutation workspace workflow.
  Dependencies: `.3`, `.4`, `.5` required-reading completion; `.6` causal evidence.
  Acceptance: Distinguish confirmed absence from denied/unknown PID and group inspection; denied or unknown
    results must retain scratch. Cover wrapper, child, group, normal drain, recovery, and retained-failure purge
    with non-destructive deterministic EPERM/ESRCH tests and a live restricted-process control. Preserve positive
    dead-run cleanup, signal forwarding, PID-reuse conservatism, same-volume storage, and valid marker ownership.
    Verify child process-group establishment before trusting the recorded group identity: `.3.2.27` observed
    a child setpgid EPERM warning followed by successful generation. Its original PGID was not captured;
    a subsequent PID/PGID control matches. Distinguish benign parent/child setup races from failed group
    establishment with controlled evidence, and retain scratch if the group identity cannot be established.
    Update Toolbox/book/KM claims, run focused lifecycle/storage/dependent checks and exact canonical proof.
    Split into bounded children before implementation if needed; reading prerequisites remain mandatory.
  Reading Lua .1.21 recurrence: The managed PUC descriptor run emits child setpgid EPERM for child47639 then passes 912 assertions and exits0. Its original PGID was not captured. A separate control has matching PID/PGID50782 and read-only listing finds zero runs; neither retroactively proves the original group. Existing establishment/failure repair and recovery/purge restrictions remain. Evidence: docs/knowledge/lua-spec-ast-loader-reading-and-validation-gaps.md.
  Integration .5.3 recurrence (September20): Exact concurrent consumer replay captures a clean LuaJIT command with correct values/status0 plus the wrapper's child setpgid EPERM diagnostic for child571. A separate1000-command PID/PGID probe captures a warning for child29222 with actual PID=PGID29222 and parent28526; all1000 commands exit0 with expected groups. This is measured successful establishment in a warned invocation, not proof of its kernel/timing cause or all lifecycle paths. The earlier PUC stream was lost and is not retroactively identified. Preserve this actual warned-group control in the eventual repair; do not filter warnings or waive denied/unknown handling. Source and all .3/.4/.5 prerequisites remain unchanged. Canonical evidence: docs/knowledge/project-data-liveness-permission-denial.md; raw evidence: .linkedspec-data/scratch/backend-integration53.
  Verification: `pending`
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.8`
  Status: `pending`
  Goal: Make bootstrap diagnostic comparison state describe the current invocation.
  Dependencies: `.3`, `.4`, `.5` required-reading completion; `.7` cleanup safety repair precedes this repair.
  Acceptance: Reproduce successful comparison followed by unsuccessful comparison with the shared cache and
    an injected state. Clear stale comparison output on every attempt, including empty/undefined/throwing or
    unavailable comparison paths; preserve primary bootstrap behavior, recursion protection, and successful
    comparison capture. Add focused regression proof, review actual metadata consumers and public explanation,
    update Knowledge and continuity, and commit before returning to Rust mutation setup.
  Verification: `pending` — `.3.2.3` owns the non-destructive diagnostic evidence, not this repair.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.9`
  Status: `pending`
  Goal: Preserve regex-literal delimiters when reading attached conditional tails.
  Dependencies: `.3`, `.4`, `.5` required-reading completion; repairs `.7` then `.8` precede this repair.
  Acceptance: Lock the observed truncated brace/parenthesis tails and public `matches("}", /}/)` failure with
    quoted-pattern controls. Repair lexical recognition using the established regex-versus-division contract;
    cover escaped slashes, character classes, nested delimiters, quoted text, and action/blind/lifecycle callers.
    Preserve full tail/source positions and exact diagnostics for malformed inputs. Check self-hosted grammar
    alignment, run focused direct/dependent proof, update book/Knowledge/continuity, and commit before mutation setup.
  Verification: `pending` — `.3.2.4` owns diagnosis; no repair is claimed before mandatory reading.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.10`
  Status: `pending`
  Goal: Eliminate unbound package-variable inputs from the AND_BCODE variant handoff.
  Dependencies: `.3`, `.4`, `.5` required-reading completion; repairs `.7`–`.9` precede this repair.
  Children: `.10.1`
  Acceptance: Reproduce the isolated argument/global differential from `.3.2.8`; the builder must depend only
    on explicit current inputs. Trace whether the legacy regex/I-block extension has any supported caller and
    either remove its dead handoff or wire supported data at the correct semantic boundary. Preserve ADR 0010
    entry-without-self-match and current blind-call/cursor ownership; do not enable parent regex matching merely
    by forwarding the missing fields. Lock private-state independence and relevant live/generated AND controls,
    reconcile accepted attached I-block behavior, update book/Knowledge as warranted, and commit before mutation
    setup. Split scope before implementation if cross-backend/public contract work is required.
  Verification: `pending` — `.3.2.8` proves the private handoff defect. `.10.1` repairs the public compilation failure with seeded package values.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.10.1`
  Status: `done`
  Activation commit: `3e11891d6c61b04e6681f52e4ac97570914d2666`.
  Goal: Make public Perl blind AND compilation independent of package values.
  Dependencies: `.14.1.1` owns the preceding active-handler capture repair. This child isolates public variant assembly. The legacy optional emitter path and broader reconciliation remain with `.10` and `.14.1`.
  Acceptance: Seed the package regex list and per-regex I-block individually and together. Preserve exact generated source, native and independently loaded results and the blind entry cursor. Exercise inputs matching the authored and seeded parent regexes.
  Verification tier: `focused`
  Focused checks: `perl -c -Iperl perl/LinkedSpec/SpecEntry.pm`; `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/perl_blind_scalar_declarations.t t/generated_source_contract.t t/rule_local_cursor_perl_execution.t t/blind_child_retv.t t/referenced_blind_intermediate.t t/and_per_regex_lifecycle.t`; `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. This repairs generated source for an existing Perl handler family.
  Claim verification: none: Exact source equality, expected edge result, and cursor assertions across package states.
  Verification: The parent source fails the new seeded compiler and runtime subtest. All six final Perl suites and mdBook rendering pass.
  Commit: `SESSION-STARTUP-READING.10.1: isolate blind AND generation from package state`.

  Acceptance Checklist (.10.1):

  - [x] **REPRODUCE / ISSUE** — `LinkedSpec::emit_generated_source` adds a parent match section when the package regex list is seeded. The jointly seeded case changes native results and raises errors in independently loaded source.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `SpecEntry::_build_handler_variants` passes unbound `@REs` and `$and_icode` references to the public AND_BCODE builder.
  - [x] **FIX** — Build the blind AND variant with the current rule context and authored child calls.
  - [x] **ADDRESSED (verified)** — Individual and combined package seeds produce byte-identical source, correct blind-edge results and the same entry cursor for both inputs.
  - [x] **NO REGRESSION** — Native, generated, cursor ownership, per-regex lifecycle and blind-call suites pass.
  - [x] **LOCKSTEP** — Clarify the public compiler and explicit low-level emitter boundaries in the mdBook and Knowledge card.

- ID: `SESSION-STARTUP-READING.11`
  Status: `pending`
  Goal: Correct validation diagnostic source context and rule attribution.
  Dependencies: `.3`, `.4`, `.5` required-reading completion; repair `.10` precedes this activity.
  Children: `.11.1`, `.11.2`, `.11.3`
- ID: `SESSION-STARTUP-READING.11.1`
  Status: `done`
  Activation commit: `1bc0c93408dbfeae785a0ceedb61e6a78b4d981f`.
  Goal: Return the actual next source line and preserve zero-valued text in DSL error context.
  Acceptance: Lock first/middle/last/empty/trailing-newline controls and the literal line `0`; correct
    get_dsl_context and its formatter without changing diagnostic position units or validation acceptance.
    Cover direct context, callback detail, and public Get runtime context; update book/Knowledge and commit.
  Verification tier: `focused`
  Focused checks: Before/after validator and public `LinkedSpec::Get` context; `t/action_delimiter_validation.t`, `t/actionir_cr_comments.t`, `t/native_spec_resolution.t`; diagnostic-output contract and `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. This corrects Perl diagnostic text within the existing validation contract.
  Claim verification: none: Exact authored diagnostic and compatibility assertions.
  Baseline: Current-line repetition and loss of literal `0` reproduce through direct context and public compiler details.
  Verification: The delimiter and native loader suites pass. `t/actionir_cr_comments.t` passes its validation assertions and returns the same two CR-pattern execution failures with both the committed and repaired validators. `.34.5` owns that existing defect.
  Commit: `SESSION-STARTUP-READING.11.1: preserve physical lines in Perl validation context`.

  Acceptance Checklist (.11.1):

  - [x] **REPRODUCE / ISSUE** — `LinkedSpec::Get` reports the failing source again as `Next` and omits the neighboring `0` from the error detail.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `Validation::get_dsl_context` selected the current index again for the next row. It used truthiness for the current text, and the formatter used truthiness for adjacent rows.
  - [x] **FIX** — Select adjacent rows by their physical indexes and use definedness and line length to retain literal zero.
  - [x] **ADDRESSED (verified)** — Direct context and `LinkedSpec::Get` regressions PASS. The validation callback and `last_error` agree on `Previous: 0` and `Next: 0`.
  - [x] **NO REGRESSION** — The delimiter checks PASS. The regression keeps the failure at `validate_dsl_syntax` and exercises original positions with Unicode and CRLF, including first, last, blank and trailing lines.
  - [x] **LOCKSTEP** — The mdBook example is the tested rejected input, and `bash tools/run_mdbook_local.sh` PASS. The Knowledge card preserves the remaining attribution defects.

- ID: `SESSION-STARTUP-READING.11.2`
  Status: `pending`
  Goal: Report the actual physical occurrence of repeated source lines in validation failures.
  Dependencies: `.11.1`
  Acceptance: Replace content-based first-occurrence lookup with the current line's source offset across
    affected validator/reporting callers. Repeated identical headers must report the second definition;
    repeated text in comments/strings/body members must not steal an error position. Preserve Unicode/CRLF,
    same-line offsets, stable codes, and strict-mode behavior; run direct/public controls, update docs, and commit.
  Verification: `pending` — `.3.2.9` proves a line-4 duplicate reported at line 1.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.11.3`
  Status: `pending`
  Goal: Attribute invalid regex diagnostics to the containing rule during the regex-validation pass.
  Dependencies: `.11.2`
  Acceptance: Track the current regex-pass owner instead of retaining the final paragraph-pass rule.
    Cover first/middle/last rules, inline and following-line regexes, named/anonymous slots, callbacks,
    and public runtime context. Preserve rejection and codes; reconcile book/Knowledge, verify, and commit.
  Verification: `pending` — `.3.2.9` proves Top's invalid regex is attributed to Next.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.12`
  Status: `pending`
  Goal: Preserve authored execution order when bare and explicit edges share one ownership family.
  Dependencies: `.3`, `.4`, `.5` required-reading completion; diagnostic repair activity `.11` precedes this repair.
  Acceptance: Lock the bare-before-explicit OR priority and AND child-order failures with all-bare,
    all-explicit, and explicit-before-bare controls. Normalize through one authored sequence so execution,
    dependencies, descriptor edges, and supported generated carriers agree. Preserve lifecycle-generated
    actions, grouped/indexed/named selectors, duplicate slots, repeated families, and mixed-ownership rejection.
    Verify native and emitted/loaded/trace routes plus direct-dependent conformance and backend comparison;
    update book/Knowledge and commit before mutation setup. Split bounded children before implementation if
    carrier/public work exceeds one safe slice. Do not change the existing authored-order contract.
  Verification: `pending` — `.3.2.11` proves native OR/AND failures and isolates the collection/normalization split.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.13`
  Status: `pending`
  Goal: Preserve attached code by blind-edge occurrence when a rule calls the same target more than once.
  Dependencies: `.3`, `.4`, `.5` required-reading completion; authored-order repair `.12` precedes this repair.
  Acceptance: Lock repeated-target versus equivalent-distinct-target OR/AND controls. Preserve each occurrence's
    code and no-code identity through RuleIR, EmitContext, HandlerIR, dispatch, trace, and supported generated
    carriers; target names alone cannot select an occurrence. Cover different blocks, side effects, no-block
    entries, repeated families, first-match short-circuiting, cursor/recognition state, lifecycle code, and order.
    Verify native and emitted/loaded routes plus direct-dependent conformance and backend comparison; update
    book/Knowledge and commit before mutation setup. Split bounded children before implementation if carrier/
    public work exceeds one safe slice. Repeated targets must remain accepted with their own attached behavior.
  Verification: `pending` — `.3.2.13` proves native AND/OR failures and isolates hash overwrite plus name dispatch.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.14`
  Status: `pending`
  Goal: Preserve literal data and invocation-local result state in I-block and repeated-action emission.
  Dependencies: `.3`, `.4`, `.5` required-reading completion; blind occurrence repair `.13` precedes this activity.
  Children: `.14.1` through `.14.10`.
- ID: `SESSION-STARTUP-READING.14.1`
  Status: `pending`
  Goal: Rewrite executable I-block/repeated-action returns without modifying literals, identifiers, or nested return scopes.
  Children: `.14.1.1`, `.14.1.2`
  Acceptance: Lock selected per-regex I-block plain/return/returning payloads and explicit-edge controls, plus
    bounded REP plain/return/return-value cases. Cover all retained return-to-assignment emitter sites.
    Replace whole-string substitution with an appropriate structured or token-aware lowering boundary;
    preserve quote/regex/comment contents, escaped forms, identifiers, nested blocks/functions, actual return
    semantics, and capture bridges. Reconcile every retained AND I-block rewrite site with `.10` handoff
    decisions; prove native and emitted/loaded behavior plus direct-dependent conformance and backend comparison.
    Update book/Knowledge and commit. Split safe children first if the shared lowering change exceeds this slice.
  Verification: `pending` — `.3.2.14` captures I-block literal corruption; `.3.2.15` proves bounded REP corruption too.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.14.1.1`
  Status: `done`
  Activation commit: `c30d390496ec082362f16a110915a40f506cf283`.
  Goal: Preserve literal and callable contents while capturing results in the Perl AND I-block and repeated-action templates.
  Dependencies: `.14.3`; the blind-edge handoff remains governed by `.10` and `.13`.
  Acceptance: Preserve strings, escaped quotes, pattern operands, comments, identifier spelling and executable returns inside nested callables. Exercise single and ordered AND slots and repeated actions in native and independently loaded Perl. Preserve action fallthrough, collected values, capture bridges and cursor positions. Leave broader cross-backend and blind-edge integration under `.14.1`.
  Verification tier: `focused`
  Focused checks: `perl -c -Iperl perl/LinkedSpec/HandlerVariantEmitter.pm`; `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/repeated_action_result_perl_contract.t t/generated_source_contract.t t/recognition_handler_effects.t`; `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/trace_ruleir_planning.t t/sparse_and_action_slots_perl_regression.t t/duplicate_regex_slot_identity_perl_contract.t t/perl_blind_scalar_declarations.t`; `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. This repairs Perl result capture in existing handler variants.
  Claim verification: none: Authored expected values, cursors, scope and source text on the selected runtime routes.
  Verification: Parent emitter fails the new literal/callable subtest. All eight final Perl suites and mdBook rendering pass. The Perl CLI and PUC Lua 5.4.8 CLI preserve the tested string payloads, with the sole-regex AND result packaged as a Perl list and a Lua scalar.
  Commit: `SESSION-STARTUP-READING.14.1.1: preserve Perl action literals during result capture`.

  Acceptance Checklist (.14.1.1):

  - [x] **REPRODUCE / ISSUE** — `LinkedSpec::Get` and freshly loaded `LinkedSpec::emit_generated_source` change string values and regex matches. The old emitter rewrites an identifier and the control flow of a nested Perl subroutine.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Three active `HandlerVariantEmitter` templates substitute over entire lowered action strings, including quoted, commented or nested source.
  - [x] **FIX** — Select executable return tokens at the enclosing action scope, then assign to the existing result destination. Skip quotes, comments, identifiers, literal keys and nested Perl subroutine bodies.
  - [x] **ADDRESSED (verified)** — Native and independently loaded Perl preserve literals and nested early returns with the correct cursor, AND capture bridge and repeated-action fallthrough.
  - [x] **NO REGRESSION** — Lifecycle, repetition, generated, recognition effects, planning, sparse action, duplicate-slot and blind-scalar suites pass.
  - [x] **LOCKSTEP** — Update the mdBook and Knowledge card. Record the bounded Perl/Lua CLI comparison and retain blind handoff ownership.

- ID: `SESSION-STARTUP-READING.14.1.2`
  Status: `done`
  Activation commit: `2bda2edc6a5fc4791cad03f6bca0decb3e303d72`.
  Goal: Preserve literal and callable results in an explicitly supplied Perl blind AND match section.
  Dependencies: `.14.1.1` owns the shared return capture pass, and `.10.1` isolates public blind AND variant assembly.
  Acceptance: Build the low-level handler with an explicit regex and per-regex I-block. Verify exact literal and nested return values, the capture bridge, child result, required match and cursor. Preserve public blind entry behavior.
  Verification tier: `focused`
  Focused checks: `perl -c -Iperl perl/LinkedSpec/HandlerVariantEmitter.pm`; `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/perl_blind_scalar_declarations.t t/generated_source_contract.t t/and_per_regex_lifecycle.t`; `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. This repairs literal capture in an existing explicit Perl emitter path.
  Claim verification: none: Exact expected match, miss, cursor and collected values in the explicit handler control.
  Verification: The parent template fails the new emitted runtime subtest. All three Perl suites and mdBook rendering pass.
  Commit: `SESSION-STARTUP-READING.14.1.2: preserve literal returns in explicit blind AND emission`.

  Acceptance Checklist (.14.1.2):

  - [x] **REPRODUCE / ISSUE** — `LinkedSpec::HandlerVariantEmitter::_emit_handler` renders a supplied `and_bcode` regex section that changes a quoted `returning` value and the scope of a nested return.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `_emit_and_bcode_handler` still substitutes over its complete lowered I-block string.
  - [x] **FIX** — Capture executable returns with the same helper as the other AND templates.
  - [x] **ADDRESSED (verified)** — The emitted handler collects the original literal, nested return, regex capture and child result. A required miss returns null at the original cursor.
  - [x] **NO REGRESSION** — Public blind AND generation, scalar declarations, generated-source contracts and per-regex lifecycle pass.
  - [x] **LOCKSTEP** — Connect the explicit emitter path to the shared capture behavior in the mdBook and Knowledge card.

- ID: `SESSION-STARTUP-READING.14.2`
  Status: `pending`
  Goal: Make generated single-acode AND I-block and repeated-acode result storage invocation-local.
  Dependencies: `.14.1`
  Children: `.14.2.1`, `.14.2.2`, `.14.2.3`
  Acceptance: Give each invocation its own internal result slot without changing the rule accumulator or
    authored variable identity. Prove package-state independence, no writes to the SpecEntry package slot,
    repeated same-parser and cross-parser calls, recursion, Unicode labels, I-plus-edge collection, and all
    retained handler variants. Verify native/emitted-loaded routes and direct-dependent matrices, update
    book/Knowledge, and commit before mutation setup. Preserve recognition/cursor and return-shape contracts.
  Verification: `pending` — `.3.2.14` proves I-block package dependency; `.3.2.15` also proves REP package writes on plain literals.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.14.2.1`
  Status: `done`
  Activation commit: `131ee3e065be85a48ab0086c8f4bb281109efef0`.
  Goal: Preserve authored working variables that share the rule label during Perl action result capture.
  Dependencies: `.14.3` isolates package state and `.14.1.1` selects executable returns in the affected active variants. The legacy blind emitter and full carrier matrix remain with the parent tasks.
  Acceptance: Preserve authored state across a single AND I-block and E or explicit edge, and across repeated returns and iteration hooks. Verify explicit null results, effects-only actions, and collision-free generated variable names through native and independently loaded Perl.
  Verification tier: `focused`
  Focused checks: `perl -c -Iperl perl/LinkedSpec/HandlerVariantEmitter.pm`; `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/repeated_action_result_perl_contract.t t/generated_source_contract.t t/recognition_handler_effects.t t/sparse_and_action_slots_perl_regression.t t/perl_blind_scalar_declarations.t`; `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. This repairs captured result storage in existing Perl handlers.
  Claim verification: none: Exact expected values, cursors and diagnostics in the owned scopes.
  Verification: The parent emitter overwrites the authored value in native and independently loaded E-block, edge and repetition routes. All six final Perl suites and mdBook rendering pass. Direct Perl CLI probes return the preserved authored state in both handler families.
  Commit: `SESSION-STARTUP-READING.14.2.1: preserve authored Perl rule-name bindings`.

  Acceptance Checklist (.14.2.1):

  - [x] **REPRODUCE / ISSUE** — `LinkedSpec::Get` and independently loaded `LinkedSpec::emit_generated_source` expose overwritten authored values in AND finalization and upon repeated action entry or iteration.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The selected `HandlerVariantEmitter` templates assign captured values to the rule-name scalar, including when a preamble already declares it as an authored working variable.
  - [x] **FIX** — Select a separate capture slot for the authored-name collision. Slot presence preserves both explicit null and the effects-only collection fallback.
  - [x] **ADDRESSED (verified)** — Native and loaded cases preserve authored values, exact collected values, cursor positions, and an authored spelling that overlaps a generator name.
  - [x] **NO REGRESSION** — Lifecycle, repetition, recognition, sparse dispatch, blind-scalar, generated-source and direct CLI checks pass.
  - [x] **LOCKSTEP** — Update the compiler and DSL book chapters and the canonical Knowledge card. Record the observed broader backend difference with `.14.1`.

- ID: `SESSION-STARTUP-READING.14.2.2`
  Status: `done`
  Activation commit: `1813b5f38f4268bc54c9d4396378709098ea7296`.
  Goal: Make generated Perl source with Unicode text independently loadable as UTF-8 bytes.
  Dependencies: `.14.2.1` isolates the authored result slot. ADR0051 owns exact Unicode label identity.
  Acceptance: Compile the UTF-8 bytes of a generated parser in a fresh Perl process. Preserve a Unicode rule label and source identity, exact result and cursor, and equality with the source captured by `LinkedSpec::Get`. Preserve the existing ASCII preamble.
  Verification tier: `focused`
  Focused checks: `perl -c -Iperl perl/LinkedSpec/Compiler.pm`; `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/generated_source_contract.t t/unicode_rule_recognition_runtime.t t/recognition_handler_effects.t`; `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. This repairs generated Perl source loading with the existing format and metadata.
  Claim verification: none: Exact label and source identity, parse output, cursor and preamble assertions.
  Verification: Native and decoded eval routes accept `Töp::AND`. The parent emitter fails the fresh UTF-8 byte-stream control or corrupts the Unicode source identity. The corrected AND lifecycle suite and all three unchanged dependent suites pass. mdBook rendering and source capture agree with the documented boundary.
  Commit: `SESSION-STARTUP-READING.14.2.2: declare UTF-8 in generated Perl source`.

  Acceptance Checklist (.14.2.2):

  - [x] **REPRODUCE / ISSUE** — A fresh Perl process rejects UTF-8 bytes from `LinkedSpec::emit_generated_source` for a Unicode rule label. An ASCII rule with Unicode source identity loads with altered metadata.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The Compiler preamble omits a UTF-8 declaration even when the assembled source includes non-ASCII text.
  - [x] **FIX** — Select the UTF-8 preamble from the actual emitted chunks before returning or flushing the generated source.
  - [x] **ADDRESSED (verified)** — Standalone UTF-8 files retain the exact label, source identity, parsed value and cursor. `LinkedSpec::Get` captures identical source.
  - [x] **NO REGRESSION** — ASCII-only output retains its preamble, and the per-regex, generated-source and recognition suites pass.
  - [x] **LOCKSTEP** — Update the mdBook and Unicode rule-label fact card. Track host-incompatible initial characters independently in `.14.2.3`.

- ID: `SESSION-STARTUP-READING.14.2.3`
  Status: `pending`
  Goal: Represent valid rule labels that Perl cannot use as lexical variable names.
  Children: `.14.2.3.1`, `.14.2.3.2`, `.14.2.3.3`, `.14.2.3.4`, `.14.2.3.5`, `.14.2.3.6`, `.14.2.3.7`, `.14.2.3.8`, `.14.2.3.9`, `.14.2.3.10`, `.14.2.3.11`
  Acceptance: Preserve exact ADR0051 labels and references while assigning legal internal Perl symbols. Cover decimal and combining-mark starts, label identity, mode handlers, native and standalone generated execution. Split the name and descriptor migrations into owned slices before broad implementation.
  Verification: `pending` — Before `.14.2.3.1`, `LinkedSpec::Get` failed selected Default and AND compilation at the generated declaration for `9Top`, `9` or the leading combining mark. The remaining handler and reference families still need verification.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.14.2.3.1`
  Status: `done`
  Activation commit: `e8a9bb24045f5694fd88744cac6ae92f7df69cc3`.
  Goal: Execute host-incompatible initial rule labels in regex-only Default and single structural AND Perl handlers.
  Dependencies: `.14.2.2` owns standalone UTF-8 output. ADR0051 owns the accepted labels and exact identity.
  Acceptance: Use legal internal variable names and preserve original rule keys. Cover digit-leading, digit-only and leading combining-mark labels, distinct numeric spellings, and authored collisions with the generated variable name through native and standalone emitted Perl. Other handler families remain with `.14.2.3`.
  Verification tier: `focused`
  Focused checks: `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/generated_source_contract.t t/unicode_rule_recognition_runtime.t t/rule_local_cursor_perl_execution.t t/perl_blind_scalar_declarations.t`; `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. This repairs generated Perl handlers and descriptor keys for existing rule labels.
  Claim verification: none: Exact label, result, cursor and error assertions on the selected runtime routes.
  Verification: The parent sources fail the new native and standalone tests. The repaired cases preserve authored storage, exact entry metadata and cursor positions. The Perl file CLI selects `9Top`, `009` and `9` independently.
  Commit: `SESSION-STARTUP-READING.14.2.3.1: preserve structural Perl rule labels in generated handlers`.

  Acceptance Checklist (.14.2.3.1):

  - [x] **REPRODUCE / ISSUE** — Native parser and standalone source generation fail when a digit or leading combining mark is placed directly in a generated lexical name.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `SpecEntry` and the single structural AND emitter reuse the DSL label for Perl storage. Bare generated descriptor keys also interpret digit-only spellings as numbers.
  - [x] **FIX** — Select a legal internal storage name and a quoted exact descriptor key when Perl cannot use the label as an identifier.
  - [x] **ADDRESSED (verified)** — Native and independently loaded handlers preserve digit and combining-mark starts, distinct numeric selectors and authored variable names.
  - [x] **NO REGRESSION** — File CLI selection, generated-source contracts, Unicode identity, cursor and blind-scalar checks cover the directly affected behavior.
  - [x] **LOCKSTEP** — Update the mdBook and Unicode rule-label fact card. The parent owns additional handler forms and reference tests.

- ID: `SESSION-STARTUP-READING.14.2.3.2`
  Status: `done`
  Activation commit: `d66307d875b8b07aac4590718fd899d5449078bd`.
  Goal: Preserve exact rule labels through ordered structural AND result collection in Perl.
  Dependencies: `.14.2.3.1` separates private storage and descriptor identity.
  Acceptance: Preserve each I-block result, rule and slot identity, and cursor for the full match and required miss in native and standalone generated Perl. Exercise digit-leading and combining-mark-leading labels and collisions with authored collection names. Keep indexed or blind edges and repeated families under `.14.2.3`.
  Verification tier: `focused`
  Focused checks: `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/generated_source_contract.t t/sparse_and_action_slots_perl_regression.t t/duplicate_regex_slot_identity_perl_contract.t`; `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. This repairs generated Perl collection storage for existing ordered AND rules.
  Claim verification: none: Exact expected payload, cursor, and rule metadata with a predecessor control.
  Verification: Parent compilation fails for `9Top` and the leading combining mark. The repaired cases return authored payloads in slot order. The exact predecessor `Top9` control establishes that a second-slot miss retains cursor 1 after the first slot matches. The three direct-dependent files pass. The lifecycle file passes after aligning the miss assertion with the predecessor; production sources did not change between runs.
  Commit: `SESSION-STARTUP-READING.14.2.3.2: preserve ordered AND labels during Perl collection`.

  Acceptance Checklist (.14.2.3.2):

  - [x] **REPRODUCE / ISSUE** — Native parser and standalone source generation reject an ordered structural AND with a digit or leading combining mark in its label.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The ordered AND template places the exact label directly in the collection variable declaration, pushes, and final return.
  - [x] **FIX** — Pass the chosen legal storage name through the ordered handler IR and use it in all three collection sites.
  - [x] **ADDRESSED (verified)** — Native and independently loaded cases preserve result order, regex captures, exact labels, and authored variables with overlapping collection names. The required miss retains the cursor of the ASCII control.
  - [x] **NO REGRESSION** — Lifecycle, generated contracts, sparse edges and duplicate-slot identity cover the affected emitter.
  - [x] **LOCKSTEP** — Update the mdBook and Unicode rule-label fact card. The parent owns indexed and blind references and repeated handler modes.

- ID: `SESSION-STARTUP-READING.14.2.3.3`
  Status: `done`
  Activation commit: `bd4b8e6b6eb3c1c8e8e4b19db71184c2cad0f790`.
  Goal: Preserve exact rule labels through generated Perl AND dependency-slot addressing.
  Dependencies: `.14.2.3.1` owns source keys and private symbol names, and `.14.2.3.2` owns ordered structural collection.
  Acceptance: Exercise explicit AND action edges with host-incompatible parent labels and distinct numeric dependency labels through native and standalone generated Perl. Preserve matching and required misses, authored target identity, collection boundaries, and cursor. Keep blind and repetition generations with the parent.
  Verification tier: `focused`
  Focused checks: `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/duplicate_regex_slot_identity_perl_contract.t t/actionir_contract_dependency_capture.t t/capture_boundary_quoted_labels.t`; `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. This repairs generated Perl dependency-slot addressing for existing AND rules.
  Claim verification: none: Exact expected edge results, match and miss cursors, and rule metadata with an ASCII control.
  Verification: The parent sources fail the numeric parent cases at the generated dependency map access. Native and standalone handlers select the distinct numeric label and retain the exact match, required miss and cursor after the repair.
  Commit: `SESSION-STARTUP-READING.14.2.3.3: preserve Perl AND dependency-slot rule labels`.

  Acceptance Checklist (.14.2.3.3):

  - [x] **REPRODUCE / ISSUE** — Native parser and standalone source generation reject an explicit AND edge with a digit-leading or digit-only parent label.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The emitted dependency reference uses the exact DSL label as an unquoted Perl key in both descriptor shapes.
  - [x] **FIX** — Reuse the Perl rule-key renderer for dependency references and standalone slot mappings.
  - [x] **ADDRESSED (verified)** — The selected native and standalone cases preserve the exact parent and target, consumed match, required miss and edge result.
  - [x] **NO REGRESSION** — Lifecycle, duplicate-slot identity, authored dependency and quoted-label suites cover the changed surface.
  - [x] **LOCKSTEP** — Update the mdBook and Unicode rule-label fact card. The parent owns additional modes and blind edges.

- ID: `SESSION-STARTUP-READING.14.2.3.4`
  Status: `done`
  Activation commit: `6f2b0cca4c6c04a85cbcd8eb7da5b1b262162fdd`.
  Goal: Preserve contract-valid rule labels in generated Perl repeated-choice handlers.
  Dependencies: `.14.2.3.1` owns the Perl storage name and key renderer, and `.14.2.3.3` owns exact dependency reference keys.
  Acceptance: Exercise regex-only repetition and repeated actions in native and standalone generated Perl. Preserve repeated results, null for a structural match, minimum-count miss, exact entry label and cursor. Exercise an authored variable that overlaps the generated storage spelling. Keep repeated AND and blind families under `.14.2.3`.
  Verification tier: `focused`
  Focused checks: `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/repeated_action_result_perl_contract.t t/generated_source_contract.t`; `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. This repairs generated Perl repeated-choice storage and descriptors for existing rule labels.
  Claim verification: none: Exact expected result, cursor and label assertions through native and standalone execution.
  Verification: The parent sources reject digit and combining-mark starts in repeated choices. Repaired standalone and native cases preserve the authored result list, regex-only null, exact entry labels and minimum-count miss. The Perl file CLI returns `["authored","B"]` for the digit-leading action rule.
  Commit: `SESSION-STARTUP-READING.14.2.3.4: preserve rule labels in Perl repeated choices`.

  Acceptance Checklist (.14.2.3.4):

  - [x] **REPRODUCE / ISSUE** — Native parser and standalone source generation reject a repeated-choice handler with digit or combining-mark starts.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The repeated-choice template reuses the label in the scalar and collection, and the matcher lookup interpolates it as a bare key.
  - [x] **FIX** — Use the private storage alias for repeated results and the exact key renderer for the matcher table.
  - [x] **ADDRESSED (verified)** — Both runtime routes preserve exact labels, ordered actions, regex-only nulls, authored storage names and the minimum-count miss cursor.
  - [x] **NO REGRESSION** — Lifecycle, repeated-action and standalone source contracts cover the changed surface.
  - [x] **LOCKSTEP** — Update the mdBook and Unicode rule-label fact card. The parent owns repeated AND, blind and remaining handler cases.

- ID: `SESSION-STARTUP-READING.14.2.3.5`
  Status: `done`
  Activation commit: `b806db5f9620d6cf56c8bcc8f19a56d39a96806d`.
  Goal: Preserve the exact `_` rule label without declaring a reserved Perl variable.
  Dependencies: `.14.2.3.1` separates source keys and private storage, and `.14.2.3.4` carries storage into repeated choices.
  Acceptance: Exercise `_` and `__` in native and standalone generated Perl. Preserve exact identity, results and cursor for the regex-only Default, structural AND and regex-only repeated cases. Keep blind and repeated AND variants under `.14.2.3`.
  Verification tier: `focused`
  Focused checks: `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/unicode_rule_recognition_runtime.t t/capture_boundary_quoted_labels.t`; `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. This repairs generated Perl variable selection for an existing rule label.
  Claim verification: none: Exact expected result, cursor and metadata identities through native and standalone execution.
  Verification: The parent sources reject `_` at `my @_` or `my $_`; the otherwise identical `__` control works. Repaired native and standalone handlers preserve the `_` result, cursor and selection identity in the scoped forms. The Perl file CLI selects `_` and `__` independently.
  Commit: `SESSION-STARTUP-READING.14.2.3.5: preserve the single-underscore Perl rule label`.

  Acceptance Checklist (.14.2.3.5):

  - [x] **REPRODUCE / ISSUE** — Native parser and standalone source generation reject a rule labeled `_` in the scoped handler forms.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The label fits the Perl identifier character class but has reserved scalar and array spellings.
  - [x] **FIX** — Select a private lexical name for `_` and keep the exact generated descriptor key.
  - [x] **ADDRESSED (verified)** — Native and independently loaded cases preserve `_` in Default, structural AND and repetition. The `__` control remains distinct.
  - [x] **NO REGRESSION** — Lifecycle, Unicode recognition and quoted-label suites cover the directly affected behavior.
  - [x] **LOCKSTEP** — Update the mdBook and Unicode rule-label fact card. The parent owns repeated AND, blind and remaining handler cases.

- ID: `SESSION-STARTUP-READING.14.2.3.6`
  Status: `done`
  Activation commit: `7a17bf2fcfe53befa9d352a534bfecde5294bcbb`.
  Goal: Preserve exact rule labels through generated Perl repeated AND action collection.
  Dependencies: `.14.2.3.2` owns ordered inner collection names and `.14.2.3.3` owns exact dependency lookup.
  Acceptance: Exercise digit and combining-mark starts in repeated AND actions through native and standalone generated Perl. Preserve collected authored values and null actions, the authored collection-name collision, minimum-count miss, exact label and cursor. Keep blind handler variants with the parent.
  Verification tier: `focused`
  Focused checks: `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/repeated_action_result_perl_contract.t t/rule_local_cursor_perl_execution.t`; `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. This repairs generated Perl repeated AND collection storage for existing rule labels.
  Claim verification: none: Exact expected result, cursor and label assertions through native and generated execution.
  Verification: The parent sources reject the digit and combining-mark labels at handler compilation. Repaired native and standalone handlers preserve each successful action outcome, including null, and keep the original cursor on the minimum-count miss.
  Commit: `SESSION-STARTUP-READING.14.2.3.6: preserve rule labels in Perl repeated AND actions`.

  Acceptance Checklist (.14.2.3.6):

  - [x] **REPRODUCE / ISSUE** — Native parser and standalone source generation reject repeated AND action rules with host-incompatible initial labels.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The outer repeated AND template uses the exact DSL rule label as the Perl collection variable name.
  - [x] **FIX** — Carry the selected legal storage name through the repeated handler and its inner ordered coderef.
  - [x] **ADDRESSED (verified)** — Native and independently loaded cases preserve each action result, null groups, exact metadata labels, and authored overlapping variable names.
  - [x] **NO REGRESSION** — Lifecycle, repetition and rule-local cursor suites cover the directly affected behavior.
  - [x] **LOCKSTEP** — Update the mdBook and Unicode rule-label fact card. The parent owns blind and other remaining handler cases.

- ID: `SESSION-STARTUP-READING.14.2.3.7`
  Status: `done`
  Activation commit: `795af446bf8286cbf0bbb94829d233f3138a5dc5`.
  Goal: Preserve exact parent rule labels through generated Perl blind-call storage.
  Dependencies: `.14.2.3.1` and `.14.2.3.5` select collision-free private names, and `.14.2.3.6` carries them through repeated AND action handlers.
  Acceptance: Exercise ordered AND, single choice, repeated AND and repeated-choice blind calls with digit, single underscore and combining-mark parent labels in native and standalone emitted Perl. Preserve implicit child collection, authored post-call returns and exact metadata. Preserve cursor, miss handling and authored variable names.
  Verification tier: `focused`
  Focused checks: `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/perl_blind_scalar_declarations.t t/blind_child_retv.t t/repeated_blind_falsey_group.t t/repeated_blind_parent_acceptance.t t/generated_source_contract.t`; `bash tools/run_mdbook_local.sh`; `bin/linkedspec` match and miss using the worked `_` entry.
  Canonical trigger: Next clean publication boundary. This repairs generated Perl handlers for existing rule labels.
  Claim verification: none: Exact expected result, cursor and label assertions through native and generated execution.
  Verification: On the predecessor, native `LinkedSpec::Get` reports `rule_handler_compile` at generated blind-scalar, collector and bridge uses of labels such as `9Top`, `_`, and a leading U+0308. The ASCII controls pass. Native and fresh emitted checks preserve the exact parent label, implicit scalar/as-array results, authored names and post-call `retv`. Repeated minimum failure returns null at the consumed cursor.
  Confirmatory check: `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/phase0_regression.t` passes on this slice.
  Commit: `SESSION-STARTUP-READING.14.2.3.7: preserve Perl blind-call parent labels`.

  Acceptance Checklist (.14.2.3.7):

  - [x] **REPRODUCE / ISSUE** — `LinkedSpec::Get` and standalone emission reject the supported parent labels before the repair.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Get's generated handler diagnostic points to lexical declarations, blind assignment and collection references formed from the label.
  - [x] **FIX** — Use the private storage name for the compiler-owned bridge and each blind-family emitter. Keep the authored code and exact entry metadata.
  - [x] **ADDRESSED (verified)** — Native and independently loaded handlers preserve match, miss, cursor and label identity.
  - [x] **NO REGRESSION** — ASCII controls and the existing blind-call and emitted-parser contracts pass.
  - [x] **LOCKSTEP** — Update the mdBook, Knowledge Map fact and roadmap. Child-key addressing has its own next leaf.

- ID: `SESSION-STARTUP-READING.14.2.3.8`
  Status: `done`
  Activation commit: `58f2d999b041f621684f119aae150b35fc76d7c0`.
  Goal: Address valid child labels exactly in generated Perl blind-call dispatch.
  Dependencies: `.14.2.3.7` preserves blind parent storage and `.14.2.3.3` preserves exact dependency-slot keys.
  Acceptance: Exercise blind edges, normalized bare edges and authored `call(...)` with digit-only, digit-leading and combining-mark-leading child labels in native and standalone generated Perl. Distinguish `009` from `9` and `010` from `8`, and preserve match, miss, cursor and logical source metadata.
  Verification tier: `focused`
  Focused checks: `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl -j2 t/and_per_regex_lifecycle.t t/blind_child_retv.t t/actionir_contract_factory_capture.t t/actionir_raw_dependency_provenance.t t/actionir_raw_dependency_metadata.t t/actionir_raw_dependency_compatibility.t t/generated_source_contract.t`; final `t/and_per_regex_lifecycle.t` run; `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/phase0_regression.t`; `bash tools/run_mdbook_local.sh`; `bin/linkedspec` against the worked `_` and `010` entry and child.
  Canonical trigger: Next clean publication boundary. This repairs generated Perl lookup for existing child rules.
  Claim verification: none: Exact expected output, child identity and cursor in focused regression fixtures.
  Verification: The predecessor reports `rule_handler_compile` for `009`, `9Child`, and a target beginning with U+0308. Native and standalone `010` silently selects the distinct `8` rule. The repaired compiler resolves each exact child label through blind, bare and authored calls, preserves assignment and indexed results, and retains the previously accepted miss and cursor. Direct, emitted-parser, raw-dependency and standard Perl regression suites pass.
  Commit: `SESSION-STARTUP-READING.14.2.3.8: preserve exact Perl child rule keys`.

  Acceptance Checklist (.14.2.3.8):

  - [x] **REPRODUCE / ISSUE** — `LinkedSpec::Get` rejects accepted targets with invalid Perl token spellings and dispatches `010` to rule `8`.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The call lowerers interpolate the unquoted rule name into the generated descriptor lookup.
  - [x] **FIX** — Emit exact keys through the common Perl renderer and invoke the coderef from either descriptor layout.
  - [x] **ADDRESSED (verified)** — Native and standalone fixtures distinguish `010` from `8` and `009` from `9`, preserve caller arguments and report the correct cursor.
  - [x] **NO REGRESSION** — ASCII controls and the existing call, diagnostic-source and generated-parser contracts pass.
  - [x] **LOCKSTEP** — Update the mdBook example, Knowledge Map fact and roadmap. The separate header-admission failure has its own next leaf.

- ID: `SESSION-STARTUP-READING.14.2.3.9`
  Status: `done`
  Activation commit: `e9151ecae08afa3e303ccbf24f07b83904822a36`.
  Goal: Accept pinned Unicode 17 rule names in Perl rule headers when the host word class omits them.
  Dependencies: ADR0051 defines label membership. `.14.2.3.1` and `.14.2.3.7` separate the logical label from compiler storage. `.14.2.3.8` supplies exact child lookup for admitted targets.
  Acceptance: Exercise leading and interior U+00B7 and a supplementary pinned member through Perl rule declaration and entry selection in native and standalone generated execution. Preserve exact identity, results, cursors and typed rejection for a nonmember such as U+1F600. Use legal private storage when Perl cannot declare the name.
  Baseline: The pinned Perl classifier admits `·Top` and `Mid·Dot`. The old `LinkedSpec::Get` rejects both at `validate_spec_content` with the first-rule diagnostic. Replacing just `Validation::_parse_rule_label_line` in an isolated control lets both execute, with native descriptor and standalone metadata labels `Top` and `Dot`. `BootstrapSpec::Core` then seeks from the suffix because the entry-label token and header parser both use host `\w+`. The `Top` control executes and the pinned-negative `Top😀` control rejects in both runs.
  Scoped control: An isolated bootstrap token that keeps ASCII token membership and considers additional non-ASCII candidates restores exact leading U+00B7 and supplementary U+1E6C0 labels. The interior U+00B7 reaches `rule_handler_compile`: the Perl lexical-name check accepts `Mid·Dot`, which the emitted declaration cannot compile. The header repair owns that final declaration boundary.
  Verification tier: `focused`
  Focused checks: Native descriptor, compiled parser and fresh standalone Perl with exact label, result and cursor. Exercise typed first and subsequent header rejections, the Unicode file CLI, the pinned label checker, Perl Phase 0 and rendered book.
  Canonical trigger: Next clean push.
  Claim verification: none: Exact admission, metadata, runtime values, cursors and diagnostic fields.
  Commit: `SESSION-STARTUP-READING.14.2.3.9: admit pinned Unicode labels in Perl headers`.

  Acceptance Checklist (.14.2.3.9):

  - [x] **REPRODUCE / ISSUE** — `LinkedSpec::Get` and `return_descriptor` reject leading or interior U+00B7 and leading U+1E6C0 at the old first-rule check. The ASCII control passes.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The validator and native bootstrap use host `\w` to recognize a rule header. The emitted lexical-name check separately permits an interior middle dot that a Perl variable cannot use.
  - [x] **FIX** — Share the header token across validation and bootstrap and check pinned membership before admission. Require host lexical compatibility for direct storage names and use existing private storage for the other labels.
  - [x] **ADDRESSED (verified)** — Native descriptors and fresh generated metadata retain the exact tested labels. Default and explicit entry paths return the expected value at the expected cursor. The file CLI selects `Mid·Dot` from UTF-8 source.
  - [x] **NO REGRESSION** — Perl Phase 0 passes. ASCII labels, existing numeric and combining-label suites, and first and subsequent U+1F600 rejections preserve their results and diagnostic stages.
  - [x] **LOCKSTEP** — The mdBook shows exact Unicode selection. The Knowledge Map and roadmap record the header and storage boundaries.

- ID: `SESSION-STARTUP-READING.14.2.3.10`
  Status: `done`
  Activation commit: `551f7108d2dec6bba1d132e7924838268186b4ad`.
  Goal: Lower symbolic Perl `call(...)` operands using the pinned rule-label contract.
  Dependencies: `.14.2.3.8` provides exact native and standalone lookup. `.14.2.3.9` admits the previously rejected rule headers.
  Issue: A normal parser containing `return(call(Mid·Dot))` fails at `rule_handler_compile` on U+00B7. The same occurs for a rule starting with U+1E6C0. `call_spec_handler_subst` leaves those calls in raw Perl and lowers the ASCII control.
  Acceptance: Preserve exact symbolic rule labels through plain, returned, assigned and indexed or pushed calls in native and fresh standalone execution. Exercise an ASCII control, written literals and rejection of an invalid operand. Keep the existing runtime selector and diagnostic contracts.
  Attribution: Replacing only the method-value guard repairs `return(call(...))`; standalone calls, bare return, assignments and indexed or pushed calls still fail. The compatibility scanners and lowering contracts independently limit the captured callee to host word characters. A second isolated control shows the computed-value source predicate separately declines `call(Mid·Dot)[0][1].uppercase()` while admitting the ASCII control.
  Verification tier: `focused`
  Focused checks: Native and emitted execution in `prove -q -Iperl t/and_per_regex_lifecycle.t t/computed_selection_helper_calls.t t/computed_selection_callable_compat.t` and `prove -q -Iperl t/phase0_regression.t` both yield `Result: PASS`. The file CLI example, rendered book, Perl syntax and historical successor controls also pass.
  Canonical trigger: Next clean push.
  Claim verification: none: Exact child selection, runtime values, cursors and diagnostic fields.
  Commit: `SESSION-STARTUP-READING.14.2.3.10: call pinned Unicode rule labels in Perl actions`.

  Acceptance Checklist (.14.2.3.10):

  - [x] **REPRODUCE / ISSUE** — `LinkedSpec::Get` and `call_spec_handler_subst` distinguish the ASCII control from the U+00B7 and U+1E6C0 operands.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Isolated method-value lowering leaves the compatibility scanner and lowering failures visible.
  - [x] **FIX** — Those paths reuse the complete candidate and pinned membership for the callee and the exact handler key.
  - [x] **ADDRESSED (verified)** — Native and standalone runtime calls preserve exact names, values and cursors. The normal file CLI returns the documented value.
  - [x] **NO REGRESSION** — Phase 0, ASCII calls, quoted call text and rejection of U+1F600 and host word character U+20DD pass. The historical verifier rejects appended, stale and preimage sources.
  - [x] **LOCKSTEP** — The mdBook shows the UTF-8 call example, and `.14.2.3.11` owns declarative edge targets.

- ID: `SESSION-STARTUP-READING.14.2.3.11`
  Status: `done`
  Activation commit: `2e3272e327e5762c19cf5ea55be94dc3a7fe1b2f`.
  Goal: Admit pinned Unicode names at Perl explicit action, explicit blind and bare edge targets.
  Dependencies: `.14.2.3.10` covers the compiler-owned blind `call(...)` bridge.
  Issue: After `.14.2.3.9`, `LinkedSpec::Get` still rejects `Mid·Dot` and a U+1E6C0-leading label in the three edge routes at `validate_dsl_syntax`. The corresponding ASCII routes return the expected child values with cursor 1.
  Acceptance: Preserve the complete pinned target through validation, bootstrap, descriptor edges and native and standalone execution. Cover selector, grouping and placement controls without broadening the neighboring identifier grammar.
  Intake: Dot BUG-004 reproduces the header and three edge failures at published `e9151ecae08afa3e303ccbf24f07b83904822a36`. A fresh macOS Perl replay from that Git revision matches its archived results. At activation the local compiler accepted the `a·b` header and rejected the three edge fixtures. The entry-text defect from the same audit belongs to `.14.4`.
  Attribution: The paragraph and edge validators used the host word class, and the bootstrap repeated that class for edge targets. After source admission, public execution of an empty explicit or bare action failed at `rule_handler_compile`. The generated child call in `_rewrite_acode_entries` embedded the raw `Mid·Dot` key. The common key renderer accepts the entry-only call flag and selects the exact native or standalone handler.
  Verification tier: `focused`
  Focused checks: `bash tools/project_data_run.sh env PERL5LIB= prove -v -Iperl t/and_per_regex_lifecycle.t t/rule_local_cursor_perl_contract.t`; exact Dot BUG-004 native replay and four previously blocked source admissions; native and fresh empty-edge probes; neutral Unicode contract; UTF-8 CLI examples and mdBook rendering.
  Canonical trigger: Next clean push.
  Claim verification: none: Exact label identity, selectors, values, cursors and rejection stage.
  Verification: Both selected suites passed all 318 top-level tests. The original BUG-004 native replay passed all eight cases. The three broad target-list fixtures compiled with exact ordered targets and the `fn·name` fixture compiled and ran through the file CLI. The Unicode source authority and rendered CLI example passed.
  Commit: `SESSION-STARTUP-READING.14.2.3.11: admit pinned Unicode labels on Perl edges`.

  Acceptance Checklist (.14.2.3.11):

  - [x] **REPRODUCE / ISSUE** — `LinkedSpec::Get` rejects the minimized pre-repair explicit action, blind and bare inputs and accepts their ASCII controls.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The validator and bootstrap use the host word class for targets. With source admission fixed, the emitted empty action still embeds an unquoted child key.
  - [x] **FIX** — Reuse complete pinned candidates and membership, share parsing of grouped targets, and use the exact handler-key renderer for entry-only calls.
  - [x] **ADDRESSED (verified)** — Descriptors and fresh generated modules preserve grouped and indexed targets, label metadata, payloads and cursors. The normal UTF-8 file example returns its documented value.
  - [x] **NO REGRESSION** — ASCII controls, the entry-only null result, ownership and selector diagnostics, and rejection of U+20DD and U+1F600 pass.
  - [x] **LOCKSTEP** — The mdBook shows declarative edges and the Knowledge Map records the token, membership and renderer boundaries.

- ID: `SESSION-STARTUP-READING.14.3`
  Status: `done`
  Activation commit: `8c405575f14c393d5ba4deb6275c5c75b3572a66`.
  Goal: Isolate the rule result scalar in the single-regex AND and repeated-action Perl handlers.
  Scope: Exercise ordinary returned values independently of literal rewriting. Keep `.14.1` and `.14.2` as the owners of the full literal and result-scope contracts.
  Acceptance: Seed the package scalar in native and independently loaded handlers. Preserve the seed, collected value and cursor across calls. Reuse an authored declaration when present and retain existing lifecycle, generated and repeated-action results.
  Verification tier: `focused`
  Focused checks: `perl -c -Iperl perl/LinkedSpec/HandlerVariantEmitter.pm`; `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/repeated_action_result_perl_contract.t t/generated_source_contract.t t/recognition_handler_effects.t`; `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. This repairs the existing Perl result scope with the same handler format and public syntax.
  Claim verification: none: Exact package-state, returned-value and cursor assertions across native and emitted handlers.
  Commit: `SESSION-STARTUP-READING.14.3: isolate Perl action result storage`.

  Acceptance Checklist (.14.3):

  - [x] **REPRODUCE / ISSUE** — `LinkedSpec::Get` and independently loaded generated Perl overwrite a seeded package scalar after a plain AND I-block or repeated edge return.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The single-action AND and REP action templates assign the captured action value to the rule scalar without declaring it when the preamble supplies no declaration.
  - [x] **FIX** — Emit the rule scalar declaration through the existing helper before either handler collects an action result. The helper reuses a leading preamble declaration.
  - [x] **ADDRESSED (verified)** — The package-seed cases pass across successive calls, and native and freshly loaded Perl preserve the collected values and consumed input.
  - [x] **NO REGRESSION** — Lifecycle, repetition, recognition effects and generated-source suites pass.
  - [x] **LOCKSTEP** — The mdBook describes invocation-local result storage and the fact card retains the original reproduction and remaining literal-rewrite scope.

- ID: `SESSION-STARTUP-READING.14.4`
  Status: `done`
  Activation commit: `8b94921597ae36c90f073f83b3aba73f0e7a7c82`.
  Goal: Preserve the first selected entry match in Perl root explicit-choice actions.
  Issue: Dot BUG-005 reproduces in public `LinkedSpec::Get` and freshly emitted Perl at published `e9151ecae08afa3e303ccbf24f07b83904822a36` and `2e3272e327e5762c19cf5ea55be94dc3a7fe1b2f`. A root pipe with `/[a-z]+/ -> Top[0] { return([entry_text(),match_text(),cursor_pos()]) }` returns `[null,"abc",3]` on `abc`. The documented result is `["abc","abc",3]`.
  Evidence: The native and freshly emitted probes match Dot's focused inputs. Self and external targets lose the first entry text in single and repeated choice. The emitted preamble loads `$IMATCH` from incoming info, while the successful local selection fills `$LMATCH`. Literal function and no-match controls return their expected values.
  Acceptance: Initialize the root invocation's entry registers on its first successful selection. Preserve later local matches, incoming child entries, participating empty captures and the no-match outcome. Exercise selected slot, captures and text/span coordinates with self and external targets, Unicode offsets, repeated hits, literal and entry-derived function arguments, and native and independently loaded emitted execution.
  Attribution: Public native probes isolate the behavior in the default, OR_ACODE and REP_ACODE action handlers. The recognition invocation identity already records the parent. Shared local-match extraction initializes the root's entry text, groups, index and validated end offset on its first selection. The same source emitter serves native and standalone execution.
  Verification tier: `focused`
  Focused checks: Native Dot BUG-005 replay and independently loaded emitted cases. Run `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/repeated_action_result_perl_contract.t t/recognition_transaction_perl_contract.t t/typed_source_location_perl_contract.t t/capture_boundary_number_results.t`, the repeated-action and duplicate-slot neutral checkers, and the UTF-8 CLI example and mdBook render.
  Canonical trigger: Next clean push.
  Claim verification: none: Exact entry text, captures, offsets, descendants' entry behavior, local values and cursors.
  Verification: The selected lifecycle, repeated-action, recognition-transaction, typed-location and capture-boundary suites pass. The original BUG-005 native and fresh emitted cases pass, and the UTF-8 file CLI returns the documented entry and local coordinates. The neutral repeated-action and duplicate-slot checkers and mdBook render pass.
  Commit: `SESSION-STARTUP-READING.14.4: preserve the first Perl root choice match`.

  Acceptance Checklist (.14.4):

  - [x] **REPRODUCE / ISSUE** — `LinkedSpec::Get` and freshly loaded emitted Perl reproduce the lost entry text with the original fixture and distinguish it from the correct local text and cursor.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The emitted entry registers read incoming info before the root has selected a regex. Successful default, pipe and repeated-action paths then populate only the local registers.
  - [x] **FIX** — Use the recognition guard's parent identity and initialize the root entry registers after the first actual selection.
  - [x] **ADDRESSED (verified)** — The Dot fixtures and file CLI return the expected entry values, function payloads and coordinates. Fresh emitted Perl agrees with native execution.
  - [x] **NO REGRESSION** — Later local captures, participating empty and falsey entry text, the named-slot miss, the incoming default child match and the blind child's absent entry pass.
  - [x] **LOCKSTEP** — The mdBook shows the UTF-8 repeated-choice example. The fact card records the shared initializer and the separately owned pipe child handoff.

- ID: `SESSION-STARTUP-READING.14.5`
  Status: `done`
  Activation commit: `767fa2c6404d53f865a34e628347eb987666a5ff`.
  Goal: Preserve exact digit-leading static rule-call operands on Rust, Dart, Julia and Lua.
  Priority: Follow the Perl root entry-match repair in `.14.4`.
  Issue: Dot BUG-006 independently reproduces on published `2e3272e327e5762c19cf5ea55be94dc3a7fe1b2f`. The static `call(010)` returns `"ten"` in Rust, Dart and Julia when `010` and `10` are both declared. PUC Lua and LuaJIT report the numeric operand error. Perl selects `010`, and both direct selectors work on all six observed routes. A fresh macOS replay matches the entire focused result set, using rebuilt Rust and matching PUC and LuaJIT adapters.
  Attribution: Rust, Dart and Julia preserve the name of a variable-shaped static operand and otherwise dispatch using its evaluated text. The numeric action expression has already lost its spelling. Lua requires a variable or String operand. Rule dispatch needs the authored label from the call site.
  Acceptance: Preserve `010` and `10` through static call parse, storage, validation and execution. Cover `8`, leading-digit labels, a missing static target, and direct selectors. Verify ordinary numeric expressions and the documented quoted-call controls. Own native, reconstructed, generated-plan and fresh emitted checks for the changed carriers. Qualify specialized observation and selector compositions from the ordinary static-call contract before admitting them.
  Verification tier: `focused`
  Focused checks: Run `bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline -p linkedspec-runtime --test rule_call_result_selection`, Dart `test/rule_call_result_selection_test.dart`, Julia `julia/test/rule_call_result_selection_test.jl`, and `lua/test/rule_call_result_selection_test.lua` with the matching PUC Lua and LuaJIT adapters. Run the exact Dot inputs through the normal file CLIs, exercise freshly emitted modules and the ordinary bracketed result, and render the book.
  Canonical trigger: Next clean push. This restores the existing exact-label lookup through the existing symbolic expression format.
  Claim verification: none: Exact target identity, typed lookup diagnostic, numeric result and recovered generated payload.
  Verification: The focused Rust, Dart, Julia, PUC Lua and LuaJIT consumers pass their native, reconstructed and generated-plan checks. Fresh Rust and Dart child processes and fresh Julia and Lua modules execute the emitted parser. The original Dot fixtures and the ordinary bracketed read pass through each changed file CLI. The rendered example matches the focused inputs.
  Commit: `SESSION-STARTUP-READING.14.5: preserve digit-leading static rule calls`.

  Acceptance Checklist (.14.5):

  - [x] **REPRODUCE / ISSUE** — The exact Dot file CLI probes and direct selectors distinguish wrong numeric dispatch, rejected operands and valid declarations. The missing `007` fixture exposes the silent lookup of `7` before the repair.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Argument parsing turns `010` into a Number before ordinary call lookup. The numeric value erases the authored label in Rust, Dart and Julia, and Lua's resolver rejects that expression kind.
  - [x] **FIX** — Select the existing symbolic expression form for a complete pinned rule label starting with an ASCII digit in the first bare operand of `call`.
  - [x] **ADDRESSED (verified)** — The original native calls and exact direct selections pass on each changed runtime. Restored and freshly emitted parsers preserve the written label.
  - [x] **NO REGRESSION** — The absent target keeps its diagnostic, quoted operands keep their results, `add(010,2)` remains numeric on the changed hosts, and the ordinary bracketed read and pure-function boundary pass.
  - [x] **LOCKSTEP** — The mdBook shows the distinct `010` and `10` rules. The fact card records the ordinary call and its exact symbolic representation.

- ID: `SESSION-STARTUP-READING.14.6`
  Status: `done`
  Activation commit: `9cd4230f8ef859ec8ace1997d3b4293d789846fe`.
  Goal: Forward the selected match from a Perl single-choice action to its child call.
  Priority: After `.14.5`.
  Issue: With input `Abc`, the default caller `/A/ -> Top[0] { return(call(Child)) }` supplies `A` to the repeated child's entry readers. The same action in a pipe caller supplies null while the child correctly matches `b` and `c`. Both forms were exercised through public `LinkedSpec::Get`.
  Evidence: `LinkedSpec::emit_generated_source` places the pipe match in a lexical `$minfo` inside the matcher `do` block. The subsequent emitted child call uses `$minfo` outside that scope. An ordinary finalizer reproduces the same loss, and the default action supplies all entry captures on the same Unicode input. `.14.4` owns the root's independent entry registers.
  Acceptance: Preserve the selected match through the single-choice action and its child invocation. Verify native and fresh standalone execution with incoming capture groups, scope and cursor, the default caller control, and a miss with no selected match.
  Verification tier: `focused`
  Focused checks: Reproduce with `LinkedSpec::Get` and `LinkedSpec::emit_generated_source`. Run `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/rule_call_result_selection.t t/recognition_handler_effects.t`, then run the ordinary UTF-8 CLI example and render the book.
  Canonical trigger: Next clean push. This restores the existing selected-match handoff in ordinary Perl pipe actions.
  Claim verification: none: Exact Perl child entry and local values, fixture positions and native/emitted agreement.
  Verification: The selected lifecycle, typed rule-call result and recognition handler suites pass. Independent native and separately loaded Perl probes reproduce the old null and verify the corrected entry capture, local values and cursors. The normal file CLI returns the documented payload and the mdBook renders the example.
  Commit: `SESSION-STARTUP-READING.14.6: pass the selected Perl pipe match to the child`.

  Acceptance Checklist (.14.6):

  - [x] **REPRODUCE / ISSUE** — Native `LinkedSpec::Get` and separately loaded emitted Perl reproduce the lost `A` capture in the child. The default action already passes it.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The emitted `do` block declares `$minfo` only for matching, while action dispatch calls the child outside that scope.
  - [x] **FIX** — Declare the reserved match record in handler scope in both single-choice templates and set it from the selected match.
  - [x] **ADDRESSED (verified)** — Both templates pass `A` and its capture endpoints through the child preamble. The same child matches `b` and `c` locally. Native and fresh emitted execution agree.
  - [x] **NO REGRESSION** — The selected cursor and default caller agree with the baseline. A miss returns null at cursor zero. Existing typed call-result and pure-function controls pass.
  - [x] **LOCKSTEP** — The rendered mdBook shows the pipe action and its child match. The fact card records the newly valid lifetime and `.14.7` owns the repeated parent case.

- ID: `SESSION-STARTUP-READING.14.7`
  Status: `done`
  Activation commit: `8f2044b5d4cb916a40a7de7fd8fc82e28843d55d`.
  Goal: Forward each selected match from a Perl repeated-choice action to its child call.
  Priority: After the single-choice repair in `.14.6`.
  Issue: With input `AxBy`, a repeated parent selecting `/[AB]/` and calling a child which selects `/[xy]/` returns child entry text null on both iterations. The child correctly returns `x` and `y` locally. `LinkedSpec::emit_generated_source` shows the per-attempt `$minfo` inside the matcher block and the call outside that block.
  Acceptance: Preserve the selected match from each repetition in native and freshly emitted Perl. Check distinct incoming captures and cursors across iterations and preserve the rule result, collection bindings and finalizer behavior, including a parent rule named `minfo`.
  Verification tier: `focused`
  Focused checks: Run `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/repeated_action_result_perl_contract.t t/recognition_handler_effects.t`, then run `bash tools/run_python_project_data.sh tools/check_repeated_action_result_contract.py`, the ordinary file CLI example and the rendered mdBook.
  Canonical trigger: Next clean push. This restores the existing selected-match handoff in ordinary Perl repeated-choice actions.
  Claim verification: none: Exact match fields and return payloads from authored regression inputs.
  Verification: The selected Perl lifecycle, repeated-action results and recognition handler suites pass, as does the neutral repeated-action result contract. The ordinary file CLI and rendered book agree on the documented example. The exact predecessor and the separately loaded result-shadowing control both lose the later child's incoming groups.
  Commit: `SESSION-STARTUP-READING.14.7: pass each Perl repeated-choice match to its child`.

  Acceptance Checklist (.14.7):

  - [x] **REPRODUCE / ISSUE** — The existing native and fresh standalone handlers lose the selected text and groups in child calls on `AxBy`.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `_emit_rep_acode_handler` declares `$minfo` inside its matcher block. The following action and lifecycle callbacks lower calls outside that lexical scope.
  - [x] **FIX** — Move the matcher record to the iteration's scope and capture returns into the rule result using a private reference for the label `minfo`.
  - [x] **ADDRESSED (verified)** — Native and independently loaded handlers pass each iteration's match. A generated control that assigns the result to the match lexical loses both incoming groups for the `LE` child.
  - [x] **NO REGRESSION** — Native and emitted checks agree on child-local values, final cursors, repeated return collection and parent finalization. Direct-dependent recognition and repeated-action contracts pass.
  - [x] **LOCKSTEP** — The rendered mdBook and normal file CLI agree on the repeated-choice example. The fact card records both the repaired lifetime and the later entry span owned by `.14.9`.

- ID: `SESSION-STARTUP-READING.14.8`
  Status: `done`
  Activation commit: `009d6f03eb4062673da08c166cfbf87f64325927`.
  Goal: Admit the verified static rule-call parser repairs to the historical-source CI audit.
  Priority: After the Perl repeated-choice handoff in `.14.7` and before the next canonical publication check.
  Issue: At activation, `bash tools/run_python_project_data.sh docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.2.1-proof.py` exited 1. The first rejection was `unreviewed artifact CI source: lua/src/linkedspec/action_parser.lua` in `owned_lua_classifier_migration_stage`. The audit expected the source before `SESSION-STARTUP-READING.14.5`.
  Evidence: The baseline Lua classifier, Julia parser, Dart action and Rust product-image readers independently rejected their parser sources. Each source on the digit-label fix's Git parent matches the exact previously accepted image.
  Acceptance: Identify each affected source admission, bind the reviewed successor and its exact predecessor, preserve historical restoration and rejection controls, and run the canonical audit against the actual candidate.
  Verification tier: `focused`
  Focused checks: Exercise each historical-source reader with the exact current parser, its immediate predecessor and modified current bytes. Run `bash tools/run_python_project_data.sh docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.2.1-proof.py`.
  Canonical trigger: Next clean push. This updates the existing historical audit's source identities for an already-tested parser repair.
  Claim verification: none: Exact source identities and replay behavior using existing historical inputs.
  Verification: All four stage-specific checks pass on the current sources and reject both substituted sources. The full historical checkpoint passes with its original log reads denied and reports no tracked writes. It retains the Dart and Lua corruption controls and the Rust immediate predecessor control.
  Commit: `SESSION-STARTUP-READING.14.8: replay the digit-label parser repairs`.

  Acceptance Checklist (.14.8):

  - [x] **REPRODUCE / ISSUE** — The canonical audit rejects the Lua parser. The actual stage readers also reject the Julia, Dart and Rust parsers changed by `.14.5`.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The Lua classifier migration, Julia lexical repair, Dart action parser and Rust product successor readers bind current bytes to the last admitted parser repairs. The `.14.5` commit changes the four current images above those stages.
  - [x] **FIX** — Accept the exact `.14.5` source images and check that its Git parent carries the earlier admitted bytes.
  - [x] **ADDRESSED (verified)** — The focused source readers accept all four actual current images and restore their earlier source images. Each reader rejects both the immediate predecessor substituted for the current source and a current source with appended bytes.
  - [x] **NO REGRESSION** — The historical checkpoint restores its isolated inputs, replays the prior audit without opening original logs and passes its existing recovery and corruption controls.
  - [x] **LOCKSTEP** — The task tree, roadmap and Knowledge Map connect this replay to the Dot BUG-006 repair in `.14.5`.

- ID: `SESSION-STARTUP-READING.14.9`
  Status: `done`
  Activation commit: `1d3855b3cf40a6c38c30416a90384e583d980279`.
  Goal: Preserve the incoming match span for a later Perl child call after the cursor advances.
  Priority: After `.14.8` reopens the canonical verification route.
  Issue: A repeated parent matches `A` at `[0,1)` in `Ax!`, its first child consumes `x`, and `LE` calls another child. The later child receives named capture `A` from the parent's match, but `entry_text()` returns `x` over `[1,2)`. The compiled handler preamble seeds `$IPOS` from the current cursor while the capture values come from the supplied match record.
  Acceptance: Preserve the carried match's text, groups and span across earlier input consumption while keeping the invocation cursor, recursion and explicit capture-slice behavior correct. Compare native and emitted handlers and verify a deliberately advanced input with distinct adjacent text.
  Historical replay: If entry-helper lowering changes, bind the exact current Perl contracts source while retaining the admitted symbolic-call and child-key history.
  Attribution: After carrying the selected offset, the emitted marks, numeric entry readers and rewind point at the parent's match. The emitted `entry_text()` in assignments and return arrays still uses the cursor-relative body from `MethodLowering.pm`. Route that typed value and the contract lowering through the same entry-span reader.
  Verification tier: `focused`
  Focused checks: Native and freshly loaded emitted Perl over an advanced Unicode cursor, including entry text, coordinates, named groups, marks, rewind, anonymous slices and a control with the carried endpoint removed. Run `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/capture_boundary_number_results.t t/capture_boundary_text_results.t t/typed_source_location_perl_contract.t t/recognition_handler_effects.t`, the typed source and gap contract checks, the historical Perl source controls, the ordinary file CLI example and book rendering.
  Canonical trigger: Next clean push. This repairs the source location of an already supported Perl entry match.
  Claim verification: none: Exact expected spans, values and cursor offsets from authored regression inputs.
  Verification: The focused lifecycle, numeric and text capture, typed-location and recognition suites pass. Native and standalone probes agree on both late child matches. The neutral source and gap checks, historical source controls, file CLI example and rendered book also pass.
  Commit: `SESSION-STARTUP-READING.14.9: preserve entry spans across later Perl calls`.

  Acceptance Checklist (.14.9):

  - [x] **REPRODUCE / ISSUE** — Native and independently loaded handlers read the advanced input through `entry_text()` when the later child still receives the earlier named group. Removing the carried endpoint from fresh emitted source reproduces this on both repetitions.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The Perl preamble establishes `$IPOS` from the invocation position. Entry projections and their typed and contract lowerings used that boundary instead of the selected match endpoint.
  - [x] **FIX** — Record the selected endpoint immediately after matching. Reuse it for entry text, numeric coordinates, entry marks and rewind while keeping `$IPOS` for anonymous capture-slice operations.
  - [x] **ADDRESSED (verified)** — Native and fresh emitted execution agree on the carried match, exact endpoints, marks, rewind, local captures, anonymous slices and final cursor. The exact current contracts source restores the historical predecessor and rejects modified or superseded inputs.
  - [x] **NO REGRESSION** — Lifecycle, anonymous capture, typed-source and recognition controls pass, including defined empty capture and existing cursor behavior.
  - [x] **LOCKSTEP** — The mdBook shows the later-child example and its verified output from the normal file CLI. The knowledge card records the marker and capture boundary ownership.

- ID: `SESSION-STARTUP-READING.14.10`
  Status: `done`
  Activation commit: `259b61521675c77187353511ecd76dd13bad3060`.
  Goal: Update the generated-source assertions for the selected Perl root entry match introduced by .14.4.
  Reproduce: `t/generated_source_contract.t` expects absent text and an empty span in `root-edge` and `root-leading-trivia`, even though both actions run after `/x/` matches. Native and standalone runs return `x` with spans `[0,1)` and `[5,6)` respectively. The actual initial no-match control passes.
  Acceptance: Derive the expected coordinates independently from the authored specs and input. Preserve the empty pre-selection entry, exact selected text, rewind and warning checks, and existing named, empty, zero and Unicode captures. Restore the complete generated-source suite.
  Verification tier: `focused`
  Focused checks: `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/generated_source_contract.t t/and_per_regex_lifecycle.t t/repeated_action_result_perl_contract.t t/typed_source_location_perl_contract.t`.
  Canonical trigger: Next clean publication boundary.
  Claim verification: none: Exact authored fixture assertions for selected and unselected entry values.
  Verification: The original assertions fail on the root edge with and without leading trivia in native and independently loaded Perl. `/x/` consumes one Unicode scalar. The leading prefix `\n# β\n` adds five scalars and two lines, so the selected match is on line 3, columns 1–2. The focused run passes with the corrected spans and the existing pre-selection, rewind and capture controls.
  Commit: `SESSION-STARTUP-READING.14.10: check selected root spans in generated Perl`.

  Acceptance Checklist (.14.10):

  - [x] **REPRODUCE / ISSUE** — `LinkedSpec::Get` and independently loaded emitted Perl both disagree with the old expectations for the selected root edge.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The generated-source fixture uses the pre-selection entry values for an action that runs after selection.
  - [x] **FIX** — Expect the text and one-scalar span selected by `/x/` at each authored input position.
  - [x] **ADDRESSED (verified)** — The complete generated-source suite passes on the corrected expectations.
  - [x] **NO REGRESSION** — Lifecycle, repeated-choice and typed source-location suites pass.
  - [x] **LOCKSTEP** — The Knowledge Map card records the fixture against the existing book contract and has a refreshed admission fingerprint.

- ID: `SESSION-STARTUP-READING.15`
  Status: `pending`
  Goal: Preserve the containing ActionIR coordinate space through every nested block parser call.
  Dependencies: `.3`, `.4`, `.5` required-reading completion; return/scope repairs `.14` precede this repair.
  Acceptance: Lock eager-brace, attached function-call, and attached control-body offsets with nonzero bases,
    nested levels, leading whitespace, duplicate statement text, Unicode scalars, and CRLF. Preserve correct
    callable-literal, receiver trailing-block, and map_leaves! callback paths. Assert successful AST child spans
    and exact typed syntax/runtime diagnostic spans against authored substrings; verify direct AST, public Get,
    supported generated carriers, and direct-dependent conformance. Preserve rejection, statement semantics,
    diagnostic object payloads, and source-coordinate contracts. Update book/Knowledge and commit before
    mutation setup; split safe children before implementation if public/carrier work exceeds one slice.
  Verification: `pending` — `.3.2.16` proves three omitted base_start handoffs and passing adjacent controls.
  Commit: `pending`
  October4 prerequisite: SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.7.1 owns the three missing AST base_start handoffs exposed as a blocker during raw-readiness canonical Phase0. Its frozen pre-span/current20-test RED14/GREEN20 covers successful child spans and typed diagnostics, nonzero bases, nested/repeated/Unicode/CRLF and adjacent callable/receiver/map controls; four marker native/fresh populations retain semantic behavior and original fallback. This is an owned prerequisite in that current leaf, not a dirty-tree pivot or completion of this broader original carrier/public-diagnostic closeout. Resume this leaf from its original acceptance after the .7.1 prerequisite is committed.

- ID: `SESSION-STARTUP-READING.16`
  Status: `pending`
  Goal: Make emptiness depend on the evaluated DSL value and keep literals out of host symbol lookup.
  Dependencies: `.3`, `.4`, `.5` required-reading completion; nested-span repair `.15` precedes this activity.
  Children: `.16.1`, `.16.2`
- ID: `SESSION-STARTUP-READING.16.1`
  Status: `pending`
  Goal: Apply one typed emptiness rule to literals, bindings, nested reads, and computed values.
  Acceptance: Lock the public literal `"0"` versus bound `"0"` discrepancy, empty-string controls, and
    is_nonempty inversion. Evaluate each expression once and preserve documented undefined/empty scalar,
    array, and hash semantics across conditions, assignments, return values, fluent and attached forms.
    Cover booleans/numeric zero, computed zero text, nested containers, and side effects; compare direct and
    generated/loaded routes plus the direct-dependent backend contract. Update mdBook/Knowledge and commit.
  Verification: `pending` — `.3.2.21` public Get returns empty for literal `"0"`, nonempty for its bound twin.
  Commit: `pending`
  Bounded overlap: Bounded ordinary value helpers are repaired/targeted-checked under TYPE-REFERENCE-BOOK.1.2.23.3.9.1.1 (t/emptiness_value_expression_contract.t); native/fresh typed literals/bindings/blocks/nested/functions and SA snapshots pass. FlowExpr conditional/attached/context acceptance and full closeout remain here.

  Receiver overlap: TYPE-REFERENCE-BOOK.1.2.23.3.9.1.2 adds ordinary receiver/result flow and shared typed/legacy actual-value predicate emission, including dynamic copied Array/Hash kinds. Native/fresh focused tests pass; FlowExpr conditional/attached and full context acceptance remain pending here.

- ID: `SESSION-STARTUP-READING.16.2`
  Status: `pending`
  Goal: Prevent numeric and keyword literal tokens from becoming generated host scalar references.
  Dependencies: `.16.1`
  Acceptance: Tighten scalar-symbol recognition or classify typed literal values before lookup, with an audit
    of direct consumers. Lock is_empty numeric/boolean/undef forms, program-name and regex-capture independence,
    valid identifiers, Unicode/name exclusions, and compound-expression boundaries. Preserve binding identity,
    generated diagnostics, and supported emitted/loaded behavior; run direct-dependent proof and update book.
  Verification: `pending` — `.3.2.21` lowering emits `$0` for literal 0 through the permissive scalar extractor.
  Commit: `pending`
  Bounded overlap: TYPE-REFERENCE-BOOK.1.2.23.3.9.1.1 typed ordinary value operands avoid host literal-slot lookup and pass two program-name states on native/fresh routes. Global scalar-symbol recognition, conditional surfaces and remaining direct-consumer audit are unchanged/pending; no full closeout.

- ID: `SESSION-STARTUP-READING.17`
  Status: `pending`
  Goal: Make wrong-kind collection helpers independent of same-named Perl host slots.
  Dependencies: Required reading `.3`/`.4` and policy `.5`; emptiness/literal repair `.16`.
  Children: `.17.1`, `.17.2`
- ID: `SESSION-STARTUP-READING.17.1`
  Status: `pending`
  Goal: Guard array helpers by the evaluated DSL value kind before host-slot fallback.
  Conformance .1.80 extension: Public generated source for the missing.sorted().is_empty() fixture reads undeclared @missing without a scalar binding. Fresh independently loaded public source returns 1 with an empty generated-package host array and 0 with one unrelated host element; an explicit set(missing, []) control returns 1 in both states. This existing isolation repair now includes absent bare receivers as well as wrong-kind operands, preserves legitimate implicit rule accumulators and once-only operand evaluation, and must verify live plus independently loaded source. Evidence/replay: docs/knowledge/perl-wrong-kind-collection-host-slot-drift.md. The .2.14 description audit must not misreport an absent scalar declaration as present.
  Acceptance: Lock count/first/last on wrong-kind values against isolated empty/nonempty same-named host arrays.
    Audit direct array-helper consumers, evaluate operands once, preserve valid binding/array behavior and
    supported generated/loaded routes, and update the book and Knowledge with focused direct-dependent proof.
  Verification: `pending` — intake `.31` records six parser/host-seed controls; no repair has landed.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.17.2`
  Status: `pending`
  Goal: Apply the same evaluated-value boundary to hash counts, key views, and membership.
  Conformance .1.81 extension: Public count_keys(missing) with an absent bare binding returns 0/1 under empty/populated isolated host hashes in independently loaded generated source; set(missing, {}) stays 0/0. Include absent bare hash operands and loaded-source isolation alongside the existing wrong-kind cases. Four fresh controls pass; ordinary live empty-state checks do not establish seeded live behavior. Exact reproduction: docs/knowledge/perl-wrong-kind-collection-host-slot-drift.md.
  Acceptance: Lock count_keys/sorted_keys/has_key against unrelated host hashes; cover wrong kinds, present null,
    missing keys, evaluated key order, detached views and snapshots, side effects, and supported carriers.
    Reconcile the governed wrong-kind contract before changing results; preserve valid aggregate bindings.
  Verification: `pending`
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.18`
  Status: `pending`
  Goal: Preserve quoted source data through primitive rewriting and canonical-event scanning.
  Dependencies: `.3`/`.4`/`.5`.
  Children: `.18.1`, `.18.2`
- ID: `SESSION-STARTUP-READING.18.1`
  Status: `pending`
  Goal: Prevent primitive set rewriting from modifying text inside a quoted value.
  Acceptance: Turn the recorded quoted set(counter, 2) corruption into a regression; cover both quote forms,
    escaped delimiters, comments, regex literals, nested calls, and genuine executable set operations.
    Use actual lexical/source spans rather than blind substring substitution; preserve downstream source identity.
  Verification: `pending` — PrimitivePipelineRules' unmasked matcher and raw replacement are localized in `.31`.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.18.2`
  Status: `pending`
  Goal: Emit canonical assignment events only for executable assignment syntax.
  Acceptance: Reject the false ASSIGN event contributed by quoted helper-looking text while retaining real,
    nested, and repeated assignment events, stable order, exact spans, and once-only event production.
    Cover descriptor, generated, and direct-dependent scanner consumers; synchronize public teaching as needed.
  Verification: `pending` — CanonicalEvents independently scans the unmasked quoted spelling.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.19`
  Status: `done`
  Goal: Guard deferred receiver writes.
  Dependencies: `.3`/`.4`/`.5`.
  Children: `.19.1`, `.19.2`
  Acceptance: Exact scope in `1fdc5cc21`, .19.
  Verification: Canonical closeout under .58.3.
- ID: `SESSION-STARTUP-READING.19.1`
  Status: `done`
  Goal: Guard captured scalar writes before the RHS.
  Verification tier: `focused`
  Focused checks: Guard and callable contracts.
  Canonical trigger: .58.3 or push.
  Claim verification: none: Exact assertions.
  Verification: See perl-dynamic-codeblock-receiver-guard-gap.md.
  Commit: `SESSION-STARTUP-READING.19.1: guard deferred Perl assignments`.
- ID: `SESSION-STARTUP-READING.19.2`
  Status: `done`
  Goal: Guard deferred `push` before operands and child dispatch.
  Verification tier: `focused`
  Focused checks: Push guard and callable contracts.
  Canonical trigger: .58.3 or push.
  Claim verification: none: Exact assertions.
  Verification: See .19.1 card.
  Commit: `SESSION-STARTUP-READING.19.2: guard deferred Perl push before effects`.
- ID: `SESSION-STARTUP-READING.20`
  Status: `pending`
  Goal: Remove Unicode-digit truncation and warning-producing scalar numeric coercion.
  Dependencies: `.3`/`.4`/`.5`.
  Children: `.20.1`, `.20.2`
- ID: `SESSION-STARTUP-READING.20.1`
  Status: `pending`
  Goal: Resolve the numeric-string digit language against the normative grammar and independent model.
  Acceptance: Compare Arabic-Indic and mixed-digit strings with ASCII controls across the neutral oracle and
    native routes. Distinguish accepted-digit conversion from unsupported-digit rejection; do not assume ASCII
    rejection or silently bless host truncation. If the governed intent remains ambiguous, ask the director
    before changing it. Own the exact bounded implementation and fixture movement before editing consumers.
  Verification: `pending` — Perl and the neutral Python oracle currently disagree on two recorded strings.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.20.2`
  Status: `pending`
  Goal: Implement the resolved numeric boundary consistently and without host conversion warnings.
  Dependencies: `.20.1`.
  Acceptance: Apply the resolved rule to all affected numeric consumers and carriers; preserve the governed
    55-case / 18-helper contract, finite-value rules, ASCII controls, and independent expected results.
    Include non-ASCII/mixed-digit negative or positive locks, generated execution, and accurate book examples.
  Verification: `pending`
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.21`
  Status: `pending`
  Goal: Make recognition-token escape validation lexical and independent of compilation order.
  Dependencies: `.3`/`.4`/`.5`.
  Children: `.21.1`, `.21.2`
- ID: `SESSION-STARTUP-READING.21.1`
  Status: `pending`
  Goal: Remove first-token-name caching from recognition-token validation.
  Acceptance: Lock fresh and warmed compiler orders for multiple token names, repeated compilation, Unicode
    identifiers, rejected bare escapes, and valid nonescaping use. Preserve exact diagnostics and authority
    boundaries; a missing compile rejection is not evidence that active authority escaped at runtime.
  Verification: `pending` — the variable-interpolated /o matcher caches the first token name.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.21.2`
  Status: `pending`
  Goal: Exclude literal/comment occurrences from recognition-token escape detection.
  Acceptance: Preserve quoted token-name text while rejecting actual bare escapes; cover nested value syntax,
    comments, regexes, escaped delimiters, source spans, and supported serialized/generated consumers.
    Run the recognition contract and direct-dependent lifecycle/error controls; update book and Knowledge.
  Verification: `pending` — quoted token-name text is currently misclassified by the raw search.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.22`
  Status: `active`
  Goal: Project rule helpers, bindings, and calls independently of an unrelated user-function definition.
  Dependencies: `.3`/`.4`/`.5`.
  Children: `.22.1`, `.22.2`, `.22.3`
- ID: `SESSION-STARTUP-READING.22.1`
  Status: `done`
  Activation commit: `5912eec434a95c4dbf3bad49508cdc2e0af70e62`.
  Verification tier: `focused`
  Focused checks: Six public A/B pairs, paired Perl and Rust fixture scope, neutral model and book.
  Canonical trigger: .22.3 supported-route and public closure.
  Claim verification: none: Exact finite query comparisons.
  Goal: Bound the empty-function gate across six native routes.
  Verification: `226f9dacb:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .22.1.
  Commit: `SESSION-STARTUP-READING.22.1: bound rule-only call projection impact`.
- ID: `SESSION-STARTUP-READING.22.2`
  Status: `done`
  Activation commit: `d6353204a5c4c4cbbf1b2544691a646ae02882e8`.
  Goal: Project rule calls and preserve E and common shapes.
  Verification tier: `focused`
  Focused checks: Native rule-only and unused-function queries, exact graph/runtime model and direct shape and privacy controls.
  Canonical trigger: .22.3.
  Claim verification: none: Exact finite semantic contract.
  Verification: `16282340f:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .22.2.
  Commit: `SESSION-STARTUP-READING.22.2: project rule calls without user functions`.
- ID: `SESSION-STARTUP-READING.22.3`
  Status: `active`
  Goal: Close carriers, MCP and public teaching after .22.3.1.
  Children: .22.3.1 native plan, .22.3.2 book and MCP example.
  Acceptance: Recompose exact native, serialized/reconstructed, generated/emitted, and MCP behavior where
    supported. Preserve unchanged transport/security contracts and reject stale missing-record expectations.
    Update governed book examples and ownership facts; complete the required canonical closeout.
  Verification: `pending`
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.22.3.1`
  Status: `done`
  Activation commit: `c1bf93d23ffa4e381d5cc9abd63ec5e29c4fcf77`.
  Goal: Publish the selected v2 plan for rule-only sources after .22.3.1.1.
  Verification tier: `focused`
  Focused checks: Native plans, graph/runtime/privacy and exact book.
  Canonical trigger: .22.3.
  Claim verification: none: Exact finite behavior.
  Verification: `da933e85d:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .22.3.1.
  Commit: `SESSION-STARTUP-READING.22.3.1: expose selected plans for rule-only specs`.
- ID: `SESSION-STARTUP-READING.22.3.1.1`
  Status: `done`
  Activation commit: `16282340f426b6e88852d0b93148b8bf2da00f21`.
  Goal: Execute edge-less Perl repeated choices and publish their actual handler family.
  Verification tier: `focused`
  Focused checks: Perl finalization, recognition, semantic graph and exact book.
  Canonical trigger: .22.3 and .27.3.
  Claim verification: none: Exact finite behavior.
  Verification: 17 RED. Focused 154 and book 14 pass. Dart cursors agree.
  Commit: `SESSION-STARTUP-READING.22.3.1.1: execute Perl repeated choices with only regexes`.
  Checklist: `c1bf93d:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .22.3.1.1.
- ID: `SESSION-STARTUP-READING.22.3.2`
  Status: `done`
  Activation commit: `da933e85d6c21ffc1738dddbc222816d2a1bc454`.
  Goal: Correct the plan relation's spec owner in the Dart book.
  Verification tier: `focused`
  Focused checks: Native rule-only plan, Perl MCP and rendered book.
  Canonical trigger: .22.3.
  Claim verification: none: Exact query identity.
  Verification: `72398d697` introduced the false rule owner. Book RED1, native/MCP 29, Dart 1 and render PASS.
  Commit: `SESSION-STARTUP-READING.22.3.2: clarify generated plan provenance in the book`.
- ID: `SESSION-STARTUP-READING.23`
  Status: `done`
  Activation commit: `66869572923b06f64f03e5fd0825e3cbe7a8c9e9`.
  Goal: Preserve Perl compiler diagnostics and classify missing dependencies only with evidence.
  Dependencies: `.3`/`.4`/`.5`.
  Verification tier: `focused`
  Focused checks: Perl Get, semantic projection and query, failed emission and decoded MCP.
  Canonical trigger: .22.3 composed semantic routes and the next push boundary.
  Claim verification: none: Exact failure envelopes.
  Intake: `668695729:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .23, preserves all prior controls.
  Verification: `41ff0c3fc:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .23.
  Commit: `SESSION-STARTUP-READING.23: preserve Perl compilation failure evidence`.
- ID: `SESSION-STARTUP-READING.24`
  Status: `done`
  Activation commit: `41ff0c3fcccb0dc0a7613e068dcc88a5ad716c29`.
  Goal: Preserve the caller's Perl exception state while evaluating lazy trace detail callbacks.
  Dependencies: `.3`/`.4`/`.5`.
  Verification tier: `focused`
  Focused checks: Direct Trace, emitted branch execution, CLI trace and rendered book.
  Canonical trigger: .22.3 and the next push boundary.
  Claim verification: none: Exact callback and exception checks.
  Verification: `68c0ebfd4:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .24.
  Commit: `SESSION-STARTUP-READING.24: preserve Perl trace callback exception state`.
- ID: `SESSION-STARTUP-READING.25`
  Status: `active`
  Goal: Correct gdcheck tolerance, duplicate-row, and DEFAULT cardinality behavior.
  Dependencies: `.3`/`.4`/`.5`.
  Children: `.25.1`, `.25.2`, `.25.3`
  Verification: All three implementation leaves pass focused checks. Canonical proof remains at the next push boundary.
- ID: `SESSION-STARTUP-READING.25.1`
  Status: `done`
  Activation commit: `68c0ebfd475d16d4353ccec0b407c3ab5eb5ad8f`.
  Goal: Compare signed values using the intended nonnegative tolerance magnitude.
  Verification tier: `focused`
  Focused checks: gd_check and numeric column configuration through the utility, plus rendered book.
  Canonical trigger: .25 closeout or next push boundary.
  Claim verification: none: Exact comparison masks.
  Verification: `dc36added:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .25.1.
  Commit: `SESSION-STARTUP-READING.25.1: use reference magnitude for gdcheck tolerance`.
- ID: `SESSION-STARTUP-READING.25.2`
  Status: `done`
  Activation commit: `dc36added18c1416b2177fc57b8cd8e3ca5c27d9`.
  Goal: Process every duplicate-key row when data is added or removed.
  Verification tier: `focused`
  Focused checks: Keyed masks, order, duplicate counts, numeric controls and rendered book.
  Canonical trigger: .25 closeout or next push boundary.
  Claim verification: none: Exact keyed comparisons.
  Verification: `c288b72a1:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .25.2.
  Commit: `SESSION-STARTUP-READING.25.2: preserve unmatched gdcheck rows`.
- ID: `SESSION-STARTUP-READING.25.3`
  Status: `done`
  Activation commit: `c288b72a1796581b39e1345daa4dc2bc95736b94`.
  Goal: Require exactly one DEFAULT pattern by actual array cardinality.
  Verification tier: `focused`
  Focused checks: Native uniquify exit status and diagnostics, gdcheck controls and rendered book.
  Canonical trigger: .25 closeout or next push boundary.
  Claim verification: none: Exact pattern cardinality.
  Verification: `2dfbd59a3:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .25.3.
  Commit: `SESSION-STARTUP-READING.25.3: require one gdcheck DEFAULT pattern`.
- ID: `SESSION-STARTUP-READING.26`
  Status: `active`
  Goal: Preserve literal ptchange filenames, checked I/O and portable local defaults.
  Dependencies: `.3`/`.4` and storage-policy review `.5`.
  Children: .26.1–.26.3/.26.6 implementation, .26.4 regression wiring, .26.5 canonical proof.
  Intake: `2dfbd59a3:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .26.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.26.1`
  Status: `done`
  Activation commit: `2dfbd59a323fcfdc0f759d5a4c98b1b7af108389`.
  Goal: Open ptchange input literally and diagnose input failures.
  Verification tier: `focused`
  Focused checks: Native file reads, emitted constraint and clock text, input errors and book.
  Canonical trigger: .26 portability closeout.
  Claim verification: none: Exact input/output.
  Verification: `ed50c2014:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .26.1.
  Commit: `SESSION-STARTUP-READING.26.1: read ptchange input paths literally`.
- ID: `SESSION-STARTUP-READING.26.2`
  Status: `done`
  Activation commit: `ed50c2014669a0571fb878c5fcc91c99b3971e23`.
  Goal: Check literal outputs, validation and aliases.
  Verification tier: `focused`
  Focused checks: Native file and preservation checks, syntax and rendered book.
  Canonical trigger: .26 portability closeout.
  Claim verification: none: Exact file checks.
  Verification: `4e03dea37:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .26.2.
  Commit: `SESSION-STARTUP-READING.26.2: validate and protect ptchange outputs`.
- ID: `SESSION-STARTUP-READING.26.3`
  Status: `done`
  Activation commit: `4e03dea37c879f980eb6d887e0e34471e54658de`.
  Goal: Run ptchange directly and localize the default output.
  Verification tier: `focused`
  Focused checks: Executable, alternate working directory, syntax and book.
  Canonical trigger: .26.5.
  Claim verification: none: Exact paths and bytes.
  Verification: `54729a689:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .26.3.
  Commit: `SESSION-STARTUP-READING.26.3: make ptchange execution portable`.
- ID: `SESSION-STARTUP-READING.26.4`
  Status: `done`
  Activation commit: `e66cedc37d5ad7b7ba7ecc85a068e544792ead65`.
  Goal: Run existing ptchange and gdcheck suites under Phase 0.
  Verification tier: `focused`
  Focused checks: Selected Phase 0 utility group, both suites and rendered book.
  Canonical trigger: .26.5.
  Claim verification: none: Exact suite execution.
  Verification: `b50bed512:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .26.4.
  Commit: `SESSION-STARTUP-READING.26.4: run timing utility regressions in Phase 0`.
- ID: `SESSION-STARTUP-READING.26.5`
  Status: `pending`
  Goal: Close .25 and .26 with canonical proof after .26.4 and .26.6.
- ID: `SESSION-STARTUP-READING.26.6`
  Status: `done`
  Activation commit: `54729a6895ce3dff667345dba5544de4dfcfd2d2`.
  Goal: Remove the hard-link requirement from new ptchange outputs.
  Verification tier: `focused`
  Focused checks: Simulated link failure, native aliases, syntax and book.
  Canonical trigger: .26.5.
  Claim verification: none: Exact output and errors.
  Verification: `e66cedc37:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .26.6.
  Commit: `SESSION-STARTUP-READING.26.6: reserve ptchange outputs portably`.
- ID: `SESSION-STARTUP-READING.27`
  Status: `active`
  Goal: Repair Perl lifecycle finalization.
  Evidence: `docs/knowledge/perl-lifecycle-final-value-e-drift.md`.
  Dependencies: `.3`/`.4`/`.5`.
  Children: `.27.1`, `.27.2`, `.27.3`
- ID: `SESSION-STARTUP-READING.27.1`
  Status: `done`
  Goal: Reconcile Perl lifecycle behavior against ADR 0020.
  Activation commit: `62bd50e268bd57453917bd505fa3cbb5febab776`.
  Acceptance: Compare mode, entry, matching, lifecycle and trace.
  Verification tier: `focused`
  Focused checks: Reproduce Perl, Dart and Julia cases, emitted code and Perl trace. Render book.
  Canonical trigger: .27.3 closure.
  Claim verification: none: Exact behavior assertions.
  Verification: Eight cases and the corrected replay are in the lifecycle card.
  Commit: `SESSION-STARTUP-READING.27.1: reconcile Perl lifecycle handlers`.
- ID: `SESSION-STARTUP-READING.27.2`
  Status: `active`
  Goal: Preserve the lifecycle handlers and final values required by the resolved contract.
  Dependencies: `.27.1`.
  Acceptance: Repair ordered, single-slot, Default and regex-adjacent E. Preserve entry, edges, returns and repetition.
  Verification: `pending`
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.27.2.1`
  Status: `done`
  Goal: Execute E after ordered AND completes.
  Activation commit: `2d524652c695246ae1e6cf41914284a4a5fed3cd`.
  Verification tier: `focused`
  Focused checks: Sparse and repeated AND, plus book.
  Canonical trigger: .27.3 closure.
  Claim verification: none: Exact behavior assertions.
  Verification: `51fb17ced:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.1.
  Commit: `SESSION-STARTUP-READING.27.2.1: finalize ordered Perl AND actions`.
- ID: `SESSION-STARTUP-READING.27.2.2`
  Status: `done`
  Goal: Restore E in the single-slot AND action handler.
  Activation commit: `51fb17ced08dc512532558535f6a3004983ee199`.
  Verification tier: `focused`
  Focused checks: Sparse and single AND, plus book.
  Canonical trigger: .27.3 closure.
  Claim verification: none: Exact behavior assertions.
  Verification: `0a47b6c0d:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.2.
  Commit: `SESSION-STARTUP-READING.27.2.2: finalize single-slot Perl AND actions`.
- ID: `SESSION-STARTUP-READING.27.2.3`
  Status: `done`
  Goal: Restore E after Default action-edge dispatch and validate its transaction paths.
  Activation commit: `0a47b6c0d075a62e96b52322532364503e200d94`.
  Acceptance: Preserve LX precedence, early returns, last match and tail handling.
  Verification tier: `focused`
  Focused checks: Default finalization, recognition handler effects, trace and book.
  Canonical trigger: .27.3 closure.
  Claim verification: none: Exact behavior assertions.
  Verification: `d9575dd70:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.3.
  Commit: `SESSION-STARTUP-READING.27.2.3: finalize Perl Default action handlers`.
- ID: `SESSION-STARTUP-READING.27.2.4`
  Status: `done`
  Goal: Validate Perl AND E.
  Activation commit: `d9575dd702ab6a1512ffbf68257db0205c417785`.
  Verification tier: `focused`
  Focused checks: AND admission, carriers and book.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Verification: `fc8569532:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.4.
  Commit: `SESSION-STARTUP-READING.27.2.4: validate Perl AND finalizers`.
- ID: `SESSION-STARTUP-READING.27.2.5`
  Status: `done`
  Goal: Restore completion in Default rules without regexes or edges.
  Activation commit: `fc8569532d7bc8ba3c28b3deafb1d09bc474c7fd`.
  Verification tier: `focused`
  Focused checks: Lifecycle values, admission, native, fresh and book.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Preserve phase order, early exits and recognition.
  Verification: `6e66704d9:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.5.
  Commit: `SESSION-STARTUP-READING.27.2.5: finalize lifecycle-only Perl Default rules`.
- ID: `SESSION-STARTUP-READING.27.2.6`
  Status: `done`
  Goal: Restore local matcher execution for Perl Default finalizers with zero edges.
  Activation commit: `6e66704d99642513f064603da204812dae689777`.
  Verification tier: `focused`
  Focused checks: Local slot identity, progress, lifecycle, recognition, fresh source and book.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Preserve slot and entry identity, bindings and progress.
  Verification: `4d080d9b0:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.6.
  Commit: `SESSION-STARTUP-READING.27.2.6: scan Perl Default local regexes before E`.
- ID: `SESSION-STARTUP-READING.27.2.7`
  Status: `done`
  Goal: Normalize entry-only Default fallthrough.
  Activation commit: `4d080d9b06dc48200ddb798cc3a3403f4847bbeb`.
  Verification tier: `focused`
  Focused checks: Native, fresh, callers and book.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Verification: Three REDs, then 86 passing groups.
  Commit: `SESSION-STARTUP-READING.27.2.7: normalize Perl Default entry-only fallthrough`.
  Exact checklist: `97f5808f3:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.7.
- ID: `SESSION-STARTUP-READING.27.2.8`
  Status: `done`
  Goal: Restore rule-level E after regex declarations in non-repeating Perl AND.
  Activation commit: `3d3342b7322a5f10faff07600c48a1573c1ca88c`.
  Verification tier: `focused`
  Focused checks: AND matches, required misses, per-regex I, recognition, fresh source and book.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Preserve structural slot order and adjacent I.
  Verification: Ten REDs, then 63 passing groups. Five peer fixtures agree. Shared I state remains .14.2.
  Commit: `SESSION-STARTUP-READING.27.2.8: finalize non-repeating Perl AND at rule scope`.
  Exact checklist: `97f5808f3:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.8.
- ID: `SESSION-STARTUP-READING.27.2.9`
  Status: `done`
  Goal: Restore local matcher execution for Default rules without E.
  Activation commit: `f54a73bcf62ed7879e3630bacaacbfb10d375f65`.
  Verification tier: `focused`
  Focused checks: Default finalization and Perl rule-local cursor contract, execution and descriptor consumers. Exact book specimen, primary command and fresh emitted process.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Scan local regexes when a Default rule is invoked. Preserve selector-only caller compatibility.
  Verification: Two RED groups on the committed runtime. An unguarded draft reassigned `bab` slots to Part, and the native wrapper initially dropped the entry flag. GREEN 481 focused groups and three separate book cases. The primary command returns null.
  Commit: `SESSION-STARTUP-READING.27.2.9: run bare Perl Default regex scans`.
  Exact checklist: `356d24376:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.9.
- ID: `SESSION-STARTUP-READING.27.2.10`
  Status: `active`
  Goal: Restore regex-adjacent E in Perl OR and repeated modes.
  Acceptance: Test each affected handler. `.27.1` shows OR treating E as a slot action. Preserve repetition minima and phase order.
  Verification: Perl ordered E, LS, LE, IT and regex maximum checks pass. Canonical verification remains .27.3.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.27.2.10.1`
  Status: `done`
  Goal: Restore rule-level E in Perl single-choice regex rules.
  Activation commit: `e748022e30d4fce05638db6268e480c389357610`.
  Verification tier: `focused`
  Focused checks: Local and action slot choice, miss, early return, recognition, fresh source and book.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Preserve choice order and route E after the actual slot or miss phases.
  Verification: Eight REDs, then 73 passing groups and six matching peer fixtures.
  Commit: `SESSION-STARTUP-READING.27.2.10.1: finalize Perl single-choice regex rules`.
  Exact checklist: `e8c9a3c79:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.1.
- ID: `SESSION-STARTUP-READING.27.2.10.2`
  Status: `done`
  Goal: Preserve legacy OR LX fallback values and correct match evidence.
  Activation commit: `e8c9a3c79e9cdbc491409f025a62754327e7c14e`.
  Verification tier: `focused`
  Focused checks: Native, fresh, slot events, recognition and branch traces.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: `y` keeps value 2 at cursor 0, emits no slot and fails recognition.
  Verification: Two RED groups, 75 focused groups pass, book example verified.
  Commit: `SESSION-STARTUP-READING.27.2.10.2: preserve legacy OR fallback and report actual matches`.
  Exact checklist: `3d9f0af53:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.2.
- ID: `SESSION-STARTUP-READING.27.2.10.3`
  Status: `done`
  Goal: Restore rule-level E in Perl repeated local and action choices.
  Activation commit: `3d9f0af5379ea68cd36267eccff63aa9800e2f08`.
  Verification tier: `focused`
  Focused checks: Native, fresh, branch and slot evidence, recognition and book.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Keep captures and values. Finalize after a satisfied miss; preserve failed recognition below the minimum.
  Verification: Ten behavior RED groups and zero-bound recognition RED. 83 focused groups pass. Six peer fixtures and book agree.
  Commit: `SESSION-STARTUP-READING.27.2.10.3: finalize repeated Perl OR rules`.
  Checklist: `16282340f:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.3.
- ID: `SESSION-STARTUP-READING.27.2.10.4`
  Status: `active`
  Goal: Align repeated-choice exhaustion and maximum exits across runtimes.
  Children: `.27.2.10.4.1`, `.27.2.10.4.2`, `.27.2.10.4.3`, `.27.2.10.4.4`, `.27.2.10.4.5`, `.27.2.10.4.6`.
  Acceptance: Correct exhaustion and bound handling, then reconcile maximum EX placement.
  Verification: All five runtimes pass focused choice terminal probes. Canonical verification remains .27.3.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.27.2.10.4.1`
  Status: `done`
  Goal: Stop repeated Perl OR on exhaustion or progress cutoff without E.
  Activation commit: `2c57256bd314640da59f879aa6d5b083fa3e81e6`.
  Verification tier: `focused`
  Focused checks: Native, fresh, traces, recognition and book.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Preserve authored EX returns and genuine results. Zero bound tries no slots; EX fallthrough adds no phantom iterations.
  Verification: Seven RED groups; 88 focused groups pass. Four peer fixtures agree.
  Commit: `SESSION-STARTUP-READING.27.2.10.4.1: stop exhausted Perl repeated choices`.
  Exact checklist: `97f5808f3:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.4.1.
- ID: `SESSION-STARTUP-READING.27.2.10.4.2`
  Status: `done`
  Goal: Restore Dart repeated regex-choice maximum E per ADR 0045.
  Activation commit: `5c2dcdfc7a7c5a41bbcbfd95264b98602caba064`.
  Verification tier: `focused`
  Focused checks: Native, generated plan, gap tails, bounds and strict analysis.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Maximum enters E with the tail; exhaustion enters EX. Preserve values under the minimum.
  Verification: RED EX at maximum. Four focused groups pass. Julia, Rust CLI and PUC Lua still select EX.
  Commit: `SESSION-STARTUP-READING.27.2.10.4.2: finalize Dart regex choice at its maximum`.
  Exact checklist: `7b155043a:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.4.2.
- ID: `SESSION-STARTUP-READING.27.2.10.4.3`
  Status: `done`
  Goal: Restore Julia repeated regex-choice maximum E and tail.
  Activation commit: `7b155043adcfc2bf4c5d7d19b295d6397298cedc`.
  Verification tier: `focused`
  Focused checks: Native, generated plan, tail, cursor and slot assertions.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Route maximum and zero bound to E. Exhaustion reaches EX.
  Verification: Nine RED then 112 focused assertions pass.
  Commit: `SESSION-STARTUP-READING.27.2.10.4.3: finalize Julia regex choice at its maximum`.
  Exact checklist: `d87bc450d:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.4.3.
- ID: `SESSION-STARTUP-READING.27.2.10.4.4`
  Status: `done`
  Goal: Restore Rust repeated regex-choice maximum E and tail.
  Activation commit: `330e0dd70198d7189e3630bacaacbfb10d375f65`.
  Verification tier: `focused`
  Focused checks: Eight Rust choice cases on native and generated-plan routes, thirteen minimum and one blind test, fresh emitted and primary command book cases, and rustfmt.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Run E at positive and zero maxima with the correct tail. Keep EX on satisfied exhaustion. Verify both execution carriers.
  Verification: Warm CLI and Cargo RED enter EX at maximum two. The zero-cap CLI consumes an `x` before EX. GREEN eight paired cases, fourteen neighboring tests, five emitted and five rebuilt CLI cases. The exact book source agrees with Perl.
  Commit: `SESSION-STARTUP-READING.27.2.10.4.4: finalize Rust regex choices at maximum`.
  Exact checklist: `f54a73bcf:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.4.4.
- ID: `SESSION-STARTUP-READING.27.2.10.4.5`
  Status: `done`
  Goal: Restore Lua repeated regex-choice maximum E and tail.
  Activation commit: `d87bc450d5228c55144c22b279fcb97f68902225`.
  Verification tier: `focused`
  Focused checks: Both Lua ABIs, gap consumer, generated routes and book.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Maximum enters E and exposes the tail. Exhaustion reaches EX.
  Verification: RED on both ABIs; each passes 425 assertions and the exact book example.
  Commit: `SESSION-STARTUP-READING.27.2.10.4.5: finalize Lua regex choice at its maximum`.
  Exact checklist: `10ac62050:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.4.5.
- ID: `SESSION-STARTUP-READING.27.2.10.4.6`
  Status: `done`
  Goal: Align the Dart and Julia admitted target-lifecycle fixtures with ADR 0045.
  Activation commit: `10ac6205037bea4f561d9888201381174f9b76c2`.
  Verification tier: `focused`
  Focused checks: Native RED and nine-role admitted consumers in Dart and Julia.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Keep the recorded item phases and return the final tail in E.
  Verification: Old fixtures return empty. Dart admission and 135 Julia assertions pass.
  Commit: `SESSION-STARTUP-READING.27.2.10.4.6: align admitted choice lifecycle fixtures`.
  Exact checklist: `abf5d76f7:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.4.6.
- ID: `SESSION-STARTUP-READING.27.2.10.5`
  Status: `done`
  Goal: Restore rule-level E in Perl repeated AND.
  Activation commit: `abf5d76f75bfa927ccd53f83d0e317ca4483ae36`.
  Verification tier: `focused`
  Focused checks: `prove -j1 -Iperl t/default_finalization.t t/recognition_rep_handler_effects.t t/trace_generated_rep_dispatch.t t/repeated_and_falsey_group.t t/repeated_and_falsey_recognition.t t/generated_source_contract.t t/duplicate_regex_slot_identity_perl_contract.t`; exact Dart/Julia replay and rendered book.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Compare both E placements, local and action groups, retained captures and recognition at the minimum.
  Verification: 13 of 96 RED groups, followed by 5 fresh-only failures on missing emitted slot rows. All 141 focused groups pass. Exact replay agrees with both Dart and Julia in 34 cases each. Four book outcomes pass, including the rendered example. Ordered EX at maximum differs in a separate control owned by .10.7.
  Commit: `SESSION-STARTUP-READING.27.2.10.5: finalize repeated Perl AND rules`.
  Exact checklist: `2d078c220:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.5.
- ID: `SESSION-STARTUP-READING.27.2.10.6`
  Status: `done`
  Goal: Restore repeated Perl AND slot-start and slot-end hooks.
  Activation commit: `2d078c22019b2f5e2abb78b144303f90dd066293`.
  Verification tier: `focused`
  Focused checks: `prove -j1 -Iperl t/default_finalization.t t/recognition_rep_handler_effects.t t/trace_generated_rep_dispatch.t t/repeated_and_falsey_group.t t/repeated_and_falsey_recognition.t`; exact Dart/Julia, native/emitted book and engineering-history byte checks.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Run rule-level LS before each group attempt and LE after each slot whose action falls through. Preserve whole-rule hook returns, iteration-local edge returns, and recognition ownership.
  Verification: 7 of 102 RED groups, then 122 focused groups pass. Nine phase/cursor/slot cases agree with Dart and Julia. Exact book, null LE and edge-local return pass in native and emitted Perl. Engineering segment 4910 matches the 209 committed source lines byte for byte. JULIA-STARTUP-READING.2.16.10 owns LX.
  Commit: `SESSION-STARTUP-READING.27.2.10.6: restore repeated Perl AND phase hooks`.
  Exact checklist: `b38a4f7d7:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.6.
- ID: `SESSION-STARTUP-READING.27.2.10.7`
  Status: `active`
  Goal: Reconcile repeated AND maximum completion across runtimes.
  Acceptance: Distinguish E at completed ordered regex bounds from EX on satisfied exhaustion. Preserve minimum and blind routes.
  Verification: All six tested runtime routes select E at the maximum and EX on satisfied exhaustion. .27.3 retains canonical verification.
  Children: `.27.2.10.7.1`, `.27.2.10.7.2`, `.27.2.10.7.3`, `.27.2.10.7.4`.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.27.2.10.7.1`
  Status: `done`
  Goal: Run E at the completed repeated regex AND bound in Dart.
  Activation commit: `a3c3a8d6bb149645ef610284ff10b877d3b97d9d`.
  Verification tier: `focused`
  Focused checks: Repeated AND group, inter-match gap, minimum miss and blind collection consumers; emitted six-case replay, strict Dart analysis, format and exact book source.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Match the Perl rule boundary on zero and positive maxima and preserve ordinary failed minima and satisfied exhaustion.
  Verification: Two RED maximum cases then 56 Dart groups and six separately loaded emitted cases pass. The stale OR `lx_override` fixture reproduces on committed a3c3a8d6b and now checks explicit E at maximum and LX below minimum.
  Commit: `SESSION-STARTUP-READING.27.2.10.7.1: finalize Dart ordered regex at maximum`.
  Exact checklist: `df88ef856:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.7.1.
- ID: `SESSION-STARTUP-READING.27.2.10.7.2`
  Status: `done`
  Goal: Run E at the completed repeated regex AND bound in Julia.
  Activation commit: `df88ef85676962558f078c980c369ab0a0a4d52d`.
  Verification tier: `focused`
  Focused checks: Repeated AND group, ordinary minimum, inter-match gap and blind collection consumers; independently emitted slot replay and exact book source.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Preserve ordered group and near-boundary matching on native and generated carriers.
  Verification: Nine RED ordered assertions. GREEN 1,301 focused assertions and 12 independently loaded emitted checks. Committed Julia's stale `lx_override` returns null at the choice maximum and now checks explicit E.
  Commit: `SESSION-STARTUP-READING.27.2.10.7.2: finalize Julia ordered regex at maximum`.
  Exact checklist: `c4ce3a60b:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.7.2.
- ID: `SESSION-STARTUP-READING.27.2.10.7.3`
  Status: `done`
  Goal: Run E at the completed repeated regex AND bound on both Lua ABIs.
  Activation commit: `c4ce3a60bc7fadc3c0e9bafb018b47a43dca6cfc`.
  Verification tier: `focused`
  Focused checks: Repeated AND group, ordinary minimum, gap and blind consumers on PUC 5.4.8 and LuaJIT. Separate emitted modules and exact book source.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Preserve blind dispatch and verify native and emitted ordered routes.
  Verification: Both ABIs returned EX at positive and zero maxima before the fix. Each passed 1,404 focused assertions and 12 separate emitted value and slot checks. The committed choice fixture returned null at maximum. Its explicit E now distinguishes the two routes.
  Commit: `SESSION-STARTUP-READING.27.2.10.7.3: finalize Lua ordered regex at maximum`.
  Exact checklist: `330e0dd70:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.7.3.
- ID: `SESSION-STARTUP-READING.27.2.10.7.4`
  Status: `done`
  Activation commit: `46624b5b58d638876e2e10a8039ea889dc2fddd0`.
  Verification tier: `focused`
  Focused checks: Cargo maximum tests, rustfmt, exact rebuilt CLI book and rendered book.
  Canonical trigger: .27.3.
  Claim verification: none: Exact maximum and exhaustion assertions.
  Goal: Run E at the completed repeated regex AND bound in Rust.
  Evidence: CLI enters EX at the maximum. A single /x/ at {0,0} consumes x and returns ["EX",1].
  Acceptance: Verify native and generated ordered bounds, exhaustion, misses and zero bounds with one slot.
  Verification: Warm CLI RED, two focused cargo groups GREEN and exact book CLI GREEN. Released the one-worker window at 07:27 UTC.
  Commit: `SESSION-STARTUP-READING.27.2.10.7.4: finalize Rust ordered regex at maximum`.
  Exact checklist: `6d8c5f211:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.7.4.
- ID: `SESSION-STARTUP-READING.27.2.10.8`
  Status: `done`
  Goal: Restore rule-level IT following a regex in Perl repeated AND.
  Activation commit: `b38a4f7d7a991e69c4d40cfb38710fd6418d283e`.
  Verification tier: `focused`
  Focused checks: `prove -j1 -Iperl t/default_finalization.t t/recognition_handler_effects.t t/recognition_rep_handler_effects.t t/trace_ruleir_planning.t`; exact Dart/Julia, native/emitted book and descriptor.
  Canonical trigger: .27.3.
  Claim verification: none: Exact assertions.
  Acceptance: Run prefix and adjacent IT after completed local or action groups, including local rules whose only hook is IT. Preserve per-regex I and authored action edges.
  Verification: 4 of 67 RED groups, then 151 focused groups pass. Dart and Julia agree in all 24 cases per peer. Native/emitted book plus prefix replay pass with zero authored actions and exact slot identities. The old descriptor reported a synthesized Top[0] dependency after `/y/`.
  Commit: `SESSION-STARTUP-READING.27.2.10.8: run Perl AND IT at group scope`.
  Exact checklist: `79ac10b5a:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.2.10.8.
- ID: `SESSION-STARTUP-READING.27.3`
  Status: `pending`
  Goal: Close lifecycle carriers and public claims.
  Dependencies: Ordered Rust `.27.2.10.7.4` plus `JULIA-STARTUP-READING.2.16.10` and `JULIA-STARTUP-READING.2.16.11`.
  Acceptance: Verify native, loaded, generated and traced routes. Align lifecycle, trace and helper teaching. Preserve dated evidence.
  Verification: .27.3.2 verifies the shared CLI results. Full carrier proof remains pending.
  Commit: `pending`
  Children: `.27.3.1` Perl end result and `.27.3.2` shared focused replay.
- ID: `SESSION-STARTUP-READING.27.3.1`
  Status: `done`
  Activation commit: `de119f0bb0f249212a7913ef395f1101b3f10959`.
  Goal: Preserve the empty single-choice child's result for Perl parent E.
  Acceptance: Keep child match, slot and cursor. Let E read the result in its own invocation and honor I.
  Verification tier: `focused`
  Focused checks: Native and emitted finalization, Perl primary CLI and exact book replay.
  Canonical trigger: .27.3.
  Claim verification: none: Exact contract assertions.
  Verification: Six value assertions RED. All 113 finalization groups and the exact book CLI pass. Book renders.
  Commit: `SESSION-STARTUP-READING.27.3.1: preserve Perl empty-edge child values for E`.
  Exact checklist: `bdab53e2a:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.3.1.
- ID: `SESSION-STARTUP-READING.27.3.2`
  Status: `done`
  Activation commit: `bdab53e2ae579d1b154060800099455dfead83b9`.
  Dependencies: .27.3.1.
  Goal: Retain and replay the shared CLI fixture for empty edge results and lifecycle controls.
  Acceptance: Publish one example for indexed, named and unindexed null results and explicit return, E and repetition controls. Check exact CLI bytes across six runtimes.
  Verification tier: `focused`
  Focused checks: Supplemental CLI manifest on six primary runners, mdBook render.
  Canonical trigger: .27.3.
  Claim verification: none: Exact contract assertions.
  Verification: Six cases pass on every primary CLI, including both Lua ABIs. The mdBook renders.
  Commit: `SESSION-STARTUP-READING.27.3.2: verify empty action results across primary commands`.
  Exact checklist: `62a43e133:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .27.3.2.
  Deferred intake (P3): TYPE-REFERENCE-BOOK Current Frontier points to .52.5 as pending. The startup node is done at b36b1e9ae. TYPE-REFERENCE-BOOK.8 owns correction after product work.
- ID: `SESSION-STARTUP-READING.28`
  Status: `pending`
  Goal: Correct demonstrated public teaching drift and cover the real claims in the relevant checkers.
  Dependencies: `.3`/`.4`/`.5`.
  Children: `.28.1`, `.28.2`, `.28.3`, `.28.4`, `.28.5`, `.28.6`, `.28.7`
- ID: `SESSION-STARTUP-READING.28.1`
  Status: `pending`
  Goal: Remove stale logical truthiness/rollout teaching and reject its actual bad paragraphs.
  Acceptance: Align governed current prose with the admitted truth table, including string zero and empty
    aggregates. Add actual-document and wrapped-claim mutations, preserve legitimate historical evidence,
    and reconcile the dated drift card. Keep the already-correct runtime contract unchanged.
  Verification: `pending` — fresh native truth controls pass while the public checker accepts contradictory prose.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.28.2`
  Status: `pending`
  Goal: Remove the stale remaining-backends hash-selector claim and cover it in mutation public checks.
  Acceptance: Correct the measured paragraph and equivalent current wording; add its actual text and controlled
    variants to the bounded public audit. Preserve all admitted mutation semantics and historical records.
    The checker already normalizes whitespace; fix its missing semantic denial rather than inventing that bug.
  Verification: `pending` — the 63-file public checker passes the observed false remaining-backends claim.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.28.3`
  Status: `pending`
  Goal: Teach current portable parse_job authoring in the introduction and include that surface in checking.
  Acceptance: Replace the false future/unavailable introduction with the admitted assignment-annotation form.
    Cover reachable public teaching and actual bad-paragraph mutations while retaining reserved import/provider
    and no-outward-authority boundaries. Do not promote parse_job to an arbitrary generic helper.
  Verification: `pending` — the current introduction is absent from the staged public-authoring reader set.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.28.4`
  Status: `pending`
  Goal: Qualify obsolete semantic rollout/admission counts and check the actual current fields.
  Acceptance: Replace or explicitly date the false current 3/9 and 2/6 sentence against canonical 9/9 and 6/6.
    Cover actual and wrapped wrong-value mutations while preserving historical evidence and all query/MCP
    semantics. Apply the reviewed field-ownership policy rather than guessing that every number is a live count.
  Verification: `pending` — the page is included, but the real public checker returns no error for that sentence.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.28.5`
  Status: `pending`
  Goal: Correct definedness return-context and cat null-fragment teaching in the helper catalog.
  Acceptance: Replace condition-only claims with precisely supported expression contexts and executable true/
    false examples. Verify return representation before promising portable encoding. Teach cat's null and
    wrong-kind boundary beside the empty-string control; add bounded public regression coverage.
    Preserve current scope/arity and scalar-to-text contracts; no runtime defect is established by these probes.
  Verification: `pending` — returned/nested definedness works; cat with null returns null, not concatenated text.
  Commit: `pending`

  Feature overlap23.2.10: Public native/fresh reverify returns numeric1/empty-string and supports returned/nested expressions. The two condition-only catalog entries now teach these bounded forms, cat's empty false text and coalesce_nonempty fallback. Probe/contract are docs/checkpoints/type-operation-inventory/probe_definedness_results.pl/definedness-results.md. Bounded Perl receiver/result implementation23.3.11.1 is now targeted-checked, retaining1/empty-string and false/default behavior; other backends are independently scheduled. This does not close the broader cat null/wrong-kind teaching/checker/coverage acceptance here.

- ID: `SESSION-STARTUP-READING.28.6`
  Status: `pending`
  Goal: Replace the host-process termination claim with the actual typed exit_now control contract.
  Acceptance: Show native/generated typed parse unwinding and caller handling at each supported API boundary.
    Cover the actual false process-exit paragraph and controlled variants in diagnostic public checks;
    preserve immediate parse termination, event ordering, host continuation, and exception identity.
  Verification: `pending` — Perl throws RuntimeExitNow and the host continues; the current public checker passes.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.28.7`
  Status: `pending`
  Goal: Restore precise public aggregate-selector checking for documented negative examples and the actual reference census.
  Dependencies: `.3`/`.4`/`.5`; retain `.28.2` as the distinct false-current-prose repair.
  Children: `.28.7.1`, `.28.7.2`
  Evidence: Lua reading .1.8 confirms the production checker fails unchanged f80a2bde inputs: 62 public files, 35 exact references against expected32, and one unclassified fenced Julia invalid example at project-status.md:857. All public bytes match that HEAD or its rgx gitlink; no source repair is made. See docs/knowledge/lua-interpreter-helper-reading-and-false-delimiter-gap.md.

- ID: `SESSION-STARTUP-READING.28.7.1`
  Status: `pending`
  Goal: Reconcile every current selector reference and teach/check negative example context without weakening authoring rejection.
  Acceptance: Audit all 35 observed references and any subsequent delta, distinguish rejected examples from positive authoring, and repair the bounded context/census contract with explicit evidence. Preserve the Julia callable-body defect example and its repair owner; do not delete evidence or merely raise a counter. Keep executable selector rejection, migration contrasts and source scanner behavior intact.
  Verification: `pending` — sentence_at stops at blank lines around the fenced example; a second baseline census mismatch would remain after only correcting its context.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.28.7.2`
  Status: `pending`
  Goal: Independently verify public selector examples, census and rejection behavior after the bounded repair.
  Dependencies: `.28.7.1`.
  Acceptance: Exercise actual fenced and inline historical/rejected examples, blank-line/wrapped context variants, added/removed reference census mutations and genuine positive authoring mutations. Run the unmodified production check, its direct dependents and canonical admission at the appropriate boundary; synchronize current book/Knowledge claims while retaining dated failed evidence.
  Verification: `pending`
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.29`
  Status: `pending`
  Goal: Align diagnostic-evidence path coverage with the actual polyglot source and verification surfaces.
  Dependencies: Complete `.3`/`.4` and review adoption scope under `.5`; execute before `.5` adoption closeout.
  Acceptance: Inventory actual governed source/test/contract paths and explicit exclusions; include the omitted
    Dart, Julia, Lua, and tests controls. Add a deterministic path matrix and controlled staged-path RED/GREEN
    proof. Keep documentation-only scope proportional; the evidence gate must not execute recorded Markdown commands.
    Integrate the fix with the reviewed CLAIM verification adoption and required infrastructure proof.
  Verification: `pending` — the actual gate predicate accepts Perl/Rust/t/tools twins but excludes four recorded peers.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.30`
  Status: `pending`
  Goal: Correct the grouped-edge book example's unproduced child return value.
  Dependencies: `.3`/`.4`/`.5`.
  Acceptance: Teach a valid shared matched-text block or explicit per-edge child calls with complete examples
    for both alternatives. Preserve authored action-block dispatch semantics; do not invent implicit child
    execution or a dynamic-callee API to rescue the prose. Add appropriate example regression coverage,
    reconcile the existing edge ownership fact, and render the corrected book.
  Verification: `pending` — both alternatives return null text in the book form; explicit calls and match_text controls pass.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.31`
  Status: `done`
  Goal: Record findings and owners.
  Verification tier: `focused`
  Focused checks: Recorded Toolbox/native controls and source locations; baseline/current identity and interval
    audits; existing Knowledge reconciliation; memory/doctrine/Knowledge/history checks; final scope/diff review.
  Canonical trigger: `none` — startup tracking only; policy, runtime, public, and infrastructure repairs remain separately owned.
  Verification: `4e03dea37:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .31.
  Commit: `SESSION-STARTUP-READING.31 - preserve forward reading and own confirmed repairs`.

- ID: `SESSION-STARTUP-READING.32`
  Status: `pending`
  Goal: Preserve caller-context argument evaluation before any user-function local declaration becomes visible.
  Dependencies: `.3`/`.4`/`.5`.
  Acceptance: Reproduce the scalar local-name collision through Get and emitted source, with literal and
    distinct-name controls; cover aggregate inputs, parameter names, nested calls, rest arguments, and eager
    evaluation order. Separate caller argument evaluation from body-local binding without exposing compiler
    temporary collisions. Add focused RED/GREEN runtime/generated-source proof and direct-dependent callable
    coverage; reconcile the function-execution Knowledge and public contract with the verified implementation.
    Measure other backends before claiming cross-runtime impact or parity.
  Verification: `pending` — Get returns null for `f(temp)` when the body declares local `temp`; literal and
    distinct-name controls return outer. Dumped Perl declares `my $temp` before the argument temporary.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.33`
  Status: `pending`
  Goal: Reconcile tagged-record argument evaluation and split behavior with the public contract and runtime evidence.
  Dependencies: `.3`/`.4`/`.5`.
  Children: `.33.1`, `.33.2`

- ID: `SESSION-STARTUP-READING.33.1`
  Status: `pending`
  Goal: Bound tagged-record divergence across native/generated runtimes and determine the authoritative contract.
  Acceptance: Replay the exact Perl Get/source controls across all six runtimes. Cover source/delimiter/tag/
    carried-field evaluation count and order, empty/trailing/consecutive items, literal/regex delimiters,
    variable delimiters, scalar receivers, and nested carried-value independence. Reconcile book once-only
    teaching, Lua implementation evidence, Perl-reference policy, and existing corpus expectations before repair.
    Explicitly include empty literal and zero-width regex delimiters, distinguishing leading/trailing empty
    items from empty-source behavior and pure helper results from tagged-record construction.
    Assign separate implementation leaves if the coordinated correction exceeds one safe slice.
  Verification: `pending` — Perl carried field increments twice for a,b, and zero times for empty input;
    tagged splitting drops the trailing empty item retained by ordinary split. See `.3.2.28` evidence.
    `.3.3.15` adds seven paired current Rust/Perl pure-split controls: five empty-source/empty-delimiter
    differences and two equal ordinary controls. Rust adds initial empty fields for empty literal/regex
    delimiters and differs on empty sources; all fourteen compared commands exit zero without stderr.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.33.2`
  Status: `pending`
  Goal: Implement the reviewed tagged-record and pure-split contract and prevent recurrence in runtime and public examples.
  Dependencies: `.33.1`.
  Acceptance: Add independently justified failing controls, correct affected lowerers/interpreters, and cover
    direct/generated/helper/receiver forms without silently re-blessing oracle data. Include the measured
    Rust/Perl empty-source, empty literal/regex delimiter, Unicode and ordinary control pairs from .3.3.15.
    Preserve non-scope source
    argument ownership and exact record shape. Synchronize the helper reference and Knowledge, add real public
    claim coverage, and run focused direct-dependent plus required cross-runtime admission proof.
  Verification: `pending`
  Commit: `pending`

  October27 bounded feature intake: TYPE-REFERENCE-BOOK.1.2.23.1.2 independently reproduces current Perl native/fresh per-row carried increments, missing trailing item and zero empty-source argument effects, plus broken documented scalar receiver/raw eager tag/delimiter DSL. tagged-record-string-bridge.md freezes a bounded ordinary eager-argument/pure-split-reuse prerequisite under TYPE22.1.1, then positive receiver/Array transitions22.1.2-.5. This does not close33.1/.2 or decide the full six-runtime empty/zero-width/Unicode/variable-regex/input-policy matrix; that broader review/admission remains after feature coverage under the latest director cadence. Record actual accepted partial fixes here when verified; no silent oracle re-blessing.
  October27 partial repair TYPE22.1.1: Perl helper now stages ordinary source/dynamic delimiter/tag/carried expressions once left-to-right even for zero split items; one shared pure-split emitter retains its existing boundaries/flags. Native/fresh producer regression PASS36 including earlier snapshots, literal/dynamic/regex delimiters, trailing empty, field kinds/DSL copy bounds. Receiver22.1.2 and full33 boundary/context/cross-runtime admission remain open; no global pure-split normalization.

  October27 partial repair TYPE22.1.2: Perl tagged-record String-to-Array receiver classification and min-two-RHS preflight now compose named/literal/trim/selected scalar/carried-container continuations with SDTFCE snapshots and no malformed-call effects. Shared valid/local shape native/fresh PASS12 plus producer/direct String PASS43; Rust22.2 and full33 domain/context/cross-runtime admission remain open.

  October27 partial repair TYPE22.2: Rust public intake found no tagged-record producer (unknown helper/null). The existing helper now uses pure split, captured text tag/typed fields and fresh rows; String-to-Array routing/min-two-RHS preflight added. Five native/restored/in-process-plan tests and four direct String tests PASS with snapshots/copies/current empty/trailing/regex boundaries. Other backend assessments and full33 domain/context admission remain open.

  October27 partial repair TYPE22.3: Dart producer/eager/copy controls were healthy. Receiver result-family classification wrongly required Array input, regex operands lacked wrapping and malformed shapes evaluated SSDC. Exclude text producer from Array-only set, preserve pattern evaluation and preflight min-two RHS. Five tagged plus seven direct String groups PASS native/restored/plan; full33 boundaries/context/admission and other backend assessments remain open.

  October27 partial repair TYPE22.4: Julia eager producer/named/literal/regex/copy paths were healthy; derived String source was blocked by Array result-family-as-input guard, and malformed calls ran SSDC. Actual Array-only receiver set excludes tagged records and preflight requires delimiter/tag. Registered new fixture PASS51 strict native/plan/fresh plus direct String PASS54; safe Lua and full33 boundary/context/admission remain open.

  October27 partial repair TYPE22.5: Safe PUC5.5.1/LuaJIT eager producer/named/literal/regex/copy paths were healthy. Exclude text producer from actual Array-input scalar/reduction guards and preflight min-two RHS before effects. Five new tagged groups plus direct scalar String fixture pass native/plan/fresh on both safe hosts; source/runner loadfile-only passes. All five bounded22 implementations now targeted-checked, while full33 six-runtime boundary/context/portable admission and declared Lua5.4 remain open; next ordinary selection TYPE23.1.3.


- ID: `SESSION-STARTUP-READING.34`
  Status: `pending`
  Goal: Preserve executable statements across line comments and every supported newline spelling.
  Dependencies: `.3`/`.4`/`.5`.
  Children: `.34.1`–`.34.5`. Replay and causes in docs/knowledge/perl-comment-newline-lowering-drift.md.

- ID: `SESSION-STARTUP-READING.34.1`
  Status: `active`
  Goal: Preserve structural validation and generated separator placement around inline comments.
  Acceptance: Verify LF/CRLF through Get, ActionIR and emitted execution against explicit, standalone,
    quoted, nested and comment-free twins. Preserve lexical ownership and locations. Keep commented
    # pattern/) out of structural depth for matches and receiver calls (.86.4.8.2). Verify each runtime
    before parity claims, justify the oracle correction separately, update book and Knowledge, and run public signoff.
  Verification: Focused checks below. Public signoff remains open.
  Evidence: Original scope at d2e925a4f. Child details through .7 at 9f8851427 in this part.
  Commit: `pending`
  Children: `.34.1.1` validation, `.34.1.2` generated separators, `.34.1.3` Perl bare edges,
    `.34.1.4` peer comment tokenization, `.34.1.5` peer named bare selectors,
    `.34.1.6` attached control bodies, `.34.1.7` Perl helper comments.

- ID: `SESSION-STARTUP-READING.34.1.1`
  Status: `done`
  Activation commit: `62a43e133952274a410f4343748786ba8b7d841b`.
  Goal: Keep inline comment text out of Perl rule structure and dependency scans.
  Verification tier: `focused`
  Focused checks: Current fragment diagnostic, public and emitted tests, adjacent syntax and book.
  Canonical trigger: .34.1 public signoff.
  Claim verification: none: Exact contract assertions.
  Verification: Validation RED then GREEN. Live, emitted and book pass.
  Commit: `SESSION-STARTUP-READING.34.1.1: preserve Perl validation around inline comments`.
  Exact checklist: `04ec30c60:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .34.1.1.

- ID: `SESSION-STARTUP-READING.34.1.2`
  Status: `done`
  Activation commit: `f4eb111965d5f16909813e4c070d61f25c79ca82`.
  Dependencies: .34.1.1.
  Goal: Place generated LF and CRLF statement separators before trailing inline comments.
  Verification tier: `focused`
  Focused checks: Native, emitted and lowering tests, statement source frames and rewrite source locations.
  Canonical trigger: .34.1 public signoff.
  Claim verification: none: Exact contract assertions.
  Verification: RED then GREEN in three suites, CLI and book.
  Commit: `SESSION-STARTUP-READING.34.1.2: preserve Perl scalar assignment separators before comments`.

- ID: `SESSION-STARTUP-READING.34.1.3`
  Status: `done`
  Activation commit: `045702ed5b9fedb3384c260ace92b21d94b2450b`.
  Goal: Preserve Perl bare members before a trailing comment.
  Verification tier: `focused`
  Focused checks: Native, emitted and comparison grammar plus direct validation, slot and lifecycle consumers.
  Canonical trigger: .34.1 public signoff.
  Claim verification: none: Exact contract assertions.
  Verification: RED then GREEN on live, emitted, comparison, Unicode and book.
  Commit: `SESSION-STARTUP-READING.34.1.3: preserve Perl bare edges before line comments`.

- ID: `SESSION-STARTUP-READING.34.1.4`
  Status: `done`
  Activation commit: `4efebae571b10cd8ab1ae5b754764bebffeaac1a`.
  Dependencies: .34.1.2 and .34.1.3.
  Goal: Preserve the comment marker in the Rust, Dart, Julia and Lua regex-slot lexers.
  Acceptance: Preserve bare edges, real slots and invalid-name errors.
  Verification tier: `focused`
  Focused checks: tests/lifecycle/bare-member-comments.json across primary commands and mdBook.
  Canonical trigger: .34.1 public signoff.
  Claim verification: none: Exact language assertions.
  Verification: Tight RED. All six primary commands, format and book pass.
  Commit: `SESSION-STARTUP-READING.34.1.4: keep bare child comments out of regex slot names`.

- ID: `SESSION-STARTUP-READING.34.1.5`
  Status: `done`
  Activation commit: `04ec30c60f8df16bb9680348879e6e8cd575facd`.
  Dependencies: .34.1.4.
  Goal: Preserve Dart and Julia bare selectors.
  Verification tier: `focused`
  Focused checks: Named identity, source, CLI, emission and book.
  Canonical trigger: .34.1 public signoff.
  Claim verification: none: Exact contract assertions.
  Acceptance: Preserve selector identity, diagnostics and AND ownership through native and emitted paths.
  Verification: Raw bare, unchecked slot zero RED. Named, semantic, emission, CLI and book pass.
  Commit: `SESSION-STARTUP-READING.34.1.5: preserve Dart and Julia bare slot selectors`.

- ID: `SESSION-STARTUP-READING.34.1.6`
  Status: `done`
  Activation commit: `9f9fff97c1fcfb90f04fc92f9c43b4961966899f`.
  Dependencies: .34.1.2.
  Goal: Preserve Perl line comments inside attached control bodies.
  Verification tier: `focused`
  Focused checks: Native, emitted and directly affected if/while and switch consumers plus the book.
  Canonical trigger: .34.1 public signoff.
  Claim verification: none: Exact contract assertions.
  Verification: RED then GREEN in four suites, CLI and book.
  Commit: `SESSION-STARTUP-READING.34.1.6: preserve comments in Perl attached control bodies`.

- ID: `SESSION-STARTUP-READING.34.1.7`
  Status: `done`
  Activation commit: `d2e925a4fc0a7634110914442dd616d4b3d1abf9`.
  Dependencies: .34.1.2.
  Goal: Place separators after Perl helper calls followed by comments.
  Acceptance: Preserve helper coordinates. Portability stays with SPEC-LANGUAGE-SELF-CONTAINMENT .1.3.3.0.7.3.
  Verification tier: `focused`
  Focused checks: prove -Iperl t/multiline_helper_pattern_validation.t t/trace_actionir_pipeline.t t/canonical_event_occurrence_order.t, CLI twins and book.
  Canonical trigger: .34.1 public signoff.
  Claim verification: none: Exact language and source assertions.
  Verification: RED then GREEN live and emitted. Book and Phase0 syntax pass.
  Commit: `SESSION-STARTUP-READING.34.1.7: preserve Perl helper separators before comments`.

- ID: `SESSION-STARTUP-READING.34.2`
  Status: `done`
  Activation commit: `9f88514278872196677027a96f9a6b86a8a7a631`.
  Goal: End Perl action comments at lone CR.
  Acceptance: Preserve source frames, payloads, nesting and EOF. See original criteria at 9f8851427.
  Verification tier: `focused`
  Focused checks: prove -Iperl t/actionir_cr_comments.t t/actionir_statement_source_frames.t t/multiline_helper_pattern_validation.t and CLI twins.
  Canonical trigger: .34 signoff.
  Claim verification: none: Exact contract assertions.
  Verification: RED on swallowed return, broken nested closer and split hash quote. GREEN on source frames, live, emitted, CLI and book. Peer differences below.
  Commit: `SESSION-STARTUP-READING.34.2: terminate Perl action comments at standalone CR`.

- ID: `SESSION-STARTUP-READING.34.3`
  Status: `active`
  Goal: P1. Repair action comments. At intake name="ok" # note before LF or CR broke Rust/Lua compilation and Dart/Julia invocation. Comment-free returns ok.
  Acceptance: Preserve boundaries, literals and offsets. Check each primary command.
  Children: .1 Rust, .2 Dart, .3 Julia, .4 Lua. Focused checks pass. Signoff at .34.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.34.3.1`
  Status: `done`
  Activation commit: `4302006536d9c21a48767490b80fea9a760f2645`.
  Goal: Ignore Rust line comments at statement boundaries.
  Resolved: Core regex_statement_boundaries expected x for /x/i after d42199d00. Fixed. Helper modes pass.
  Verification tier: `focused`
  Focused checks: Cargo, CLI and book.
  Canonical trigger: .34 signoff.
  Claim verification: none: Exact assertions.
  Verification: CLI and Cargo RED then GREEN. Native, restored, generated plan, literal, offset and book checks pass.
  Commit: `SESSION-STARTUP-READING.34.3.1: preserve Rust statements around action comments`.

- ID: `SESSION-STARTUP-READING.34.3.2`
  Status: `done`
  Activation commit: `daa99ed5789ad7d7b095e2a096ff5fe74af00ee7`.
  Goal: Repair Dart action comments.
  Fixed: Unclosed -> Top { return(7) ran. Child { rx=/(x)/ became an invalid slot. Replay in parent card.
  Verification tier: `focused`
  Focused checks: Dart, CLI and book.
  Canonical trigger: .34 signoff.
  Claim verification: none: Exact assertions.
  Verification: RED then GREEN. CLI, carriers, spans, malformed blocks, analysis and book pass.
  Commit: `SESSION-STARTUP-READING.34.3.2: preserve Dart action comments and reject unclosed edges`.

- ID: `SESSION-STARTUP-READING.34.3.3`
  Status: `done`
  Activation commit: `97f5808f370ee380316f896615d8e6f838bb8be8`.
  Goal: Repair Julia action comments.
  Fixed: Unclosed edges ran. Bare regex assignments became slots. Quotes lost state across LF. Division borrowed a later slash. Replay in parent card.
  Verification tier: `focused`
  Focused checks: Julia, CLI and book.
  Canonical trigger: .34 signoff.
  Claim verification: none: Exact assertions.
  Verification: RED then GREEN. Compaction removed the checklist heading. Restored evidence here.
  Commit: `SESSION-STARTUP-READING.34.3.3: preserve Julia action comments and literal boundaries`.
  Exact checklist: `5fd53ce31:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .34.3.3.
- ID: `SESSION-STARTUP-READING.34.3.4`
  Status: `done`
  Activation commit: `6db7bd9a7817657968c6345c576ee5a18cbcfa91`.
  Goal: Repair action comments on both Lua variants.
  Verification tier: `focused`
  Focused checks: Both Lua CLIs, parser, runtime and book.
  Canonical trigger: .34 signoff.
  Claim verification: none: Exact assertions.
  Verification: RED then GREEN on both variants.
  Commit: `SESSION-STARTUP-READING.34.3.4: preserve Lua action statements around comments`.
  Exact checklist: `5fd53ce31:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .34.3.4.
- ID: `SESSION-STARTUP-READING.34.4`
  Status: `done`
  Activation commit: `5fd53ce31f26380b42169948073eb5e522a9d3c9`.
  Goal: Match Perl delimiter types and preserve locations.
  Verification tier: `focused`
  Focused checks: Perl validation, Get, helpers and book.
  Canonical trigger: .34 signoff.
  Claim verification: none: Exact assertions.
  Verification: RED then GREEN.
  Commit: `SESSION-STARTUP-READING.34.4: reject mismatched Perl action delimiters`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Get reached bootstrap with return(1)) closing a brace.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Validation.pm counted only depth.
  - [x] **FIX** — Track expected closers across lines.
  - [x] **ADDRESSED (verified)** — prove -Iperl t/action_delimiter_validation.t PASS.
  - [x] **NO REGRESSION** — Helper, quote and CR controls pass.
  - [x] **LOCKSTEP** — Book, Knowledge and roadmap.

- ID: `SESSION-STARTUP-READING.34.5`
  Status: `done`
  Activation commit: `b6f4416df478f161d0132e58a1edc8200778f153`.
  Goal: Correct the Perl CR-pattern regression subject and public quoted-value guidance.
  Reproduce: `t/actionir_cr_comments.t` reports `0` for `pattern live result` and `pattern emitted result`, both expected `1`. The `.11.1` probe observes both failures with `Validation.pm` from `1bc0c93408dbfeae785a0ceedb61e6a78b4d981f` and with the physical-line repair. The parser and emitted program load and their context stays clear.
  Acceptance: Identify the failing operand with `LinkedSpec::Get`, source dumping and comment-free controls. Restore the authored match through native and freshly emitted Perl. Preserve comment boundaries, literal CR, pattern flags, and the quoted-string and host-quote controls.
  Verification tier: `focused`
  Focused checks: Native `LinkedSpec::Get` with `dump_parser_source`, isolated `call_spec_handler_subst`, independently emitted execution and direct Perl regex oracle; CR comment, multiline regex and generated-source Perl suites; `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. This corrects a stale test input and public explanation of the existing string contract.
  Claim verification: none: Exact authored subject, pattern and match assertions.
  Verification: CR-comment and multiline regex suites pass. The quoted-value checks in the generated-source suite pass. Its root-entry assertions fail with the existing .14.4 API behavior and belong to .14.10.
  Commit: `SESSION-STARTUP-READING.34.5: test physical carriage returns in Perl regex subjects`.

  Acceptance Checklist (.34.5):

  - [x] **REPRODUCE / ISSUE** — Native `LinkedSpec::Get` and the emitted handler return `0` for the older test's written escape, where the fixture expects `1`.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `call_spec_handler_subst` and generated source show that the quoted subject contains a backslash and `r` under the string contract. The pattern contains a physical carriage return.
  - [x] **FIX** — Supply a physical carriage return for the matching test. Keep the written escape as a negative control and add a case-insensitive physical pattern.
  - [x] **ADDRESSED (verified)** — Native and independently emitted execution match the direct Perl regex oracle for both subjects, with and without comments.
  - [x] **NO REGRESSION** — `t/actionir_cr_comments.t` PASS, including original quote and comment behavior and the `i` flag with the physical pattern.
  - [x] **LOCKSTEP** — The Perl integration chapter explains the same string rule for a direct helper operand. `bash tools/run_mdbook_local.sh` PASS.

- ID: `SESSION-STARTUP-READING.35`
  Status: `done` / repaired through TYPE-REFERENCE-BOOK.1.2.22
  Goal: Preserve typed boolean literals during dynamic Perl codeblock evaluation.
  Dependencies: TYPE-REFERENCE-BOOK.1.2.22 and diagnosis .3.2.34.
  Acceptance: Preserve dynamic JSON booleans across returned, assigned, nested, argument and contextual literals. Keep numeric, string and null identity.
  Verification: Native, emitted and book pass. Full record: `d87bc450d:docs/tasks/SESSION-STARTUP-READING.04-49.md`.
  Commit: TYPE-REFERENCE-BOOK.1.2.22 - preserve Perl deferred literal kinds and precision.

- ID: `SESSION-STARTUP-READING.36`
  Status: `pending`
  Goal: Reconcile MCP validation-error precedence with its accepted ordering and executable proof.
  Dependencies: `.3`/`.4`/`.5`.
  Children: `.36.1`, `.36.2`, `.36.3`

- ID: `SESSION-STARTUP-READING.36.1`
  Status: `pending`
  Goal: Audit competing MCP validation failures against the current normative order.
  Acceptance: Use ADR 0055 section 6, later decisions, neutral artifacts, and public decoded/stdio controls.
    Cover invalid envelope/id, special initialize, missing/malformed metadata, unsupported version, unknown
    method, and invalid tool arguments in combinations. Measure all six runtimes; preserve independent expected
    outcomes and identify exact source branches and missing fixture coverage before changing an oracle.
    Ask for direction only if current normative authorities cannot resolve an actual conflict.
  Verification: `pending` — `.3.2.38` proves Perl checks unknown methods and unsupported version before full
    metadata validation; six cases agree across decoded and stdio routes despite the documented earlier metadata step.
    .3.3.25 also reads the same method/version-before-full-schema branches in Rust mcp_server.rs;
    ADR 0058 still references ADR 0055 ordering. No fresh six-case Rust execution is claimed.
  Reading update: Julia .1.10 adds six exact decoded/stdio controls (12 assertions), matching the recorded Perl sequence while preserving separate pattern-repair ownership. Replay and source mechanism are in docs/knowledge/perl-mcp-validation-error-order-drift.md.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.36.2`
  Status: `pending`
  Goal: Repair affected MCP dispatch paths with independently justified precedence regressions.
  Dependencies: `.36.1`.
  Acceptance: Decompose affected implementations into bounded owned repair leaves before editing them.
    Preserve the special legacy diagnostic, validated-id handling, silent notifications, error sanitation,
    prepared cancellation/flush cleanup, and native semantic authority. Add mixed-failure neutral and public
    decoded/stdio regressions; run focused direct-dependent proof plus canonical verification for contract changes.
  Verification: `pending`
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.36.3`
  Status: `pending`
  Goal: Close MCP validation-order documentation and recurring proof without drift.
  Dependencies: `.36.2`.
  Acceptance: Reconcile the accepted decision, current book/examples, Knowledge, and exact neutral/runtime
    error-order behavior; render the book and run required six-runtime/contract/canonical proof. Qualify
    historical evidence honestly and close `.36` only after every owned repair and claim agrees.
  Verification: `pending`
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.37`
  Status: `pending`
  Goal: Enforce progressive child resource and diagnostic ceilings with independent cross-runtime proof.
  Dependencies: `.3`/`.4`/`.5`.
  Children: `.37.1`, `.37.2`, `.37.3`

- ID: `SESSION-STARTUP-READING.37.1`
  Status: `pending`
  Goal: Repair progressive effective step and detached-result resource enforcement.
  Acceptance: Reconcile ADR 0080 and the neutral ceiling contract, then census all six runtimes with exact
    boundary controls. Perl currently accepts cost 2 with effective max_steps 1 and returns [1,2,3] with
    max_result_nodes 1. Decompose affected runtime/neutral repairs before editing; independently justify node
    accounting and nested budget inheritance, preserve shared cancellation/deadline/call/depth authority, and
    add adversarial regressions beyond effective-metadata equality. Run required canonical contract proof.
  Verification: `pending` — `.3.2.39` reproduces both cases through the existing Perl private authority;
    the combined authority/carrier suite passes 138 tests and does not establish these enforced boundaries.
  Reading update: Dart .1.15 adds ten private-authority controls in docs/knowledge/dart-progressive-nested-authority-gap.md. Direct cost/result bounds reject, but a nested call runs after the parent callback reports zero remaining steps; widened caller inputs regain extra capability and max_steps/result_nodes 100. Own inherited effective grants and per-child remaining budget, with independent cross-runtime expectations and bounded repair children before implementation.
  Julia reading update: Julia .1.12 adds30 nested and14 direct-limit assertions: direct cost/result caps reject, but nested dispatch runs with parent remaining_steps zero and widened inputs regain extra capability plus100 step/result ceilings. Exact mechanism and replay: docs/knowledge/julia-progressive-authority-boundary-gaps.md; existing .37.1 owns repair decomposition.
  Lua reading update: Lua .1.5 compares unchanged one-step/two-step callback limits on PUC5.5.1 and LuaJIT. A nested callback runs at parent remaining_steps zero; the one-step-left control succeeds and both shared counters charge correctly. dispatch_nested forwards the shared invocation without the parent remaining snapshot. Exact replay and source locations: docs/knowledge/lua-authority-compiled-reading-and-nested-step-gap.md. Existing cross-runtime repair decomposition remains pending.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.37.2`
  Status: `pending`
  Goal: Repair progressive child diagnostic size and source-detail containment.
  Acceptance: Audit exact current authority for callback input visibility versus outward diagnostics and
    define independently justified expectations. Perl preserves a 57-byte child diagnostic, including caller
    source text, with effective max_diagnostic_bytes 8 and source_detail none. Census all six runtimes;
    decompose affected repairs and add bounded UTF-8/source-safe failure regressions. Preserve typed error
    context and view/chain cleanup. Do not silently rewrite the neutral promise to match current behavior.
  Verification: `pending` — `.3.2.39` roots the unbounded raw child-error copy in dispatch and records the
    separate callback-view observation without assuming it alone establishes an exposure defect.
  Reading update: Dart .1.15 confirms the eight-byte diagnostic limit while a raw callback failure retains source prefix owned-pr at detail none. The callback can read its supplied input. Preserve these separate observations and resolve input-versus-outward detail authority; no exposure conclusion is inferred from input access alone. Exact ten-case replay is in docs/knowledge/dart-progressive-nested-authority-gap.md.
  Julia reading update: Julia .1.12 confirms the eight-byte diagnostic cap and supplied-input visibility. Throwing a source string renders with an opening quote before truncation; the exact retained prefix is a quote plus owned-p. Preserve source-detail interpretation as pending; replay is in docs/knowledge/julia-progressive-authority-boundary-gaps.md.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.37.3`
  Status: `pending`
  Goal: Close progressive ceiling documentation and recurring proof after all owned repairs.
  Dependencies: `.37.1`/`.37.2`.
  Acceptance: Reconcile the decision, book, neutral artifact/checker, runtime consumers, and Knowledge
    against actual enforced limits; render the book and run required six-runtime and canonical proof.
    Qualify historical admission evidence and close `.37` only after the boundaries agree.
  Verification: `pending`
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.38`
  Status: `pending`
  Goal: Prevent invalidated recognition tokens from restoring obsolete snapshots.
  Dependencies: `.3`/`.4`/`.5`.
  Children: `.38.1`, `.38.2`

- ID: `SESSION-STARTUP-READING.38.1`
  Status: `pending`
  Goal: Repair post-terminal transaction misuse without changing already committed or later frame state.
  Acceptance: Preserve restore-before-report for live token misuse and permanent invalidation after commit/
    rollback. Audit every token operation and source/invocation/generation path, plus all six runtimes; decompose
    affected repairs before editing. Perl currently restores an obsolete snapshot when a committed or rolled-back
    token is reused from another frame/source. Add independent controls that first advance the owner after
    terminal invalidation, assert exact cursor/boundary/mark preservation on rejection, and preserve diagnostic
    precedence under the accepted contract. Check authored/carrier reachability separately from private-host misuse.
  Verification: `pending` — `.3.2.40` reproduces six private-authority controls: both same-frame cases retain
    current state, while four cross-frame/source cases restore cursor/boundary/marks to the old checkpoint.
    .3.3.27 Rust source comparison finds an early invalidated-status return before snapshot restoration;
    this excludes the exact Perl mechanism in that helper, not the pending behavioral/runtime census.
    Julia .1.19 reads RecognitionTransaction633-648: _restore_and_invalidate! returns immediately for invalidated tokens before changing frame/gap snapshots, likewise excluding the exact Perl helper mechanism. This source comparison does not close the separate all-runtime behavioral or authored/carrier census.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.38.2`
  Status: `pending`
  Goal: Close transaction invalidation claims and recurring proof after the repair.
  Dependencies: `.38.1`.
  Acceptance: Reconcile neutral fixtures, all affected runtime consumers, book/Knowledge, and task history;
    qualify finite historical evidence without claiming an authored token escape from a private API probe.
    Run required six-runtime/canonical proof and render the book before closing `.38`.
  Verification: `pending`
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.39`
  Status: `pending`
  Goal: Preserve the semantic boolean kind through recognition commit.
  Dependencies: `.3`/`.4`/`.5`.
  Acceptance: Reconcile the neutral staged-payload contract and typed primitive authority; census all six
    runtimes and supported carriers with true/false versus numeric one/zero. Perl finish_commit currently
    converts JSON::PP booleans to native numbers. Decompose affected repairs before editing; add type-sensitive
    independent regressions and correct consumer expectations without weakening falsey acceptance. Reconcile
    the book/Knowledge and run required six-runtime/canonical proof. Keep the dynamic-codeblock defect .35 distinct.
  Verification: `pending` — `.3.2.41` runs eight public Get controls: direct true/false serialize as booleans,
    transaction true/false as 1/0; numeric controls agree and every context reports zero errors.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.40`
  Status: `pending`
  Goal: Restore actual parser state when a live recognition transaction unwinds.
  Dependencies: `.3`/`.4`/`.5`.
  Children: `.40.1`, `.40.2`

- ID: `SESSION-STARTUP-READING.40.1`
  Status: `pending`
  Goal: Repair recognition guard unwind synchronization while preserving the original control error.
  Acceptance: Trace private snapshot restoration through actual cursor/boundary/mark/gap state on every abort
    and missing-terminal path. Public exit_now(7) after a successful attempt leaves Perl input at cursor two,
    although the checkpoint was zero; explicit rollback before exit restores zero. Audit all six runtimes,
    decompose affected repairs, and add exact state plus exception-identity regressions. Preserve committed
    state, falsey payloads, recursive mark isolation, and existing gap transaction semantics.
  Verification: `pending` — `.3.2.41` reproduces four public exit controls with exact status seven and no
    runtime-context errors. _finish_guard restores the private authority during leave but does not apply the
    restored snapshot to actual parser registers before discarding the context.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.40.2`
  Status: `pending`
  Goal: Close recognition unwind documentation and recurring proof after repair.
  Dependencies: `.40.1`.
  Acceptance: Reconcile neutral/runtime tests, diagnostic control-error behavior, book/Knowledge, and tracked
    claims against actual parser state; render the book and run required six-runtime/canonical proof.
    Preserve the separate post-terminal obsolete-snapshot defect under .38.
  Verification: `pending`
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.41`
  Status: `pending`
  Goal: Reconcile the completely read mdBook with current executable contracts and prevent the measured claim gaps.
  Dependencies: `.3`/`.4`/`.5`.
  Children: `.41.1`, `.41.2`, `.41.3`, `.41.4`, `.41.5`, `.41.6`, `.41.7`, `.41.8`, `.41.9`
  Acceptance: Preserve dated historical evidence while correcting claims presented as current. Every child
    owns bounded authoring and executable claim checks; split implementation before editing if it exceeds
    one safe slice. Coordinate existing .28/.29/.30 and runtime repair owners without double-closing them.

- ID: `SESSION-STARTUP-READING.41.1`
  Status: `pending`
  Goal: Correct staged parse-job authoring, recursive dispatch, and provider-boundary teaching.
  Acceptance: Reconcile design rationale, pipeline overview, EBNF walkthrough, and backend handoff with
    the current assignment-only parse_job contract and all-six-runtime admission. Qualify the historical
    function-body-v1 limitations; preserve current prohibition of ambient loading/provider lookup and the
    separate unimplemented import model. Coordinate .28.3's introduction repair. Exercise the actual
    contradictory paragraphs and all affected chapter paths through meaningful public-checker mutations;
    exact markers alone must not certify surrounding false current prose. Render and run required public proof.
  Verification: `pending` — .3.2.42 records fully read pages and passing neutral/public controls despite
    explicit current unsupported/future claims; fixed path sets and exact denials explain the gap.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.41.2`
  Status: `pending`
  Goal: Align cursor dispatch, generated routes, and named capture-selector status.
  Acceptance: Reconcile regex/blind-call/generated-handler guides and formal/runtime/backend appendices
    against current rule-local cursor-v2 and admitted named gap capture. Distinguish authored mode policy,
    dispatch-edge matching, public entry, and direct handler execution; remove only false current migration
    claims. Cover affected pages beyond the existing regex link markers and omitted guides. Coordinate .30
    grouped-edge and .27 lifecycle semantics; add independently justified examples, recurrence checks, and render.
    Reconcile rust/README.md subset wording with the unconditional 105-fixture generated classifier,
    retaining its distinction from default canonical execution. Correct ast.rs comments claiming Default
    equals OR+ and Single (&) is choice: rep_min gives 0 versus 1 and is_and includes Single. Preserve
    runtime policy, verify neutral authority, and cover source comments as well as the book prose.
    Correct compiler.rs documentation saying self-recursive edges duplicate parent regexes: the current
    branch and inline tests reuse their existing slots. Qualify its warning/skip commentary against the
    later compiled-slot validator, which rejects missing or out-of-range action targets. Keep standalone
    helper behavior distinct from the complete compilation pipeline; do not change runtime semantics here.
    Correct validation.rs module documentation's obsolete numbered pass reference (check 5 is no longer
    edge-target validation) and incomplete pass inventory against ordinary/traced order; retain strict
    unused-rule behavior and the deliberate default undefined-reference boundary.
    Qualify the ProgressiveDispatchArguments comment in bounded_child_parse_authority.rs that still
    describes a time before static carriers existed; the current host-argument role composes with
    admitted carriers owned by their separate syntax, engine, and generated-source modules.
    Correct engine.rs entry/local-match comments that still describe a rule testing its own regex;
    current selection is over outgoing dispatch patterns, with entry alone independent of that match.
    Include engine test comments claiming top-rule entry and local matches always coincide (chars_5_3_
    entry-start and helpers_5_5_1_match_named); fixture-specific assertions do not establish that identity.
    Preserve the actual first-selected-match fallback and caller match-state restoration boundaries.
    Reconcile runtime lib.rs module prose claiming no code generation with its current source_emitter API;
    preserve the distinction between interpreted host execution and emitted standalone Rust modules.
    Correct engine.rs target-resolver comments at 7892 and rule-label argument comments at 8002 against
    current uniform bare-value reads; these comments must not describe future or always-undef behavior.
    Qualify semantic_index.rs comments that call source-detail queries future work or assign source
    filtering/query to later leaves; the same file now exposes capabilities/query/observation derivation.
    Julia .1.1 additionally identifies julia/README.md lines 474–475 claiming root topology awaits .4.3 despite its admitted top summary. Qualify this current-tense residue with the original milestones intact.
  Verification: `pending` — current guides still describe Julia/Lua v1 adapters and future named selectors;
    the cursor contract's current reader/marker coverage does not enforce those paragraphs.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.41.3`
  Status: `pending`
  Goal: Reconcile semantic API and MCP backend status across descriptor and handoff teaching.
  Acceptance: Replace descriptor-reference future-native-API claims and qualify historical handoff ledger
    snapshots against current all-six semantic/MCP admission. Coordinate .28.4, .36, and semantic repairs .22/.23/.43; do not imply that
    passing admission closes separately owned call projection or error-order defects. Test actual stale
    paragraphs and current backend status claims, retain dated milestones, and render the book.
    Qualify the Rust .10.4.5 twentieth-response claim in public-api/semantic-introspection.md lines
    1354–1357 against exact consumer evidence: eight routes compare typed events; direct derivation
    checks the query digest; independent emitted compilation checks only value/count/positions/first-last
    kinds. Preserve the canonical expected digest without claiming an unexecuted full emitted query.
    Evidence: docs/knowledge/rust-semantic-runtime-observation.md, startup .3.3.61.
    Also distinguish the composed admission consumer's two emitted-labelled helper routes from independent
    compiled modules; its traced wrappers disable text tracing. Evidence: rust-semantic-introspection-admission Knowledge, .3.3.62.
    Julia .1.1 adds julia/README.md lines 169–207, 243–250 and 311–338: separate historical query/runtime/emitted-boundary snapshots from current complete APIs. Seven exact README examples pass while the finite marker/denial checker accepts those surrounding statements. See julia-package-readme-reading Knowledge.
  Verification: `pending` — descriptor reference lines 96–99 contradict current semantic admission while
    existing public marker/denial checks pass; full handoff reading finds mixed historical/current wording.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.41.4`
  Status: `pending`
  Goal: Reconcile gap-capture and typed-source current status without erasing historical measurements.
  Acceptance: Correct descriptor-reference Dart pending and diagnostics Lua dormant claims; reconcile
    capture guide current gap and typed-source counts with canonical owners. Keep the public typed-span
    API exclusion and genuinely historical counts explicit. Extend the gap public inventory beyond its
    omitted descriptor/diagnostic chapters and test the observed false-current claims. Run focused neutral
    plus required public proof, render, and coordinate current typed/gap repair owners.
  Verification: `pending` — current gap 9 complete/0 pending and typed 14 complete/0 pending coexist
    with stale current paragraphs; the exact eight-document gap reader omits two affected chapters.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.41.5`
  Status: `done`
  Activation commit: `5e5abc8adacfc95f79bb95b46951b1d62feb0915`.
  Goal: Correct compiler mode, document-input, and leading-trivia API boundaries.
  Dependencies: `.42` for final combined-option contract claims.
  Intake: `5e5abc8ad:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .41.5.
  Verification tier: `focused`
  Focused checks: Four input controls, direct book example, bootstrap count boundary and rendered book.
  Canonical trigger: Next push boundary.
  Claim verification: none: Exact cursor and count controls.
  Verification: Four public/direct rows, rendered example 8/0, and two-rule count PASS. .42 owns compiler option proof.
  Commit: `SESSION-STARTUP-READING.41.5: explain Perl parser input boundaries`.

- ID: `SESSION-STARTUP-READING.41.6`
  Status: `pending`
  Goal: Resolve remaining lifecycle, helper, authoring, and representation assertions with exact controls.
  Acceptance: Assess the contradictory E/EX/LX ordering tables against family-specific emitted behavior;
    coordinate .27 rather than infer a single global order. Check bare push dispatch, mutation-result
    expressions, num_mod noninteger behavior, zero-progress thresholds, inline comments, fluent child-value
    examples, entry-versus-match captures, and tablegrep precedence statements against existing Knowledge
    and public tools. Check HandlerIR host-code versus language-neutral guidance against adopted decisions.
    These are assessment candidates, not newly established runtime defects. Also correct the confirmed
    stale TOOLBOX section 1 instruction that current Perl must reject bare rule-item blocks: .3.2.42
    public twins and the current standalone contract prove acceptance. Its 15-document reader omits
    TOOLBOX; cover the actual false guidance and controlled variants with the repair. Root any surprise,
    create a bounded repair child before changes, and close each candidate with evidence, public examples, and render.
    Reconcile expr.rs test name parse_shape_literal_rhs_keeps_scalar_assignment_ast_until_target_inference_leaf
    with completed duck-typed assignment and later uniform-binding retirement; retain its AST assertions while
    removing the misleading pending target-inference implication. This is naming debt, not a failed AST check.
    Conformance .1.1 confirms capability_conformance/README.md lines347-348 still calls generic callable-codeblock future, with similar “until” first-class-literal wording at741-742, although current five-backend admission removes that exclusion. The unchanged callable checker passes while checking other required markers and exact denials. Qualify the historical final-codeblock-v3 admission boundary without presenting generic callables as currently future, and test this actual paragraph plus controlled variants; conformance-capability-guide-reading owns exact evidence.
  Verification: `pending` — full-book reading identifies the listed assessment candidates. The additional
    TOOLBOX guidance defect is confirmed at .3.2.44: standalone neutral proof passes 15 documents /
    seven denials / fourteen mutations while omitting that file. No unmeasured runtime failure is claimed.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.41.7`
  Status: `pending`
  Goal: Align public development commands and verification cadence with adopted workflow and locality.
  Acceptance: Coordinate .29 and policy adoption .5 for actual gate-family/default decisions. Correct
    full-CI-per-behavior-change wording to ADR 0073's focused default and canonical boundaries. Ensure
    every copyable project command runs from the repository root with managed data routing; review direct
    Julia/Dart/Cargo examples and retain documented toolchain dependencies. Make existing task ownership
    explicit for small doc fixes. Replace moving capacity/capability-count duplication with canonical
    pointers or qualified dated evidence; cover actual workflow claims and render without inventing policy.
    Integration .8.5 corrects the Rust README requirement using RGX's published Rust1.95 contract and
    converts its Building block to managed root commands. Native consumer/canonical proof uses1.95.0
    on macOS arm64; no earlier compiler or broader platform floor is established. Retain other command
    and verification-cadence repairs here, and recheck the public contract for future releases. Qualify the
    stale 63-case CLI claim against the 66-case authority and replace direct Cargo examples with root-managed commands.
    Replace TOOLBOX section 4.10's two current 68-mutation claims with the canonical MCP transport
    authority or dated evidence: the unchanged September 7 canonical checker reports 76. Preserve
    genuinely historical 68-count milestones and do not infer an optional matrix rerun from that check.
    Julia .1.1 adds exact bare corpus commands in julia/README.md lines 515 and 963; route them through tools/run_julia_project_data.sh. No unmanaged execution or off-volume write was performed or inferred by this reading. Preserve dated counts while repairing copyable current guidance.
    Julia .1.2 completes README reading and adds the same bare-command defect at lines 964–965; both managed help paths pass. See julia-facade-action-model-reading Knowledge.
    Conformance .1.1 adds capability_conformance/README.md lines330-336: current17/85 contradicts the same guide and exact20/100 manifest; its24 semantic-mutation claim contradicts the current19 exclusion mutations. The same prefix also says current72 cursor migration files versus actual74, repeated-action44 mutations versus54, and logical20 documents/13 denials versus19/14; retain explicitly historical milestones while correcting these present-tense mismatches. The unchanged capability checker passes both paragraphs because public validation checks selected markers/denials only. Correct or explicitly date these actual claims and add meaningful recurrence; exact evidence belongs to conformance-capability-guide-reading.
    Conformance .1.2 finishes the guide and adds lines803-804 current-seventeenth wording and896-897 current80/0/0 wording to the same count repair and actual-paragraph recurrence. Preserve the explicitly dated16/80 callable-admission milestone. Reconcile the named-mark paragraph with its different-rule-label fixture and distinguish generated-plan execution from independently compiled emitted source using complete-named-mark-perl-rust-parity; do not infer a fresh runtime failure.
  Verification: `pending` — local-CI prose says full gate for every behavior change and default toolchain
    independence; current canonical gate runs mandatory backend admissions and reports 20 capabilities/100 states.
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.41.8`
  Status: `pending`
  Goal: Close whole-book alignment and recurrence after the bounded repairs.
  Dependencies: `.41.1`–`.41.7`; related `.28`/`.30` repairs.
  Acceptance: Reconcile all 50 baseline book paths and intervening changes with code, roadmap, task owners,
    decisions, examples, and actual checker coverage. Preserve historical counts as dated observations.
    Render and inspect the book, run exact public/cross-runtime and canonical proof, and close .41 only
    when every child and every confirmed public claim defect has its completed repair evidence.
  Verification: `pending`
  Commit: `pending`
  Additional dependency (Julia .1.34): .41.9 owns the measured mdBook search-index warning; whole-book closure includes its bounded repair and search-usability proof.

- ID: `SESSION-STARTUP-READING.41.9`
  Status: `pending`
  Goal: Resolve measured mdBook search-index growth while preserving useful public search and complete documentation.
  Dependencies: `.3`/`.4`/`.5`; coordinate .41.8 and existing document-containment owners.
  Evidence: Julia .1.34 book build succeeds but warns at10001369 decoded search bytes;913 section records,7830230 inverted-index bytes and2109423 document-store bytes. Largest bodies include Project Status Ongoing91038 and Documentation pressure containment76931 bytes. No search latency or functional failure is yet measured.
  Acceptance: Establish representative query correctness, payload/transfer and browser parse/search measurements using repository-local artifacts. Decompose before implementation if needed; select a bounded content/search strategy that preserves navigable historical evidence and current teaching. Verify relevant queries and rendered links, document before/after measurements and recurrence ownership, and run the warranted canonical boundary for any public/configuration/mechanical change. Do not merely suppress the warning or infer a speedup from bytes alone.
  Knowledge: docs/knowledge/julia-contract-consumer-reading.md contains dated measurement and replay.
  Verification: `pending`
  Commit: `pending`

- ID: `SESSION-STARTUP-READING.42`
  Status: `done`
  Activation commit: `b50bed512330c2120b9ecd3bc2900b224d1a00b2`.
  Goal: Preserve successful mode-only compilation when return_descriptor is also requested.
  Dependencies: `.3`/`.4`/`.5`.
  Intake: `b50bed512:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .42, preserves acceptance and prior evidence.
  Verification tier: `focused`
  Focused checks: Both public option matrices, isolated diagnostics, existing owner checks and rendered book.
  Canonical trigger: .41.5 related API verification and next push boundary.
  Claim verification: none: Exact result, source and trace assertions.
  Verification: `5e5abc8ad:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .42. RED16, 205 assertions and book PASS.
  Commit: `SESSION-STARTUP-READING.42: honor Perl compiler mode precedence`.

- ID: `SESSION-STARTUP-READING.43`
  Status: `active`
  Goal: Preserve explicit and normalized lifecycle members in semantic introspection.
  Dependencies: `.3`/`.4`/`.5`.
  Children: .43.1 header blocks, .43.2 exact braced spans, .43.3 fluent and marker-only parity, .43.4 adjacent edge sources.
  Intake: `1688c790e:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .43.
  Verification: All implementation leaves pass focused checks. .22.3 retains composed proof.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.43.1`
  Status: `done`
  Activation commit: `1688c790e64a8331463c1595720ae26e550c92f5`.
  Goal: Capture explicit lifecycle members in Perl rule-header tails.
  Acceptance: Preserve authored member offsets, rule header spans, multiline nesting, and surrounding members.
  Verification tier: `focused`
  Focused checks: Native static and query suites, exact lifecycle spans and rendered book.
  Canonical trigger: .22.3 composed semantic proof and next push boundary.
  Claim verification: none: Exact record and span assertions.
  Verification: `faf90c6c7:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .43.1. RED8, then 40 new assertions and 18 groups PASS.
  Commit: `SESSION-STARTUP-READING.43.1: retain explicit inline lifecycle records`.
- ID: `SESSION-STARTUP-READING.43.2`
  Status: `done`
  Activation commit: `faf90c6c7fe70a4ff8aa006938491fe0d82135ea`.
  Goal: Project explicit and bare Perl lifecycle blocks from exact parsed member spans.
  Acceptance: Keep authored braces, repeated order, comments and other owners distinct. Test mode/regex successors, nested braces and exact offsets.
  Verification tier: `focused`
  Focused checks: Perl static, query and standalone suites plus exact mdBook snippets and render.
  Canonical trigger: .22.3 composed semantic proof and next push boundary.
  Claim verification: none: Exact authored records and offsets.
  Verification: `c708438c9:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .43.2. RED8, 105 assertions and 25 groups PASS.
  Commit: `SESSION-STARTUP-READING.43.2: project parsed lifecycle block spans`.
- ID: `SESSION-STARTUP-READING.43.3`
  Status: `done`
  Activation commit: `c708438c9736312f196a58b4c1cc890b491e5e27`.
  Goal: Project fluent lifecycle and marker-only members from parsed token boundaries.
  Verification tier: `focused`
  Focused checks: Native static, query and standalone lifecycle suites, exact book example and render.
  Canonical trigger: .22.3 and next push boundary.
  Claim verification: none: Exact spans, markers and shapes.
  Verification: `1287a5538:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .43.3. RED21, 170 assertions and 25 groups PASS.
  Commit: `SESSION-STARTUP-READING.43.3: report fluent and marker-only lifecycle members`.
- ID: `SESSION-STARTUP-READING.43.4`
  Status: `done`
  Activation commit: `1287a5538fd036f43966d066c8477a5a6099fda5`.
  Goal: Keep lifecycle lines out of Perl edge source attribution.
  Verification tier: `focused`
  Focused checks: Native Perl static, query and call suites, exact book example and render.
  Canonical trigger: .22.3 and next push boundary.
  Claim verification: none: Exact edge and action call source assertions.
  Verification: RED22, then 63 adjacent edge assertions and 25 groups PASS. Book example exact.
  Commit: `SESSION-STARTUP-READING.43.4: retain edge sources beside lifecycle members`.
  Exact checklist: `430200653:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .43.4.

- ID: `SESSION-STARTUP-READING.44`
  Status: `active`
  Goal: Make recursive staged-marker identity safe across retired host-address reuse.
  Dependencies: `.3`/`.4`/`.5`.
  Intake: `f317a7f13:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .44. Exact deferred and modeled evidence is in the marker identity card.
  Acceptance: Preserve live marker identity, typed lineage, order, stitch policies, resources and carrier state. Distinguish modeled reuse from observed native behavior.
  Verification: Perl implementation passes focused checks. .44.2 retains composed proof.
  Children: .44.1 Perl identity lifetime, .44.2 peer census and composed proof.
  Commit: `pending`
- ID: `SESSION-STARTUP-READING.44.1`
  Status: `done`
  Activation commit: `f317a7f137f9239d64ff53a1da390bdc76f63233`.
  Goal: Make Perl's processed-marker and recursive lineage lifetimes safe.
  Verification tier: `focused`
  Focused checks: Modeled public replay, Perl staged and diagnostic suites and rendered book.
  Canonical trigger: .44.2 composed proof and next push boundary.
  Claim verification: none: Exact fixed-fixture outcomes and resource counts.
  Verification: RED5, public modeled 3 to 24 callbacks, 184 focused groups PASS. Native address reuse unobserved.
  Commit: `SESSION-STARTUP-READING.44.1: preserve live recursive staged marker identities`.
  Exact checklist: `87c6c4619:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .44.1.
- ID: `SESSION-STARTUP-READING.44.2`
  Status: `pending`
  Goal: Census peer staged identity owners and close composed carrier verification.
  Acceptance: Reverify peer and carrier execution at the canonical boundary. Initial source census finds next-depth queues on Rust, Dart, Julia and Lua. No execution proof claimed.

- ID: `SESSION-STARTUP-READING.45`
  Status: `done`
  Goal: Reject malformed Rust rule code instead of accepting a warning and dropping the block.
  Dependencies: ADR0123 targeted reading supersedes the blanket startup gate; .83.1 contract checkpoint commits first.
  Children: `.45.1`, `.45.2`, `.45.3`.
  Acceptance: Precisely reject malformed rule code across carriers and keep valid syntax and function-body errors. Full acceptance: `5c2dcdfc7:docs/tasks/SESSION-STARTUP-READING.04-49.md`.
  September22 recurrence: The .83.1 LX prototype warned, then compiled after dropping the invalid body. Full reproduction and prototype repair: `5c2dcdfc7:docs/tasks/SESSION-STARTUP-READING.04-49.md`.
  Verification: Component, carriers and canonical pass. Full record: `2d524652c:docs/tasks/SESSION-STARTUP-READING.04-49.md`.
  Commit: `SESSION-STARTUP-READING.45.3 - close Rust rule-code rejection repair`

- ID: `SESSION-STARTUP-READING.45.1`
  Status: `done`
  Activation commit: `349bde2b1f349e589c13ac19649147b3dbbc9e9b`.
  Verification tier: `focused`
  Focused checks: Malformed/valid lifecycle and edge RED/GREEN tests, exact public CLI failure controls, complete Rust core/runtime component gate and shipped/corpus compatibility, plus the committed quoted-LF manifest on the rebuilt Rust primary command; Knowledge/memory/history/book/diff and registered doctrines.
  Canonical trigger: Bounded compiler bug correction; no admitted schema or syntax change. Carrier verification .45.2 and designated canonical/public closeout .45.3 remain separate. Escalate if the component gate exposes unresolved cross-cutting uncertainty.
  Goal: Make Rust rule-code parse errors reject compilation through the shared compiler boundary.
  Dependencies: Clean .83.1 and `docs/knowledge/rust-rule-code-rejection-routes.md`.
  Acceptance: Attribute malformed lifecycle and edge blocks to their source context. Preserve valid values, stderr and shipped/corpus behavior.
  Verification: Native, component, CLI and quoted-LF checks pass. Exact RED/GREEN and counts: `fc8569532:docs/tasks/SESSION-STARTUP-READING.04-49.md`.
  Commit: `SESSION-STARTUP-READING.45.1 - reject malformed Rust rule code`

  Exact checklist: `daa99ed57:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .45.1.

- ID: `SESSION-STARTUP-READING.45.2`
  Status: `done`
  Activation commit: `10893fb714242c13636b4f453635aa459896825a`.
  Verification tier: `focused`
  Focused checks: Fresh source/AST reconstruction, ordinary/traced compilation, public loader and artifact-boundary regressions with valid execution controls; Rust formatting and the changed test target, plus relevant book/Knowledge/memory/history/public/diff checks and normal doctrines. Reuse .45.1's complete Rust compatibility proof only for unchanged production code.
  Canonical trigger: This leaf adds bounded route verification for the compiler correction at 10893fb71 without changing syntax, schemas or production execution. The designated canonical repair closeout remains .45.3; broaden proof if a newly reproduced production defect requires a repair.
  Goal: Verify malformed-code rejection across supported Rust compilation and artifact creation routes.
  Dependencies: .45.1 committed with clean handoff.
  Acceptance: Reject malformed code at public compilation and artifact boundaries while preserving valid round trips.
  Verification: Four route tests pass; fresh direct/traced value 42, compatibility [42]. Exact rejections and component proof: `6e66704d9:docs/tasks/SESSION-STARTUP-READING.04-49.md`.
  Commit: `SESSION-STARTUP-READING.45.2 - verify Rust rule-code rejection routes`
  Artifact boundary: Rebuild warning/drop artifacts from source.
- ID: `SESSION-STARTUP-READING.45.3`
  Status: `done`
  Activation commit: `30c1ddeeaf22d04dfc11f875636dd7320392cd23`.
  Verification tier: `canonical`
  Focused checks: Retain .45.1 complete Rust component/native proof and .45.2 source/carrier/generated execution proof for unchanged code; align public and durable status, render book, refresh Knowledge, check memory/history/diff and run all doctrines.
  Canonical trigger: Designated parent closeout requires the exact staged-candidate tools/run_ci_local.sh receipt before commit. No optional backend rerun is needed for this documentation-only closeout; the preceding Rust component and carrier proof remains separate and exact.
  Goal: Close the verified Rust compiler rejection repair and resume strict-document implementation.
  Dependencies: .45.1/.45.2 clean handoffs.
  Acceptance: Align public compile-error guidance and close the verified rule-block scope.
  Verification: Component, carriers and canonical closeout pass. Full proof: `3d3342b73:docs/tasks/SESSION-STARTUP-READING.04-49.md`.
  Commit: `SESSION-STARTUP-READING.45.3 - close Rust rule-code rejection repair`
- ID: `SESSION-STARTUP-READING.46`
  Status: `done`
  Goal: Make Rust malformed-expression diagnostics safe at every UTF-8 boundary.
  Dependencies: Clean 92f58b56c document admission; .45 compiler rejection. ADR0123 supersedes the historical blanket .3/.4/.5 reading prerequisite.
  Verification tier: `focused`
  Focused checks: Direct CodeBlock UTF-8 boundary RED/GREEN; core library and rule-code rejection tests; public compiler/traced/loader/semantic routes and native CLI controls; Rust formatting, book, Knowledge, memory, histories, doctrines and diff hygiene.
  Canonical trigger: none — bounded Rust diagnostic repair; no public contract, dependency, generated format or gate change.
  Acceptance: Preserve scalar positions and compiler propagation while bounding malformed UTF-8 diagnostic excerpts.
  Verification: Core and native checks pass. Full RED/GREEN and timeout limits: `5c2dcdfc7:docs/tasks/SESSION-STARTUP-READING.04-49.md`.
  Commit: `SESSION-STARTUP-READING.46 - preserve UTF-8 diagnostic boundaries`
  Exact checklist: `97f5808f3:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .46.
- ID: `SESSION-STARTUP-READING.47`
  Status: `done`
  Goal: Align empty mutation arguments and preserve authored source through the Rust parser/compiler pipeline.
  Children: `SESSION-STARTUP-READING.47.1`, `SESSION-STARTUP-READING.47.2`, `SESSION-STARTUP-READING.47.3`
  Decision: Split after the CRLF retention failure. Full decision in `2c57256bd:docs/tasks/SESSION-STARTUP-READING.04-49.md`.
- ID: `SESSION-STARTUP-READING.47.1`
  Status: `done`
  Goal: Align Rust parser and compiled validation for whitespace-only mutation argument lists.
  Dependencies: Clean f7e940254 UTF-8 diagnostic repair; .45 compiler rejection. ADR0123 supersedes the old blanket .3/.4/.5 reading gate.
  Verification tier: `focused`
  Focused checks: Public CLI/Core RED/GREEN; exact source/scalar-span retention and nonempty/forged-argument rejection; native/serde/generated-plan/emitted Rust mutation routes; unchanged neutral mutation checker; direct core/runtime regressions, book, Knowledge, memory, histories, doctrines and diff.
  Canonical trigger: Parent .47.3 runs canonical closeout after .47.1/.47.2; this focused leaf preserves frozen authority and format.
  Acceptance: Accept empty arguments with exact action source and spans. Preserve rejection for nonempty and forged inputs.
  Verification: Values and source spans agree across carriers. Rust component and negative tests pass. Exact RED/GREEN and counts: `e748022e3:docs/tasks/SESSION-STARTUP-READING.04-49.md`.
  Commit: `SESSION-STARTUP-READING.47.1 - accept empty mutation argument whitespace`
  Exact checklist: `6db7bd9a7:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .47.1.

- ID: `SESSION-STARTUP-READING.47.2`
  Status: `done`
  Goal: Preserve accepted multiline Rust action source and coordinates during outer block collection.
  Dependencies: Clean .47.1 validator repair.
  Verification tier: `focused`
  Focused checks: Public parse_spec/source-AST LF/CRLF, blank lines, indentation and Unicode; lifecycle/edge/header collection and remainders; Rust component, mutation and source-carrier proof; book, Knowledge, memory, histories, doctrines and diff.
  Canonical trigger: Parent .47.3 closeout; escalate this leaf if repair uncovers broader contract uncertainty.
  Acceptance: Preserve exact accepted block interiors, scalar positions and compact-header strings. Full acceptance: `2c57256bd:docs/tasks/SESSION-STARTUP-READING.04-49.md`.
  Verification: Rust source, carriers and component pass. Full proof: `0a47b6c0d:docs/tasks/SESSION-STARTUP-READING.04-49.md`.
  Commit: `SESSION-STARTUP-READING.47.2 - retain Rust action source through outer parsing`
  Exact checklist: `6db7bd9a7:docs/tasks/SESSION-STARTUP-READING.04-49.md`, .47.2.
- ID: `SESSION-STARTUP-READING.47.3`
  Status: `done`
  Goal: Close the verified mutation-argument/source-fidelity repair and resume .49.
  Dependencies: Clean .47.1/.47.2 repairs.
  Verification tier: `canonical`
  Focused checks: Reconcile exact native/source/carrier proofs and immutable neutral authority; update all live/public pointers, render book and run memory/history/Knowledge/doctrines/diff checks.
  Canonical trigger: Designated parent closeout requires exact staged-candidate tools/run_ci_local.sh receipt before commit. Retain preceding Rust component proof; optional backend matrices are not selected for this documentation-only closeout.
  Acceptance: Close only verified argument and source-fidelity scope; preserve .49 and .52-.54/.58-.59 ownership and record canonical receipt evidence.
  Verification: .47.1 validator and .47.2 source proofs pass; .47.3 binds canonical proof. Exact prior verification: `51fb17ced:docs/tasks/SESSION-STARTUP-READING.04-49.md`.
  Commit: `SESSION-STARTUP-READING.47.3 - close Rust mutation argument and source repairs`

- ID: `SESSION-STARTUP-READING.49`
  Status: `done`
  Goal: Preserve Rust statement boundaries after unflagged regex literals.
  Dependencies: Clean .47 closeout; .45 error propagation is repaired. ADR0123 supersedes the blanket reading prerequisite.
  Verification tier: `focused`
  Focused checks: Public CLI/Core RED/GREEN; regex flags, LF/CRLF and statement boundaries; exact source/AST, native/serde/generated/emitted routes; relevant Rust core/runtime compatibility, Perl public oracle, book, Knowledge, memory, histories, doctrines and diff.
  Canonical trigger: Ordinary bounded parser repair retains existing regex semantics and formats; no new canonical boundary before a milestone or push.
  Acceptance: Keep regex flags adjacent to the slash and preserve following statement separators, source and spans across carriers. Retain malformed-block rejection from .45.
  Pre-.45: Three controls return seven; unflagged regex/newline returns null with a warning.
  Current proof: Core, runtime, native and Perl controls pass. .86 owns symbol calls and .27 owns no-edge Perl. Exact counts, binary and recipe: `3d9f0af53:docs/tasks/SESSION-STARTUP-READING.04-49.md`.
  Commit: `SESSION-STARTUP-READING.49 - preserve regex statement boundaries`.
  - [x] **REPRODUCE / ISSUE** — CLI trace and Get isolate Rust-only newline failures.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Regex flag scan consumes newline and identifier.
  - [x] **FIX** — Keep the flag scan adjacent to the slash.
  - [x] **ADDRESSED (verified)** — Statements, source and carrier values agree.
  - [x] **NO REGRESSION** — Rust controls pass; separate defects remain owned.
  - [x] **LOCKSTEP** — Book and Knowledge aligned. Full checklist: `2c57256bd:docs/tasks/SESSION-STARTUP-READING.04-49.md`.

### Forward reading and confirmed findings preserved by `.31`
The exact `.3.2.21` canonical candidate stayed frozen while read-only preparation continued. This intake
preserves that preparation before its queued reading checkpoints are committed. It grants no runtime repair,
policy adoption, public-book change, or codebase-wide signoff. The existing `.3.2.22`–`.3.2.54` owners still
require their individual comprehension/Knowledge/live-document checkpoints and commits; none is bulk-closed.
#### Exact forward Perl reading
`.31` completed read-only coverage of 89 baseline Perl entries at `baeb984e36a94a15951cd23d4c52def5064cdaca`.
Exact per-checkpoint chunks, encoding observations and digests remain in
`abf5d76f75bf:docs/tasks/SESSION-STARTUP-READING.04-49.md` under this heading.
#### Confirmed runtime and tooling findings
- `.17`: Six public Get parsers were each compiled once with proper runtime context and run against isolated
  empty/populated host slots. Wrong-kind count/first/last changed from 0/null/null to 2/first/last;
  count_keys/sorted_keys/has_key changed from 0/[]/0 to 1/[k]/1. Context errors stayed null and local seeds
  were restored. MethodLowering's array fallback around 5793–5860 and hash/view/member paths around 6115–6400
  use helper-looking names as host slot candidates before enforcing the evaluated value kind.
- `.18`: A quoted value containing set(counter, 2) is rewritten even without an executable set call, and
  contributes a false ASSIGN event. Toolbox output localizes the unmasked PrimitivePipelineRules matcher
  (132–150), raw RewritePipeline replacement, and independent CanonicalEvents search (249–267). Lexical repair
  and canonical-event repair are separately owned; source data must remain source data.
- `.19`: Direct receiver assignment inside map_leaves! hits the typed guard; public Get returns a runtime_handler
  failure with null result and a retained typed detail object. A dynamic codeblock
  assignment bypasses it: the traversal can produce [a:X,a:X] or return a detached shadow with a changed
  tree while the original path remains unchanged. CodeblockRuntime's write_binding/eval-assignment paths
  (96/238) bypass the resolved guard enforced by BindingRuntime (76/96). Parameter shadowing remains
  distinct from nonparameter writes; no arbitrary caller-capture feature is authorized.
- `.20`: num_add on the string containing U+0661 and 1 returns 1 with a host warning in Perl; the neutral
  Python oracle returns 2. Mixed ASCII 1 plus U+0662 yields 2 with a warning versus the model's 13.
  Numeric's Unicode \d acceptance followed by host 0+ conversion (23–25) explains truncation. The intended
  digit language must be resolved from authority; this intake does not assume that ASCII rejection is correct.
- `.21`: Quoted transaction-token text is falsely diagnosed as escape. Separately, warming the compiler
  with token ticket before compiling a bare tx escape makes the latter accept with INVALIDATED/error-null
  state; a fresh bare tx case rejects. RecognitionTransactionPolicy 186–190 interpolates a token name into
  a /o regex, caching the first name. No runtime escape of active authority was demonstrated.
- `.22`: Exact initial platform and I-block controls remain in `5912eec434a9:docs/tasks/SESSION-STARTUP-READING.04-49.md` under this heading. .22.1 records the current six-route replay.
- `.23`: Get correctly rejects recognition_token_escape, but static semantic projection fabricates
  dependency_target_missing with a blank target and an uninitialized warning. A genuine missing-rule
  control is correct. SemanticStaticProjection's unconditional dependency-failure path (314 onward; 402/416/418)
  loses the actual failure class; it must preserve evidence or use an honest fallback.
- `.24`: A seeded $@ survives quiet trace and plain detail. A successful lazy detail callback replaces it
  with an empty value; a throwing callback replaces it with its own error. Trace 398–439, especially the
  unlocalized eval at 423, is the cause. Exception identity, nested trace, and parser context are repair criteria.
- `.25`: gdcheck marks equal -100 values as below tolerance and -100 to -95 as above at tolerance 10;
  positive twins are unmarked. Its signed margin reverses the interval. Adding/removing two duplicate-key
  rows processes only index zero. DEFAULT with zero or two patterns is accepted because length(@EVAL)
  measures the count's decimal digit length rather than requiring one element.
- `.26`: Earlier argv-list evidence remains in `2dfbd59a3:docs/tasks/SESSION-STARTUP-READING.04-49.md` under this heading.
- `.27`: The existing perl-lifecycle-final-value-e-drift card and ADR 0020 were read before probing.
  Top's no-edge /x/ with E return(match_text()) gives Perl 0 and Julia "x", including Julia trace.
  Explicit self-edge return controls produce "x" on both. Perl's no-edge E constant gives 0; its I constant
  works; E after edge assignment gives null. Full generated source omits regex/E handling: the default
  HandlerVariantEmitter builder (100–115) returns undef without action code, while SpecEntry passes E code
  without a usable handler (143–186/287–295). Julia's mode execution keeps its own regex. Reconcile intent;
  do not infer that Julia is wrong or erase the existing accurately scoped Perl caveat.
- `.29`: An extracted copy of the actual diagnostic gate predicate was executed on eight lexical path
  controls, without changing the index. Perl/Rust/t/tools paths are governed; Dart/Julia/Lua/tests peers are
  excluded by scripts/check_diagnosis_evidence.sh 21–29. These are path-classification controls, not file
  existence claims or full staged-hook proof. The existing evidence-shape-only limitation remains explicit.
- `.30`: Public Get and complete generated-source inspection show the book's grouped edge returns
  {kind:token,text:null} for both bare and quoted alternatives. Explicit per-edge retv=call(target) returns
  bare-child/quoted-child; a shared match_text block returns the corresponding raw text. All contexts are
  error-free. HandlerVariantEmitter's action dispatcher (489–519) emits authored blocks and does not
  synthesize the missing child call. The documentation fix must preserve that semantic boundary.
#### Measured public-checker gaps
- .28.1–.28.4 own the measured truth, hash-selector, parse_job and status gaps. Exact prior measurements are under this heading in `f54a73bcf62e:docs/tasks/SESSION-STARTUP-READING.04-49.md`.
- `.28.5`: Helper Catalog 298/313 says definedness is condition-only despite its own current expression
  support note. Four true and four false returned/nested-with controls all compile/run without error;
  Perl represents those observed results as 1 and empty string. MethodLowering 4114/4116 emits defined/
  !defined for values, while FlowExpr 474–487 handles conditions. The catalog's cat entry says undef
  fragments become empty text, but cat("a",undef,"b") and its array twin return null, whereas the empty-string
  twin returns "ab". Full emitted once-only part-list/null-guard code and MethodLowering 5330 onward agree
  with the existing scalar-to-text contract. No portable return-encoding promise follows from these Perl probes.
- `.28.6`: Helper Catalog near 1281 claims exit_now terminates the parser process. The host demonstrably
  continues after catching LinkedSpec::RuntimeExitNow with kind runtime_exit_now, rule Top, status 2;
  context error stays null and the following return is not executed. RuntimeDiagnosticOutput 180–191
  constructs, marks, and throws the typed object. The actual diagnostic checker passes 3 helpers / 11
  render rows / 6 scenarios / 8 complete / 20 mutations; its catalog markers and single old-suffix denial
  do not cover the false process-exit paragraph (190–310/639–649).
#### Supporting book and tool reading
The supporting book and tool reading remains credited only at its recorded scope.
Exact path and range evidence is retained in `df88ef856769:docs/tasks/SESSION-STARTUP-READING.04-49.md`
under this heading.
#### Resolved questions and remaining ownership
The variadic and explain questions are resolved. Plugin census follow-up is owned by .3.2.53 and lifecycle debt by ADR 0020.
Exact evidence is retained in `330e0dd70198:docs/tasks/SESSION-STARTUP-READING.04-49.md` under this heading.
#### Supplied-policy comparison evidence
September donor comparisons were read-only and preserve their scope under .5.
Exact donor revisions, digests and rechecks are retained in `a3c3a8d6bb14:docs/tasks/SESSION-STARTUP-READING.04-49.md`
under this heading.
#### Remaining reading preparation
Read-only lane drafts remain preparation. Each queued leaf still owns its reading and evidence.
Exact draft coverage and local selectors remain in `b38a4f7d7a99:docs/tasks/SESSION-STARTUP-READING.04-49.md`
under this heading.
#### Preceding canonical completion
.3.2.21 completed mandatory CI and receipt promotion at `17d3e9191184`. Optional matrices were unset.
Exact evidence is retained in `330e0dd70198:docs/tasks/SESSION-STARTUP-READING.04-49.md` under this heading.
