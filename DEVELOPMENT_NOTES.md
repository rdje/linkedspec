# DEVELOPMENT NOTES

This stable path is the bounded current engineering-notes hot shard. Exact prior notes through atomic 178/300 are
immutable and repository-local; new dated records are prepended here and remain complete rollover units.

- Current limit: 512 lines / 65,536 bytes; warn at 80%, roll at 90%, and retain at most 50% after rollover.
- History manifest: [`docs/history/development-notes/manifest.jsonl`](docs/history/development-notes/manifest.jsonl)
- Read all archived notes: `perl tools/read_document_history.pl --surface engineering_notes --all`
- Search archived notes: `perl tools/read_document_history.pl --surface engineering_notes --grep '<literal>'`
- Check rollover pressure: `perl tools/roll_document_history.pl --surface engineering_notes --check`
- Apply required rollover: `perl tools/roll_document_history.pl --surface engineering_notes --apply`

## 2026-11-20 — resolve Dart numeric trace levels before file reset

DART-STARTUP-READING.2.3 repairs uncaught numeric-overflow configuration errors after trace-file truncation. Argument parsing resolves arbitrary signed decimal levels to existing canonical thresholds once; trace construction consumes that value. Invalid values/help preserve the selected file, and valid silent reset/routing remains intact. Six new RED cases become36 focused tests passing; four selected shared CLI cases pass in each default/POSIX environment. Changed-file analysis and four exact Perl endpoint/overflow controls pass. Full CI remains deferred.

ADR0024 and the existing numeric fixture define threshold behavior without a machine-int range. Perl adjacent endpoints/overflow match exact debug/none routed bytes with exit0 and empty stderr. Dart's old syntax validator accepted the value, but a later int.tryParse fell through to StateError after reset, producing process255. One nullable parser now validates signed decimal syntax, converts with BigInt and bounds the private value to0..500 during argument parsing. No shared protocol, native trace API, generated format or other backend changes. New authored tests cover1000-character values, leading zeroes, boundaries, invalid/help preservation and fresh file CLI phases; four shared cases retain numeric250, mirror, append and selected-file behavior. Existing formatter drift stays deferred under2.24; no unrelated formatting sweep or broader matrix ran.

## 2026-11-20 — preserve callable assignments in attached Perl branches

DART-STARTUP-READING.2.1.4 gives typed assignments their existing writer contract before broad helper substitutions can enter an inert callable body. Rule-frame binding discovery now descends attached controls, so callbacks assigned there invoke with live caller bindings and restored parameters. Selected/unselected/nested/default/if/while, set/append/indexed/nested writes, exact record identity and normal/CLI/fresh emitted reuse are covered by the focused regression. All79 selected groups/4 files pass; broader verification stays deferred.

The public debug trace selected return_general for cb={|| return(missing()) }, before its scalar writer. Eight authored branch controls were RED; writer selection repaired construction, but normal Get still returned undef for an in-branch invocation versus8 outside. The typed rule-frame collector had no control-body descent, so it did not discover the new callable binding. Both repairs preserve actual assignment/value lowerers, candidate-context isolation and the eight-field inert record. Existing malformed-switch rejection remains covered. The original parser-only HEAD74a comparison is now explicitly bound to pre-repair8a50b63f3; it cannot reconstruct old behavior after other owners change. No full historical replay is claimed. Finite task capacity condenses only the duplicated intake synopsis; every child requirement and prior four verification declarations remain. The compact trace target's first plain invocation used its default transient File::Temp directory and removed it via CLEANUP; the corrected project-data launcher rerun keeps scratch on the repository volume.

## 2026-11-20 — reject malformed Perl attached-switch branches

DART-STARTUP-READING.2.1.3 validates complete attached bodies before branch projection/fallback. Duplicate defaults and malformed headers reject with existing typed action-parse diagnostics and exact authored scalar spans; nested marker scopes remain independent. Regression10, AST24 and reference107 pass, with normal Get/emission rejection, CLI no-effect failure and independent emitted reuse. Broad verification remains deferred. P1 callable-literal branch repair2.1.4 is next.

Six malformed groups were RED. The first validator closed those but three nested branch/value/callable marker cases remained RED; a read-only block walker now checks their own switch frames without evaluating body dependencies or revisiting descriptive projections. No AST/generated fields or registration signatures change. An extra positive callback control exposed a pre-existing lowering gap: branch rules retain cb={||...} as host code, unlike ordinary literal assignment. The exact old-parser-module comparison and current normal/public recipes are retained in its card; no full historical worktree replay is claimed. The failing constructor is excluded from healthy proof and owned as the next P1 product slice. Current finite task capacity required only concise duplicate-narrative routing; existing declarations/requirements remain.

## 2026-11-20 — execute complete Dart attached-switch bodies

DART-STARTUP-READING.2.1.2 fixes lost ordinary/marker/mixed statements and dependency diagnostics, rejects duplicate defaults/malformed headers with exact authored spans, and preserves lazy first-match/default, nested/empty and local/rule return behavior. The26-case oracle is GREEN after16 RED gaps. Focused52 groups, changed-file analysis, normal CLI and independent emitted reuse pass; broad51.1/54.3 remain deferred. Peer Perl malformed-branch repair2.1.3 is next.

