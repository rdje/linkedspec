---
id: compiler-cache-retained-link-transition
title: A passing Rust rebuild can remove outside aliases of retained cache inodes
answers:
  - "why did cleanup45 refuse retained identity after Rust6 passed"
  - "where is the November18 compiler cache disposal verified"
  - "can retained compiler cache ctime and link count change without losing its payload"
date: 2026-11-18
status: focused disposal verified; monitor-pack recovery and native custody remain open
tags: [cleanup, rust, hardlinks, retention, provenance]
evidence: "TYPE-REFERENCE-BOOK.1.2.23.4.45.0; docs/checkpoints/compiler-cache-cleanup45-2026-11-18/REVIEW.md"
reverify: "bash tools/run_python_project_data.sh docs/checkpoints/compiler-cache-cleanup45-2026-11-18/review.py"
---

The original strict retained-stat check refuses after current offline Rust6 passes
with both old incremental roots quarantined. Exactly eight retained inodes lose
outside aliases during that interval. All named entries and original payload
stat fields (mode/device/inode/size/mtime/blocks) remain; links decrease without
crossing the captured-name count and ctime moves monotonically. An actual
same-volume hardlink/unlink fixture reproduces the change with unchanged payload.
Ten distinguishing controls qualify the retained transition; selected inodes
must remain original-exact. No Rust implementation cause or lost alias pathname
is inferred. The sealed post-Rust retained stat epoch remains exact through
subsequent disposal and restoration.

Actual disposal removes1410 closed/unbound recognized compiler-cache inodes,
6585719947 logical/6588628992 allocated metadata bytes, retaining25720 other
entries. Twelve private guards, successful idle/open-alias observations, current
Rust6 and five independent corruption controls pass. Both roots are restored;
quarantine is absent. A recreated cache stays retained separately. These are
unique-inode metadata totals, not physical/APFS net reclamation. Original
disposable bytes are intentionally not archived. Default recovery is historical;
--current checks the dated live namespace. Monitor recovery45.1, source/proof
lifecycle24 and full native/per-read/physical custody4.2/SESSION5 remain open.
