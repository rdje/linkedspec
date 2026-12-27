# SUPPORTING-SOURCE-READING: Configuration, legacy adapters and authored grammar reading

## Metadata

- Tree ID: `SUPPORTING-SOURCE-READING`
- Status: `active` / reading complete, grammar repairs ongoing
- Roadmap lane: `Session required reading / SESSION-STARTUP-READING.3.7`
- Created: `2026-09-13`
- Last updated: `2026-12-06`
- Owner: repo-local workflow
- Decomposition owner: `SESSION-STARTUP-READING.3.7.0`

## Goal

Preserve current reading, baseline coverage, historical exclusions and repair ownership. Runtime signoff remains separate.

## Scope and acceptance

- Baseline `baeb984e36a94a15951cd23d4c52def5064cdaca`; planning activation `735f0337883baef5ac4422976879d09725e0e8ea`.
- Selectors: `conf/`, `tablescript/`, `noncore/`, `specs/`, `ebnf/`. Baseline modes/blobs/bytes intact: 158 nonempty text files, 25,612 LFs, 25,613 fragments, 964,256 bytes.
- Original inventory, digests, files and tests stay intact. Twenty-one groups, 174 disjoint inclusive ranges, cap 1500 fragments/65536 bytes per group, smaller read windows required.
- .0 retires configuration and TableScript reading. .4 keeps .1.17-.1.19 with suffix ownership. One historical group complete, seventeen superseded. Fixtures and isolated probes earn no range credit.
- Current reading: three files, five ranges, 629 fragments/96781 bytes. Roles and replay: `docs/knowledge/current-supporting-grammar-dependencies.md`.
- Use Knowledge and Toolbox. Preserve executable provenance, avoid historical adapter execution and reuse compatible dependency outputs.
- ADR0123 scopes repairs. Startup .3/.4/.5 retain audit scope. ADR0120 records .2.6/reading closeout exceptions.
- Preserve immutable history and ADR0118 capacity bounds. Commit each slice with task, memory, roadmap, Knowledge and book.
- Exact inventory/range replay: `docs/knowledge/supporting-source-reading-coverage.md`.

## Task Tree

- ID: `SUPPORTING-SOURCE-READING`
  Status: `active`
  Goal: Complete supporting-source reading and preserve all repair obligations.
  Children: `.0`, `.1`, `.2`, `.3`, `.4`

- ID: `SUPPORTING-SOURCE-READING.0`
  Status: `done`
  Activation commit: `0e3423a19addad30c8f932b1f23fb270e22f1677`.
  Verification tier: `focused`
  Focused checks: Tracked current dependency-reference census and exact caller/loader/test-fixture inspection; canonical retirement and Lispish facts; original source/range/history preservation, Knowledge, memory, histories, book and normal doctrines.
  Canonical trigger: Director-authorized read-only reading-scope disposition; no source, test, runtime, build or gate change.
  Director clarification: Conf, Tk and TableScript inputs were Lispish data for obsolete day-job applications whose Perl AST consumers are no longer here. The director supplies their provenance/background and clarifies their limited current value, so .0 retains smoke coverage without further manual data reading. Original application specs described work activities; spec.spec attempted to describe the spec format itself. Current roles must be checked from current source/tests; historical provenance alone does not remove a maintained grammar.
  Goal: Apply the director’s historical-configuration reading boundary using current dependency evidence.
  Dependencies: .1.1 committed clean; no further historical configuration reading before this audit.
  Scope: Current corpus/spec/test/tool references, historical conf/TableScript provenance, exact focused corpus extraction, and retirement of further historical fixture reading while preserving every source/test and original range.
  Acceptance: Distinguish retained Lispish smoke-test inputs from obsolete application requirements; honor the director’s relevance clarification by ending further manual conf/TableScript reading. Preserve all source/tests, original inventory and completed evidence; mark omitted reading superseded without credit, prioritize current authored grammar, and synchronize tasks/Knowledge/roadmaps/book.
  Verification: Six Phase 0 corpus assertions pass over 53 conf, 23 TableScript and seven EBNF inputs. The 158-file/174-range inventory is preserved. Earlier scope, source identity and qualified evidence are in `7a81c462:docs/tasks/SUPPORTING-SOURCE-READING.md` and `docs/knowledge/legacy-configuration-source-contracts.md`.
  Candidate proof: Exact inventory, six corpus assertions and preserved tasks/book pass. Full audit and original sizing are unchanged in `5878c09c8:docs/tasks/SUPPORTING-SOURCE-READING.md`.
  Commit: `SUPPORTING-SOURCE-READING.0 - reconcile historical Lispish inputs with current corpus use`

- ID: `SUPPORTING-SOURCE-READING.1`
  Status: `done`
  Activation commit: `1d6e8fe51c63b2f9797698cd750ee032d274344f`.
  Verification tier: `focused`
  Focused checks: Independent source/range/reading-commit audit at the pinned reading snapshot plus exact current repair/correction reconciliation; all prior source/task/history preservation, memory, Knowledge, histories, rendered book and normal doctrine hooks.
  Canonical trigger: ADR0120 records the director’s explicit grant to waive only the full CI run/receipt for this supporting .1/startup .3.7 reading-only closeout; the separate .2.6 correction is already committed. Later requirements remain.
  Goal: Read the three current grammar groups required by .4; preserve original inventory, historical reading and explicit omissions.
  Dependencies: Startup .3.7.0 decomposition committed; clean activation for every child.
  Children: `.1.1-.1.21`
  Acceptance: Each required child records exact Required reading scope coverage, comprehension, Knowledge reconciliation, owned findings, focused proof and clean commit. Seventeen superseded groups and excluded intervals of mixed groups receive no reading credit; original Scope/digests remain exact.
  Verification: Independent original source/range/commit audit and current repair reconciliation PASS:158 sources/174 original ranges, required629/96781, historical1500/61165 and omitted23484/806310 fragments/bytes. All21 original reading nodes and nine pending grammar/literal repair nodes remain exact; checker .2.6 is exactly its committed repaired node. Three reading commits/five required ranges/nineteen windows reconcile. Close only this reading parent and startup .3.7 under ADR0120; remaining startup/book/policy and runtime repairs stay open. Exact current replay SUPPORTING_READING_PARENT_CLOSEOUT is published in supporting-reading-closeout-audit. Preservation, memory, Knowledge, histories, rendered book and normal doctrine hooks govern focused landing.
  Candidate proof: Preserve2484 prior files byte-exact, all historical recipe blocks,2626/2628 task nodes and all94 book limitation headings; only the two granted parent nodes change, no ID is added. Current audit PASS retains six repair roots/nine pending nodes; memory60, histories433/44059 and363/42976 lines/bytes, and rendered book PASS. Normal doctrine hooks govern focused closeout landing.
  Commit: `SUPPORTING-SOURCE-READING.1 - close audited supporting reading under explicit focused grant`

- ID: `SUPPORTING-SOURCE-READING.1.1`
  Status: `done`
  Activation commit: `d806aa674f8b0ae8202b78e3f8b40a1b898ede2a`.
  Verification tier: `focused`
  Focused checks: Director-scope intake and dependency-audit ownership; full exact scoped reading and baseline/window identity; canonical configuration/path/legacy reconciliation and bounded non-executing controls; prior source/task/card/history preservation, memory, Knowledge, histories, book and normal doctrines.
  Canonical trigger: Ordinary read-only source-comprehension evidence; no source/runtime/dependency change. Keep subsequent verification and repair prerequisites; no full CI or dependency compilation is needed for reading.
  Goal: Read and understand supporting conf group 1.
  Scope: `conf/ambitiming.conf` lines 1-13; `conf/cgi.conf` lines 1-53; `conf/dutycycled.conf` lines 1-82; `conf/easytk.conf` lines 1-173; `conf/encountiming.conf` lines 1-18; `conf/fake_memmodule.conf` lines 1-64; `conf/fsmgen.conf` lines 1-88; `conf/fv_check.conf` lines 1-31; `conf/fxstart.conf` lines 1-32; `conf/hold_scale_factors_to_qcmin.conf` lines 1-14; `conf/libview_table2ss.conf` lines 1-10; `conf/lighttpd.conf` lines 1-353; `conf/lispml.conf` lines 1-87; `conf/lstype_long.conf` lines 1-14; `conf/m2g.conf` lines 1-38; `conf/magmatiming.conf` lines 1-5; `conf/matrix.conf` lines 1-6; `conf/n3g_scaling_factors.conf` lines 1-18; `conf/network.conf` lines 1-9; `conf/nlc.conf` lines 1-34; `conf/pcsally_mem.conf` lines 1-187; `conf/peruser.conf` lines 1-4; `conf/postsyn.conf` lines 1-164; `conf/pt_cases_analysis.conf` lines 1-3
  Baseline evidence: 1500 fragments / 61165 bytes; ordered range SHA-256 `7d85ddd590a20f2681eb68cadac6fad5e9e87b51949ec998a289ac60e799166c`.
  Dependencies: startup .3.7.0 decomposition committed with clean handoff.
  Acceptance: Read all scoped bytes in complete bounded windows; preserve comprehension, canonical facts, owned findings, source identity, focused proof and clean per-leaf continuity.
  Comprehension: Timing/report patterns and diagnosis callbacks, grouping/scaling/month tables, Tk/Tix and CGI/HTML configuration, VHDL/memory templates and historical Lighttpd settings are distinguished from modern runtime contracts. Exact per-source findings: docs/knowledge/legacy-configuration-source-contracts.md. No new defect demonstrated; no historical consumer or dependency build executed.
  Verification: Physically read all 29 complete windows, 24 ranges, 1500 fragments/61165 bytes; 23 files reach EOF and case-analysis lines1–3 retain suffix ownership under .1.2. Window SHA-256 a9059071628ba48c22b57d9a2b2bc5715769288bcd74c6504c8af63038ff167d; exact range/window reconstruction passes. All 158 baseline/current sources and independent full plan coverage remain exact. Canonical legacy/path facts reconciled; structural portability, preservation, memory, Knowledge, both histories, rendered book and normal doctrine gates govern focused landing.
  Candidate proof: Source/card/decision/history preservation passes 1590 prior files, 2613/2616 exact prior task nodes, only three intended current-node changes and the new .0 dependency-audit owner; all 92 earlier book limitation headings remain. Three original coverage recipes remain byte-exact; Knowledge generates 1140 facts/9096 keys, memory holds 60 lines, histories pass at 382/35165 and 312/34329 lines/bytes. Structural path controls pass 14 classifier cases/five anchors; rendered book and normal all-doctrine hooks complete focused landing.
  Commit: `SUPPORTING-SOURCE-READING.1.1 - read legacy configuration data and templates`

