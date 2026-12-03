# DEVELOPMENT NOTES

This stable path is the bounded current engineering-notes hot shard. Exact prior notes through atomic 178/300 are
immutable and repository-local; new dated records are prepended here and remain complete rollover units.

- Current limit: 512 lines / 65,536 bytes; warn at 80%, roll at 90%, and retain at most 50% after rollover.
- History manifest: [`docs/history/development-notes/manifest.jsonl`](docs/history/development-notes/manifest.jsonl)
- Read all archived notes: `perl tools/read_document_history.pl --surface engineering_notes --all`
- Search archived notes: `perl tools/read_document_history.pl --surface engineering_notes --grep '<literal>'`
- Check rollover pressure: `perl tools/roll_document_history.pl --surface engineering_notes --check`
- Apply required rollover: `perl tools/roll_document_history.pl --surface engineering_notes --apply`

## 2026-12-03 — verify obsolete book render cleanup

The held-file control rejects the candidate, the reviewed inventory matches
disposal, and all 18 roots are absent. The current book rebuilt successfully.

## 2026-12-03 — verify Lua semantic source and derivation guidance

Both Lua runtimes pass the source, static graph and derivation suites. The
import check, neutral semantic contract and mdBook pass.

## 2026-12-03 — verify Lua observation callback guidance

Both admitted Lua runtimes pass the native and emitted observation suites.
Bare host controls reproduce the PUC 5.5 nil-error conversion.

## 2026-12-03 — verify Lua semantic projection and query guidance

The selected compilation, call, staged, query and String join tests pass
on both Lua runtimes. The neutral semantic checks and mdBook pass.

## 2026-12-03 — verify Lua mutation and numeric guidance

Both Lua runtimes pass eleven selected groups. The neutral scalar and
binding checks pass, and the mutation chapter renders.

## 2026-12-03 — verify Lua capture and helper guidance

Twelve focused groups pass on each Lua runtime. Both neutral checks pass,
and the tree traversal guidance renders.

## 2026-12-03 — verify Lua matching and trace guidance

Both Lua runtimes pass the native regex, raw error and root-route checks.
The root contract passes and the trace chapter renders.

## 2026-12-03 — verify Lua callable and emitter guidance

The emitted book example and 449 callable assertions pass on each Lua
runtime. The callable signature and generated-source checks pass.

## 2026-12-03 — verify Lua frontend and registry guidance

The book examples pass on PUC Lua 5.4.8 and LuaJIT. Both runtimes recognize
all current governed action names. Language coverage and mdBook pass.

## 2026-12-03 — verify Lua CLI and corpus guidance

The Lua package suite passes on PUC Lua 5.4.8 and LuaJIT. Five primary
process cases pass with `POSIXLY_CORRECT` unset and set. Both updated
book chapters render.

## 2026-12-03 — verify Lua descriptor source identity guidance

Both Lua runtimes pass the descriptor, cursor and root route consumers. The
loaded fixture checks the file's logical source ID before aligning it for
descriptor comparison. Both neutral/public checkers and mdBook pass.

## 2026-12-03 — verify Lua observation and root selection guidance

PUC Lua 5.4.8 and LuaJIT pass the observation, root routes and root admission
consumers. The typed-source and root public checks pass, and both updated
book chapters render.

## 2026-12-03 — verify Lua span dispatch, recognition and storage guidance

Both Lua runtimes pass the span and recognition consumers. The storage oracle
checks all three native modules for each ABI. Both public contract checkers
pass, and the capture and source locations chapter renders.

## 2026-12-03 — verify Lua MCP admission guidance

The Lua MCP binding and exact twelve-role consumer pass on PUC Lua 5.4.8 and LuaJIT.
The current ledger confirms five implementations, six runtimes and complete rollout.
The public semantic introspection chapter renders.

## 2026-12-03 — verify Lua gap-capture rollout guidance

The gap consumer passes 392 assertions on PUC Lua 5.4.8 and LuaJIT. The neutral
and public gap checks pass, and mdBook renders.

## 2026-12-03 — verify Lua function and callable guidance