The internal body view preserves authored statement nodes and groups only enclosing switch branches, with nested marker switches kept intact. Resolver/runtime use the full body; cases/default remain descriptive and legacy cases-only caller IR retains its path. Adjacent case/default brace continuations had been Raw in the body and reparsed only by the old projection; the first implementation exposed five such gaps, then the shared splitter repair closed them. No intermediate working-tree replay is claimed. A narrow normal-route review also confirms marker-outer attached cases are ignored by the body-null filter, yielding9 instead of7; existing2.9 owns this separate selection repair after2.1.3, with book/card disclosure. Statement/value execution reuse the existing evaluators; no AST/generated fields change. The final35-group rerun sharpens misleading caller projection, pre-selector malformed-body, contextual-final-block and deferred-dependency controls. Generated-plan runtime errors keep their existing generated wrapper. Necessary task-capacity edits only condense duplicated completed prose; prior declarations and requirements remain.

## 2026-11-20 — lock complete Dart attached-switch expectations

DART-STARTUP-READING.2.1.1 freezes26 authored semantic/diagnostic/span cases before repair. Perl107 reference assertions pass; Dart reports16 known target gaps. Preserve ordinary statement ordering and supported marker/mixed branches; reject duplicate defaults and malformed branch headers. The book labels implementation2.1.2 pending. Perl malformed-branch follow-up2.1.3 is scheduled after it; broad verification and maintenance stay deferred.

The first Perl probe leaked a slurp-scoped record separator into Get; discard its uniform zero output. Corrected normal16-source and public lowering probes distinguish the intended complete-body behavior from residual host-shaped duplicate defaults and malformed no-op branches. The retained producer scopes input loading, executes valid lowered actions and independently slices diagnostic spans. Parse errors use scalar offsets; existing contract diagnostics retain UTF-16 offsets. This intake changes no runtime; the explicit Dart oracle stays RED until2.1.2. Narrow duplicate completed task narratives were shortened solely to fit the existing collection cap; declarations and acceptance requirements remain.

## 2026-11-20 — preserve rejected source before validation

Dart2.6 replaces two selective failure branches with Raw retention except for the established lifecycle-I header-shaped diagnostic compatibility case. The body-fluent adapter forwards the parsed remainder; no ASCII method or AST/generated-format expansion occurs. Parsing remains inspectable, while default validation/compilation rejects malformed text. Seven of21 intake controls were RED; source63 and staged6 tests now pass. Exact LF/CRLF/Unicode closing-line origins, restored Raw, normal CLI failures and distinct fresh emitted reuse are frozen. The header exception is checked against the actual FormatException message/source/offset from direct ActionIR, alongside the existing recursive-observation contract. Deferred51.1 now explicitly owns full Dart/source-tail verification after the agreed product set; it is not activated here.

## 2026-11-20 — bound Dart compact calls to their argument scope

Dart2.7 removes duplicate completeness/counting scanners and empty-call fallback. Full suffix lookahead preserves genuine multiline grouped/class literals; an incomplete regex-first candidate retries earlier closes using bounded argument syntax, without evaluating helper effects. The same-line chain parser retains detached statement boundaries and existing action continuation ownership. Body loops keep a remainder origin separate from the next unread-line floor; speculative attached conditions commit their cursor only with a complete body. Shared literal ends preserve whitespace inside multiline Strings/patterns while trimming outside indentation. Initial3, closing-origin2 and slash2 RED controls plus braced-space CLI loss precede final78 passing focused tests. No complete historical working-tree replay is claimed. Public AST/generated formats and dependencies stay unchanged; broad admission remains deferred.

## 2026-11-20 — share Dart action literal boundaries

Dart2.2.2 moves the existing ActionIR regex-start classifier into an internal shared scanner. Outer collection scans complete source so quote/regex state and slash lookahead survive physical lines, then preserves existing per-line code trimming, normalized source and cursor advancement. Independent lifecycle validation uses the same lexical brace offsets and rejects a close-before-open prefix. Source capture and programmatic validation had separate RED controls. Final56 focused tests include a fresh emitted process with repeated execution; the ordinary file CLI confirms the authored example. Quoted controls establish blind-edge array versus action/bare scalar results. No public AST or generated format changes; broad admission and compact2.7 remain separately owned. An intermediate cross-rule division/regex mispair was reproduced and fixed before landing: ambiguous incomplete boundaries retry earlier closes against bounded action syntax; complete regex-first bodies keep precedence.

## 2026-11-20 — resolve boundaries with complete continuations

Rust54.2.2 replaces the ordinary scanner terminator heuristic with lazy regex-first boundary alternatives, sharing visited lexical states/end positions. Rule capture checks complete expression syntax plus recognized rule-item continuation. Expr statement frames retain combined slash/brace choices on the heap and memoize exhausted suffixes; projection Parsers must inherit selected choices or reconstruct truncated metadata. Grammar-backed balance fallback applies only to uncertain lexical counts; negative prefix depth closes the observed legacy }{ false PASS. Core4, prefix1 and projection1 RED controls precede the fixes; final57 focused groups pass. The emitted oracle uses distinct flat4/eager3 values and reuse. Public/serialized formats and dependency boundaries stay unchanged; broader admission remains51.1/54.3-owned.

## 2026-11-20 — share lexical brace rules across source and AST validation

Rust54.2.1 replaces per-line quote reset with a private full-source scanner shared by collection and balance validation; compact argument scanning reuses its delimiter readers. SourceLines borrows text and indexes physical line starts without repeated suffix joins. Core7 RED isolates capture and independent validation; final7/5/emitted1 plus compatibility27 pass. Initial infix-division and bare-edge follower assumptions were outside the grammar, confirmed by public controls. Newline division followed by /}/ remains a compound boundary: complete CodeBlock::parse accepts it, outer capture truncates before its pattern close. Own next54.2.2 before parent completion; do not weaken regex-first continuation or claim broader admission.

