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

## 2026-11-21 — migrate Dart regex adapters to owned views

DART-STARTUP-READING.2.25.2 implements ADR0142: exported RuntimeRegexPattern/RuntimeRegexPatternMatch retain metadata/named members over Pattern/Match, while bounded adapters stop implementing deprecated SDK interfaces. SDK-input const constructor declarations remain; fromPattern copies compiled views. Explicit SDK result annotations migrate as documented. Alternation, helper and staged-probe seams use the owned types without schema/format/DSL changes. Fatal package analysis is clean; five-file format repeat0, focused93/7 consumers, unchanged five-record public output and book3/assertions/render PASS. Full25.3/24.2 and3.2/51.1 remain. Exact .1.11 narrative is preserved in the existing card under unchanged caps. Next non-writing gate24.2 before full SDK admission.

## 2026-11-21 — honor Dart structural regex case options

DART-STARTUP-READING.2.25.4 fixes valid ignore-case misses in fixed/variadic function and shared lifecycle prefixes. Requested case sensitivity now reaches per-instance prefix regexes; patterns, bounded scanners and other option handling remain unchanged. Initial14 regressions give5 default controls PASS/9 RED; repaired14 plus matching/Unicode/same-line dependents PASS28. Source/restored/generated substitutions and two fresh emitted modules reused twice pass. New test strict analysis, repeat format0, public producer, exact book example and rendering PASS. Matching analysis retains only the two SDK warnings owned25.2; full25.3/24.2 and3.2/51.1 remain. Exact .1.10 narrative is preserved in its existing card under unchanged caps. Next implement ADR0142 in25.2; entry decision remains separate.

## 2026-11-21 — qualify Dart regex adapter compatibility

DART-STARTUP-READING.2.25.1.0 retains public SDK-typed caller and type-view producers, complete internal matching/helper/provenance/carrier inventory, and a Pattern-only static counterexample. Type views preserve ordinary SDK identity and construction in the isolated prototype; explicit SDK annotations still need migration. Original25.1 requires an engineering contract, not a new user-approval gate;ADR0142 records it in this slice before implementation. P1 case-option defect25.4 is owned and scheduled. New tools/format, matching11 and book PASS; full analysis remains RED2. Production/current tests are unchanged. Exact .1.8/.1.9 narrative is preserved under unchanged caps; full25.3/24.2 and3.2/51.1 remain open.

## 2026-11-21 — correct six Dart formatter fixtures

DART-STARTUP-READING.2.24.1 applies formatter3.1.13/language3.9 layout only to the six owned tests. Non-writing RED/repeat GREEN, exact comment/literal/token and AST-shape controls against the activation source, and47 affected tests PASS, including existing independent emitted routes. Five inputs match historical hashes; source_emitter uses the current authored Count-guard baseline. All hunks reviewed; no runtime, SDK, contract, analyzer or gate change. Book/card/live sync; exact .1.7 narrative preserved under unchanged caps. Next SDK25.1; non-writing gate24.2, complete25.3/full3.2/51.1 and entry decision remain open.

## 2026-11-21 — restore observation policy diagnostics before handler compilation

DART-STARTUP-READING.2.4.3.2.6 validates canonical observation events before the affected handler eval, using the same policy as final-table validation. Both compiler reporting layers retain portable target/operand/arity context. Malformed and unused observers admit no parser, descriptor or emitted module; genuine invalid-handler rejection remains. Original observation groups3/4 RED; final observation/failed-handler/transaction/generated-source consumers PASS93 across4 files, including clean-process rejection/emission. Syntax/book PASS. Exact completed .1.6 narrative moves to its existing canonical card within unchanged caps. Next Dart24.1; entry decision3.2.3.1 and full3.2/51.1 remain open.

## 2026-11-21 — qualify entry selection before runtime repair

DART-STARTUP-READING.2.4.3.2.3.0 withdraws3.2.1's inferred no-selection target. The normal Get producer distinguishes incoming entry, handler body and entry-sensitive payloads; mixed c/d and passive zero-width cases defeat the candidate. All runtime/pre-existing consumer changes are restored to c8a667576; no unsafe repair or accepted semantic change lands. Director decision3.2.3.1 is required; independent P1 diagnostic6 owns malformed observation errors already reproduced as rule_handler_compile on the restored runtime. Book/card/roadmap/live qualify the authority and retain full3.2/51.1 plus Dart24/25. Exact .1.3-.1.5 narrative routes to canonical cards within unchanged caps. Focused source/producer/diagnostic RED, syntax/book and normal hooks govern landing.

## 2026-11-21 — reconcile recognition entry repair targets

DART-STARTUP-READING.2.4.3.2.1 follows existing I-before-match and non-null whole-rule-return authority, with owning provenance for null acceptance. The original early-return source discrepancy remains unfixed and is not rerun. Bounded Perl3.2.3, Rust3.2.4 and six-route carrier3.2.5 own actual RED/GREEN and affected entrypoints before complete3.2.2/51.1 admission. No runtime/compiler/schema/gate change. Book/roadmap/live/Knowledge state the pending repairs and preserve Dart24/25 blockers. To fit the unchanged task cap, exact completed .1.1/.1.2 narrative is routed to existing canonical cards; all other child fields and historical verification boundaries remain. Source reconciliation, independent narrative preservation, book render and normal hooks govern landing.

## 2026-11-21 — qualify recognition admission blockers

DART-STARTUP-READING.2.4.3.2.0 retains authored direct/bound/ordinary-call sources and a sequential six-runtime counterexample producer. Ordinary calls agree on payload0/cursor0; transactions expose three entry/early-return profiles. The producer deliberately exits1 with five routes differing from the Perl characterization, which is not adopted as a portable oracle. P1 entry consistency3.2.1 is next; discovery/full admission3.2.2 retains the complete3.2/51.1 scope and existing Dart24/25 blockers. Read-only format1/analysis2 reproduce six-file/two-warning failures without Dart edits. No production or canonical-gate change; book/live/Knowledge qualify current evidence. Exact55 predecessor relations move to Parent1 within the unchanged task budget.

