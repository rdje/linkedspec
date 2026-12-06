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

## 2026-12-06 — validate complete authored Julia parse_job identifiers

Julia rejects trailing line breaks in authored `parse_job` identifiers during compilation.

## 2026-12-06 — align Julia staged host identity validation

Julia validates whole staged IDs and digests and checks every allowed top rule.

## 2026-12-06 — validate Julia selected-slot modes before matching

Julia rejects malformed low-level selected-slot modes even on a regex miss.

## 2026-12-06 — clip Julia array and string bounds before addition

Large valid counts now clip safely in Julia `drop_front`, `slice` and `substr`.

## 2026-12-06 — enforce the Julia input_slice signature

Julia requires two positional arguments for `input_slice` and rejects invalid signatures before operand effects.

## 2026-12-06 — validate Julia callable-body selectors

Julia rejects retired aggregate selectors inside explicit and contextual callable bodies.

## 2026-12-06 — preserve complete Julia attached switch bodies

Julia preserves ordinary statements and mixed branches in attached switches.
Malformed branch headers and duplicate defaults fail during action parsing.

## 2026-12-06 — keep Dart semantic query rejections serializable

Dart raw queries retain detached JSON evidence. Rejected cursor and contract
values outside the JSON domain appear as `null` in the response.

## 2026-12-06 — return the verified RGX adoption result

LinkedSpec sent RGX the adoption commit and supporting verification privately.

## 2026-12-06 — adopt the published RGX recursive match fix

LinkedSpec pins RGX `bd49eab4` and retires the temporary Rust split matcher.
The comparison parser preserves full nested bodies through the authored regex.

## 2026-12-06 — verify the published RGX fix through the standalone repro

RGX revision `bd49eab4` matches both formerly missing nested inputs
over their full spans and passes all seven controls.

## 2026-12-06 — reclaim superseded local review outputs

Removed 24 superseded book renders and the standalone RGX repro build,
totaling about 702 MiB of allocated file space.

## 2026-12-06 — record RGX repair commitment

RGX accepted the private recursive match report and reports a passing
candidate. LinkedSpec awaits the pushed fix for verification and adoption.

## 2026-12-06 — prepare the RGX recursive match report

The standalone RGX reproducer records two missing nested matches and
seven passing controls. The vendor report tracks delivery and the eventual
removal of the temporary Rust comparison matcher.

## 2026-12-06 — verify long quoted strings

Canonical verification closes the shared long-string repair. The focused
Rust file checks cover exact lexemes, relocation and atomic rejection.

## 2026-12-06 — preserve long quoted s-expression strings

The complete document grammar preserves long quoted strings, including
Unicode, escapes and multiline source spelling, across the supported backends.

## 2026-12-06 — verify fluent edge body ownership

Canonical verification closes Rust and Dart edge-body diagnostics and
confirms that a separate initializer still runs before its edge.

## 2026-12-05 — document the Rust long-string rejection

The complete document grammar rejects the confirmed 128-character quoted
string on Rust. `SEXPR-DOCUMENT-INTEGRATION.3` tracks the repair.

## 2026-12-05 — verify function grammar compatibility

Canonical verification closes the fixed and variadic capture repairs in the
comparison grammar and primary function registration.

## 2026-12-05 — preserve complete Rust comparison bodies

The comparison parser retains nested function and attached bare edge bodies.
It also keeps the next rule after a mixed division and regex body.

## 2026-12-05 — preserve grouped regex braces in Perl helper operands

Grouped patterns such as `/(a,b),c}/` match literal braces in inline
lifecycle blocks and user function bodies.

## 2026-12-05 — preserve division before a regex in function declarations

Perl keeps both operands when division precedes a regex on the same line.
The focused comparison fixture agrees on Perl, Dart, Julia and Lua.

## 2026-12-05 — preserve regex braces in self-hosted function bodies

Fixed and variadic declarations keep complete regex literals and comments
within their body text. An unclosed declaration can leave a later rule
visible to the comparison parser.