## 2026-11-20 — retain regex operands before interpreting brace tokens

Perl54.1 preserves CURLY_BRACE's open/close token indices and adds slash/comment candidates. Operand context plus existing MethodExpr slash-call and literal-end rules advances over a regex without swallowing numeric division. Every shared brace caller slices original text. Bare-edge blocks had a separate recursive regex and now consume the same tokens after their unchanged target head. Quoted escapes/newlines and source origins recur. Later rule-regex/quoted slashes cannot close an earlier numeric operand. A narrow Validation variable-operand guard preserves spaced scalar division; prior regex-first and final-call controls remain selected. Initial probe/test harness failures earn no complete baseline proof. Fresh emitted execution uses stdin, leaving no generated source file; distinct attached-tail9 and wider parity remain owned.

## 2026-11-20 — retain the tail before validating its actual line

Header53 had two boundaries: parse_inline_body dropped an unrecognized remainder, and validation compared multiline suffixes only with the opening line. Share the existing body retainer, then derive the block's closing line from retained source without changing AST fields or unrelated Raw policy. A final normal CLI plus authored RED exposed marker-only compact multiline tails; reject them with Parse at the known closing line without inventing AST provenance. The existing body loop already advances correctly; no mechanical cleanup is needed. Package-scoped formatting avoids read-only dependencies. Initial harness compile/output-filter failures earn no behavior proof; authored core RED and final focused routes establish the repair. First commit routing rejects compaction of prior verification declarations; restore those exact declarations and shorten narrative duplicates only.

## 2026-11-20 — preserve source through each compact boundary

Perl52.5 has two product boundaries: Bootstrap CHAIN/renderer capture and ActionIR condition scan/extraction/brace location. Reuse MethodExpr's helper-pattern view only for nesting, then slice original text; callbacks retain exact authored matches. The earlier optional-if-only diagnosis could not explain plain return capture and is corrected in the canonical card. Public lowering distinguishes complete expressions from already truncated spans. Focused proof includes independently loaded emitted packages, not a fresh-process claim; full51.1 stays deferred.

## 2026-11-20 — share boundaries without losing slash-call identity

Rust52.2 reuses existing quote/regex skipping for argument completeness and extraction, with the expression parser's narrow slash-call lookahead before regex skipping. Blind slash skipping can swallow a subsequent fluent method; compact null versus braced3 exposes it. Escaped-string values retain existing semantics under SUPPORTING-SOURCE-READING.2.4. Public Perl controls separately isolate compact regex capture before lowering;52.5 owns that product repair. No generated proof payloads.

## 2026-11-20 — preserve helper identity before operand evaluation

Cat51 has two boundaries: reject invalid Rust free arities before evaluating operands, and retain helper identity when Perl arity recognition fails. MethodLowering previously tried a same-named codeblock variable before unsupported-helper handling; a cat-only guard preserves existing helper precedence. Public lowering probes and the shared normal example distinguish both failures. Keep valid calls eager even when a fragment is null. No source snapshots or proof archive.

## 2026-11-20 — keep fluent termination separate from optional recognition

Rust52.1 preserves horizontal arguments and propagates genuine unclosed-call errors through Result; Option still means unrecognized syntax. Balanced quoted/regex extraction stays52.2-owned. Existing marker/line provenance is preserved, without claiming full compact-call bytes. Regression fixtures exercise normal CLI/native/reconstructed/generated-plan routes; no proof archives.

## 2026-11-19 — separate metadata coverage from semantic artifact classification

TYPE45.3.6.0: Complete Git metadata and literal references identify candidates, not regeneration or source authority. Stream bounded text bodies with Git identities; independently check matching-file coverage with native grep. Preserve unclassified archives/patches until producer/input review. Intake/limits: `docs/checkpoints/generated-candidate-inventory-2026-11-19/REVIEW.md`.

## 2026-11-19 — verify each copied profile against its authored publisher

TYPE-REFERENCE-BOOK.1.2.23.4.45.3.5: Five loader publishers select52 monitor channels then derive root manifests. Independently verify copy/index bodies/modes, five captured authored Git inputs and exact manifest serialization per cohort. Six static/probe readers use other retained inputs; unchanged results are not full fresh-clone or original native replay. Current generation is separate. Preserve all local files; published-history planning stays45.3.4-owned. Recipe: `docs/checkpoints/generated-loader-monitors265-2026-11-19/REVIEW.md`.

## 2026-11-19 — separate missing historical output from invalid available evidence