- ID: `SUPPORTING-SOURCE-READING.1.2`
  Status: `superseded`
  Goal: Read and understand supporting conf group 2.
  Scope: `conf/pt_cases_analysis.conf` lines 4-57; `conf/ptiming.conf` lines 1-44; `conf/qcflow.conf` lines 1-488; `conf/qcflow_filter.conf` lines 1-11; `conf/qcflow_table2ss.conf` lines 1-183; `conf/regrestatus.conf` lines 1-6; `conf/regrestatus.tk` lines 1-35; `conf/router.conf` lines 1-98; `conf/rpt_consolidate.tk` lines 1-80; `conf/rtl.conf` lines 1-21; `conf/sdcgen.conf` lines 1-6; `conf/setup_hold_tmaxmin.conf` lines 1-40; `conf/seview.conf` lines 1-36; `conf/skew.conf` lines 1-91; `conf/spyglass.conf` lines 1-30; `conf/stan_backend.conf` lines 1-52; `conf/stan_backend_table2ss.conf` lines 1-20; `conf/stan_dm_measures.conf` lines 1-98; `conf/stan_dm_sheets.conf` lines 1-107
  Baseline evidence: 1500 fragments / 56777 bytes; ordered range SHA-256 `256ce40549a189f8c3d437233d412f6d1ab4108720d0e9a63938bb036f73109c`.
  Dependencies: .1.1 and .0 dependency disposition committed with clean handoff.
  Acceptance: Superseded by .0 historical-data disposition; retain original Scope/digest as inventory only. No physical reading or application verification is claimed for this group; all files and current corpus tests remain.
  Superseded by: `SUPPORTING-SOURCE-READING.0`
  Verification: Further manual reading omitted as historical Lispish application data; existing focused corpus smoke remains green and unchanged. This is scope retirement, not completed reading.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.3`
  Status: `superseded`
  Goal: Read and understand supporting conf group 3.
  Scope: `conf/stan_dm_sheets.conf` lines 108-255; `conf/stan_old.conf` lines 1-313; `conf/table2ss.conf` lines 1-431; `conf/tablegrep.conf` lines 1-200; `conf/tcfix.conf` lines 1-7; `conf/tcfix.tk` lines 1-21; `conf/tcflow.conf` lines 1-77; `conf/tcflow.tk` lines 1-149; `conf/tkcommands.conf` lines 1-154
  Baseline evidence: 1500 fragments / 50605 bytes; ordered range SHA-256 `04db2e07831eb7022523d7703879b76fe35ab20e225a30b45d46bdb81a457061`.
  Dependencies: .1.2 committed with clean handoff.
  Acceptance: Superseded by .0 historical-data disposition; retain original Scope/digest as inventory only. No physical reading or application verification is claimed for this group; all files and current corpus tests remain.
  Superseded by: `SUPPORTING-SOURCE-READING.0`
  Verification: Further manual reading omitted as historical Lispish application data; existing focused corpus smoke remains green and unchanged. This is scope retirement, not completed reading.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.4`
  Status: `superseded`
  Goal: Read and understand supporting conf group 4.
  Scope: `conf/tkcommands.conf` lines 155-417; `conf/tkgui.tk` lines 1-179; `conf/tss2sta.conf` lines 1-171; `conf/tssio.conf` lines 1-75; `conf/uref_2cidl.conf` lines 1-278; `conf/vhdl_template.conf` lines 1-4; `conf/vhdl_uc.conf` lines 1-8; `conf/violators.conf` lines 1-522
  Baseline evidence: 1500 fragments / 47232 bytes; ordered range SHA-256 `48ab9238732756db5df119fdde4b5626d73af695fcb609bd2dcd2e5f74f6d8b4`.
  Dependencies: .1.3 committed with clean handoff.
  Acceptance: Superseded by .0 historical-data disposition; retain original Scope/digest as inventory only. No physical reading or application verification is claimed for this group; all files and current corpus tests remain.
  Superseded by: `SUPPORTING-SOURCE-READING.0`
  Verification: Further manual reading omitted as historical Lispish application data; existing focused corpus smoke remains green and unchanged. This is scope retirement, not completed reading.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.5`
  Status: `superseded`
  Goal: Read and understand supporting conf group 5.
  Scope: `conf/violators.conf` lines 523-1110; `conf/xif.conf` lines 1-64
  Baseline evidence: 652 fragments / 21863 bytes; ordered range SHA-256 `c3d7df0e453accaf0569cc3f879b6a817e3f2a4b1deda86068df1a8ec753c348`.
  Dependencies: .1.4 committed with clean handoff.
  Acceptance: Superseded by .0 historical-data disposition; retain original Scope/digest as inventory only. No physical reading or application verification is claimed for this group; all files and current corpus tests remain.
  Superseded by: `SUPPORTING-SOURCE-READING.0`
  Verification: Further manual reading omitted as historical Lispish application data; existing focused corpus smoke remains green and unchanged. This is scope retirement, not completed reading.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.6`
  Status: `superseded`
  Goal: Read and understand supporting tablescript group 6.
  Scope: `tablescript/designsync.ts` lines 1-4; `tablescript/edalog.ts` lines 1-20; `tablescript/jpcts.ts` lines 1-14; `tablescript/libview_table2ss.ts` lines 1-19; `tablescript/lstype_long_i2chs.ts` lines 1-20; `tablescript/matrix.ts` lines 1-24; `tablescript/module_interface.ts` lines 1-98; `tablescript/network.ts` lines 1-53; `tablescript/nlc.ts` lines 1-138; `tablescript/peruser.ts` lines 1-9; `tablescript/postsyn.ts` lines 1-242; `tablescript/pt_cases_analysis.ts` lines 1-38; `tablescript/qcflow_table2ss.ts` lines 1-431; `tablescript/quick_omap2430c_dft_table2ss.ts` lines 1-12; `tablescript/raw.ts` lines 1-11; `tablescript/seview.ts` lines 1-15; `tablescript/skew.ts` lines 1-53; `tablescript/spyglass.ts` lines 1-26; `tablescript/stan_backend_table2ss.ts` lines 1-61; `tablescript/table2ss.ts` lines 1-212
  Baseline evidence: 1500 fragments / 47282 bytes; ordered range SHA-256 `b0997334b5fc70e981b8d452a574c0cd6030bff6f7685c3cc825198dbb7db8df`.
  Dependencies: .1.5 committed with clean handoff.
  Acceptance: Superseded by .0 historical-data disposition; retain original Scope/digest as inventory only. No physical reading or application verification is claimed for this group; all files and current corpus tests remain.
  Superseded by: `SUPPORTING-SOURCE-READING.0`
  Verification: Further manual reading omitted as historical Lispish application data; existing focused corpus smoke remains green and unchanged. This is scope retirement, not completed reading.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.7`
  Status: `superseded`
  Goal: Read and understand supporting tablescript group 7.
  Scope: `tablescript/table2ss.ts` lines 213-257; `tablescript/tree.ts` lines 1-16; `tablescript/wrapgen.ts` lines 1-9; `tablescript/xhierarchy.ts` lines 1-100
  Baseline evidence: 170 fragments / 5433 bytes; ordered range SHA-256 `7ec16ed9dba9a4a259323295bcb92287a7d96bace88edf84cff8f987913cee8e`.
  Dependencies: .1.6 committed with clean handoff.
  Acceptance: Superseded by .0 historical-data disposition; retain original Scope/digest as inventory only. No physical reading or application verification is claimed for this group; all files and current corpus tests remain.
  Superseded by: `SUPPORTING-SOURCE-READING.0`
  Verification: Further manual reading omitted as historical Lispish application data; existing focused corpus smoke remains green and unchanged. This is scope retirement, not completed reading.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.8`
  Status: `superseded`
  Goal: Read and understand supporting noncore group 8.
  Scope: `noncore/AmbiTiming.pm` lines 1-214; `noncore/EasyTk.pm` lines 1-788; `noncore/EncounTiming.pm` lines 1-216; `noncore/Global.pm` lines 1-61; `noncore/HDisplay.pm` lines 1-32; `noncore/HLinkSubst.pm` lines 1-152; `noncore/HTML/PathLinks.pm` lines 1-37
  Baseline evidence: 1500 fragments / 44204 bytes; ordered range SHA-256 `40b62d3cefc4bd4f39121ed8fd98919ab71a1b0dc13717cda614f8a4753d80c5`.
  Dependencies: .1.21 authored-spec/EBNF reading and .0 historical-data disposition committed with clean handoff; this begins remaining legacy-code review.
  Acceptance: Superseded by .4 current-dependency disposition; preserve original Scope/digest as historical inventory. Retain all sources and current tests; no complete physical reading or application verification is claimed.
  Superseded by: `SUPPORTING-SOURCE-READING.4`
  Verification: Further manual reading omitted: quarantined noncore application code or historical EBNF corpus data is outside the current implementation-reading scope. Existing defect owners and future EBNF-like frontend direction remain unchanged.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.9`
  Status: `superseded`
  Goal: Read and understand supporting noncore group 9.
  Scope: `noncore/HTML/PathLinks.pm` lines 38-40; `noncore/HTTP/FileAccess.pm` lines 1-187; `noncore/HUtils.pm` lines 1-449; `noncore/InteractivePrompt.pm` lines 1-63; `noncore/LibReader.pm` lines 1-48; `noncore/LispML.pm` lines 1-170; `noncore/Lispish.pm` lines 1-160; `noncore/MSOffice/Excel.pm` lines 1-47; `noncore/MagmaTiming.pm` lines 1-262; `noncore/PTiming.pm` lines 1-111
  Baseline evidence: 1500 fragments / 48761 bytes; ordered range SHA-256 `eb774f17b3ee3afefa6bcb4d9c1d0a44e0d7421bf32343bf6d1c124ba37cdbe0`.
  Dependencies: .1.8 committed with clean handoff.
  Acceptance: Superseded by .4 current-dependency disposition; preserve original Scope/digest as historical inventory. Retain all sources and current tests; no complete physical reading or application verification is claimed.
  Superseded by: `SUPPORTING-SOURCE-READING.4`
  Verification: Further manual reading omitted: quarantined noncore application code or historical EBNF corpus data is outside the current implementation-reading scope. Existing defect owners and future EBNF-like frontend direction remain unchanged.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.10`
  Status: `superseded`
  Goal: Read and understand supporting noncore group 10.
  Scope: `noncore/PTiming.pm` lines 112-413; `noncore/PluginUtils.pm` lines 1-200; `noncore/QC/Flow.pm` lines 1-362; `noncore/QC/Summary.pm` lines 1-51; `noncore/QC/TclInterconn.pm` lines 1-129; `noncore/README.md` lines 1-58; `noncore/Reportiming.pm` lines 1-249; `noncore/Table.pm` lines 1-94; `noncore/Table/GenericFilter.pm` lines 1-55
  Baseline evidence: 1500 fragments / 58017 bytes; ordered range SHA-256 `0843025a54da756ff9deeb9142cf83bd10f58852dd8cdaf045152ba98dd4449c`.
  Dependencies: .1.9 committed with clean handoff.
  Acceptance: Superseded by .4 current-dependency disposition; preserve original Scope/digest as historical inventory. Retain all sources and current tests; no complete physical reading or application verification is claimed.
  Superseded by: `SUPPORTING-SOURCE-READING.4`
  Verification: Further manual reading omitted: quarantined noncore application code or historical EBNF corpus data is outside the current implementation-reading scope. Existing defect owners and future EBNF-like frontend direction remain unchanged.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.11`
  Status: `superseded`
  Goal: Read and understand supporting noncore group 11.
  Scope: `noncore/Table/GenericFilter.pm` lines 56-234; `noncore/Table2SS.pm` lines 1-412; `noncore/TableGrep.pm` lines 1-83; `noncore/TableScript.pm` lines 1-425; `noncore/TableSort.pm` lines 1-76; `noncore/TcFlow.pm` lines 1-127; `noncore/Text/VariableSubstitution.pm` lines 1-62; `noncore/Timing/SetupHold.pm` lines 1-136
  Baseline evidence: 1500 fragments / 52510 bytes; ordered range SHA-256 `a747e9d215f83f9273d4eed8711bbf03096ef0b25e0bc6b52bf10c64254dbe7f`.
  Dependencies: .1.10 committed with clean handoff.
  Acceptance: Superseded by .4 current-dependency disposition; preserve original Scope/digest as historical inventory. Retain all sources and current tests; no complete physical reading or application verification is claimed.
  Superseded by: `SUPPORTING-SOURCE-READING.4`
  Verification: Further manual reading omitted: quarantined noncore application code or historical EBNF corpus data is outside the current implementation-reading scope. Existing defect owners and future EBNF-like frontend direction remain unchanged.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.12`
  Status: `superseded`
  Goal: Read and understand supporting noncore group 12.
  Scope: `noncore/Timing/SetupHold.pm` lines 137-316; `noncore/Timing/StanBackend.pm` lines 1-70; `noncore/Timing/StanOmap2430cBackend.pm` lines 1-436; `noncore/TkGui.pm` lines 1-162; `noncore/XLSreader.pm` lines 1-64; `noncore/plugin/common.plg` lines 1-25; `noncore/plugin/duty_cycle_degradation.plg` lines 1-13; `noncore/plugin/network.plg` lines 1-285; `noncore/plugin/qc_summary.plg` lines 1-68; `noncore/plugin/qcflow.plg` lines 1-197
  Baseline evidence: 1500 fragments / 54251 bytes; ordered range SHA-256 `91287f948ba350bed66afd0fdbf05864b18c8a52ea54fa3a33f4c8674af4353e`.
  Dependencies: .1.11 committed with clean handoff.
  Acceptance: Superseded by .4 current-dependency disposition; preserve original Scope/digest as historical inventory. Retain all sources and current tests; no complete physical reading or application verification is claimed.
  Superseded by: `SUPPORTING-SOURCE-READING.4`
  Verification: Further manual reading omitted: quarantined noncore application code or historical EBNF corpus data is outside the current implementation-reading scope. Existing defect owners and future EBNF-like frontend direction remain unchanged.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.13`
  Status: `superseded`
  Goal: Read and understand supporting noncore group 13.
  Scope: `noncore/plugin/qcflow.plg` lines 198-786; `noncore/plugin/raw.plg` lines 1-8; `noncore/plugin/setup_hold_tmax_tmin.plg` lines 1-43; `noncore/plugin/skew.plg` lines 1-171; `noncore/plugin/spyglass.plg` lines 1-145; `noncore/plugin/stan_backend.plg` lines 1-251; `noncore/plugin/stan_omap2430c_backend.plg` lines 1-82; `noncore/plugin/test.plg` lines 1-32; `noncore/plugin/tree.plg` lines 1-179
  Baseline evidence: 1500 fragments / 63370 bytes; ordered range SHA-256 `b7b54dd266db1dc4ad4aea9da7600130f5085e3ac5d37b601ef5514612c861bb`.
  Dependencies: .1.12 committed with clean handoff.
  Acceptance: Superseded by .4 current-dependency disposition; preserve original Scope/digest as historical inventory. Retain all sources and current tests; no complete physical reading or application verification is claimed.
  Superseded by: `SUPPORTING-SOURCE-READING.4`
  Verification: Further manual reading omitted: quarantined noncore application code or historical EBNF corpus data is outside the current implementation-reading scope. Existing defect owners and future EBNF-like frontend direction remain unchanged.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.14`
  Status: `superseded`
  Goal: Read and understand supporting noncore group 14.
  Scope: `noncore/plugin/tree.plg` lines 180-213; `noncore/rvp.pm` lines 1-1466
  Baseline evidence: 1500 fragments / 41582 bytes; ordered range SHA-256 `e25ae44448ff80432df812547d88862b3660ffe2674b9fdf27e6530819b8f51e`.
  Dependencies: .1.13 committed with clean handoff.
  Acceptance: Superseded by .4 current-dependency disposition; preserve original Scope/digest as historical inventory. Retain all sources and current tests; no complete physical reading or application verification is claimed.
  Superseded by: `SUPPORTING-SOURCE-READING.4`
  Verification: Further manual reading omitted: quarantined noncore application code or historical EBNF corpus data is outside the current implementation-reading scope. Existing defect owners and future EBNF-like frontend direction remain unchanged.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.15`
  Status: `superseded`
  Goal: Read and understand supporting noncore group 15.
  Scope: `noncore/rvp.pm` lines 1467-2966
  Baseline evidence: 1500 fragments / 50636 bytes; ordered range SHA-256 `a72d34c8c11412abe59ee638235612b21e3098940f58a45963a07f759c1fc08f`.
  Dependencies: .1.14 committed with clean handoff.
  Acceptance: Superseded by .4 current-dependency disposition; preserve original Scope/digest as historical inventory. Retain all sources and current tests; no complete physical reading or application verification is claimed.
  Superseded by: `SUPPORTING-SOURCE-READING.4`
  Verification: Further manual reading omitted: quarantined noncore application code or historical EBNF corpus data is outside the current implementation-reading scope. Existing defect owners and future EBNF-like frontend direction remain unchanged.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.16`
  Status: `superseded`
  Goal: Read and understand supporting noncore group 16.
  Scope: `noncore/rvp.pm` lines 2967-4254
  Baseline evidence: 1288 fragments / 44029 bytes; ordered range SHA-256 `478f8d4302ec3983f3c0767908d0cd048ecf132996c814c26dd1fd63a63ff2ed`.
  Dependencies: .1.15 committed with clean handoff.
  Acceptance: Superseded by .4 current-dependency disposition; preserve original Scope/digest as historical inventory. Retain all sources and current tests; no complete physical reading or application verification is claimed.
  Superseded by: `SUPPORTING-SOURCE-READING.4`
  Verification: Further manual reading omitted: quarantined noncore application code or historical EBNF corpus data is outside the current implementation-reading scope. Existing defect owners and future EBNF-like frontend direction remain unchanged.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.17`
  Status: `done`
  Activation commit: `4f2508fd5695231cbae98ebef27c8223170a4149`.
  Verification tier: `focused`
  Focused checks: Complete required-range/window reading and source identity; canonical grammar/runtime reconciliation and bounded descriptor checks; prior evidence/source/repair preservation, memory, Knowledge, both histories, rendered book and normal doctrines.
  Canonical trigger: Ordinary source-reading and comprehension evidence only; no implementation, dependency, test, gate or milestone change.
  Goal: Read and understand supporting specs group 17.
  Scope: `specs/BNF.spec` lines 1-65; `specs/DT.spec` lines 1-43; `specs/Lispish.spec` lines 1-86; `specs/ds_vhistory.spec` lines 1-95; `specs/ebnf.spec` lines 1-214; `specs/hlink_substitution.spec` lines 1-29; `specs/ifelse.spec` lines 1-30; `specs/lib_reader.spec` lines 1-15; `specs/operators_try.spec` lines 1-47; `specs/portmap.spec` lines 1-33; `specs/pplugin.spec` lines 1-33; `specs/regdef.spec` lines 1-23; `specs/sdce.spec` lines 1-15; `specs/simenv.spec` lines 1-225; `specs/spec.spec` lines 1-146
  Baseline evidence: 1099 fragments / 62580 bytes; ordered range SHA-256 `8248125baaedfc4f2c1ebdfc253610c654da3ca973c28b3ca10aded6872611a3`.
  Required reading scope: `specs/pplugin.spec` lines 1-33; `specs/spec.spec` lines 1-146
  Required reading evidence: 179 fragments / 26444 bytes; ordered range SHA-256 `910001b25a8dc5581ff6254cb39f5bc5888dbb3c1665af061fa8edc0205a6e39`.
  Scope disposition: .4 retains only current language/runtime grammar dependencies. Other original Scope intervals remain historical fixture inventory without reading credit; no file or test is removed.
  Dependencies: .4 current-dependency disposition committed with clean handoff; begin the three required current grammar groups.
  Acceptance: Read every Required reading scope byte in complete bounded windows; preserve comprehension, canonical facts, owned findings, source identity, focused proof and clean per-leaf continuity. Original Scope is inventory, not an assertion of omitted-byte reading.
  Comprehension: The top grammar copies completed paragraph arrays on each rule header and at LX; ordered token dispatch keeps block/fluent forms ahead of bare edges. Header nodes preserve raw mode, top marker and Unicode label; named regex declarations preserve slot name/pattern, anonymous literals preserve pattern, and action-block nodes retain trimmed target text plus balanced string-aware block text. pplugin gathers name/body pairs into a hash with nested/quoted body handling; it returns text, not executable callbacks. Canonical dual-path/bootstrap, Unicode, permanent-function-owner and legacy-adapter facts remain qualified; later rule bodies belong to .1.18.
  Verification: Supporting .1.17 reads seven complete windows/two required ranges: 179 fragments/26444 bytes, completing pplugin.spec and spec.spec lines1–146. The exact AST probe preserves paragraph grouping, named/anonymous regex nodes, indexed action targets, nested braces and a quoted closing brace; the plugin grammar returns body text without loading the legacy adapter. Unicode/mirror verification passes 806 ranges/9 positive/8 negative/2 distinct pairs. One of three current grammar groups is read; 450 fragments/70337 bytes remain in .1.18-.1.19. Historical .1.1, seventeen superseded groups, all original ranges/sources/tests and existing repair owners remain exact. Next .1.18 continues the self-hosted grammar and function-definition prefix. Range SHA-256 910001b25a8dc5581ff6254cb39f5bc5888dbb3c1665af061fa8edc0205a6e39; window SHA-256 254938dc997bd16d9511d0cbff833be5b7cc064b4225f09bab674aa03ef8a3e2. Exact replay: docs/knowledge/supporting-source-reading-coverage.md. No new demonstrated defect or repair closure; no dependency compilation, full component matrix or canonical CI.
  Candidate proof: Exact independent window/range reconstruction and current three-file scope replay pass. Preserve 2479 prior files byte-exact and earlier evidence in four updated canonical cards; 2615/2618 prior task nodes remain exact, only three current reading/owner nodes change, no new task ID. All defects, original Scope/digests, historical .1.1/.0/.4 and 92 prior book limitation headings remain. Published probe/replay bodies match executed scratch exactly. Knowledge is 1141 facts/9106 keys; memory is 60 lines; histories pass at 401/38082 and 331/37207 lines/bytes. Rendered examples and all normal doctrine hooks govern focused landing.
  Commit: `SUPPORTING-SOURCE-READING.1.17 - read current grammar paragraph and plugin body parsing`

- ID: `SUPPORTING-SOURCE-READING.1.18`
  Status: `done`
  Activation commit: `cf36237dccb500dc8a39c21786c484f0a9ee679b`.
  Verification tier: `focused`
  Focused checks: Complete required-range/window reading and source identity; canonical self-hosted/function/lifecycle reconciliation and focused AST probes; prior evidence/source/repair preservation, memory, Knowledge, both histories, rendered book and normal doctrines.
  Canonical trigger: Ordinary source-reading and comprehension evidence only; no implementation, dependency, test, gate or milestone change.
  Goal: Read and understand supporting specs group 18.
  Scope: `specs/spec.spec` lines 147-226; `specs/tablegrep.spec` lines 1-86; `specs/tclite.spec` lines 1-35; `specs/tkgui.spec` lines 1-22; `specs/user_function_definition.spec` lines 1-115
  Baseline evidence: 338 fragments / 65500 bytes; ordered range SHA-256 `63dfc52c5cc5e8727600df003f2bdbf1b9cfb9d1de64ca5f32d03fc6b56cdae5`.
  Required reading scope: `specs/spec.spec` lines 147-226; `specs/user_function_definition.spec` lines 1-115
  Required reading evidence: 195 fragments / 62203 bytes; ordered range SHA-256 `3cd1f38e22645be4ebff171713b57588cd261e1b2c967c880d5f989cdb1092bb`.
  Scope disposition: .4 retains only current language/runtime grammar dependencies. Other original Scope intervals remain historical fixture inventory without reading credit; no file or test is removed.
  Dependencies: .1.17 committed with clean handoff.
  Acceptance: Read every Required reading scope byte in complete bounded windows; preserve comprehension, canonical facts, owned findings, source identity, focused proof and clean per-leaf continuity. Original Scope is inventory, not an assertion of omitted-byte reading.
  Director provenance (2026-09-13, recorded by .0): tclite.spec attempted to capture basic Tcl constructs. A separate historical Perl tclite script walked its returned AST and executed basic Tcl files; that script is no longer in this repository. Preserve grammar-versus-interpreter distinction; determine current behavior from current source/tests rather than assuming the old interpreter is shipped.
  Comprehension: Explicit fluent forms retain raw text; block forms preserve string-aware nested code; bare fluent attached text and optional capture fields expose precise grammar gaps. Lifecycle and bare-edge selection follows earliest source start, explaining indentation drift. Fixed/variadic self-definition productions omit typed-final forms; the dedicated prefix constructs typed signatures and staged body provenance with body/source spans, pending parse job ordinal and replace-field/body_ast policy. Its malformed-definition construction continues past115 under .1.19. Split markers preserve text/name; directive literal exposes general Perl quote interpolation.
  Verification: Supporting .1.18 completes ten windows/two required ranges: 195 fragments/62203 bytes, finishing spec.spec and reading user_function_definition.spec1–115. Six function comparisons, fourteen edge AST cases, ten mechanism AST cases, three selection comparisons and three literal controls establish five grammar/literal repair roots with seven concrete repair leaves: typed self-description, attached blocks, optional captures, Perl literal fidelity and lifecycle precedence. Primary typed functions remain registered; no repair is closed. Two of three required grammar groups are read (374 fragments/88647 bytes); .1.19 retains 255 fragments/8134 bytes. Historical exclusions, all original sources/tests and earlier repair owners remain intact. Next .1.19 finishes the dedicated function grammar. Ordered range SHA-256 3cd1f38e22645be4ebff171713b57588cd261e1b2c967c880d5f989cdb1092bb; ordered window SHA-256 30e95f636941d945b5b532854562a6c158b63e7a3401848a79cec593178f9dce. Exact replay: supporting-source-reading-coverage and self-hosted-grammar-ast-drift knowledge cards. Reproduction success is not repair signoff; no dependency compilation or canonical CI.
  Candidate proof: Exact independent required range/window and current three-grammar scope audits pass; all ten windows were physically consumed. All 36 dated comparison/control cases exit0, confirming observations rather than repairs. Preserve 2477 prior files byte-exact and earlier evidence in six updated cards; 2614/2618 prior task nodes remain exact, four current owner/reading nodes change, nine new nodes own five grammar/literal repairs and one checker defect. All earlier 92 book limitation headings remain and two qualified limitations are added. Six published replay bodies match executed scratch exactly. Knowledge is 1143 facts/9121 keys; memory is 60 lines; histories pass at 409/39608 and 339/38718 lines/bytes. Rendered limitations/remaining coverage pass; normal doctrine hooks govern focused landing.
  Initial landing failure: Normal hooks rejected the initial task decomposition at the checker's obsolete 88000-line cap; seven doctrines passed and two failed. .2.6 owns the registry/checker disagreement. Revised decomposition keeps implementation and focused verification in each bounded repair leaf, retaining all seven concrete repairs and acceptance criteria while removing nine redundant nodes. Both existing gates and all source/history bytes remain unchanged; fresh normal hook proof is required.
  Commit: `SUPPORTING-SOURCE-READING.1.18 - audit self-hosted grammar fidelity and own five repairs`

- ID: `SUPPORTING-SOURCE-READING.1.19`
  Status: `done`
  Activation commit: `7a3f0b8aa1e649d74be405e822eb462227eb26be`.
  Verification tier: `focused`
  Focused checks: Complete remaining required windows and baseline identity; dedicated signature/body/error source comprehension with exact focused parser controls; prior evidence/source/repair preservation, Knowledge, memory, histories, book and normal doctrines.
  Canonical trigger: Ordinary source-reading evidence only; no implementation or dependency change. Preserve all six repair roots and both task-capacity controls.
  Goal: Read and understand supporting specs group 19.
  Scope: `specs/user_function_definition.spec` lines 116-370; `specs/verilog.spec` lines 1-1; `specs/vhdl.spec` lines 1-384
  Baseline evidence: 640 fragments / 25134 bytes; ordered range SHA-256 `b50e1c4b57d9e600cecfd8fdaa76304228ee7572c25b9731bfe8ebd59f612d36`.
  Required reading scope: `specs/user_function_definition.spec` lines 116-370
  Required reading evidence: 255 fragments / 8134 bytes; ordered range SHA-256 `a580a5d7ae6ba32b9a19fa21a98203742090f7159cd47f131266a47d0b6eb2ae`.
  Scope disposition: .4 retains only current language/runtime grammar dependencies. Other original Scope intervals remain historical fixture inventory without reading credit; no file or test is removed.
  Dependencies: .1.18 committed with clean handoff.
  Acceptance: Read every Required reading scope byte in complete bounded windows; preserve comprehension, canonical facts, owned findings, source identity, focused proof and clean per-leaf continuity. Original Scope is inventory, not an assertion of omitted-byte reading.
  Comprehension: Named captures preserve empty fixed lists and rest-only signatures. Fixed v1 and variadic v2 records duplicate exact signature/body/span identity into inert staged payload/job records; outer finalizer edges retain complete source while linked body_brace, quoted strings, comments and regex tokens shield internal braces. Malformed headers and unbalanced bodies produce diagnostic records. rule_paragraph skips ordinary rule text; later staged registry work assigns real source-order paths and executes body jobs. Current controls prove the bounded cases, not arbitrary lexical completeness.
  Verification: Supporting .1.19 reads two complete windows/255 fragments/8134 bytes and finishes user_function_definition.spec. All three required grammar groups are physically read: five ranges/629 fragments/96781 bytes. The unchanged dedicated AST fixture passes 44 assertions; six exact signature/body/payload/job controls pass. Four matched body comparisons confirm the July self-hosted regex-brace truncation finding; new .2.7 owns its repair, while the older zero-argument audit is linked to .2.3.2. Six grammar/literal repair roots with eight repair leaves and the separate checker owner .2.6 remain open. All original sources, exclusions and earlier repair evidence remain; next .3 independently reconciles supporting reading and routes startup continuation. Ordered range SHA-256 a580a5d7ae6ba32b9a19fa21a98203742090f7159cd47f131266a47d0b6eb2ae; ordered window SHA-256 e6bf546c68d82178106cac912714ae4e731e80555626372a832197e0c2504b71. Exact required-range replay, unchanged fixture extraction and current probes are published in canonical Knowledge. No dependency build, canonical CI, aggregate closeout or defect closure.
  Candidate proof: Exact required windows/current scope and baseline source identity pass. The unchanged fixture block is117 lines/7112 bytes, SHA-256 43fa8370fbabf08787b5e26d37e07cd9379e44ccfefe87f6331117306a54a64e, with two byte-exact helpers; AST44/signature6/body-comparison4 pass. Preserve 2480 prior files byte-exact, prior evidence in five updated cards and 2622/2627 prior task nodes; five current owner/reading/history-reconciliation nodes change, one new regex-body repair leaf is added, all94 previous book limitation headings remain. Four published replay bodies match executed scratch. Knowledge is1143 facts/9121 keys; memory60; histories415/40761 and345/39769 lines/bytes, below required rollover. Rendered book and ordinary doctrine hooks govern landing; task evidence remains within both current capacity controls.
  Commit: `SUPPORTING-SOURCE-READING.1.19 - complete dedicated function grammar reading and reconcile body fidelity`

- ID: `SUPPORTING-SOURCE-READING.1.20`
  Status: `superseded`
  Goal: Read and understand supporting ebnf group 20.
  Scope: `ebnf/builtin_return_annotation.ebnf` lines 1-137; `ebnf/builtin_semantic_annotation.ebnf` lines 1-59; `ebnf/ebnf.ebnf` lines 1-637; `ebnf/json.ebnf` lines 1-29; `ebnf/regex.ebnf` lines 1-279; `ebnf/return_annotation.ebnf` lines 1-205; `ebnf/semantic_annotation.ebnf` lines 1-154
  Baseline evidence: 1500 fragments / 49656 bytes; ordered range SHA-256 `3d30718744f09ca09f71d6417304f2519b09dc83a72feb7a5e8409dc8387b391`.
  Dependencies: .1.19 committed with clean handoff.
  Acceptance: Superseded by .4 current-dependency disposition; preserve original Scope/digest as historical inventory. Retain all sources and current tests; no complete physical reading or application verification is claimed.
  Superseded by: `SUPPORTING-SOURCE-READING.4`
  Verification: Further manual reading omitted: quarantined noncore application code or historical EBNF corpus data is outside the current implementation-reading scope. Existing defect owners and future EBNF-like frontend direction remain unchanged.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.1.21`
  Status: `superseded`
  Goal: Read and understand supporting ebnf group 21.
  Scope: `ebnf/semantic_annotation.ebnf` lines 155-580
  Baseline evidence: 426 fragments / 13669 bytes; ordered range SHA-256 `a28ce647ef9730870842323e24241f8f941f525f30bdfb7cd901f2add66eaea6`.
  Dependencies: .1.20 committed with clean handoff.
  Acceptance: Superseded by .4 current-dependency disposition; preserve original Scope/digest as historical inventory. Retain all sources and current tests; no complete physical reading or application verification is claimed.
  Superseded by: `SUPPORTING-SOURCE-READING.4`
  Verification: Further manual reading omitted: quarantined noncore application code or historical EBNF corpus data is outside the current implementation-reading scope. Existing defect owners and future EBNF-like frontend direction remain unchanged.
  Commit: `none - superseded without additional reading`

