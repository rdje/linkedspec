# JULIA-STARTUP-READING: Bounded Julia reading and repair ownership

## Metadata

- Tree ID: `JULIA-STARTUP-READING`
- Status: `active` / reading complete; repairs open; selector, switch, recognition, pattern, observer, token, callback, numeric, bounds, arity, matching, staged, diagnostic, static, entry and selector-projection and member-suffix and literal-boundary and projection-metadata and selector/identifier repairs and diagnostic/isolation fixture corrections pending
- Roadmap lane: `Session required reading / SESSION-STARTUP-READING.3.5`
- Created: `2026-09-11`
- Last updated: `2026-11-25`
- Owner: repo-local workflow
- Decomposition owner: `SESSION-STARTUP-READING.3.5.0`

## Goal

Read every Julia baseline byte and current delta through bounded committed slices.
Preserve comprehension, exact coverage, confirmed defect ownership and the separate
startup reading prerequisites. Startup .3.5 remains the reading-closeout owner.

## Non-Goals

- Enumeration, packing and running a whole consumer grant no unread-source credit.
- Source repairs remain behind startup .3/.4/.5; previously owned findings retain their IDs.
- No capacity increase, archive rewrite, source change or parked-feature activation.
- ADR0114 closes only Dart reading and grants no Julia milestone verification exception.

## Acceptance Criteria

- Account for every baseline/current entry, mode/blob and byte exactly once.
- Each source-reading child is at most1,500 fragments /65,536 bytes and commits independently.
- Read physically in smaller untruncated windows before marking a child complete.
- Reconcile Knowledge before re-deriving facts; own confirmed repairs before implementation.
- Keep book, roadmap and current pointers accurate; run focused proof appropriate to each slice.
- Check resulting evidence/history pressure before each leaf; use .4 before a required rollover exceeds capacity.
- Close .1 and startup .3.5 only after .3 independently verifies coverage and child commits.
- Pending repairs keep this tree open; source comprehension is not runtime signoff.

## Exact Baseline And Range Plan

- Source baseline: `baeb984e36a94a15951cd23d4c52def5064cdaca`.
- Planning activation: `a2788b95369964880534d4d7b1d0e31b106bc023`.
- All 95 paths /75,984 physical lines /2,693,170 bytes remain baseline-identical.
- The 52 groups contain146 exact source ranges; no empty entry or oversized-line byte split is needed.
- Inventory SHA-256: `ca3cff4fe4c0e162448d6dbac82d89898673023951afaeced17d5b9a838ccd10`.
- Ordered range SHA-256: `fde325f80ae7b56c5890d149fbc965c09890890e963a1fa9aab08e8c9d962337`.
- Line coordinates are one-based, inclusive LF physical lines. Every child pins its range digest.
- Current physical reading: 52/52 children, 75,984/75,984 lines and 2,693,170/2,693,170 bytes; all95 complete files.
- Exact replay and capacity assessment: `docs/knowledge/julia-startup-reading-coverage.md`.

## Task Tree

- ID: `JULIA-STARTUP-READING`
  Status: `active`
  Goal: Complete bounded Julia reading and maintain precise ownership of all findings.
  Children: `.1`, `.2`, `.3`, `.4`, `.5`

- ID: `JULIA-STARTUP-READING.1`
  Status: `done`
  Goal: Read and understand all 52 exact Julia groups in numeric order.
  Dependencies: Startup .3.5.0 decomposition committed; each child starts from a clean prior handoff.
  Children: `.1.1-.1.52`, with exact scopes below.
  Acceptance: Every child records physical coverage, comprehension, Knowledge reconciliation, findings and focused proof before its commit. Retain all current-delta and interrupted-range evidence.
  Commit: `JULIA-STARTUP-READING.3.2 - close verified Julia reading under approved exception` (reading-closeout container)

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1`.

- ID: `JULIA-STARTUP-READING.1.1`
  Status: `done`
  Goal: Read bounded Julia group 1 and reconcile its source evidence.
  Dependencies: `SESSION-STARTUP-READING.3.5.0` committed; empty brief and clean repository.
  Scope: `julia/Manifest.toml` lines 1-88; `julia/Project.toml` lines 1-20; `julia/README.md` lines 1-963
  Baseline evidence: 1071 fragments / 65410 bytes; ordered range SHA-256 `725354d673b21f42b20d33a74b82bd9535d39a13c9eb1b6d8cead4ae3c998e2c`.
  Activation commit: `f0f11f45986ee231b0b02a43d88cfac2137caf22`.
  Verification tier: `focused`
  Focused checks: Exact bounded source reading and baseline identity; manifest/package loading and documented native entry smoke through the managed Julia wrapper; Knowledge reconciliation, memory, both histories, rendered book, scope/whitespace and normal doctrines.
  Canonical trigger: `none` — ordinary source-reading evidence; no source, public contract, gate, dependency or infrastructure change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Findings: Startup .41 owns teaching.
  Commit: `JULIA-STARTUP-READING.1.1 - read package manifests and README examples`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.1`.

- ID: `JULIA-STARTUP-READING.1.2`
  Status: `done`
  Goal: Read bounded Julia group 2 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.1` committed; empty brief and clean repository.
  Scope: `julia/README.md` lines 964-969; `julia/bin/corpus_runner.jl` lines 1-5; `julia/bin/linkedspec_julia.jl` lines 1-5; `julia/src/LinkedSpecJulia.jl` lines 1-520; `julia/src/action/ActionAst.jl` lines 1-964
  Baseline evidence: 1500 fragments / 38998 bytes; ordered range SHA-256 `102f0726d6ff496e806c63dcd6656b52fdcb4b7e2db3fcd7507a9da2adf33ff7`.
  Activation commit: `2f3129f880f6a1481daf23eeec982a57c631bb81`.
  Verification tier: `focused`
  Focused checks: Exact bounded reading and baseline identity; focused native ActionIR/parser tests and entrypoint smoke through managed Julia; Knowledge, memory, histories, rendered book, scope/whitespace and normal doctrines.
  Canonical trigger: `none` — ordinary reading evidence with no source, contract, dependency, gate or infrastructure change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Findings: Archived facade evidence supports backlog .5 and startup .41.7.
  Commit: `JULIA-STARTUP-READING.1.2 - read facade and typed action model`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.2`.

- ID: `JULIA-STARTUP-READING.1.3`
  Status: `done`
  Goal: Read bounded Julia group 3 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.2` committed; empty brief and clean repository.
  Scope: `julia/src/action/ActionAst.jl` lines 965-1698; `julia/src/action/ActionContracts.jl` lines 1-766
  Baseline evidence: 1500 fragments / 41401 bytes; ordered range SHA-256 `baad93ccbbfbb2c116e6adb15afd3ecf2b8d95e7e11565e4f0a529aec454b900`.
  Activation commit: `3fe9346d3dd62f59b32ab1aa4a49d7044e4a5370`.
  Verification tier: `focused`
  Focused checks: Exact bounded reading/baseline identity; native AST JSON and contract-resolution controls through managed Julia; Knowledge, memory, histories, rendered book, scope/whitespace and normal doctrines.
  Canonical trigger: `none` — ordinary reading evidence; no source, public contract, dependency, gate or infrastructure change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Findings: .2.1 owns callable-body selector validation.
  Commit: `JULIA-STARTUP-READING.1.3 - read action projection and own callable selector gap`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.3`.

- ID: `JULIA-STARTUP-READING.1.4`
  Status: `done`
  Goal: Read bounded Julia group 4 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.3` committed; empty brief and clean repository.
  Scope: `julia/src/action/ActionContracts.jl` lines 767-1128; `julia/src/action/ActionParser.jl` lines 1-1138
  Baseline evidence: 1500 fragments / 51329 bytes; ordered range SHA-256 `f843c537312ac86af4aa48af1c6b5a1019a10e24c11db64c325fcf6afea3a0e7`.
  Activation commit: `4ad1e3cd2eab98aa324e0e90568952a477e62eba`.
  Verification tier: `focused`
  Focused checks: Exact owned reading and baseline identity; native contract/parser direct-dependent controls through managed Julia; Knowledge, memory, histories, rendered book, source/evidence preservation and normal doctrines.
  Canonical trigger: `none` — ordinary reading evidence; no source, contract, dependency, gate or infrastructure change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Findings: .2.2 owns attached-switch omission.
  Commit: `JULIA-STARTUP-READING.1.4 - read contracts and own attached switch omission`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.4`.

- ID: `JULIA-STARTUP-READING.1.5`
  Status: `done`
  Goal: Read bounded Julia group 5 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.4` committed; empty brief and clean repository.
  Scope: `julia/src/action/ActionParser.jl` lines 1139-2276; `julia/src/action/CallableContract.jl` lines 1-268; `julia/src/action/FunctionRegistry.jl` lines 1-94
  Baseline evidence: 1500 fragments / 51510 bytes; ordered range SHA-256 `f2c058898ca5dacca8b16509e0c906c61ed94924ae42a18ada83cfe5b57b6d63`.
  Activation commit: `21b3855ad02df0440a74fedc7292ba934acac058`.
  Verification tier: `focused`
  Focused checks: Exact owned reading and baseline identity; managed callable-normalization/function-registry direct-dependent tests; Knowledge, memory, histories, rendered book, evidence preservation and normal doctrines.
  Canonical trigger: `none` — ordinary source reading and diagnostic intake; no source, contract, dependency or infrastructure change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.5 - read parser and callable normalization`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.5`.

- ID: `JULIA-STARTUP-READING.1.6`
  Status: `done`
  Goal: Read bounded Julia group 6 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.5` committed; empty brief and clean repository.
  Scope: `julia/src/action/FunctionRegistry.jl` lines 95-235; `julia/src/cli/LinkedSpecJuliaCli.jl` lines 1-838; `julia/src/compiler/CompiledSpec.jl` lines 1-521
  Baseline evidence: 1500 fragments / 47482 bytes; ordered range SHA-256 `28d2afda026ea2191355ea3ed8b2370f8e836bdb953834a27427696514ebbdda`.
  Activation commit: `a858b781d8befc5cf5ba3af2932e4e9877d6fcf3`.
  Verification tier: `focused`
  Focused checks: Exact bounded reading/baseline reconstruction; managed registry/compiled-state/root/variadic tests and ten-family primary CLI process conformance; Knowledge, memory, histories, rendered book, source/evidence preservation and normal doctrines.
  Canonical trigger: `none` — ordinary source-reading evidence; no runtime, public contract, dependency, gate or infrastructure change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Findings: Registry, CLI and compiled evidence is in the archived narrative and docs/knowledge/julia-compiled-spec-state.md. Policy review remains .5-owned.
  Commit: `JULIA-STARTUP-READING.1.6 - read function registry CLI and compiled state`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.6`.

- ID: `JULIA-STARTUP-READING.1.7`
  Status: `done`
  Goal: Read bounded Julia group 7 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.6` committed; empty brief and clean repository.
  Scope: `julia/src/compiler/CompiledSpec.jl` lines 522-1860; `julia/src/corpus/CorpusManifest.jl` lines 1-161
  Baseline evidence: 1500 fragments / 57108 bytes; ordered range SHA-256 `5699c12ffd786ae5a813d86ae2696b2f6d5114967e496777f49b02c002aaa89e`.
  Activation commit: `e2f8edeceeaf5b59d5efa2ccc2ebe93dcb2fcc70`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; existing recognition/observation/mutation/write/manifest suites; native causal and reference diagnostic controls; neutral recognition checker; Knowledge, memory, histories, rendered book and normal doctrines.
  Canonical trigger: `none` — ordinary reading and repair intake; no executable contract, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Findings: .2.3 owns recognition effects and startup .27 owns Perl E. Exact evidence is in the archived narrative.
  Commit: `JULIA-STARTUP-READING.1.7 - read compiler and own recognition effect repair`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.7`.

- ID: `JULIA-STARTUP-READING.1.8`
  Status: `done`
  Goal: Read bounded Julia group 8 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.7` committed; empty brief and clean repository.
  Scope: `julia/src/corpus/CorpusManifest.jl` lines 162-626; `julia/src/io/SpecLoader.jl` lines 1-387; `julia/src/mcp/McpContract.jl` lines 1-372
  Baseline evidence: 1224 fragments / 65496 bytes; ordered range SHA-256 `80857a09d16e202d83c90ff1a21e51c5bdf6b61782a137ad946c3cdcad39c136`.
  Activation commit: `3a4073ab3d458e51ce3596daf8198441e765abdd`.
  Verification tier: `focused`
  Focused checks: Exact physical source/range replay; existing controlled-corpus, loader, MCP binding and removed-option suites; check-only MCP generator and neutral resolution; Knowledge, memory, histories, rendered book, preservation and normal doctrines.
  Canonical trigger: `none` — ordinary source-reading and factual reconciliation; no executable, contract, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.8 - read corpus loader and MCP binding prefix`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.8`.

- ID: `JULIA-STARTUP-READING.1.9`
  Status: `done`
  Goal: Read bounded Julia group 9 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.8` committed; empty brief and clean repository.
  Scope: `julia/src/mcp/McpContract.jl` lines 373-1002
  Baseline evidence: 630 fragments / 65520 bytes; ordered range SHA-256 `3f731f7393feeb143ccc65d4a2407e10e0d5cb9cb8f102834a0761b27479ec84`.
  Activation commit: `1fa6cab75558de3339e17ecd799b51f0ced5b468`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; check-only generator and independent bundle digest decoding; existing Julia MCP binding suite and neutral transport checker; Knowledge, memory, histories, rendered book, preservation and normal doctrines.
  Canonical trigger: `none` — ordinary generated-data reading; no contract, runtime, generator, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Findings: Exact generated binding and neutral transport evidence is in the archived narrative and docs/knowledge/julia-mcp-decoded-server.md.
  Commit: `JULIA-STARTUP-READING.1.9 - read generated MCP contract data`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.9`.

- ID: `JULIA-STARTUP-READING.1.10`
  Status: `done`
  Goal: Read bounded Julia group 10 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.9` committed; empty brief and clean repository.
  Scope: `julia/src/mcp/McpContract.jl` lines 1003-1159; `julia/src/mcp/McpContractRuntime.jl` lines 1-462; `julia/src/mcp/McpServer.jl` lines 1-826; `julia/src/mcp/McpWire.jl` lines 1-55
  Baseline evidence: 1500 fragments / 65039 bytes; ordered range SHA-256 `7d5bde5484ffd4f8d8785281363543a87af6ec9580aa0797c2f429dbe69edd48`.
  Activation commit: `9431f6c8aeac4b95933c3683b5fa77bf5054acb0`.
  Verification tier: `focused`
  Focused checks: Exact bounded reading and baseline reconstruction; existing MCP binding/dispatch/stdio suites, native/neutral pattern and decoded/wire precedence probes, check-only generator and neutral transport; Knowledge, memory, histories, rendered book, evidence preservation and normal doctrines.
  Canonical trigger: `none` — ordinary source reading and repair intake; no executable, frozen contract, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Findings: .2.4 owns the pattern gap and startup .36 owns precedence. Exact evidence is in the archived narrative.
  Commit: `JULIA-STARTUP-READING.1.10 - read MCP runtime and own pattern validation repair`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.10`.

- ID: `JULIA-STARTUP-READING.1.11`
  Status: `done`
  Goal: Read bounded Julia group 11 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.10` committed; empty brief and clean repository.
  Scope: `julia/src/mcp/McpWire.jl` lines 56-672; `julia/src/parser/StagedParserRegistry.jl` lines 1-652; `julia/src/parser/UserFunctionDefinitionParser.jl` lines 1-231
  Baseline evidence: 1500 fragments / 52503 bytes; ordered range SHA-256 `9b0a9a06f22ffcbadc1d8f64cae7112375a32605cf4b9df3c38c6b9a1add0ed5`.
  Activation commit: `88fce698f07b6a77955c22f33e8cc38677f5c341`.
  Verification tier: `focused`
  Focused checks: Exact owned physical reading and baseline reconstruction; existing staged registry/descriptor/trace/function-shell, MCP stdio and variadic suites; neutral staged/public and MCP governance; Knowledge, memory, histories, rendered book, preservation and normal doctrines.
  Canonical trigger: `none` — ordinary reading and factual reconciliation; no executable, contract, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.11 - read wire and staged function parser paths`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.11`.

- ID: `JULIA-STARTUP-READING.1.12`
  Status: `done`
  Goal: Read bounded Julia group 12 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.11` committed; empty brief and clean repository.
  Scope: `julia/src/parser/UserFunctionDefinitionParser.jl` lines 232-249; `julia/src/runtime/BoundedChildParseAuthority.jl` lines 1-1367; `julia/src/runtime/Interpreter.jl` lines 1-115
  Baseline evidence: 1500 fragments / 45686 bytes; ordered range SHA-256 `36214acfe302f4b357bf9eb244fdbd0c49c1fa3cb930def44c6d7386505c5d43`.
  Activation commit: `f9d5b78553cb3e9b5441ede8e0cf2bdec89fc033`.
  Verification tier: `focused`
  Focused checks: Exact bounded source/range reconstruction; existing progressive authority and admitted carrier suites, native nested/direct/pattern probes and independent neutral pattern comparison; progressive/public governance; Knowledge, memory, histories, rendered book, preservation and normal doctrines.
  Canonical trigger: `none` — ordinary reading and repair intake; no executable, contract, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Findings: Startup .37 and Julia .2.5 own demonstrated boundaries. Exact evidence remains in the archived narrative.
  Commit: `JULIA-STARTUP-READING.1.12 - read child authority and own boundary repairs`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.12`.

- ID: `JULIA-STARTUP-READING.1.13`
  Status: `done`
  Goal: Read bounded Julia group 13 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.12` committed; empty brief and clean repository.
  Scope: `julia/src/runtime/Interpreter.jl` lines 116-1615
  Baseline evidence: 1500 fragments / 46530 bytes; ordered range SHA-256 `16a40fcfac63e5a0917aeb1e75e49a62f54cb5b4fcfa2c89d9081c297b0eb344`.
  Activation commit: `ba485700ca257c8d0480eac47c602e39a36bc25b`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; existing diagnostics, typed source, recognition, observation, gap and removed-option suites; neutral typed/recognition checks; governed rollover source/blob/hash/full-query preservation; Knowledge, memory, histories, rendered book and normal doctrines.
  Canonical trigger: `none` — ordinary reading and existing governed history rollover; no source, contract, registry limit, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.13 - read runtime state and source projections`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.13`.

- ID: `JULIA-STARTUP-READING.1.14`
  Status: `done`
  Goal: Read bounded Julia group 14 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.13` committed; empty brief and clean repository.
  Scope: `julia/src/runtime/Interpreter.jl` lines 1616-3115
  Baseline evidence: 1500 fragments / 49525 bytes; ordered range SHA-256 `0914279799290aee44fe36a02242403bdd98e702c3a897550583ad732459d8bf`.
  Activation commit: `ef676281fa8841dedcfaf5f3951d009d4088a95a`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; existing rule/control/source-emitter/semantic-capture suites; public native/generated-plan callback diagnostic; neutral semantic checker; source/prior-task/history preservation, Knowledge, memory, rendered book and normal doctrines.
  Canonical trigger: `none` — ordinary reading and confirmed-defect intake; no source, contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Findings: .2.6 owns observer error propagation. Exact authority and controls remain in the archived narrative.
  Commit: `JULIA-STARTUP-READING.1.14 - read rule execution and own observer passthrough repair`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.14`.

- ID: `JULIA-STARTUP-READING.1.15`
  Status: `done`
  Goal: Read bounded Julia group 15 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.14` committed; empty brief and clean repository.
  Scope: `julia/src/runtime/Interpreter.jl` lines 3116-4615
  Baseline evidence: 1500 fragments / 50914 bytes; ordered range SHA-256 `a5b0d3b0bdd6afbedc84dd3d6fea762fe6f1c49d572a1a10cc1ed412ef37584c`.
  Activation commit: `867f5cc8be3699fbd0cab40fd3c02988d97a6258`.
  Verification tier: `focused`
  Focused checks: Exact bounded source/range reconstruction; existing marker/control/function/cursor/progressive/staged/recognition suites; four-route token preflight diagnostic; neutral progressive/staged/recognition checks; source/prior-task/history preservation, Knowledge, memory, rendered book and normal doctrines.
  Canonical trigger: `none` — ordinary reading and defect intake; no source, contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Exact reading and findings: docs/knowledge/julia-runtime-value-control-tree-helpers.md and the narrative epoch below.
  Commit: `JULIA-STARTUP-READING.1.15 - read control dispatch and own token preflight repair`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.15`.

- ID: `JULIA-STARTUP-READING.1.16`
  Status: `done`
  Goal: Read bounded Julia group 16 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.15` committed; empty brief and clean repository.
  Scope: `julia/src/runtime/Interpreter.jl` lines 4616-6115
  Baseline evidence: 1500 fragments / 47167 bytes; ordered range SHA-256 `7d4512f98e5f1be18f67db7b2c2c70d445da22d7cc6edafe6d8bcffe2804b463`.
  Activation commit: `bfd68cd6ec4dc3a8801ea51e12f2d666f735b275`.
  Verification tier: `focused`
  Focused checks: Exact bounded source/range reconstruction; existing array/hash/function/tree/callable/contextual/construction/map-mutation suites; native/reconstructed callback identity diagnostic; neutral callable/mutation/write checks; exact probe preservation/cleanup, source/prior-task/history, Knowledge, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary reading and defect intake; no source, contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Finds helper-mediated callback identity failures under .2.8. See docs/knowledge/julia-callback-helper-recursion-identity-gap.md.
  Commit: `JULIA-STARTUP-READING.1.16 - read callable execution and own callback identity repair`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.16`.

- ID: `JULIA-STARTUP-READING.1.17`
  Status: `done`
  Goal: Read bounded Julia group 17 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.16` committed; empty brief and clean repository.
  Scope: `julia/src/runtime/Interpreter.jl` lines 6116-7615
  Baseline evidence: 1500 fragments / 47705 bytes; ordered range SHA-256 `39ff025eeb973cba92aae38f19201eb5256ab85bfc4f047d247f80cd7225d145`.
  Activation commit: `975c78a30550f875a24ef17f29ad4e9bd77ff61d`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; existing scalar-text/numeric/string/array/hash/tree/uniform/mutation suites; native/reconstructed numeric/range diagnostics and Perl Get reference; neutral numeric/uniform checks; source/prior-task/history preservation, Knowledge, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary reading and defect intake; no source, contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Finds numeric/range defects. Exact paired replay: docs/knowledge/julia-large-number-and-slice-boundaries.md.
  Commit: `JULIA-STARTUP-READING.1.17 - read helper boundaries and own numeric and range repairs`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.17`.

- ID: `JULIA-STARTUP-READING.1.18`
  Status: `done`
  Goal: Read bounded Julia group 18 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.17` committed; empty brief and clean repository.
  Scope: `julia/src/runtime/Interpreter.jl` lines 7616-9115
  Baseline evidence: 1500 fragments / 47712 bytes; ordered range SHA-256 `bf09ad52290a43634f12195618892db9d2b9a9cd5a0abb09909edcabcb52468c`.
  Activation commit: `d1af4b90f1f52b0b821d6078f55b9076840061b9`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; existing core/capture/cursor/mark/diagnostic/logical/typed-source/write suites; native/reconstructed slice and Perl Get/host diagnostics; neutral logical/typed/write checks; prior-task/source/history preservation, Knowledge, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary reading and defect intake; no source, contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Finds slice arity and conversion gaps. Exact controls: docs/knowledge/julia-input-slice-arity-and-count-boundaries.md.
  Commit: `JULIA-STARTUP-READING.1.18 - read capture and storage boundaries and own input slice arity`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.18`.

- ID: `JULIA-STARTUP-READING.1.19`
  Status: `done`
  Goal: Read bounded Julia group 19 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.18` committed; empty brief and clean repository.
  Scope: `julia/src/runtime/Interpreter.jl` lines 9116-9285; `julia/src/runtime/Matching.jl` lines 1-509; `julia/src/runtime/RecognitionTransaction.jl` lines 1-821
  Baseline evidence: 1500 fragments / 46811 bytes; ordered range SHA-256 `197da31645415eaf6d9ea4669e3f53191264bb96a47e0921e29b738e108df89f`.
  Activation commit: `c746951cf298f103e48d1b20c6510c425109ca5c`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; existing matching/diagnostic/duplicate-slot/recognition/gap suites; direct matcher invalid-mode diagnostic; neutral recognition/gap checks; prior-task/source/history preservation, Knowledge, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary reading and defect intake; no source, contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Finds selected-slot mode validation gaps. See docs/knowledge/julia-selected-slot-mode-validation-gap.md.
  Commit: `JULIA-STARTUP-READING.1.19 - complete matching reading and own selected-slot mode validation`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.19`.

- ID: `JULIA-STARTUP-READING.1.20`
  Status: `done`
  Goal: Read bounded Julia group 20 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.19` committed; empty brief and clean repository.
  Scope: `julia/src/runtime/RecognitionTransaction.jl` lines 822-1057; `julia/src/runtime/SemanticObservation.jl` lines 1-130; `julia/src/runtime/SourceLocation.jl` lines 1-646; `julia/src/runtime/StagedAstEnrichment.jl` lines 1-488
  Baseline evidence: 1500 fragments / 47696 bytes; ordered range SHA-256 `9dd223e7e32caf41690ace346aec1fa457dc7c035234cb3706d00c5d705a9cbd`.
  Activation commit: `7c856868b4e36eba189d7f41b37a6da295e98fff`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; existing recognition/typed-source/semantic-observation direct and generated-emitted/staged consumers; neutral typed/semantic/staged checks; corrected focused harness dependency order; prior-task/source/history preservation, Knowledge, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary source-reading evidence; no source, public contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Source and observation reading: docs/knowledge/julia-source-value-authority-reading.md. Existing repairs stay open.
  Commit: `JULIA-STARTUP-READING.1.20 - read source authorities and staged execution seeds`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.20`.

- ID: `JULIA-STARTUP-READING.1.21`
  Status: `done`
  Goal: Read bounded Julia group 21 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.20` committed; empty brief and clean repository.
  Scope: `julia/src/runtime/StagedAstEnrichment.jl` lines 489-1988
  Baseline evidence: 1500 fragments / 56058 bytes; ordered range SHA-256 `38226654b3d608086ed3fc0bf96e8be319b6a987bb00fb43b4ec19cd1953652f`.
  Activation commit: `bd95e0fee7556b5e41d7899b7fcb437a2e3f0028`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; existing staged491 consumer and private registry/cache diagnostics; neutral pattern and staged/public checks; prior-task/source/history preservation, Knowledge, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary source-reading and repair intake; no source, public contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Exact closed detail: docs/knowledge/julia-staged-registry-pattern-boundaries.md.
  Findings: .2.13 owns the archived host gaps.
  Commit: `JULIA-STARTUP-READING.1.21 - read staged resolution and own registry pattern validation`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.21`.

- ID: `JULIA-STARTUP-READING.1.22`
  Status: `done`
  Goal: Read bounded Julia group 22 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.21` committed; empty brief and clean repository.
  Scope: `julia/src/runtime/StagedAstEnrichment.jl` lines 1989-2809; `julia/src/runtime/StagedParseJobDeclaration.jl` lines 1-336; `julia/src/runtime/UnicodeCaseMapping.jl` lines 1-343
  Baseline evidence: 1500 fragments / 49643 bytes; ordered range SHA-256 `6f963767f97a9b4d7cee21a930aec096d59bac417b13233e0408f4a500d30e24`.
  Activation commit: `7b70255e2986ff4e11c4f0c716adc7de84cafdf0`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; existing casing/typed/staged consumers and private diagnostic/call controls; neutral Unicode regeneration, typed and staged/public checks; prior-task/source/history preservation, Knowledge, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary reading and repair intake; no source, contract, data, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Exact closed detail: docs/knowledge/julia-staged-diagnostic-byte-boundaries.md.
  Staged resource controls and limits are in the card above and the exact narrative below.
  Commit: `JULIA-STARTUP-READING.1.22 - complete staged reading and own diagnostic byte retention`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.22`.

- ID: `JULIA-STARTUP-READING.1.23`
  Status: `done`
  Goal: Read bounded Julia group 23 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.22` committed; empty brief and clean repository.
  Scope: `julia/src/runtime/UnicodeCaseMapping.jl` lines 344-1843
  Baseline evidence: 1500 fragments / 41147 bytes; ordered range SHA-256 `55d267826995d7ed9d00f3f55134f736b2dea43728218010b78f1233243efc6c`.
  Activation commit: `194265ff41c743b9dc195301445c7df35f49a7f3`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction and unchanged prior consumer identity; fresh neutral Unicode source-hash/regeneration/fixture proof; prior-task/source/history preservation, Knowledge, memory, book and all normal doctrines.
  Canonical trigger: `none` — ordinary generated-data reading; no source, data, public contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Exact closed detail: docs/knowledge/dart-julia-unicode-17-case-mapping.md.
  Commit: `JULIA-STARTUP-READING.1.23 - read complete Unicode lower mappings and upper prefix`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.23`.

- ID: `JULIA-STARTUP-READING.1.24`
  Status: `done`
  Goal: Read bounded Julia group 24 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.23` committed; empty brief and clean repository.
  Scope: `julia/src/runtime/UnicodeCaseMapping.jl` lines 1844-3343
  Baseline evidence: 1500 fragments / 41154 bytes; ordered range SHA-256 `e6e87e524024ec1138f9106dd805130466492085d4d0e2f60b5648ea3a54b8a9`.
  Activation commit: `c53cab85140692a0a494d7e3c7b99bffa237b882`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction and retained prior consumer identity; fresh neutral Unicode source-hash/regeneration/fixture proof; prior-task/source/history preservation, Knowledge, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary generated-data reading; no source, data, public contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Exact closed detail: docs/knowledge/dart-julia-unicode-17-case-mapping.md.
  Commit: `JULIA-STARTUP-READING.1.24 - complete Unicode upper mappings and read property ranges`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.24`.

- ID: `JULIA-STARTUP-READING.1.25`
  Status: `done`
  Goal: Read bounded Julia group 25 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.24` committed; empty brief and clean repository.
  Scope: `julia/src/runtime/UnicodeCaseMapping.jl` lines 3344-3832; `julia/src/semantic/SemanticCallProjection.jl` lines 1-1011
  Baseline evidence: 1500 fragments / 45333 bytes; ordered range SHA-256 `0d67f1cb35591030060caa6c2045c790da7b5cb4ff4e55c5936109a2dfceb2cb`.
  Activation commit: `f317c6cad543983f137d779e14ee20e88bfee225`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; fresh selected casing and six semantic source/outcome/static/call suites; neutral Unicode and semantic contracts; prior-task/source/history preservation, Knowledge, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary reading evidence; no source, data, public contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Exact closed detail: docs/knowledge/dart-julia-unicode-17-case-mapping.md.
  Commit: `JULIA-STARTUP-READING.1.25 - complete Unicode evaluator and read semantic call projection`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.25`.

- ID: `JULIA-STARTUP-READING.1.26`
  Status: `done`
  Goal: Read bounded Julia group 26 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.25` committed; empty brief and clean repository.
  Scope: `julia/src/semantic/SemanticCallProjection.jl` lines 1012-1526; `julia/src/semantic/SemanticCompilationOutcome.jl` lines 1-472; `julia/src/semantic/SemanticIndex.jl` lines 1-513
  Baseline evidence: 1500 fragments / 51253 bytes; ordered range SHA-256 `f4210c34957b9291c52d017b260b35554056bfa7b40879e45602ce1ac9efe38b`.
  Activation commit: `0a7d2cdf26542c674831b988d1e774ef586bc37b`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; nine existing semantic source/outcome/static/call/query suites and twelve independent public-query/typed-runtime controls; neutral semantic contract; prior-task/source/history preservation, Knowledge, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary source-reading/defect-intake evidence; no source, public contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Exact closed detail: docs/knowledge/julia-semantic-regex-call-source-gap.md.
  Commit: `JULIA-STARTUP-READING.1.26 - read semantic source authority and own regex call correlation`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.26`.