The exact projection example and 449 callable assertions pass on PUC Lua 5.4.8
and LuaJIT. Neutral signature and callable checks pass, and mdBook renders.

## 2026-12-03 — verify Lua Unicode and fluent guidance

The focused rule-label and body-fluent consumers pass 179 and 168 assertions
on each Lua host. The Unicode contract and rendered semantic chapter pass.

## 2026-12-03 — verify Lua entry-rule diagnostic precedence

The native and emitted writer-failure cases both fail before the repair. The
124 route and 99 core assertions pass afterward on both Lua hosts. The shared
root contract check and mdBook pass.

## 2026-12-03 — independently replay Lua trace scope cleanup

Both hosts pass the committed trace selection and the independent nested,
typed exit and partial mirror cases. The pre-scope entry-rule decision can
still lose its diagnostic when the writer fails. `.2.30.6` owns that repair.

## 2026-12-03 — verify Lua trace entry cleanup

Three original cases fail on both Lua hosts before the repair. All 23 selected
trace cases and 1,028 staged assertions pass afterward. The exact book example
passes on PUC Lua 5.4.8 and LuaJIT, and mdBook renders.

## 2026-12-03 — verify Lua runtime trace exit precedence

Before the repair, four selected trace cases and one staged assertion lost the
primary error on each host. A sole generated exit-marker writer failure also
left indentation. All twenty trace cases and 1,028 staged assertions now pass
on PUC Lua 5.4.8 and LuaJIT. The staged contract checker and book pass.

## 2026-12-03 — verify Lua trace controls and failure boundaries

The selected trace cases, exact public reproductions and validation example
pass as recorded on PUC Lua 5.4.8 and LuaJIT. mdBook renders. The open native
parse-exit and failed-enter repairs precede independent trace verification.

## 2026-12-03 — verify Lua staged authoring guidance

The staged consumer passes on PUC Lua 5.4.8 and LuaJIT. The staged neutral and
public contract checks pass. The rendered v1 adapter guidance links to the v2
assignment form.

## 2026-12-03 — verify Lua frontend and loader guidance

The native resolution and language capability contract checks pass. The exact
markerless book example passes with PUC Lua 5.4.8 and LuaJIT, and mdBook renders.
Early frontend and cursor measurements retain their original scope.

## 2026-12-03 — align the public introduction with staged parsing

The About description and book introduction use the common `.spec` format and
current backend names. The staged authoring contract owns the annotated
assignment and precompiled-registry boundary described by the overview.

## 2026-12-03 — verify Lua wording against its recorded admissions

The README examples and callback evidence metadata match their prior authored
bytes. The Lua documentation task remains open for later stale facts, with
parser and frontend wording first.

## 2026-12-03 — distinguish Lua admission history from current command guidance

Keep the recorded gate totals at their admission checkpoints. The README now
points to the standard package command for current results, and the linked
runtime guidance follows the admitted cursor, callable and observation owners.

## 2026-12-02 — reject malformed capture ranges without replacing stored pairs

The private store checks original keys and finite ordered byte endpoints before
publishing the detached copy. Lookup rejects non-finite indices. Source bounds
and UTF-8 scalar boundaries still belong to typed source authority.

## 2026-12-02 — establish the private capture-range invariant

The native bridge emits one compact range per participating capture. The
matching wrapper records it, and the staged declaration converts it using typed
source authority. Reconstructing a spec creates fresh native match ranges.

## 2026-12-02 — check all derived provenance segment keys

The declaration validates complete raw key membership and copies the verified
one-based extent. This keeps holes or extra keys from disappearing before
typed span construction and preserves dense segment order.

## 2026-12-02 — keep staged provenance diagnostic labels out of materialization

The direct span validator uses caller-supplied strings for source resolution.
It computes fallback labels only when raising a typed declaration diagnostic.
The same function validates each ordered-derived segment.

## 2026-12-02 — close trace scopes on the formatter type-error path

The invalid result branch uses the shared failed-scope exit. A nested test
observes the restored parent indentation and the original diagnostic even
when the inner exit writer throws. Successful details still render unchanged.

