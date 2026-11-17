---
id: ppi-sub-query-scheduled-source-heads
title: PPI Sub-family retrieval includes scheduled BEGIN entries
answers:
  - "why did Perl helper body recovery reject BEGIN"
  - "does a PPI Sub query return only named function declarations"
  - "how are scheduled source blocks kept out of the read helper count"
date: 2026-11-17
status: focused source/evidence qualification; semantic and native admission open
tags: [perl, ppi, helpers, source, provenance]
evidence: "TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.1; docs/checkpoints/perl-read-helper-sites-2026-11-17/REVIEW.md. Actual scalar_numeric_contract.t/scalar_text_contract.t BEGIN heads plus controlled BEGIN/sub input yield Scheduled isa-Sub versus named Sub. Original reader RED and qualified GREEN/promotion RED are retained."
reverify: "bash tools/run_python_project_data.sh docs/checkpoints/perl-read-helper-sites-2026-11-17/review_landing.py"
---

PPI1.270 returns the two retained BEGIN entries through find(PPI::Statement::Sub). A public-class probe records PPI::Statement::Scheduled and a true isa-Sub predicate for both actual bodies and an inert controlled BEGIN. The original reader falsely requires sub at every source head. Qualified recovery verifies each exact source head and requires sub for named helpers; the two unnamed phase entries survive without helper credit. Promoting a scheduled row to a named helper is RED. All source observations and roles stay unchanged. Phase execution and generated/inline/source-origin/native closure remain3.1.2/3.2/4.2/SESSION5.