TYPE-REFERENCE-BOOK.1.2.23.4.45.3.3: A generated manifest is not an independent population oracle. Native original88d58986 accepts empty and duplicate-target manifests; repaired3acce81 requires52 expected targets before reading available copies. Strict absent telemetry refuses2; an explicit option reports PARTIAL0 for a wholly absent cohort, retaining refusal of incomplete/corrupt present data. Fourteen native fixture observations and exact real healthy output pass. Original authored source stays in Git; synthetic fixtures and generated proof stay ignored. Current generation is separate from original observation replay. Recipe/limits: `docs/checkpoints/generated-lua-monitor53-2026-11-19/REVIEW.md`; original4.2/SESSION5 gaps and published-history45.3.4 remain open.

## 2026-11-19 — distinguish copied monitor profiles and generated manifests

TYPE-REFERENCE-BOOK.1.2.23.4.45.3.2: Do not infer a61-file profile from a neighboring publisher. November16 qualify.py copies62 sidecars then writes identities.json; November17 filters object-table channels and the plain pack log, leaving52. Recompute the manifest from copied payload hashes/modes and compare both source capsules against independent authored Git revisions before untracking. All115 local files and11 current source witnesses remain exact. Native controls/current generation/readers pass; generated channels stay ignored. Both directories already exist in cached origin3e04, so current tracking repair cannot erase their published blobs. Parent45.3/plan45.3.4 owns coordinated history repair; no rewrite or full native/historical replay credit. Recipe/limits: `docs/checkpoints/generated-review-monitors45-2026-11-19/REVIEW.md`.

## 2026-11-19 — make task source authority independent of generated caches

GENERATED-TASK-INDEX.1.1: Keep authored partition choices and expected historical Git identities in declarations; derive existing v1 counts/hashes in memory. A captured index supplies immutable blobs to native consumers, including history-owner exclusions. The actual old gate reads healthy working text and misses a staged original-ID loss; source-snapshot validation distinguishes it. FD-anchored atomic output refuses symlinks, hardlinks, temporary collisions and nested repositories. Maintained tests use actual staged input identities rather than frozen mutable counts. Source-backed admission preserves prior control populations without new source snapshots; historical native gaps retain TYPE4.2 ownership.

## 2026-11-19 — preserve historical partition constraints before output untracking

GENERATED-TASK-INDEX.1.0: FUTURE/SESSION records mix derived current snapshots with authored partition and original-source constraints. Retain only those required choices and expected Git identity under doctrine/task_partitions/; compute source-slice/root/current hashes from authored inputs. Independent complete-output comparison against Gitd637 and13 changed-input refusals qualify all three profiles. Existing lookups remain15/15, with23 source/output witnesses unchanged. These are prepared source declarations; live consumers still read old indexes until.1.1 integration. No generated source-body or index snapshot is added.

## 2026-11-19 — distinguish authored admission inputs from generated task indexes

GENERATED-TASK-INDEX.0: A reviewed epoch selection and expected Git source identity constrain readers; producers consume that authored input without rewriting it. Original narrative bodies come from authored Git, with no new snapshots or copied reports. Verification-only projection preserves every other byte, unlike the faulted generic projector. The TYPE index is independently derived, yet its updater reads that output first: private healthy0/missing-output2 with sources exact. Bootstrap/consumer repair belongs to.1 before verified untracking; other families require unique-input classification. Existing unsupported inline legacy roots remain under TYPE23.4.8; no parser change or renewed historical native credit.

## 2026-11-19 — verify copied profiles through private candidate indexes

The two publishers omit the plain progress log, giving61 files each. Coherent capsule metadata cannot hide a body differing from authored Git. Private candidate configuration hashes match final staging; actual force additions reject without changing the real index. The first root .gitignore read hits the older nested-only contract; an explicit bounded no-follow FD adapter fixes this local auditor. Generated reports stay ignored; exact old/prototype/native replay remains qualified. Owner TYPE-REFERENCE-BOOK.1.2.23.4.45.3.1.

## 2026-11-19 — extend indexed declarations while preserving historical source stages

TYPE-REFERENCE-BOOK.1.2.23.4.45.3.0: Keep the historical base declaration unchanged; reviewed owned source shards extend it. Read regular immutable objects from one index snapshot, with bounded strict schemas and portable relative patterns. Actual predecessor acceptance and Windows-drive omission are RED; final18 controls and family force-add0/1/0 pass with private objects/worktree views and an unchanged real index. A source-backed Git457 stage restores old detector/test images before the prior monitor/policy/RAM stages, retaining714/14/14 controls with12 new denials. Only62 verified copied sidecars lose tracking; all local bytes and five authored Git inputs survive. Existing reader0 and fresh native62/5 are distinguished from historical replay/native closure. Exact staged canonical CI governs landing. Recipes/limits: docs/checkpoints/generated-monitor-telemetry45-2026-11-19/REVIEW.md.

## 2026-11-19 — bound outgoing monitor retention

TYPE-REFERENCE-BOOK.1.2.23.4.45.2.2: Stream the actual Git pack without default raw retention; keep one bounded atomic latest receipt and leased diagnostics. Explicit --retain-pack preserves required consumer bytes locally. Final public146696756-byte/hash match at22 ahead, latest3/run absent; recurring three native measurements/six controls/exit71 and28 private refusals PASS. Real crash debris is fixed with managed publication temporaries. Completed native7440 checks are recovered after a disclosed post-reader TypeError; only consumed case packs/index293602904 logical bytes removed. Exact Git source preimages preserve historical monitor counts;14 separate CI stage denials retain prior714 governance controls. Authored metadata only, no generated payloads. Exact staged canonical CI governs landing. Recipes/limits: docs/checkpoints/monitor-retention45-2026-11-19/REVIEW.md.