## 2026-11-21 — restore AND per-regex lifecycle dispatch

DART-STARTUP-READING.2.4.4.6 activates sole-body Perl AND lifecycle handlers and preserves each multi-regex block's structural slot. No action/dependency edge is invented. Generated modules receive local structural regex rows, and recognition admission rejects missing/malformed private slot authority. Final15 plus56 dependents PASS71 across six files, including normal reuse, CLI and three fresh emitted modules. Corrected baseline controls observe4 RED/5 with the action-present twin passing; syntax/book source agreement/render pass. Feature-completion3.2/51.1 is next; SESSION14 literal/result scope, blind handoff and recognition runtime peers remain separately owned.

## 2026-11-21 — lower conditional recognition and nested terminals

DART-STARTUP-READING.2.4.4.5 repairs the ratified direct conditional recognize_once form and nested checkpoint/commit/rollback lowering. A shared dedicated emitter preserves match, staged payload and cursor channels through marker/attached/composed/switch forms. Nested scanners retain the actual selected split and native source frames; static Unicode callees use the pinned rule-name class without losing typed variable identity. Initial corrected20-group consumer has12 RED groups; final22 and147 direct-dependent groups PASS169 across seven files. Two fresh modules repeat match/miss, file CLI and both exact book examples pass; neutral58, syntax, book rendering and seven-module/ten-control825588e source proof pass. Next4.6; broad3.2/51.1 and runtime39 remain deferred.

## 2026-11-21 — own the deferred closure design agenda

PARSER-AUTHORING-APIS.5 records the director-requested future closure design review under deferred .6. The canonical deferral card owns copy/shared capture, mutation/aliasing, escaped lifetime, cursor/transaction capabilities, invocation/effects and five-runtime carrier questions with distinguishing examples. Preserve current callable behavior and require a portable contract; explicit capture and separate parser capabilities remain recommendations. No capture model, syntax or implementation is adopted. Current product frontier remains DART-STARTUP-READING.2.4.4.5 after the focused-verified literal/admission repair49ae6e904.

Agenda/link review and unchanged prior task-child checks PASS; `bash tools/run_mdbook_local.sh` and memory architecture PASS. Normal hooks govern landing; no proposed-closure runtime proof is claimed.

## 2026-11-21 — lower literal predicates and reject failed handlers

DART-STARTUP-READING.2.4.4.4 repairs standalone/control inline-literal predicates and rejects failed generated handlers during compilation. Existing value constructors keep callable bodies inert; true/false/undef retain literal definedness. Get admits no parser or descriptor for invalid entry or unused rules, with or without a diagnostic context. Actual rule/variant/source detail survives both reporting layers; valid warnings and runtime failures retain their owners. Initial consumer16/20 RED; final20 plus AST24/callable40 PASS84, four selected Phase0 groups plus bootstrap PASS, syntax, four fresh emitted modules reused twice and file CLI pass. Exact book example and rendering pass. Next4.5 then4.6; broad3.2/51.1 and maintenance remain deferred.

## 2026-11-21 — verify Perl recognition effect carriers

DART-STARTUP-READING.2.4.4.3 verifies Perl recognition effects through Get descriptor/parser admission, file CLI, emission rejection and three fresh emitted modules reused twice. Nine carrier groups cover falsey staged payloads, inert codeblocks/pure reads, ordinary/post-terminal functions and aggregate writes, cross-phase bindings, forbidden owner/callee/REP work and unused terminal authority. The14-group generated-source contract dependent and syntax pass; the exact book example matches the tested source. Public error envelopes and v2 metadata stay unchanged. Parent4 stays open through4.4-4.6; broad3.2/51.1 and maintenance remain deferred.

## 2026-11-21 — enforce Perl REP owner paths and rule-local binds

DART-STARTUP-READING.2.4.4.2.2.2 enforces all four selected Perl REP owner paths: iteration-local versus rewritten returns, ordered/sparse and blind dispatch, minimum/miss/maximum and alternative EX/E exits. Finite-state cycle skipping preserves large-bound behavior. Dedicated transaction bindings now declare once per rule invocation, repairing action-to-hook and iteration-to-IT scope loss. Focused33 plus direct133, syntax and eight fresh emitted positives PASS; original five-module279d25b1b replay fails24/33 groups. Focused carrier4.3 and broad3.2/51.1 remain open.

## 2026-11-20 — enforce selected Perl handler owner paths

DART-STARTUP-READING.2.4.4.2.2.1 enforces actual selected non-REP owner paths. A private exact-tag HandlerIR snapshot feeds typed payload flow, ordered/sparse dispatch, exits and default scan cycles; implicit blind calls use the closed recursive effect graph. Unused hooks cannot supply terminals, alternative exits no longer falsely reuse them, and ordinary/post-terminal work remains valid. Final handler22/planning5 and direct-dependent106 checks pass133 groups; raw-metadata69, syntax, fresh emitted2 and book-example2 pass. The original six-module49cc85 replay has15 failing groups/22. REP2.2.2 and broad3.2/51.1 remain open.

## 2026-11-20 — enforce initial Perl recognition owner intervals

DART-STARTUP-READING.2.4.4.2.1 enforces initial Perl owner intervals with typed token states and shallow effect checks before/after operands. Ordinary writes, aggregate mutation, output, registered/transitive calls and unbounded control reject while active; dedicated binds, inert data and post-terminal work remain valid. Attached terminals now use a private typed view. Focused checks pass106 groups across the final27-group owner consumer and79 direct-dependent groups and two independent fresh emitted positive controls; syntax passes. Later handler sequencing4.2.2 is next. Focused carrier4.3, adjacent admission4.4/4.5 and broad3.2/51.1 remain open.

