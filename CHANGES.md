# CHANGES

This stable path is the bounded current change hot shard. Exact accepted history through atomic 178/300 is
immutable and repository-local; new accepted slices are prepended here as complete `## ` records.

- Current limit: 512 lines / 65,536 bytes; warn at 80%, roll at 90%, and retain at most 50% after rollover.
- History manifest: [`docs/history/changes/manifest.jsonl`](docs/history/changes/manifest.jsonl)
- Read all archived history: `perl tools/read_document_history.pl --surface change_history --all`
- Search archived history: `perl tools/read_document_history.pl --surface change_history --grep '<literal>'`
- Check rollover pressure: `perl tools/roll_document_history.pl --surface change_history --check`
- Apply required rollover: `perl tools/roll_document_history.pl --surface change_history --apply`

The stale task-tree artifact2 reference was corrected after preserving whole publication2 and its actual readonly0; canonical verification was deliberately superseded143. Publication3 and artifact4 bind the corrected candidate; prior outputs stay frozen.

## 2026-12-04 — return numeric Perl array reducer selections

Perl min, max and odd median convert selected numeric text to a number.
Integral results work directly as Array indexes. Selected Booleans retain their kind.

## 2026-12-04 — retire superseded review book renders

The daily cleanup removed verified idle renders. The book displays the dated
cleanup record from its maintained source.

## 2026-12-04 — isolate Perl scalar Array helper inputs

Perl Array helpers no longer read host arrays when given numeric or string
scalars. Normal Array inputs retain their values and call behavior.

## 2026-12-04 — preserve Perl numeric array constructor values

`array(3)` constructs `[3]` in Perl, including when a helper consumes it.
Typed number emission keeps zero-padded numeric literals decimal.

## 2026-12-04 — retain Lua statement-control diagnostic fields

Lua runtime diagnostics carry the code, reason, control keyword, and action
kind when malformed statement control rejects execution.

## 2026-12-04 — verify complete Lua harray members

LUA-STARTUP-READING.2.6.2 verifies the former member omissions, exact source
spans, and nested harray results across the supported Lua routes. The book
shows a complete nested harray through generated execution.

## 2026-12-04 — verify complete Lua quoted literals

LUA-STARTUP-READING.2.5.2 verifies malformed quoted values through compilation,
JSON reconstruction, and generated module loading. Valid single- and
double-quoted values agree on both Lua runtimes. The book includes a runnable
generated example.

## 2026-12-04 — verify the Lua diagnostic sink example

LUA-STARTUP-READING.2.4.2 independently verifies the exact documented example,
including the typed event, the parse value, and quiet output streams.
The historical audit and the staged-diagnostic guard share the reviewed Lua
fixture lineage while preserving their original source checks.

## 2026-12-04 — date Lua progressive span-dispatch guidance

LUA-STARTUP-READING.2.1.25 dates the dual-Lua admission and later public
milestones, and distinguishes shared step deductions from the open ceiling case.

## 2026-12-03 — align Lua write vivification guidance

LUA-STARTUP-READING.2.1.24 dates portable admission and records the post-failure
binding checks added under `.2.35.1`.

## 2026-12-03 — date Lua typed-source consumer admission

LUA-STARTUP-READING.2.1.23 dates the former dormant consumer's admission and
gives current verification commands for both Lua runtimes.

## 2026-12-03 — date Lua admission and alias guidance

LUA-STARTUP-READING.2.1.22 records the completed semantic and typed-source
rollouts and preserves the earlier admission and alias milestones.

## 2026-12-03 — retire superseded Lua review book renders

REPO-HYGIENE.29 removes 18 verified idle renders and updates the daily cleanup
record and the book's cleanup guidance.

## 2026-12-03 — align Lua semantic source and derivation guidance

LUA-STARTUP-READING.2.1.21 dates source and static projection milestones and
records the corrected missing-observation fixtures.

## 2026-12-03 — align Lua observation callback guidance

LUA-STARTUP-READING.2.1.20 documents callback error values on the admitted Lua
runtimes and dates the original observation rollout.

## 2026-12-03 — date Lua semantic projection and query guidance

LUA-STARTUP-READING.2.1.19 dates private projection proofs and links the
admitted Lua query and observation surface.

