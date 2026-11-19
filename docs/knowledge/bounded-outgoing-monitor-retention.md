---
id: bounded-outgoing-monitor-retention
title: Outgoing Git measurements retain one receipt and require explicit raw capture
answers:
  - "does every outgoing monitor call save a large pack"
  - "how do I retain a raw outgoing pack when a consumer needs it"
  - "where is the latest outgoing Git size receipt"
  - "how is monitor retention tested without accumulating captures"
date: 2026-11-19
status: implemented and focused checked; exact staged canonical admission governs landing
tags: [git, monitoring, cleanup, storage]
evidence: "docs/checkpoints/monitor-retention45-2026-11-19/REVIEW.md; docs/claims/TYPE-REFERENCE-BOOK.1.2.23.4.45.2.2.json"
reverify: "bash tools/run_python_project_data.sh tools/test_outgoing_monitor.py"
---

Default measure.py streams and checksums the actual Git pack without saving raw
bytes. Full diagnostics use the validated managed run and disappear after drain.
Only marker/lock/latest.json persist under .linkedspec-data/push-monitor-v2/.
Atomic publication uses a temporary inside managed scratch, so abrupt exit71
preserves the previous complete receipt without a persistent temporary cohort.

Use --retain-pack only for an active local consumer. That capture and diagnostics
remain ignored under .linkedspec-data/push-monitor/ until verified disposal.
Never track or archive generated payloads in Git. Current committed HEAD versus
cached origin/main is the scope; no uncommitted or negotiated transfer estimate.

The recurring regression runs two defaults and one explicit capture in private
managed namespaces, native empty PACK framing, six refusals and real exit71.
The case review distinguishes28 additional private refusals, native7440 checks,
the repaired post-reader gap and historical Git source bindings. Full native30,
physical/per-read/toolchain/outer4.2 remain open; no byte-identity forecast follows.
