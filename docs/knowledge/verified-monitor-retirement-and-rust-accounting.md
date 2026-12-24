---
id: verified-monitor-retirement-and-rust-accounting
title: Verified old diagnostic packs are retired; Cargo dry-run counts hardlinked names
answers:
  - "which monitor packs were safely deleted on November18"
  - "why does cargo clean report207GiB for a43GB target"
  - "how much generated diagnostic data was removed by45.2.0"
  - "why can Rust target allocated blocks change while its bytes remain identical"
  - "does cargo clean dry-run create a compiler-information cache"
  - "where is the November18 Rust target cleanup verified"
  - "why does the empty Cargo target directory come back after cleaning"
date: 2026-12-24
status: dated focused monitor/Rust cleanup; historical raw replay unavailable
tags: [cleanup, git, rust, storage, hardlinks]
evidence: "docs/checkpoints/local-monitor-cleanup45-2026-11-18/REVIEW.md; docs/checkpoints/rust-target-cleanup45-2026-11-18/REVIEW.md; docs/claims/TYPE-REFERENCE-BOOK.1.2.23.4.45.2.1.json"
---

Leaf45.2.0 retired52 inactive diagnostic PACKs after actual producer stream hashes,
regular/single-link/no-follow/repository-boundary checks, fresh host lsof and inode
checks. Removed55471996809 logical bytes; eight excluded packs stayed exact.
Current measure.py regenerated a146735949-byte estimate at4c6 versus cached3e04.
The old full-cohort archive plan is superseded under policy0140. Sources/recipes
remain; exact old raw replay and physical/APFS net-space causality are not claimed.

Public Cargo clean --dry-run counts hardlinked filenames repeatedly. Dated
rust/target GNU du totals were42762395648 allocated unique bytes,
42526095984 apparent unique bytes, but222484956197 apparent bytes with
--count-links. That explains Cargo's207.2GiB/822736-name summary. Never report
that as207GiB of unique physical recovery. Rust45.2.1 subsequently qualified fresh-build
and disposition; that earlier dry-run deleted nothing.

The canonical recipe/review records commands and limits. Plans/journals/logs stay
ignored on this volume. P1 REPO-HYGIENE.24.1/.24.2 repair the history-rollover fixture lifetime and remove
verified copies;45.2.2 bounds future monitor retention, and45.3 audits
remaining tracked output families without removing authored inputs.

## Rust disposition and allocation observer

Leaf45.2.1 removed the old822736-name target after a fresh six-test build. Its
42762395648 allocated file bytes include967 inodes with outside links; this is
not a physical/APFS free-space claim. A focused reproduction passes six tests
again and preserves all3708 output hashes and full metadata across cleanup.
A later read verifies2737 unique payloads while six entries change only their
st_blocks values; all other stat fields are exact. Physical allocation belongs
in diagnostic accounting, not logical byte identity. The actual reader rejects
corrupt payload and inode expectations; a field-counter bug caught by that
control is repaired. The first aggregate-only refusal has no retained per-path
preimage, so it remains qualified historical evidence rather than a retroactive
PASS. Native/outer4.2 remains open. No specific filesystem implementation cause
is inferred. Source/results: docs/checkpoints/rust-target-cleanup45-2026-11-18/REVIEW.md.

Default Cargo clean --dry-run creates .rustc_info.json (352 bytes in the actual
tiny fixture). The documented CARGO_CACHE_RUSTC_INFO=0 switch prevents that output;
empty/one-name/two-hardlink-name controls report0/1/2 files without changing
captured metadata. Do not assume a dry-run is universally free of side effects.

`tools/project_data_env.sh` prepares `CARGO_TARGET_DIR` when a project-data
wrapper starts. On December 24 the guarded clean left the target absent.
The next wrapper created an empty target directory. With
`CARGO_CACHE_RUSTC_INFO=0`, running locked offline Cargo metadata left it empty
and returned the exact pre-clean metadata. See `docs/claims/REPO-HYGIENE.43.json`.