## 2026-11-20 — classify Perl executable recognition operands

DART-STARTUP-READING.2.4.4.1 classifies actual evaluated Perl action operands through the closed recognition vocabulary. A private compilation-local sidecar captures existing authored rewriter units; typed traversal closes nested static calls and rejects registered/callback invocation while preserving inert bodies and dedicated bindings. Ten callable misses and an inert-body false rejection have focused GREEN. New21/selected79, changed-module syntax and two independent fresh emitted positive controls PASS. Owner intervals4.2 are next; focused carrier4.3 and broad3.2/51.1 stay pending.

## 2026-11-20 — verify Dart recognition effects through supported carriers

DART-STARTUP-READING.2.4.3.1 adds focused reconstruction/generated/emitted recognition-effect coverage. Eight reconstructed negatives reject; native/reconstructed/generated values preserve false payloads, detached transforms, inert bodies, retv isolation and post-terminal writes. Actual structural graphs distinguish connected rejection from an omitted-edge control. Saved plans and live changed ASTs reject before forbidden work. Ten fresh emitted modules pass independent offline analysis/execution, including load-time source rejection and safe source detachment. New18/combined94, strict60 and changed-file analysis PASS; broad3.2/51.1 remains deferred. Perl peer2.4.4 is next.

## 2026-11-20 — enforce Dart executable recognition effects

DART-STARTUP-READING.2.4.2 connects the shared closed effect classifier to typed rule/function graphs, structural edges and owner intervals at compilation and runtime admission. Runtime backstops and pre-child token checks preserve exact rejection before work; inert codeblocks and intrinsic result bindings remain valid. Void transform/substitution writes are classified separately from pure value forms. Recognized payloads stay staged without replacing caller retv. Strict60/60, focused102, analysis, neutral and normal file-CLI3 plus the exact book example pass. New carrier integration3.1 is next; broad admission3.2/51.1 and maintenance remain deferred.

## 2026-11-20 — freeze executable recognition-effect repair expectations

DART-STARTUP-READING.2.4.1 adds an authored typed traversal declaration and strict source/compiled-state oracle. Fixture7, changed-file analysis and the unchanged neutral checker pass; the product oracle remains RED (15/60 conform), explicitly awaiting implementation2.4.2. It covers structural recursion, lifecycle/edge/fluent payloads, evaluated operands, inert bodies, intrinsic result bindings and owner active intervals. The original eight controls are rerun; public Perl11 compile comparisons expose separate callable/owner-effect gaps scheduled2.4.4. No production or admission change; carrier closeout2.4.3/full51.1 remain deferred.

## 2026-11-20 — resolve Dart numeric trace levels before file reset

DART-STARTUP-READING.2.3 repairs uncaught numeric-overflow configuration errors after trace-file truncation. Argument parsing resolves arbitrary signed decimal levels to existing canonical thresholds once; trace construction consumes that value. Invalid values/help preserve the selected file, and valid silent reset/routing remains intact. Six new RED cases become36 focused tests passing; four selected shared CLI cases pass in each default/POSIX environment. Changed-file analysis and four exact Perl endpoint/overflow controls pass. Full CI remains deferred.

## 2026-11-20 — preserve callable assignments in attached Perl branches

DART-STARTUP-READING.2.1.4 gives typed assignments their existing writer contract before broad helper substitutions can enter an inert callable body. Rule-frame binding discovery now descends attached controls, so callbacks assigned there invoke with live caller bindings and restored parameters. Selected/unselected/nested/default/if/while, set/append/indexed/nested writes, exact record identity and normal/CLI/fresh emitted reuse are covered by the focused regression. All79 selected groups/4 files pass; broader verification stays deferred.

## 2026-11-20 — reject malformed Perl attached-switch branches

DART-STARTUP-READING.2.1.3 validates complete attached bodies before branch projection/fallback. Duplicate defaults and malformed headers reject with existing typed action-parse diagnostics and exact authored scalar spans; nested marker scopes remain independent. Regression10, AST24 and reference107 pass, with normal Get/emission rejection, CLI no-effect failure and independent emitted reuse. Broad verification remains deferred. P1 callable-literal branch repair2.1.4 is next.

## 2026-11-20 — execute complete Dart attached-switch bodies

DART-STARTUP-READING.2.1.2 fixes lost ordinary/marker/mixed statements and dependency diagnostics, rejects duplicate defaults/malformed headers with exact authored spans, and preserves lazy first-match/default, nested/empty and local/rule return behavior. The26-case oracle is GREEN after16 RED gaps. Focused52 groups, changed-file analysis, normal CLI and independent emitted reuse pass; broad51.1/54.3 remain deferred. Peer Perl malformed-branch repair2.1.3 is next.

## 2026-11-20 — lock complete Dart attached-switch expectations

DART-STARTUP-READING.2.1.1 freezes26 authored semantic/diagnostic/span cases before repair. Perl107 reference assertions pass; Dart reports16 known target gaps. Preserve ordinary statement ordering and supported marker/mixed branches; reject duplicate defaults and malformed branch headers. The book labels implementation2.1.2 pending. Perl malformed-branch follow-up2.1.3 is scheduled after it; broad verification and maintenance stay deferred.

## 2026-11-20 — retain unsupported Dart source suffixes

DART-STARTUP-READING.2.6: Both source-body loops retain unsupported remainders as Raw, and the standalone fluent adapter forwards its remainder. Default validation now rejects the seven previously accepted malformed regex/E/fluent suffixes while preserving exact source lines. Recognized successors, comments/literals, programmatic Raw/plain compatibility and the existing lifecycle-I typed-header exception remain. Source63 plus staged6 tests, analysis, normal CLI rejection and independent emitted valid-source reuse pass. Full Dart/CI/source-tail admission is explicitly deferred51.1. Next product task: attached-switch contract2.1.1.