## 2026-11-19 — remove verified history-fixture source copies

REPO-HYGIENE.24.2: Removed716184 distinct single-link copies of88 canonical Git history inputs after full byte/identity and host-liveness checks. Exact final226789 entries preserve102884 regular payloads/logical identities,120965 directories and2940 symlinks. Twelve controls/ten refusals and public post-disposal41 checks PASS; managed run absent/legacy588 unchanged. Legacy gdu61.20 ->2.33GB; root269986222080 ->211270926336 bytes, with local output overhead and physical-space limits explicit. First private liveness scope/count labels and active-root guard are qualified before disposal; original local observations remain. No generated payload/archive is tracked. Unmatched classification24.4 and checker24.3 remain scheduled; P1 bounded retention45.2.2/output45.3 follow. Recipes: docs/checkpoints/REPO-HYGIENE.24.2/REVIEW.md.

## 2026-11-18 — bound history-fixture lifetime and protect report destinations

REPO-HYGIENE.24.1: The committed helper passes41 checks but leaves a104124416-byte fixture outside managed cleanup; its pure report validator also accepts README.md. Allocate fixtures only inside the validated live managed run. Require fresh ignored reports outside scratch and create exclusively through checked directory handles. Final41 semantic rows match the baseline; success/default failure clean up, requested failure retention survives then purges only its isolated run, and all reports survive. Thirteen path/ownership/overwrite controls pass. Existing legacy copies remain for verified-only .24.2 classification. Exact staged canonical CI governs landing; no generated reports or snapshots are committed. Recipes and limits: docs/checkpoints/REPO-HYGIENE.24/REVIEW.md.

## 2026-11-18 — regenerate and clean the Rust target

TYPE-REFERENCE-BOOK.1.2.23.4.45.2.1: Removed original822736 target names/42762395648 allocated unique file bytes after fresh six PASS; stores/dependency preparation preserved. One focused reproduction passes six again, with all3708 payloads/full metadata exact across cleanup. Later six allocation-only transitions preserve every payload/logical stat field; actual payload/inode corruptions reject. Per-path byte proof replaces the invalid allocation-as-identity assumption; original aggregate refusal remains disclosed under4.2. Current target1.98GB; dated root du265335283712 bytes, about95.78GB lower than before monitor cleanup by that method. No physical/APFS net-space or full Rust/native admission. P1 fixture leak REPO-HYGIENE.24 follows. Evidence: docs/checkpoints/rust-target-cleanup45-2026-11-18/REVIEW.md.

## 2026-11-18 — retire verified inactive diagnostic packs

TYPE-REFERENCE-BOOK.1.2.23.4.45.2.0: Removed52 verified generated PACKs after producer stream hashes and final identity/lsof checks:55471996809 logical/55472107520 allocated metadata bytes; eight excluded packs unchanged. Current monitor regenerated146735949 bytes/18 ahead at4c6. Real corruption/link/boundary/held-file/replacement/unlink controls pass. Earlier cohort archive plans superseded by policy0140; authored recipes retained, historical raw replay unavailable. Cargo207.2GiB dry-run counts hardlinked names; unique target allocated42.76GB, not207GiB recoverable. Rust45.2.1 then P1 fixture leak REPO-HYGIENE.24 precede retention/audit. No physical/APFS or native admission. Evidence: docs/checkpoints/local-monitor-cleanup45-2026-11-18/REVIEW.md.

## 2026-11-18 — keep generated artifacts out of Git

TYPE-REFERENCE-BOOK.1.2.23.4.45.1.1.1.0: Adopted GENERATED_ARTIFACT_POLICY.md and global instructions for Codex, Claude Code and Gemini CLI. Registered an index-based guard with actual forced-add RED/authored-source GREEN; removed automatic Knowledge Map staging and regenerate it locally. Removed verified monitor archives/payloads, ten CPython cache files and canceled current-case generated additions from tracking, retaining authored sources and all local files. Replayed only17 unpublished commits, rebinding epoch pointers to identical source blobs; cached origin/main unchanged. Same monitor recipe:1100581449 ->146541681 bytes before the corrective commit. Unclassified checkpoint candidates remain owned45.3; no published-history rewrite or physical-space claim. Canonical CI is required for landing.

## 2026-11-18 — retain operative fields in a v1 task-data epoch

TYPE-REFERENCE-BOOK.1.2.23.4.44.0: Field-preserving v1 data epoch retains180 IDs/all88 unselected bodies/every non-Verification byte and complete prefix/frontier/125283-byte tail. Exactly92 closed fields renew37716 bytes. Nine controls/93 exact public queries/seeded29-epoch native587-to679 validation pass; canonical parser retains143 Scope inputs and detects a changed Scope. Reading stays deferred89/143; tools/CORE/format/caps unchanged. Parent admission44.1/shared operative-field guard44.2 and39/41 remain open. Evidence: `docs/checkpoints/task-capacity44-fields-2026-11-18/REVIEW.md`.

## 2026-11-18 — recover the bounded largest-pack seed