- ID: `JULIA-STARTUP-READING.1.27`
  Status: `done`
  Goal: Read bounded Julia group 27 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.26` committed; empty brief and clean repository.
  Scope: `julia/src/semantic/SemanticIndex.jl` lines 514-643; `julia/src/semantic/SemanticQuery.jl` lines 1-1370
  Baseline evidence: 1500 fragments / 52508 bytes; ordered range SHA-256 `7abb92b1c4c10d789dbe91f5a489f0c54e5d1e8e318a69e19c1ba7ae1fe8de15`.
  Activation commit: `7b43a264f2f71ca14059b134ff631a4e93c8b042`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; nine existing semantic suites; six Julia budget controls and full neutral-response comparison; neutral contract; prior-task/source/history preservation, Knowledge, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary source-reading/defect-intake evidence; no source, normative public contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Findings: Archived query budget evidence supports startup .82.
  Commit: `JULIA-STARTUP-READING.1.27 - read query policy and own shared budget contract gaps`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.27`.

- ID: `JULIA-STARTUP-READING.1.28`
  Status: `done`
  Goal: Read bounded Julia group 28 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.27` committed; empty brief and clean repository.
  Scope: `julia/src/semantic/SemanticQuery.jl` lines 1371-1587; `julia/src/semantic/SemanticRuntimeProjection.jl` lines 1-329; `julia/src/semantic/SemanticStaticProjection.jl` lines 1-954
  Baseline evidence: 1500 fragments / 51153 bytes; ordered range SHA-256 `d7d30edd5c05d59c1a8fe97eea8ec1067d24077c0cbcb85d4af6d19a8eb870c6`.
  Activation commit: `76a5299483e47b6494e8353c9b040b504be03760`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; eleven existing semantic source/outcome/static/call/query/observation suites; seven independent typed/runtime/public controls; neutral contract; prior-task/source/history preservation, Knowledge, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary source-reading/defect-intake evidence; no source, normative public contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Findings: Archived query and graph evidence supports .2.16 (slots), .2.17 (explanations) and startup .23 (failure classes).
  Commit: `JULIA-STARTUP-READING.1.28 - read semantic projections and own mixed slot and entry gaps`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.28`.

- ID: `JULIA-STARTUP-READING.1.29`
  Status: `done`
  Goal: Read bounded Julia group 29 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.28` committed; empty brief and clean repository.
  Scope: `julia/src/semantic/SemanticStaticProjection.jl` lines 955-1505; `julia/src/source/SourceEmitter.jl` lines 1-848; `julia/src/spec/Ast.jl` lines 1-101
  Baseline evidence: 1500 fragments / 50139 bytes; ordered range SHA-256 `4f5a83ded7635541cdcf772c884177b09886590a6743fbd52477d8107384d987`.
  Activation commit: `71328d860453dbeaab5c1cc4f4b02bfd15c741d7`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; existing source emitter and four semantic source/outcome/static suites; seven independent typed/runtime/public selector controls; neutral semantic/generated contracts; prior-task/source/history preservation, Knowledge, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary source-reading evidence; no source, contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Selector findings and controls: docs/knowledge/julia-semantic-authored-selector-gap.md. Reading below.
  Commit: `JULIA-STARTUP-READING.1.29 - complete semantic and emitter reading and own selector projection`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.29`.

- ID: `JULIA-STARTUP-READING.1.30`
  Status: `done`
  Goal: Read bounded Julia group 30 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.29` committed; empty brief and clean repository.
  Scope: `julia/src/spec/Ast.jl` lines 102-909; `julia/src/spec/Parser.jl` lines 1-692
  Baseline evidence: 1500 fragments / 47322 bytes; ordered range SHA-256 `49eee5f7067937c59a9c17fc925dda6def91e39bdf0183c5c0fb7fd00821dfac`.
  Activation commit: `d8956a25e912ca998218a66e4c4567f78493a65f`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; three unchanged frontend testsets with exact helper selection and adjacent standalone-lifecycle suite/neutral contract; eight suffix controls and four return comparisons; prior-task/source/history preservation, Knowledge, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary source-reading evidence; no source, contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Suffix-retention findings and controls: docs/knowledge/julia-parser-member-suffix-loss.md. Reading below.
  Commit: `JULIA-STARTUP-READING.1.30 - read frontend state and own discarded member suffixes`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.30`.

- ID: `JULIA-STARTUP-READING.1.31`
  Status: `done`
  Goal: Read bounded Julia group 31 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.30` committed; empty brief and clean repository.
  Scope: `julia/src/spec/Parser.jl` lines 693-1370; `julia/src/spec/UnicodeRuleLabel.jl` lines 1-822
  Baseline evidence: 1500 fragments / 40694 bytes; ordered range SHA-256 `778dbe14584f490c8ce5a2dc306f0dcafb4390a8d05bd1443280abfc4704cc61`.
  Activation commit: `71f7b176ac7e1b7847688b81b32e11f3adc340db`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; existing Unicode classifier/routes and original frontend testsets with exact helper selection; eighteen lexical controls, neutral Unicode regeneration; prior-task/source/history preservation, Knowledge, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary source-reading evidence; no source, contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Lexical findings and controls: docs/knowledge/julia-spec-lexical-boundary-defects.md. Reading below.
  Commit: `JULIA-STARTUP-READING.1.31 - complete parser reading and own literal boundary repairs`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.31`.

- ID: `JULIA-STARTUP-READING.1.32`
  Status: `done`
  Goal: Read bounded Julia group 32 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.31` committed; empty brief and clean repository.
  Scope: `julia/src/spec/UnicodeRuleLabel.jl` lines 823-872; `julia/src/spec/UserFunctionDefinitionShell.jl` lines 1-810; `julia/src/spec/Validator.jl` lines 1-640
  Baseline evidence: 1500 fragments / 54143 bytes; ordered range SHA-256 `8141dca93ba8508087a5aeb72fa2fca3bafbc3147f5fe7448cc7be322259e3b1`.
  Activation commit: `2ec9a1b17c2d3d8adde6c412ea9beabc3e78ecf7`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; native function-shell projection, original frontend validation and direct-dependent callable/staged controls; Knowledge reconciliation, prior-source/task/history preservation, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary source-reading evidence; no source, contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Metadata findings and controls: docs/knowledge/julia-function-projection-metadata-gaps.md. Reading below.
  Commit: `JULIA-STARTUP-READING.1.32 - complete function projection reading and own metadata validation gaps`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.32`.

- ID: `JULIA-STARTUP-READING.1.33`
  Status: `done`
  Goal: Read bounded Julia group 33 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.32` committed; empty brief and clean repository.
  Scope: `julia/src/spec/Validator.jl` lines 641-1047; `julia/src/trace/Trace.jl` lines 1-424; `julia/test/callable_codeblock_literal_contract_test.jl` lines 1-669
  Baseline evidence: 1500 fragments / 53501 bytes; ordered range SHA-256 `19f76b05c49c993c31531d46010cf38756152123d3bd01e06b93bde50471b8af`.
  Activation commit: `a08a3db7ed891e0075feab3132ff86862372e662`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; native validator/trace and callable-codeblock consumers, direct-dependent neutral proof and targeted controls as warranted; Knowledge, prior-source/task/history preservation, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary source-reading evidence; no source, contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Selector and identifier findings: docs/knowledge/julia-null-selector-and-identifier-validation-gaps.md. Reading below.
  Commit: `JULIA-STARTUP-READING.1.33 - complete validator and trace reading and own identity validation gaps`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.33`.

- ID: `JULIA-STARTUP-READING.1.34`
  Status: `done`
  Goal: Read bounded Julia group 34 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.33` committed; empty brief and clean repository.
  Scope: `julia/test/callable_codeblock_literal_contract_test.jl` lines 670-1012; `julia/test/complete_named_mark_contract_test.jl` lines 1-94; `julia/test/diagnostic_output_contract_test.jl` lines 1-310; `julia/test/duplicate_regex_slot_identity_contract_test.jl` lines 1-434; `julia/test/inter_match_gap_capture_contract_test.jl` lines 1-319
  Baseline evidence: 1500 fragments / 55896 bytes; ordered range SHA-256 `8e34677c9b2e371c510b70845f6215389eab67c0bdbf9aa5cf86ccd3fcc9be04`.
  Activation commit: `148606661bbeb4c505196cbcfab870b5ac81872a`.
  Verification tier: `focused`
  Focused checks: Exact source/range reconstruction; named-mark, diagnostic, callable, duplicate-slot and gap consumers with direct-dependent neutral proof; exact governed change-history rollover, Knowledge, prior-source/task/history preservation, memory, book and normal doctrines.
  Canonical trigger: `none` — ordinary source-reading evidence and governed rollover within existing limits; no source, contract, format, infrastructure or dependency change.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Consumer findings and controls: docs/knowledge/julia-contract-consumer-reading.md. Reading below.
  Commit: `JULIA-STARTUP-READING.1.34 - read contract consumers and preserve callable diagnostic coverage`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.34`.

- ID: `JULIA-STARTUP-READING.1.35`
  Status: `done`
  Goal: Read bounded Julia group 35 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.34` committed; empty brief and clean repository.
  Scope: `julia/test/inter_match_gap_capture_contract_test.jl` lines 320-1623; `julia/test/logical_helper_contract_test.jl` lines 1-196
  Baseline evidence: 1500 fragments / 48303 bytes; ordered range SHA-256 `607ea66a1461b2b143e4b7715c52a12da5ed7ad85949c26f61b0c34e37e7f080`.
  Activation commit: `53641fcac40f63cf5cecbd884ce769d70525ea97`.
  Verification tier: `focused`
  Focused checks: Exact owned source reconstruction, complete gap and logical consumers plus neutral direct-dependent proof; Knowledge, prior evidence, memory, histories, rendered book and normal doctrines.
  Canonical trigger: `none` — ordinary source reading without production or contract changes.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.35 - complete gap consumer reading and begin logical helper tests`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.35`.

- ID: `JULIA-STARTUP-READING.1.36`
  Status: `done`
  Goal: Read bounded Julia group 36 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.35` committed; empty brief and clean repository.
  Scope: `julia/test/logical_helper_contract_test.jl` lines 197-387; `julia/test/map_leaves_mutation_contract_test.jl` lines 1-905; `julia/test/mcp_contract_julia_binding_test.jl` lines 1-100; `julia/test/mcp_server_julia_admission_test.jl` lines 1-304
  Baseline evidence: 1500 fragments / 56141 bytes; ordered range SHA-256 `bfa4c4f3f08c79eea5116e2868c09196594d5a49493ca465ec9150549e6ee8ce`.
  Activation commit: `621551193613262b2b12bf679b1884aa4850cfc4`.
  Verification tier: `focused`
  Focused checks: Exact owned source reconstruction; complete logical/map-leaves/MCP consumers and neutral direct-dependent proof; Knowledge, prior evidence, memory, histories, rendered book and normal doctrines.
  Canonical trigger: `none` — ordinary source reading without production or contract changes.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.36 - read logical mutation and MCP contract consumers`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.36`.

- ID: `JULIA-STARTUP-READING.1.37`
  Status: `done`
  Goal: Read bounded Julia group 37 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.36` committed; empty brief and clean repository.
  Scope: `julia/test/mcp_server_julia_admission_test.jl` lines 305-930; `julia/test/mcp_server_julia_dispatch_test.jl` lines 1-645; `julia/test/mcp_server_julia_stdio_test.jl` lines 1-229
  Baseline evidence: 1500 fragments / 54668 bytes; ordered range SHA-256 `772640d8801fe9ded328f607342886dd284383527fdf5f0397904265f706defb`.
  Activation commit: `fa4045540c229c6290131e88b96f383dbf7842af`.
  Verification tier: `focused`
  Focused checks: Exact owned source reconstruction; complete MCP binding/dispatch/stdio/admission consumers and neutral direct-dependent proof; Knowledge, prior evidence, memory, histories, rendered book and normal doctrines.
  Canonical trigger: `none` — ordinary source reading without production or contract changes.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.37 - complete MCP admission and dispatch consumer reading`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.37`.

- ID: `JULIA-STARTUP-READING.1.38`
  Status: `done`
  Goal: Read bounded Julia group 38 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.37` committed; empty brief and clean repository.
  Activation commit: `30723f0f08b0e12f5e425058b87435e801876633`.
  Verification tier: `focused`
  Focused checks: Exact four-range/source coverage, relevant stdio/progressive/punctuation/recognition consumers and neutral direct dependents, prior evidence preservation, Knowledge, memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — bounded startup reading/evidence only, no production, dependency, infrastructure or contract change.
  Scope: `julia/test/mcp_server_julia_stdio_test.jl` lines 230-656; `julia/test/progressive_span_dispatch_contract_test.jl` lines 1-437; `julia/test/punctuation_light_zero_arg_contract_test.jl` lines 1-167; `julia/test/recognition_transaction_contract_test.jl` lines 1-469
  Baseline evidence: 1500 fragments / 57682 bytes; ordered range SHA-256 `afac43325ace4e0249c3a282589951a82f6ad188d8a17ade2ee865d12972bcd8`.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.38 - read stdio progressive and recognition consumers`
  Additional dependency (.1.37): .5 must resolve exhausted Knowledge capacity before activation.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.38`.

- ID: `JULIA-STARTUP-READING.1.39`
  Status: `done`
  Goal: Read bounded Julia group 39 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.38` committed; empty brief and clean repository.
  Activation commit: `b5a62f7447ec6eb33c2cbfad2fa98ad0446c302b`.
  Verification tier: `focused`
  Focused checks: Exact four-range/source coverage, recognition/observation/repeated-result/root-selection consumers and neutral direct dependents, prior evidence, Knowledge, memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — bounded startup reading/evidence only; no production, dependency, infrastructure or contract change.
  Scope: `julia/test/recognition_transaction_contract_test.jl` lines 470-800; `julia/test/recursive_observation_contract_test.jl` lines 1-381; `julia/test/repeated_action_result_contract_test.jl` lines 1-444; `julia/test/root_rule_selection_admission_test.jl` lines 1-344
  Baseline evidence: 1500 fragments / 53180 bytes; ordered range SHA-256 `fec8c6dd25fb28a6c949e576eec0371f02fba65596c9026f5040737a6808fa30`.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.39 - read recognition observation and repeated-result consumers`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.39`.

- ID: `JULIA-STARTUP-READING.1.40`
  Status: `done`
  Goal: Read bounded Julia group 40 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.39` committed; empty brief and clean repository.
  Activation commit: `8c85f89341a9ad3f8225d1bd4bc8c9218b1c52f4`.
  Verification tier: `focused`
  Focused checks: Exact six-range/source coverage, root-selection and cursor consumers with neutral direct dependents, prior evidence, Knowledge, memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — bounded startup reading/evidence only; no production, dependency, infrastructure or contract change.
  Scope: `julia/test/root_rule_selection_admission_test.jl` lines 345-513; `julia/test/root_rule_selection_core_test.jl` lines 1-217; `julia/test/root_rule_selection_routes_test.jl` lines 1-351; `julia/test/rule_local_cursor_contract_test.jl` lines 1-422; `julia/test/rule_local_cursor_descriptor_test.jl` lines 1-232; `julia/test/rule_local_cursor_execution_test.jl` lines 1-109
  Baseline evidence: 1500 fragments / 52652 bytes; ordered range SHA-256 `d36bb12c8c3293220c7cba6454377e5280e9acd23e10ed50a382ec661e2b67cb`.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.40 - read root and cursor contract consumers`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.40`.

- ID: `JULIA-STARTUP-READING.1.41`
  Status: `done`
  Goal: Read bounded Julia group 41 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.40` committed; empty brief and clean repository.
  Activation commit: `523c14ecb1b0e1cd20a7cf19481020e8161d48f7`.
  Verification tier: `focused`
  Focused checks: Exact four-range/source coverage, cursor execution/normalization/options and relevant main-test prefix checks, neutral direct dependents, governed notes rollover with source/hash/query preservation, prior evidence, Knowledge, memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — bounded startup reading/evidence and already-governed history rollover; no production, dependency, infrastructure or contract change.
  Scope: `julia/test/rule_local_cursor_execution_test.jl` lines 110-288; `julia/test/rule_local_cursor_normalization_test.jl` lines 1-198; `julia/test/rule_local_cursor_option_removal_test.jl` lines 1-159; `julia/test/runtests.jl` lines 1-964
  Baseline evidence: 1500 fragments / 52739 bytes; ordered range SHA-256 `34807cdd7369669c856af84f11fcbfb01556a57b857e7dd2fec82541c1126e01`.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.41 - read cursor and primary CLI test boundaries`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.41`.

- ID: `JULIA-STARTUP-READING.1.42`
  Status: `done`
  Goal: Read bounded Julia group 42 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.41` committed; empty brief and clean repository.
  Activation commit: `94f00353883ec6c3ce9bae5ecd8a87ddac7de722`.
  Verification tier: `focused`
  Focused checks: Exact main-test range/source coverage, complete covered testsets and relevant neutral direct dependents, prior source/task/fact/history preservation, Knowledge/memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — bounded startup reading/evidence; no production, dependency, infrastructure or contract change.
  Scope: `julia/test/runtests.jl` lines 965-2464
  Baseline evidence: 1500 fragments / 52753 bytes; ordered range SHA-256 `d79c2761894f3f3b212f8a4f4abb45f297e44ca874be01c7dfe17a4581e7b1b2`.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.42 - read staged and interpreter test boundaries`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.42`.

- ID: `JULIA-STARTUP-READING.1.43`
  Status: `done`
  Goal: Read bounded Julia group 43 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.42` committed; empty brief and clean repository.
  Activation commit: `5f2a5b0055f3703583872374a92ab77d14715648`.
  Verification tier: `focused`
  Focused checks: Exact main-test range/source coverage, complete covered helper testsets and neutral direct dependents, prior source/task/fact/history preservation, Knowledge/memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — bounded startup reading/evidence; no production, dependency, infrastructure or contract change.
  Scope: `julia/test/runtests.jl` lines 2465-3964
  Baseline evidence: 1500 fragments / 47116 bytes; ordered range SHA-256 `f987be2affddfc40bdb60cc7a24933a5a27df50fde762399533046441c41903d`.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.43 - read helper capture and native trace consumers`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.43`.

- ID: `JULIA-STARTUP-READING.1.44`
  Status: `done`
  Goal: Read bounded Julia group 44 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.43` committed; empty brief and clean repository.
  Activation commit: `7d483170addd1296ad2138bc39d8fb8c277a2774`.
  Verification tier: `focused`
  Focused checks: Exact main/semantic-call range and source coverage, complete covered consumers and neutral direct dependents, prior source/task/fact/history preservation, Knowledge/memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — bounded startup reading/evidence; no production, dependency, infrastructure or contract change.
  Scope: `julia/test/runtests.jl` lines 3965-5014; `julia/test/semantic_index_call_core_test.jl` lines 1-408; `julia/test/semantic_index_call_staged_test.jl` lines 1-42
  Baseline evidence: 1500 fragments / 56276 bytes; ordered range SHA-256 `7b47b4f02251fe40d23d847a2eabb47ae6de844ac0f3ba3979aa55b132fcf209`.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.44 - finish main tests and read semantic call core`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.44`.

- ID: `JULIA-STARTUP-READING.1.45`
  Status: `done`
  Goal: Read bounded Julia group 45 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.44` committed; empty brief and clean repository.
  Activation commit: `500fc3feaf78b91005f58c3f46138e3bc293ddc3`.
  Verification tier: `focused`
  Focused checks: Exact six-range/source coverage, complete staged/compilation/query consumers and neutral direct dependents, prior source/task/fact/history preservation, Knowledge/memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — bounded startup reading/evidence; no production, dependency, infrastructure or contract change.
  Scope: `julia/test/semantic_index_call_staged_test.jl` lines 43-311; `julia/test/semantic_index_compilation_foundation_test.jl` lines 1-329; `julia/test/semantic_index_query_kernel_test.jl` lines 1-264; `julia/test/semantic_index_query_public_test.jl` lines 1-293; `julia/test/semantic_index_query_traversal_test.jl` lines 1-196; `julia/test/semantic_index_runtime_observation_routes_test.jl` lines 1-149
  Baseline evidence: 1500 fragments / 59750 bytes; ordered range SHA-256 `eddbaaf9a7df865c269b3d8f30cafa8c4e50cf03ef4e0a4da7eccdfea7c02588`.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.45 - read semantic compilation and query consumers`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.45`.

- ID: `JULIA-STARTUP-READING.1.46`
  Status: `done`
  Goal: Read bounded Julia group 46 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.45` committed; empty brief and clean repository.
  Activation commit: `0ca6e996a8c9977f5110aaeb1593e4604eaaa708`.
  Verification tier: `focused`
  Focused checks: Exact five-range/source coverage, complete observation/projection/source consumers and neutral direct dependents, prior source/task/fact/history preservation, Knowledge/memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — bounded startup reading/evidence; no production, dependency, infrastructure or contract change.
  Scope: `julia/test/semantic_index_runtime_observation_routes_test.jl` lines 150-489; `julia/test/semantic_index_runtime_observation_test.jl` lines 1-419; `julia/test/semantic_index_runtime_projection_test.jl` lines 1-356; `julia/test/semantic_index_source_foundation_test.jl` lines 1-276; `julia/test/semantic_index_static_graph_test.jl` lines 1-109
  Baseline evidence: 1500 fragments / 55751 bytes; ordered range SHA-256 `b2596c830b8fb70487cc84a152f0eae9f76231e65eb8c3c50913b3a90446ead5`.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.46 - read runtime observation and source consumers`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.46`.

- ID: `JULIA-STARTUP-READING.1.47`
  Status: `done`
  Goal: Read bounded Julia group 47 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.46` committed; empty brief and clean repository.
  Activation commit: `8ff4859b42c912dca4846df95361be49b7a93048`.
  Verification tier: `focused`
  Focused checks: Exact five-range/source coverage, complete static/admission/source-alias consumers and neutral direct dependents, prior source/task/fact/history preservation, Knowledge/memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — bounded startup reading/evidence; no admission status, production, dependency, infrastructure or contract change.
  Scope: `julia/test/semantic_index_static_graph_test.jl` lines 110-239; `julia/test/semantic_index_static_remaining_test.jl` lines 1-327; `julia/test/semantic_introspection_julia_admission_test.jl` lines 1-689; `julia/test/source_boundary_compatibility_aliases_test.jl` lines 1-289; `julia/test/source_emitter_test.jl` lines 1-65
  Baseline evidence: 1500 fragments / 56328 bytes; ordered range SHA-256 `c57322277e4b0d44f2c613ee1dc3f75dfccae9985a505bfed82556e25366a9c9`.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.47 - read static admission and source alias consumers`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.47`.

- ID: `JULIA-STARTUP-READING.1.48`
  Status: `done`
  Goal: Read bounded Julia group 48 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.47` committed; empty brief and clean repository.
  Activation commit: `2261c7a496db8cdbf453e70c285130a8ea194d58`.
  Verification tier: `focused`
  Focused checks: Exact three-range/source coverage, complete emitter/loader and bounded staged consumers with neutral direct dependents, prior source/task/fact/history preservation, Knowledge/memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — bounded startup reading/evidence; no production, dependency, infrastructure or contract change.
  Scope: `julia/test/source_emitter_test.jl` lines 66-594; `julia/test/spec_loader_test.jl` lines 1-172; `julia/test/staged_ast_enrichment_contract_test.jl` lines 1-799
  Baseline evidence: 1500 fragments / 55261 bytes; ordered range SHA-256 `b4a720ab1e7e8c8f73e6a1d8df05b7a51e6cba6a31b02dca402fab037749b602`.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.48 - read emitter loader and staged marker consumers`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.48`.

- ID: `JULIA-STARTUP-READING.1.49`
  Status: `done`
  Goal: Read bounded Julia group 49 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.48` committed; empty brief and clean repository.
  Activation commit: `47ea423f55797ff352e720bbadc415babd0741e3`.
  Verification tier: `focused`
  Focused checks: Exact staged range/source coverage, complete covered staged testsets and neutral direct dependents, prior source/task/fact/history preservation, Knowledge/memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — bounded startup reading/evidence; no production, dependency, infrastructure or contract change.
  Scope: `julia/test/staged_ast_enrichment_contract_test.jl` lines 800-2299
  Baseline evidence: 1500 fragments / 62034 bytes; ordered range SHA-256 `392dad07b63af70a34619bae3739bda164187fd9ee28bf749e065de702af0a4c`.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Findings: .2.26 owns the staged-result isolation coverage gap. Exact authority and evidence remain in the archived narrative.
  Commit: `JULIA-STARTUP-READING.1.49 - read staged authority and own isolation test gap`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.49`.

- ID: `JULIA-STARTUP-READING.1.50`
  Status: `done`
  Goal: Read bounded Julia group 50 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.49` committed; empty brief and clean repository.
  Activation commit: `198e40a108054e0e1a4dffa833bedcdcd4b1f741`.
  Verification tier: `focused`
  Focused checks: Exact six-range/source coverage, complete staged/lifecycle/source/Unicode consumers and neutral direct dependents, prior source/task/fact/history preservation, Knowledge/memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — bounded startup reading/evidence; no production, dependency, infrastructure or contract change.
  Scope: `julia/test/staged_ast_enrichment_contract_test.jl` lines 2300-2568; `julia/test/standalone_lifecycle_block_contract_test.jl` lines 1-155; `julia/test/typed_source_location_contract_test.jl` lines 1-449; `julia/test/unicode_rule_label_classifier_test.jl` lines 1-62; `julia/test/unicode_rule_label_identity_routes_test.jl` lines 1-347; `julia/test/unicode_rule_label_negative_isolation_test.jl` lines 1-218
  Baseline evidence: 1500 fragments / 54647 bytes; ordered range SHA-256 `b7206b21f4f0cb2923ecb0a75f76189431cf6bfea386809d800c7c51a1fc21f5`.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.50 - complete staged source and Unicode identity reading`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.50`.

- ID: `JULIA-STARTUP-READING.1.51`
  Status: `done`
  Goal: Read bounded Julia group 51 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.50` committed; empty brief and clean repository.
  Activation commit: `d9e63456a8ddf3616a8da20a54f720b410023435`.
  Verification tier: `focused`
  Focused checks: Exact five-range/source coverage, complete Unicode/binding/variadic consumers and neutral direct dependents, prior source/task/fact/history preservation, Knowledge/memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — bounded startup reading/evidence; no production, dependency, infrastructure or contract change.
  Scope: `julia/test/unicode_rule_label_negative_isolation_test.jl` lines 219-456; `julia/test/unicode_rule_label_routes_test.jl` lines 1-163; `julia/test/uniform_binding_contract_test.jl` lines 1-465; `julia/test/variadic_user_function_contract_test.jl` lines 1-181; `julia/test/write_vivification_contract_test.jl` lines 1-453
  Baseline evidence: 1500 fragments / 55360 bytes; ordered range SHA-256 `d1dc28e662a03774d9df789ad105aba2c9eb250aa94e24cc999e19eca54d05a3`.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Commit: `JULIA-STARTUP-READING.1.51 - complete Unicode binding and variadic consumer reading`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.51`.

- ID: `JULIA-STARTUP-READING.1.52`
  Status: `done`
  Goal: Read bounded Julia group 52 and reconcile its source evidence.
  Dependencies: `JULIA-STARTUP-READING.1.51` committed; empty brief and clean repository.
  Activation commit: `ddf175b01553f886102d4e6eeff2f6759a22e52c`.
  Verification tier: `focused`
  Focused checks: Exact final two-range/source coverage, complete write and dormant progressive-authority consumers with neutral direct dependents, prior source/task/fact/history preservation, Knowledge/memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — bounded startup reading/evidence; independent parent closeout remains .3 and no production, dependency, infrastructure or contract changes.
  Scope: `julia/test/write_vivification_contract_test.jl` lines 454-659; `julia/test_dormant/progressive_span_dispatch_authority_test.jl` lines 1-853
  Baseline evidence: 1059 fragments / 41043 bytes; ordered range SHA-256 `37a0286dea1b9ed8e5dfb7388ef5fd0ce9c0f0899819a13bcdb103ba4bc13e9c`.
  Acceptance: Physically read every owned byte, inspect current deltas, reconcile Knowledge and own confirmed repairs; record comprehension and relevant focused proof before commit. Do not count truncated output or unread consumer suffixes.
  Findings: .2.27 owns the parent-state coverage gap. Exact authority and evidence remain in the archived narrative.
  Commit: `JULIA-STARTUP-READING.1.52 - finish Julia source reading and own parent-state test gap`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.1.52`.

- ID: `JULIA-STARTUP-READING.2`
  Status: `in_progress`
  Goal: Preserve disjoint repair ownership for every confirmed Julia finding.
  Dependencies: Findings from .1; source repair additionally requires startup .3/.4/.5.
  Acceptance: Reuse exact existing startup owners when applicable; otherwise add bounded repair children with source mechanism, reproduction, acceptance and unblock conditions. No finding is closed by reading alone.
  Children: .2.1 callable-body selector validation; .2.2 attached-switch body/duplicate-default validation; .2.3 recognition-effect integration; .2.4 MCP pattern full matching; .2.5 progressive identity full matching; .2.6 semantic callback action passthrough; .2.7 recognition attempt preflight; .2.8 helper callback recursion identity; .2.9 numeric boundaries; .2.10 safe slice/drop arithmetic; .2.11 input_slice arity; .2.12 selected-slot mode preflight; .2.13 staged pattern validation; .2.14 diagnostic byte retention; .2.15 semantic regex call source; .2.16 mixed slot correlation; .2.17 conditional entry explanation; .2.18 authored edge selector identity; .2.19 unparsed member suffix retention; .2.20 compact argument lexical boundaries; .2.21 outer regex-brace scanning; .2.22 projected function metadata authority; .2.23 null named selectors; .2.24 complete function identifiers; .2.25 diagnostic callable-literal regression coverage; .2.26 actual returned-result isolation coverage; .2.27 progressive parent-state evidence coverage; .2.28 typed-AST integer bounds; .2.29 maintained-reference scope gate blocker. Nested authority and diagnostic review retain startup .37.1/.37.2. Prior README findings retain startup .41.2/.41.3/.41.7.
  Verification: `pending` repairs; .1.3 owns the callable-body selector gap, and .1.4 confirms attached-switch projection omission and default replacement. Earlier documentation and helper-arity owners remain intact.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.1`
  Status: `active`
  Goal: Reject removed aggregate selectors inside explicit and contextual callable bodies before execution.
  Dependencies: Startup .3/.4/.5; .1.3 preserves the exact current defect and reference controls.
  Children: .2.1.1, .2.1.2
  Acceptance: Preserve deferred execution and binding semantics while applying structural selector retirement recursively through every callable body and all compiled/generated entry routes. Do not weaken the existing selector contract or treat alias tests as repair proof.
  Verification: .1.3 intake and .2.1.1 focused proof are in `docs/knowledge/julia-callable-selector-validation-gap.md`.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.1.1`
  Status: `done`
  Activation commit: `906732a30f14bc29483dc744f5271e6a027a9d7c`.
  Verification tier: `focused`
  Focused checks: Native selector RED/GREEN, callable and neutral binding tests, book.
  Canonical trigger: Carrier closeout .2.1.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Traverse typed callable bodies for retired selectors. Preserve deferred helpers, parameters and valid constructors.
  Verification: Ten RED become exact compile rejections. Uniform-binding82, callable482 and neutral contract pass.
  Commit: `JULIA-STARTUP-READING.2.1.1: reject retired selectors inside callable bodies`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native compile accepts ten invalid uses.
  - [x] **ROOT CAUSE (WHY + WHERE)** — ActionAst visitor skips callable bodies.
  - [x] **FIX** — Recurse into typed body_ast.
  - [x] **ADDRESSED (verified)** — Both selector shapes fail compilation.
  - [x] **NO REGRESSION** — Valid constructors and deferred helpers pass.
  - [x] **LOCKSTEP** — Handbook, Knowledge and live records.