## 2026-12-02 — protect error rendering and trace exit delivery

The failed-scope helper protects rendering, closes the scope with a fallback
description when needed, and raises the original error value. The emitter
decrements indentation before attempting exit delivery. Successful scopes
continue to surface their writer errors.

## 2026-12-02 — observe the failed action's own binding frame

The Lua write fixture uses the existing package-private evaluator to retain
the context after failure. The assertions compare binding presence and value
from that execution, alongside its diagnostic and effect order. The public
runtime-route checks remain in the suite.

## 2026-12-02 — distinguish build intermediates from retained outputs

The cleanup checks Rust cache headers, old monitor pack receipts and mdBook
output markers before deletion. Same-user `lsof` rejects held files. The
archived Rust executables keep their hashes and produce the same settings value.
Historical replay limitations and the executed recipes are in
`docs/claims/REPO-HYGIENE.27.json`.

## 2026-12-02 — remove observation sentinel fields explicitly

The malformed-event helper deletes a field when its override is `NIL` and
assigns all other values directly. Fixture probes now see absence on both Lua
hosts and preserve false, JSON null and an ordinary table.

## 2026-12-02 — reuse dense-list validation during invocation copying

`clone_runtime_value` checks every tagged array before `ipairs`, including
arrays reached through a harray. The existing typed cycle check still covers
dense self-references. The public invocation tests reproduce the former
silent truncation and verify typed rejection, caller preservation and dense
false and null items.
The original staged notes exceeded the task collection cap. The owning task
points to the existing Knowledge Map card for the full graph evidence.

## 2026-12-01 — detach Lua codeblock normalization

The signature normalizer copies the supplied function, payload and
parse job before changing their fields. Existing sidecar serialization
detaches the retained output. The late job-drift control compares the
entire caller node batch after the typed error.

## 2026-12-01 — derive Lua function lines from source

The function shell records LF boundaries during its Unicode scalar walk.
Projection checks endpoint lines before normalizing codeblock metadata.
Existing body-span equality covers the payload and job spans. Source-slice
provenance keeps its own source-derived coordinates.

## 2026-12-01 — verify generated copies and their readers

REPO-HYGIENE.25 matched scratch documents by Git path, mode and blob.
Some historical consumers resolve an input tree through report JSON.
The cleanup restored those copies from Git and checked complete input
manifests. REPO-HYGIENE.26 owns clean-checkout replay for those consumers.

## 2026-12-01 — validate Lua native function payload versions

The native registry validates a supplied payload before parsing the
body. Existing omitted payloads still dispatch. The hand-built registry
fixture now uses the same payload version as the function grammar.
Both Lua hosts preserve the caller's payload and body on rejection.

## 2026-12-01 — validate Lua function-body parse-job versions

Projection checks job versions before codeblock normalization writes
to supplied nodes. The native registry checks reconstructed function-body
jobs before resolving the body parser. Both hosts exercise four routes,
three declaration forms and preserved caller values.

## 2026-12-01 — validate Lua staged function payload versions

All three bundled function declaration shapes emit staged payload
version one. The shell checks it before codeblock normalization can
modify the supplied payload. Separate reproduced gaps in job version
validation and direct native payload dispatch are owned by .2.31.4/.5.

## 2026-12-01 — preserve JSON null in Lua staged markers

The marker walk recognizes the established JSON null sentinel before
classifying tables. The copier keeps the same sentinel while detaching
containers. Both Lua hosts pass direct and nested null, cycles, live
data, one-node accounting and the existing staged consumer.

## 2026-12-01 — reject Lua staged marker cycles

Marker live-key validation tracks active tables before visiting members.
Leaving a completed table allows a later acyclic reference to the same
table. The guarded regression records the two old instruction-limit
failures and the repeated paths on both hosts.

## 2026-12-01 — reject malformed Lua staged arrays

The shared staged classifier checks all tagged array keys. Registry
freezing and seed construction validate the original shape before any
copy can affect the outcome. The standalone source-image test had
compared the pre-seed Lua sources to working files. The check now
compares the two archived inputs to their exact committed revisions
and retains the separate current-source and mutation checks.