## 2026-12-05 — preserve indented lifecycle fluents in the comparison grammar

Lifecycle calls retain their marker and complete source when indented with
spaces or tabs. Marker-prefix rule names still produce bare child edges.

## 2026-12-05 — run standalone Perl explicit with callbacks

Perl invokes explicit and bound callbacks in standalone helper and receiver
`with` calls. Discarding the result keeps callback effects and restores the
caller's prior binding.

## 2026-12-05 — run standalone Perl contextual with blocks

Perl lowers attached and parenthesized contextual calls through ordinary
value discard. Helper and receiver forms evaluate once and keep caller
effects while their block returns remain local.

## 2026-12-05 — diagnose detached Rust continuation blocks

Rust diagnoses a brace suffix on a dotted edge continuation before it can
become initialization. Plain continued chains and separate initialization
retain their normal dispatch.

## 2026-12-05 — keep Dart fluent edge blocks out of initialization

Dart rejects an unowned braced fluent remainder on an explicit edge or
dotted continuation. The parser reports the authored line before
invocation. Structured edges and independent initialization still run.

## 2026-12-05 — keep Rust fluent edge blocks out of initialization

Rust rejects a braced same-line remainder after a generic explicit fluent
edge and reports its source line. Supported attached control branches and
separate initialization remain valid.

## 2026-12-05 — diagnose contextual with on fluent edges

Perl diagnoses an attached `.with()` block during edge normalization and
reports the rule, target and line. Structured value calls and attached
conditional edges retain their execution behavior.

## 2026-12-05 — preserve rest-only variadic declarations

The self-hosted grammar retains the rest name, empty fixed parameter list,
minimum arity zero and complete braced body. Padded signatures match the
dedicated shell, and fixed-prefix variadic declarations retain their shape.

## 2026-12-05 — contain unsupported Perl function control

Direct statement controls in Perl functions now use the established
unsupported-helper diagnostic. The caller keeps its control flow. Returned
conditional value blocks retain their local return behavior.

## 2026-12-05 — preserve fixed empty parameter captures

Zero-argument fixed definitions retain their complete braced bodies and a
null parameter field in the comparison AST. Named captures retain nonempty
parameters and accept padding in an empty signature.

## 2026-12-05 — verify named captures on bare fluent edges

The existing named captures preserve the full fluent chain when the selector
is absent, numeric, or named. Focused coverage checks all three comparison
nodes and their selected-slot behavior in the Perl primary parser.

## 2026-12-05 — preserve attached bare fluent blocks

The comparison AST keeps exact attached block text in `code` on bare fluent
edges. All five CLIs agree on short-body nodes. The existing Rust nested
recognition gap and Perl fluent `with` compile failure have separate repair owners.

## 2026-12-05 — preserve self-hosted typed function declarations

The self-hosted tree retains both final-codeblock declaration forms, complete
body text, and staged source spans. The definition and lifecycle tests pass,
and the five primary CLIs agree on the mixed source fixture.

## 2026-12-05 — escape literal braces in the Perl handler rewrite

The Perl compiler loads quietly with global warnings enabled. Generated child
handler references retain their existing source and behavior.

## 2026-12-05 — encode native Perl trace text at byte sinks

Decoded Unicode trace text reaches routed files and raw consoles as UTF-8.
Mirror mode continues to honor a console's configured encoding.

## 2026-12-05 — lower grouped Perl numeric values

Ordinary Perl assignments accept grouped numeric calls. A grouped binding
before an index produces a diagnostic that points to the direct read form.

## 2026-12-05 — bound legacy Perl parser discovery

Legacy bare-name lookups skip implicit build and Git storage, choose duplicate
names in path order, and work after loading PathSearch from a relative path.

## 2026-12-04 — preserve Perl reducer input kinds

Array reductions preserve the original element types in JSON. The new book
example returns a numeric minimum alongside the original string array.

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