- ID: `JULIA-STARTUP-READING.2.1.2`
  Status: `deferred`
  Goal: Close reconstructed/generated selector validation and public claim coverage after the visitor repair.
  Dependencies: .2.1.1. Resume broader verification after product repairs.
  Acceptance: Prove native, normalized SpecFile, caller-constructed compiled state, generated-plan validation/execution and independently loaded emitted routes reject forbidden callable-body selectors before effects. Preserve valid deferred callbacks and source-v2 identity, run direct-dependent selector/callable/contextual suites plus appropriate admission proof, and reconcile the book/Knowledge claim against actual coverage.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.2`
  Status: `active`
  Goal: Preserve complete attached switch bodies and validate branch structure.
  Dependencies: .1.4 and startup .3/.4/.5.
  Evidence: Original five-case and causal replay in `docs/knowledge/julia-attached-switch-body-omission.md`.
  Reading update .1.5: Callable normalization is covered separately in `docs/knowledge/julia-generic-final-codeblock-gap.md`.
  Children: .2.2.1 resolves and implements complete-body/duplicate-default validation; .2.2.2 closes carrier and public evidence.
  Acceptance: Preserve statement order, first match, fallback and valid marker forms. Reject malformed branch structure.
  Verification: .2.2.1 passes focused checks.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.2.1`
  Status: `done`
  Activation commit: `972250074775ab5dad2a8f4fa625e5a3e9489733`.
  Verification tier: `focused`
  Focused checks: Switch fixture, direct parser/resolver/runtime tests, Julia CLI, Perl reference and book.
  Canonical trigger: Carrier closeout .2.2.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Use the complete switch body in parsing, resolution and execution. Preserve valid controls and reject malformed headers or duplicate defaults before effects.
  Verification: 80 assertions pass after 27 RED and 29 passing baseline controls. Direct225, Perl107, Julia CLI and book pass. Details in the parent card.
  Commit: `JULIA-STARTUP-READING.2.2.1: preserve complete attached switch bodies`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native parser and execution replay.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Extracted branches omit body statements.
  - [x] **FIX** — Group statements and branches from the retained AST.
  - [x] **ADDRESSED (verified)** — Fixture and file CLI pass.
  - [x] **NO REGRESSION** — Direct225 and Perl107 pass.
  - [x] **LOCKSTEP** — Handbook, Knowledge and live records.

- ID: `JULIA-STARTUP-READING.2.2.2`
  Status: `deferred`
  Goal: Verify repaired attached-switch invariants across supported carriers and public claims.
  Dependencies: .2.2.1. Resume broader verification after product repairs.
  Acceptance: Cover native, normalized/reconstructed and caller-constructed state, generated-plan validation/execution and independently loaded emitted output; reject invalid structure before effects. Run direct-dependent control suites and required admission proof, preserve valid first-match/default behavior, and reconcile book/Knowledge against the exact tested routes.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.3`
  Status: `pending`
  Goal: Enforce forbidden recognition effects before executing recognized child rules.
  Dependencies: Startup .3/.4/.5; .1.7 diagnostic intake.
  Evidence: Native Julia controls reject explicit call(Observer) but admit action/blind edges entering its observation-writing lifecycle. A recognized child writes seen=1 and rollback leaves [true,1]; the pure twin leaves [true,0]. classify_effects occurs only in its definition and direct fixture tests, while compiler special-effect closure omits structural rule edges. Bindings are outside the intended cursor/boundary/mark snapshot.
  Children: .2.3.1 graph/contract reconciliation; .2.3.2 executable enforcement; .2.3.3 carrier/public proof.
  Acceptance: Reject the closed forbidden effect vocabulary before effects, including transitive structural and explicit calls, without silently widening rollback to arbitrary bindings. Preserve pure recognition, false payloads, marks and cursor-only progress. No repair is implied by reading or passing the isolated classifier fixtures.
  Verification: Pending repair; native diagnostic controls and source census belong to .1.7. The independent Dart defect remains under DART-STARTUP-READING.2.4.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.3.1`
  Status: `pending`
  Goal: Reconcile the neutral recognition effect vocabulary with every Julia executable path.
  Dependencies: Startup .3/.4/.5; full compiler/runtime/authority reading; .1.7 intake committed.
  Acceptance: Enumerate AST/helper effects and actual edge dispatch semantics, ordinary and structural rule calls, functions, callable blocks and generated carriers. Distinguish forbidden writes from allowed frame state, validate unknown/raw failures and compare existing reference behavior. Derive graph membership from executable producers; preserve the original admission and diagnostic evidence.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.3.2`
  Status: `pending`
  Goal: Integrate complete recognition-effect validation before recognized execution.
  Dependencies: .2.3.1; source-reading/policy prerequisites.
  Acceptance: Add RED/GREEN direct and transitive forbidden-effect tests, including observed action/blind-edge gaps and persistent binding writes. Cover recursive rule/function paths, callable invocation, unknown effects and timing before operands or IO. Preserve pure actions, payload falsehood, explicit commit/rollback, invocation-local marks and progress; keep unrelated observation and progressive contracts compatible.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.3.3`
  Status: `pending`
  Goal: Verify recognition-effect enforcement across supported carriers and reconcile public claims.
  Dependencies: .2.3.2; source-reading/policy prerequisites.
  Acceptance: Prove native, reconstructed, caller-constructed compiled, generated-plan and independently loaded emitted routes reject before effects. Exercise all neutral rejected families and pure controls, direct-dependent recognition/observation/staged tests and required canonical admission. Update Knowledge and the book to the exact proven scope without closing other backend repairs.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.4`
  Status: `active`
  Goal: Match complete Julia MCP handles and source digests.
  Dependencies: Startup .3/.4/.5; .1.10 intake committed.
  Evidence: `docs/knowledge/julia-mcp-pattern-terminal-newline-gap.md`.
  Children: .2.4.1 complete-match repair; .2.4.2 public/carrier recurrence.
  Acceptance: Reject malformed handles before lookup. Preserve frozen schemas, valid fields and URI-prefix behavior. Startup .36 owns precedence.
  Verification: .2.4.1 focused. .2.4.2 broader.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.4.1`
  Status: `done`
  Activation commit: `e963c389d3801cd74ba7b023eace833fede17e75`.
  Dependencies: .2.4 and startup prerequisites.
  Verification tier: `focused`
  Focused checks: Schema/decoded RED/GREEN, stdio, binding bytes, neutral, admission and book.
  Canonical trigger: .2.4.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Whole-field validation for both frozen lexical patterns.
  Verification: 4 RED/224 controls. Binding75, decoded153 and stdio170 pass. Neutral/admission/book pass.
  Follow-up: TYPE-REFERENCE-BOOK.1.2.23.4.45.3.6 owns the tracked Julia MCP binding migration under its deferred artifact schedule.
  Commit: `JULIA-STARTUP-READING.2.4.1: validate complete MCP handles and source digests`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Final LF passes handle and digest checks.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Partial matches in frozen MCP runtime.
  - [x] **FIX** — Match complete fields at runtime.
  - [x] **ADDRESSED (verified)** — Both decoded calls report invalid params.
  - [x] **NO REGRESSION** — Valid values, routing and binding bytes pass.
  - [x] **LOCKSTEP** — Book, Knowledge and live records.

- ID: `JULIA-STARTUP-READING.2.4.2`
  Status: `deferred`
  Goal: Verify malformed-input wire behavior after implementation.
  Dependencies: .2.4.1; startup reading and policy prerequisites.
  Acceptance: Use public requests with valid, unknown and malformed handles; prove invalid_params precedes lookup/native dispatch for malformed input, exact decoded/wire response identity, valid registration/revocation behavior and digest-schema rejection. Run direct-dependent binding/dispatch/stdio, neutral/admission and required canonical boundary proof; update Knowledge/book without closing startup .36 or unrelated defects.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.5`
  Status: `active`
  Goal: Validate complete progressive identities, top names and fingerprints.
  Dependencies: Startup .3/.4/.5; .1.12 diagnostic intake.
  Evidence: `docs/knowledge/julia-progressive-authority-boundary-gaps.md`.
  Children: .2.5.1 host validation; .2.5.2 carrier proof; .2.5.3 authored validation.
  Acceptance: Preserve neutral shapes, lookup and diagnostics. MCP .2.4 and startup .37 retain their separate owners.
  Verification: Host .2.5.1 and authored .2.5.3 focused. Broader .2.5.2 open.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.5.1`
  Status: `done`
  Activation commit: `da0452d4c4ecea6eb645b840e29eee0554f259d2`.
  Dependencies: Startup and .1.12.
  Verification tier: `focused`
  Focused checks: Registry/dispatch RED/GREEN, Julia and neutral progressive contracts, book.
  Canonical trigger: .2.5.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Match whole host fields with original diagnostics.
  Verification: 5 RED/35 controls. Julia102, neutral and book pass. Replay in parent card.
  Commit: `JULIA-STARTUP-READING.2.5.1: validate complete progressive host identities`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Final LF passes three host checks.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Partial matches in progressive authority.
  - [x] **FIX** — Match complete fields.
  - [x] **ADDRESSED (verified)** — Reject before lookup and callback.
  - [x] **NO REGRESSION** — Valid selection and budgets pass.
  - [x] **LOCKSTEP** — Book, Knowledge and live records.

- ID: `JULIA-STARTUP-READING.2.5.2`
  Status: `deferred`
  Goal: Verify progressive identities across carriers after implementation.
  Dependencies: .2.5.1; startup prerequisites.
  Acceptance: Recur static, host registry, direct and reconstructed/generated/emitted checks with exact diagnostics. Preserve private scope and valid authorities. Align book and Knowledge after canonical proof.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.5.3`
  Status: `done`
  Activation commit: `05127590ee4c7ec2cc8858f81b83fa66ad0b6cb4`.
  Dependencies: .2.5.1.
  Verification tier: `focused`
  Focused checks: Compiler RED/GREEN, progressive/staged consumers, neutral and book.
  Canonical trigger: .2.5.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Check complete quoted parser IDs and tops during lowering.
  Verification: 4 RED/103 controls. Progressive107, staged531, neutral and book pass.
  Commit: `JULIA-STARTUP-READING.2.5.3: validate complete authored progressive identifiers`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Quoted LF/CRLF compiles.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Partial action parser patterns.
  - [x] **FIX** — Reuse complete host identifier checks.
  - [x] **ADDRESSED (verified)** — Both fields diagnose during compilation.
  - [x] **NO REGRESSION** — Valid typed operands and carriers pass.
  - [x] **LOCKSTEP** — Book, Knowledge and live records.

- ID: `JULIA-STARTUP-READING.2.6`
  Status: `active`
  Goal: Preserve semantic observer errors through action calls.
  Dependencies: Startup .3/.4/.5; .1.14 diagnostic intake.
  Evidence: `docs/knowledge/julia-semantic-observer-action-failure-wrapping.md`.
  Children: .2.6.1 nested catch repair; .2.6.2 supported-route recurrence and public evidence.
  Acceptance: Preserve original error, stack, trace closure, events, ordinary diagnostics and no-sink path. Dart .2.8 is separate.
  Verification: .2.6.1 focused. .2.6.2 broader.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.6.1`
  Status: `done`
  Activation commit: `cd079f3d9e4f21f72fd577e247ba8301b2ac65ae`.
  Dependencies: Startup and .1.14.
  Verification tier: `focused`
  Focused checks: Action callback RED/GREEN, observation/diagnostic contracts, neutral and book.
  Canonical trigger: .2.6.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve identity/backtrace through action, rule and recognition cleanup.
  Verification: 170 RED/130 controls, then 300 pass. Observer117, recursive30, diagnostic82, neutral and book pass. Replay in card.
  Commit: `JULIA-STARTUP-READING.2.6.1: preserve semantic observer failures through action calls`.
  Continuity: Changelog 4919 matches clean activation lines 252–459 byte for byte.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Child observer errors replaced or consumed.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Interpreter catches miss observer authority.
  - [x] **FIX** — Reuse invocation marker and track failed cleanup explicitly.
  - [x] **ADDRESSED (verified)** — Original value and stack propagate.
  - [x] **NO REGRESSION** — Adjacent events, diagnostics and cleanup pass.
  - [x] **LOCKSTEP** — Book, Knowledge and live records.

- ID: `JULIA-STARTUP-READING.2.6.2`
  Status: `deferred`
  Goal: Verify callback failures across carriers after implementation.
  Dependencies: .2.6.1; startup prerequisites.
  Acceptance: Recur loaded/reconstructed/emitted direct and traced failures, original stacks, events and no-sink controls. Align Knowledge and book after canonical proof. Preserve generated format and semantic contract.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.7`
  Status: `active`
  Goal: Validate recognition attempts before child dispatch.
  Dependencies: Startup .3/.4/.5; .1.15 diagnostic intake.
  Evidence: `docs/knowledge/julia-recognition-attempt-preflight-gap.md`.
  Children: .2.7.1 attempt preflight; .2.7.2 static-sequence and carrier recurrence.
  Acceptance: Reject invalid tokens before child entry. Preserve falsey payloads, one attempt, diagnostics and unwind. Effect closure .2.3 and startup .38 are separate.
  Verification: .2.7.1 focused. .2.7.2 broader.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.7.1`
  Status: `done`
  Activation commit: `3f1c3061e34968e38fbc689446edcc38476f9d39`.
  Dependencies: Startup and .1.15.
  Verification tier: `focused`
  Focused checks: Native/plan RED/GREEN, token state, repetition, observation, neutral and book.
  Canonical trigger: .2.7.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Reject invalid attempts before execution. Preserve valid staging and edge memoization.
  Verification: 12 RED/38 controls. Recognition300, progress234 and observation30 pass. Neutral and book pass. Replay in parent card.
  Commit: `JULIA-STARTUP-READING.2.7.1: validate recognition attempts before child dispatch`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Invalid tokens still enter children.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Interpreter stages after dispatch.
  - [x] **FIX** — Reuse authority checks before dispatch.
  - [x] **ADDRESSED (verified)** — Invalid tokens cause no child effects.
  - [x] **NO REGRESSION** — Valid values, marks and cursor pass.
  - [x] **LOCKSTEP** — Book, Knowledge and live records.

- ID: `JULIA-STARTUP-READING.2.7.2`
  Status: `deferred`
  Goal: Verify authored sequences and all carriers after product repairs.
  Dependencies: .2.7.1; startup prerequisites.
  Acceptance: Reconcile the primary static linear-token requirement and defensive runtime checks for missing/repeated/post-terminal attempts. Verify native, reconstructed, generated-plan and fresh isolated emitted direct/traced routes, including action-edge calls and enabled observation/trace ordering. Retain neutral diagnostics and valid sequences; run designated canonical public/admission proof and update Knowledge/book without broadening transaction effects or changing terminal restoration ownership.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.8`
  Status: `in_progress` — bounded runtime implementation completed by TYPE31.6.3; broader closeout remains open.
  Goal: Keep callback recursion identity separate from helper names.
  Dependencies: Startup .3/.4/.5; .1.16 diagnostic intake.
  Historical evidence2026-09-11: Interpreter4750/4776 used supplied name as active-codeblock identity; helper/receiver with passes with at5141/6039, and tree callbacks carry method at6080. Four distinct nested callback cases falsely reject; bound cb recursion through with reports with→with instead of cb→cb. Nine native/SpecFile-JSON controls pass84 assertions.
  Children: .2.8.1 callback identity repair; .2.8.2 supported-route and public recurrence.
  Acceptance: Distinct anonymous callbacks may nest without false recursion; a callback passed by variable retains its binding identity and true direct/mutual/helper-mediated recursion remains bounded with exact ordered diagnostics. Preserve dynamic scope, three-store restoration and separate map_leaves! receiver-write identities. Dart .2.10 is a separate backend owner; dated Lua behavior is comparison evidence only.
  Verification: bounded implementation/targeted checks complete under TYPE31.6.3; broader closeout stays2.8.2. Canonical card distinguishes historical replay from current proof.
  Commit: bounded implementation subject below; broader startup closeout remains open.

  Bounded update2026-10-27: TYPE-REFERENCE-BOOK.1.2.23.3.31.6.3 implements private data/name-aware callback invocation frames. Independent identity73 PASS/36 RED and nested Hash12 PASS/3 RED precede production. Candidate identity127/with15/input-cursor12 assertions pass native/plan/fresh Module with depwarn=error, typed cycle/unknown fields and named/anonymous three-store failure cleanup. Callback argument order, general equality and serialized literal fields stay unchanged. Exact producer/channels: docs/checkpoints/type-operation-inventory/callback-identity-julia-intake.json.gz. Director-focused feature work proceeds without a new full-reading audit; startup prerequisites still govern full closeout. Reconstructed carrier, isolated emitted direct/traced/public and broader alias/context admission remain2.8.2/full23.4; no parent closeout claim.
  Bounded commit subject: TYPE-REFERENCE-BOOK.1.2.23.3.31.6.3 - preserve Julia callback identity through helper dispatch; derive identity from Git.

- ID: `JULIA-STARTUP-READING.2.8.1`
  Status: `in_progress` — bounded runtime implementation completed by TYPE31.6.3; broader closeout remains open.
  Goal: Repair helper/receiver/tree callback identities at the shared executor seam.
  Dependencies: Startup .3/.4/.5; .1.16 committed; relevant source fully read.
  Acceptance: Inventory anonymous, contextual, literal and bound-variable callback origins; preserve the originating binding identity through helper dispatch without assigning helper names to anonymous values. Add RED/GREEN same-helper/mixed-helper nesting and true direct/mutual/helper-mediated recursion controls, including copied/restored scopes after failure. Do not weaken recursion protection or receiver mutation guards.
  Verification: bounded implementation/targeted checks complete under TYPE31.6.3; broader closeout stays2.8.2.
  Commit: bounded implementation subject below; broader startup closeout remains open.

  Bounded update2026-10-27: TYPE-REFERENCE-BOOK.1.2.23.3.31.6.3 implements private data/name-aware callback invocation frames. Independent identity73 PASS/36 RED and nested Hash12 PASS/3 RED precede production. Candidate identity127/with15/input-cursor12 assertions pass native/plan/fresh Module with depwarn=error, typed cycle/unknown fields and named/anonymous three-store failure cleanup. Callback argument order, general equality and serialized literal fields stay unchanged. Exact producer/channels: docs/checkpoints/type-operation-inventory/callback-identity-julia-intake.json.gz. Director-focused feature work proceeds without a new full-reading audit; startup prerequisites still govern full closeout. Reconstructed carrier, isolated emitted direct/traced/public and broader alias/context admission remain2.8.2/full23.4; no parent closeout claim.
  Bounded commit subject: TYPE-REFERENCE-BOOK.1.2.23.3.31.6.3 - preserve Julia callback identity through helper dispatch; derive identity from Git.

- ID: `JULIA-STARTUP-READING.2.8.2`
  Status: `pending`
  Goal: Verify callback identity across supported carriers and reconcile public claims.
  Dependencies: .2.8.1; startup prerequisites.
  Acceptance: Exercise native, reconstructed, generated-plan and fresh isolated emitted direct/traced routes with exact values, ordered cycles, parameter restoration and unrelated effects. Keep final-block normalization, callable signatures, source formats and map_leaves! behavior unchanged; run designated canonical public/admission proof and update book/Knowledge before closure.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.9`
  Status: `pending`
  Goal: Preserve supported finite numeric magnitudes and reject arithmetic overflow coherently.
  Dependencies: Startup .3/.4/.5; .1.17 diagnostic intake; coordinate startup .20 and .55.
  Evidence: ActionParser494 parses integer literals directly as Int; Interpreter7527 normalizes integral results through Int, while numeric folds/abs use unchecked host integer operations. A large integer literal throws; equivalent finite Float64 survives directly but adding zero yields nothing; max-int addition wraps and abs(min-int) stays negative. Native/reconstructed controls agree; Perl Get preserves the tested magnitudes.
  Children: .2.9.1 boundary inventory; .2.9.2 numeric implementation; .2.9.3 supported-route/public recurrence.
  Acceptance: Separate authored literal parsing, arithmetic/result normalization and scalar-text spelling. Preserve valid finite values within the declared supported representation, small numeric results, null/nonfinite policy and negative zero; never silently wrap sign/magnitude. Do not promise arbitrary precision. Startup .55.2 owns portable decimal/scientific spelling and .20 owns Unicode-digit grammar.
  Verification: `pending` repair; docs/knowledge/julia-large-number-and-slice-boundaries.md owns exact paired controls.
  Additional evidence: Reading .1.18 measures _runtime_int at8996-9000: integral Float64 1e20 used as input_slice width or drop_front count throws InexactError before fallback. Existing .2.9.1/.2 retain generic conversion inventory and repair; startup .60.2 owns cross-backend count acceptance.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.9.1`
  Status: `pending`
  Goal: Inventory Julia numeric parsing/conversion/arithmetic and fix independent boundary expectations.
  Dependencies: Startup .3/.4/.5; .1.17 committed.
  Acceptance: Cover Int endpoints and adjacent supported floats, positive/negative large literals and strings, fractions, signed zero, invalid/nonfinite inputs and JSON round trips. Inventory folds, unary/modulo, reducers, scalar text and index/diagnostic consumers; distinguish measured failures from source-only risk. Reconcile ADR0029 and representation limits before changing the authority.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.9.2`
  Status: `pending`
  Goal: Repair numeric literal range handling, finite-result conversion and overflow arithmetic.
  Dependencies: .2.9.1; startup prerequisites.
  Acceptance: Add RED/GREEN tests preventing raw parser overflow, valid finite-result loss and wrapped addition/absolute value. Implement one coherent supported representation and explicit invalid-result policy; preserve neutral scalar semantics and avoid replacing wrapping with silent saturation. Keep slicing arithmetic under .2.10.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.9.3`
  Status: `pending`
  Goal: Close numeric carrier and public claims with declared precision/range.
  Dependencies: .2.9.2; startup .55.2 for any scalar-text spelling change.
  Acceptance: Verify native, reconstructed, generated-plan, fresh emitted and primary CLI cases with exact values/kinds, neutral numeric/text proof and cross-runtime recurrence. Document supported limits and remaining gaps without claiming arbitrary precision; run designated canonical public/admission proof.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.10`
  Status: `active`
  Goal: Make Julia array/string range arithmetic safe at large valid counts.
  Dependencies: Startup .3/.4/.5; .1.17 diagnostic intake; coordinate startup .60.2.
  Evidence: Original and current tests in `docs/knowledge/julia-large-number-and-slice-boundaries.md`.
  Children: .2.10.1 range repair; .2.10.2 carrier/public recurrence.
  Acceptance: Bound counts before arithmetic/index construction, preserve zero-based starts, exact-end/beyond-end results, omitted counts, Unicode characters and source nonmutation. Inventory adjacent take/drop/slice helpers and integer conversion without silently saturating diagnostics; numeric representation remains .2.9.
  Verification: .2.10.1 passes focused checks. Float conversion stays under .2.9.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.10.1`
  Status: `done`
  Activation commit: `fe96c8f8899d8d9408a4ad4268169619020dd211`.
  Verification tier: `focused`
  Focused checks: Native/restored RED/GREEN, substring, typed input slices, Perl and book.
  Canonical trigger: Carrier closeout .2.10.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Clip counts before adding indices. Preserve Unicode, detachment, ordinary defaults and conversion errors.
  Verification: 144 pass after 17 RED and 118 controls. Direct91, Perl6 and book pass. Corrected stale catalog null-width text against the existing substring fixture.
  Commit: `JULIA-STARTUP-READING.2.10.1: clip array and string bounds before addition`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native range errors and empty results.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Interpreter adds before clipping.
  - [x] **FIX** — Check drop count and clip slice widths.
  - [x] **ADDRESSED (verified)** — Native and restored values pass.
  - [x] **NO REGRESSION** — Adjacent helpers and typed input slice pass.
  - [x] **LOCKSTEP** — Handbook, Knowledge and live records.

- ID: `JULIA-STARTUP-READING.2.10.2`
  Status: `deferred`
  Goal: Verify range behavior across Julia carriers and portable examples.
  Dependencies: .2.10.1 and startup .60.2. Resume broader verification after product repairs.
  Acceptance: Run independent helper/receiver native/reconstructed/generated/emitted/CLI controls, including empty and Unicode inputs. Compare supported reference ranges, preserve all earlier numeric findings and update book/Knowledge with canonical public/admission proof before closure.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.11`
  Status: `active`
  Goal: Enforce the documented two-argument input_slice signature before operand effects.
  Dependencies: Startup .3/.4/.5; .1.18 intake; coordinate Dart .2.15 and FUTURE-PARITY-BACKLOG.5.
  Evidence: Original and current controls in `docs/knowledge/julia-input-slice-arity-and-count-boundaries.md`.
  Children: .2.11.1 arity authority and repair; .2.11.2 carrier/public recurrence.
  Acceptance: Preserve input_text() and valid input_slice(start, length); reject malformed positional/keyword/block forms before effects with early structured diagnostics. Do not admit undocumented overloads or copy Perl's late error. Numeric conversion stays .2.9; safe typed integer clipping is separate from .2.10 array/string overflow.
  Verification: .2.11.1 passes focused checks.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.11.1`
  Status: `done`
  Activation commit: `9f7fec59e594305e29d0e5f03aa5d2884393bc3a`.
  Verification tier: `focused`
  Focused checks: Native/restored arity, effect order, receiver/block, typed-source and cursor suites, Perl reference and book.
  Canonical trigger: Carrier closeout .2.11.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Enforce two positional arguments and function-only syntax before operand effects. Preserve typed range behavior.
  Verification: 79 pass after 27 RED and 46 controls. Direct139, Perl17 and neutral pass. Baseline verifies the migrated valid reader check.
  Commit: `JULIA-STARTUP-READING.2.11.1: enforce the input_slice signature`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native malformed calls accept or evaluate operands.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Interpreter defaults or ignores malformed counts.
  - [x] **FIX** — Shared compile/runtime signature check.
  - [x] **ADDRESSED (verified)** — Both carriers and defensive native checks pass.
  - [x] **NO REGRESSION** — Valid values, effect order and cursor checks pass.
  - [x] **LOCKSTEP** — Handbook, Knowledge and live records.

- ID: `JULIA-STARTUP-READING.2.11.2`
  Status: `deferred`
  Goal: Prove input_slice arity through supported carriers and align public teaching.
  Dependencies: .2.11.1. Resume broader verification after product repairs.
  Acceptance: Verify native, reconstructed, generated-plan, fresh emitted and primary CLI positive/negative routes; preserve valid typed clipping and source-location results, run designated canonical public/admission proof and update book/Knowledge. Keep cross-backend count coercion under startup .60.2 rather than choosing a host fallback silently.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.12`
  Status: `active`
  Goal: Reject invalid selected-slot modes before matching.
  Dependencies: Startup .3/.4/.5; .1.19 diagnostic intake.
  Evidence: `docs/knowledge/julia-selected-slot-mode-validation-gap.md`.
  Children: .2.12.1 preflight repair; .2.12.2 direct-dependent/public proof.
  Acceptance: Preserve valid misses, authored slots, rule-local modes and index/cursor precedence. The mode argument belongs to the low-level matcher.
  Verification: Focused .2.12.1, broader .2.12.2 open.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.12.1`
  Status: `done`
  Activation commit: `3ccd69e2bcac12b97c049bb514f4362e34b38866`.
  Dependencies: Startup and .1.19.
  Verification tier: `focused`
  Focused checks: Matcher RED/GREEN, duplicate slots, Julia/LuaJIT cursor, book.
  Canonical trigger: .2.12.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve diagnostics and valid outcomes. Correct the stale cursor test's zero-group expectations.
  Verification: Matcher25 after 4 RED/21 controls. Slot121/cursor104 pass. Four stale zero-group assertions reproduced on clean activation. LuaJIT/book pass.
  Commit: `JULIA-STARTUP-READING.2.12.1: validate selected-slot modes before matching`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Invalid mode silently misses.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Regex ran before mode check.
  - [x] **FIX** — Move the shared validator before matching.
  - [x] **ADDRESSED (verified)** — Both mode errors are deterministic.
  - [x] **NO REGRESSION** — Slot/cursor behavior and offsets pass.
  - [x] **LOCKSTEP** — Book, Knowledge and live records.

- ID: `JULIA-STARTUP-READING.2.12.2`
  Status: `deferred`
  Goal: Verify supported matcher carriers after product repairs.
  Dependencies: .2.12.1 and startup prerequisites.
  Acceptance: Recur direct ordinary/selected agreement, duplicate slots, rule-local seek/consume and generated/emitted carriers. Reconcile the book and run designated canonical proof where required. Preserve global engine/CLI mode removal.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.13`
  Status: `active`
  Goal: Align staged host identities with the neutral patterns.
  Dependencies: Startup .3/.4/.5; .1.21 diagnostic intake.
  Evidence: `docs/knowledge/julia-staged-registry-pattern-boundaries.md`.
  Children: .2.13.1 host repair; .2.13.2 carrier proof; .2.13.3 authored repair.
  Acceptance: Reject malformed identities before dispatch. Preserve valid IDs, defaults, cache identity and frozen authority. MCP .2.4 and progressive .2.5 are separate.
  Verification: Host .2.13.1 and authored .2.13.3 focused. Broader .2.13.2 open.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.13.1`
  Status: `done`
  Activation commit: `0464344d469b8441624773aa269a2af9e80ae765`.
  Dependencies: Startup and .1.21.
  Verification tier: `focused`
  Focused checks: Host identity RED/GREEN, staged Julia/neutral contracts, book.
  Canonical trigger: .2.13.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Validate whole fields and all tops with phase-specific diagnostics.
  Verification: 21 RED/7 controls, then all 519 Julia assertions, neutral contract and book pass.
  Commit: `JULIA-STARTUP-READING.2.13.1: align staged host identity validation`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Invalid fields and rejected valid IDs.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Partial regex checks and unchecked tops.
  - [x] **FIX** — Whole-field matching and all-top validation.
  - [x] **ADDRESSED (verified)** — Correct diagnostics before callbacks.
  - [x] **NO REGRESSION** — Digests, defaults and lookup order pass.
  - [x] **LOCKSTEP** — Book, Knowledge and live records.

- ID: `JULIA-STARTUP-READING.2.13.2`
  Status: `deferred`
  Goal: Verify staged validation across carriers after product repairs.
  Dependencies: .2.13.1 and startup prerequisites.
  Acceptance: Recur registry/cache/current-depth and native/restored/generated/emitted seed rejection before callback with neutral-valid controls. Check peer validators, own proven defects and align the book after canonical proof.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.13.3`
  Status: `done`
  Activation commit: `01ef62e3151c10be4325fda775c1e5e1549b7187`.
  Dependencies: .2.13.1.
  Verification tier: `focused`
  Focused checks: Authored RED/GREEN, Julia/neutral staged contracts, book.
  Canonical trigger: .2.13.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Validate whole literals before marker lowering.
  Verification: 12 RED, then Julia531, neutral and book pass. Replay in the parent card.
  Commit: `JULIA-STARTUP-READING.2.13.3: validate complete authored parse_job identifiers`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Quoted option LF and CRLF compile.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Partial action parser patterns.
  - [x] **FIX** — Match complete compile-time identifiers.
  - [x] **ADDRESSED (verified)** — Six fields reject both suffixes.
  - [x] **NO REGRESSION** — Staged fixtures pass.
  - [x] **LOCKSTEP** — Book, Knowledge and live records.