- ID: `SUPPORTING-SOURCE-READING.2`
  Status: `pending`
  Goal: Repair and verify supporting-source findings.
  Dependencies: Source and tool evidence. ADR0123 governs scope.
  Children: `.2.1` through `.2.22`.
  Verification: Leaf checks first. Close the parent after designated verification.
  Commit: `pending`

- ID: `SUPPORTING-SOURCE-READING.2.1`
  Status: `done`
  Activation commit: `4d04114fb983b0cde8fcc16e9cc9ea3bff51a33a`.
  Verification tier: `focused`
  Focused checks: Matched preimage RED, Perl definition and lifecycle tests, exact five-CLI AST comparison, Unicode/mirror check and rendered/executed book example.
  Canonical trigger: Final clean push boundary under ADR0073. Existing definition contract repaired in the diagnostic grammar.
  Claim verification: none: Exact contract fixture results, with no new measurement.
  Goal: Preserve accepted typed final-codeblock definitions in the canonical self-hosted AST.
  Dependencies: .1.18 diagnosis, ADR0032 typed declaration, ADR0123 scoped reading.
  Acceptance: Preserve final-only signatures, staged provenance and body spans for both typed forms. Preserve fixed, variadic and malformed controls. Keep the permanent production in `specs/spec.spec` and verify primary registration.
  Verification: `LinkedSpec::Get` reproduced both omissions at `4d04114fb`. `prove -Iperl` definition and lifecycle tests PASS. Five primary CLIs agree on the exact mixed AST. Replay, controls and implementation in `docs/knowledge/self-hosted-grammar-ast-drift.md`.
  Commit: `SUPPORTING-SOURCE-READING.2.1: preserve self-hosted typed function declarations`.

  Acceptance Checklist (.2.1):
  - [x] **REPRODUCE / ISSUE** — Both typed forms disappear from the tree.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `specs/spec.spec` dispatch lacks the typed shell.
  - [x] **FIX** — Emit the typed staged definition on the balanced close.
  - [x] **ADDRESSED (verified)** — Exact staged records and source slices.
  - [x] **NO REGRESSION** — Neighboring parts, legacy signatures and primary invocation.
  - [x] **LOCKSTEP** — Status and pipeline example updated and rendered.