## 2026-12-03 — align Lua mutation and numeric guidance

LUA-STARTUP-READING.2.1.18 distinguishes helper and indexed-write errors and
dates Lua numeric and statement-control proofs.

## 2026-12-03 — align Lua capture and helper guidance

LUA-STARTUP-READING.2.1.17 dates capture and regex helper milestones and
documents Lua's shared tree dispatcher and compatible reduction continuations.

## 2026-12-03 — align Lua matching and trace guidance

LUA-STARTUP-READING.2.1.16 documents the repaired regex diagnostics,
current root-selection errors, and admitted full-pipeline tracing.

## 2026-12-03 — align Lua callable and emitter guidance

LUA-STARTUP-READING.2.1.15 dates callable and generated-source admission
and adds a worked fixed-arity and variadic emitted example.

## 2026-12-03 — align Lua validation and argument guidance

LUA-STARTUP-READING.2.1.14 documents zero-rule rejection, the shared action
name inventory, and nested argument array validation.

## 2026-12-03 — date Lua CLI and corpus guidance

LUA-STARTUP-READING.2.1.13 dates Lua CLI admission, describing the
implemented pipeline and the current corpus cursor expectations.

## 2026-12-03 — distinguish Lua descriptor source identity

LUA-STARTUP-READING.2.1.12 explains why a loaded regex slot can retain a
different logical source ID and dates the cursor and root admission milestones.

## 2026-12-03 — date Lua observation and root selection rollout

LUA-STARTUP-READING.2.1.11 dates observation milestones and documents current
generated-v2 root selection and the completed recurring and public checks.

## 2026-12-03 — align Lua span and recognition proof guidance

LUA-STARTUP-READING.2.1.10 records the completed span rollout, dates original
recognition admission counts, and names the three repository-routed Lua modules.

## 2026-12-03 — date Lua MCP implementation and admission

LUA-STARTUP-READING.2.1.9 dates the Lua MCP plan and original admission. The book
and knowledge cards describe the completed rollout and the shared dual-runtime consumer.

## 2026-12-03 — date completed Lua gap capture rollout

LUA-STARTUP-READING.2.1.8 dates private Lua admission and identifies the completed
recurring and public gap-capture rollout.

## 2026-12-03 — align Lua function and callable guidance

LUA-STARTUP-READING.2.1.7 dates historical function milestones and documents
detached projection, current descriptors and emitted callable execution.

## 2026-12-03 — date completed Lua Unicode planning

LUA-STARTUP-READING.2.1.6 preserves Unicode and fluent proof and points readers
to the subsequent admitted Lua semantic implementation.

## 2026-12-03 — preserve Lua entry-rule diagnostics during trace delivery

LUA-STARTUP-READING.2.30.6 preserves pre-scope selection diagnostics when the
rejection trace writer fails, while retaining the rejection decision.

## 2026-12-03 — independently verify Lua trace scope repairs

LUA-STARTUP-READING.2.30.3 verifies scope cleanup and records the separate
entry-rule rejection delivery gap for repair.

## 2026-12-03 — restore Lua trace scopes after failed entry delivery

LUA-STARTUP-READING.2.30.5 discards failed scope enters from retained traces and
closes opened rule scopes when generated entry marks fail delivery.

## 2026-12-03 — preserve runtime errors during Lua trace exit

LUA-STARTUP-READING.2.30.4 retains primary runtime failures when rule or parse
exit delivery also fails, including emitted execution and late staged failures.

## 2026-12-03 — qualify Lua trace failure guidance

LUA-STARTUP-READING.2.1.5 scopes trace delivery guarantees and records two
public sink-failure cases with separate repair owners.

## 2026-12-03 — align Lua staged authoring guidance

LUA-STARTUP-READING.2.1.4 dates earlier staged proof and describes the general v2
authoring path and the built-in v1 function-body adapter.

## 2026-12-03 — correct Lua frontend and loader guidance

LUA-STARTUP-READING.2.1.3 dates early Lua evidence, points to current loader and
cursor contracts, and documents markerless validation with a runnable book example.

## 2026-12-03 — update GitHub About and the book overview

REPO-HYGIENE.28 publishes and verifies the LinkedSpec About description. The book
overview now describes the admitted staged parsing annotation and caller registry.

