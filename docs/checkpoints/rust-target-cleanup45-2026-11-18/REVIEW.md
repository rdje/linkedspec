# Rust target regeneration and cleanup

Owner: TYPE-REFERENCE-BOOK.1.2.23.4.45.2.1. Activation:9cb37953e4020335244ecbe437c03a9183060ce1.

## Scope and recipe

Only the primary rust/target is selected. It is ignored generated Cargo output,
with no tracked file. The guard rejects symbolic entries, unexpected types,
other owners/devices and nested Git markers. Host lsof must establish an idle
target. It seals a complete descendant stat fingerprint, renames the root on the
same volume and verifies that fingerprint before running a fresh build.

Quarantine, build and disposition are separate explicit modes of cleanup.py:

```bash
bash tools/run_python_project_data.sh docs/checkpoints/rust-target-cleanup45-2026-11-18/cleanup.py --prepare --expected-head 9cb37953e4020335244ecbe437c03a9183060ce1
# Check current host RAM/headroom before this single-worker build:
bash tools/run_python_project_data.sh docs/checkpoints/rust-target-cleanup45-2026-11-18/cleanup.py --build --expected-head 9cb37953e4020335244ecbe437c03a9183060ce1
# Inspect actual successful six-test completion before disposition:
bash tools/run_python_project_data.sh docs/checkpoints/rust-target-cleanup45-2026-11-18/cleanup.py --dispose --expected-head 9cb37953e4020335244ecbe437c03a9183060ce1
```

These are dated one-shot commands, not instructions to replay the removal on a
later checkout. The source-sealed local state refuses an existing/changed
activation or source. It records intent before namespace transitions. A failed
build restores the old target after checking liveness and preserves new failed
output locally. An interruption requires inspecting actual roots, state and
processes; do not infer success from a log or overwrite a surviving directory.

The actual build is the ordinary public Cargo command:

```bash
CARGO_BUILD_JOBS=1 RUST_TEST_THREADS=1 \
bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml \
  --locked --offline --target-dir rust/target \
  -p linkedspec-runtime --test rule_call_result_selection
```

It exercises the existing six tests through normal, serialized and generated
plan execution, including ordinary return kinds, null/missing reads, signed
selection, static lookup and the pure-function parser-state fence. Package
stores and prepared RGX outputs remain; this is prepared dependency reuse, not
a cold dependency bootstrap, full Rust suite or native/outer admission. No other
Git repository is cleaned or modified by this cleanup.

## Accounting and actual controls

Before quarantine:822736 regular-file names,115915 unique file inodes,1329
directories;42526095984 logical unique/42762395648 allocated file bytes.
967 inodes also have links outside this target.42508267520 allocated file bytes
belong to inodes with no outside links at this dated census. These metadata
counts are not physical/APFS net free-space measurements. The public Cargo
dry-run reports207.2GiB by counting hardlinked names repeatedly.

The tiny actual control creates one generated2432-byte file and a second hardlink.
Unique file bytes/allocation remain unchanged; independent apparent du with
--count-links gains exactly2432 bytes. The naive unique-byte interpretation is
RED. Actual held-file RED/closed GREEN, symbolic-child and nested-marker RED
controls pass; removing the second alias preserves the original exact bytes.

A default Cargo clean --dry-run on an empty fixture creates a352-byte
.rustc_info.json. The initial extra-file assumption was rejected by the actual
fixture census. With CARGO_CACHE_RUSTC_INFO=0, preview file counts are0/1/2 and
all before/after descendant identities are unchanged. The empty target is
reported as one directory. The [official Cargo environment contract](https://doc.rust-lang.org/cargo/reference/environment-variables.html)
documents the compiler-cache switch. Clean/preview modes use it; the fresh build
keeps ordinary build behavior. This prevents a clean step from recreating that
cache after removal.

## RAM intervention and continuity

The first preparation stopped143 during rising host usage from another project's
build. Its intent was recorded, but the original root inode544543758 remained
in place: no rename, compilation or deletion. The stopped619-byte state and
85-byte preview log remain ignored separately. Only the owned process stopped;
other projects were untouched. Subsequent headroom recovered. The fresh build's
immediate check found14734131200 bytes available including file cache,42.8%
estimated in use, against an expected6GB peak plus2GB reserve. These are changing
host diagnostics, not a portable memory benchmark; monitor actual usage/trend.

Current plans, logs and state remain ignored beneath
.linkedspec-data/rust-target-cleanup45-2026-11-18; invocation logs are under
.linkedspec-data/generated-artifact-repair. No generated proof archive is tracked.
Exact historical raw outputs are not promised by a fresh checkout. The authored
recipe and concise results are retained; native/outer4.2 and output audit45.3
remain separately owned.

## Actual disposition and observer repair

The first fresh six tests passed; the quarantined original822736 file names
were then removed through Cargo. The old root is absent. The initial post-clean
stat-only gate refused because the aggregate fingerprint changed: allocated
file bytes1995493376 ->1980317696, with aggregate logical/name/inode counts equal.
That first attempt saved only an aggregate digest, so no exact per-path preimage
is now available. Its refused source/state and failed single-inode/rounding
hypotheses remain recorded. No historical before-image or passing result is
manufactured. Buffered/mapped fixture observations do not establish that first
cause; the mapped controls also change other stat fields.

One focused reproduction fixes the observation surface: quarantine the current
generated replacement, pass the same six tests from a new empty primary target,
then retain per-path SHA256/stat epochs before and after public Cargo clean of
the backup. Both native exits are0; all3708 payloads and complete stat records
are exact across that cleanup. The backup is absent. A later explicit read/flush
verifies2737 unique payloads/3708 names and every logical stat field against
those retained actual records, while six entries change only st_blocks.
Allocation drops1993121792 ->1980317696 bytes. No specific filesystem mechanism
is inferred. This actual counterexample invalidates treating allocated blocks
as stable logical identity. The new reader verifies bytes/logical metadata and
reports allocation separately. The first aggregate-only case remains qualified
under native/outer4.2; it is not retroactively passed.

The actual reader rejects an in-memory corrupt expected SHA at its payload gate
and a corrupt expected inode at its logical-stat gate. Original observations and
target bytes remain unchanged. The inode control first catches a field-counter
mapping/list bug; counting field keys repairs it, and both actual controls pass
on the corrected reader. The final healthy reader passes, including the six
allocation-only transitions. Full ledgers/logs stay ignored under transition-repro;
authored code and these concise results are tracked.

Current rust/target has3708 names/2737 unique file inodes/287 directories,
1973225005 logical unique and1980317696 allocated file bytes, with no outside
links. Both original and reproduction quarantines are absent. The latest root
GNU du total is265335283712 bytes, versus305641373696 after monitor cleanup and
361113448448 before it. The95.78GB difference is directory metadata accounting,
not physical/APFS net free-space causality. The current roughly2GB target stays
available; source/package/prepared dependency stores remain. Full Rust/native
admission is not inferred. Next P1 REPO-HYGIENE.24 repairs recurring fixture growth.