## 2026-11-20 — preserve Dart compact literal arguments

DART-STARTUP-READING.2.7: Compact quoted/regex arguments retain parentheses, nesting, spacing and multiline literals. One extractor uses complete lookahead with bounded argument grammar to preserve grouped patterns and numeric division. Source origins survive closing-line successors, attached conditions keep their full branches, and malformed calls reject at their opening line. Shared literal-aware block normalization also preserves meaningful whitespace in the braced control. Final78 focused tests, analysis, file CLI and independent emitted reuse pass. Broad2.2.1/54.3/full51.1 and unrelated suffix2.6 remain deferred;2.6 is the next product repair.

## 2026-11-20 — preserve Dart rule-block regex braces

DART-STARTUP-READING.2.2.2: Source collection and independent lifecycle validation now share action literal boundaries. Regex braces survive explicit/shorthand/header and edge blocks, nested conditions and multiline literals. Authored source and programmatic tests fail before the repair; final56 focused tests, changed-file analysis, ordinary file CLI and independently executed emitted-library reuse pass. Source/line and existing edge-result shapes are retained; malformed closes reject. Broad2.2.1/54.3/full51.1 admission stays deferred. Next product task: Dart2.7 compact argument extraction.

## 2026-11-20 — resolve compound Rust slash block boundaries

SESSION-STARTUP-READING.54.2.2: Newline division followed by a brace-pattern binding now retains complete code and source origins through normal compilation. Shared boundary alternatives use complete code and continuation syntax; nested statement retries retain dependent choices, and contextual argument reconstruction preserves the selected provenance. Independent validation rejects unmatched close prefixes instead of accepting zero-net malformed braces. Core14/runtime10/direct27/unit5/emitted1 PASS, including CLI/restored/generated carriers and independently compiled flat4/eager3 modules. Book/guide include the authored compound example. Full51.1/54.3 remain deferred; next product repair is Dart2.2.2.

## 2026-11-20 — preserve ordinary Rust rule-block regex braces

SESSION-STARTUP-READING.54.2.1: Shared private lexical capture/validation skips complete regex operands and multiline quoted text. Borrowed complete source plus line offsets preserves block payloads and closing-line origins. Core7/runtime5/emitted1 and direct compatibility27 PASS; normal file CLI, restored/generated plans and independently compiled emitted reuse agree. Book/guide show the tested example and semicolon workaround. Parent54.2 remains open for immediate product54.2.2: compound newline division before a brace-pattern binding still truncates. Full51.1/54.3 and nonblocking maintenance remain deferred.

## 2026-11-20 — preserve Perl rule-block regex braces

SESSION-STARTUP-READING.54.1: Shared bootstrap brace tokens now skip complete regex operands while preserving division calls, quoted escapes and comments. Bare-edge blocks use the same balanced tokens. Original payload/source/line metadata stays intact across lifecycle, standalone, action, blind, bare and nested callers. Focused regex32/validation14, standalone7 and compact34 pass; emitted reuse, a fresh emitted process and the public CLI example agree. Full51.1/54.3 and distinct attached-tail9 remain separate.

## 2026-11-20 — reject unsupported Rust header lifecycle tails

SESSION-STARTUP-READING.53: Header and body parsing share narrow lifecycle-I suffix retention. Braced multiline validation derives its closing line from complete source; compact multiline tails reject during parsing before marker-only provenance can hide them. Invalid explicit/standalone header twins now reject before execution; valid successors/comments and unrelated Raw compatibility remain stable. Focused core5/runtime4, source-fidelity8 and standalone8 checks cover normal CLI, source/line diagnostics and restored/generated carriers. The public multiline example is included in the book. Full admission51.1 remains deferred.

## 2026-11-20 — preserve Perl compact fluent literals

SESSION-STARTUP-READING.52.5: Bootstrap capture/rendering now preserves regex parentheses and original argument slices across lifecycle/action/blind/bare calls. Attached if/elseif scanning/extraction and brace location use the same established helper-pattern view. Unfinished calls retain source-line errors. Authored normal and independently loaded emitted regressions cover branches, effects, division and the shared Unicode book example. Focused compact34/AST24/contract759 pass; full admission51.1 remains deferred.


## 2026-11-20 — preserve literals in compact Rust arguments

SESSION-STARTUP-READING.52.2: Completeness, extraction and attached conditions share literal-aware parentheses. Quoted/regex parentheses retain arguments and source positions; unfinished lists remain typed errors. Existing expression lookahead preserves division-call boundaries. Normal CLI/carrier, authored public/emitted and direct spacing/source-fidelity regressions cover the repair. Existing escape decoding stays deferred; separate Perl compact-regex defect52.5 is owned next. Focused proof, full admission51.1 separate.

## 2026-11-20 — align cat arity and helper precedence

SESSION-STARTUP-READING.51: Rust free cat now returns null before operand evaluation for fewer than two fragments. A shared example also exposes/fixes Perl invalid-arity fallback into a same-named codeblock variable; valid concatenation stays unchanged. Authored normal CLI/native/reconstructed/generated/emitted and Perl regressions cover effects, typed nulls and reserved helper names. Public teaching uses the same source. Focused repair; full admission remains separate.

## 2026-11-20 — repair Rust compact fluent argument spacing