## 2026-12-03 — verify the corrected Lua README guidance

LUA-STARTUP-READING.2.1.2 independently checks the committed correction, rendered
book and callable carriers. The remaining parser and frontend guidance has an owner.

## 2026-12-03 — correct stale Lua README and linked guidance

LUA-STARTUP-READING.2.1.1 removes obsolete current-failure wording and reconciles
the Lua command, callable, cursor, recognition and observation guidance.

## 2026-12-02 — validate Lua capture ranges before storage

LUA-STARTUP-READING.2.28.2 rejects malformed range lists, byte pairs and lookup
indices, and retains empty lists, zero-width pairs and valid copied captures.

## 2026-12-02 — document Lua capture-range authority

LUA-STARTUP-READING.2.28.1 documents native capture pairing, private copies, and
typed source checks for the downstream staged declaration.

## 2026-12-02 — validate complete Lua derived segment arrays

LUA-STARTUP-READING.2.29.2 rejects incomplete or mixed-key segment arrays before copying.
## 2026-12-02 — validate original Lua staged provenance fields

LUA-STARTUP-READING.2.29.1 rejects non-string source IDs and provenance labels
before constructing spans, with the original typed diagnostic attribution.

## 2026-12-02 — close Lua trace scopes on invalid formatter results

LUA-STARTUP-READING.2.30.2 closes the failed scope before raising the existing
type diagnostic. Focused standalone and nested trace tests pass on both hosts.

## 2026-12-02 — preserve primary Lua errors during trace exit

LUA-STARTUP-READING.2.30.1 preserves operation and formatter failures when
delivering their trace exit also fails. The worked validation example and
focused trace tests pass on PUC Lua 5.4.8 and LuaJIT.

## 2026-12-02 — check Lua bindings after failed nested writes

LUA-STARTUP-READING.2.35.1 checks the frozen binding presence and value after
structural and expression failures. The dual-host write suite passes.

## 2026-12-02 — reclaim verified idle local artifacts

REPO-HYGIENE.27 removes superseded book renders, standalone Rust compiler
intermediates and unused monitor packs. The retained Rust consumers pass.

## 2026-12-02 — correct missing-field observation fixtures

LUA-STARTUP-READING.2.34.1 removes the designated fields in the Lua malformed
observation fixtures. The projection suite passes on PUC Lua 5.4.8 and LuaJIT.

## 2026-12-02 — validate nested Lua invocation arrays

LUA-STARTUP-READING.2.33.1 rejects keyed and sparse tagged argument arrays before
copying them into an invocation frame. Focused SDK and runtime checks pass on
PUC Lua 5.4.8 and LuaJIT.

## 2026-12-01 — preserve caller codeblock definitions

LUA-STARTUP-READING.2.32.1 leaves supplied function records intact on
successful and rejecting codeblock projection. Both Lua hosts preserve
the canonical output and typed job-drift diagnostics.

## 2026-12-01 — validate Lua function source lines

LUA-STARTUP-READING.2.31.2 checks supplied definition, body and source-slice
provenance lines against the original source. Both Lua hosts preserve valid
multiline spans and reject coherent false sidecar lines.

## 2026-12-01 — reclaim verified generated storage

REPO-HYGIENE.25 removes idle Rust outputs, superseded book renders,
compiled caches and verified generated copies. The archive, offline
Cargo metadata, historical reader manifests and mdBook render pass.

## 2026-12-01 — validate Lua native function payload versions

LUA-STARTUP-READING.2.31.5 checks supplied payload versions before
native function-body dispatch. Both Lua hosts preserve version-one
payloads and accept omitted payloads.

## 2026-12-01 — validate Lua function-body parse-job versions

LUA-STARTUP-READING.2.31.4 requires version one in function-body jobs
during supplied projection, native dispatch and direct execution.
Both Lua hosts preserve valid job values and reject malformed versions.

## 2026-12-01 — validate Lua staged function payload versions

LUA-STARTUP-READING.2.31.1 rejects invalid supplied payload versions in
function projection and staged composition. Both Lua hosts pass fixed,
variadic and final-codeblock controls.

## 2026-12-01 — preserve JSON null in Lua staged markers

LUA-STARTUP-READING.2.27.2 preserves direct and nested JSON null during
marker detachment. Both Lua hosts retain the exact values and pass the
cycle, live-value and atomic-node controls.