- ID: `SUPPORTING-SOURCE-READING.2.2`
  Status: `done`
  Activation commit: `78b3ec030534b0a2bb1f9c06a85bd98fbe87be77`.
  Verification tier: `focused`
  Focused checks: Matched RED, Perl self-hosted and primary controls, Dart same-line and regex views, five CLI short-body ASTs, nested comparison and exact book example.
  Canonical trigger: Final clean push under ADR0073. Diagnostic AST fidelity and directly affected expectations.
  Claim verification: none: Exact contract cases and distinguishing controls.
  Goal: Preserve optional attached blocks in self-hosted bare fluent edges.
  Dependencies: .1.18 diagnosis, scoped startup under ADR0123, exact named-capture and primary edge controls.
  Acceptance: Retain exact nested block text, selectors and fluent chains. Compare two bodies plus absent, unindexed, header-rest, explicit and grouped controls. Verify the supported primary edge, Dart regex views and book example.
  Verification: `LinkedSpec::Get` and `prove -Iperl` reproduce the four preimage omissions. Focused Perl and Dart checks PASS. Five CLIs match short-body bytes. Exact evidence in `docs/knowledge/self-hosted-grammar-ast-drift.md`.
  Commit: `SUPPORTING-SOURCE-READING.2.2: preserve attached bare fluent blocks`.

  Acceptance Checklist (.2.2):
  - [x] **REPRODUCE / ISSUE** — Four attached bodies omit `code`.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The generated `specs/spec.spec` handler drops the captured `blkBEF`.
  - [x] **FIX** — Emit the optional capture in `code`.
  - [x] **ADDRESSED (verified)** — Exact body recurrences PASS on supported matches.
  - [x] **NO REGRESSION** — Plain, grouped, explicit and primary conditional controls.
  - [x] **LOCKSTEP** — Handbook example and bounded status updated.

- ID: `SUPPORTING-SOURCE-READING.2.3`
  Status: `done`
  Activation commit: `c09b4c27b9db99026c3d4fbe316c3add28796573`.
  Verification tier: `canonical`
  Focused checks: Fields, registration, five CLI ASTs, historical replay and mutation controls.
  Canonical trigger: Parent closeout under ADR0073.
  Claim verification: none: Exact contract cases.
  Children: `.2.3.1` through `.2.3.5`.
  Verification: `bash tools/run_ci_local.sh` binds the staged closeout after .2.7, .2.14, .2.15 and .2.9.
  Commit: `SUPPORTING-SOURCE-READING.2.3: verify function grammar compatibility`.