- ID: `JULIA-STARTUP-READING.2.14`
  Status: `done`
  Goal: Enforce retained staged diagnostic byte ceilings including fallback and exhaustion.
  Dependencies: Startup .3/.4/.5; .1.22 diagnostic intake; coordinate Dart .2.17.1 and ADR0088.
  Evidence: Exact original field in `docs/knowledge/julia-staged-diagnostic-byte-boundaries.md`.
  Children: .2.14.1 shared accounting decision; .2.14.2 implementation; .2.14.3 supported-route/public proof.
  Acceptance: Bound actual retained diagnostics under an explicit accounting unit, preserve caller narrowing and useful governed context, and define behavior when the sentinel cannot fit. Never use a clamped remaining counter as proof of retained size. All source repairs retain startup gates.
  Verification: Native repair and supported carrier proof closed by shared2.17.3; exact canonical receipt required.
  Commit: Shared DART-STARTUP-READING.2.17.3.

- ID: `JULIA-STARTUP-READING.2.14.1`
  Status: `done`
  Goal: Reconcile Julia diagnostic accounting with the shared tiny-ceiling policy.
  Dependencies: Startup prerequisites; Dart .2.17.1 coordinates the shared contract decision.
  Acceptance: Fix the accounting unit and compatible treatment of required sentinel fields, initial tiny positive limits, exhausted cumulative allowance, lineage growth, sidecar copies and diagnostic-node policy. Preserve exact existing evidence; do not create a conflicting backend policy or silently exempt metadata. Route independently confirmed counterpart failures to owners.
  Verification: Fulfilled by shared ownerDART2.17.1.2 at56e4bb3b; ADR0143 covers logical charge, full fallback, tiny/exhausted/lineage/all-policy behavior. Local status is aligned here; no divergent Julia policy.
  Commit: `56e4bb3b5e35f276a13b5df976d599273530365c` (shared decision; local mirror aligned by native2.14.2).

- ID: `JULIA-STARTUP-READING.2.14.2`
  Status: `done`
  Activation: `40cc6c4e174761404a0aaf58c96ae5ca24fe01da`; clean/all11/exact18.
  Verification tier: `focused`
  Focused checks: Both APIs/original11; fit/cumulative/entry/policy/preflight/lineage/non-ASCII; native compatibility, book/integrity.
  Canonical trigger: Full routes/shared2.17.3/Julia2.14.3 after native ports; final push.
  Claim verification: none: Deterministic native bounds/compatibility; no performance/admission claim.
  Goal: Repair Julia fallback and cumulative diagnostic retention under the accepted byte contract.
  Dependencies: .2.14.1 and startup prerequisites.
  Acceptance: Add independent RED/GREEN canonical UTF-8 byte measurements for small/exact/large ceilings, multiple siblings/depths, non-ASCII diagnostics and growing chains. Check the chosen fallback before retention; ensure failure/keep_text/diagnostic_node obey the shared contract without exposing partial ASTs or resetting cumulative limits. Preserve guarded maximum-call admission.
  Evidence: Prepared cancellation/clock probe validation emits over-cap prepare records (cancelled103 under64). Native entry/post64/4096 controls own repair here.
  Verification: PASS frozen53/390 after31 RED/22 controls; native9/255, original11/call13, source/book/integrity. Full proof deferred2.14.3. See julia-staged-diagnostic-hard-caps.
  Commit: This leaf commit.

- ID: `JULIA-STARTUP-READING.2.14.3`
  Status: `done`
  Goal: Close Julia diagnostic budget proof across supported host seeds and carriers.
  Dependencies: .2.14.2 and startup prerequisites.
  Acceptance: Verify native, reconstructed, generated-plan and fresh emitted host seeds with independent retained-byte measurements and unchanged caller AST. Reconcile neutral/reference and existing staged suites, public budget claims and Knowledge; run designated canonical admission/public proof before closure.
  Verification: Shared DART2.17.3 owns native/reconstructed/plan/fresh104 per runtime, independent bytes/fresh state/unchanged inputs; canonical receipt required.
  Commit: Shared DART-STARTUP-READING.2.17.3.

- ID: `JULIA-STARTUP-READING.2.15`
  Status: `pending`
  Goal: Correlate calls with their typed action source.
  Dependencies: Startup .3/.4/.5 and .1.26.
  Evidence: Twelve cases and 92 assertions in `docs/knowledge/julia-semantic-regex-call-source-gap.md`.
  Children: .1 repair and .2 carrier/public proof.
  Acceptance: Preserve nested call order, exact byte/scalar source and frozen fixtures while excluding unrelated text.
  Verification: `pending` repair.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.15.1`
  Status: `pending`
  Goal: Repair Julia semantic call and binding source correlation.
  Dependencies: Startup prerequisites and .1.26 committed.
  Acceptance: Exact RHS byte/scalar spans across matcher, string and comment decoys. Preserve nested/repeated calls, function and edge ownership and the ordinary /trim(x)/ control.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.15.2`
  Status: `pending`
  Goal: Recur exact semantic source evidence through supported Julia carriers and transport.
  Dependencies: .2.15.1 and startup prerequisites.
  Acceptance: Prove typed/raw-neutral, reconstructed/generated, source ceilings and MCP with authored bytes. Census counterparts, coordinate Dart .2.20/startup .67 and run canonical public proof.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.16`
  Status: `active`
  Goal: Correlate public structural slots with typed compiled occurrences.
  Dependencies: Startup .3/.4/.5 and .1.28.
  Evidence: `docs/knowledge/julia-semantic-static-correlation-gaps.md`.
  Children: .1 static, .2 carriers, .3 same-line, .4 observed IDs, .5 slot shapes, .6 action shapes, .7 lifecycle shapes, .8 peers, .9 AND misses, .10 repeated Perl LX, .11 child returns.
  Acceptance: Preserve authored source, runtime indices and public record identities.
  Verification: Focused proof in .2.2. Canonical .2 and lifecycle .10/.11 remain.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.16.1`
  Status: `done`
  Activation commit: `ba668591e903ad5d239b4dd541764b57d99b90d5`.
  Verification tier: `focused`
  Focused checks: Static graph, public queries, runtime controls, neutral and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve ordinary, reordered, duplicate and self-indexed occurrences and sources.
  Verification: 10 RED/50 controls; 106 new and 1633 direct Julia assertions. Exact frozen responses and book.
  Commit: `JULIA-STARTUP-READING.2.16.1: correlate mixed structural regex slots`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Mixed source rejects or links the wrong slots.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Filtered order used as compiled identity.
  - [x] **FIX** — Correlate typed occurrences and resolve public IDs.
  - [x] **ADDRESSED (verified)** — Source and selector assertions pass.
  - [x] **NO REGRESSION** — Native results and frozen responses pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.2`
  Status: `deferred`
  Goal: Close mixed-slot and peer carrier verification with canonical CI.
  Dependencies: .2.16.1/.3-.9, .2.1/.2.2 and a reserved host window.
  Acceptance: Exact staged CI receipt; close .8/.9 after proof.
  Verification: Prior gate stopped during doctrine checks before PGEN's heavy phases. Receipt pending.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.16.2.1`
  Status: `done`
  Goal: Parse named matchers after Julia and Dart blocks.
  Activation commit: `3bd54fbb760071c3f25129c92dea8c9e736e87c6`.
  Verification tier: `focused`
  Focused checks: Native, semantic, named diagnostics, analysis and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Verification: Three parser RED per backend. Julia 676, Dart 129, neutral and eight book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.2.1: parse named matchers after blocks`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Block plus named matcher becomes one invalid name.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Loose parser pattern consumes the block.
  - [x] **FIX** — Recognize body members before invalid-name fallback.
  - [x] **ADDRESSED (verified)** — Native and query source agree.
  - [x] **NO REGRESSION** — Marker names and invalid diagnostics pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated. Julia named queries remain .2.18.1-owned.

- ID: `JULIA-STARTUP-READING.2.16.2.2`
  Status: `done`
  Goal: Verify mixed slots through Julia carriers and MCP.
  Activation commit: `07a724ee72eb077128f5c9861c05b1c3d9d13340`.
  Verification tier: `focused`
  Focused checks: Julia/MCP, peer suites, neutral and book.
  Canonical trigger: .2.16.2 after PGEN host release.
  Claim verification: none: Exact behavior assertions.
  Verification: 31 carrier checks within 548 Julia assertions. Peers, neutral and book pass.
  Commit: `JULIA-STARTUP-READING.2.16.2.2: exercise mixed matcher carrier routes`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Raw and public matcher positions differ.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The filtered matcher consumes a compiled position.
  - [x] **FIX** — Add exact carrier and transport controls.
  - [x] **ADDRESSED (verified)** — Source, shape and MCP replies agree.
  - [x] **NO REGRESSION** — Peers and frozen responses pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.3`
  Status: `done`
  Activation commit: `532f178110fa8ef75612700f015356258784e064`.
  Dependencies: .2.16.1.
  Verification tier: `focused`
  Focused checks: Native source retention, graph, queries, observation, neutral and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Exact token spans and parent ownership for same-line regexes.
  Verification: 22 RED/30 controls, then 113 new and 2104 direct Julia assertions.
  Commit: `JULIA-STARTUP-READING.2.16.3: preserve same-line structural regex slots`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Same-line regex records and endpoints disappear.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static scans keep one matcher per line.
  - [x] **FIX** — Retain parser coordinates and typed compiled occurrences.
  - [x] **ADDRESSED (verified)** — Slots and token ranges agree.
  - [x] **NO REGRESSION** — Native parser and frozen query fixtures pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.4`
  Status: `done`
  Activation commit: `d9e2218d9beb253a0bd4b10b974b6feae42e1c44`.
  Dependencies: .2.16.1.
  Verification tier: `focused`
  Focused checks: Native observation, static graphs, neutral and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Genuine mixed-slot events produce exact evidence.
  Verification: 6 RED/25 controls; 47 new and 699 direct Julia assertions. Frozen digest and book.
  Commit: `JULIA-STARTUP-READING.2.16.4: resolve observed compiled regex slots`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native slots reject or acquire another slot's evidence.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Observation uses public order as a compiled index.
  - [x] **FIX** — Retain and reuse immutable compiled-index associations.
  - [x] **ADDRESSED (verified)** — Observed IDs and source spans are exact.
  - [x] **NO REGRESSION** — Native event shape and frozen response pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.5`
  Status: `done`
  Activation commit: `84f4f53439644c501bd2930a6a36f8351236002d`.
  Dependencies: .2.16.4.
  Verification tier: `focused`
  Focused checks: Slot shapes, static graph, frozen query, neutral and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve agreed shapes and exact evidence.
  Verification: 8 RED/72 controls. 80 new and 746 direct Julia assertions pass.
  Commit: `JULIA-STARTUP-READING.2.16.5: report supported observed slot shapes`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Identical events select incompatible shapes.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Observation uses the first edge.
  - [x] **FIX** — Reuse the common-shape helper across compatible edges.
  - [x] **ADDRESSED (verified)** — Conflicts return unknown with exact evidence.
  - [x] **NO REGRESSION** — Agreed shapes and frozen responses pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.6`
  Status: `done`
  Activation commit: `d428b3d73c547125a6c861be391792876364d4d8`.
  Dependencies: .2.16.5.
  Verification tier: `focused`
  Focused checks: Native rule results, static/observed shapes, frozen queries, neutral and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Derive action result shapes across alternatives.
  Verification: 18 RED/55 controls; 73 new and 2120 direct Julia assertions. Lifecycle audit routes to .7.
  Commit: `JULIA-STARTUP-READING.2.16.6: infer rule shapes across action branches`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Rule evidence claims the first action shape.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static rule shape discards alternatives.
  - [x] **FIX** — Reuse conservative agreement across action branches.
  - [x] **ADDRESSED (verified)** — Scalar and repetition evidence is sound.
  - [x] **NO REGRESSION** — Native results, frozen responses and E control pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.7`
  Status: `done`
  Activation commit: `4ae6dd9cdf57f3cd15ba3d01ee8231f327dd265b`.
  Dependencies: .2.16.6.
  Verification tier: `focused`
  Focused checks: Native lifecycle results, static defaults, frozen queries, neutral and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Separate observed result evidence from static default shapes.
  Verification: 4 RED. 48 new and 1953 direct Julia assertions. Frozen graph stays exact.
  Commit: `JULIA-STARTUP-READING.2.16.7: reconcile observed lifecycle result shapes`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Early returns inherit the default shape.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Observation copies one static fact.
  - [x] **FIX** — Compare compatible lifecycle and action shapes.
  - [x] **ADDRESSED (verified)** — Ambiguous results report unknown.
  - [x] **NO REGRESSION** — Native outcomes and frozen responses pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8`
  Status: `active`
  Goal: Restore cross-backend parity for conservative semantic shapes.
  Dependencies: .2.16.7.
  Children: .1/.2 Perl shapes, .3 Lua, .4 Rust, .5 Dart, .6 Perl direct edges, .7-.9 Perl slot projection.
  Acceptance: Reconcile peer shapes against direct results and typed observations.
  Verification: Focused children and .2.16.2.2 pass. Canonical .2 pending.

- ID: `JULIA-STARTUP-READING.2.16.8.1`
  Status: `done`
  Goal: Derive Perl's default result shape from all action branches.
  Dependencies: .2.16.7.
  Activation commit: `774da8c6df3762a3d546e6c2e8d799a06089e99c`.
  Verification tier: `focused`
  Focused checks: LinkedSpec::Get values/cursors, Perl queries, frozen responses and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve homogeneous shapes, repetition arrays and declared E defaults.
  Verification: 9 RED/16 controls, 25 repaired assertions, 123 focused groups and 16 book assertions. Neutral contract passes.
  Commit: `JULIA-STARTUP-READING.2.16.8.1: reconcile Perl default action shapes`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — A string default masks a numeric or unknown action.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static inference keeps the first known edge.
  - [x] **FIX** — Retain a common descriptor or unknown.
  - [x] **ADDRESSED (verified)** — Mixed choice and repetition shapes agree with branch evidence.
  - [x] **NO REGRESSION** — Native results, homogeneous paths, E defaults and frozen queries pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.2`
  Status: `done`
  Goal: Compare Perl observed slot and final shapes against compatible exits.
  Dependencies: .8.1.
  Activation commit: `35abe74d5402030185fcc5a47f08d4055ceb4f0a`.
  Verification tier: `focused`
  Focused checks: LinkedSpec::Get, typed events, frozen queries and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Verification: 16 RED, 31 controls, 47 repaired assertions, 125 groups and book PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.2: reconcile Perl observed result shapes`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Early, missed and shared-slot results misreport shapes.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Observation copies one descriptor.
  - [x] **FIX** — Compare compatible evidence and require the minimum slots.
  - [x] **ADDRESSED (verified)** — Uncertain results report unknown.
  - [x] **NO REGRESSION** — Native results, E and frozen queries pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.3`
  Status: `active`
  Goal: Reconcile Lua static and observed shape evidence on both hosts.
  Dependencies: .8.1/.2.
  Children: .3.1 static defaults, .3.2 observed shapes, .3.3-.3.5 observed slot identity.
  Verification: All implementation children pass focused checks on both Lua hosts. Broader proof belongs to .2.16.2.

- ID: `JULIA-STARTUP-READING.2.16.8.3.1`
  Status: `done`
  Goal: Derive Lua rule defaults from agreement across edge shapes.
  Dependencies: .8.1/.2.
  Activation commit: `5d61bc44bcc4ad2788220d7aa5ac6c4b9c59d443`.
  Verification tier: `focused`
  Focused checks: Native values, public rule queries, frozen responses and book on both hosts.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve exact homogeneous descriptors, repetition arrays and known E defaults.
  Verification: Per host, 5 RED/31 controls, 36 corrected assertions, 2,016 focused assertions and 4 book assertions. Neutral contract and rendered book pass.
  Commit: `JULIA-STARTUP-READING.2.16.8.3.1: reconcile Lua default action shapes`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Lua advertises string for a choice that can return a number.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static rule projection takes the first known edge shape.
  - [x] **FIX** — Compare complete edge descriptors before wrapping repetition.
  - [x] **ADDRESSED (verified)** — Mixed, unknown and nested cases use conservative defaults.
  - [x] **NO REGRESSION** — Native outcomes, known E and frozen responses pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.3.2`
  Status: `done`
  Goal: Reconcile Lua observed slot and final shapes with compatible execution paths.
  Dependencies: .3.1.
  Activation commit: `2562f780df5a318c63d6d0e76ba8620917fddd86`.
  Verification tier: `focused`
  Focused checks: Native observations, public queries, frozen responses and book on both hosts.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Complete typed observations retain exact slot identity and report unknown for unresolved result alternatives.
  Verification: Per host, 15 RED/74 controls, 89 corrected assertions, 2,184 focused assertions and 4 book assertions. Neutral contract and rendered book pass.
  Commit: `JULIA-STARTUP-READING.2.16.8.3.2: reconcile Lua observed result shapes`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Early returns and misses inherit an incompatible default.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Observation copies one edge and entry descriptor.
  - [x] **FIX** — Compare compatible returns and check minimum entry evidence.
  - [x] **ADDRESSED (verified)** — Ambiguous results and shared slots report unknown.
  - [x] **NO REGRESSION** — Native results, complete repeats and frozen responses pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated. Topology repairs have separate owners.

- ID: `JULIA-STARTUP-READING.2.16.8.3.3`
  Status: `done`
  Goal: Accept Lua native direct-edge slot events.
  Dependencies: .3.2. Before .2.16.2.
  Evidence: `Top -> Child` on x returns 7 and emits Child[0]; the indexed-only lookup rejects it on both hosts.
  Activation commit: `10cd13ba472d600ba777c3b510be2cb9a3fe7796`.
  Verification tier: `focused`
  Focused checks: Native slot identities, compatible shapes, public and frozen queries, book on both hosts.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Observe the resolved direct slot, preserve authored graph, and reject siblings and unrelated owners.
  Verification: Per host, 2 RED/32 controls, 39 corrected assertions, 2,224 focused assertions and 6 book assertions. Neutral contract and rendered book pass.
  Commit: `JULIA-STARTUP-READING.2.16.8.3.3: admit Lua direct slot observations`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native direct slot events fail observation.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Only indexed relations supplied slot evidence.
  - [x] **FIX** — Freeze compiled direct slot bindings alongside the public graph.
  - [x] **ADDRESSED (verified)** — Direct slots derive exact source and compatible shapes.
  - [x] **NO REGRESSION** — Foreign slots reject and frozen queries pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.3.4`
  Status: `done`
  Goal: Correlate Lua compiled positions across filtered slots.
  Dependencies: .3.3. Before .2.16.2.
  Evidence: Native Child[1] for y and Child[2] for z both return 7 but are rejected. A synthetic Child[0] is accepted as y by the same wrong lookup.
  Activation commit: `bec27ea34d1e57f5b2f80c890dd04564a68208fd`.
  Verification tier: `focused`
  Focused checks: Native slot observations, source and shape queries, wrong-slot rejection and book on both hosts.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Observe compiled retained slots at their public records and reject attempts to use filtered ordinals.
  Verification: Per host, 4 RED/18 controls, 38 corrected assertions, 2,262 focused assertions and 7 book assertions. Neutral contract and rendered book pass.
  Commit: `JULIA-STARTUP-READING.2.16.8.3.4: correlate compiled Lua slot observations`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native slots reject and wrong ordinals borrow sources.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Observation uses public slot order.
  - [x] **FIX** — Retain and use the exact compiled-position lookup.
  - [x] **ADDRESSED (verified)** — Filtered positions cannot bind to surviving records.
  - [x] **NO REGRESSION** — Native values, direct edges and frozen responses pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.3.5`
  Status: `done`
  Goal: Admit genuine Lua structural slot events.
  Dependencies: .3.4. Before .2.16.2.
  Evidence: Regex-only and sparse AND, regex-only choice, and indexed child entry emit structural slots. A missed AND can incorrectly report its exit shape without either required match.
  Activation commit: `edb1b22b3bfc052a67b582fe89a60406ca2befe2`.
  Verification tier: `focused`
  Focused checks: Native structural events, inactive-slot rejection, partial groups, frozen responses and book on both hosts.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Structural events bind only to exact eligible self slots. Incomplete groups report conservative final shapes.
  Verification: Per host, 12 RED/54 controls, 128 added assertions, 2,525 focused assertions and 9 book assertions. Neutral contract and rendered book pass.
  Commit: `JULIA-STARTUP-READING.2.16.8.3.5: observe eligible Lua structural slots`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Structural events reject and misses inherit an exit shape.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Only action-edge selections and counts were considered.
  - [x] **FIX** — Reuse ordered steps and freeze eligible structural slots.
  - [x] **ADDRESSED (verified)** — Exact slot sources and conservative final shapes follow native paths.
  - [x] **NO REGRESSION** — Inactive slots reject and frozen queries pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.4`
  Status: `active`
  Goal: Recur and repair Rust default/observed shape gaps.
  Dependencies: .8.1/.2.
  Children: .4.1 static defaults, .4.2 observed shapes, .4.3-.4.7 slot correlation and selectors.
  Verification: All children pass focused checks. Canonical verification remains .2.16.2.

- ID: `JULIA-STARTUP-READING.2.16.8.4.1`
  Status: `done`
  Goal: Derive Rust rule defaults across compatible action branches.
  Dependencies: .8.1/.2.
  Activation commit: `12bf5a63dd4884c06a2bbed0a8b7bc93efcaf944`.
  Verification tier: `focused`
  Focused checks: Native results, public static queries, frozen responses and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve common descriptors, repetition arrays and known E defaults.
  Verification: Five incorrect shape cases and four controls. All nine native results pass before and after repair. Eleven focused tests, neutral contract and five book assertions pass.
  Commit: `JULIA-STARTUP-READING.2.16.8.4.1: reconcile Rust default action shapes`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Rust reports the first action's shape for mixed choices.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static inference skips alternative edge shapes.
  - [x] **FIX** — Compare complete descriptors across edges.
  - [x] **ADDRESSED (verified)** — Unknown, divergent, nested and repeating cases agree.
  - [x] **NO REGRESSION** — Native results, E defaults and frozen responses pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.4.2`
  Status: `done`
  Goal: Reconcile Rust execution shapes with compatible native actions and lifecycle exits.
  Dependencies: .4.1.
  Activation commit: `63d6625106f49bc4dc1fa8297f0ecf23af4a8ac7`.
  Verification tier: `focused`
  Focused checks: Native observations, public queries, frozen responses and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve compatible slot shapes, conservative final evidence and complete repetition defaults.
  Verification: 15 RED/22 control shapes across 13 native cases. Four focused tests, neutral contract and four book assertions pass.
  Commit: `JULIA-STARTUP-READING.2.16.8.4.2: reconcile Rust observed result shapes`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Early returns and misses inherit incompatible defaults.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Observation copies the first edge and static entry shape.
  - [x] **FIX** — Compare compatible returns and require minimum entry evidence.
  - [x] **ADDRESSED (verified)** — Ambiguous slot and result shapes report unknown.
  - [x] **NO REGRESSION** — Native results, complete repeats and frozen responses pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated. Topology repairs have owners.

- ID: `JULIA-STARTUP-READING.2.16.8.4.3`
  Status: `done`
  Goal: Restore Rust static and observed correlation across filtered matchers.
  Dependencies: .4.2. Before .2.16.2.
  Activation commit: `13627299303045f2bb4f9963a48e3c75c2c1602b`.
  Verification tier: `focused`
  Focused checks: Native slots, exact static and runtime queries, and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve dense public order and prove static and observed slots against compiled positions.
  Verification: Baseline construction RED after native controls. Three native route cases, five focused tests, neutral contract and five book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.4.3: correlate filtered Rust matcher positions`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native parser returns 7 but static construction fails after a filtered matcher.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static correlation uses dense public order to read compiled positions.
  - [x] **FIX** — Retain exact compiled declaration indices for published slots.
  - [x] **ADDRESSED (verified)** — Indexed edges and observations agree on `/y/` and `/z/`.
  - [x] **NO REGRESSION** — Reject hidden and wrong positions. Frozen models and digest pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated. .4.6 owns grouped declarations.

- ID: `JULIA-STARTUP-READING.2.16.8.4.4`
  Status: `done`
  Goal: Admit Rust direct-edge slot events through exact compiled evidence.
  Dependencies: .4.3. Before .2.16.2.
  Activation commit: `9f4edcb611a9eabf371cbcd5414d204460f1bd8c`.
  Verification tier: `focused`
  Focused checks: Native direct and indexed events, frozen queries and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve direct dispatch queries and admit only the exact compiled slot.
  Verification: Baseline observation RED. Five focused tests, neutral contract and seven book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.4.4: admit exact Rust direct slot observations`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native direct action emits Child[0]; observed index rejects it.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Observation uses indexed relations alone.
  - [x] **FIX** — Retain exact direct action slot evidence privately.
  - [x] **ADDRESSED (verified)** — Both anchored and edge-only direct observations pass.
  - [x] **NO REGRESSION** — Static dispatch, misses and wrong-slot rejection pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated. .4.7 owns named selectors.

- ID: `JULIA-STARTUP-READING.2.16.8.4.5`
  Status: `done`
  Goal: Admit genuine Rust structural slot observations.
  Dependencies: .4.4. Before .2.16.2.
  Activation commit: `a4e19501af81481b510d7004d319d3d1b017baa6`.
  Verification tier: `focused`
  Focused checks: Native structural events, frozen graph and query, book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Observe eligible structure, preserve exact slot source, and keep partial results conservative.
  Verification: Eight RED and one control. Eight focused tests, neutral contract and twelve book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.4.5: observe eligible Rust structural slots`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native structural events fail derivation. An empty miss inherits E shape.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Only selectors contribute topology; minimum counts ignore ordered groups.
  - [x] **FIX** — Retain eligible own slots and native ordered step counts.
  - [x] **ADDRESSED (verified)** — Sources, sparse actions, indexed entry and partial groups agree.
  - [x] **NO REGRESSION** — Foreign and inactive selection rejection, direct edges and frozen responses pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.4.6`
  Status: `done`
  Goal: Project each Rust regex declaration on shared physical lines.
  Dependencies: .4.5. Before .2.16.2.
  Activation commit: `fc7684991ac5b0565fca37bdaeeee1090f3fa08d`.
  Verification tier: `focused`
  Focused checks: Native declarations, compiled slots, frozen queries, parser and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve positional ownership and exact per-declaration excerpts and spans.
  Verification: Five RED groups; six repaired cases, fourteen focused tests, neutral contract and eight book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.4.6: project grouped Rust regex declarations`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native selects the second matcher while the index omits it.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static scanning takes only the first regex on the line.
  - [x] **FIX** — Capture authored regex ranges and match compiled occurrences in order.
  - [x] **ADDRESSED (verified)** — Grouped, duplicate, Unicode and filtered slots cite their own ranges.
  - [x] **NO REGRESSION** — Native results, single-member graphs and frozen responses pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.4.7`
  Status: `done`
  Goal: Project Rust's typed named action selectors and exact resolved slots.
  Dependencies: .4.6. Before .2.16.2. Coordinate startup .70.1.
  Activation commit: `4c3030890978c824fa304590637dcfcc1be6dfe7`.
  Verification tier: `focused`
  Focused checks: Native named targets, static and observed queries, frozen responses and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve selector form and exact resolved slot across source layout and declaration order.
  Verification: Five RED and one numeric control. Ten focused tests, neutral contract and twelve book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.4.7: correlate Rust named selectors`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Named targets appear direct and reject their native events.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static edge projection scans numeric text for selector authority.
  - [x] **FIX** — Use the compiled selector kind and exact resolved slot.
  - [x] **ADDRESSED (verified)** — Named, reordered, grouped and self selectors retain source and relations.
  - [x] **NO REGRESSION** — Numeric, direct and frozen responses pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated. Startup .70.1 remains open for its wider cases.

- ID: `JULIA-STARTUP-READING.2.16.8.5`
  Status: `active`
  Goal: Repair reproduced Dart semantic shape and slot evidence gaps.
  Dependencies: .8.1/.2.
  Children: .5.1 static, .5.2 observed shapes, .5.3 named, .5.4 filtered, .5.5 direct, .5.6 structural, .5.7 grouped.
  Verification: All seven implementation leaves pass focused checks. Carrier proof belongs to .2.16.2.