## 2026-12-01 — reject Lua staged marker cycles

LUA-STARTUP-READING.2.27.1 rejects root and nested marker cycles at the
repeated table. Both Lua hosts preserve shared acyclic values, live-key
diagnostics and one-node marker accounting.

## 2026-12-01 — reject malformed Lua staged arrays

LUA-STARTUP-READING.2.25.1 rejects extra keys and gaps in tagged Lua
arrays before copying or hashing. Seed creation preserves the registry's
typed field diagnostic. The regression and existing staged checks pass
on both Lua hosts.

## 2026-12-01 — reject non-finite Lua edge selector metadata

LUA-STARTUP-READING.2.23.4 validates `authored_selector` on both edge
target types at construction, reconstruction, and projection. Both Lua
hosts pass the regression and affected normalization and body checks.

## 2026-12-01 — clean completed mdBook renders

LUA-STARTUP-READING.2.24.15 removes five superseded local renders and keeps
the current render. The daily cleanup record is current.

## 2026-12-01 — reject non-finite Lua AST payload numbers

LUA-STARTUP-READING.2.23.2 rejects infinities and NaN in function payloads
and body ASTs before copying or projecting them.

## 2026-12-01 — reject malformed Lua typed AST arrays

LUA-STARTUP-READING.2.23.1 checks membership before copying function arrays
or reconstructing AST string and object lists. Holes and extra keys reject.

## 2026-12-01 — validate supplied Lua AST fields

LUA-STARTUP-READING.2.22.1 rejects explicit false for two selector fields and
four list fields. Native and reconstructed AST construction agree.

## 2026-12-01 — keep non-finite Lua offsets out of diagnostics

LUA-STARTUP-READING.2.21.1 rejects infinities before creating a private source
position or range error. Compatibility positions and spans still return nil.

## 2026-12-01 — reject false Lua generated-plan contract values

LUA-STARTUP-READING.2.20.1 defaults the contract only when omitted. Explicit
false now receives the existing string validation error on both Lua hosts.

## 2026-11-30 — gate shared entry selection explanations

LUA-STARTUP-READING.2.19.4.5 adds eleven authored sources and 22 exact answers
to the neutral and native semantic query checks on six runtime legs. The
original semantic contract, model, and MCP transport inputs stay byte-exact.
Lua's generated AND plan now retains the single-action family when compilation
appends a child matcher for an inline action.

## 2026-11-30 — explain every successful Julia entry selection

JULIA-STARTUP-READING.2.17.1 emits the entry decision and two steps for every successful Julia selection. Focused tests cover typed and neutral queries, privacy, failed selection, complete projections and all twenty frozen responses.

## 2026-11-30 — explain every successful Dart entry selection

LUA-STARTUP-READING.2.19.4.4 emits the Dart entry decision and two steps for every successful selection. Thirty-nine focused tests, twenty frozen responses and the runnable book example pass.

## 2026-11-30 — explain every successful Rust entry selection

LUA-STARTUP-READING.2.19.4.3 emits the entry decision and two ordered steps for every successful Rust selection. Typed and neutral queries match, all twenty frozen responses remain exact, and the unknown selector retains its failed outcome.

## 2026-11-30 — explain every successful Perl entry selection

LUA-STARTUP-READING.2.19.4.2 emits entry explanations even in single-rule and function-bearing specs. Full static and call projections, four direct Perl suites, twenty frozen responses and the book example pass.

## 2026-11-30 — report unknown Perl semantic selectors

LUA-STARTUP-READING.2.19.4.1 preserves the compiler's entry resolver result during semantic construction. An unknown `top_rule` yields a failed snapshot with the authored rule headers, null entry facts and a selection diagnostic.

## 2026-11-30 — explain every successful Lua entry selection

LUA-STARTUP-READING.2.19.2 emits the existing entry decision and two steps even for a single rule or a spec with functions. Both Lua hosts pass public selection, failed-selection, privacy, full projection and book checks with all twenty frozen response digests intact.

## 2026-11-30 — bound Lua entry explanation coverage

LUA-STARTUP-READING.2.19.1 verifies the entry explanation gap on both Lua hosts and establishes the existing decision shape for every successful selection. All twenty frozen query hashes agree in the proposed model comparison.