- ID: `SUPPORTING-SOURCE-READING.2.3.1`
  Status: `done`
  Activation commit: `0dffbca0d3a08c0090e01575757a11d9fa395db4`.
  Verification tier: `focused`
  Focused checks: Matched historical preimage, Perl self-hosted and primary chain tests, five short-body CLI ASTs, exact handbook example.
  Canonical trigger: Final clean push under ADR0073. Recurrence for the existing named capture repair.
  Claim verification: none: Exact historical and current fixture ASTs.
  Goal: Make bare fluent target/index/chain capture access participation-safe.
  Dependencies: Scoped startup under ADR0123, .2.2 clean handoff, named capture implementation at `7186055aa`.
  Acceptance: Preserve participating-capture semantics and exact targets, selectors, chained calls and attached blocks. Assert primary selection and synchronize the book.
  Verification: `LinkedSpec::Get` reproduced the field shift at `0f77d0dc1`. `prove -Iperl` and the five-CLI comparison PASS for absent, numeric and named selectors. `7186055aa` supplied the production implementation.
  Commit: `SUPPORTING-SOURCE-READING.2.3.1: verify bare fluent named captures`.

  Acceptance Checklist (.2.3.1):
  - [x] **REPRODUCE / ISSUE** — An omitted selector shifted the chain into `index`.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The old `specs/spec.spec` handler used compact numbered captures.
  - [x] **FIX** — Verified named reads from `7186055aa` and added recurrence.
  - [x] **ADDRESSED (verified)** — Exact three selector shapes with the whole chain.
  - [x] **NO REGRESSION** — Primary selected-slot return and attached body controls.
  - [x] **LOCKSTEP** — Handbook example and task chronology.

- ID: `SUPPORTING-SOURCE-READING.2.3.2`
  Status: `done`
  Activation commit: `b24353b102040b50565da6ca4a64d8f3da8f4a9f`.
  Verification tier: `focused`
  Focused checks: Historical RED, Perl definition and Dart view tests, five CLI ASTs, book.
  Canonical trigger: Final clean push under ADR0073.
  Claim verification: none: Exact contract cases.
  Goal: Make fixed zero-argument function capture access participation-safe.
  Dependencies: Scoped startup under ADR0123, .2.3.1 clean handoff, .1.19 and STAGED-LINKED-PARSING.5.2 diagnosis.
  Acceptance: Preserve the empty and nonempty fixed signatures and complete bodies. Verify primary registration, governed mirrors and book.
  Verification: `LinkedSpec::Get` RED in preimage, `prove -Iperl`, Dart analysis/tests and five CLI ASTs PASS. .2.10 owns primary return escape.
  Commit: `SUPPORTING-SOURCE-READING.2.3.2: preserve fixed empty parameter captures`.

  Acceptance Checklist (.2.3.2):
  - [x] **REPRODUCE / ISSUE** — Zero arguments put body text in `params`.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `specs/spec.spec` read numbered positions after an optional capture.
  - [x] **FIX** — Use named reads and route the authored Dart prefix.
  - [x] **ADDRESSED (verified)** — Empty, padded-empty and nonempty fixed nodes.
  - [x] **NO REGRESSION** — Primary registration, quoted body and typed controls.
  - [x] **LOCKSTEP** — Handbook example and task chronology.

- ID: `SUPPORTING-SOURCE-READING.2.3.3`
  Status: `done`
  Activation commit: `2c5acf0501a37101e971c142e00d99f03802418d`.
  Verification tier: `focused`
  Focused checks: Matched Perl and Dart RED/GREEN, exact CLI ASTs, mirror check and rendered handbook examples.
  Canonical trigger: Parent and final push under ADR0073.
  Claim verification: none: Exact contract cases.
  Goal: Preserve rest-only variadic definition fields.
  Acceptance: Retain the empty fixed prefix, rest name, minimum arity, body and fixed-prefix controls for both grammar consumers. Align the mirror and book.
  Verification: `LinkedSpec::Get` reproduced shifted/missing captures. Shell, primary registry and five flat-body CLI ASTs PASS. .2.9 owns the Rust nested comparison gap.
  Commit: `SUPPORTING-SOURCE-READING.2.3.3: preserve rest-only variadic captures`.

  Acceptance Checklist (.2.3.3):
  - [x] **REPRODUCE / ISSUE** — Optional capture shifts rest name and body.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `spec.spec` reads compact numbered fields.
  - [x] **FIX** — Use named reads and the authored Dart signature prefix.
  - [x] **ADDRESSED (verified)** — Exact rest-only and padded declarations.
  - [x] **NO REGRESSION** — Fixed-prefix, fixed, typed and primary controls.
  - [x] **LOCKSTEP** — Handbook AST and scope records.

- ID: `SUPPORTING-SOURCE-READING.2.3.4`
  Status: `done`
  Claim verification: none: Exact Git source identity controls.
  Issue: `tools/test_reference_scope.py` rejected Lua interpreter and Dart matcher bytes at stale pins.
  Fix: `verify_objectives.py` verifies the parent and bytes of Lua `16d0a894c` and each Dart matcher successor through `c0044168d`.
  Verification: Reference scope, original image restoration and rejected mutations.
  Commit: Included in parent `.2.3` canonical closeout.

- ID: `SUPPORTING-SOURCE-READING.2.3.5`
  Status: `done`
  Claim verification: none: Exact contract cases.
  Issue: Phase 0 expects pre-`b1aa4fd17` Array helpers and pre-`568f03b5e` regex plan.
  Verification: Guarded source, native/emitted values, fifteen regex groups and exact prior fixture inverse.
  Commit: Included in parent `.2.3` canonical closeout.

- ID: `SUPPORTING-SOURCE-READING.2.4`
  Status: `done`
  Activation commit: `845ff51da8cfe30e4d546abd64d81197f3aa3c78`.
  Goal: Preserve sigils, quotes, backslashes and supported escapes for both Perl quote styles across directive, aggregate, runtime and emitted values.
  Issue: Dot's standalone double-quoted `return("a\r\nb")` yields physical CR/LF on Perl. Rust, Dart, Julia, PUC Lua and LuaJIT all return the authored backslashes and letters. The Perl AST preserves those bytes before its generated host literal reinterprets them. Directives and aggregate values expose the same divergence.
  Dependencies: `.1.18`, startup .3/.4/.5 and the grammar-drift card's `@capture_gaps` controls.
  Verification tier: `focused`
  Focused checks: Native, emitted and loaded Perl values. Original Dot CLI case, self-hosted directive, multiline quote controls, ActionIR suite, Phase 0 and mdBook.
  Canonical trigger: Next clean push, alongside the hosted recheck.
  Claim verification: none: Exact returned string values and authored character sequences.
  Commit: `SUPPORTING-SOURCE-READING.2.4: preserve DSL string values in generated Perl`.

  Acceptance Checklist (.2.4):

  - [x] **REPRODUCE / ISSUE** — `bin/linkedspec` and the new generated-source regression returned CR/LF where the typed string and the peer CLI routes retained written backslashes.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `LinkedSpec::call_spec_handler_subst` showed that typed and fallback lowering passed the DSL quote token into Perl string interpolation.
  - [x] **FIX** — Emit a Perl literal from the parsed value for strings and typed keys. Keep the DSL reconstruction path separate. Use physical line endings in the multiline regex tests that check them.
  - [x] **ADDRESSED (verified)** — The Dot `bin/linkedspec` case agrees with PUC Lua and LuaJIT. The native and loaded generated-source test preserves the expected strings, and the explicit `capture_gaps_directive` CLI entry retains `@capture_gaps`.
  - [x] **NO REGRESSION** — Perl syntax checks, `prove -Iperl t/actionir_ast_parser.t t/multiline_helper_pattern_validation.t t/generated_source_contract.t`, historical source controls, and `prove -v -Iperl t/phase0_regression.t` PASS. Full canonical pre-push CI remains separately scheduled.
  - [x] **LOCKSTEP** — The mdBook teaches the same quote and backslash behavior. Its complete regex examples pass through the public loader and fresh generated processes.

- ID: `SUPPORTING-SOURCE-READING.2.5`
  Status: `done`
  Activation commit: `def6cf5029654d97cc10d05475d7f4cc6f4ead65`.
  Verification tier: `focused`
  Focused checks: Matched Perl and Dart tests, five CLI comparisons, Unicode mirrors and handbook.
  Canonical trigger: Deferred until the feature verification or push boundary under ADR0073.
  Claim verification: none: Exact AST and capture cases.
  Goal: Reserve lifecycle fluents on indented member lines.
  Intake owner: `.1.18`; requires startup .3/.4/.5.
  Verification: Matched Perl 117 and Dart 36 pass. Five CLI ASTs agree. Exact book and Unicode controls pass. Full gate deferred.
  Commit: `SUPPORTING-SOURCE-READING.2.5: preserve indented lifecycle fluents`.
  Acceptance Checklist (.2.5):
  - [x] **REPRODUCE / ISSUE** — Indented fluents became bare edges.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The anchored bare rule starts before the lifecycle match. See the grammar-drift card.
  - [x] **FIX** — Reserve the marker-dot prefix in the bare fluent and honor it in Dart.
  - [x] **ADDRESSED (verified)** — All markers at three indent levels, including complete nested and quoted text.
  - [x] **NO REGRESSION** — Neighbor and indexed forms retained. Two stale Dart variadic-view expectations reproduce on activation and pass with exact named fields.
  - [x] **LOCKSTEP** — Task, Knowledge, live docs, book and grammar mirrors agree.

- ID: `SUPPORTING-SOURCE-READING.2.6`
  Status: `done`
  Activation commit: `693e11e48168aba753b179b88cdb6800d4b06513`.
  Verification tier: `focused`
  Focused checks: Exact approved patch identity; Perl syntax,37 internal self-tests,50 registry cases and RED/GREEN boundaries; actual task metadata and all doctrines; source/registry/history preservation, memory, Knowledge, histories and rendered book.
  Canonical trigger: Director granted the prepared two-action proposal on 2026-09-13: this exact checker correction before remaining startup reading and focused verification instead of full CI for this correction and the separate supporting-reading closeout. No later or blanket waiver.
  Goal: Reconcile the task partition checker with the canonical approved task-evidence capacity and prevent silent duplicate-limit drift.
  Intake owner: .1.18 commit verification; normal hooks reject the complete candidate before any commit lands.
  Evidence: Historical .1.18 diagnosis: older hardcoded88000-line/9437184-byte ceilings disagreed with the canonical92000/10485760 registry; repeated old self-tests missed the mismatch. The dated original and exact approved patch remain in task-partition-capacity-registry-drift.
  Dependencies: Clean activation verified at 693e11e48168aba753b179b88cdb6800d4b06513; explicit director grant authorizes the exact prepared .2.6 correction before remaining startup reading with focused proof. The separately approved supporting .1/startup .3.7 closeout follows this clean commit. Other startup prerequisites and later canonical boundaries remain.
  Acceptance: Keep every approved ceiling and source/history record; align duplicate enforcement and add registry-agreement recurrence, inclusive/overflow controls and all normal doctrine proof. Exact checker/registry reproduction lives in docs/knowledge/task-partition-capacity-registry-drift.md. No new limit increase or dependency rebuild is proposed.
  Verification: Applied source SHA-2569f4e5c1a3f268fc8364e6430583a8df58a522cd9c12bc24575d11181758a0206 matches the granted draft exactly. Perl syntax and actual partition gate PASS;37 internal self-tests and50 detached registry cases PASS, with original four agreement errors and applied zero. Registry limits stay byte-exact; focused preservation, memory, Knowledge, histories, rendered book and all normal doctrines govern landing. Exact current replay TASK_CHECKER_APPLIED_PROOF and ADR0120 preserve authorization/evidence. No canonical CI receipt or dependency build is claimed.
  Candidate proof: Preserve2481 prior files byte-exact, all prior recipe blocks,2625/2628 prior task nodes, all94 book limitation headings and the exact registry bytes; only three current owner nodes change and no ID is added. Actual task metadata PASS at104 files/88010 lines/9383610 bytes before this annotation. Memory60; histories427/42949 and357/41947 lines/bytes; rendered status confirms applied enforcement and retained repairs. Normal doctrine hooks govern final landing.
  Commit: `SUPPORTING-SOURCE-READING.2.6 - align task checker with approved registry and prevent limit drift`
  Acceptance Checklist (.2.6):
  - [x] **REPRODUCE / ISSUE** — scripts/check_task_tree_metadata.sh originally rejects approved task capacity; exact historical functions reproduce four registry-agreement errors.
  - [x] **ROOT CAUSE (WHY + WHERE)** — scripts/check_task_tree_partitions.pl:222 retained older aggregate constants and repeated them in self-tests; the registry independently admitted larger ceilings.
  - [x] **FIX** — Apply the exact approved one-file patch; align aggregate boundaries and validate all five registry boundaries on each invocation, preserving registry limits and member safeguards.
  - [x] **ADDRESSED (verified)** — TASK_CHECKER_APPLIED_PROOF records four original agreement errors to zero applied;50 registry cases PASS and actual partition validation exits0.
  - [x] **NO REGRESSION** — Perl syntax and37 internal self-tests PASS; scripts/check_task_tree_metadata.sh and normal doctrine hooks validate actual collection/partitions. ADR0120 grants focused proof for this correction.
  - [x] **LOCKSTEP** — Task, ADR0120, Knowledge, roadmaps, book, CHANGES, DEVELOPMENT_NOTES and MEMORY describe the applied correction and separately authorized next closeout; git diff --check verifies hygiene.