- ID: `JULIA-STARTUP-READING.2.16.8.5.1`
  Status: `done`
  Goal: Compare compatible Dart default action shapes.
  Activation commit: `91d7bbb7ceb0a091fb1d8fff69094072037251c2`.
  Verification tier: `focused`
  Focused checks: Native Dart values, static/runtime fixtures, analysis and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve complete agreeing descriptors, repetition arrays and known E defaults.
  Verification: Five RED and four controls. Eleven focused tests, neutral contract and five book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.5.1: reconcile Dart default action shapes`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Mixed Dart choices report the first action shape.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static rule inference selects one known edge.
  - [x] **FIX** — Reuse complete descriptor comparison across edges.
  - [x] **ADDRESSED (verified)** — Mixed, unknown and nested cases use conservative defaults.
  - [x] **NO REGRESSION** — Native outcomes, repetition, E and frozen models pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated. Topology defects have separate owners.

- ID: `JULIA-STARTUP-READING.2.16.8.5.2`
  Status: `done`
  Goal: Reconcile Dart observed result and shared-slot shapes after .5.1.
  Activation commit: `de7ce0bdd2b1109cd53b6fd5d9da540e1ecad877`.
  Verification tier: `focused`
  Focused checks: Native observations, frozen queries, analysis and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve compatible slot shapes and conservative final shapes after early exits or misses.
  Verification: 17 RED/23 controls in fourteen native cases. Twelve focused tests, neutral contract and five book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.5.2: reconcile Dart observed result shapes`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Early returns, misses and shared slots report incompatible shapes.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Observation copies the first edge and static default.
  - [x] **FIX** — Compare compatible returns and require minimum entry evidence.
  - [x] **ADDRESSED (verified)** — Ambiguous paths and incomplete repeats report unknown.
  - [x] **NO REGRESSION** — Native results, complete repeats and frozen digest pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.5.3`
  Status: `done`
  Goal: Restore Dart named selector construction after .5.2. Coordinate DART .2.22 and startup .70.
  Activation commit: `5375c7848af09d3f506e29f84e9326f774d24686`.
  Verification tier: `focused`
  Focused checks: Native selectors and queries, named validation, analysis and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve authored selector form and exact resolved slot across static and observed queries.
  Verification: Five RED and one numeric control. 89 focused tests, neutral contract and six book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.5.3: correlate Dart named selectors`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Named edges reject construction or appear direct.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static correlation retains numeric indices alone.
  - [x] **FIX** — Compare typed authored selectors and use the exact compiled slot.
  - [x] **ADDRESSED (verified)** — Named, reordered, grouped and self selectors retain evidence.
  - [x] **NO REGRESSION** — Numeric, lexical and validation controls pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.5.4`
  Status: `done`
  Goal: Correlate filtered Dart compiled slots after .5.3.
  Activation commit: `a91227a54cd2878a187b4479fa88c74819aba51c`.
  Verification tier: `focused`
  Focused checks: Native selector capture, static and runtime queries, analysis and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Verification: Three RED. 92 tests, neutral contract and six book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.5.4: correlate filtered Dart matcher positions`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native selection succeeds and static construction fails.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static filtering loses compiled positions.
  - [x] **FIX** — Join compiled lines before mapping to the dense public slots.
  - [x] **ADDRESSED (verified)** — Numeric and named queries cite exact slot sources.
  - [x] **NO REGRESSION** — Dispatch, forged-event rejection and digest pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.5.5`
  Status: `done`
  Goal: Admit Dart direct events.
  Activation commit: `efa9856bb51d3e98aa148772aee2cec1413925dc`.
  Verification tier: `focused`
  Focused checks: Native/semantic tests, analysis and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Verification: Three RED and one control. 46 tests, neutral contract and seven book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.5.5: admit Dart direct slot observations`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native direct events reject or lose shape evidence.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Derivation requires an indexed relation.
  - [x] **FIX** — Retain exact compiled edge-to-slot evidence.
  - [x] **ADDRESSED (verified)** — Direct and shared slots derive exact facts.
  - [x] **NO REGRESSION** — Dispatch, miss, forgery and digest pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.5.6`
  Status: `done`
  Goal: Observe Dart structural slots.
  Activation commit: `570c0af61b5131a6c55e99984582f3f52bf8fed4`.
  Verification tier: `focused`
  Focused checks: Native AND and semantic suites, analysis and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Verification: 12 RED, one control. 92 tests, neutral contract and 12 book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.5.6: observe eligible Dart structural slots`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native slots reject and incomplete groups report E shape.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Derivation lacks native structural steps.
  - [x] **FIX** — Retain eligible slots and native event counts per group.
  - [x] **ADDRESSED (verified)** — Source, repetition and partial shapes agree.
  - [x] **NO REGRESSION** — Native, forged-slot and digest checks pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.5.7`
  Status: `done`
  Goal: Preserve grouped Dart matchers.
  Activation commit: `7d0aacd704363eff3c15088b7363a2071d5d4a5b`.
  Verification tier: `focused`
  Focused checks: Native, source, parser and query suites, analysis and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Verification: Seven RED, eight repaired cases, 104 tests, neutral and eight book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.5.7: project grouped Dart matcher sources`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native matcher is absent from the public graph.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static scanning keeps one matcher per line.
  - [x] **FIX** — Join parser columns to compiled occurrences.
  - [x] **ADDRESSED (verified)** — Grouped, Unicode and filtered spans agree.
  - [x] **NO REGRESSION** — Native results, singleton excerpts and digests pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.6`
  Status: `done`
  Goal: Accept genuine Perl direct-edge slot events without losing topology validation.
  Dependencies: .8.2. Repair before .2.16.2.
  Evidence: docs/knowledge/perl-semantic-runtime-observation.md.
  Activation commit: `b3f94fcd979c4b7527d3bc47720ad74389d5ee85`.
  Verification tier: `focused`
  Focused checks: LinkedSpec::Get, emitted source, static and runtime queries, book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Verification: 2 RED/21 controls, 27 repaired assertions, 131 focused groups and 7 book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.6: admit exact Perl direct slot observations`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Genuine direct-edge events are rejected.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Only indexed relations grant authority.
  - [x] **FIX** — Retain compiler-resolved direct slot evidence.
  - [x] **ADDRESSED (verified)** — Native and emitted events derive exact facts.
  - [x] **NO REGRESSION** — Static queries and unrelated-slot rejection pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.7`
  Status: `done`
  Goal: Project Perl's named regex slots and authored selectors.
  Dependencies: .8.6. Repair before .2.16.2.
  Evidence: docs/knowledge/perl-semantic-runtime-observation.md.
  Activation commit: `9c9ffbe8547f1ef8ee1a457e1543403ddebde696`.
  Verification tier: `focused`
  Focused checks: LinkedSpec::Get, static and runtime named queries, frozen responses and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Verification: 20 RED/8 controls, 36 corrected assertions, 133 groups and 11 book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.7: project Perl named regex selections`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Named slots vanish from the Perl graph.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static scanning misses named syntax.
  - [x] **FIX** — Retain named declarations and use resolved ordinals.
  - [x] **ADDRESSED (verified)** — Queries and events identify exact named source.
  - [x] **NO REGRESSION** — Native results, numeric selectors and frozen responses pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.8`
  Status: `done`
  Goal: Correlate Perl compiled slots after filtering cross-rule parent matchers.
  Dependencies: .8.6/.7. Repair before .2.16.2.
  Evidence: docs/knowledge/perl-semantic-runtime-observation.md.
  Activation commit: `adbc5934bbe772bf8e67a9e175e469b356df8e41`.
  Verification tier: `focused`
  Focused checks: LinkedSpec::Get, compiled-slot topology, frozen queries and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Verification: 6 RED/10 controls, 20 repaired assertions, 133 groups and 9 book assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.8: correlate filtered Perl regex slots`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Filtered matchers shift public slot IDs.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static and observed relations use raw indices.
  - [x] **FIX** — Retain and map the compiler's exact slot ordinal.
  - [x] **ADDRESSED (verified)** — Retained source matches the native selection.
  - [x] **NO REGRESSION** — Native results, frozen queries and topology checks pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.8.9`
  Status: `done`
  Goal: Project separate Perl regex slots authored on the same line.
  Dependencies: .8.7/.8. Repair before .2.16.2.
  Evidence: docs/knowledge/perl-semantic-runtime-observation.md.
  Activation commit: `b75a9f3a51b13f11a8edb165ce4a7ccf977a5a93`.
  Verification tier: `focused`
  Focused checks: LinkedSpec::Get, exact token ranges, Perl queries, slot identity and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Verification: 12 RED/12 controls, 30 corrected assertions, 147 groups and 10 book/bootstrap assertions PASS.
  Commit: `JULIA-STARTUP-READING.2.16.8.9: retain Perl regex slots on shared lines`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Same-line declarations lose slot records.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static scanning takes one matcher per member.
  - [x] **FIX** — Retain bootstrap token positions and apply slot filtering per token.
  - [x] **ADDRESSED (verified)** — Observations resolve exact separate ranges.
  - [x] **NO REGRESSION** — Native results, frozen queries and prior excerpts pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.9`
  Status: `active`
  Goal: Reconcile non-repeating AND miss lifecycle behavior across runtimes.
  Dependencies: .2.16.7 and the Perl handler contract.
  Children: .1/.2/.5/.6 action misses, .3/.7-.9 regex-only misses, .4 Perl LX.
  Acceptance: Prove LX/E reachability and cursor behavior through normal routes.
  Verification: .1-.9 focused. Independent proof belongs to .2.16.2.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.16.9.1`
  Status: `done`
  Activation commit: `a5ec72a8cefc2f8e050cdb43b73012615208c6f3`.
  Verification tier: `focused`
  Focused checks: Native/generated required slots, cursor, reference and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Acceptance: Preserve explicit returns, cursor and native/generated results.
  Verification: 12 RED/18 controls. 30 new and 129 direct Julia assertions.
  Commit: `JULIA-STARTUP-READING.2.16.9.1: finish AND action misses at LX`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — A required-slot miss returns E's value.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Direct action miss reaches E after LX.
  - [x] **FIX** — End the miss after LX unless that hook already returned.
  - [x] **ADDRESSED (verified)** — Native/generated preserve the miss and cursor.
  - [x] **NO REGRESSION** — Explicit action/LX and repetition E pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.9.2`
  Status: `done`
  Activation commit: `14f1a9de7a42fc8b3f0eb82257febe1e8d48b9dc`.
  Verification tier: `focused`
  Focused checks: Native/generated on both Lua hosts, neutral and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Dependencies: .2.16.9.1.
  Acceptance: Prove the same required-slot and lifecycle cases.
  Verification: Both hosts pass 138 after 12 RED each. Dart/Rust owners .5/.6.
  Commit: `JULIA-STARTUP-READING.2.16.9.2: finish Lua AND action misses at LX`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Both Lua hosts promote misses with E.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Unsuccessful required attempts reach E.
  - [x] **FIX** — End the miss at LX in the shared interpreter.
  - [x] **ADDRESSED (verified)** — Native/generated preserve miss and cursor.
  - [x] **NO REGRESSION** — Explicit action/LX and repetition E pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.9.3`
  Status: `done`
  Activation commit: `078e77022ce3f542ceb22fd4979d17dd37f7b963`.
  Verification tier: `focused`
  Focused checks: Native/generated structural misses, cursor, reference and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Goal: End Julia regex-only AND misses at LX.
  Dependencies: .2.16.9.1.
  Acceptance: Preserve cursor and explicit LX, completed and coordinator results.
  Findings: Siblings .7-.9 own peer misses. SESSION-STARTUP-READING.27.1 owns completed-result drift and .14.2 owns Perl's cross-parser result-slot leak.
  Verification: 12 RED/152 passing at preimage. 164 focused assertions pass.
  Commit: `JULIA-STARTUP-READING.2.16.9.3: finish Julia regex-only AND misses at LX`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — A regex-only AND miss returns E's value.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Only the action branch stopped after LX.
  - [x] **FIX** — Retain the local miss when structural regexes are required.
  - [x] **ADDRESSED (verified)** — Both paths keep the miss and cursor.
  - [x] **NO REGRESSION** — Explicit LX and completed/coordinator E pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.9.4`
  Status: `done`
  Activation commit: `04846e7e6fd6c063e127110b2e3244926dc7150a`.
  Verification tier: `focused`
  Focused checks: Native/emitted misses and hook events, slot identity, repeat bounds and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Dependencies: .2.16.9.1.
  Acceptance: Keep the miss and eliminate its false slot-identity error.
  Findings: Repeated AND LX omission belongs to .2.16.10.
  Verification: 4 RED across live/emitted. Four focused files pass.
  Commit: `JULIA-STARTUP-READING.2.16.9.4: finish Perl AND misses after a non-returning LX`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — An ordinary LX miss reports lost slot identity.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The emitted handler checks a missing match after LX.
  - [x] **FIX** — Emit the normal failure return after a falling-through hook.
  - [x] **ADDRESSED (verified)** — Live and emitted keep the miss, hook and cursor.
  - [x] **NO REGRESSION** — Actual corrupt slots, explicit LX and repetition controls pass.
  - [x] **LOCKSTEP** — Book, formal grammar and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.9.5`
  Status: `done`
  Activation commit: `e9fadb8db2c62230fc779a70c7c87d1b0a32f88a`.
  Verification tier: `focused`
  Focused checks: Native/generated required slots, cursor, CLI, neutral and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Dependencies: .1/.2.
  Acceptance: Preserve explicit LX and consumed cursor.
  Verification: 6 RED/11 passing at preimage. 50 focused tests pass after repair.
  Commit: `JULIA-STARTUP-READING.2.16.9.5: finish Dart AND action misses at LX`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Dart reports E's value on a required-slot miss.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `_executeRegexRule` falls through to E.
  - [x] **FIX** — Retain the local miss after LX.
  - [x] **ADDRESSED (verified)** — Native and generated paths keep miss and cursor.
  - [x] **NO REGRESSION** — Explicit action/LX and repetition E pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.9.6`
  Status: `done`
  Activation commit: `cfc9855dcaaf355f771e47c8cbb9367915f40701`.
  Verification tier: `focused`
  Focused checks: Native/generated required slots, cursor trace, CLI, neutral and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Dependencies: .1/.2.
  Acceptance: Preserve ordered misses and explicit returns.
  Verification: Two failures across three routes. 22 focused tests pass. Zero-minimum oracle restored.
  Commit: `JULIA-STARTUP-READING.2.16.9.6: finish Rust single-action AND misses at LX`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Single-slot failure returns E's value.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Only the ordered path stopped after LX.
  - [x] **FIX** — Include the required single action in both exit guards.
  - [x] **ADDRESSED (verified)** — Both engines preserve the miss and cursor.
  - [x] **NO REGRESSION** — Ordered, explicit and repetition controls pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.9.7`
  Status: `done`
  Activation commit: `efa61521f517da203e954f1cd8d79b2d2061fb53`.
  Verification tier: `focused`
  Focused checks: Native/generated structural misses, minimum, CLI and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Dependencies: .3/.5.
  Acceptance: Reproduce single and ordered misses through native and generated paths.
  Verification: 6 RED/23 passing at preimage. 41 focused tests pass.
  Commit: `JULIA-STARTUP-READING.2.16.9.7: finish Dart regex-only AND misses at LX`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Structural misses return E's value.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `_executeRegexRule` only stops action misses.
  - [x] **FIX** — Retain structural misses at LX.
  - [x] **ADDRESSED (verified)** — Both paths keep the miss and cursor.
  - [x] **NO REGRESSION** — Explicit LX and completed/coordinator E pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.9.8`
  Status: `done`
  Activation commit: `9d6a307a49a63c6040358cb2c5ec638453974b39`.
  Verification tier: `focused`
  Focused checks: Native/generated structural misses on both ABIs, neutral and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Dependencies: .2/.3.
  Acceptance: Prove both misses, explicit LX and a successful rule.
  Verification: 12 RED/156 passing per ABI. All 168 pass per ABI after repair.
  Commit: `JULIA-STARTUP-READING.2.16.9.8: finish Lua regex-only AND misses at LX`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Both hosts finalize failed required regexes.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Only action misses had a local exit.
  - [x] **FIX** — End the structural miss after LX.
  - [x] **ADDRESSED (verified)** — Both engines preserve miss and cursor.
  - [x] **NO REGRESSION** — Explicit LX and completed/coordinator E pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.9.9`
  Status: `done`
  Activation commit: `d7d68b9889af382077969bc826dabe7d23920713`.
  Verification tier: `focused`
  Focused checks: Native/generated structural misses, cursor, CLI, neutral and book.
  Canonical trigger: .2.16.2 and final push.
  Claim verification: none: Exact behavior assertions.
  Dependencies: .3/.6.
  Acceptance: Preserve the ordered miss and completed match through both executors.
  Verification: 2 RED/10 passing at preimage. 25 focused tests pass.
  Commit: `JULIA-STARTUP-READING.2.16.9.9: finish Rust regex-only AND misses at LX`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — A single structural miss reaches E.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Only the sequence and action paths stop.
  - [x] **FIX** — Compare with the required AND step count.
  - [x] **ADDRESSED (verified)** — Both engines retain the local miss.
  - [x] **NO REGRESSION** — Ordered, explicit and coordinator controls pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.16.10`
  Status: `done`
  Goal: Restore an authored LX in Perl repeated AND action handlers.
  Activation commit: `356d24376af3f1c3985d1b1d85b0effab9b6f6c0`.
  Verification tier: `focused`
  Focused checks: Default finalization, repeated AND falsey collection and recognition, and generated repetition trace. Exact Dart and Julia phase replay, book and fresh emitted cases.
  Canonical trigger: `SESSION-STARTUP-READING.27.3`.
  Claim verification: none: Exact assertions.
  Dependencies: SESSION-STARTUP-READING.27.1 establishes phase and return authority.
  Priority / scheduling: After the .27.1 phase contract.
  Acceptance: Preserve minimum, cursor, completed values and native/emitted agreement. Exact omission in the mixed-slot Knowledge card.
  Verification: Three RED groups. All 96 focused groups and three independently emitted book cases pass. Dart and Julia agree with all six phase cases. LX fallthrough keeps minimum failure and completed groups.
  Commit: `JULIA-STARTUP-READING.2.16.10: restore Perl repeated AND LX`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Get and emitted handlers omit the authored LX.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The repeated AND variant drops lxcode.
  - [x] **FIX** — Run LX at rule scope after minimum failure or qualifying exhaustion.
  - [x] **ADDRESSED (verified)** — Native and independently emitted parsers pass.
  - [x] **NO REGRESSION** — Maximum, cursor, recognition and group values pass.
  - [x] **LOCKSTEP** — Exact book and Knowledge describe the terminal phases.

- ID: `JULIA-STARTUP-READING.2.16.11`
  Status: `active`
  Goal: Reconcile child return authority after a positive structural entry selector.
  Dependencies: SESSION-STARTUP-READING.27.1 establishes lifecycle and return authority.
  Priority / scheduling: After .27.1, before lifecycle carrier signoff.
  Evidence: Rust observation card records Perl/Rust/Lua controls. Dart observation card shows the repetition path drops the incoming index.
  Acceptance: Preserve the incoming slot, explicit caller return and backend parity through native and emitted paths.
  Children: `.2.16.11.1`, `.2.16.11.2`, `.2.16.11.3`.

- ID: `JULIA-STARTUP-READING.2.16.11.1`
  Status: `done`
  Goal: Preserve the first positive selector in a Dart repeated regex choice.
  Activation commit: `a75346bd0dd78981da6b7a5828ebe01acf496ef1`.
  Verification tier: `focused`
  Focused checks: Repeated child-entry and structural observation consumers, strict Dart analysis and format, independently emitted modules and exact book/primary replay.
  Canonical trigger: `SESSION-STARTUP-READING.27.3`.
  Claim verification: none: Exact assertions.
  Acceptance: Forward the incoming slot once, preserve ordinary later matches and zero bounds, and admit genuine observations through the public SDK.
  Verification: Five RED across entry and zero-bound cases. Twenty focused and five emitted cases pass. Exact book and primary command agree. Zero rejects fabricated slots with or without actions.
  Commit: `JULIA-STARTUP-READING.2.16.11.1: preserve Dart repeated choice entry selectors`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — The repeated child skips its selected slot on bb and bb!.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Interpreter omits the entry index from repeated selection.
  - [x] **FIX** — Forward it on the first attempt and admit its structural observation.
  - [x] **ADDRESSED (verified)** — Native, restored, plan, fresh and primary routes pass.
  - [x] **NO REGRESSION** — Later choices, gap tails, misses and zero bounds pass.
  - [x] **LOCKSTEP** — Exact book and Knowledge describe the route.

- ID: `JULIA-STARTUP-READING.2.16.11.2`
  Status: `pending`
  Goal: Preserve the incoming selector in Perl repeated choice.
  Acceptance: Replay the Perl observation, retain the first local match and preserve native and emitted action ownership.

- ID: `JULIA-STARTUP-READING.2.16.11.3`
  Status: `pending`
  Goal: Reconcile bare action child results with explicit caller returns.
  Acceptance: Establish return authority against the documented contract, then repair observed runtime drift.

- ID: `JULIA-STARTUP-READING.2.17`
  Status: `active`
  Goal: Explain successful entry selections regardless of rule or function count.
  Dependencies: Startup .3/.4/.5 and .1.28. Coordinate startup .22.
  Evidence: `docs/knowledge/julia-semantic-static-correlation-gaps.md`.
  Children: .1 implementation and .2 carrier/public proof.
  Acceptance: Derive explanations from selected entry authority and preserve frozen responses.
  Verification: .1 focused. .2 remains.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.17.1`
  Status: `done`
  Activation commit: `a866f1a51bb240c6806cd1a67089e7e5f181e12b`.
  Goal: Audit and repair conditional Julia entry-explanation projection.
  Dependencies: Startup prerequisites and .1.28 committed.
  Acceptance: Freeze one-rule/multi-rule/unused-function/interleaved-function and explicit/default/marker selector expectations from real entry authority. Own any neutral model/hash migration separately before implementation; add independent RED/GREEN list/explain evidence and retain function-call/staged projection without adding fabricated decisions.
  Verification tier: `focused`
  Focused checks: Public list/explain, full affected static and call fixtures, native admission and rendered book example.
  Canonical trigger: None; existing contracts. Lua .2.19.4.5 owns new shared cases.
  Claim verification: none: Deterministic projection and query checks.
  Verification: Fourteen omitted responses at preimage. Seven focused suites pass 1,643 assertions, with the twenty frozen responses and book intact.
  Commit: `JULIA-STARTUP-READING.2.17.1: explain every successful Julia entry selection`

  TOOLBOX Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Successful selections lack explanations.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Rule and function counts suppress static evidence.
  - [x] **FIX** — Use the retained entry and selected rule source.
  - [x] **ADDRESSED (verified)** — All ten success shapes pass at both ceilings.
  - [x] **NO REGRESSION** — Native admission, failure, privacy and exact fixtures pass.
  - [x] **LOCKSTEP** — Book example and Knowledge match Julia.

- ID: `JULIA-STARTUP-READING.2.17.2`
  Status: `pending`
  Goal: Close entry-explanation recurrence across supported semantic carriers and MCP.
  Dependencies: .2.17.1 and startup prerequisites.
  Acceptance: Recur exact entry decisions and source evidence through typed/raw-neutral queries, supported generated/reconstructed/observed and transport paths. Census counterparts, preserve budgets/privacy/immutability, update public limits and run designated canonical proof before declaring closure.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.18`
  Status: `active`
  Goal: Project direct/indexed edges from typed authored selectors.
  Dependencies: Startup .3/.4/.5, .1.29. Coordinate .2.15/.2.16.
  Evidence: `docs/knowledge/julia-semantic-authored-selector-gap.md`.
  Children: .1 typed projection, .2 carrier/public proof.
  Acceptance: Preserve authored kind, resolved index, sources and compiler diagnostics. Prove unrelated text leaves relations intact.
  Verification: .1 focused pass. Carrier proof .2 pending.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.18.1`
  Status: `done`
  Goal: Repair Julia semantic edge selector projection from typed authored ownership.
  Dependencies: Startup prerequisites and .1.29 committed.
  Acceptance: Cover plain unindexed, explicit zero/nonzero, named selectors, grouped/repeated targets and regex/action/comment/label-prefix decoys. Separate source identity from resolved index, preserve exact graph relations and keep malformed/out-of-range rejection. Review existing neutral fixtures before any necessary contract migration; do not silently re-bless metadata.
  Activation commit: `e4c5efc203be8bd2b9f5baddcffc8c3179279584`.
  Verification tier: `focused`
  Focused checks: Julia static/named, neutral, book.
  Canonical trigger: .2.18.2 carrier closure.
  Claim verification: none: Exact behavior assertions.
  Verification: Twelve RED failures and three errors. 1,205 Julia assertions pass.
  Commit: `JULIA-STARTUP-READING.2.18.1: project typed authored selectors`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Named and grouped edges fail.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Static scan searches member text.
  - [x] **FIX** — Retain typed targets.
  - [x] **NO REGRESSION** — Exact spans and diagnostics pass.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.18.2`
  Status: `active`
  Goal: Close authored-selector recurrence across supported semantic routes and transport.
  Dependencies: .2.18.1 and startup prerequisites.
  Acceptance: Recur exact edge facts, target shapes, relations and spans through typed/raw-neutral queries and supported byte/text, generated/reconstructed/observed and MCP paths; census counterpart behavior under separate owners, preserve privacy/budgets/isolation, update the book and run designated canonical proof before closure.
  Verification: .1 focused pass. Canonical and counterpart closure pending.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.18.2.1`
  Status: `done`
  Goal: Verify grouped named Julia selectors through execution and MCP.
  Activation commit: `ff7b698419e80042a9f16a0e81c5207a79341294`.
  Verification tier: `focused`
  Focused checks: Julia carrier, neutral, book.
  Canonical trigger: .2.18.2 closure.
  Claim verification: none: Exact behavior assertions.
  Verification: 609 Julia assertions including 92 carrier assertions.
  Commit: `JULIA-STARTUP-READING.2.18.2.1: verify grouped selector routes`.
  Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Grouped targets resolve to two positions.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Filtered slots shift public IDs.
  - [x] **FIX** — Retain exact carrier and MCP tests.
  - [x] **NO REGRESSION** — Text/bytes, spans, and queries agree.
  - [x] **LOCKSTEP** — Book and Knowledge updated.

- ID: `JULIA-STARTUP-READING.2.19`
  Status: `done`
  Goal: Preserve and reject unsupported member suffixes instead of silently discarding authored syntax.
  Dependencies: Startup .3/.4/.5 and .1.30 diagnostic intake; coordinate standalone-lifecycle compatibility and .2.2 without conflating different parser mechanisms.
  Evidence: Exact original field in `docs/knowledge/julia-parser-member-suffix-loss.md`.
  Children: .2.19.1 complete member-consumption repair; .2.19.2 supported-route/public proof.
  Acceptance: Every authored non-comment byte must have a parsed or exact rejected-syntax owner. Preserve valid comments, recognized continuations and deliberate standalone-lifecycle compatibility; retain precise source/line diagnostics and do not weaken strict checks to bless discarded input.
  Additional evidence: .1.31 reads Parser871-878: the body-fluent adapter discards the helper remainder before either body loop can retain it. .Töp() yields method T, .öp() yields an empty method, and hyphen/unknown suffixes compile after loss. The host-word adapter prefix differs from the ASCII method scanner; standalone raw tails still reject.
  Verification: .2.19.1 focused source repair and .2.19.2 supported Julia route proof with canonical receipt.
  Commit: `JULIA-STARTUP-READING.2.19.2: verify member suffix routes`

- ID: `JULIA-STARTUP-READING.2.19.1`
  Status: `done`
  Goal: Repair both Julia inline and body remainder-retention paths.
  Dependencies: Startup prerequisites and .1.30 committed.
  Acceptance: Add independent RED/GREEN regex, action-edge, fluent, lifecycle and block suffix controls; cover inline/body/multiline routes, valid comments and recognized continuations. Unsupported suffixes must survive to exact validation failure without dropping bytes, creating partial successful syntax or changing legitimate lifecycle/header behavior.
  Additional acceptance: Propagate body-fluent helper remainders before repairing the outer loops; reject empty or partial method identities without widening the established method grammar. Cover .Töp(), .öp(), hyphen and unknown-tail controls from .1.31.
  Verification tier: `focused`
  Focused checks: Member source, native parser/validator/AST, compact/lifecycle and book.
  Canonical trigger: none; .2.19.2 owns admission.
  Claim verification: none: Authored correctness assertions.
  Verification: docs/knowledge/julia-parser-member-suffix-loss.md.
  Commit: `JULIA-STARTUP-READING.2.19.1: retain unsupported member suffixes`

  TOOLBOX Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Parser and strict validation RED.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Inline/body loops and fluent adapter.
  - [x] **FIX** — Retain raw suffix and whole malformed method.
  - [x] **ADDRESSED (verified)** — Original source, lines and typed errors.
  - [x] **NO REGRESSION** — Valid comments, siblings and continuations.
  - [x] **LOCKSTEP** — Book/card.

- ID: `JULIA-STARTUP-READING.2.19.2`
  Status: `done`
  Goal: Close malformed-suffix recurrence across Julia public construction and generated routes.
  Dependencies: .2.19.1 and startup prerequisites.
  Acceptance: Recur default/strict validation, ordinary/staged compilation, loader/CLI, semantic construction and supported generated/reconstructed consumers with exact failure/no execution evidence; census counterparts under separate owners, retain valid examples, update the book and run designated canonical proof before closure.
  Verification tier: `canonical`
  Focused checks: Julia route matrix180, recursive observation30, source137, counterpart controls and book.
  Canonical trigger: Supported-source route admission and .2.19 closeout.
  Claim verification: none: Authored correctness assertions.
  Verification: docs/knowledge/julia-parser-member-suffix-loss.md; exact staged receipt required.
  Outcome: Earlier action error retains precedence for header-shaped initial-action tails; Raw stays visible. Rust non-I suffix loss is owned by startup .97.
  Admission repair: Pin the three committed Julia ActionParser successors for the historical replay, preserving its original preimage.
  Commit: `JULIA-STARTUP-READING.2.19.2: verify member suffix routes`

  TOOLBOX Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native route matrix and two compatibility failures.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Raw check preceded the intrinsic action error.
  - [x] **FIX** — Report the preceding action error and retain Raw.
  - [x] **ADDRESSED (verified)** — Route matrix and original observation suite.
  - [x] **NO REGRESSION** — Comments, source paths and emitted controls.
  - [x] **LOCKSTEP** — Book/card and counterpart .97.

- ID: `JULIA-STARTUP-READING.2.20`
  Status: `done`
  Goal: Preserve quoted and regex delimiters during compact fluent argument extraction.
  Dependencies: Startup .3/.4/.5 and .1.31; coordinate Rust startup .52.2 and Dart .2.7.
  Historical evidence: Extraction counted quoted parentheses while completeness skipped literals. Failed extraction could substitute `return()` or truncate the call. Braced controls kept the literal. Exact replay lives in `docs/knowledge/julia-compact-argument-source.md`.
  Children: .2.20.1 lexical extraction repair; .2.20.2 supported-route/public proof.
  Acceptance: Preserve full argument boundaries and malformed text without empty-call substitution; keep legitimate quoted/regex/nested/multiline behavior and exact source diagnostics.
  Verification: Both focused repairs and supported-route admission .2.20.2.
  Commit: closed by .2.20.2.

- ID: `JULIA-STARTUP-READING.2.20.1`
  Status: `done`
  Goal: Repair compact Julia fluent lexical extraction and failed-extraction retention.
  Finding: Inline header inserts a space before a slash in a quoted argument; see julia-lifecycle-regex-brace-validation.md.
  Dependencies: Startup prerequisites and .1.31 committed.
  Children: .2.20.1.1 shared argument scan and exact inline header source; .2.20.1.2 multiline collection and malformed recovery.
  Acceptance: Add independent RED/GREEN quoted open/close, escapes, regex delimiters, nested calls, attached conditions and multiline/malformed endings across every caller. Preserve full arguments and exact failures; coordinate .2.19 so forwarded remainders cannot still disappear.
  Verification: Both children pass focused checks with .2.19 suffix coordination. Route admission .2.20.2.
  Commit: closed by .2.20.2.

- ID: `JULIA-STARTUP-READING.2.20.1.1`
  Status: `done`
  Goal: Preserve compact literal arguments on a single line, including inline rule headers.
  Acceptance: Share delimiter matching across compact callers and retain exact header rest. Verify quotes, escapes, nested groups, regex/division and single-line attached conditions.
  Verification tier: `focused`
  Focused checks: Compact argument replay, direct parser and lifecycle suites, book.
  Canonical trigger: none; .2.20.2 owns admission.
  Claim verification: none: Authored correctness assertions.
  Verification: docs/knowledge/julia-compact-argument-source.md.
  Commit: `JULIA-STARTUP-READING.2.20.1.1: preserve compact argument source`

  TOOLBOX Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native compact RED and braced controls.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Competing delimiters and header rewrite.
  - [x] **FIX** — Shared scan and exact header source.
  - [x] **ADDRESSED (verified)** — Same-line callers and conditions.
  - [x] **NO REGRESSION** — Regex, division and direct suites.
  - [x] **LOCKSTEP** — Book/card.

- ID: `JULIA-STARTUP-READING.2.20.1.2`
  Status: `done`
  Goal: Preserve multiline argument contents and unfinished calls across compact callers.
  Acceptance: Retain line ownership, following rules and exact malformed source. Recur lifecycle, edge, body, continuation and attached forms.
  Verification tier: `focused`
  Focused checks: Multiline compact oracle, direct parser/lifecycle, book.
  Canonical trigger: none; .2.20.2 owns admission.
  Claim verification: none: Authored correctness assertions.
  Verification: docs/knowledge/julia-compact-argument-source.md.
  Commit: `JULIA-STARTUP-READING.2.20.1.2: preserve multiline compact calls`

  TOOLBOX Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native source and frozen RED.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Trimmed lines and failed-call conversion.
  - [x] **FIX** — Preserve contents and commit only a closed call.
  - [x] **ADDRESSED (verified)** — LF/CRLF, caller and diagnostic controls.
  - [x] **NO REGRESSION** — Following rules and direct suites.
  - [x] **LOCKSTEP** — Book/card.

- ID: `JULIA-STARTUP-READING.2.20.2`
  Status: `done`
  Goal: Close compact lexical recurrence through supported Julia consumers and public examples.
  Dependencies: Both .2.20.1 children, suffix .2.19 admission and Rust .97 committed.
  Activation: Clean `44ece89b61af7146bb2ec977822bda3b19cbecf2`.
  Acceptance: Recur lifecycle, edge and continuation routes with exact values and malformed recovery. Preserve Rust .97 counterpart evidence.
  Verification tier: `canonical`
  Focused checks: Compact routes220, direct368, executed and rendered public examples.
  Canonical trigger: Supported-route admission and parent closeout.
  Claim verification: none: Authored correctness cases, no coverage or performance estimate.
  Verification: `docs/knowledge/julia-compact-argument-source.md`. Exact staged receipt required.
  Commit: `JULIA-STARTUP-READING.2.20.2: verify compact argument routes`

  TOOLBOX Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Prior compact RED and routed CLI cases.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Extractor and line ownership in `Parser.jl`.
  - [x] **FIX** — Both source repairs recur through normal and restored routes.
  - [x] **ADDRESSED (verified)** — All selected outcomes PASS.
  - [x] **NO REGRESSION** — Direct suites and malformed controls PASS.
  - [x] **LOCKSTEP** — Book, Knowledge and exact receipt gate.

- ID: `JULIA-STARTUP-READING.2.21`
  Status: `done`
  Goal: Preserve regex-literal braces through Julia outer rule-block collection.
  Dependencies: Startup .3/.4/.5 and .1.31; coordinate shared startup .54.3 and adjacent lifecycle scanners.
  Evidence: Exact original field in `docs/knowledge/julia-spec-lexical-boundary-defects.md`.
  Children: .2.21.1 outer collection; .2.21.2 route proof; .2.21.3 validation; .2.21.4 action delimiter scanning.
  Acceptance: Preserve regex braces without confusing division, strings, nesting or malformed delimiters. Keep full source/line evidence and existing EOF rejection; audit downstream balance owners instead of repairing only the first failure.
  Verification: All three focused repairs and supported Julia route admission .2.21.2.
  Commit: closed by .2.21.2.
  Additional evidence: Julia .1.32 isolates compact I.return(matches("{", /{/)) reaching Validator437-460 unchanged; quote-only _brace_depth_delta counts regex braces and rejects. This distinct downstream failure belongs to .2.21.3.

- ID: `JULIA-STARTUP-READING.2.21.1`
  Status: `done`
  Goal: Repair Julia outer block lexical brace tracking and audit downstream balance owners.
  Dependencies: Startup prerequisites and .1.31 committed.
  Acceptance: Add independent RED/GREEN ungrouped/grouped/class/escaped regex braces, quoted braces, nested blocks, division and multiline/malformed input. Preserve exact outer bodies and diagnostics; own distinct downstream defects before claiming native repair.
  Verification tier: `focused`
  Focused checks: Outer collection, lifecycle balance, standalone lifecycle, native action/spec/validation and book.
  Canonical trigger: none; .2.21.2 owns admission.
  Claim verification: none: Authored correctness assertions.
  Verification: docs/knowledge/julia-outer-regex-brace-collection.md.
  Commit: `JULIA-STARTUP-READING.2.21.1: preserve regex braces in outer blocks`

  TOOLBOX Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native source and frozen RED/GREEN.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Parser brace scan ignores regex.
  - [x] **FIX** — Skip closed operands, retain physical source.
  - [x] **ADDRESSED (verified)** — Focused native parser/validator.
  - [x] **NO REGRESSION** — Division, EOF, malformed and direct suites.
  - [x] **LOCKSTEP** — Book/card; distinct action failure .2.21.4.

- ID: `JULIA-STARTUP-READING.2.21.2`
  Status: `done`
  Goal: Close regex-brace recurrence across supported Julia routes and shared public teaching.
  Dependencies: .2.21.1/.3/.4 and compact .2.20 admission committed. Shared .54.3 stays independent.
  Activation: Clean `6b2d44668ac888c5e658e0e30a6ee4c19059280e`.
  Containment: Route closed .1.27 detail to its existing budget-contract card to fit the task-evidence cap.
  Acceptance: Recur supported Julia routes with exact source, values and malformed diagnostics.
  Verification tier: `canonical`
  Focused checks: Selected329, direct524, shared Perl/Rust/Dart and executed/rendered book.
  Canonical trigger: Supported-route admission and Julia parent closeout.
  Claim verification: none: Authored correctness assertions, no population or performance measurement.
  Verification: `docs/knowledge/julia-outer-regex-brace-collection.md`. Exact staged receipt required.
  Commit: `JULIA-STARTUP-READING.2.21.2: verify regex-brace routes`

  TOOLBOX Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Prior native RED and exact CLI cases.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Outer, validation and action scanner decisions.
  - [x] **FIX** — All three focused repairs recur through supported routes.
  - [x] **ADDRESSED (verified)** — Typed diagnostics and source values PASS.
  - [x] **NO REGRESSION** — Division, quotes, physical lines and EOF controls PASS.
  - [x] **LOCKSTEP** — Book, card, exact receipt and separate .54.3 parity.

- ID: `JULIA-STARTUP-READING.2.21.4`
  Status: `done`
  Goal: Distinguish grouped regex operands from division in Julia action delimiter scanning.
  Dependencies: .2.21.1 and .2.21.3; coordinate compact extraction .2.20.1.
  Evidence: Exact original field in `docs/knowledge/julia-outer-regex-brace-collection.md`.
  Acceptance: Recover typed calls and normal execution for grouped regex with unpaired class parentheses; retain division, quote, escape and malformed controls. Cover delimiter and split consumers; route broader proof to .2.21.2.
  Verification tier: `focused`
  Focused checks: Grouped operands, parser/lifecycle suites and book.
  Canonical trigger: none; .2.21.2 owns admission.
  Claim verification: none: Authored correctness assertions.
  Verification: docs/knowledge/julia-outer-regex-brace-collection.md.
  Commit: `JULIA-STARTUP-READING.2.21.4: recognize grouped regex in action scans`

  TOOLBOX Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Typed and runtime RED.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Slash-group exclusion.
  - [x] **FIX** — Shared regex qualification.
  - [x] **ADDRESSED (verified)** — Grouped regex and POSIX classes.
  - [x] **NO REGRESSION** — Division, separators and existing suites.
  - [x] **LOCKSTEP** — Book/card.

- ID: `JULIA-STARTUP-READING.3`
  Status: `done`
  Goal: Independently close Julia reading and route Lua startup reading.
  Dependencies: Every .1 child committed and every finding repair-owned.
  Acceptance: Independently verify exact baseline/current coverage, comprehension, unique child commits and activation boundaries; preserve all repairs, close only .1/startup .3.5 and route startup .3.6 Lua decomposition.
  Children: `.3.1` independent committed-reading/component audit; `.3.2` separate reading-parent closeout and explicit verification disposition.
  Commit: `JULIA-STARTUP-READING.3.2 - close verified Julia reading under approved exception` (reading-closeout container)

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.3`.