## 2026-12-01 — reject non-finite Lua edge selector metadata

Both edge target types share one selector check at construction and
projection. The JSON reader normalizes null and reuses construction.
This keeps serializability checks close to the source of the invalid
field. The regression exercises all three routes on both hosts.

## 2026-12-01 — clean completed mdBook renders

Five same-volume ignored renders had known producers and tracked source.
`bash tools/run_mdbook_local.sh` regenerates the book. The current render
remains available. The Rust census found incremental build data and no stray
logs in the inspected target directories.

## 2026-12-01 — reject non-finite Lua AST payload numbers

The typed copier now checks numeric finiteness before retaining a scalar.
Both Lua hosts reproduce 36 silent acceptances before the fix across native,
reconstructed and projected function fields. Finite fractions, exact available
integers, false and null pass. A separate authored-selector path bypasses the
copier and reaches encoding with non-finite values. It has repair owner .2.23.4.

## 2026-12-01 — reject malformed Lua typed AST arrays

Both Lua hosts reproduce twelve silent acceptances across function payload and
body AST construction and reconstruction, plus reconstructed params and rules.
The existing dense-list check now runs before any member copy. Tests retain
caller data, dense false/null order, detached shared values and cycle errors.
Finite payload validation remains under .2.23.2.

## 2026-12-01 — validate supplied Lua AST fields

The two selector constructors and four optional list fields now default only
nil. Supplied values go through the existing string and dense-node-list
validators. The focused matrix reproduces six Boolean omissions before the
repair on each host and compares valid native and reconstructed fields,
caller list copying, and retained type errors.

## 2026-12-01 — keep non-finite Lua offsets out of diagnostics

Lua's integer predicate now excludes both infinities before range checks.
The adapter preserves its nil result for those offsets and still validates
its ordinary context. The same focused checks exercise Unicode end positions
and serialize finite scalar and byte errors. The adjacent book status now also
reflects the committed generated-plan contract repair.

## 2026-12-01 — reject false Lua generated-plan contract values

Lua passes the fourth plan-validator argument to the existing contract checker
after defaulting nil. Generated execution and emitted plan checks omit this
argument. Fresh modules validate the embedded contract before rebuilding their
payload. The historical source check admits this narrow emitter revision after
the committed AND family repair. Independent execution proof remains .2.20.2.

## 2026-11-30 — gate shared entry selection explanations

One authored fixture drives the public cases on all native runtimes. The
neutral checker derives each selected header and response independently.
Exact text responses bind the registered source digest. None responses preserve
the decision facts and redact source data. Unknown selection remains failed
at both ceilings. The six-runtime matrix runs the extension beside the original
twenty cases. The historical source-image gate pins the canonical driver, so
canonical verification enables its existing `LINKEDSPEC_RUN_SEMANTIC_MATRIX=1`
switch. Independent Lua and Julia carrier proofs retain their owners.

The historical replay controls also reproduced drift at the clean activation.
The exact successor views cover the artifact guard, its test, and the Dart
matcher from 7186055aa, two Lua interpreter and compiled-spec fixes from
4f309638d and 00cac4c3b, and the Perl compiler fix from 487f2c868. The earlier
proof inputs come from Git. Source controls reject unreviewed successor bytes.

Canonical Lua also reproduced a generated family regression after child matcher
resolution. Classify AND by authored slots plus a separate cross-rule action.
An inline action already owns a slot. The exact emitter image preserves earlier
audit inputs, and the active Lua family matrix covers both shapes. The main Lua
suite exercises the written target for corpus endpoints, compiled edges, cursor
traces, and active child reuse. Local marker traces use a selected self slot.

## 2026-11-30 — explain every successful Julia entry selection

Julia entry evidence now comes from the compiled selection regardless of rule or function count. The new list and explain matrix confirms seven omitted success shapes at text and none before the change. After the repair, the complete grouped suites pass 1,643 focused assertions, including all twenty frozen responses. Shared query admission and independent carrier proof retain their owners.

## 2026-11-30 — explain every successful Dart entry selection

