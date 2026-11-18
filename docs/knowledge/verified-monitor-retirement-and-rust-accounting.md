---
id: verified-monitor-retirement-and-rust-accounting
title: Verified old diagnostic packs are retired; Cargo dry-run counts hardlinked names
answers:
  - "which monitor packs were safely deleted on November18"
  - "why does cargo clean report207GiB for a43GB target"
  - "how much generated diagnostic data was removed by45.2.0"
date: 2026-11-18
status: dated focused cleanup; historical raw replay unavailable
tags: [cleanup, git, rust, storage, hardlinks]
evidence: "docs/checkpoints/local-monitor-cleanup45-2026-11-18/REVIEW.md; docs/claims/TYPE-REFERENCE-BOOK.1.2.23.4.45.2.0.json"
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
that as207GiB of unique physical recovery. Rust45.2.1 owns actual fresh-build
qualification and disposition; the dry-run deleted nothing.

The canonical recipe/review records commands and limits. Plans/journals/logs stay
ignored on this volume. P1 REPO-HYGIENE.24 owns the known history-rollover fixture
leak after physical cleanup,45.2.2 bounds future monitor retention, and45.3 audits
remaining tracked output families without removing authored inputs.