- ID: `JULIA-STARTUP-READING.3.1`
  Status: `done`
  Goal: Independently verify and commit all Julia reading evidence before the separate parent closeout.
  Dependencies: All52 .1 children committed and all findings repair-owned; clean .1.52, empty brief, no jobs in flight.
  Activation commit: `2c70957a26a4ae6066bc8d80f2aa7a6791a3f953`.
  Scope: Exact source/mode/blob/current coverage; unique child commits and first-parent activation boundaries; comprehension, prior repair and Knowledge evidence; complete unchanged Julia component gate; concrete .3.2 verification disposition.
  Acceptance: Independently verify all95 baseline entries and52 committed scopes/results/activation boundaries; preserve every repair. Run tools/run_julia_local.sh without PGEN/RGX builds. Commit audit and any focused failure ownership before asking for a newly required exception. Do not close .1/.3/startup .3.5 here; retain canonical milestone requirement exclusively in .3.2.
  Verification tier: `focused`
  Focused checks: Independent source/commit/activation/repair/Knowledge audit, complete Julia component gate, exact prior evidence preservation, all doctrines, both histories, Knowledge/memory and rendered book.
  Canonical trigger: `none` — preparatory reading-evidence audit only; .3.2 retains canonical parent-status changes. No production, contract, gate, dependency or infrastructure change.
  Evidence: docs/knowledge/julia-reading-commit-closeout-audit.md retains the self-contained audit, four exact record digests, component log hash/markers and concrete one-time closeout proposal. Daily .bin/.log census retains evidence/caches and makes no deletion or inferred liveness claim.
  Commit: `JULIA-STARTUP-READING.3.1 - audit complete Julia reading and component proof`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.3.1`.

- ID: `JULIA-STARTUP-READING.3.2`
  Status: `done`
  Goal: Close independently verified Julia reading and route Lua startup decomposition.
  Dependencies: .3.1 committed and exact canonical milestone proof or newly explicit director-approved exception; earlier ADR0114/ADR0116 exceptions do not extend here.
  Activation commit: `d62999c12e4ec545d49d01f26e4423ad684f5270`.
  Decision authority: The director answered Granted on 2026-09-12 to the exact one-time Julia reading-only canonical CI/receipt exception, using committed .3.1 audit and complete passing component proof; ADR0117 records this new bounded approval.
  Verification tier: `focused`
  Focused checks: Reexecute committed source/reading/repair and component-log audits; preserve all 52 child records,80 pending repair nodes and prior evidence; normal doctrines, Knowledge/memory, both histories, mdBook rendering and all current frontier pointers.
  Canonical trigger: Reading-parent closeout; explicit director approval on 2026-09-12 grants the one-time focused/no-canonical-receipt exception under ADR0117. No later admission, repair, push, policy or dependency-build waiver.
  Acceptance: Reverify the committed .3.1 audit, preserve all repairs and close only Julia .1/.3/startup .3.5; route startup .3.6 Lua. Synchronize task/memory/book, retain incomplete overall startup .3/.4/.5 and all later admission/push requirements. Do not rebuild PGEN/RGX contrary to the director's build-on-update directive.
  Proposal: Exact historical proposal: docs/knowledge/julia-startup-reading-coverage.md.
  Commit: `JULIA-STARTUP-READING.3.2 - close verified Julia reading under approved exception`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.3.2`.

- ID: `JULIA-STARTUP-READING.4`
  Status: `done`
  Goal: Resolve evidence or history capacity before it blocks a safely committed Julia slice.
  Dependencies: Fresh resulting-tree/mandatory-rollover projection and clean prior reading checkpoint.
  Acceptance: Preserve existing evidence and all limits; route changing detail to its canonical owner. If a capacity increase is actually required, prepare exact old/new controls, source and immutable-history preservation proof, finite projected need and the required director decision before infrastructure implementation. Current history collections have no free member slots; no later archive slot is preapproved.
  Children: .4.1 proposal; containment .12 implements approved capacity under ADR0115. Julia .1.4 resumes after its clean admission.
  Commit: `LIVE-DOCUMENT-PRESSURE-CONTAINMENT.12 - admit approved Julia history capacity`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.4`.

- ID: `JULIA-STARTUP-READING.4.1`
  Status: `done`
  Goal: Prepare exact finite history capacity for remaining Julia reading and closeout while the intake still fits.
  Dependencies: Clean .1.3 commit; no pending jobs; empty brief.
  Activation commit: `6308ff4e2426de216cf702b86107e4ebda33a026`.
  Verification tier: `focused`
  Focused checks: Actual registry/history census, immutable reconstruction and bounded future-rollover model; exact old/new proposal with finite record budget, source/evidence preservation, Knowledge, memory, histories, book and normal doctrines.
  Canonical trigger: `none` — proposal-only intake; implementation remains a separate canonical infrastructure boundary.
  Scope: Current history collection/manifest limits and a finite remaining-Julia envelope; preserve all immutable records and root/segment/aggregate controls. No registry, verifier, CI, source or dependency change.
  Acceptance: State exact proposed controls, measured need and evidence-preserving alternatives; reserve the proposal commit before future reading consumes its space. Identify any necessary verification decision concretely before implementation.
  Commit: `JULIA-STARTUP-READING.4.1 - prepare finite history capacity and verification decision`.

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.4.1`.

- ID: `JULIA-STARTUP-READING.2.21.3`
  Status: `done`
  Goal: Make lifecycle balance validation distinguish regex literals from structural braces.
  Dependencies: Startup .3/.4/.5 and .1.32; coordinate .2.21.1 and shared .54.3.
  Evidence: Compact lifecycle regex-brace input preserves complete ActionIR source, then Validator424/437-460 counts the regex brace as structural; plain regex succeeds. Native tracing identifies balanced_lifecycle_blocks as the failing check.
  Acceptance: Independent RED/GREEN open/close/class/escaped regex, quoted braces, genuine nesting, malformed and EOF controls; preserve traced/untraced rejection identity. Cover each lifecycle and retained source before .2.21.2 recurrence.
  Verification tier: `focused`
  Focused checks: Lifecycle regex suite, Action AST, validation, standalone lifecycle and book.
  Canonical trigger: none; .2.21.2 owns admission.
  Claim verification: none: Authored correctness assertions.
  Verification: docs/knowledge/julia-lifecycle-regex-brace-validation.md.
  Commit: `JULIA-STARTUP-READING.2.21.3: validate lifecycle regex braces`

  TOOLBOX Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Public native RED42.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Validator brace scan.
  - [x] **FIX** — Skip closed regex operands.
  - [x] **ADDRESSED (verified)** — PASS91.
  - [x] **NO REGRESSION** — Focused dependents PASS.
  - [x] **LOCKSTEP** — Book/card.

- ID: `JULIA-STARTUP-READING.2.22`
  Status: `in_progress`
  Goal: Reject malformed projected function metadata before staging or artifact construction.
  Dependencies: Startup .3/.4/.5 and .1.32; retain executable definition grammar and projection boundary.
  Evidence: Original intake: docs/knowledge/julia-function-projection-metadata-gaps.md.
  Children: .2.22.1 schema scalar/version validation; .2.22.2 source-coordinate validation; .2.22.3 supported-carrier/public proof.
  Lua counterpart intake .1.29: Verbatim in docs/knowledge/julia-function-projection-metadata-gaps.md.
  Acceptance: Strict neutral types and accepted version unions, exact source-bound coordinates and sidecar agreement, stable typed rejection before artifacts, unchanged legitimate fixed/variadic/final-codeblock output. Audit counterparts through existing tools without assuming parity.
  Verification: Focused .2.22.1/.2 pass; admission .2.22.3 deferred.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.22.1`
  Status: `done`
  Activation: `c026b28b50750bec6dc71812ab64ba319de941c3`.
  Verification tier: `focused`
  Focused checks: Numeric/version RED/GREEN; source/projection/staging/JSON and direct suites; preservation/book/integrity.
  Canonical trigger: Deferred2.22.3/final push.
  Claim verification: none: Authored correctness assertions.
  Goal: Validate projected function numeric metadata and payload versions with exact neutral types.
  Dependencies: Startup prerequisites and .1.32 committed.
  Acceptance: Reject booleans, unsupported/missing versions and out-of-range integers at the projection boundary; preserve valid zero/one fixed arities, variadic-v2 and final-codeblock-v1. Audit all integer metadata and downstream checks; add RED/GREEN input-immutability and error-type proof without allowing host conversion failures to escape.
  Verification: New1918 GREEN after599 RED/1319 controls; direct1213, neutral/preservation/book PASS; broader .2.22.3 deferred.
  Commit: `JULIA-STARTUP-READING.2.22.1: validate projected numeric metadata`.

- ID: `JULIA-STARTUP-READING.2.22.2`
  Status: `done`
  Activation: `ad9a61c0ace5b6b093afa4cb779ac7f6481bdfc7`.
  Verification tier: `focused`
  Focused checks: Span/provenance RED/GREEN, Unicode/bounds, trace/copy/direct, book/integrity.
  Canonical trigger: Deferred2.22.3/final push.
  Claim verification: none: Authored correctness assertions; no performance claim.
  Goal: Validate projected function line coordinates against their exact authored scalar spans.
  Dependencies: Startup prerequisites and .1.32 committed; coordinate typed-source and staged provenance owners.
  Acceptance: Derive line bounds from source and reject mismatches in definition/body/payload/job; retain scalar offsets, CR/LF and multibyte spelling. Audit source-slice provenance rather than treating mutually equal false metadata as authority. Add multiline/Unicode/empty/overlap and valid boundary twins with typed diagnostics.
  Verification: 692 GREEN after267 RED/425; direct3131,neutral,preservation3/book/recipe PASS; broader deferred.
  Commit: `JULIA-STARTUP-READING.2.22.2: validate exact function source coordinates`.

- ID: `JULIA-STARTUP-READING.2.22.3`
  Status: `pending`
  Goal: Close projected-function metadata recurrence and public teaching across supported carriers.
  Dependencies: .2.22.1/.2.22.2 and startup prerequisites.
  Acceptance: Recur JSON projection, staged execution, compile/descriptor/runtime, supported reconstructed/generated/emitted and semantic routes; retain ordinary source-parser controls and independent counterpart audit. Update public book and run designated canonical proof before closure.
  Recipe audit: P3 after product set; fix primary bare fence labels; full-fence checks.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.23`
  Status: `in_progress`
  Goal: Reject reconstructed null named selectors instead of resolving anonymous regex slots.
  Dependencies: Startup .3/.4/.5 and .1.33; coordinate DART-STARTUP-READING.2.23.
  Evidence: Original intake: docs/knowledge/julia-null-selector-and-identifier-validation-gaps.md.
  Children: .2.23.1 named identity and provenance guards; .2.23.2 supported-carrier/public proof.
  Acceptance: Named selection requires an actual valid nonempty name; anonymous absence is never a name. Preserve Unicode identity, order, valid named/numeric/unindexed behavior and deliberate historical defaults; audit all selector-kind/authored/index combinations.
  Verification: Focused .1 passes; broader .2 deferred.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.23.1`
  Status: `done`
  Activation: `6ee2dc735c83bf69f4b388c0d65f80463ab1b8ff`.
  Verification tier: `focused`
  Focused checks: Native/JSON/unchecked RED/GREEN; direct/neutral/discovery/preservation/book/integrity.
  Canonical trigger: Deferred2.23.2/final push.
  Claim verification: none: Authored correctness assertions.
  Goal: Enforce named-selector identity at reconstruction, validation and compilation boundaries.
  Dependencies: Startup prerequisites and .1.33 committed.
  Acceptance: RED/GREEN null-name controls with anonymous slot at different indices and all-named rejection; reject malformed names with typed diagnostics before resolution. Inventory numeric/unindexed provenance defaults separately and preserve accepted compatibility unless explicitly revised.
  Verification: GREEN643/selected1162; RED26/617 controls. Commands/limits: docs/knowledge/julia-null-selector-and-identifier-validation-gaps.md.
  Commit: This commit.

  TOOLBOX Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — validate_spec/compile_spec RED26/617.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Nullable equality/unchecked slot0; card.
  - [x] **FIX** — Shared name resolver; portable diagnostic.
  - [x] **ADDRESSED (verified)** — GREEN643; identity/errors.
  - [x] **NO REGRESSION** — Selected1162/neutral;2.23.2 deferred.
  - [x] **LOCKSTEP** — Knowledge/book/live/roadmap.

- ID: `JULIA-STARTUP-READING.2.23.2`
  Status: `pending`
  Goal: Close named-selector recurrence across supported carriers and public teaching.
  Dependencies: .2.23.1, startup prerequisites and Dart .2.23 coordination.
  Acceptance: Recur reconstructed/compiled/descriptor/runtime, supported generated/emitted and semantic routes; retain original authored-source controls and exact neutral identity expectations. Update the book and run designated canonical proof before closure.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.24`
  Status: `in_progress`
  Goal: Validate complete function and parameter identifiers without terminal-newline namespace bypass.
  Dependencies: Startup .3/.4/.5 and .1.33; coordinate projected metadata .2.22.
  Evidence: Original intake: docs/knowledge/julia-null-selector-and-identifier-validation-gaps.md.
  Children: .2.24.1 complete identifier and namespace guards; .2.24.2 supported-route/public proof.
  Acceptance: Require the existing ASCII grammar over the entire string without trimming or normalization; preserve exact valid names and reserved/collision checks. Audit fixed/rest/final parameters and every shared identifier consumer.
  Verification: Focused .2.24.1 passes; supported-route .2.24.2 pending.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.24.1`
  Status: `done`
  Activation: `8033691ac16eb44a9f05a72e00e0855108c75011`.
  Verification tier: `focused`
  Focused checks: Projection/registry identifier RED/GREEN; parameter-kind/namespace/trace controls, direct suites/book/integrity.
  Canonical trigger: Deferred2.24.2/final push.
  Claim verification: none: Authored correctness assertions.
  Goal: Repair complete identifier matching across function projection and registry validation.
  Dependencies: Startup prerequisites and .1.33 committed.
  Acceptance: RED/GREEN LF/CRLF/NUL/whitespace/Unicode invalid suffix and reserved-name twins for function and all parameter kinds; preserve valid ASCII spellings and exact diagnostics. Validate whole strings before namespace checks without silently changing authored names.
  Verification: New546 RED72/474 to GREEN; direct537, neutral, preservation/book PASS. Broader .2.24.2 deferred.
  Commit: `JULIA-STARTUP-READING.2.24.1: validate complete function identifiers`.

- ID: `JULIA-STARTUP-READING.2.24.2`
  Status: `pending`
  Goal: Close complete identifier recurrence and public teaching across supported boundaries.
  Dependencies: .2.24.1, startup prerequisites and .2.22 coordination.
  Acceptance: Recur neutral-node and SpecFile JSON projection, staged/compiled registry and supported serialized/generated/emitted routes with ordinary source-parser controls; independently audit counterparts, update the book and run designated canonical proof before closure.
  Verification: `pending`
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.25`
  Status: `pending`
  Goal: Make the diagnostic codeblock render fixture exercise an actual callable literal.
  Dependencies: Startup .3/.4/.5 and .1.34 committed; preserve diagnostic and callable contracts.
  Evidence: diagnostic_output_contract_test34-49 maps its codeblock row to { return(undef) }, parsed as block_value. Native direct/generated probes of {|| state = "wrong"; return("never") } instead produce an empty print event while preserving state=before, confirming correct runtime behavior but missing permanent typed-literal coverage.
  Acceptance: Replace or supplement the misleading test expression with a typed callable value, assert its AST/runtime kind and no body execution, retain eager-block comparison, exact event/value and generated sink behavior. Audit counterpart fixture renderers with their own tools; preserve shared contracts and avoid claiming a runtime repair from a test correction. Run focused diagnostic/callable proof and update public coverage wording.
  Verification: `pending` coverage repair; .1.34 owns the actual-literal positive controls.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.5`
  Status: `done` (approved disposition implemented by containment .13)
  Goal: Resolve Knowledge and governing-decision capacity for the finite remaining Julia reading activity without discarding unique evidence.
  Dependencies: .1.37 committed with clean repository and empty brief; retain all startup prerequisites.
  Evidence: The .1.37 normal hook rejects Knowledge aggregate72065/72000 lines; clean .1.36 was71997. Routing68 lines of new reading-checkpoint detail to this owning task and retaining three fact-card pointers permits exact72000-line landing without changing controls.
  Acceptance: Measure all Knowledge/decision/task/map controls and the remaining15 reading children plus bounded closeout/capacity work. Prove existing evidence and question retrieval survive; assess lawful deduplication/routing first. If more capacity is required, prepare exact old/new limit objects, finite forecast and required director decision before infrastructure implementation. Do not infer a verification exception from ADR0115; make any proposed exception explicit. Resume .1.38 only after verified capacity disposition.
  Children: .5.1 owns the concrete finite proposal; containment .13 implements only after the required director decision.
  Verification: Exact original field in `docs/knowledge/julia-evidence-capacity-admission.md`.
  Commit: `LIVE-DOCUMENT-PRESSURE-CONTAINMENT.13 - admit approved Julia evidence capacity`

- ID: `JULIA-STARTUP-READING.5.1`
  Status: `done`
  Goal: Prepare a concrete finite Knowledge and governing-decision capacity proposal for the remaining Julia activity.
  Dependencies: .1.37 committed; clean repository and empty brief.
  Activation commit: `d06a6f7ff32934271ab041f7d1bac12d0f479a39`.
  Verification tier: `focused`
  Focused checks: Exact registry census, reading-history growth and independent remaining-activity forecast, source/evidence preservation, Knowledge, memory, both history checks, rendered book and normal doctrines.
  Canonical trigger: `none` — proposal and decision preparation only; no limit, source, gate, dependency or infrastructure change.
  Acceptance: Identify exact old/new controls, prove why lawful routing alone cannot preserve continued Knowledge retrieval, bound remaining reading and closeout needs, compare proportional verification options and retain the required director decision. Do not implement unapproved capacity or imply an inherited exception.
  Proposal: docs/tasks/JULIA-STARTUP-READING.md, section Capacity proposal .5.1, tracked under its task owner because both fact and decision collections are full; implementation .13 awaits explicit director approval and a newly added accepted execution ADR.
  Commit: `JULIA-STARTUP-READING.5.1 - propose finite Julia evidence capacity`

  Narrative epoch: `GENERATED-TASK-INDEX.0`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree JULIA-STARTUP-READING --epoch GENERATED-TASK-INDEX.0 --id JULIA-STARTUP-READING.5.1`.

