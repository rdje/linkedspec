---
id: perl-source-location-helper-pos-collision
title: A Perl location helper name can select the native pos operation
answers:
  - "why did the Perl helper extractor return null locations at exit0"
  - "where is the pos versus source_position opcode diagnosis"
  - "does a successful source probe exit prove its location payload"
date: 2026-11-17
status: focused source/evidence qualification; semantic and native admission open
tags: [perl, ppi, helpers, source, provenance]
evidence: "TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.1; docs/checkpoints/perl-read-helper-sites-2026-11-17/REVIEW.md. Original lexer native0/empty stderr returns null custom locations; summary refuses before qualification. Native diagnostic/opcode/source oracles distinguish pos from entersub and exact rename restores [1,1,1]."
reverify: "bash tools/run_python_project_data.sh docs/checkpoints/perl-read-helper-sites-2026-11-17/review_landing.py"
---

The original producer names its helper pos, and unqualified calls select the regex-position operation. A tiny native diagnostic returns null for pos and [1,1,1] for source_position; B::Concise shows the distinct operations. A separate PPI source-location oracle is old-null RED/new-location GREEN at both exits0. The renamed producer is frozen before its use. Original source/channels, failed summary and every later epoch remain; no old hash/result is refreshed. This is an evidence-instrument correction, not a LinkedSpec application defect or native-custody admission.
