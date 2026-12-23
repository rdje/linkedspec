---
id: generated-artifacts-git-policy
title: Generated artifacts stay out of Git and unpublished payloads caused pack growth
answers:
  - "what is the rule for generated artifacts in Git"
  - "why was the outgoing pack1GB after only17 commits"
  - "how do other project agents adopt the no-generated-artifacts policy"
  - "why is KNOWLEDGE_MAP.md ignored and regenerated locally"
date: 2026-11-19
status: policy adopted; remaining checkpoint classification owned by cleanup45.3
evidence: "GENERATED_ARTIFACT_POLICY.md; TYPE-REFERENCE-BOOK.1.2.23.4.45.1.1.1.0"
reverify: "bash scripts/check_generated_artifacts.sh; bash tools/run_python_project_data.sh tools/test_generated_artifacts.py"
---

Bulk generated recovery payloads and repeated derived-map versions caused
unpublished Git growth. Committing more proof archives to reduce local output
was the wrong storage design. Keep sources, recipes, authored inputs and
concise canonical records; regenerate output into ignored same-volume storage.

The verified repair removes monitor payloads/archives, the derived map and ten
CPython cache files from the17 unpublished commits. Other entries retain exact
bytes/modes except epoch source_commit and MEMORY activation pointers rebound to identical source
blobs. The published cached base is unchanged. The same monitor recipe gives
146541681 bytes after repair versus1100581449 before, excluding the final
corrective commit. These are local non-thin estimates, not wire or disk claims.

Global instruction files for Codex, Claude Code and Gemini CLI contain the same
self-contained rule. New sessions inherit it; existing sessions need reload or
restart. Other harnesses and project mechanical checks need adoption by their
authorized owners. No other repository was changed.
The portable policy has adoption steps; the guard checks declared index paths
and rejects forced additions. Undeclared generators still require review.
Remaining checkpoint candidates must be verified as output before untracking;
task45.3 owns source preservation, regeneration and published-history planning.

The first bounded follow-up45.3.0 untracks62 copied compiler-cleanup monitor
sidecars while preserving all local files and five Git-exact authored inputs.
Owned source declaration shards extend the unchanged base. Real force-add and
weaker-worktree controls pass; see [[generated-artifact-indexed-declarations]].
Old unpublished blobs remain until the separately scheduled source-reference
repair; this is not a claim that every checkpoint or Git history is clean.

The first outgoing commit after `3e04f083`, `a9e2799c5`, includes generated CI
logs and recovery archives. The director requires those commits to stay in
history and approved a fast-forward push after verified tracked-output cleanup.
The first claim repair binds three records to identical modes and blobs at
`3e04f083`. Tasks `.45.3.7` and `.45.3.8` move the verified publication packet
outputs to ignored storage and preserve the authored publisher. A source recipe
restores missing historical outputs from the original commit. The parent owns
the remaining checkpoint families. See
`docs/checkpoints/publication-outcome-2026-11-17/REVIEW.md`.

Task `.45.3.6.1` locates the monitor seed's generated manifest and payload parts
under `.linkedspec-data/historical-artifacts/`. `review_local.py` uses the sealed
reader to verify the local inverse against the recorded digest. The original raw
pack was unavailable during migration. The seed `REVIEW.md` records restoration
and replay boundaries.

Task `.45.3.6.2` moves the qualified Perl source-anchor captures and derived
analysis to the same ignored mirror. The final historical reader still runs
its original controls with the local copies. The authored specimens and
archive inputs remain available at the same source boundaries.

Task `.45.3.6.3` moves the six-source staged patch to the ignored mirror.
Its original activation is outside current branch history. The local archive
retains the two exact draft preimages needed to replay on a reachable parent.
The checkpoint `REVIEW.md` records the reader and restoration commands.

Task `.45.3.6.4` moves the compiler-cache checkpoint's Rust test executable
capture to ignored storage. The historical reader verifies it as data. Its
`REVIEW.md` records the Git restoration and current Cargo test recipe.
