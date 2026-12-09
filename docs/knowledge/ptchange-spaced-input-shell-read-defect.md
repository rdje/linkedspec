---
id: ptchange-spaced-input-shell-read-defect
title: "ptchange silently emits empty output for a valid spaced input filename"
answers:
  - "why does ptchange emit empty output for a filename with spaces"
  - "where does ptchange split input paths through a shell"
  - "which task owns ptchange portable and safe file IO"
  - "how does ptchange prevent its outputs from overwriting the input or each other"
  - "where does ptchange put its default constraint output after relocation"
  - "how does ptchange install new files when hard links are unavailable"
  - "does phase zero run the gdcheck and ptchange utility regressions"
date: 2026-09-06
status: dated diagnostic evidence; repair state belongs to the owning task-tree
tags: ["startup-reading","perl","utility","paths"]
evidence: "SESSION-STARTUP-READING.31 preserves the recorded Toolbox/source controls at reading baseline baeb984e36a94a15951cd23d4c52def5064cdaca. The owning task is SESSION-STARTUP-READING.26. No implementation repair or whole-project signoff is claimed."
reverify:
  - "bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/ptchange.t"
  - "git diff baeb984e36a94a15951cd23d4c52def5064cdaca -- perl/ptchange.pl"
  - "sed -n '1,38p' perl/ptchange.pl"
  - "rg -n 'sub (output_destination|output_scratch_directory|stage_output|install_outputs)' perl/ptchange.pl"
---

# ptchange silently emits empty output for a valid spaced input filename

This is the September 6 intake observation at the stated baseline. Current repair state and acceptance belong to
[SESSION-STARTUP-READING.26](docs/tasks/SESSION-STARTUP-READING.md), rather than a duplicated completion counter.

An Open3 argv-list caller supplied two identical inputs containing preserved comment text. The plain filename was copied correctly; the spaced filename produced empty output with cat path-splitting errors. Both script invocations exited 0. The caller did not use a shell, and its exact managed fixtures were cleaned.

The script reads with qx(cat $ARGV[0]), uses two-argument output opens, and has a machine-specific shebang. The repair owns shell-free IO, valid path characters, safe failure behavior, compatible transformations, and repository-derived defaults under the reviewed storage policy. Arbitrary command execution was not tested.

Sources: `perl/ptchange.pl`.

At `SESSION-STARTUP-READING.3.2.54`, all 242 lines / 7,877 bytes were reread and remain baseline-identical
(SHA-256 `13336081ceff048e5172169d4e9bad5997b245c10170ef30f81220dcaae30062`). Managed syntax proof passes.
The prior argv-list spaced-path control remains the runtime evidence; it was not repeated by this reading slice.
The complete transformation path preserves untouched spans, splits mixed pin/port object lists through Cartesian
combinations, reinserts false-path commands, and writes a separate clock script only when clocks are discovered.
Those existing transformations are compatibility inputs to `.26`, whose shell-free IO repair remains pending.

## December 9 literal input repair

`ptchange` opens the input path as a raw file and checks read and close
errors. Plain, spaced, Unicode and punctuation-containing names produce
the exact same converted constraints and boundary-clock script.
Missing, empty and directory inputs fail before either output is written.
Startup .26.1 owns input handling.

## December 9 output repair

The old output opens stripped trailing spaces and opened the constraint
file before checking the clock destination. Two arguments could also
resolve to one file. The focused regression reproduced 22 failed
assertions before the repair, including two new case aliases on the
checkout volume.

Startup .26.2 added destination checks and staging under
`.linkedspec-data/scratch`. It compared existing file identities and initially
used an exclusive link for a new destination. The focused suite covers
trailing spaces, existing outputs, invalid clock paths, input aliases,
two output aliases and an unused clock argument.

## December 9 portable execution

Startup .26.3 selects Perl through `PATH`. Without a third argument,
`ptchange` derives `.linkedspec-data/scratch/ptchange-of.txt` from the
script checkout. Explicit relative paths still resolve in the caller's
directory. A separate working directory and an isolated copy reproduced
the old interpreter failure and accidental overwrite of an existing
caller file. All 70 focused assertions pass after six failures on the
previous implementation. .26.4 owns Phase 0 wiring for the two utility
suites, and .26.5 owns full verification.

## December 9 filesystem portability

The .26.2 installer failed on the first new output when a standalone Perl
runner returned `EOPNOTSUPP` for `link`. Four output assertions failed.
Startup .26.6 uses exclusive file creation to reserve the new destinations,
compares their file identities and installs the staged files by renaming
them on the checkout volume. On error it removes only reservations and new
outputs whose identity still matches the recorded file. Both files match
the expected bytes with hard links disabled. The native hard-link and case
alias controls pass on the checkout volume. The unsupported operation was
simulated inside the fixture process.

## December 10 regression wiring

Phase 0 runs `t/gdcheck.t` and `t/ptchange.t` in fresh Perl processes
under `timing_utility_regressions`. It checks each result and assertion
plan. The focused Phase 0 selector rejected the absent group before
the change and ran its four assertions afterward. The two suites also
pass directly. Full canonical verification belongs to startup .26.5.