TYPE-REFERENCE-BOOK.1.2.23.4.45.1.1.0: Frozen52 older main estimates total55471996809 bytes; selected largest1499665864-byte source independently restores through50923 ranges/1524 recipes/670490328 payload bytes. Eight corruptions/actual-original order RED pass;662 native dictionary stdout bodies recover by verified Git identities. Actual encoder-work denial passes and restores both sidecars/alias after an initial strict sidecar refusal. Originals intact; remaining51 cohort members and canonical45.2 admission/disposal stay open. Evidence: `docs/checkpoints/monitor-cohort-seed45-2026-11-18/REVIEW.md`. First hook aggregate refusal is retained; only new prose is routed with exact reconstruction/four controls, accepted predecessors unchanged. Capacity44 precedes further growth, then new-monitor retention/reuse under45.1.1.1.

## 2026-11-18 — qualify exact two-pack byte recovery

TYPE-REFERENCE-BOOK.1.2.23.4.45.1.0: Two dated monitor packs independently restore175920419 original bytes; qualified2841 ranges/121 recipes/47583349 payload bytes, excluding supporting evidence and existing Git dictionaries. Eight semantic controls, actual-original ordering RED and native private-cap ordering pass. Original conservative epoch/refusal retained; originals untouched. Full cohort45.1.1 and canonical disposal45.2 remain open. Evidence: `docs/checkpoints/monitor-pack-recovery45-2026-11-18/REVIEW.md`.

## 2026-11-18 — qualify retained outside-link loss before compiler-cache disposal

TYPE-REFERENCE-BOOK.1.2.23.4.45.0: Removed1410 closed/unbound compiler-cache inodes:6585719947 logical/6588628992 allocated metadata bytes;25720 other entries retained. Rust6 passes with both old caches unavailable. Eight outside-link losses independently qualified; selected inodes original-exact, retained post-Rust stat identities exact. Twelve private/ten transition/five recovery controls pass; roots restored/no quarantine. Recreated cache retained; no physical/APFS net-space or full native claim. Evidence: `docs/checkpoints/compiler-cache-cleanup45-2026-11-18/REVIEW.md`.

## 2026-11-18 — keep raw source gaps and actual oracle inputs explicit

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.2.1: PPI token/statement content omits heredoc bodies, as the existing source-token card records. The refused roundtrip instrument is preserved; distinct companions retain1002 opaque source gaps. The source-mutation oracle must inspect actual changed request text. The final authored shadow-lineage control rejects despite healthy source bytes/spans. Full native/physical custody remains4.2/SESSION5. Evidence: `docs/checkpoints/perl-root-source-anchors-2026-11-18/REVIEW.md`.

## 2026-11-18 — own further task capacity while preserving scope-bearing records

TYPE-REFERENCE-BOOK.1.2.23.4.43: Ten independently qualified commentary-only data epochs preserve52 IDs/all current contracts/open bodies/prefixes/tails;37 pointers renew9383 bytes. All62 public original-source queries and80 controls pass. Scope-bearing Conformance stays unchanged; further safe capacity is owned44. Historical audits/tests/retirements/reading remain historical; no tool/cap or native admission change. Evidence: `docs/checkpoints/task-capacity43-2026-11-18/REVIEW.md`.

## 2026-11-18 — separate root context from conditional path interpretation

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.2.0: Preserve root-parent contracts and every old ordered node/body; split plan0/source anchors1/conditional constructions2/reconciliation3, with capacity43 first. Existing TYPE index guard independently accepts the retained index and rejects canonical oversize at its exact bound. No new path/binding/fixture or runtime admission. Evidence: `docs/checkpoints/perl-root-qualification-plan-2026-11-18/REVIEW.md`.

## 2026-11-18 — keep closed source expressions separate from variable bindings

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.1: Preserve159 sources/322 IO/open192. Closed direct34(input32/output2),52 unbound initializer candidates/one closed/no corpus constructor request;33 conditional targets equal earlier32+baseline bytes/modes. Twelve inert specimens, actual source RED and11 evidence controls/current pass. No new fixture coverage or binding/root/native/registration admission. Evidence: `docs/checkpoints/perl-closed-path-expressions-2026-11-18/REVIEW.md`.

## 2026-11-18 — separate Variable-family trees from standalone initializers

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.0: Preserve all159 sources/322 inherited IO and helper fields. Add full322 statement trees/192 bounded operands/10128 Variable-family nodes;88579 leaf spans/eight authored specimens/changed-source RED/ten corruptions pass. Refine direct-open work into structure0/closed expressions1/root qualification2/reconciliation3. No finite path or native/semantic admission. Evidence: `docs/checkpoints/perl-direct-paths-2026-11-18/REVIEW.md`.

## 2026-11-18 — separate task-data recovery from wildcard input custody

TYPE-REFERENCE-BOOK.1.2.23.4.42: Six source-qualified data epochs preserve33 IDs/all CORE, complete unselected bodies/prefixes/tails;25 commentary pointers renew9649 bytes and39 source queries recover exact originals. Independent48 controls pass. Original audits/tests remain historical; wildcard/native custody4.2, legacy8 and guards39/41 remain open. The original native traceback is preserved losslessly after an actual portability refusal; the unchanged focused path gate and independent channel bridge pass. Evidence: `docs/checkpoints/task-capacity-six-2026-11-17/REVIEW.md`.

