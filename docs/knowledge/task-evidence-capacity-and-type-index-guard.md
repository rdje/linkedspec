---
id: task-evidence-capacity-and-type-index-guard
title: Task aggregate headroom and the TYPE index have independent bounds
answers:
  - "which files count toward the task_evidence byte budget"
  - "why is TYPE-REFERENCE-BOOK index bounded outside task aggregate members"
  - "where is the canonical five-record TYPE index size guard enforced"
date: 2026-11-18
status: retained registry/checker epoch; existing guard verified without policy changes
tags: [tasks, metadata, capacity, doctrine, provenance]
evidence: "TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.2.0; docs/checkpoints/perl-root-qualification-plan-2026-11-18/REVIEW.md"
reverify: "bash tools/run_python_project_data.sh docs/checkpoints/perl-root-qualification-plan-2026-11-18/review.py"
---

The canonical registry is doctrine/readme_stability/routes.jsonl. Its task_evidence members are docs/tasks/*.md plus the FUTURE-PARITY-BACKLOG and SESSION-STARTUP-READING JSONL indexes. The aggregate sums raw bytes of the unique expanded resulting-tree members; it does not include every member_limits key. scripts/check_readme_routing_pressure.pl::expand_members/measure_surface define that selection. Diagnose changing headroom from those exact members, without raising the existing cap.

TYPE-REFERENCE-BOOK.index.jsonl is absent from that aggregate. tools/task_narrative.py::current separately requires canonical JSON, five records and at most 16,384 bytes. scripts/check_task_tree_metadata.sh invokes that existing task-narrative checker. A frozen-source/input probe accepts the actual index/parts and rejects a canonical five-record oversize specifically at TYPE index bound. No repository input is mutated and no missing-guard repair is needed. The retained root plan schedules bounded capacity renewal before source anchors; broader source/native/physical custody remains4.2/SESSION5.
