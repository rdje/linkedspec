---
id: history-fixture-verified-copy-disposal
title: Old history fixtures lose only canonical Git source copies
answers:
  - "how were58GB of old history fixture copies removed safely"
  - "what remains in history-rollover-eof after November19 cleanup"
  - "can the history regression regenerate after its old copies are removed"
  - "does the history fixture cleanup delete unmatched authored inputs"
date: 2026-11-19
status: focused disposal and regeneration verified
tags: [storage, cleanup, history, regeneration, source]
evidence: "REPO-HYGIENE.24.2; docs/checkpoints/REPO-HYGIENE.24.2/REVIEW.md"
reverify: "bash tools/run_python_project_data.sh tools/test_document_history_rollover.py"
---

The producer's frozen Git source supplies88 canonical history inputs. Full
path/mode/length/SHA256, device/owner and single-link checks qualify716184 copied
files across588 old fixture runs. All are removed after successful same-user
alias-aware lsof and per-file directory/root/inode/byte checks. Twelve private
controls include ten intended refusals and actual root-replacement/liveness tests.

The exact residue is102884 regular files,120965 directories and2940 symlinks.
All observed retained file bytes/logical metadata and link targets remain exact;
every directory stays. Unmatched inputs remain protected for REPO-HYGIENE.24.4.
The public regression regenerates successfully with41 PASS and managed cleanup.
Recurring lifetime was already repaired canonically in REPO-HYGIENE.24.1.

Dated gdu allocation: legacy61203636224 ->2331533312; whole repository
269986222080 ->211270926336 bytes. The selected files account58872102912 allocated
bytes; local outputs/build activity explain why repository change differs. No
physical/APFS net-space or exact removed-inode replay is claimed. Recipes stay
tracked; generated plans/journals/reports are ignored. Broader provenance remains4.2.