SESSION-STARTUP-READING.52.1: Spaces/tabs before argument lists now retain arguments across lifecycle, action, blind, bare and continued calls. An existing unterminated-call false success is corrected by propagating typed parse errors through private parser helpers. Native CLI, core/runtime/reconstructed/generated-plan regressions and direct source-fidelity checks pass. Keep separate quoted/regex extraction work and nonblocking maintenance deferred. Director rule24 is durable in AGENTS and current priority pointers. Focused proof; no full admission or new artifact archive.

## 2026-11-19 — inventory remaining tracked candidates without removal

TYPE-REFERENCE-BOOK.1.2.23.4.45.3.6.0: Frozen253adfb metadata covers85136 blob paths/13.36GB logical content, with private index/object agreement and three corruption refusals. Widened literal discovery7078 matching files agrees with native Git grep; omitted match refuses. No generatedness, semantic dependency, physical-space or removal claim. Four large outgoing producer families have P1 owners3.6.1–.4; published coordination remains45.3.4. Reports stay ignored. Recipe/limits: `docs/checkpoints/generated-candidate-inventory-2026-11-19/REVIEW.md`. Focused proof; normal hooks govern landing.

## 2026-11-19 — untrack verified loader monitor profiles

TYPE-REFERENCE-BOOK.1.2.23.4.45.3.5: Five52-file profiles and five derived manifests total265 entries/167971 bytes. Exact original/index/source/manifest and before/after comparisons preserve all local files and27 authored witnesses. Five copy/capsule/manifest refusals, ten private force0/1/0 sequences, current265-profile generation and six unchanged historical readers pass. No shared detector/CI or product change; published blobs and historical native gaps remain owned. Recipes/limits: `docs/checkpoints/generated-loader-monitors265-2026-11-19/REVIEW.md`. Focused proof; normal hooks govern landing, canonical CI remains before push.

## 2026-11-19 — qualify historical telemetry and untrack53 outputs

TYPE-REFERENCE-BOOK.1.2.23.4.45.3.3:53 verified entries/33261 bytes lose tracking; local files, source5/13 witnesses and repaired consumer identity remain exact. Original empty/duplicate-manifest false PASS is fixed. Healthy output stays exact; strict missing refuses2, explicit unavailable reports PARTIAL0, corruption refuses. Native14 observations, private force0/1/0, copies/manifest/current regeneration pass. Source/limits: `docs/checkpoints/generated-lua-monitor53-2026-11-19/REVIEW.md`. Focused proof; normal hooks govern landing, canonical CI remains before push. Published blobs remain.

## 2026-11-19 — untrack verified artifact-review monitor copies

TYPE-REFERENCE-BOOK.1.2.23.4.45.3.2: Untrack only115 generated monitor files/3586199 bytes: November16 profile63 includes a derived checksum manifest; November17 profile52 excludes object-table channels. Original/index/source and before/after comparisons preserve all local bytes/modes, five sources each and11 current witnesses. Copy/source/manifest refusals, two actual force0/1/0 controls, native current regeneration and unchanged dated readers PASS. Existing guard/CI stay unchanged. Scope: `docs/checkpoints/generated-review-monitors45-2026-11-19/REVIEW.md`. Published blobs remain in cached3e04; plan45.3.4 precedes any coordinated rewrite. Focused proof; normal hooks govern landing, canonical CI remains required before push.

## 2026-11-19 — derive task indexes from authored and staged sources

GENERATED-TASK-INDEX.1.1: Source-driven v1 generation/lookup no longer needs a local index. Staged blobs govern partition/current-ID/narrative/owner validation; old working-source false-green for indexed loss of FUTURE.0 is reproduced0 and fixed1/restored0. Three verified index outputs/10094 bytes lose tracking; local bodies/modes and20 authored inputs remain. Native15 lookups/three regenerations/six force-add sequences, unsafe publication, dependent checks and old714/14/14/12 plus31 source denials pass. ADR0141 removes outputs from the task collection without raising limits. Exact staged canonical CI and normal hooks govern landing; remaining classification/history repair stays TYPE45.3-owned.

## 2026-11-19 — qualify authored task-index source declarations

GENERATED-TASK-INDEX.1.0: Preserve partition choices, authority/bounds and historical source identity/range/lookup constraints as reviewed source inputs. Derive current counts/hashes and source-slice/root hashes without copying index bodies. All20 dated records/10094 bytes reconstruct exactly;15 existing native lookups and13 source/body refusals pass,23 existing witnesses/real index remain exact. No live tools, indexes, task parts or tracking change. Integration.1.1 owns bootstrap/staged consumers/untracking and complete-feature canonical CI; this preparatory source leaf uses focused/doc/normal checks.

## 2026-11-19 — preserve task capacity directly from authored Git sources

GENERATED-TASK-INDEX.0: Existing v1 admission selects59 closed Julia Verification fields and renews34168 bytes. All142 IDs,83 whole unselected bodies,70479 tail bytes and every non-Verification byte remain exact; eight oracle faults/two native mutations reject, public59+whole/native1169 PASS. TYPE parts/index/shared tools stay unchanged. Only authored selection/source-pin inputs and recipes are retained; generated reports stay ignored. Verified TYPE index1294-byte derivation and native missing-output2 are owned immediately by.1 before untracking. No new Julia reading/runtime admission. Focused data/doc gates and normal hooks govern landing.

## 2026-11-19 — untrack two verified monitor-copy cohorts

Remove tracking only from122 publisher-generated sidecars/251573 bytes. Original/index/local payloads and both five-source capsules remain exact; source/index controls, current generation, two historical readers and book checks pass. Existing guard/base/CI/source stages are unchanged; full CI stays at publication. No selected local file is deleted. Owner TYPE-REFERENCE-BOOK.1.2.23.4.45.3.1.

## 2026-11-19 — untrack verified monitor copies and extend indexed declarations