- ID: `SUPPORTING-SOURCE-READING.2.7`
  Status: `done`
  Activation commit: `67e3a45f06de85404f9f43945634c252ad8e01b7`.
  Verification tier: `focused`
  Focused checks: Matched Perl 71 and Dart 34, five flat CLI ASTs, mirrors and rendered book.
  Canonical trigger: Parent `.2.3` after implementation and final push.
  Claim verification: none: Exact AST and capture cases.
  Goal: Preserve regex braces in fixed and variadic bodies.
  Verification: Reproduced truncation and malformed ownership before the change. Complete bodies and handbook output pass after it.
  Commit: `SUPPORTING-SOURCE-READING.2.7: preserve regex braces in function bodies`.
  Acceptance Checklist (.2.7):
  - [x] **REPRODUCE / ISSUE** — `/}/` closes the body early.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The two body captures protect quotes only. See the function audit card.
  - [x] **FIX** — Consume regex and comment tokens before braces.
  - [x] **ADDRESSED (verified)** — Exact body, escaped slash, and following rule after a malformed body.
  - [x] **NO REGRESSION** — Neighbor and division controls. Existing Rust nesting `.2.9` and mixed slash `.2.14` remain owned.
  - [x] **LOCKSTEP** — Handbook example and task records.

- ID: `SUPPORTING-SOURCE-READING.2.8`
  Status: `done`
  Activation commit: `291e2e00de822ab47b96418524018af8c565c6f4`.
  Verification tier: `focused`
  Focused checks: Matched edge RED/GREEN, selected Perl consumers, native and fresh handbook example, rejected emission and render.
  Canonical trigger: Final clean push under ADR0073.
  Claim verification: none: Exact diagnostic and return cases.
  Goal: Keep attached `with` at Perl fluent edges out of invalid host Perl.
  Acceptance: Diagnose bare and explicit edges before emission while preserving attached controls and structured value use.
  Verification: `LinkedSpec::Get` preimage emits host syntax errors. Typed rule, target and line checks, value controls and emission PASS.
  Commit: `SUPPORTING-SOURCE-READING.2.8: diagnose contextual with on fluent edges`.

  Acceptance Checklist (.2.8):
  - [x] **REPRODUCE / ISSUE** — Attached `with` reaches host syntax failure.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The bootstrap renderer injects a label into a contextual value helper.
  - [x] **FIX** — Retain the attached method and diagnose it in edge normalization.
  - [x] **ADDRESSED (verified)** — Action and blind, bare and explicit, with exact line and target.
  - [x] **NO REGRESSION** — Attached `if` and structured value execution.
  - [x] **LOCKSTEP** — Handbook example and adjacent repair owners.

- ID: `SUPPORTING-SOURCE-READING.2.9`
  Status: `done`
  Activation commit: `568f03b5eddc4bbd4168a6923e1e336ba3104bfb`.
  Verification tier: `focused`
  Focused checks: Matched Rust regression, 41 Rust checks, five CLI ASTs and handbook.
  Canonical trigger: Parent and final push.
  Claim verification: none: Exact AST and capture cases.
  Verification: Both starts, full bodies, labels and spans pass. `.2.16` owns the direct RGX failure.
  Commit: `SUPPORTING-SOURCE-READING.2.9: preserve complete Rust comparison bodies`.
  Acceptance Checklist (.2.9):
  - [x] **REPRODUCE / ISSUE** — Missing or shortened Rust comparison nodes.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The combined RGX slot loses its braced match.
  - [x] **FIX** — Match the authored prefix and body through separate public calls.
  - [x] **ADDRESSED (verified)** — Nested functions, both edge starts and mixed slash.
  - [x] **NO REGRESSION** — Authored order, capture spans and malformed recovery.
  - [x] **LOCKSTEP** — Handbook and exact dependency evidence.

- ID: `SUPPORTING-SOURCE-READING.2.10`
  Status: `done`
  Activation commit: `e5e429c85ec798948f27bff645162c9f62ddcfff`.
  Verification tier: `focused`
  Focused checks: Native, emitted and descriptor RED/GREEN, original MVP control, exact handbook example and syntax.
  Canonical trigger: Final clean push under ADR0073.
  Claim verification: none: Exact return and diagnostic cases.
  Goal: Keep unsupported Perl function statements out of the caller's control flow.
  Acceptance: Preserve the function MVP diagnostic for direct controls and local returns in admitted conditional value blocks.
  Verification: `LinkedSpec::Get` shows preimage caller escape and missing helper attribution. `prove -Iperl` native/fresh controls and the existing MVP case PASS.
  Commit: `SUPPORTING-SOURCE-READING.2.10: contain unsupported function control`.

  Acceptance Checklist (.2.10):
  - [x] **REPRODUCE / ISSUE** — A direct conditional return exits its caller.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `MethodLowering.pm` lets direct control reach the source fallback.
  - [x] **FIX** — Route direct controls through the MVP rejection.
  - [x] **ADDRESSED (verified)** — Native and freshly emitted callers continue.
  - [x] **NO REGRESSION** — Returned value blocks and the original mixed marker control.
  - [x] **LOCKSTEP** — Exact formal grammar example and bounded status.

- ID: `SUPPORTING-SOURCE-READING.2.11`
  Status: `done`
  Activation commit: `84d23e1441c55cdd18a38811218218d8d95e5db9`.
  Verification tier: `focused`
  Focused checks: Matched Perl RED/GREEN, contextual and computed-read controls, fresh handbook execution and render.
  Canonical trigger: Final clean push under ADR0073.
  Claim verification: none: Exact return, effect and diagnostic cases.
  Goal: Lower standalone Perl contextual `with` through value discard.
  Acceptance: Preserve both spellings and call surfaces, local returns and caller effects in native and emitted code.
  Verification: `LinkedSpec::Get` preimage fails to compile. Native/emitted and repaired preimage error checks PASS.
  Commit: `SUPPORTING-SOURCE-READING.2.11: lower standalone contextual with`.

  Acceptance Checklist (.2.11):
  - [x] **REPRODUCE / ISSUE** — Standalone contextual `with` reaches raw Perl.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The value-drop scanner omits contextual calls.
  - [x] **FIX** — Select the typed call or receiver chain for existing discard lowering.
  - [x] **ADDRESSED (verified)** — Scoped effects and return behavior in native and emitted code.
  - [x] **NO REGRESSION** — Value-context, dynamic callback and malformed arity controls.
  - [x] **LOCKSTEP** — Handbook example and explicit-callback repair owner.

- ID: `SUPPORTING-SOURCE-READING.2.12`
  Status: `done`
  Goal: Verify Rust and Dart edge-body ownership and independent initialization.
  Children: `.2.12.1` through `.2.12.4`.
  Verification: Focused evidence in `docs/knowledge/fluent-edge-block-ownership.md`. Canonical proof in .2.12.4.
  Commit: Closed with `.2.12.4`.

- ID: `SUPPORTING-SOURCE-READING.2.12.1`
  Status: `done`
  Activation commit: `e270ae0c680fddc181698094b73942c3e0cc4f8b`.
  Verification tier: `focused`
  Focused checks: Matched parser RED/GREEN, rebuilt primary CLI, attached and independent controls, rustfmt and rendered book.
  Canonical trigger: Parent and final push under ADR0073.
  Claim verification: none: Exact parser and CLI cases.
  Goal: Keep Rust explicit fluent edge remainders out of initial lifecycle execution.
  Acceptance: Verify the two detached-body specimens, attached controls and independent initialization.
  Verification: `LinkedSpec::Get` provides the Perl ownership comparator. Rust's native typed AST and CLI reproduce detachment. Exact source errors and direct CLI controls PASS.
  Commit: `SUPPORTING-SOURCE-READING.2.12.1: reject detached Rust fluent edge blocks`.

  Acceptance Checklist (.2.12.1):
  - [x] **REPRODUCE / ISSUE** — Rust executes the remainder as an initializer.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Body collection reinterprets an edge's unconsumed brace suffix.
  - [x] **FIX** — Diagnose that suffix at both collection entry points.
  - [x] **ADDRESSED (verified)** — Physical line, action and blind controls.
  - [x] **NO REGRESSION** — `.when`, structured value and separate initialization.
  - [x] **LOCKSTEP** — Handbook status and exact direct CLI examples.

- ID: `SUPPORTING-SOURCE-READING.2.12.2`
  Status: `done`
  Activation commit: `4544895ad59251ac197931e456ebf82d02cb8552`.
  Verification tier: `focused`
  Focused checks: Matched Dart RED/GREEN, parser and suffix controls, direct CLI examples, format, analysis and book.
  Canonical trigger: Parent and final push under ADR0073.
  Claim verification: none: Exact parser and CLI cases.
  Goal: Keep Dart explicit fluent edge remainders out of initial lifecycle execution.
  Acceptance: Verify both original specimens, dotted continuations, attached controls and independent initialization.
  Verification: `LinkedSpec::Get` provides the Perl ownership comparator. Dart native AST and CLI reproduce detachment. Exact source diagnostics and CLI controls PASS.
  Commit: `SUPPORTING-SOURCE-READING.2.12.2: reject detached Dart fluent edge blocks`.

  Acceptance Checklist (.2.12.2):
  - [x] **REPRODUCE / ISSUE** — An orphaned block runs during initialization.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Dart's body reader reparses a fluent brace suffix as a lifecycle block.
  - [x] **FIX** — Check explicit tails and standalone continuations before collecting them.
  - [x] **ADDRESSED (verified)** — Source errors and no CLI invocation.
  - [x] **NO REGRESSION** — Structured, `.when` and independent initialization controls.
  - [x] **LOCKSTEP** — Handbook examples and the Rust continuation owner.

- ID: `SUPPORTING-SOURCE-READING.2.12.3`
  Status: `done`
  Activation commit: `fae35c0ddff8bdcdace95a877d937476028008d8`.
  Verification tier: `focused`
  Focused checks: Matched Rust parser RED/GREEN, rebuilt CLI, exact continued handbook example and rustfmt.
  Canonical trigger: .2.12.4 and final push under ADR0073.
  Claim verification: none: Exact parser and CLI cases.
  Goal: Reject detached Rust blocks after a dotted edge continuation.
  Acceptance: Preserve legal multiline chains and independent initializers with exact native and CLI recurrence.
  Verification: `LinkedSpec::Get` provides the Perl ownership comparator. Rust's native typed AST and rebuilt CLI prove both continuation layouts and the valid chain. PASS.
  Commit: `SUPPORTING-SOURCE-READING.2.12.3: reject detached Rust continuation blocks`.

  Acceptance Checklist (.2.12.3):
  - [x] **REPRODUCE / ISSUE** — Continued `.with()` executes a detached initializer.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The standalone fluent fallback leaves a block remainder.
  - [x] **FIX** — Reuse the body remainder check for that fallback.
  - [x] **ADDRESSED (verified)** — Source method/line and CLI rejection.
  - [x] **NO REGRESSION** — Plain continuation, previous edge diagnosis and separate initialization.
  - [x] **LOCKSTEP** — Handbook example and deferred canonical owner.