The Dart static projector now uses the selected entry without checking rule or function counts. The full fixture expectations adapt the authored graph entry rows. The isolation test validates exact entry fact pointers under `output_fact.path` and still rejects host path keys. Public typed and neutral queries explain all ten successful shapes at both ceilings while preserving failure and all twenty digests.

## 2026-11-30 — explain every successful Rust entry selection

The Rust static projector now uses the compiled selection and header regardless of rule or function count. The public matrix reproduces fourteen omissions before the fix. Complete static comparisons retain the neutral order with exactly the authored entry rows added. Seven query tests, nine static tests and the composed admission pass with the twenty existing digests intact.

## 2026-11-30 — explain every successful Perl entry selection

Perl semantic projection uses the resolver result already captured during descriptor construction. It maps the three native bases to the neutral facts and gives each selected rule its decision and two steps. The regression fails on seven shapes at both source ceilings before the repair. Tests adapt the authored graph example to each selected rule and compare the full fixture. All twenty frozen responses remain exact.

## 2026-11-30 — report unknown Perl semantic selectors

The Perl compiler determines entry selection before returning a descriptor. Ordinary Get reports an unknown selector at invocation. A private result slot lets SemanticIndex capture the same outcome during descriptor construction and project the failure at `select_entry_rule`, with declared headers preserved and the diagnostic message redacted at `none`. The public regression detects the old success snapshot at both ceilings. General dependency-failure diagnostics stay under startup .23.

## 2026-11-30 — explain every successful Lua entry selection

The Lua projector now uses the compiled selection and its authored header without additional rule or function counts. The new public check fails on seven shapes before the change at both text and none. Full call, runtime and privacy fixtures combine the existing authored graph entry rows with each selected header and canonical order. Both Lua hosts pass the direct suites, the twenty frozen response digests and the rendered book example. Counterpart implementation stays .2.19.4-owned and independent Lua carrier proof stays .2.19.3-owned.

## 2026-11-30 — bound Lua entry explanation coverage

Both Lua hosts retain successful selectors while omitting explanation for seven of ten compiled shapes under text and none. Four full fixture projections would add precisely three records and two relations. The neutral evaluator preserves all twenty frozen outputs and hashes with those records present. The native repair can retain complete fixtures with explicit added expectations and no fixture reblessing. .2.19.2 owns implementation and .2.19.4 coordinates the peer gates.

## 2026-11-30 — retain bare edges in the self-hosted grammar

The authored regexes distinguish line-start and inline matches. The paragraph guard limits inline ownership to the first member and names the emitted fields to avoid optional capture shifts. The portable comparison keeps readiness at 1.0000. Dart fixes four cursor-escape failures through its existing bounded structural matcher. All six runtime legs pass the four comparison fixtures. The generator writes ignored data and four Git links retain the inputs. The staged artifact guard rejects restored copies or a different link target.

## 2026-11-30 — preserve Perl bare edges after rule headers

Normal Get still consumes the hardcoded bootstrap result, so reusing its existing bare member handlers is required to restore production dispatch. A narrow consume match runs at the post-header cursor with lifecycle precedence. The fixed control keeps native line and selector provenance without changing source bytes. The clean preimage fails 19 checks. Current Perl execution passes 87, descriptor/lifecycle pass 38, and the mdBook examples agree across Perl and both Lua hosts. Direct spec.spec diagnostics still omit header-rest bare members and have repair owner .57.6.2.

## 2026-11-30 — admit Perl indexed bare action bodies

Perl paragraph validation now recognizes the compact indexed prefix on a physical body line. RuleIR rejects any retained bare blind selector before lowering and reports its authored name or numeric index. The separate preimages fail 20 and six assertions, and the focused execution and descriptor/lifecycle suites pass. Bootstrap gives header-rest twins no edge, so .57.6 owns that remaining parser defect. The book now states both outcomes.

## 2026-11-30 — honor explicit Lua action target slots

Lua resolves matchers from authored target slots and retains a separate parent ordinal for source correlation. Cross-rule, reversed and repeated AND dependencies execute in written order, while increasing local actions retain the structural sequence. The 48-input Perl comparison distinguishes 35 preimage value failures. Both hosts pass direct-dependent tests and the book. Independent carrier proof stays with .2.18.2. Perl compact indexed bare actions fail early validation and have repair owner SESSION-STARTUP-READING.57.5.