TYPE-REFERENCE-BOOK.1.2.23.4.45.3.0: Only62 copied monitor sidecars/191259 bytes lose tracking; all local hashes/modes and five Git-exact source inputs remain. Native current62/5 regeneration passes and its run disappears. Final detector18 and real-family force-add0/1/0 preserve the real index. A Windows-drive omission is reproduced and fixed; earlier17-case observations remain dated. Reviewed source shards extend the unchanged base. Exact Git457 preimages preserve old714/14/14 controls with12 new denials; old cleanup reader0 is historical integrity, not fresh Rust. Unpublished blobs remain for parent45.3 repair before publication. No generated report/snapshot is committed. Exact staged canonical CI governs landing. Recipes/limits: docs/checkpoints/generated-monitor-telemetry45-2026-11-19/REVIEW.md.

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

## 2026-11-18 — dispose of inactive closed compiler-cache groups

TYPE-REFERENCE-BOOK.1.2.23.4.45.0: Removed1410 closed/unbound compiler-cache inodes:6585719947 logical/6588628992 allocated metadata bytes;25720 other entries retained. Rust6 passes with both old caches unavailable. Eight outside-link losses independently qualified; selected inodes original-exact, retained post-Rust stat identities exact. Twelve private/ten transition/five recovery controls pass; roots restored/no quarantine. Recreated cache retained; no physical/APFS net-space or full native claim. Evidence: `docs/checkpoints/compiler-cache-cleanup45-2026-11-18/REVIEW.md`.

## 2026-11-18 — retain Perl root source anchors before path interpretation

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.2.1: All159 sources/322 I/O sites/52 unbound candidates retain655547 tokens/817218 nodes/51989 symbols/1002 opaque source gaps. Nine specimens/source RED/13 controls/current159 PASS. Distinct refused instruments remain retained. No binding/path/runtime/fixture admission. Safe cleanup45 is next under the director request. Evidence: `docs/checkpoints/perl-root-source-anchors-2026-11-18/REVIEW.md`.

## 2026-11-18 — retain ten commentary-only task epochs within existing limits

TYPE-REFERENCE-BOOK.1.2.23.4.43: Ten independently qualified commentary-only data epochs preserve52 IDs/all current contracts/open bodies/prefixes/tails;37 pointers renew9383 bytes. All62 public original-source queries and80 controls pass. Scope-bearing Conformance stays unchanged; further safe capacity is owned44. Historical audits/tests/retirements/reading remain historical; no tool/cap or native admission change. Evidence: `docs/checkpoints/task-capacity43-2026-11-18/REVIEW.md`.

## 2026-11-18 — bound root qualification and preserve the existing index guard

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.2.0: Preserve root-parent contracts and every old ordered node/body; split plan0/source anchors1/conditional constructions2/reconciliation3, with capacity43 first. Existing TYPE index guard independently accepts the retained index and rejects canonical oversize at its exact bound. No new path/binding/fixture or runtime admission. Evidence: `docs/checkpoints/perl-root-qualification-plan-2026-11-18/REVIEW.md`.

## 2026-11-18 — qualify closed path expressions and historical target identities

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.1: Preserve159 sources/322 IO/open192. Closed direct34(input32/output2),52 unbound initializer candidates/one closed/no corpus constructor request;33 conditional targets equal earlier32+baseline bytes/modes. Twelve inert specimens, actual source RED and11 evidence controls/current pass. No new fixture coverage or binding/root/native/registration admission. Evidence: `docs/checkpoints/perl-closed-path-expressions-2026-11-18/REVIEW.md`.

## 2026-11-18 — qualify direct-open structural source data

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.0: Preserve all159 sources/322 inherited IO and helper fields. Add full322 statement trees/192 bounded operands/10128 Variable-family nodes;88579 leaf spans/eight authored specimens/changed-source RED/ten corruptions pass. Refine direct-open work into structure0/closed expressions1/root qualification2/reconciliation3. No finite path or native/semantic admission. Evidence: `docs/checkpoints/perl-direct-paths-2026-11-18/REVIEW.md`.

## 2026-11-18 — preserve six historical task sources within existing limits

TYPE-REFERENCE-BOOK.1.2.23.4.42: Six source-qualified data epochs preserve33 IDs/all CORE, complete unselected bodies/prefixes/tails;25 commentary pointers renew9649 bytes and39 source queries recover exact originals. Independent48 controls pass. Original audits/tests remain historical; wildcard/native custody4.2, legacy8 and guards39/41 remain open. The original native traceback is preserved losslessly after an actual portability refusal; the unchanged focused path gate and independent channel bridge pass. Evidence: `docs/checkpoints/task-capacity-six-2026-11-17/REVIEW.md`.

## 2026-11-17 — bound finite Perl path qualification

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.0: Preserve the finite-path parent and every old task contract. Ordered slices own direct-open constructions, helper/caller target candidates and complete reconciliation. Inherited source/site/helper populations and all unresolved/generated/semantic/native limits remain; this plan executes no inspected helper and resolves no path. Evidence: `docs/checkpoints/perl-finite-path-plan-2026-11-17/REVIEW.md`.

## 2026-11-17 — renew qualified task capacity without nested contract loss

TYPE-REFERENCE-BOOK.1.2.23.4.40: PHASE6-DOCUMENTATION epoch preserves9 ordered IDs/all CORE, one full unselected body, prefix and entire15683-byte frontier/tail. Eight commentary pointers reduce26685 to23730 bytes, renewing2955. All ten public queries, independent seven controls and current target/manifest check pass. MEDIUM projection loses two indented definitions; source unchanged, excluded and guard/history audit41 owned. Original May claims stay historical. Evidence: `docs/checkpoints/task-headroom-qualified-2026-11-17/REVIEW.md`.