- ID: `SUPPORTING-SOURCE-READING.2.12.4`
  Status: `done`
  Activation commit: `8ead77b20b1bc6eecbf08ef3a892a1afd5e03cfe`.
  Verification tier: `canonical`
  Focused checks: Rust/Dart parser and primary CLI ownership, controls and book.
  Canonical trigger: Parent closeout under ADR0073.
  Claim verification: none: Exact contract cases.
  Verification: 27 Rust and five Dart tests. Five exact CLI cases per backend. `bash tools/run_ci_local.sh` binds the closeout.
  Commit: `SUPPORTING-SOURCE-READING.2.12.4: verify fluent edge body ownership`.

- ID: `SUPPORTING-SOURCE-READING.2.13`
  Status: `done`
  Activation commit: `1bf7087751bf5608cc2264994a7c8e3c0cc034f6`.
  Verification tier: `focused`
  Focused checks: Matched Perl RED/GREEN, computed-read controls, codegen diagnostics and native/fresh rendered handbook example.
  Canonical trigger: Final clean push under ADR0073.
  Claim verification: none: Exact return, effect and diagnostic cases.
  Goal: Lower standalone Perl `with` calls with explicit and bound callbacks.
  Acceptance: Preserve both call surfaces, ordered effects and the restored callback. Verify native and emitted code and computed reads.
  Verification: `LinkedSpec::Get` preimage reaches raw failure. Exact callback cases and computed-read fences PASS.
  Commit: `SUPPORTING-SOURCE-READING.2.13: discard explicit with callback results`.

  Acceptance Checklist (.2.13):
  - [x] **REPRODUCE / ISSUE** — Explicit and bound standalone callbacks fall through to raw Perl.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The discard scanner and precheck select only contextual forms.
  - [x] **FIX** — Select typed with calls and validate operands in the statement route.
  - [x] **ADDRESSED (verified)** — Helper and receiver callbacks run once with scope restoration.
  - [x] **NO REGRESSION** — Contextual forms, malformed calls and computed-read boundaries.
  - [x] **LOCKSTEP** — Handbook example and task records.

- ID: `SUPPORTING-SOURCE-READING.2.14`
  Status: `done`
  Activation commit: `6c707affb68cb3a3237f16b19e0e8613fd609b35`.
  Verification tier: `focused`
  Focused checks: Perl 72, Dart 35, four matching comparison CLIs, unchanged Rust comparison and primary Perl/Rust book examples.
  Canonical trigger: Parent `.2.3` and clean push.
  Claim verification: none: Exact AST and execution cases.
  Goal: Keep division and a later regex in the function body.
  Verification: Both primary examples and four comparison CLIs pass. Rust comparison retains its activation output under `.2.9`.
  Commit: `SUPPORTING-SOURCE-READING.2.14: preserve division before function regexes`.
  Acceptance Checklist (.2.14):
  - [x] **REPRODUCE / ISSUE** — Division borrows a later pattern opener.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The definition token accepts an incomplete action continuation.
  - [x] **FIX** — Guard parenthesized candidates and derive the Dart token from authored source.
  - [x] **ADDRESSED (verified)** — Exact fixed and variadic source and primary call output.
  - [x] **NO REGRESSION** — Grouped shell shapes and following rules. `.2.9` and `.2.15` retain independent gaps.
  - [x] **LOCKSTEP** — Handbook, function audit card and task records.

- ID: `SUPPORTING-SOURCE-READING.2.15`
  Status: `done`
  Activation commit: `c0044168d7a2b8fb2984d210ed26db79c4b13f62`.
  Verification tier: `focused`
  Focused checks: Matched Perl lifecycle and function regressions, native/fresh book values and render.
  Canonical trigger: Final clean push.
  Claim verification: none: Exact values and diagnostics.
  Verification: Perl 87 checks pass. Both handbook routes return `[1,1,4]`.
  Commit: `SUPPORTING-SOURCE-READING.2.15: preserve grouped regex braces in Perl helpers`.
  Acceptance Checklist (.2.15):
  - [x] **REPRODUCE / ISSUE** — Grouped brace patterns fail validation or return null.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The operand guard rejects a literal brace.
  - [x] **FIX** — Accept a brace that closes no scanned brace pair.
  - [x] **ADDRESSED (verified)** — Inline, receiver, function and generated calls.
  - [x] **NO REGRESSION** — Nonmatch, division and false-terminator controls.
  - [x] **LOCKSTEP** — Handbook and audit card.

- ID: `SUPPORTING-SOURCE-READING.2.16`
  Status: `done`
  Goal: Obtain and verify the RGX fix for character classes before recursive bodies.
  Children: `.2.16.1`, `.2.16.2`, `.2.16.3`.
  Acceptance: Track acknowledgement and commitment. Retire the temporary `.2.9` workaround after upstream verification.
  Commit: `.2.16.2` verified adoption. `.2.16.3` returned the result.

- ID: `SUPPORTING-SOURCE-READING.2.16.1`
  Status: `done`
  Activation commit: `5878c09c86fbceec012cee9174e3ca5a063aabb0`.
  Verification tier: `focused`
  Focused checks: Standalone public RGX repro, distinguishing controls and book.
  Canonical trigger: No runtime change. Final push and .2.16.2 retirement require canonical proof.
  Claim verification: none: Exact match results, no new measurement.
  Goal: Prepare and track a self-contained report and vendor workflow.
  Verification: Two builds and Cargo reproduce both misses with seven passing controls. The report records the delivery blocker.
  Commit: `SUPPORTING-SOURCE-READING.2.16.1: prepare RGX recursive match report`.

- ID: `SUPPORTING-SOURCE-READING.2.16.2`
  Status: `done`
  Activation commit: `7f526d665b49f931b361cf57d80c96b61f06ca28`.
  Verification tier: `canonical`
  Focused checks: Standalone RGX match cases, Rust matching/functions, five comparison CLIs and book.
  Canonical trigger: Dependency pin and matcher removal.
  Claim verification: none: Exact contract cases.
  Goal: Verify the pushed RGX fix and remove the temporary matcher.
  Children: `.2.16.2.1`, `.2.16.2.2`.
  Authority: Director clarified Git-managed submodule updates on December 6. Adopt `bd49eab4bcedd40c051837fec8d673cc5e49978a`.
  Verification: Exact repro, 33 regex and eight function tests, five comparison CLIs, six document suites and canonical CI.
  Commit: `SUPPORTING-SOURCE-READING.2.16.2: adopt the published RGX recursive match fix`.

- ID: `SUPPORTING-SOURCE-READING.2.16.2.1`
  Status: `done`
  Activation commit: `a5f840a87d6e07a2ffc248198e5af7988808d014`.
  Verification tier: `focused`
  Focused checks: Directed ReasonBraid send, receipt, vendor response and book.
  Canonical trigger: Parent fix adoption and final push.
  Claim verification: none: Delivery and reported status, no measurement.
  Goal: Record private vendor delivery, acknowledgement and pending publication.
  Verification: RGX accepted ownership and reports both misses fixed. Private receipts and follow-up are in the report.
  Commit: `SUPPORTING-SOURCE-READING.2.16.2.1: record RGX repair commitment`.

- ID: `SUPPORTING-SOURCE-READING.2.16.2.2`
  Status: `done`
  Activation commit: `7a81c462a0a16bb0b5f85ca08b5c2df45a6c3636`.
  Verification tier: `focused`
  Focused checks: Public bootstrap and nine-case Cargo repro at the published revision, book.
  Canonical trigger: Parent dependency adoption and final push.
  Claim verification: none: Exact contract cases.
  Verification: Published `bd49eab4bcedd40c051837fec8d673cc5e49978a` passes both full spans and all seven controls.
  Commit: `SUPPORTING-SOURCE-READING.2.16.2.2: verify the published RGX reproducer`.

- ID: `SUPPORTING-SOURCE-READING.2.16.3`
  Status: `done`
  Activation commit: `741eb7240a7d7d6bed70d19b3af60d1408199d78`.
  Verification tier: `focused`
  Focused checks: Directed reply receipt, exact Gitlink, committed receipt and book.
  Canonical trigger: Technical closeout verified in .2.16.2. This leaf records delivery.
  Claim verification: none: Delivery receipt.
  Verification: Private RGX reply queued. Receipt and adoption hash are in the report.
  Commit: `SUPPORTING-SOURCE-READING.2.16.3: return the verified RGX adoption result`.

- ID: `SUPPORTING-SOURCE-READING.2.17`
  Status: `deferred`
  Goal: Make offline emitted-host verification use reproducible dependencies.
  Reproduce: `tools/probe_staged_diagnostic_carriers.sh` cannot resolve a fresh host with only yanked `pin-project-lite` 0.2.17 cached.
  Prior local outcome: Fetching 0.2.19 restored the gate.
  Next: `HOSTED-CI.2.2.7` owns the required CI probes after the fresh hosted failure. Other emitted-host verification remains deferred.
  Claim verification: none: Exact dependency resolution result.
  Commit: `pending`

- ID: `SUPPORTING-SOURCE-READING.2.18`
  Status: `deferred`
  Owner: LinkedSpec engineer.
  Goal: Restore independent objective-image replay.
  Reproduce: `bash tools/run_python_project_data.sh tools/test_current_objective_images.py` has stale transition and admission expectations. Canonical isolated recovery belongs to .58.3.
  Schedule: Next objective audit. Preserve exact Git images.

- ID: `SUPPORTING-SOURCE-READING.2.19`
  Status: `done`
  Activation commit: `b821596e539cf9519a9469963113c314050ac3a0`.
  Goal: Align the canonical Perl gap-capture assertion with the repaired directive literal.
  Issue: Canonical CI reports one failing assertion in the Perl inter-match gap suite. The permanent grammar returns the authored `@capture_gaps` text, while the full AST expectation still captures the old empty field.
  Acceptance: Update the one current expectation, preserve the complete AST comparison and historical fixture bytes, and verify the Perl gap suite and its source replay.
  Verification tier: `focused`
  Focused checks: `bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/inter_match_gap_capture_perl_contract.t`, `bash tools/run_python_project_data.sh tools/check_inter_match_gap_capture_contract.py`, and `bash tools/run_python_project_data.sh tools/test_reference_scope.py`.
  Canonical trigger: Next clean push under HOSTED-CI.2.2.4.
  Claim verification: none: Exact expected AST, current fixture and retained Git predecessor.
  Commit: `SUPPORTING-SOURCE-READING.2.19: expect the preserved gap directive`.

  Acceptance Checklist (.2.19):

  - [x] **REPRODUCE / ISSUE** — Canonical Perl gap-capture execution fails at the permanent grammar AST comparison on the empty expected field.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `specs/spec.spec` authors `"@capture_gaps"` in the directive node. `.2.4` preserves it through the Perl literal emitter. The current AST comparison still expects the prior interpolation result.
  - [x] **FIX** — Expect the literal in the existing full AST comparison. Register the exact predecessor test image for historical replay.
  - [x] **ADDRESSED (verified)** — The Perl gap-capture suite and the neutral contract pass.
  - [x] **NO REGRESSION** — The reference-scope controls check predecessor bytes and reject corrupt source. The AST comparison retains the named-selector and anonymous-regex checks.
  - [x] **LOCKSTEP** — The self-hosted grammar fact card records the live expectation and preserved historical fixture.