## 2026-11-30 — preserve authored Lua call and binding source

The projector skips parsed matcher byte ranges and uses the action parser's regex decision. Both hosts reproduce 22 exact source failures before the fix and pass grouped, spaced, nested and literal controls after it. The nested fixture uses a supported trailing spec comment. Focused call, staged/generated, graph and book checks pass. The four retained self-edge runtime cases return x before and after the fix. Independent carrier proof remains under .2.17.2.

## 2026-11-30 — resolve Lua indexed regex relations

The projector maps compiled selectors to retained slot IDs before emitting relations. Both hosts reproduce ten preimage failures covering the wrong duplicate, missing target and unprojected parent. Both hosts pass focused static and public query checks, runtime projection and the book example. Exact compiled and native runtime observations match the preimage.

## 2026-11-30 — retain same-line Lua regex slots

The parser records private token ranges and the projector uses compiled parent ownership for same-line occurrences. The token ends at the consumed slash, including when a named sibling starts immediately afterward. Both Lua hosts pass exact excerpts, named Unicode, inline, staged and action-decoy controls, plus the book example. Parsed rows, compiled rows and runtime values match the six-case baseline. Public queries reproduce a wrong indexed relation target both before and after this slice. .2.16.4 owns that repair.

## 2026-11-30 — correlate mixed Lua regex slots

The projector checks each retained slot against its compiled ordinal, line, name and pattern. Both Lua hosts pass the static graph, query and book checks and reject an altered slot name. The observed parsed rows, compiler rows and runtime values match the baseline. Same-line omission is confirmed and queued under .2.16.3.

## 2026-11-30 — keep false in rejected Lua query evidence

The protected evidence copy now branches on success before returning its value. Two focused assertions reproduce the old false loss on each host. The query kernel passes on both hosts with cyclic and nonportable fallback controls. The book example verifies both serialized false fields and zero cost. Independent transport proof remains under .2.15.2.

## 2026-11-30 — clean consumed test copies

The six `book*.spec` copies match fenced examples in the mdBook's values, containers and flow helpers chapter. Recover the seventh file with `git show 9efaa358f:perl/LinkedSpec/Numeric.pm`. All seven local copies were ignored, single-link files on the repository volume with no tracked references. The residue check passed. Rust release is absent, debug dependencies have no matching logs or binaries, and all 279 incremental cache files were retained.

## 2026-11-30 — preserve typed null in Lua diagnostics

Both Lua semantic diagnostic copiers now recognize the null sentinel before copying tables. Each preimage fails four assertions in the isolated outcome and index checks. The focused compilation and source foundation suites, detached field checks and book example pass on both hosts. Independent projection and producer proof remains under .2.14.2.

## 2026-11-30 — clip wide Lua input slices

PUC Lua 5.4.8 returned null for a maximum integer width at positions 1, 3, 4 and 7 because the typed adapter added the width before clipping. Limit the width to the remaining scalar length before adding it. Both Lua hosts pass selected native, plan and fresh-source input-cursor checks, the typed-location suite and the book example. Independent carrier proof stays under .2.13.4.

## 2026-11-30 — preserve wide Perl remainders

The floor of a floating quotient lost low bits for wide whole inputs. Perl now uses native divisor-signed modulo when both operands fit and core Math::BigInt on the exact represented operands otherwise. Local rounding settings keep the operation exact. The isolated preimage fails seven assertions. The selected scalar and receiver controls, neutral contract, independent 19-case integer oracle and book example pass.

## 2026-11-30 — preserve Perl rounding at half boundaries

Perl now separates the whole part and fraction before testing the half threshold. The final authored Get example reproduces the old near-half and large-integer failures with the exact original module preloaded in an isolated process. The first example used a direct default E block and reproduced the existing omission owned by SESSION-STARTUP-READING.27. The corrected example uses an explicit action edge and passes, along with the direct and receiver regressions.