## 2026-11-17 — qualify Perl read-helper formal and caller source forms

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.1: Retained159 sources/322 IO sites:128 file-read source routes,83 named read-helper definitions,81 adjacent-formal and one direct-argument relation. All342 matching Words remain:83 declarations/14 keys/243 same-source named call forms/two without a bounded formal relation. Of243 caller relations,172 have a syntactically scalar prefix and71 remain missing/list-expansion unqualified. Twelve source specimens plus phase control, actual formal-swap RED, nine evidence controls/promotion RED and current159 pass. No evaluated path, callee, phase or runtime/admission closure. Staged whitespace repair uses an exact archived-source landing bridge; controlled native outputs remain identical. Evidence: `docs/checkpoints/perl-read-helper-sites-2026-11-17/REVIEW.md`.

## 2026-11-17 — bound Perl helper/caller source qualification

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.0: Preserve the full helper/caller parent contract and all159 inherited sources. Ordered children own formal/open/call-site qualification, finite literal/root/File::Spec target paths, then reconciliation. All unmatched, library/process/generated, broader semantics and native/registration owners stay open; no new source classification or execution. Evidence: `docs/checkpoints/perl-helper-caller-plan-2026-11-17/REVIEW.md`.

## 2026-11-17 — qualify nonadjacent Perl literal source candidates

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.1: Bounded single-my literal source pass:159 sources/322 IO sites/192 opens/3218 quoted variable statements/188 literal declarations; no new nonadjacent binding, one adjacent baseline preserved and122 unresolved file operands retained. Eight source specimens, actual intervening-write RED, eight evidence controls and current160 input identities pass. No source program executes; broader semantics/native/registration admission remains open. Evidence: `docs/checkpoints/perl-nonadjacent-literals-2026-11-17/REVIEW.md`.

## 2026-11-17 — renew closed book-task narrative capacity

TYPE-REFERENCE-BOOK.1.2.23.4.38: Existing MDBOOK-VARIANT-AGNOSTIC epoch preserves8 IDs/all CORE/two complete bodies/full18599-byte tail; six pointers renew6521 current-text bytes. All nine public queries, independent ten-control recovery and current target/manifest check pass. The actual legacy dependency alias RED/canonical GREEN is excluded here and owned by pending39; no shared tool, cap, runtime or original book-proof change. Larger source proposals and the actual failed legacy-field preservation probe remain intact; current writer uses only qualified canonical contract fields. Guard39 is P2 after agreed coverage, earlier before any epoch needing that legacy dependency spelling. Evidence: `docs/checkpoints/task-headroom-closed-2026-11-17/REVIEW.md`.

## 2026-11-17 — publish the approximate-budget checkpoint

TYPE-REFERENCE-BOOK.1.2.23.4.30.2.1: Published checkpoint3e04f083 after the exact default canonical gate and normal hooks. Fresh Git/API/local refs agree; hosted runs0 matches disabled CI. The local outgoing estimate was1499665864 bytes, not wire size. Historical event recovery and six controls pass; source discovery/registration/native admission and monitor gaps remain open. The parent manual list omitted37; this handoff repairs37/new38 using bounded public-query proof. This later focused record needs fresh canonical proof at its own next push. Evidence: `docs/checkpoints/publication-outcome-2026-11-17/REVIEW.md`.

## 2026-11-17 — prepare the director-authorized canonical checkpoint

TYPE-REFERENCE-BOOK.1.2.23.4.30.2.0: Prepare the exact staged checkpoint and align the public budget paragraph with the received director clarification. Full canonical CI and normal hooks remain mandatory; original discovery/registration/native-admission owners stay open. No push or new test/coverage/wire metric is claimed by preparation. Exact staged-candidate receipt and normal hooks gate this canonical leaf. Actual publication observations belong to push/outcome1. Evidence: `docs/checkpoints/publication-checkpoint-2026-11-17/REVIEW.md`.

## 2026-11-17 — retain the dated artifact review and publication-priority handoff

TYPE-REFERENCE-BOOK.1.2.23.4.37: 1322 dated metadata rows agree across the eight published scopes; six evidence controls and a stage-byte source RED pass. All artifacts/caches/proof remain retained; nothing removed. The actual logical Git-index input exactly matches its clean-base tree inverse, avoiding a duplicate large index packet. Director clarifies approximate1.5GB: finish current37, full CI and normal workflow, then checkpoint push; discovery/registration/native admission remains open. The original helper-plan reader refuses the real live-state handoff; default recovery now binds accepted36428fa1 while explicit current mode stays distinct. Old RED/new historical GREEN/current RED and original sources remain retained. Evidence: `docs/checkpoints/artifact-review-2026-11-17/REVIEW.md`.

## 2026-11-17 — bound the remaining Perl helper and path work

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.0: Split the helper/path obligation into nonadjacent literal bindings, helper/caller targets, library/process/non-open origins and final reconciliation. Parent Goal/Acceptance/Continuation and the full inherited159-source cohort remain binding; generated/inline, independent semantics and native/publication prerequisites stay separate. Evidence: `docs/checkpoints/perl-helper-path-plan-2026-11-17/REVIEW.md`.

## 2026-11-17 — reconcile remaining Perl IO source forms

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.1.2: 159 retained sources/322 IO sites round-trip under PPI1.270; all320 original sites and34 earlier literal sites reconcile. Open forms:32 literal reads/two literal writes/35 scalar-output declarations/one process pipe/96 unresolved read operands/26 unresolved write operands. Non-open:121 readline syntax sites and nine Word candidates. Four independent specimens, actual scalar-reference removal RED and six evidence controls pass; current177 inputs agree. No application execution. Evidence: `docs/checkpoints/perl-other-io-2026-11-17/REVIEW.md`.

