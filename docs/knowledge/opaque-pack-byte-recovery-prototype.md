---
id: opaque-pack-byte-recovery-prototype
title: Two dated monitor packs have an exact opaque-byte COPY and literal inverse
answers:
  - "can older monitor pack bytes be recovered without reproducing their compressor"
  - "where is the two-pack recovery prototype verified"
  - "why did the first monitor recipe abandon useful matches"
date: 2026-11-18
status: historical focused observation; raw diagnostic originals retired by45.2.0
tags: [cleanup, recovery, git, provenance]
evidence: "TYPE-REFERENCE-BOOK.1.2.23.4.45.1.0; docs/checkpoints/monitor-pack-recovery45-2026-11-18/REVIEW.md"
---

The following paragraphs describe the earlier observation, before retirement.

An ordered literal/COPY byte recipe preserves two original dated monitor packs
without reproducing an old compressor. Public Git segmentation hints are optional;
original-byte equality and full ordered identities establish preservation. All
dictionary blobs are hash-verified and reachable from activation08e40. Exactly
175920419 input bytes recover from47583349 qualified payload bytes across2841
unique ranges/121 recipes. This excludes supporting evidence and existing Git
dictionary blobs and implies no whole-cohort, future or net-space saving.

The first conservative encoder abandons useful matches after a257-byte literal
gap; the retained diagnostic establishes that mechanism. The qualified encoder
keeps longer literals and uses actual encoded cost. Eight semantic corruptions
and a valid-range reorder against original bytes reject. A real Git blob/private
eight-byte cap exposes an original fetch-before-check bug; qualified metadata
preflight rejects before fetching. This tests ordering at that private cap, not
an actual oversized64MiB blob. The final bounded reader verifies both epochs.

Originals remain intact. Full cohort45.1.1 and canonical admission/disposal45.2
remain pending. Exact byte recovery establishes neither native validity nor
original producer source-origin. Before-use phase captures and final identities
survive; preparation/outer/native/per-read/physical closure remains4.2/SESSION5,
with native-pack owner30 unchanged. See the review's commands and limitations.

## November18 policy correction

`GENERATED_ARTIFACT_POLICY.md` supersedes the tracked recovery-payload approach.
Generated payloads/archives are now ignored local data; their historical replay
is not promised by a fresh checkout. Authored recipes and concise observations
remain. The extra current-case payload commit was canceled. Further cleanup
must verify outputs before untracking; task45.3 owns remaining candidates.

## Subsequent verified retirement

Leaf45.2.0 rehashed all52 main diagnostic PACKs against their actual producer
receipts and retired those files after identity/open-file checks; eight excluded
packs are unchanged. The old recovery plan is superseded, not completed. The
authored recipes remain, but original-byte historical replay is unavailable.
Current estimates regenerate through
`bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py`.
This command measures the current committed/cached-ref range, not the old bytes.
See docs/checkpoints/local-monitor-cleanup45-2026-11-18/REVIEW.md.