- ID: `SUPPORTING-SOURCE-READING.2.20`
  Status: `done`
  Activation commit: `c860c82528293989a1bfc4387a76b31a0083b9e5`.
  Goal: Initialize the historical-image reader before the first gap-directive fixture stage.
  Issue: A fresh isolated recovery run reaches `owned_perl_gap_directive_fixture_stage` with `_IMAGE_MODULE` unset. The focused reference-scope test had already initialized it earlier in the same process.
  Acceptance: Exercise the composed reader before any other stage in the focused test and run the complete isolated recovery with its existing integrity controls.
  Verification tier: `focused`
  Focused checks: `bash tools/run_python_project_data.sh tools/test_reference_scope.py` and `bash tools/run_python_project_data.sh docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.2.1-proof.py`.
  Canonical trigger: Next clean push under HOSTED-CI.2.2.4.
  Claim verification: none: Exact cold initialization, predecessor bytes and existing recovery controls.
  Commit: `SUPPORTING-SOURCE-READING.2.20: initialize cold historical fixture replay`.

  Acceptance Checklist (.2.20):

  - [x] **REPRODUCE / ISSUE** — The canonical isolated recovery and direct replay raise `AttributeError` on the gap directive stage's first use of `_IMAGE_MODULE`.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The new outer stage accessed the lazy module before calling `current_image_admissions`. Earlier stages masked the omission in the focused test.
  - [x] **FIX** — Initialize the stage through the existing image admission entry point. Run the composed reader first in the reference-scope test.
  - [x] **ADDRESSED (verified)** — The cold reference-scope test and full isolated historical recovery pass.
  - [x] **NO REGRESSION** — Exact predecessor reads, corrupt-current-source denials, deterministic capture and denied I/O controls pass.
  - [x] **LOCKSTEP** — The self-hosted grammar fact card records the initialization and the cold test route.

- ID: `SUPPORTING-SOURCE-READING.2.21`
  Status: `done`
  Activation commit: `c882b8cac3cae1d258c683641ce85af77bde10ae`.
  Goal: Decode the three documented quoted-string escape pairs in Rust action expressions.
  Issue: On `8c40557`, Dot's audit and the local Rust CLI showed retained backslashes for all three documented pairs under either DSL delimiter. The Perl CLI decoded the six values. Both CLIs preserved the earlier unknown-escape regression. The compact Rust fluent-call test also expected a retained backslash.
  Dependencies: `.2.4` owns the Perl string-literal parity repair. The DSL value chapter defines the exact three recognized escape pairs. The Rust action expression parser and runtime are the affected surface.
  Acceptance: Preserve the six defined values, unknown escapes, literal `$` and `@`, mixed sequences and Unicode in normal action bodies and compact fluent calls. Check native execution, reconstructed compiled state, generated-plan execution, a freshly emitted Rust consumer and the primary Rust CLI. Preserve the S-expression document's original byte and raw lexeme contract.
  Verification tier: `focused`
  Focused checks: `bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline -j 1 -p linkedspec-runtime --test fluent_argument_literals --test sexpr_document_v1`; `bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline -j 1 -p linkedspec-core --lib expr::tests::parse_string`; `bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline -j 1 -p linkedspec-runtime --test source_emitter emitted_quoted_action_strings_apply_dsl_escapes -- --exact`; direct Rust CLI replay of the minimized and compound fixtures and book example; `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. This repairs Rust action-expression values carried by existing parser routes and generated source.
  Claim verification: none: Exact expected decoded and preserved values from authored assertions and the recorded audit fixtures.
  Verification: The parent sources fail the new native action and primary CLI assertions for both quote styles. The repaired Rust CLI passes Dot's minimized fixture, both compound quote suites, and the original unknown-escape fixture. Focused native, reconstructed, generated-plan, freshly emitted Rust, strict S-expression, and book execution checks pass.
  Commit: `SUPPORTING-SOURCE-READING.2.21: decode documented Rust action string escapes`.

  Acceptance Checklist (.2.21):

  - [x] **REPRODUCE / ISSUE** — The local Rust CLI and matching tests retain backslashes for all three defined pairs, including the compact fluent escaped-quote case.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `rust/linkedspec-core/src/expr.rs` locates the closing delimiter but stores the interior verbatim. `Expr::StringLiteral` passes that string to execution.
  - [x] **FIX** — Decode only the three documented pairs at the Rust expression value boundary.
  - [x] **ADDRESSED (verified)** — Dot's minimized and compound cases return the expected values through the normal Rust CLI. Braced and fluent actions, reconstructed state, generated plans and an independently compiled emitted module agree.
  - [x] **NO REGRESSION** — Unknown pairs, Unicode, literal sigils, regex arguments, the original BUG-001 control and strict raw S-expression document replay pass.
  - [x] **LOCKSTEP** — Update the mdBook examples, quote contract, historical compact-parser qualification, roadmap and resume pointer.

- ID: `SUPPORTING-SOURCE-READING.2.22`
  Status: `done`
  Activation commit: `23b8e1b7853c05a6e388a3555b32fecc25c07325`.
  Goal: Recognize pinned Unicode rule headers while extracting staged user functions.
  Issue: Dot's BUG-003 audit at `5c9dc0f0a` separates direct parser acceptance from staged Julia file-load rejection. Local Julia 1.12.7 reproduces the minimal `9`, `Δelta`, `a·b`, and combining-first failures and the two healthy controls. The `rule_paragraph` source uses an ASCII-first label both for paragraph entry and for the next-header boundary.
  Dependencies: ADR0051 defines the pinned rule-label class. `specs/spec.spec` already consumes its portable representation. The supporting grammar is used by staged function consumers across backends.
  Acceptance: Preserve exact positive rule names and return values through the Julia file loader, including a real function after a rule named `fn` or `fn·Rule`. Retain structured failures for invalid rule names and malformed functions. Verify function shell extraction in the other native consumers and retain the established function-name grammar.
  Verification tier: `focused`
  Focused checks: Julia `spec_loader_test.jl`, `user_function_parser_context_boundary_test.jl`, and `user_function_parser_state_boundary_test.jl`; Dart file-loader, function parser and shell tests; `t/user_function_parser_context_boundary.t`, `t/user_function_parser_state_boundary.t`, and `t/native_spec_resolution.t`; Rust `spec_loader`, `user_function_parser_context_boundary`, and `user_function_parser_state_boundary`; both Lua hosts' parser context and state boundary suites; `bash tools/run_python_project_data.sh tools/check_unicode_rule_label_contract.py`; normal Julia CLI and audit fixture replay; `bash tools/run_mdbook_local.sh`.
  Canonical trigger: Next clean publication boundary. Align the existing rule-label contract in the shared supporting grammar.
  Claim verification: none: Exact label, result, cursor and error assertions in authored fixtures and narrowly scoped audit replays.
  Verification: The baseline Julia loader reproduces Dot's admissions and the new loader tests fail for the positive names. The shared shell uses the pinned class at both paragraph boundaries, a portable end assertion, and rule-header precedence over the malformed-function fallback. Native Julia loader, audit and CLI cases pass, including the supplementary label and function extraction after `fn` forms. Both header-position mutations fail the class gate. The direct Perl, Rust, Dart, Julia and both Lua shell suites pass.
  Commit: `SUPPORTING-SOURCE-READING.2.22: preserve rule labels in the staged function shell`.

  Acceptance Checklist (.2.22):

  - [x] **REPRODUCE / ISSUE** — The normal Julia loader refuses the pinned labels even though direct parsing admits them.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The generated function-shell parser's `rule_paragraph` uses an ASCII-first expression at both header positions. Malformed-function precedence also consumes valid `fn` headers.
  - [x] **FIX** — Use the pinned class, retain a portable end assertion, and select valid rule headers ahead of the malformed-function fallback.
  - [x] **ADDRESSED (verified)** — The Julia file loader and CLI retain the written rule names and return their expected payloads.
  - [x] **NO REGRESSION** — Native parser and shared shell contracts pass across the existing consumers. Malformed functions and invalid labels still reject.
  - [x] **LOCKSTEP** — The Julia integration example, Knowledge Map fact and roadmap describe the staged file-loader behavior.

- ID: `SUPPORTING-SOURCE-READING.3`
  Status: `done`
  Activation commit: `51fa104fe3b8cff023bb9272e17e4f2a222f9ecf`.
  Verification tier: `focused`
  Focused checks: Independent original/required/historical coverage and reading-commit/source/repair reconciliation; exact current capacity and checker proposal controls; preservation, Knowledge, memory, histories, book and normal doctrines.
  Canonical trigger: Ordinary read-only audit/proposal leaf; no reading parent closes. Parent closeout and checker implementation remain pending their existing verification/prerequisite requirements. No production source, registry or gate changes.
  Goal: Reconcile required and historical reading, exact omissions, commits and repair owners. Full acceptance and dependencies are in `741eb7240:docs/tasks/SUPPORTING-SOURCE-READING.md`.
  Verification: Original 158-file/174-range audit and 37 self-tests/50 registry controls pass. Four old registry checks fail as intended. Exact results, publication custody and source preservation remain in `5878c09c8:docs/tasks/SUPPORTING-SOURCE-READING.md` and the supporting-reading-closeout-audit card.
  Commit: `SUPPORTING-SOURCE-READING.3 - independently audit reading and prepare bounded unblock proposal`

- ID: `SUPPORTING-SOURCE-READING.4`
  Status: `done`
  Activation commit: `5faaf61b9a5c56f18a01dde2c655f176b2828d19`.
  Goal: Limit remaining supporting-source reading to current LinkedSpec language/runtime dependencies, following the director’s clarified historical application boundary.
  Scope: Canonical current grammar/annotation/frontend owners, source/tool dependency references to shipped specs and EBNF, quarantine/retirement status of noncore, exact original-range preservation and current reading disposition.
  Dependencies: .0 committed with all doctrines, empty brief and clean handoff; no further historical application reading before this audit.
  Director clarification: Historical application bundles consisted of a spec, optional Lispish configuration and a separate Perl driver/AST consumer. Those old work activities are not the current project path; focus on today’s backend-neutral language and runtime implementations. Retain useful regression fixtures and tests without treating old applications as maintenance targets.
  Acceptance: Identify current compiler/runtime grammar inputs with exact canonical/code evidence; distinguish retained example/corpus coverage from production dependencies; retire irrelevant manual reading without deleting files, weakening tests or granting reading credit. Keep original inventory, prior completed evidence and all defect owners; define exact remaining current-source ranges and synchronize book/Knowledge/continuity before resuming.
  Verification tier: `focused`
  Focused checks: Canonical role/dependency reconciliation and exact reference/range/source audits; prior evidence/task/history preservation; relevant existing probes when needed; memory, Knowledge, histories, book and normal doctrines.
  Canonical trigger: Read-only director-scoped reading relevance audit; no source/test/dependency/gate change or repair closeout.
  Verification: Three current grammar groups and 629 fragments remain in scope. Exact descriptor, quarantine and preservation evidence is in `7f526d66:docs/tasks/SUPPORTING-SOURCE-READING.md`.
  Candidate proof: The three-descriptor probe passes without adapter load. The complete preservation results remain in `5878c09c8:docs/tasks/SUPPORTING-SOURCE-READING.md`.
  Commit: `SUPPORTING-SOURCE-READING.4 - focus supporting reading on current grammar dependencies`

## Current Frontier

| Order | Leaf | Status | Why next |
| --- | --- | --- | --- |
| 1 | `SUPPORTING-SOURCE-READING.2.16.3` | `done` | Result sent. Dart .2.21.1 is the next product repair. |
| 2 | `SUPPORTING-SOURCE-READING.2.4` | `done` | Perl escape parity verified. |
| 3 | `SUPPORTING-SOURCE-READING.2.19` | `done` | Gap directive expectation corrected. |
| 4 | `SUPPORTING-SOURCE-READING.2.20` | `done` | Cold historical fixture replay verified. HOSTED-CI.2.2.4 owns the next publication check. |
| 5 | `SUPPORTING-SOURCE-READING.2.21` | `done` | Rust action string escapes verified through native and generated routes. |
| 6 | `SUPPORTING-SOURCE-READING.2.22` | `done` | The staged user-function shell and normal Julia file loader preserve pinned labels. |

## Decisions

- ADR0012 preserves comparison self-description. ADR0120 records .2.6 and reading closeout exceptions.
- September scope and provenance: `78b3ec030:docs/tasks/SUPPORTING-SOURCE-READING.md` and the reading nodes.

## Blockers

- None for RGX. The report retains the proof and private receipt.

## Verification Log

- Current checks on leaves, earlier probes in the September snapshot.

## Commit Log

- Subjects and activations on leaves, earlier entries in the September snapshot.

## Changelog

- September reading and checker chronology in the snapshot above.