## 2026-11-17 — qualify adjacent Perl literal-variable inputs

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.1.1: All159 original/named Perl sources round-trip under PPI1.270:192 open sites, one bounded adjacent literal-variable read and191 unmatched sites. The read supplies the historical scalar-copy comparison baseline, never a new runtime verdict. Current190 input bodies/modes, six independent source specimens, actual intervening-write RED and seven evidence controls pass. No application source executes. Evidence: `docs/checkpoints/perl-variable-literal-qualification-2026-11-17/REVIEW.md`.

## 2026-11-17 — renew staged closed-task narrative capacity

TYPE-REFERENCE-BOOK.1.2.23.4.36: The existing staged-task epoch preserves15 ordered IDs/all CORE fields, two full unselected bodies and the19108-byte frontier/tail. Thirteen closed pointers reduce current text43523 to31551 bytes, renewing11972 bytes under unchanged limits. All16 public queries/ten corruption controls/current target-manifest identities pass. Parent links35/36 pass three public queries/two controls. No SDK or new runtime/admission credit. Evidence: `docs/checkpoints/task-headroom-staged-2026-11-17/REVIEW.md`.

## 2026-11-17 — qualify literal Perl open paths

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.1.0: The bounded literal-open grammar classifies34 of191 open Word sites across145 Perl sources:32 input reads/32 targets and two declared output writes. All157 unmatched open sites remain explicit. Current189 bodies/modes, five independent source specimens and eight evidence controls pass. Actual changed read-to-write source makes the old oracle RED at lexer exit0. No application test, runtime IO or output production is observed. Evidence: `docs/checkpoints/perl-literal-open-qualification-2026-11-17/REVIEW.md`.

## 2026-11-17 — qualify named Perl includes

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.0: Fourteen named Perl includes across three parents resolve to twelve suite sources and two probe libraries; one nested cold-child source is retained separately. All fifteen target/context documents round-trip under PPI1.270; current31 bodies/modes, earlier eleven callable edges and eight corruption controls pass. Caller-guarded plans, helper standalone guards, truth/defined load checks and parent source-selection multiplicities2/2/1 remain explicit. No application test or cold child runs. Evidence: `docs/checkpoints/perl-named-includes-2026-11-17/REVIEW.md`.

## 2026-11-17 — freeze Perl loader token census

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.0: All145 Perl source documents round-trip through installed PPI1.270 with no unknown-token qualification or stderr. Overlapping lexical candidate groups are122 IO/readline,143 eval/process,84 named-helper,127 non-Word/heredoc and three nonblock-do files. Four controlled specimens pass; actual promoted-quote source is RED against the old oracle, and the controlled compiler sentinel exits255 while static lexing succeeds. Current162 input bodies/modes pass. These are lexical candidates, not resolved file edges or reached runtime calls; no LinkedSpec test/SDK execution. Evidence: `docs/checkpoints/perl-loader-token-census-2026-11-17/REVIEW.md`.

## 2026-11-17 — qualify bounded Lua named selection

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.0: Eleven Lua candidates have no direct configured-driver/shared-runner operands or literal basename references in1107 regular Git blobs under six named project subtrees. Two isolated inert Bash blocks select44 operands each; missing/duplicate runner controls are RED at exit0. Shared source has83 literal dofile calls, no dynamic dofile sites and all16 earlier named candidates. Current23, positive locator and qualified reader proof pass; seven shared helper bodies are unchanged. Actual expanded-reader first-use capture is missing and remains disclosed under4.2; no SDK or complete transitive/admission claim. Evidence: `docs/checkpoints/lua-transitive-selection-2026-11-17/REVIEW.md`.

## 2026-11-17 — qualify generated Rust loader inputs

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.2: Generated Rust source qualification resolves320 bindings/319 targets: manifest plus315 corpus files, three Count macros/two fixtures and one embedded grammar. Three parent tests/two emitted test templates/three Cargo command templates/eleven filesystem sites, 17 Count rows/two trace selectors,442 current inputs/321 historical identities/twelve controls pass. Original duplicate-method refusal remains exact; no Cargo/SDK or admission. Evidence: `docs/checkpoints/rust-generated-loader-qualification-2026-11-17/REVIEW.md`.

## 2026-11-17 — renew closed Perl AST task narrative headroom

TYPE-REFERENCE-BOOK.1.2.23.4.35: Existing epoch preserves28 IDs/all CORE/five unchanged bodies/full52263-byte tail;23 closed pointers reduce88302 to75228 current bytes. All29 public queries/ten controls/current target-manifest identity pass;13074 text bytes renewed. No SDK or physical-reclamation claim. Evidence: `docs/checkpoints/task-headroom-perl-ast-2026-11-17/REVIEW.md`.

## 2026-11-17 — qualify ordinary Rust source loaders

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.1: Rust21 sources retain38 literal fixtures plus21 embedded grammar dependencies,59 bindings to39 targets,21 filesystem sites, five readbacks/six write-only exports/twelve env sites/seven emitted-string roles/three row selectors/two execution qualifications. Historical61/eleven victim-sensitive controls/current159 and two original reader refusals pass. No Cargo/SDK or admission. Evidence: `docs/checkpoints/rust-loader-qualification-2026-11-16/REVIEW.md`. The first normal hook rejects task bytes1753 over the unchanged ceiling. Exact candidate/diagnostic retention and a bounded new summary restore227-byte headroom; all unselected bodies and contracts persist. Immediate existing-epoch renewal35 precedes continuation.

## 2026-11-16 — qualify Julia direct loader roles

TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.0: Julia20 sources account for all52 file-read sites,69 fixture/grammar/support bindings to49 targets,14 same-process generated Modules and12 optional capture conditions. Three execution qualifications,69 older identities,13 corrected controls and current169 pass; a separate victim oracle exposes the original positional-control defect. No Julia/SDK execution or admission. Evidence: `docs/checkpoints/julia-loader-qualification-2026-11-16/REVIEW.md`.
