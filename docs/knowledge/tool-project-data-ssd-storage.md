---
id: tool-project-data-ssd-storage
title: Python, Knowledge Map, mdBook, and tool output stay on the repository filesystem
answers:
  - how should a LinkedSpec Python checker be run
  - where does LinkedSpec store Python bytecode
  - why is Python bytecode excluded from checkpoint staging
  - where do Unicode contract checkers create temporary files
  - can KM_OUTPUT point to another filesystem
  - how does Knowledge Map validate generated output
  - can mdBook output be written to another volume
  - how are mdBook destination overrides validated
  - do relative mdBook destination overrides validate and execute from the same base
  - why can a validated relative mdBook destination resolve outside the repository
  - which oracle proves tool project data stays on the SSD
  - how many Python temporary allocation owners exist
  - how many shell temporary allocation owners exist
  - how many Python checker entrypoints exist
  - why does CI reject an unregistered Python temporary owner
  - which inventories must a new Python temporary test join
  - where do TAP and oracle capture artifacts go
  - what old tool data was deleted from private tmp
date: 2026-11-18
status: current
tags: [storage, ssd, python, bytecode, knowledge-map, mdbook, tap, oracle, temporary-data, portability]
evidence: "PROJECT-DATA-SSD-ROOTING.2.6 adds tools/run_python_project_data.sh and tools/test_tool_project_data_storage.sh; exports retained PYTHONPYCACHEPREFIX from tools/project_data_env.sh; gives both Unicode generators explicit validated scratch; configures generic KM_OUTPUT_VALIDATOR in .knowledge_map.conf; validates Knowledge Map output before/after generation and mdBook output before/after build; routes canonical/current checker commands; and deletes the exact unreferenced 88-line /private/tmp/linkedspec-julia-reverify-cards.txt after classification. MDBOOK-DESTINATION-ROOT-ALIGNMENT.1 runs mdBook from BOOK_ROOT as build ., and its argument-aware fake proves split, equals, compact, environment, and absolute destinations plus pre-launch hostile/symlink rejection. Real default and relative builds each produce 79 files / 14,120 KiB on the repository volume."
evidence_update_2026_08_17: "FUTURE-PARITY-BACKLOG.14.6.1 adds the repository-routed progressive span-dispatch checker. Canonical tool-storage proof freezes the resulting 31 Python tool entrypoints together with the unchanged three Python temporary owners and 14 shell allocator owners."
evidence_update_2026_08_25: "FUTURE-PARITY-BACKLOG.14.7.2 adds the repository-routed staged-AST enrichment checker. Canonical tool-storage proof freezes the resulting 32 Python tool entrypoints together with the unchanged three Python temporary owners and 14 shell allocator owners."
evidence_update_2026_08_29: "FUTURE-PARITY-BACKLOG.15.2 adds the repository-routed standalone lifecycle-block checker and five-backend driver. Canonical attempt five catches the deliberately stale entrypoint census; focused proof then catches the new driver's managed mktemp owner. The Python checker owns no temporary allocator, while the shell driver is enrolled in the project-data routing oracle and allocates/removes its backend fixture workspace beneath validated repository-local TMPDIR. The storage oracle freezes 33 Python tool entrypoints, the unchanged three Python temporary owners, and 15 shell allocator owners."
evidence_update_2026_08_29_task_index_markers: "FUTURE-PARITY-BACKLOG.22 adds tools/check_task_tree_closed_capability_markers.py through the repository-routed Python wrapper and existing TASK-TREE-METADATA doctrine. The checker allocates no temporary workspace. The storage oracle therefore advances only the Python tool-entrypoint census from 33 to 34; Python temporary owners remain three and shell allocator owners remain 15."
evidence_update_2026_08_29_memory_handoff: "FUTURE-PARITY-BACKLOG.22.1 adds tools/check_memory_handoff_state.py through the same repository-routed wrapper and existing MEMORY-ARCH doctrine. Its mutation proof is in-memory and allocates no temporary workspace. The storage oracle therefore advances only the Python tool-entrypoint census from 34 to 35; Python temporary owners remain three and shell allocator owners remain 15."
evidence_update_2026_08_30_write_vivification: "FUTURE-PARITY-BACKLOG.19.1.1 adds tools/check_write_vivification_contract.py through tools/run_python_project_data.sh. Its future-neutral fixtures and 105 mutation checks use in-memory/project-root reads and allocate no temporary workspace. The next exact canonical run under .15.3 catches the deliberately exact census still at 35; the repair advances only Python tool entrypoints to 36, while Python temporary owners remain three and shell allocator owners remain 15."
evidence_update_2026_08_31_map_leaves_mutation: "FUTURE-PARITY-BACKLOG.19.1.2 adds tools/check_map_leaves_mutation_contract.py through tools/run_python_project_data.sh. Its future-neutral state machine and 167 mutation checks use in-memory/project-root reads and allocate no temporary workspace. The storage oracle therefore advances only Python tool entrypoints from 36 to 37; Python temporary owners remain three and shell allocator owners remain 15."
evidence_update_2026_09_05_mutation_public_surface: "FUTURE-PARITY-BACKLOG.19.9 adds tools/check_mutation_public_surface.py through tools/run_python_project_data.sh. Its authority, public-document, stale-claim, and mutation proof use in-memory/project-root reads and allocate no temporary workspace. The storage oracle therefore advances only Python tool entrypoints from 37 to 38; Python temporary owners remain three and shell allocator owners remain 15."
evidence_update_2026_10_01_closure_structure: "SPEC-LANGUAGE-SELF-CONTAINMENT.1.2.2 adds tools/check_language_closure_contract.py through the repository-routed wrapper. Its structural/source/mutation proof reads project files and uses in-memory copies without a temporary allocator. The independently counted entrypoint census advances38-to39; three Python temporary owners and15 shell allocator owners remain unchanged."
evidence_update_2026_10_02_composed_objectives: "SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.2 adds tools/check_composed_objective_contract.py through the managed Python wrapper and freezes40 entrypoints. It reads project files and mutates in-memory observations, without a temporary allocator; three Python temporary owners and15 shell allocator owners remain unchanged. The focused storage oracle explicitly invokes it with hostile external roots and passes."
evidence_update_2026_10_02_claim_adoption: "SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.2.1.4.1 registers the fourth Python temporary owner and42 Python entrypoints after actual canonical inventory rejection. The alternate-index test allocates only in independently validated managed run scratch; its storage mode proves allocation/cleanup and rejects actual hostile and symlink roots. Shell allocator membership is unchanged. Current oracle/card/book/Toolbox descriptions delegate their changing inventory to the executable owner."
evidence_update_2026_10_24_signed_array: "TYPE-REFERENCE-BOOK.1.2.17.1 enrolls the sole added signed checker after actual census42/43 rejection. The full storage oracle passes with explicit hostile-root wrapper execution; allocator memberships stay unchanged. Source/Git census and three record denials: docs/checkpoints/signed-array-contract-admission/review_storage.py; exact ignored recovery aliases rehydrate from bounded tracked chunks."
reverify: "bash tools/test_tool_project_data_storage.sh; bash knowledge-map/scripts/check_knowledge_map.sh; bash tools/run_mdbook_local.sh"
---

