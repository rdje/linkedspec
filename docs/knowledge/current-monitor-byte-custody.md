---
id: current-monitor-byte-custody
title: One historical monitor estimate had bounded local byte recovery
answers:
  - "can the current outgoing monitor pack be preserved below200MiB payload"
  - "where is current-monitor recovery45 verified"
  - "has prospective compact monitor retention been admitted"
date: 2026-11-18
status: historical local feasibility only; generated payloads excluded from Git
tags: [cleanup, recovery, git, monitoring, provenance]
evidence: "TYPE-REFERENCE-BOOK.1.2.23.4.45.1.1.1.0; docs/checkpoints/current-monitor-recovery45-2026-11-18/REVIEW.md"
---

The d9c88 operational estimate20261118T112307.891892Z restores1100581449 exact
bytes through9633 unique ranges/1084 recipes/105041440 payload bytes, excluding
support metadata and existing Git dictionaries. It fits the200MiB cap only for
this named case. No further-source/future/net-space projection follows.

Both readonly modes pass, including actual original-byte comparison and187
logical native stdout objects recovered from activation-reachable Git bodies.
Eight semantic corruptions reject; reversed valid ranges are RED against the
original. Actual work-unavailability recovery restores its sidecars and alias.
All original raw packs remained at that historical checkpoint. The code/data scope uses the accepted v1 format,
qualified codec/inverse and one bounded worker; no shared producer is promoted.

Canonical prospective-retention admission45.1.1.1.1 precedes any new workflow or
raw disposition; remaining frozen integration45.1.1.1.2 follows. Full native/
physical/per-read/outer/source-origin closure remains4.2/SESSION5, with native30
unchanged. Preparation, phase inputs and final source/data seals survive; these
are logical byte-custody checks without native validity or input-origin admission.

## November18 policy correction

`GENERATED_ARTIFACT_POLICY.md` supersedes the tracked recovery-payload approach.
Generated payloads/archives are now ignored local data; their historical replay
is not promised by a fresh checkout. Authored recipes and concise observations
remain. The extra current-case payload commit was canceled. Further cleanup
must verify outputs before untracking; task45.3 owns remaining candidates.

## November19 bounded replacement

The prospective archive plan above is superseded by policy0140 and retention45.2.2.
Current default measurements stream raw bytes, retain one latest receipt and drain
full diagnostics with the managed run. Explicit --retain-pack is reserved for an
active local consumer. See [[bounded-outgoing-monitor-retention]]. Historical
counts/source identities remain dated; current retention is not archival admission.