## 2026-11-17 — keep finite path candidates separate from evaluated IO

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.0: Preserve the finite-path parent and every old task contract. Ordered slices own direct-open constructions, helper/caller target candidates and complete reconciliation. Inherited source/site/helper populations and all unresolved/generated/semantic/native limits remain; this plan executes no inspected helper and resolves no path. Evidence: `docs/checkpoints/perl-finite-path-plan-2026-11-17/REVIEW.md`.

## 2026-11-17 — qualify every task definition before narrative extraction

TYPE-REFERENCE-BOOK.1.2.23.4.40: PHASE6-DOCUMENTATION epoch preserves9 ordered IDs/all CORE, one full unselected body, prefix and entire15683-byte frontier/tail. Eight commentary pointers reduce26685 to23730 bytes, renewing2955. All ten public queries, independent seven controls and current target/manifest check pass. MEDIUM projection loses two indented definitions; source unchanged, excluded and guard/history audit41 owned. Original May claims stay historical. Root-only ID inventories miss indented definitions. The pure MEDIUM projection and nested/flat distinguishing controls are retained; no MEDIUM migration occurs. Default historical reader uses retained after-images; optional current mode is separate. Legacy commit/status contradictions route to8 without changing old claims. Evidence: `docs/checkpoints/task-headroom-qualified-2026-11-17/REVIEW.md`.

## 2026-11-17 — retain argument groups and phase-family boundaries

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.1: Retained159 sources/322 IO sites:128 file-read source routes,83 named read-helper definitions,81 adjacent-formal and one direct-argument relation. All342 matching Words remain:83 declarations/14 keys/243 same-source named call forms/two without a bounded formal relation. Of243 caller relations,172 have a syntactically scalar prefix and71 remain missing/list-expansion unqualified. Twelve source specimens plus phase control, actual formal-swap RED, nine evidence controls/promotion RED and current159 pass. No evaluated path, callee, phase or runtime/admission closure. Source groups do not establish evaluated arguments or dispatch. A native0 pos collision returned null locations; exact rename/opcode/source oracle repairs the extractor. Original reader wrongly required sub at every Sub-family source head; actual two BEGIN entries and a controlled Scheduled isa-Sub query qualify the reader, with original RED retained. Preliminary/direct-argument extension and every producer epoch remain distinct. Staged whitespace repair uses an exact archived-source landing bridge; controlled native outputs remain identical. Evidence: `docs/checkpoints/perl-read-helper-sites-2026-11-17/REVIEW.md`.

## 2026-11-17 — separate helper formals from finite caller target paths

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.0: Preserve the full helper/caller parent contract and all159 inherited sources. Ordered children own formal/open/call-site qualification, finite literal/root/File::Spec target paths, then reconciliation. All unmatched, library/process/generated, broader semantics and native/registration owners stay open; no new source classification or execution. Default plan recovery uses retained after-images and clean-base Git inputs; optional current mode is a separate pointer boundary. The earlier plan-reader drift is not repeated. Evidence: `docs/checkpoints/perl-helper-caller-plan-2026-11-17/REVIEW.md`.

## 2026-11-17 — preserve negative source results and dynamic quote context

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.1: Bounded single-my literal source pass:159 sources/322 IO sites/192 opens/3218 quoted variable statements/188 literal declarations; no new nonadjacent binding, one adjacent baseline preserved and122 unresolved file operands retained. Eight source specimens, actual intervening-write RED, eight evidence controls and current160 input identities pass. No source program executes; broader semantics/native/registration admission remains open. The retained wide declaration census preserves841 raw symbol cooccurrences; these are deliberately not bindings. A quoted key inside an INC lookup remains a dynamic expression. The original verbose reader/result and exact bounded-output delta are retained; result values remain identical. Evidence: `docs/checkpoints/perl-nonadjacent-literals-2026-11-17/REVIEW.md`.

## 2026-11-17 — qualify exact epoch fields and own legacy dependency loss

TYPE-REFERENCE-BOOK.1.2.23.4.38: Existing MDBOOK-VARIANT-AGNOSTIC epoch preserves8 IDs/all CORE/two complete bodies/full18599-byte tail; six pointers renew6521 current-text bytes. All nine public queries, independent ten-control recovery and current target/manifest check pass. The actual legacy dependency alias RED/canonical GREEN is excluded here and owned by pending39; no shared tool, cap, runtime or original book-proof change. Larger source proposals and the actual failed legacy-field preservation probe remain intact; current writer uses only qualified canonical contract fields. Guard39 is P2 after agreed coverage, earlier before any epoch needing that legacy dependency spelling. Evidence: `docs/checkpoints/task-headroom-closed-2026-11-17/REVIEW.md`.

## 2026-11-17 — retain exact publication proof and resume source work

TYPE-REFERENCE-BOOK.1.2.23.4.30.2.1: Published checkpoint3e04f083 after the exact default canonical gate and normal hooks. Fresh Git/API/local refs agree; hosted runs0 matches disabled CI. The local outgoing estimate was1499665864 bytes, not wire size. Historical event recovery and six controls pass; source discovery/registration/native admission and monitor gaps remain open. The parent manual list omitted37; this handoff repairs37/new38 using bounded public-query proof. This later focused record needs fresh canonical proof at its own next push. Evidence: `docs/checkpoints/publication-outcome-2026-11-17/REVIEW.md`.

## 2026-11-17 — keep checkpoint publication separate from admission closeout