## 2026-11-30 — retain bare edges in the self-hosted grammar

SESSION-STARTUP-READING.57.6.2 preserves the same bare-edge diagnostic fields after a header and on a body line. Dart accepts the exact canonical cursor patterns. The four self-hosted corpus fixtures reference the canonical source.

## 2026-11-30 — preserve Perl bare edges after rule headers

SESSION-STARTUP-READING.57.6.1 preserves the first bare member after a rule header in the primary Perl parser, with its selector and physical line intact.

## 2026-11-30 — admit Perl indexed bare action bodies

SESSION-STARTUP-READING.57.5 lets numeric and named bare actions on their own line carry a block or fluent continuation and select the written slot. AND keeps its action-ownership diagnostic.

## 2026-11-30 — honor explicit Lua action target slots

LUA-STARTUP-READING.2.18.1 makes Lua match explicit action edges by the written target slot. Both Lua hosts pass focused Default, OR, AND, source and book checks.

## 2026-11-30 — preserve authored Lua call and binding source

LUA-STARTUP-READING.2.17.1 preserves exact call and binding excerpts when a matcher or regex literal contains the same call-like text. Both Lua hosts pass the focused semantic and book checks.

## 2026-11-30 — resolve Lua indexed regex relations

LUA-STARTUP-READING.2.16.4 links indexed edges to the actual retained regex records. Both Lua hosts pass focused duplicate, forward and backward target, public lookup and rule dispatch checks.

## 2026-11-30 — retain same-line Lua regex slots

LUA-STARTUP-READING.2.16.3 reports each structural regex on the same line with its exact source bytes. Both Lua hosts pass the focused graph, query and duplicate-slot checks.

## 2026-11-30 — correlate mixed Lua regex slots

LUA-STARTUP-READING.2.16.1 keeps structural regex records attached to their compiled occurrences when a rule also has parent matchers. Both Lua hosts pass the focused static graph, query and book checks.

## 2026-11-30 — keep false in rejected Lua query evidence

LUA-STARTUP-READING.2.15.1 preserves a supplied Boolean false in the diagnostic or cursor portion of a rejected raw query. Both Lua hosts pass focused evidence, rejection and zero-cost checks.

## 2026-11-30 — clean consumed test copies

LUA-STARTUP-READING.2.24.14 removes six reproducible book examples and one Perl module preimage from local test storage. All seven paths are confirmed absent.

## 2026-11-30 — preserve typed null in Lua diagnostics

LUA-STARTUP-READING.2.14.1 preserves typed null through semantic compilation and diagnostic projection. Both Lua hosts pass focused scalar and nested null, false, empty collection and detachment checks.

## 2026-11-30 — clip wide Lua input slices

LUA-STARTUP-READING.2.13.3 clips `input_slice` widths before calculating the end. Both Lua hosts return the available Unicode suffix or the empty string at end. Focused input-cursor, typed-location and book checks pass.

## 2026-11-30 — preserve wide Perl remainders

LUA-STARTUP-READING.2.13.5.2 keeps the divisor's sign and exact native integer results for `num_mod`, including whole operands wider than the native integer range. Focused Get, helper and book checks pass.

## 2026-11-30 — preserve Perl rounding at half boundaries

LUA-STARTUP-READING.2.13.5.1 rounds from the represented fraction and keeps exact held integers. Direct `LinkedSpec::Numeric`, Get, receiver regressions and the mdBook example pass.

## 2026-11-30 — preserve Lua quotients and divisor-signed remainders

LUA-STARTUP-READING.2.13.1.4 preserves large exact whole-number quotients in PUC Lua and computes signed remainders on the values each Lua runtime represents. The focused public, neutral and book checks pass.

## 2026-11-30 — preserve Lua products across signed boundaries

LUA-STARTUP-READING.2.13.1.3 preserves wide PUC Lua integer products and returns zero for any fully validated product containing zero. Both Lua hosts pass the focused product regression and mdBook example.

## 2026-11-30 — preserve Lua sums and means across signed boundaries

LUA-STARTUP-READING.2.13.1.2 preserves signed sums, differences, ranges and exact integer means. Both Lua hosts preserve a finite mean when its floating sum overflows. Public and book examples pass.