- ID: `JULIA-STARTUP-READING.2.26`
  Status: `pending`
  Goal: Make staged carrier isolation proof mutate actual returned results and reject aliased-result controls.
  Dependencies: Startup .3/.4/.5 and .1.49 committed; preserve staged/runtime contracts.
  Evidence: staged_ast_enrichment_contract_test859-861 deepcopies first(all_values) before mutation, so its unchanged-original assertion passes even for eight references to one shared result. An instrumented existing four-carrier fixture confirms that false pass and separately mutates each of eight actual returned AST kind fields: all seven siblings remain equal to their snapshots. This is a confirmed permanent-test gap, not a confirmed runtime aliasing defect.
  Acceptance: Replace or supplement the ineffective deepcopy probe with direct nested mutations of actual returned values across both runs of all four carriers; prove unaffected siblings and subsequent fresh execution. Include a deliberate aliased-result control that the isolation predicate rejects. Cover relevant mutable AST/sidecar/diagnostic/resource branches with justified independent assertions, audit analogous counterpart tests and route any gaps to bounded owners. Preserve historical evidence, qualify prior cross-result claims and update the book. Run focused staged/carrier and neutral proof; runtime changes require their own reproduced defect.
  Verification: `pending` coverage repair; .1.49 owns22 diagnostic/selection assertions plus the164-assertion existing prefix in the same process. Replay: docs/knowledge/julia-staged-result-isolation-test-gap.md.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.27`
  Status: `pending`
  Goal: Make progressive parent-state evidence observe the execution state under dispatch and reject disconnected fixture assertions.
  Dependencies: Startup .3/.4/.5 and .1.52 committed; preserve progressive authority/carrier contracts and discovery boundaries.
  Evidence: test_dormant/progressive_span_dispatch_authority_test348 constructs a fresh parent_before copy; its sole later use at380 compares parent_after. Neither invocation configuration nor callback receives that object. Four row controls show independently changed state is invisible to the predicate, while the admitted carrier separately asserts actual native cursor_char_offset0 at351. This is a test-coverage gap; no runtime parent-state corruption is reproduced.
  Acceptance: Qualify or remove the disconnected assertion as runtime evidence; add focused supported-carrier checks that snapshot actual parent cursor/boundary/mark/variable/capture state across successful and failing dispatch where the neutral contract requires preservation. Prove the observation predicate rejects deliberate mutation of its actual observed state, including non-cursor fields; keep authority/resource changes separately expected. Audit corresponding peer fixtures and own any gaps. Preserve historical evidence, precise current carrier guarantees and the book; no dormant/admission or runtime change without separately owned justification and reproduction. Run focused progressive/carrier and neutral proof after startup prerequisites.
  Verification: `pending` repair; .1.52 executes184 existing matrix assertions plus12 row controls and2 selection checks. Exact replay and limits: docs/knowledge/julia-progressive-parent-state-test-gap.md.
  Commit: `pending`

- ID: `JULIA-STARTUP-READING.2.28`
  Status: `done`
  Priority: P2; after .2.22.2.
  Goal: Bound generic AST integer conversion.
  Evidence: Ast._ast_int/_ast_optional_int convert UInt64max to Int and throw InexactError; JSON3 float decoding rejects separately. Repro/impact: docs/knowledge/julia-function-projection-metadata-gaps.md.
  Acceptance: Typed SpecAstException before conversion; audit both helpers, preserve representable integers and normal carriers; focused RED/GREEN then broader admission.
  Verification tier: `focused`
  Focused checks: SpecFile decode/execute and selected dependent suites/book.
  Canonical trigger: none; broader admission deferred.
  Claim verification: none: Authored correctness assertions.
  Verification: docs/knowledge/julia-typed-ast-integer-bounds.md.
  Commit: `JULIA-STARTUP-READING.2.28: bound typed AST integer decoding`.

  TOOLBOX Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — SpecFile RED16.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Ast.jl unchecked Int conversion.
  - [x] **FIX** — Shared range guard.
  - [x] **ADDRESSED (verified)** — PASS75.
  - [x] **NO REGRESSION** — PASS3253.
  - [x] **LOCKSTEP** — Book/card.

- ID: `JULIA-STARTUP-READING.2.29`
  Status: `done`
  Goal: Unblock .2.28 by preserving maintained-reference admissions while removing the generated scope ledger from current tracking.
  Acceptance: Preserve prior fingerprints, scope membership and owners under the accepted ADR0139 checks. Retain authored admission inputs, derive any indexes locally, reject forced additions, test staged corruption and pass canonical CI. Existing history work retains its owners.
  Verification tier: `canonical`
  Focused checks: Scope controls, staged and forced-add checks, book and integrity.
  Canonical trigger: scope and artifact gate migration.
  Claim verification: none: Contract and preservation assertions.
  Verification: Source preservation, staged corruption, forced adds, history inputs and book pass; canonical receipt required.
  Commit: `JULIA-STARTUP-READING.2.29: migrate reference-scope admissions`.

## Current Frontier

Julia .2.1.1, .2.2.1, .2.4.1, .2.5.1, .2.5.3, .2.6.1, .2.7.1, .2.10.1, .2.11.1, .2.12.1, .2.13.1 and .2.13.3 pass focused checks.

| Order | Leaf | Status | Why next |
| --- | --- | --- | --- |
| 1 | `JULIA-STARTUP-READING.2.16.8` | `pending` | Reconcile observed shape evidence in peer runtimes. |

## Decisions

- `2026-09-12` .3.2: The director answers Granted to the concrete one-time Julia reading-only canonical CI/receipt exception. ADR0117 records its exact scope; both .3.1 audits reexecute, only Julia reading parents close, all 80 repair nodes and later verification requirements remain.

- `2026-09-11` .5 disposition: The director answered Granted to the complete .5.1 proposal. ADR0116 records both exact aggregate line limits and the .13-only focused exception; containment .13 implements and verifies the approved boundary. The historical proposal below remains unchanged.

- `2026-09-11` .1.37: The first normal hook catches Knowledge72065/72000. Preserve all68 new checkpoint lines exactly under Reading evidence .1.37 and replace only those uncommitted additions with three direct card pointers. This restores72000 without altering old evidence or any control. .5 owns a coherent remaining-Julia capacity plan before further source reading.

- `2026-09-11` .4 closeout: The director answers YES to .12 capacity and its one-time focused exception. ADR0115 implements the finite allowance and records proportionate governance.

- `2026-09-11`: Prepare one finite remaining-Julia allowance, with all other ceilings unchanged; record the proposed verification exception before asking. Earlier waivers do not extend automatically.
- `2026-09-11`: Keep Julia execution evidence in this separate bounded member; the startup file has insufficient room for the full plan. No aggregate/member/control change.
- `2026-09-11`: Use52 exact groups with per-child source digests; store source identities in Git and scopes here rather than duplicating an unbounded inventory.

## Open Questions

- `2026-09-12` .3.2 resolved: explicit Granted approval authorizes only the recorded ADR0117 Julia reading closeout.

- None for source ownership. Future history capacity belongs to .4 and has no automatic increase authorization.

## Blockers

- `2026-09-12` .3.2 resolved under explicit ADR0117 approval. The dependency-build conflict remains .80-owned; it no longer blocks this approved reading-only closeout.

- Current .5 blocker resolved by director-approved ADR0116 / containment .13. Julia .1.38 may resume after the clean commit; older capacity observations below are historical.

- `2026-09-11` .1.37: Knowledge uses its72000-line ceiling after exact checkpoint routing. .5 is the next bounded capacity-planning leaf; .1.38 awaits its disposition. ADR0115 covers history only and grants no new exception.

- `2026-09-11` .4 closeout: The .12 capacity decision below is resolved by ADR0115 and verified admission. Julia .1.4 resumes; actual per-leaf pressure checks remain.

- `2026-09-11`: Pending .12 needs the six exact capacity controls and explicit proposed one-time canonical-receipt boundary. After this intake CHANGES is 455 lines; the next ordinary seven-line reading record would require a disallowed archive.
- None for the first reading group at decomposition. Later mandatory rollovers require .4 before exceeding unchanged history limits.
- Source repairs retain startup prerequisites; those dependencies do not block source reading.

## Verification Log

- `2026-11-30` .2.17.1: Julia 1,643 focused assertions retain twenty existing digests.

- `2026-11-25` .2.22.2:692 GREEN after267/425; direct3131, neutral/preservation3/book PASS.

- `2026-11-25` .2.22.1:1918 GREEN after599/1319; direct1213, neutral, preservation4/book PASS; broader deferred.

- `2026-11-25` .2.24.1: Nine callers; frozen546 GREEN after72 RED/474 controls; direct537, neutral/preservation/book PASS; broad deferred.

- `2026-09-12` .3.2: Julia .3.2 closes all 52 reading groups under explicit ADR0117 approval. Audit d62999c12 and its fresh replay verify 95 baseline-identical files (75,984 lines / 2,693,170 bytes), 52 committed scopes and activations, 122 fact cards and 80 pending repair nodes. Recorded component proof passes 12,903 assertions, storage checks for 22 owners and five package trees, primary CLI conformance and 105 corpus fixtures. All repairs and later verification requirements remain open. Lua startup .3.6 decomposition is next; full-codebase reading, formal book reconciliation and policy review remain incomplete.

- `2026-09-12` .3.1: Julia .3.1 independently audits all52 committed reading records and first-parent activations,95 baseline-identical files/75984 lines/2693170 bytes,122 fact cards and27 repair roots/80 pending nodes. Complete unchanged Julia component proof passes12903 assertions,22/5 storage,primary CLI and105/105 corpus. No source, dependency or gate changes; all repairs remain open. Reading .1/.3/startup .3.5 stay open pending .3.2: canonical CI conflicts with the unimplemented PGEN/RGX build-on-update directive, so a concrete one-time reading-only exception awaits a new director decision.

- `2026-09-11` .1.52: Julia .1.52 completes write and dormant progressive-authority consumers: all52/52 groups, 75984 lines/2693170 bytes and95 files are physically read. Complete write406, authority210 and admitted carrier62 pass678 assertions; write105, progressive116/public60 and typed14/0/231 checks pass. Four parent-state fixture comparisons observe no dispatched state; new .2.27 owns actual-state coverage, with14 diagnostic/selection controls alongside184 existing assertions. Actual native cursor proof remains valid; no runtime corruption is reproduced. All repairs remain open; independent .3 closeout and Lua/supporting reading still follow.

- `2026-09-11` .1.51: Julia .1.51 completes Unicode negative/routes, binding and variadic consumers, then reads write-vivification1–453: 51/52 groups, 74925 lines/2652127 bytes and 93 complete files. Classifier1674, routes81, negative1946, binding61, variadic55 and three complete write testsets362 pass4179 assertions. Neutral Unicode806/9/8/2, binding11/7/6/8, callable3/9/7 and write105 checks pass. Variadic emitted evidence is payload reconstruction, not independent host execution. All repairs remain open; .1.52 completes write and dormant progressive-authority reading.

- `2026-09-11` .1.50: Julia .1.50 completes staged/lifecycle/typed-source/classifier/Unicode-identity consumers and reads negative-isolation1–218: 50/52 groups, 73425 lines/2596767 bytes and 89 complete files. Complete staged491, lifecycle103, typed127, classifier1674 and identity130 pass2525 assertions, including fresh emitted Unicode execution. Neutral staged123/public129, typed14/0/231, Unicode806/9/8/2 and lifecycle14 checks pass. Carrier and diagnostic boundaries are qualified; all prior repairs including .2.26 remain open. .1.51 completes Unicode and continues binding/variadic/write consumers.

- `2026-09-11` .1.49: Julia .1.49 reads staged-enrichment800–2299: 49/52 groups, 71925 lines/2542120 bytes and 84 complete files. Fifteen complete testsets pass450 assertions; staged123/public129 and typed14/0/231 checks pass. A separate22-assertion diagnostic shows the deepcopy isolation check passes deliberately aliased results, while mutations of eight actual returned ASTs preserve their siblings. New .2.26 owns permanent coverage correction and counterpart audit; no runtime alias defect is established. All prior repairs remain open; .1.50 completes staged and continues lifecycle/source/Unicode consumers.

- `2026-09-11` .1.48: Julia .1.48 completes emitter/loader consumers and reads staged-enrichment1–799: 48/52 groups, 70425 lines/2480086 bytes and 84 complete files. Emitter65, loader82 and three complete staged testsets61 pass 208 assertions. Actual emitted hosts cover eight accepted corpus fixtures, ten families, format-before-payload rejection and corrupt payload errors. Neutral generated, native-resolution14/9/4 and staged123/public129 checks pass. Production enrichment test bodies remain partial; all repairs remain open and .1.49 continues staged800–2299.

- `2026-09-11` .1.47: Julia .1.47 completes static graph/remaining targets, semantic admission and source-alias consumers, then reads emitter1–65: 47/52 groups, 68925 lines/2424825 bytes and 82 complete files. Static70/99, admission416 and aliases141 pass 726 assertions, including twelve ordered roles, all twenty query hashes and actual emitted execution. Neutral semantic6/20/128, typed14/0/231 and language250/105+1/126 pass. Positive fixtures do not close mixed-slot, entry, selector, callback or budget repairs. Emitter reading remains partial; .1.48 continues emitter/loader/staged consumers.

- `2026-09-11` .1.46: Julia .1.46 completes observation routes, capture, projection and source-foundation consumers, then reads static-graph1–109: 46/52 groups, 67425 lines/2368497 bytes and 78 complete files. Kernel100, capture66, projection157, routes51 and source135 pass 509 assertions, including fresh emitted modules and an isolated Julia host. Neutral semantic6/20/128 and generated-source governance pass. Runtime events match the twentieth digest; action-callback .2.6 and shared budget .82 remain open with every other repair. Static-graph reading is partial; .1.47 continues static/admission/source consumers.

- `2026-09-11` .1.45: Julia .1.45 completes staged-call, compilation and three query consumers, then reads observation-routes1–149: 45/52 groups, 65925 lines/2312746 bytes and 74 complete files. Six suites pass759 assertions: compilation85, call core79, staged62, kernel100, traversal118 and public315. Neutral semantic6/20/128 remains rollout9/0 and admission6/0. Static hashes and rejected-request fixtures do not close shared budget .82 or other repairs. Runtime-route bodies remain partial; .1.46 continues observation/source/static consumers.

- `2026-09-11` .1.44: Julia .1.44 finishes runtests and semantic call-core consumers, then reads staged-call1–42: 44/52 groups, 64425 lines/2252996 bytes and 69 complete files. Main396 and semantic core79 pass475 assertions, including exact105/105 native corpus output. Neutral semantic6/20/128 remains rollout9/0 and admission6/0. Core projection preserves18/16 identity and detached source evidence; its regex fixture does not close .2.15. AST JSON roundtrip is distinct from source/metadata validation. All repairs remain open; .1.45 continues staged/query/observation consumers.

- `2026-09-11` .1.43: Julia .1.43 reads runtests2465–3964: 43/52 groups, 62925 lines/2196720 bytes and 67 complete files. Sixteen complete testsets pass 138 assertions across strings/numbers, arrays/harrays, governed helper/capture fixtures, controls/functions/callbacks, cursor state, diagnostics and native trace. Neutral scalar55/18, binding11/7/6/8, typed14/0/231 and logical8/0/26 pass. Frontend trace executes the function-source parser; native diagnostics remain distinct from primary phase-only errors. All repairs remain open; .1.44 continues main and semantic-call test reading.

- `2026-09-11` .1.42: Julia .1.42 reads runtests965–2464: 42/52 groups, 61425 lines/2149604 bytes and 67 complete files. Ten complete testsets pass 419 assertions across CLI failure/trace, ActionIR, registries, compiled descriptors, matching, interpreter and core values. Neutral staged123/public129, binding11/7/6/8 and write-vivification105 checks pass. Descriptor fixtures construct neutral definition dictionaries; this replay excludes incomplete string/numeric tests. All repairs remain open; .1.43 continues runtests2465–3964.

- `2026-09-11` .1.41: Julia .1.41 completes cursor execution/normalization/options and reads runtests1–964:41/52 groups,59925 lines/2096851 bytes and67 complete files. Cursor104/353/53 and complete main-prefix145 pass655 assertions. Neutral cursor74files/8/0/60 passes; independent ten-family primary CLI process proof passes. The governed notes rollover preserves212 lines/13215 bytes from clean523c14ecb source244–455, prior records and exact archived queries. All repairs remain open; .1.42 continues runtests965–2464.

- `2026-09-11` .1.40: Julia .1.40 completes root admission/core/routes and cursor admission/descriptor, then reads cursor execution1–109:40/52 groups,58425 lines/2044112 bytes and64 complete files. Root137/79/57, cursor104/917/104 and source-emitter65 pass1463 assertions. Neutral root7/0/54, cursor74files/8/0/60 and generated-contract checks pass. Loaded descriptor source IDs remain intentional; cursor emitted-text checks are distinct from actual emitted execution. All prior repairs remain open; .1.41 follows with a governed engineering-notes rollover.

- `2026-09-11` .1.39: Julia .1.39 completes recognition, recursive-observation and repeated-result consumers and reads root admission1–344:39/52 groups,56925 lines/1991460 bytes and59 complete files. Recognition207/observation30/repeated162/root137/typed127 pass663 assertions; neutral recognition138/250/58, typed14/0/231, repeated8/0/54 and root7/0/54 pass. Source distinguishes direct private effect validation, detached observation, offline emitted repetition and entry-lifecycle root selection. Root source after344 remains unread. All prior repairs remain open; .1.40 is next.

- `2026-09-11` .1.38: Julia .1.38 completes stdio, progressive-dispatch and punctuation consumers and reads recognition1–469:38/52 groups,55425 lines/1938280 bytes and56 complete files. Fresh stdio170/progressive62/punctuation55/recognition207 pass494 assertions; neutral transport35/10/10/76, progressive9/9/116 plus public6/12/10/60, recognition138/250/58 plus public3/26/45 and guide1/14/18, and punctuation6/4/6 pass. Emitted progressive execution is independent; punctuation reconstructs emitted payload data. Private recognition controls do not close effect/preflight defects. All prior repairs remain open; .1.39 is next.

- `2026-09-11` .5 disposition: Containment .13 changes two exact registry scalars under ADR0116;20 production threshold and24 authorization controls pass. Prior evidence and complete actual-plus-reserve checks govern landing with normal doctrines and the explicit .13-only focused exception. Reading remains37/52; .1.38 is next.

- `2026-09-11` .5.1: Julia .5.1 prepares two finite evidence-capacity controls for containment .13: Knowledge lines72000→79000 and decision lines12000→13000, with an explicit .13-only focused-verification request awaiting the director. No limit or exception is applied. The36 unconstrained reading commits add5279 Knowledge lines/315921 bytes/25 files, peak316/17674/1;20 finite units project78320 lines, while all other controls retain capacity. Decision records11997/12000 require a486-line reserve; full current-plus-reserve proof fits both proposed ceilings. Julia reading remains37/52 groups,53925 lines/1880598 bytes and53 complete files; .1.38 awaits verified capacity disposition. All source, prior evidence and repairs remain unchanged.

- `2026-09-11` .1.37: Julia .1.37 completes MCP admission and dispatch consumers and reads stdio1-229: 37/52 groups, 53,925 fragments /1,880,598 bytes and fifty-three complete files. Existing binding53/dispatch145/stdio170/admission257 pass625 assertions, including the actual focused owners referenced by admission markers. Neutral transport35/10/10/76, admission5/5/6/6/141 and check-only generated binding120030 bytes pass. Source distinguishes all20 native identity cases, real registry/lifecycle proof and focused cancellation/failure seams. Stdio source after229 remains unread. No new confirmed defect or closure; Julia patterns .2.4, shared precedence .36, budget .82 and all prior repairs remain. Knowledge72065/72000 initially blocked landing;68 checkpoint lines are preserved exactly in the task with three card pointers, reaching72000. Julia .5 owns finite capacity planning before .1.38; no full component/canonical gate or dependency build ran.

- `2026-09-11` .1.36: Julia .1.36 completes logical-helper, map-leaves mutation and MCP binding consumers and reads MCP admission1-304: 36/52 groups, 52,425 fragments /1,825,930 bytes and fifty-one complete files. Existing logical232/map-leaves496/binding53/admission257 pass1038 assertions. Neutral mutation167/592, write105, logical8/0/26, MCP admission5/5/6/6/141 and transport35/10/10/76 pass. Exact source distinguishes all in-process logical arity rows from one emitted negative and the map-leaves18-row plus set_key guard controls. Admission source after304 remains unread. No new confirmed defect or closure; prior repairs and source/history remain. Julia .1.37 is next; no full component/canonical gate or dependency build ran.

- `2026-09-11` .1.35: Julia .1.35 completes gap-capture consumer reading and reads logical-helper tests1-196: 35/52 groups, 50,925 fragments /1,769,789 bytes and forty-eight complete files. Complete gap319 and logical232 consumers pass551 assertions. Neutral gap9/0/63 with public8/15/10/34 and logical8/0 with26 mutations pass. Physical source distinguishes independent emitted-host/role-ledger proof and the logical ActionBlock truth fixture; source after logical196 remains unread. No new confirmed defect or repair closure. All prior repairs, source/history and ADR0115 controls remain. Julia .1.36 is next; no full component/canonical gate or dependency build ran.

- `2026-09-11` .1.34: Julia .1.34 completes callable, named-mark, diagnostic and duplicate-slot consumers and reads gap tests1-319: 34/52 groups, 49,425 fragments /1,721,486 bytes and forty-seven complete files. Five existing consumers pass1017 assertions; actual callable diagnostic controls pass12. The diagnostic codeblock fixture uses an eager block; .2.25 owns permanent typed-literal coverage while native/generated literal printing is correct and inert. All five neutral checks pass. Governed CHANGES rollover preserves213 clean lines/12545 bytes in4979-6e4108166552; root251 lines and collection34 files remain within unchanged ADR0115. All prior repairs and source/history evidence remain. Julia .1.35 is next; no full component/canonical gate or dependency build ran.

- `2026-09-11` .1.33: Julia .1.33 completes Validator and Trace and reads callable-codeblock tests1-669: 33/52 groups, 47,925 fragments /1,665,590 bytes and forty-three complete files. Fresh frontend/trace/callable/gap1201 and diagnostic162 assertions pass; selection1 is separate. Reconstructed named/null selectors wrongly choose anonymous slots under .2.23; terminal-LF function/parameter names bypass full identifier checks under .2.24. Native trace invalid-config controls preserve a reset-file sentinel. Neutral callable23 mutations, gap9/0/63 plus public8/15/10/34 and duplicate7/0/59 pass. All prior repairs, source, history and ADR0115 controls remain. Julia .1.34 is next; no full component/canonical gate or dependency build ran.

- `2026-09-11` .1.32: Julia .1.32 completes UnicodeRuleLabel and UserFunctionDefinitionShell and reads Validator1-640: 32/52 groups, 46,425 fragments /1,612,089 bytes and forty-one complete files. Fresh frontend/staged/callable/classifier2536 and diagnostic118 assertions pass; selection1 is separate. Five malformed projected metadata cases reach runtime under new .2.22.1-.3; three compact regex-brace cases isolate downstream balance .2.21.3. Thirteen metadata and eight lifecycle controls preserve valid and rejecting comparisons. Neutral callable3/9/7 passes. All prior repairs, source, history and ADR0115 controls remain. Julia .1.33 is next; no full component/canonical gate or dependency build ran.

- `2026-09-11` .1.31: Julia .1.31 completes spec/Parser and reads all806 UnicodeRuleLabel ranges through822: 31/52 groups, 44,925 fragments /1,557,946 bytes and thirty-nine complete files. Fresh Unicode1755/frontend224 and lexical116 assertions pass; selection1 is separate. Body-fluent adapter loss extends .2.19, compact quoted arguments belong to .2.20 and outer regex-brace truncation to .2.21. Eighteen controls distinguish seven limitations from eleven comparisons; unterminated blocks still reject. Shared .52.2/.54.3 retain counterpart ownership. Neutral Unicode806/9/8/2 passes. All prior repairs, source, history and ADR0115 controls remain. Julia .1.32 is next; classifier functions remain unread and no full component/canonical gate or dependency build ran.

- `2026-09-11` .1.30: Julia .1.30 completes spec/Ast and reads spec/Parser1-692: 30/52 groups, 43,425 fragments /1,517,252 bytes and thirty-eight complete files. Fresh original frontend224 plus lifecycle103 and suffix54 assertions pass; one exact test-selection assertion is separate. Unsupported inline/body/E suffixes disappear before default/strict validation; I/arrow/separate-raw controls reject. Julia .2.19 owns complete member consumption and supported-route/public repair. Explicit-return comparison corrects a probe expectation without a runtime defect. All prior repairs, source, history and ADR0115 controls remain. Julia .1.31 is next; no full component/canonical gate or dependency build.

- `2026-09-11` .1.29: Julia .1.29 completes SemanticStaticProjection and SourceEmitter and reads spec/Ast1-101: 29/52 groups, 41,925 fragments /1,469,930 bytes and thirty-seven complete files. Fresh emitter65/semantic389 and seven selector controls99 assertions pass. Regex/action/label-substring decoys make typed unindexed edges report indexed metadata and selects_regex relations; Julia .2.18 owns typed projection and supported-route/public repair. Both neutral semantic6/20/128 and generated-source checks pass. All prior repairs, source, history and ADR0115 controls remain. Julia .1.30 is next; no full component/canonical gate or dependency build.

- `2026-09-11` .1.28: Julia .1.28 completes SemanticQuery and SemanticRuntimeProjection and reads SemanticStaticProjection1-954: 28/52 groups, 40,425 fragments /1,419,791 bytes and thirty-five complete files. Fresh semantic1,286 and diagnostic67 assertions pass. Valid mixed parent/structural slot order can reject semantic construction; single-rule or unused-function sources omit entry explanations. Julia .2.16/.2.17 own separate implementation and public proof. Missing-rule and out-of-range-slot diagnostics remain distinct under startup .23. Neutral semantic6/20/128 passes. All prior repairs, source, history and ADR0115 controls remain. Julia .1.29 is next; no full component/canonical gate or dependency build.

- `2026-09-11` .1.27: Julia .1.27 completes SemanticIndex and reads SemanticQuery1-1370: 27/52 groups, 38,925 fragments /1,368,638 bytes and thirty-three complete files. Fresh semantic1,063 and budget26 assertions pass; six full Julia/neutral responses agree while exposing explain relation/depth overruns and a premature page-budget warning. Shared startup .82.1-.82.4 own contract expectations, neutral repair, bounded backend implementation and transport/public proof. Neutral semantic6/20/128 passes. All prior repairs, source, history and ADR0115 controls remain. Julia .1.28 is next; no full component/canonical gate or dependency build.

- `2026-09-11` .1.26: Julia .1.26 completes SemanticCallProjection and SemanticCompilationOutcome and reads SemanticIndex1-513: 26/52 groups, 37,425 fragments /1,316,130 bytes and thirty-two complete files. Fresh semantic1,063 and diagnostic92 assertions pass; three public queries cite grouped/whitespace matcher text for real action calls. New Julia .2.15 owns source correlation; startup .67.2 retains the null aggregate binding source despite correct Julia array-call traversal. Neutral semantic6/20/128 passes. All prior repairs, source, history and ADR0115 controls remain. Julia .1.27 is next; no full component/canonical gate or dependency build.

- `2026-09-11` .1.25: Julia .1.25 completes UnicodeCaseMapping and reads SemanticCallProjection1-1011: 25/52 groups, 35,925 fragments /1,264,877 bytes and thirty complete files. Final Sigma uses original code points and generated properties; call projection retains typed ownership, staged authority and deterministic call/binding evidence. Fresh casing39 plus semantic530 assertions pass, alongside Unicode regeneration and semantic6/20/128. The unchanged empty-function guard remains startup .22-owned; all prior repairs, source, history and ADR0115 controls remain. Julia .1.26 is next; no full component/canonical gate or dependency build.

- `2026-09-11` .1.24: Julia .1.24 reads UnicodeCaseMapping1844-3343: 24/52 groups, 34,425 fragments /1,219,544 bytes and twenty-nine complete files. Both mapping tables and all158 cased ranges are read; case-ignorable ranges reach U+0605. Fresh Unicode regeneration preserves1563/1581 mappings,158/464 ranges,12 fixtures and every generated byte. Julia casing39 remains .1.22/194265ff4 evidence against unchanged source. No new defect or repair closure; all prior repairs, source, history and ADR0115 controls remain. Julia .1.25 is next; no full component/canonical gate or dependency build.

- `2026-09-11` .1.23: Julia .1.23 reads UnicodeCaseMapping344-1843: 23/52 groups, 32,925 fragments /1,178,390 bytes and twenty-nine complete files. Lower mappings are fully read through U+1E921; upper mappings reach U+03B7. Fresh neutral regeneration preserves1563/1581 mappings,158/464 property ranges,12 fixtures and every generated byte. Julia casing39 remains .1.22/194265ff4 evidence against unchanged source. No new defect or repair closure; all prior repairs, source, history and ADR0115 controls remain. Julia .1.24 is next; no full component/canonical gate or dependency build.

- `2026-09-11` .1.22: Julia .1.22 completes StagedAstEnrichment/Declaration and reads UnicodeCaseMapping1-343: 22/52 groups, 31,425 fragments /1,137,243 bytes and twenty-nine complete files. Existing casing39/typed127/staged491 assertions pass657 plus selection1; private diagnostic/call51 and neutral Unicode/typed231/staged123/public129 checks pass. Three diagnostic-byte overruns now have .2.14 repair ownership coordinated with Dart .2.17.1; maximum call exhaustion correctly rejects. All prior repairs, source, history and ADR0115 controls remain. Julia .1.23 is next; no full component/canonical gate or dependency build.

- `2026-09-11` .1.21: Staged registry intake; exact record and replay in the .2.13 Knowledge card.

- `2026-09-11` .1.20: Julia .1.20 completes RecognitionTransaction, SemanticObservation and SourceLocation and reads StagedAstEnrichment1-488: 20/52 groups, 28,425 fragments /1,031,542 bytes and twenty-seven complete files. Existing recognition207/typed127/observation66/routes51/staged491 assertions pass (942 plus helper-selection1); neutral typed231, semantic6/20/128 and staged123/public129 pass. Two isolated-harness omissions are corrected by the saved complete dependency-order recipe. No new defect is established; all prior repairs, source, history and ADR0115 controls remain. Julia .1.21 is next; no full component/canonical gate or dependency build.
- `2026-09-11` .1.19: Julia .1.19 completes Interpreter and Matching and reads RecognitionTransaction1-821: 19/52 groups, 26,925 fragments /983,846 bytes and twenty-four complete files. Existing matching60/diagnostics7/slots121/recognition207/gap319 assertions pass (714 plus selection1); low-level selected-slot mode diagnostic28 isolates miss-before-validation. New .2.12 owns mode preflight; startup .38 retains transaction misuse census despite the positive Julia invalidation guard. Neutral recognition138/250/58 and gap63/public34 pass. All prior repairs, source, history and ADR0115 controls remain. Julia .1.20 is next; no full component/canonical gate or dependency build.
- `2026-09-11` .1.18: Julia .1.18 reads Interpreter7616-9115: 18/52 groups, 25,425 fragments /937,035 bytes and twenty-two complete files. Existing core4/capture2/scope3/cursor17/marks13/diagnostic82/logical232/typed127/write406 assertions pass (886 plus selection1); slice diagnostics pass174 Julia and44 Perl assertions. Typed integer clipping is correct; new .2.11 owns input_slice arity, .2.9 retains float conversion and startup .60.2 owns measured reference count fallbacks. Neutral logical26/typed231/write105 mutations pass. All prior repairs, source, history and ADR0115 controls remain. Julia .1.19 is next; no full component/canonical gate or dependency build.
- `2026-09-11` .1.17: Julia .1.17 reads Interpreter6116-7615: 17/52 groups, 23,925 fragments /889,323 bytes and twenty-two complete files. Existing scalar-text5/numeric4/string-numeric14/array2/hash1/tree2/uniform61/mutation496 assertions pass (585 plus selection1); numeric/range diagnostics pass128 Julia and64 Perl assertions. New .2.9/.2.10 own finite-number loss/wrapping and unsafe range arithmetic; startup .55.2/.60.2 retain cross-backend coordination. Neutral numeric55/18 and uniform11/7/6/8 pass. All prior repairs, source, history and ADR0115 controls remain. Julia .1.18 is next; no full component/canonical gate or dependency build.
- `2026-09-11` .1.16: Julia .1.16 reads Interpreter4616-6115: 16/52 groups, 22,425 fragments /841,618 bytes and twenty-two complete files. Existing array2/hash1/function9/tree2/callable125/contextual118/construction239/mutation496 assertions pass (992 plus selection1); nine native/reconstructed callback cases pass84 diagnostic assertions. New .2.8.1/.2.8.2 own false helper-name recursion and lost bound callback identity. Neutral callable23, mutation167+592 and write105 checks pass. All prior repairs, source, history and ADR0115 controls remain. Julia .1.17 is next; no full component/canonical gate or dependency build.
- `2026-09-11` .1.15: Julia .1.15 reads Interpreter3116-4615: 15/52 groups, 20,925 fragments /794,451 bytes and twenty-two complete files. Existing marker1/control6/function9/cursor17/progressive62/staged491/recognition207 assertions pass (793 plus selection1); token preflight diagnostic80 proves child execution before missing/repeated/post-commit rejection across four public routes. Neutral progressive116/public60, staged123/public129 and recognition138/250/58 pass. New .2.7.1/.2.7.2 own preflight and static-sequence/carrier recurrence; all prior repairs, source, history and ADR0115 controls remain. Julia .1.16 is next; no full component/canonical gate or dependency build.
- `2026-09-11` .1.14: Julia .1.14 reads Interpreter1616-3115: 14/52 groups, 19,425 fragments /743,537 bytes and twenty-two complete files. Existing rule39/control6/emitter65/capture66 assertions pass (176 plus selection1); the 108-assertion public observer diagnostic isolates action-child exception identity loss across four routes. Neutral semantic6/20/128, rollout9/0 and admission6/0 pass. New .2.6.1/.2.6.2 own passthrough repair and supported-route recurrence; all prior repairs, source, evidence and ADR0115 controls remain. Julia .1.15 is next; no full component/canonical gate or dependency build.
- `2026-09-11` .1.13: Julia .1.13 reads Interpreter116-1615: 13/52 groups, 17,925 fragments /694,012 bytes and twenty-two complete files. Existing diagnostics7/typed127/recognition207/observation30/gap319/options53 assertions pass (743); neutral typed231 and recognition138/250/58 pass. Runtime state, recognition/gap adapters and typed projections reconcile with Knowledge while effect repair .2.3 remains open. Governed notes rollover preserves213 lines/12898 bytes as segment4979; prior history and ADR0115 limits remain unchanged. Julia .1.14 is next; no full component/canonical gate or dependency build.
- `2026-09-11` .1.12: Progressive authority intake; exact record and replay are linked from the .2.5 Knowledge card.
- `2026-09-11` .1.11: Julia .1.11 completes McpWire and StagedParserRegistry and reads UserFunctionDefinitionParser through 231: 11/52 groups, 14,925 fragments /601,796 bytes and twenty complete files. Existing registry39/descriptor28/trace28/function-parser7/stdio170/variadic55 assertions pass (327 total); neutral staged123/public129 and MCP35/10/10/76 pass. Narrow function-body adapter and general-v2 authority remain separate; source-driven shell parsing and strict wire framing reconcile with Knowledge. All source, prior evidence, repairs and ADR0115 controls remain. Julia .1.12 is next; no full component/canonical gate or dependency build.
- `2026-09-11` .1.10: Julia .1.10 completes McpContract, McpContractRuntime and McpServer, and reads McpWire through 55: 10/52 groups, 13,425 fragments /549,293 bytes and eighteen complete files. Existing MCP binding53/dispatch145/stdio170 pass (368 assertions); native pattern20 and order12 diagnostics plus neutral pattern8 outcomes isolate the documented boundaries. Pending Julia .2.4.1/.2.4.2 own full-pattern matching; startup .36 retains validation precedence. Generator and neutral transport35/10/10/76 remain green. All source, prior evidence, repairs and ADR0115 controls remain. Julia .1.11 is next; no full component/canonical gate or dependency build.
- `2026-09-11` .1.9: Julia .1.9 reads McpContract lines 373-1002: 9/52 groups, 11,925 fragments /484,254 bytes and fifteen complete files. Check-only generation confirms 120,030 source bytes; independent decoding verifies the 82,882-byte bundle digest. Existing binding tests pass 53 assertions and neutral transport passes 35 frames /10 raw inputs /10 lifecycle cases /76 rejected mutations. Generated schema, frame and policy data reconcile with their neutral authority. All source, prior evidence, repairs and ADR0115 controls remain. Julia .1.10 is next; no full component/canonical gate or dependency build.
- `2026-09-11` .1.8: Julia .1.8 completes CorpusManifest and SpecLoader, and reads McpContract through 372: 8/52 groups, 11,295 fragments /418,734 bytes and fifteen complete files. Existing controlled-corpus58, loader82, MCP-binding53 and cursor-option53 assertions pass (246 total); the generator verifies120,030 source bytes and neutral resolution remains14/9/4. Corpus selection/loading, historical counts and removed-option teaching reconcile with current source. All source, prior evidence, repairs and ADR0115 controls remain. Julia .1.9 is next; no complete component/canonical gate or dependency build.
- `2026-09-11` .1.7: Julia .1.7 completes CompiledSpec and reads CorpusManifest through 161: 7/52 groups, 10,071 fragments /353,238 bytes and thirteen complete files. Existing recognition207, observation30, mutation496, write406 and manifest20 assertions pass (1,159 total); native/causal25 and reference11 diagnostic assertions isolate forbidden recognition writes and omitted structural observation edges. Pending .2.3.1-.2.3.3 own graph reconciliation, enforcement and carrier proof; reference E-only omission stays startup .27-owned. All sources, prior evidence, repairs and ADR0115 controls remain. Julia .1.8 is next; no complete component/canonical gate or dependency build.
- `2026-09-11` .1.6: Julia .1.6 completes FunctionRegistry and the primary CLI, and reads CompiledSpec through 521: 6/52 groups, 8,571 fragments /296,130 bytes and twelve complete files. Registry 23, compiled state 41, root selection 79 and variadic 55 assertions pass (198 total); the ten-family primary CLI process checker passes. Canonical phase traces remain separate from native internal traces; current registry metadata and compiled-state boundaries reconcile with Knowledge. All source, earlier evidence, pending repairs and ADR0115 controls remain; Julia .1.7 is next, with no complete component/canonical gate or dependency build.
- `2026-09-11` .1.5: Julia .1.5 completes ActionParser and CallableContract, and reads FunctionRegistry through 94: 5/52 groups, 7,071 fragments /248,648 bytes and ten complete files. Existing contextual 118 / registry 23 / variadic 55 assertions pass (196 total); eight native normalization outcomes also pass, including idempotence for all four valid forms. Normalization traverses retained switch and callable bodies, so prior selector/contract visitor gaps remain precisely scoped and repair-owned. Staged/progressive/nested-write facts and registry metadata reconcile with current source. All source, earlier evidence and ADR0115 controls remain; Julia .1.6 is next, with no complete component/canonical gate or dependency build.
- `2026-09-11` .1.4: Julia .1.4 completes ActionContracts and reads ActionParser through 1138: 4/52 groups, 5,571 fragments /197,138 bytes and eight complete files. Existing parser 74 / resolver 40 / callable 482 assertions pass. Five four-carrier switch controls and ten causal resolver cases confirm retained-body omission and last-default replacement; .2.2.1/.2.2.2 own normative reconciliation, repair and carrier/public proof. The shared Perl oracle qualifies non-branch behavior; its initial E-only carrier reuses startup .27. All source bytes, prior repairs and approved ADR0115 capacity remain. Julia .1.5 is next; no complete component/canonical gate or dependency build.
- `2026-09-11` .4 closeout: Approved containment .12 / ADR0115 admits four extra archive slots per history through six exact limits. The governed change-history rollover preserves 217 lines /13,128 bytes from clean 107170da7; all prior history and unrelated controls remain exact. Production-validator proof passes 44 threshold and 22 authorization cases under the explicit one-time focused exception. Julia reading remains 3/52 groups and seven complete files; .1.4 is next. All parser repairs, startup prerequisites and future canonical/push requirements remain.

- `2026-09-11` .4.1: Julia reading remains 3/52 groups, 4,071 fragments /145,809 bytes and seven complete files. Julia .4.1 prepares four extra archive slots per history for the remaining reading/closeout envelope; six proposed controls leave root, segment and aggregate limits unchanged. Independent models agree on eight rollovers and preserve all history. Pending containment .12 owns implementation and its requested one-time canonical exception; approval is not assumed. Julia .1.4 waits behind that decision. The callable selector gap and all prior repairs remain open.
- `2026-09-11` .1.3: Julia .1.3 completes ActionAst and reads ActionContracts through 766: 3/52 groups, 4,071 fragments /145,809 bytes and seven complete files. Twenty causal controls prove callable bodies bypass retired array/hash selector validation across native, reconstructed, generated-plan and in-process emitted-module routes; .2.1.1/.2.1.2 own repair. Existing uniform-binding 61 and projection/alias 8 pass without closing the gap. All source bytes and prior repairs remain. Julia .1.4 is next, with .4 capacity intake before history rollover.
- `2026-09-11` .1.2: Julia .1.2 finishes README, both command delegates and the facade, and reads ActionAst through line 964: 2/52 groups, 2,571 fragments /104,408 bytes and six complete files. All 452 public names are defined; both CLI help paths, 55 punctuation assertions and neutral 6/4/6 pass. The existing missing-needle contains defect remains under backlog .5; startup .41.7 owns the remaining bare README commands. Sources, Dart failures and all repairs stay unchanged. Julia .1.3 is next; .4 owns future capacity pressure.
- `2026-09-11` .1.1: Julia .1.1 completes the manifests and README lines 1–963: 1/52 groups, 1,071 fragments / 65,410 bytes and two complete files. Seven exact README examples and the primary JSON example pass on Julia 1.12.7; semantic governance remains 6/20/128, rollout 9/9 and admission 6/6. Existing startup .41.2/.41.3/.41.7 own the stale status and unmanaged-command guidance. All sources, prior repairs and Dart gate failures remain unchanged. Julia .1.2 is next; .4 owns future capacity pressure.
- `2026-09-11`: Startup .3.5.0 independently reconstructs all 95 baseline-identical paths,52 groups,146 ranges and every byte once; all child bounds/digests pass. No physical-reading credit.

## Commit Log

- `2026-11-30` .2.17.1: `JULIA-STARTUP-READING.2.17.1: explain every successful Julia entry selection`.

- `2026-11-25` .2.22.2: validate exact function source coordinates.

- `2026-11-25` .2.22.1: validate projected numeric metadata.

- `JULIA-STARTUP-READING.2.24.1: validate complete function identifiers`.

- `2026-09-12` .3.2: `JULIA-STARTUP-READING.3.2 - close verified Julia reading under approved exception`.

- `2026-09-12` .3.1: `JULIA-STARTUP-READING.3.1 - audit complete Julia reading and component proof`.

- `2026-09-11` .1.52: `JULIA-STARTUP-READING.1.52 - finish Julia source reading and own parent-state test gap`.

- `2026-09-11` .1.51: `JULIA-STARTUP-READING.1.51 - complete Unicode binding and variadic consumer reading`.

- `2026-09-11` .1.50: `JULIA-STARTUP-READING.1.50 - complete staged source and Unicode identity reading`.

- `2026-09-11` .1.49: `JULIA-STARTUP-READING.1.49 - read staged authority and own isolation test gap`.

- `2026-09-11` .1.48: `JULIA-STARTUP-READING.1.48 - read emitter loader and staged marker consumers`.

- `2026-09-11` .1.47: `JULIA-STARTUP-READING.1.47 - read static admission and source alias consumers`.

- `2026-09-11` .1.46: `JULIA-STARTUP-READING.1.46 - read runtime observation and source consumers`.

- `2026-09-11` .1.45: `JULIA-STARTUP-READING.1.45 - read semantic compilation and query consumers`.

- `2026-09-11` .1.44: `JULIA-STARTUP-READING.1.44 - finish main tests and read semantic call core`.

- `2026-09-11` .1.43: `JULIA-STARTUP-READING.1.43 - read helper capture and native trace consumers`.

- `2026-09-11` .1.42: `JULIA-STARTUP-READING.1.42 - read staged and interpreter test boundaries`.

- `2026-09-11` .1.41: `JULIA-STARTUP-READING.1.41 - read cursor and primary CLI test boundaries`.

- `2026-09-11` .1.40: `JULIA-STARTUP-READING.1.40 - read root and cursor contract consumers`.

- `2026-09-11` .1.39: `JULIA-STARTUP-READING.1.39 - read recognition observation and repeated-result consumers`.

- `2026-09-11` .1.38: `JULIA-STARTUP-READING.1.38 - read stdio progressive and recognition consumers`.

- `2026-09-11` — `LIVE-DOCUMENT-PRESSURE-CONTAINMENT.13 - admit approved Julia evidence capacity` resolves .5 and restores .1.38 after clean landing.

- `.5.1`: `JULIA-STARTUP-READING.5.1 - propose finite Julia evidence capacity`.

- `.1.37`: `JULIA-STARTUP-READING.1.37 - complete MCP admission and dispatch consumer reading`.

- `.1.36`: `JULIA-STARTUP-READING.1.36 - read logical mutation and MCP contract consumers`.

- `.1.35`: `JULIA-STARTUP-READING.1.35 - complete gap consumer reading and begin logical helper tests`.

- `.1.34`: `JULIA-STARTUP-READING.1.34 - read contract consumers and preserve callable diagnostic coverage`.

- `.1.33`: `JULIA-STARTUP-READING.1.33 - complete validator and trace reading and own identity validation gaps`.

- `.1.32`: `JULIA-STARTUP-READING.1.32 - complete function projection reading and own metadata validation gaps`.

- `.1.31`: `JULIA-STARTUP-READING.1.31 - complete parser reading and own literal boundary repairs`.

- `.1.30`: `JULIA-STARTUP-READING.1.30 - read frontend state and own discarded member suffixes`.

- `.1.29`: `JULIA-STARTUP-READING.1.29 - complete semantic and emitter reading and own selector projection`.

- `.1.28`: `JULIA-STARTUP-READING.1.28 - read semantic projections and own mixed slot and entry gaps`.

- `.1.27`: `JULIA-STARTUP-READING.1.27 - read query policy and own shared budget contract gaps`.

- `.1.26`: `JULIA-STARTUP-READING.1.26 - read semantic source authority and own regex call correlation`.

- `.1.25`: `JULIA-STARTUP-READING.1.25 - complete Unicode evaluator and read semantic call projection`.

- `2026-09-11` .1.20: `JULIA-STARTUP-READING.1.20 - read source authorities and staged execution seeds`.
- `2026-09-11` .1.19: `JULIA-STARTUP-READING.1.19 - complete matching reading and own selected-slot mode validation`.
- `2026-09-11` .1.18: `JULIA-STARTUP-READING.1.18 - read capture and storage boundaries and own input slice arity`.
- `2026-09-11` .1.17: `JULIA-STARTUP-READING.1.17 - read helper boundaries and own numeric and range repairs`.
- `2026-09-11` .1.16: `JULIA-STARTUP-READING.1.16 - read callable execution and own callback identity repair`.
- `2026-09-11` .1.15: `JULIA-STARTUP-READING.1.15 - read control dispatch and own token preflight repair`.
- `2026-09-11` .1.14: `JULIA-STARTUP-READING.1.14 - read rule execution and own observer passthrough repair`.
- `2026-09-11` .1.13: `JULIA-STARTUP-READING.1.13 - read runtime state and source projections`.
- `2026-09-11` .1.12: `JULIA-STARTUP-READING.1.12 - read child authority and own boundary repairs`.
- `2026-09-11` .1.11: `JULIA-STARTUP-READING.1.11 - read wire and staged function parser paths`.
- `2026-09-11` .1.10: `JULIA-STARTUP-READING.1.10 - read MCP runtime and own pattern validation repair`.
- Reconciled .1.7-.1.9 commit references: `3a4073ab3d458e51ce3596daf8198441e765abdd`, `1fa6cab75558de3339e17ecd799b51f0ced5b468`, `9431f6c8aeac4b95933c3683b5fa77bf5054acb0`; exact subjects/evidence remain in their done nodes and Git.
- `2026-09-11` .1.6: `JULIA-STARTUP-READING.1.6 - read function registry CLI and compiled state`.
- `2026-09-11` .1.5: `JULIA-STARTUP-READING.1.5 - read parser and callable normalization`.
- `2026-09-11` .1.4: `JULIA-STARTUP-READING.1.4 - read contracts and own attached switch omission`.
- `2026-09-11` .4 closeout: `LIVE-DOCUMENT-PRESSURE-CONTAINMENT.12 - admit approved Julia history capacity`.

- .4.1: `JULIA-STARTUP-READING.4.1 - prepare finite history capacity and verification decision`.
- .1.3: `JULIA-STARTUP-READING.1.3 - read action projection and own callable selector gap`.
- .1.2: `JULIA-STARTUP-READING.1.2 - read facade and typed action model`.
- .1.1: `JULIA-STARTUP-READING.1.1 - read package manifests and README examples`.
- Decomposition: `SESSION-STARTUP-READING.3.5.0 - freeze exact bounded Julia reading plan`.

## Changelog

- `2026-11-30` .2.17.1: Explain every successful Julia entry.

- `2026-11-25`: .2.22.2 exact lines/provenance; next .2.28.

- `2026-11-25`: .2.22.1 numeric/version guards; next .2.22.2; generic AST .2.28 owned.

- `2026-11-25`: .2.24.1 complete ASCII identifiers; next product .2.22.1.

- `2026-09-12` .3.2: Explicit ADR0117 approval closes only independently verified Julia reading; all 80 repair nodes remain open. Correct current startup frontier drift and route Lua .3.6 after clean commit.

- `2026-09-12` .3.1: Independent52-commit/95-source/122-card/80-repair audit and full Julia component proof pass. Preserve all reading parents and repairs; .3.2 retains its newly required verification decision.

- `2026-09-11` .1.52: Complete all95 Julia files/52 groups. Own progressive disconnected parent-state test gap under .2.27; preserve every earlier repair. Independent .3 closeout follows.

- `2026-09-11` .1.51: Complete Unicode/binding/variadic consumers and write1–453;51/52 groups and93 complete files. Preserve all repairs; final group .1.52 follows.

- `2026-09-11` .1.50: Complete staged/lifecycle/source/classifier/identity reading and negative1–218;50/52 groups and89 complete files. All repairs remain open; .1.51 follows.

- `2026-09-11` .1.49: Read staged800–2299;49/52 groups and84 complete files. Own confirmed isolation test gap under .2.26, preserve all prior repairs; .1.50 follows.

- `2026-09-11` .1.48: Complete emitter/loader consumers and staged1–799;48/52 groups and84 complete files. Preserve all repair and partial-production boundaries; .1.49 follows.

- `2026-09-11` .1.47: Complete static/admission/alias consumers;47/52 groups and82 complete files. Preserve all repair and metadata/execution boundaries; .1.48 follows.

- `2026-09-11` .1.46: Complete observation/source consumers;46/52 groups and78 complete files. Preserve all repair and callback/fixture boundaries; .1.47 follows.

- `2026-09-11` .1.45: Complete staged/compilation/query consumers;45/52 groups and74 complete files. Preserve all repairs and correct stale current book summary; .1.46 follows.

- `2026-09-11` .1.44: Finish main and semantic core consumers; 44/52 groups and 69 complete files. Preserve all repairs and exact105 native outputs; .1.45 follows.

- `2026-09-11` .1.43: Read main tests2465–3964; 43/52 groups and 67 complete files. Preserve all repair and producer-authority boundaries; .1.44 follows.

- `2026-09-11` .1.42: Read main tests965–2464; 42/52 groups and 67 complete files. Preserve all repairs and bounded fixture authority; .1.43 follows.

- `2026-09-11` .1.41: Complete three cursor consumers and runtests1–964;41/52 groups and67 complete files. Governed notes rollover preserves all evidence; .1.42 follows.

- `2026-09-11` .1.40: Complete five root/cursor files plus execution1–109;40/52 groups and64 complete files. Preserve all repairs; .1.41 includes the next governed notes rollover.

- `2026-09-11` .1.39: Complete recognition, observation and repeated-result consumers plus root admission1–344;39/52 groups and59 complete files. Preserve all repairs; .1.40 follows.

- `2026-09-11` .1.38: Complete three consumer files and recognition1–469;38/52 groups and56 complete files. Preserve all repairs and resume .1.39.

- `2026-09-11`: Close .5 through director-approved containment .13 / ADR0116; preserve the .5.1 proposal and all reading/repair evidence.

- `2026-09-11`: Completed .5.1 from cleand06a6f7ff; proposed finite Knowledge capacity and .13-only verification exception are reviewable in the Julia .5.1 proposal; no limits change and director decision remains pending.

- `2026-09-11`: Completed .1.37 from cleanfa4045540; MCP admission/dispatch complete, stdio prefix read,625 assertions and neutral/binding checks pass; exact Knowledge checkpoint routing resolves the initial hook overflow, all prior evidence/repairs remain and .5 capacity planning precedes .1.38.

- `2026-09-11`: Completed .1.36 from clean621551193; logical/mutation/binding complete, MCP admission prefix read,1038 existing assertions and neutral checks pass, prior evidence/repairs retained and .1.37 next.

- `2026-09-11`: Completed .1.35 from clean53641fcac; gap consumer complete/logical prefix read,551 existing assertions and neutral checks pass, all prior evidence/repair owners retained and .1.36 next.

- `2026-09-11`: Completed .1.34 from clean148606661; four consumers complete/gap prefix read, diagnostic fixture correction .2.25 owned, exact213-line change-history rollover preserved, all prior evidence retained and .1.35 next.

- `2026-09-11`: Completed .1.33 from clean a08a3db7e; validator/trace complete and callable tests read through669, null-selector .2.23 and identifier .2.24 repairs owned, prior evidence preserved and .1.34 next.

- `2026-09-11`: Completed .1.32 from clean 2ec9a1b17; classifier/function projection complete, validator prefix read, .2.22 and downstream .2.21.3 owned, earlier evidence preserved and .1.33 next.

- `2026-09-11`: Completed .1.31 from clean 71f7b176a; parser/all Unicode ranges read, .2.19 extended and .2.20/.2.21 owned, all prior evidence preserved and .1.32 next.

- `2026-09-11`: Completed .1.30 from clean d8956a25e; AST/parser prefix read, source-loss repair .2.19 owned, prior evidence preserved and .1.31 next.

- `2026-09-11`: Completed .1.29 from clean 71328d860; static/emitter source read, authored selector repair .2.18 owned, all previous evidence preserved and .1.30 next.

- `2026-09-11`: Completed .1.28 from clean 76a52994; query/observation projection and static prefix read, .2.16/.2.17 repair-owned, startup .23 evidence preserved and .1.29 next.

- `2026-09-11`: Completed .1.27 from clean 7b43a264; query reading and paired budget evidence open shared startup .82, preserve all prior source/repairs and route .1.28.

- `2026-09-11`: Completed .1.26 from clean 0a7d2cdf; semantic outcome/source reading and exact query diagnostics own .2.15, extend startup .67.2 and route .1.27 without source repairs.

- `2026-09-11`: Completed .1.25 from clean f317c6ca; Unicode evaluator and semantic prefix read,569 existing assertions pass, all repairs preserved and .1.26 next.

- `2026-09-11` .1.20: Completes transaction/source/event authorities, reads staged seed prefix and preserves exact focused harness dependencies; all repairs stay open.
- `2026-09-11` .1.19: Completes interpreter/matching reading, owns selected-slot mode preflight and preserves authority-prefix comprehension with prior repairs intact.
- `2026-09-11` .1.18: Reads capture/storage boundaries, owns input_slice arity and extends conversion/reference-count review; preserves correct typed integer clipping.
- `2026-09-11` .1.17: Reads helper boundaries, owns separate numeric/range repairs and reconciles current split teaching; all prior repairs remain open.
- `2026-09-11` .1.16: Reads callable/scope/mutation/fluent execution and owns helper callback recursion identity repair; prior defects remain open.
- `2026-09-11` .1.15: Reads value/control/helper dispatch and owns recognition-token preflight repair; earlier defects remain open.
- `2026-09-11` .1.14: Reads rule/action execution, owns observer passthrough repair and qualifies historical callback claims.
- `2026-09-11` .1.13: Reads runtime state/projections, reconciles historical claims, and preserves exact notes history through the governed rollover.
- `2026-09-11` .1.12: Completes child-authority reading, extends startup .37 with Julia evidence and owns progressive identity matching under .2.5.
- `2026-09-11` .1.11: Completes wire and narrow staged-registry reading; reconciles the separate general-v2 boundary and keeps all repairs open.
- `2026-09-11` .1.10: Completes MCP runtime/server reading, owns pattern repair and reuses precedence repair; reconciles current metadata/frontiers while preserving earlier node evidence.
- `2026-09-11` .1.6: .1.6 completes registry/CLI reading and the first compiled-state range, reconciles current facts and keeps all repairs open.
- `2026-09-11` .1.5: .1.5 completes parser/normalizer reading and qualifies registry/traversal facts without changing source or closing defects.
- `2026-09-11` .1.4: .1.4 completes the fourth exact reading group, reconciles current pointers and owns the switch finding without source repair.
- `2026-09-11` .4 closeout: Approved containment .12 closes .4; no reading credit or defect status changes.

- `2026-09-11`: .4.1 prepares the exact proposal and routes pending containment .12; no capacity or source change.
- `2026-09-11`: .1.3 completes the third reading group and owns the confirmed callable-body selector defect under .2.1.
- `2026-09-11`: .1.2 completes six files cumulatively and the first typed ActionAst range; prior repairs remain pending.
- `2026-09-11`: .1.1 closes the first exact source-reading group and routes existing public-teaching repairs.
- `2026-09-11`: Created bounded Julia reading ownership with 52 pending source children and explicit repair, closeout and capacity owners.

## Reading evidence .1.37

This checkpoint-specific evidence is owned here; the existing Knowledge cards retain direct retrieval pointers. Original dated facts are unchanged.

Source card: `docs/knowledge/julia-mcp-implementation-admission.md`

## 2026-09-11 — complete admission and dispatch reading at .1.37

Julia .1.37 read 1,500 fragments and passed 625 focused assertions. Reading and execution credit remain distinct.
Exact ranges, digests and commands are in `356d24376af3:docs/tasks/JULIA-STARTUP-READING.md` under this heading.

Source card: `docs/knowledge/julia-mcp-decoded-server.md`

## September 11 complete dispatch-consumer reading

Julia .1.37 read the full 645-line dispatch consumer. Validation precedence, terminal-LF handling and semantic-budget issues retain their separate owners.
Exact evidence is in `a75346bd0dd7:docs/tasks/JULIA-STARTUP-READING.md` under this heading.

Source card: `docs/knowledge/julia-mcp-strict-stdio.md`

## September 11 stdio-consumer prefix reading

Julia .1.37 reads `julia/test/mcp_server_julia_stdio_test.jl`1-229:
229 fragments /6,882 baseline-identical bytes,
SHAf31bc97019c1aeeb35fa294259e601a222b78aa977060e0edaec00160eb2a400.
The prefix loads canonical fixtures and defines chunk-width-aware input, immediate
and later input failures, independent write/flush failures, caller-open state,
canonical frame/raw encoding and the deterministic before_wire_emit server seam.
Test bodies after229 remain unread. The complete stdio consumer runs with dispatch,
binding and admission as direct-dependent focused proof, not additional reading
credit. Exact replay is in [[julia-mcp-implementation-admission]].

## Capacity proposal .5.1

### Proposed finite Julia Knowledge and decision capacity

- Date: 2026-09-11
- Status: proposed; not an accepted execution authorization
- Owner: `JULIA-STARTUP-READING.5.1`; implementation `LIVE-DOCUMENT-PRESSURE-CONTAINMENT.13`

### Context and preserved landing

At clean `d06a6f7ff32934271ab041f7d1bac12d0f479a39`, Julia reading is37/52 groups:
53,925 baseline lines /1,880,598 bytes and53 complete files. Fifteen reading children
remain, followed by independent closeout. Full codebase reading is still No.

The first .1.37 hook rejected72,065 Knowledge lines against72,000. Its68 newly added
reading-checkpoint lines belong to layer B and were retained byte-exact under
`Reading evidence .1.37` in `docs/tasks/JULIA-STARTUP-READING.md`. Three direct card
pointers preserve retrieval. The relocated bytes have SHA-256
1197c7e2f1564872268a6d2dbd3f863ed2adc9404d9ba791c558207ec595c7ce.
All previous card bytes, source, archive bytes and controls remain unchanged; the
normal commit passes all nine doctrines at exactly72,000 Knowledge lines.

That one legitimate routing correction provides no remaining Knowledge line capacity.
Further new structural findings require readable, question-indexed fact records.
Moving those facts into arbitrary task prose or hiding files from the census would
not establish a controlled Knowledge reserve. Splitting cards cannot reduce aggregate
lines. No sufficient removable duplication has been established; deleting unique
facts or packing prose into dense lines is not an acceptable capacity plan.

### Finite need and two calculations

Use the36 unconstrained reading commits `.1.1-.1.36`, ending at
`fa4045540c229c6290131e88b96f383dbf7842af`; exclude intervening capacity commits.
They add5,279 Knowledge lines /315,921 bytes /25 files. Largest per-slice net growth
is316 lines /17,674 bytes /one file. The last ten add1,928 Knowledge lines.
The cap-constrained .1.37 routing is deliberately not a predictor of normal growth.

Reserve20 units:15 remaining reading children, this proposal, approved admission,
independent coverage audit, reading closeout and one contingency. Closeout must
create any needed bounded children before implementation. This reserve includes
current proposal and admission evidence; it does not authorize runtime repairs,
Lua reading, unlimited future work or an automatic later increase.

Model A charges the observed per-unit maxima to all20 units:6,320 Knowledge lines.
Model B uses the last-ten reading mean for15 children plus five peak-sized support
units:15×192.8 +5×316 =4,472 lines. Choose the larger6,320-line reserve and round
the aggregate ceiling to79,000, leaving680 lines above Model A. These are explicit
planning allowances, not bounds on unknown future findings; remeasure every slice.

| Store at clean .1.37 | Current | Model A reserve | Projected | Ceiling |
| --- | ---: | ---: | ---: | ---: |
| Knowledge files | 1080 | 20 | 1100 | 1152, unchanged |
| Knowledge lines | 72000 | 6320 | 78320 | **79000 proposed** |
| Knowledge bytes | 5731518 | 353480 | 6084998 | 6291456, unchanged |
| Task files | 103 | 2 planning slots | 105 | 128, unchanged |
| Task lines | 84146 | 1440 | 85586 | 88000, unchanged |
| Task bytes | 8817309 | 197500 | 9014809 | 9437184, unchanged |
| Generated map lines | 18266 | 320 | 18586 | 20000, unchanged |
| Generated map bytes | 5586062 | 72120 | 5658182 | 8388608, unchanged |
| Decision files | 116 | 3 | 119 | 128, unchanged |
| Decision lines | 11997 | 486 | 12483 | **13000 proposed** |
| Decision bytes | 882469 | 30000 | 912469 | 2097152, unchanged |

The task/map reserves use their respective observed36-slice per-unit maxima:
72 lines /9,875 bytes for tasks and16 lines /3,606 bytes for the generated map.
All member limits remain enforced. The final candidate must also fit after adding
the complete reserve again, a conservative check that includes proposal overhead twice.
Existing history capacity remains governed solely by ADR0115 and actual rollovers.

### Proposed exact decision

Authorize only these capacity changes before the remaining startup reading, with a
newly added accepted/indexed execution ADR after the director's answer:

- Routed surface: `knowledge_cards`
- Previous routed limits: `{"max_bytes_per_file":65536,"max_files":1152,"max_lines_per_file":512,"max_total_bytes":6291456,"max_total_lines":72000}`
- Proposed routed limits: `{"max_bytes_per_file":65536,"max_files":1152,"max_lines_per_file":512,"max_total_bytes":6291456,"max_total_lines":79000}`

- Routed surface: `decisions`
- Previous routed limits: `{"max_bytes_per_file":65536,"max_files":128,"max_lines_per_file":640,"max_total_bytes":2097152,"max_total_lines":12000}`
- Proposed routed limits: `{"max_bytes_per_file":65536,"max_files":128,"max_lines_per_file":640,"max_total_bytes":2097152,"max_total_lines":13000}`

The complete census also finds decision records at11,997/12,000 lines before this
proposal. Adding a164-line proposed ADR plus two index lines would reach12,163,
so the complete proposal is retained in this task owner and no new decision file
is created before approval. Existing decision bytes and index remain unchanged.
The five recent capacity ADRs0110/0111/0112/0113/0115 use59/65/62/76/96 lines;
reserve three future decision records at160 lines each plus six index lines.
The resulting12,483-line projection fits13,000 with517 lines of margin. Decision
files project116+3=119/128 and bytes remain below the unchanged2,097,152 ceiling
with a30,000-byte allowance. Per-record640-line /65,536-byte ceilings remain.
This reserve covers the accepted execution decision and bounded capacity/closeout
contingencies in the same Julia activity, not unrelated future decisions.

Only the two `max_total_lines` fields change. Keep member512-line /65,536-byte limits, file count,
aggregate bytes, all map/task/history/README controls, routing owner/lifecycle,
verifier, guard code, source and immutable evidence unchanged. Stable responsibility
remains `docs/knowledge/` and `docs/decisions/INDEX.md`, with containment .13 owning the exact transition.
This proposal itself changes no limit and grants no source-reading completion.

### Proposed .13-only verification exception

README_POLICY requires a newly accepted indexed decision for a routed-limit increase;
COMMIT.md and ADR0073 otherwise require canonical receipt-bound CI for infrastructure.
The director's build-on-submodule-update requirement remains under startup .80;
ADR0115's focused exception applies only to .12 and is not inherited here.

Request an explicit exception for containment .13 only: change the two reviewed
registry scalars and their decision/continuity records before full codebase reading;
run actual inclusive/overflow and unauthorized-change validator controls, exact
two-scalar/source/history/question preservation, full current-plus-reserve census,
all nine normal doctrines, Knowledge synchronization, memory, both history pressure
checks and rendered-book verification. No full canonical CI or dependency build at
this narrow boundary. No standing hook/policy change, later milestone exception or
push waiver follows. If the exception is not approved, canonical requirements remain
in force and must be reconciled with the director's dependency-build constraint.

### Implementation and handoff

1. Record the explicit director decision and add a new accepted execution ADR.
2. Containment .13 applies the exact reviewed scalars, recomputes every affected
   control and finite reserve, and runs the approved verification tier with normal hooks.
3. Commit the verified boundary, clear the brief and verify clean. Close Julia .5
   only then; activate `.1.38` and continue PNT. All existing defects remain repair-owned.

Before approval the proposal may be declined without any capacity rollback.
After admission, restoring the old limit requires the resulting population to fit;
never delete evidence or partially revert governance to force such a rollback.

### Reproducible census and forecast

```bash
bash tools/project_data_run.sh python3 - <<'JULIA_KNOWLEDGE_CAPACITY'
from pathlib import Path
import glob,json
records=[json.loads(x) for x in Path('doctrine/readme_stability/routes.jsonl').read_text().splitlines()]
reserve={'knowledge_cards':{'files':20,'lines':6320,'bytes':353480},
 'task_evidence':{'files':2,'lines':1440,'bytes':197500},
 'knowledge_map':{'lines':320,'bytes':72120},
 'decisions':{'files':3,'lines':486,'bytes':30000}}
