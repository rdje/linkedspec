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

# Exact closed .24.1 outcome field

```text
  Outcome: Exact before success leaves104124416-byte legacy view despite owned run deletion. Final52c8969b preserves all41 healthy rows with zero legacy growth and preserved ignored report. Default/injected-retained failures preserve reports and fail only the two injected command checks; isolated public purge removes only its known retained run. Thirteen path/ownership/overwrite controls pass, including the added literal-parent refusal; source bytes remain untouched. Source/recipes/results: docs/checkpoints/REPO-HYGIENE.24/REVIEW.md. Exact staged canonical receipt governs landing; .24.2 classifies existing views after the clean commit. No generated evidence is tracked.
```

# Exact closed .24.2 outcome field

```text
  Outcome: Final942973-entry census qualifies716184 distinct single-link copies of88 canonical Git inputs across588 runs. All removed after successful alias-aware lsof and per-file root/ancestor/inode/byte checks. Exact final226789 entries retain102884 regular payloads/logical identities,120965 directories and2940 symlinks. Twelve private controls/ten refusals and actual post-disposal41 PASS, run absent/legacy588 unchanged. Legacy gdu61.20 ->2.33GB; root269986222080 ->211270926336 bytes, with file-accounting/physical-space limits explicit. Latest-only cleanup record, public book and source cards align. Recipes: docs/checkpoints/REPO-HYGIENE.24.2/REVIEW.md. Normal hooks govern focused landing; further unmatched classification is24.4.
```

# Exact closed .24.1 acceptance field

```text
  Acceptance: Actual old-success leak RED and safe pure source-destination acceptance witness; new native success leaves no fixture after the managed group drains, explicit ignored report survives, default failure deletes and explicit retention remains recoverable. Pure boundary/report/overwrite controls never attempt outside writes. Preserve semantic regression results and old source identities; classify old data separately in .2.
```

# Exact closed .24.2 scope field

```text
  Scope: Private authored cleanup recipes under docs/checkpoints/REPO-HYGIENE.24.2/, ignored plans/ledgers under .linkedspec-data/repo-hygiene24-disposal-2026-11-19, legacy fixture copies and normal book/Knowledge/task/live/cleanup records. No shared workflow, submodule or other repository changes.
```

# Exact closed .24.1 scope field

```text
  Scope: tools/test_document_history_rollover.py, direct source/claim consumers if affected, authored diagnostics under docs/checkpoints/REPO-HYGIENE.24/, ignored outputs under .linkedspec-data/repo-hygiene24-2026-11-18, and book/Knowledge/live/task coordination. Preserve the shared wrapper and retired historical producers unless evidence requires a separately owned change.
```