TYPE-REFERENCE-BOOK.1.2.23.4.30.2.0: Prepare the exact staged checkpoint and align the public budget paragraph with the received director clarification. Full canonical CI and normal hooks remain mandatory; original discovery/registration/native-admission owners stay open. No push or new test/coverage/wire metric is claimed by preparation. Exact staged-candidate receipt and normal hooks gate this canonical leaf. Actual publication observations belong to push/outcome1. Evidence: `docs/checkpoints/publication-checkpoint-2026-11-17/REVIEW.md`.

## 2026-11-17 — reuse the exact clean-base index input without copying its full packet

TYPE-REFERENCE-BOOK.1.2.23.4.37: Two public Git commands independently supply the actual index stream and the retained clean-base tree. Sorted mode/object/path rows reconstruct the exact stage0 input; bytes/SHA256 agree before the scanner interprets it. An actual stage-byte input alteration is RED, and six evidence controls reject. Historical source inputs remain recoverable through Git; physical index/native/library/kernel closure remains4.2/SESSION5. No artifacts removed. The director reply prioritizes checkpoint publication after current37/full CI, allowing a little below or above1.5GB. Source1 resumes after the checkpoint; original discovery/registration/native admission stays open. The original helper-plan reader refuses the real live-state handoff; default recovery now binds accepted36428fa1 while explicit current mode stays distinct. Old RED/new historical GREEN/current RED and original sources remain retained. Evidence: `docs/checkpoints/artifact-review-2026-11-17/REVIEW.md`.

## 2026-11-17 — preserve the full helper-path obligation while splitting work

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.0: The parent remains active and its Goal/Acceptance/Continuation are preserved byte-for-byte as field values. Child source grammars must retain every unqualified site, source condition and target identity; they do not establish evaluated Perl values or callee/alias/phase semantics. Committed inputs are reused through Git revision/blob/SHA256 identities rather than duplicate source archives. Only the newly activated task image and producer need new before-images. Evidence: `docs/checkpoints/perl-helper-path-plan-2026-11-17/REVIEW.md`.

## 2026-11-17 — separate scalar captures and non-open IO from file inputs

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.1.2: Lexical source shape separates35 scalar-backed output declarations from file paths, and a named support process pipe from file reads. The nine non-open Words are two glob, two opendir, two readdir, two pipe and one sysread sites;121 readline syntax sites use source handle names. These are declaration/candidate roles, not proof of resolved builtins, handle origin, reachability or execution. The earlier34 literal sites remain exact. All122 unresolved file operands and130 non-open sites continue with the helper/library lane; generated/inline and independent semantic/native owners remain open. The first incorrect artifact lookup failed before lexical observations; its sources and original channels survive. Corrected capture and separate current review pass. Startup shared policy digests match the recorded October23 values; due cleanup remains November16 10:59UTC, still under24h. Evidence: `docs/checkpoints/perl-other-io-2026-11-17/REVIEW.md`.

## 2026-11-17 — bound variable initializer source bindings

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.1.1: Restricted quote contents are source strings, not evaluated Perl values. The grammar accepts an adjacent single lexical-my initializer in the same PPI parent as a guarded three-argument open; all other forms remain explicit. Original145 sources and15 named contexts deduplicate to159. All191 original open identities match the earlier census; the added support supplies one further open site. The qualified legacy_native_path read supplies stored historical JSON/stdout for comparison, while the parent source selection count remains2. Inserting an intervening assignment in a controlled source removes the first binding at lexer exit0, rejecting the old oracle. No test/helper/child body executes and no historical baseline verdict is refreshed. Evidence: `docs/checkpoints/perl-variable-literal-qualification-2026-11-17/REVIEW.md`.

## 2026-11-17 — preserve closed staged contracts and parent routing

TYPE-REFERENCE-BOOK.1.2.23.4.36: Independent source planning and actual epoch output agree on13 closed narratives. All CORE fields,15 ordered IDs, two unselected bodies and the complete19108-byte frontier/tail remain exact; all16 original-source public queries and ten effective mutations pass. One prior historical target binding remains unchanged. The current parent field omitted already completed35; links35/36 now match three actual public queries and reject two missing-link controls. Previous literal-open failed/partial and successful normal attempts remain distinct; only the complete retry is reused. No tools, limits, source behavior or original SDK verdicts change. Evidence: `docs/checkpoints/task-headroom-staged-2026-11-17/REVIEW.md`.

## 2026-11-17 — keep literal inputs and output declarations distinct

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.1.0: A source Word is first qualified by token context, then by an explicit literal-mode/path grammar. The retained191 open sites partition into34 accepted and157 unmatched; all145 source bodies remain. Thirty-two read targets are captured, while two fixed .linkedspec-data output declarations supply no artifact input or production credit. Variable paths, scalar-backed handles, concatenations and other IO remain follow-ups. Five manual source oracles cover quoting, methods/heredocs, qualified words, scalar references and excluded paths. Actual mode promotion changes classification to two outputs and rejects the old read/write oracle. Complete independent Perl semantics and external/native closure remain3.2/4.2/SESSION5. Evidence: `docs/checkpoints/perl-literal-open-qualification-2026-11-17/REVIEW.md`.

Book verification also retains a refused correction caused by reading JSON display escaping as source bytes. Native od confirms one ASCII92 in source/render and rejects an actual two92 control; the original published paragraph remains unchanged.