# Tool project data on repository storage

November24 shared diagnostic admission2.17.3 registers only its two new Python
temporary owners: `tools/test_staged_diagnostic_bytes.py` and
`tools/test_staged_diagnostic_carriers.py`. Both use explicit ignored repository-local
scratch and automatic cleanup. The source census therefore has17 import owners;
52 shebang entrypoints and16 shell allocator owners are unchanged. Missing-owner
REDs and the four-population rejection controls own this registration; the manifest
and source checker remain the authority as populations evolve.


Use `bash tools/run_python_project_data.sh tools/<checker>.py [args...]` for a maintained Python checker. The
wrapper accepts a repository-root-relative nonsymlink script, enters managed scratch, and retains imported bytecode
under `.linkedspec-data/cache/python-pycache/`. The two Python checkers that regenerate Unicode artifacts also
select an explicit same-device temporary root, including when invoked directly.

LinkedSpec configures the portable Knowledge Map bundle's optional `KM_OUTPUT_VALIDATOR` through the repo-relative
environment initializer. Generation validates before creating output and after writing it; checking validates the
configured ignored local map before use. The mdBook wrapper validates default, environment, and CLI destinations from
the book root, rejects another-filesystem or symlink output before launch, then executes `mdbook build .` from that
same root and verifies created output. Relative split, equals, and compact CLI forms therefore execute the exact
path that validation approved, independently of the caller's current working directory.

`tools/test_tool_project_data_storage.sh` compares the actual Python temporary-owner, shell allocator and
Python-entrypoint inventories with the reviewed manifests under `doctrine/project_data_storage/`, through
`tools/check_project_storage_inventory.pl`. November2 component20.1.19 replaces count-only entrypoint checks
and stale allocator lists with exact membership: ten Python import owners,47 Python entrypoints and16 shell
allocator files. Python scope includes `import tempfile` and `from tempfile import`, including `mkdtemp` users;
it is an import census of tracked top-level tools, not a transitive allocator analysis. Earlier dated numbers
above retain their historical boundaries. Missing, unexpected and same-count replacement files reject;
duplicate, truncated and empty NUL records and nonzero Git producers reject too. Frozen count-only logic
accepts an observed same-count substitution that the exact validator rejects.
The checker proves real bytecode, map, HTML, CLI workspace, TAP, and oracle capture paths
use the repository device and hostile external destinations remain absent. Its deliberate cross-volume reads are
limited to device and exact-path absence checks required for that rejection proof.

The old-root census found one missed disposable audit list,
`/private/tmp/linkedspec-julia-reverify-cards.txt` (88 lines, 4,646 bytes). Metadata, content, and repository-reference
checks proved it contained only derived knowledge-card path names; the exact file was deleted, and both frozen old
temporary roots then contained zero exact LinkedSpec tool residue.

Checkpoint `__pycache__` is ignored; drop6 retains its removed cache bytes under
`docs/checkpoints/type-drop-generated/admission/`.

## Generated-artifact guard integration

The director's November18 policy makes generated indexes ignored local output.
The new `tools/test_generated_artifacts.py` uses managed run storage for an
isolated index and forced-add fixture. Register a maintained Python allocator
in both its applicable entrypoint and temporary-owner manifests under
`doctrine/project_data_storage/`. The canonical storage restoration test checks
exact source membership; entrypoint registration alone does not cover temporary
allocation. The current reviewed populations live in those manifests.
