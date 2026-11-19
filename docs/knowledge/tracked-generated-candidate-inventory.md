---
id: tracked-generated-candidate-inventory
title: Tracked Git bytes and literal references are intake, not artifact removal authority
answers:
  - "how much tracked checkpoint content remains after monitor output cleanup"
  - "which large outgoing generated candidates need producer review next"
  - "does a literal Git hash match prove a required source dependency"
  - "how do I reproduce the dated remaining generated-candidate intake"
date: 2026-11-19
status: focused intake; semantic classification and source-reference migration remain open
evidence: "docs/checkpoints/generated-candidate-inventory-2026-11-19/REVIEW.md; TYPE-REFERENCE-BOOK.1.2.23.4.45.3.6.0"
reverify: "bash tools/run_python_project_data.sh docs/checkpoints/generated-candidate-inventory-2026-11-19/inventory.py"
---

At Git253adfb29,85136 tracked blob paths represent13362364269 logical bytes;
64089 unique blobs hold13178454087 uncompressed bytes. Checkpoints account for
79881 paths/13257525195 bytes. None of these counts classifies every entry as
output or measures physical disk space. The rgx Gitlink is recorded only as protected metadata; its contents are excluded.
Private native index coverage and independent object kind/size checks agree;
missing/duplicate/size specimens refuse, real index/HEAD stay exact, run is absent.

Outgoing against cached3e04 has7358 blobs/481 trees/31 commits,7870 unique IDs.
Their logical sizes differ from the separate147291493-byte non-thin estimate.
Large current-tree candidates have actual producer/consumer pointers: seed
manifest26.60MB, qualified corpus stdout21.97MB, captured staged patch17.20MB,
and test executable14.22MB. P1 classification owners are3.6.1–.4 in that order.
Archives/patches may contain unique authored inputs; preserve them pending review.

The widened lexical scan covers30163 bounded code/document/declaration files;
7078 files contain9239 distinct40-hex candidates. Independent native Git grep
matches file coverage and rejects a removed-match specimen. Forty-nine files
above4MiB and other formats/binary/link targets are excluded explicitly. Literal
matches can be labels/non-Git values; they do not establish source dependencies,
reachability or fresh-clone recovery. Parent3.6 owns semantic classification;
45.3.4 owns coordinated published-history planning. No tracking/disposal/rewrite
or product behavior changes in this intake. Recipes and full limits: REVIEW above.
