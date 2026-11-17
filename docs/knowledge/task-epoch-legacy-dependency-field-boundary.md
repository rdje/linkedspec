---
id: task-epoch-legacy-dependency-field-boundary
title: Legacy Depends on declarations need a guard before closed-task extraction
answers:
  - "does a task epoch preserve Depends on dependency fields"
  - "why was REPO ROOT PATH PORTABILITY excluded from capacity38"
  - "which task owns the legacy dependency-field projection guard"
date: 2026-11-17
status: finite native RED retained; unsafe candidate excluded; shared repair39 pending
tags: [tasks, narrative, contracts, preservation, defects]
evidence: "Capacity38 retains actual REPO-ROOT-PATH-PORTABILITY.1.1 input/output and RED1 preservation assertion; changing only Depends on to Dependencies yields GREEN0. Root cause: tools/task_narrative.py CORE/compact_epoch selects canonical fields. TYPE-REFERENCE-BOOK.1.2.23.4.39 owns the pre-mutation guard repair."
reverify: "bash tools/run_python_project_data.sh docs/checkpoints/task-headroom-closed-2026-11-17/review_dependency.py"
---

The retained closed node declares `Depends on: .0`. Its actual pure epoch
projection omits that declaration, causing the preservation assertion to exit 1.
The single-spelling canonical `Dependencies` control exits 0 with the declaration
preserved. Exact source/control/rendered bytes and full channels are retained;
the real portability task source remains unchanged.

This finite diagnostic establishes a missing field-selection guard at the
retained source/tool epoch, without claiming an exhaustive alias policy. Current38
excludes this input and migrates only a separately qualified book-task source.
Repair39 is P2 after agreed feature coverage, earlier before any epoch needing
legacy dependency fields. It must retain or safely refuse them before mutation,
preserve immutable epochs/readers and pass canonical infrastructure proof.

The shared repair is pending. Default diagnostic recovery is historical; original
RED/GREEN values and producer hashes must remain unchanged after that repair.
Full native/OS/outer-first-use/source-origin/physical closure remains4.2/SESSION5.