for name,extra in reserve.items():
 r=next(x for x in records if x.get('type')=='surface' and x.get('id')==name)
 paths=sorted({p for pattern in r['members'] for p in glob.glob(pattern)})
 assert all(Path(p).is_file() and not Path(p).is_symlink() for p in paths)
 values={p:Path(p).read_bytes() for p in paths}
 current={'files':len(paths),'lines':sum(v.count(b'\n') for v in values.values()),'bytes':sum(map(len,values.values()))}
 limits=dict(r['limits'])
 if name=='knowledge_cards':
  assert limits=={'max_files':1152,'max_lines_per_file':512,'max_bytes_per_file':65536,'max_total_lines':72000,'max_total_bytes':6291456}
  limits['max_total_lines']=79000
 if name=='decisions':
  assert limits=={'max_files':128,'max_lines_per_file':640,'max_bytes_per_file':65536,'max_total_lines':12000,'max_total_bytes':2097152}
  limits['max_total_lines']=13000
 for p,v in values.items():
  override=r['member_limits'].get(p,{})
  lc=override.get('max_lines',limits.get('max_lines_per_file',limits.get('max_lines')))
  bc=override.get('max_bytes',limits.get('max_bytes_per_file',limits.get('max_bytes')))
  assert v.count(b'\n')<=lc and len(v)<=bc,p
 projected={}
 for field,amount in extra.items():
  key='max_'+field if name=='knowledge_map' else 'max_files' if field=='files' else 'max_total_'+field
  projected[field]=current[field]+amount
  assert projected[field]<=limits[key],(name,field,projected[field],limits[key])
 print(name,json.dumps({'current':current,'reserve':extra,'projected':projected},sort_keys=True))
assert 20*316==6320 and 15*1928//10+5*316==4472
print('PASS actual candidate plus full finite reserve under the proposed two-scalar limits.')
JULIA_KNOWLEDGE_CAPACITY
```

The historical sample is independently reproducible with `git log` restricted to
subjects `JULIA-STARTUP-READING.1.1` through `.1.36` at the fixed sample commit, then
summing per-commit parent/child blob line/byte deltas for registered Knowledge,
task and generated-map paths. The proposal leaf records fresh execution of both
that blob census and an independent `git diff --numstat` line census.
