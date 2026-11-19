# Bounded outgoing monitor retention — 2026-11-19

Owner: `TYPE-REFERENCE-BOOK.1.2.23.4.45.2.2`. Activation:
`1c8a64295f27dd8a04abb434159bb40c2b0afe41`. Generated observations and native
channels are ignored under `.linkedspec-data/monitor-retention45-2026-11-19/`
and `.linkedspec-data/generated-artifact-repair/`; none are Git inputs.

## Result and normal use

The monitor streams the actual Git pack through a bounded accumulator. Default
diagnostics live in the validated managed run and disappear after wrapper drain.
Only `.monitor-schema`, `.publish-lock` and `latest.json` persist under
`.linkedspec-data/push-monitor-v2/`. The receipt is bounded to131072 bytes and
replaces its predecessor atomically. It describes the committed range against
cached origin/main; it excludes unstaged and staged changes.

```bash
bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py
# Only when an active local consumer needs the raw bytes:
bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py --retain-pack
# Recurring regression; its explicit capture also stays in leased scratch:
bash tools/run_python_project_data.sh tools/test_outgoing_monitor.py
```

Explicit capture retains a timestamped raw pack and complete diagnostics under
ignored `.linkedspec-data/push-monitor/`. This option is not an automatic
retention policy. Dispose of verified inactive captures after their consumers
finish. Existing unrelated captures are never swept by the producer.

## Actual distinguishing observations

* `baseline.py` runs the exact Git1c8 legacy source after checking its old output
  root. At22 commits ahead it writes146696756 bytes, SHA256
  `354a8007b4cf26454d5cc50cc7a47cdfe8df6e7a8dc440874a4472a9d9f53b64`.
* `capture.py --case default-qualified` runs final source SHA256
  `82bdf3fffc3fc02b6875d78742a3962376a45e3919f9f02f488e51e92be3bee0`:
  identical native byte count/hash, no new legacy capture, latest store3 files,
  managed run absent. Earlier default and explicit-capture observations also
  match the same baseline. They name their actual earlier source identities.
* `controls.py --case controls2` passes28 expected refusals, including native
  framing/checksum corruption, path/repository/link/overwrite/ownership and
  historical source-preimage changes. These are private specimens, not28
  operational measurements.
* The first publisher prototype leaves one UUID temporary when a real child
  exits71 immediately before rename. Publication temporaries now live inside
  managed scratch. `crash_probe.py --case crash-after --expected-temporaries 0`
  observes actual71, the prior complete receipt unchanged, exactly3 persistent
  files and the child run absent. The original failed prototype result remains
  local and is not relabeled.
* `tools/test_outgoing_monitor.py` passes three real current-Git measurements
  (two defaults and one explicit capture), six negative controls, native empty
  PACK chunks1/7/32, and abrupt exit71. Its private output roots are inside the
  managed run. Canonical CI runs this regression after RAM admission.

`validate_retained.py` actually completes `git index-pack --index-version=2
--threads=1` and `git verify-pack -v`, both exit0 with empty stderr. The completed
native index contains7440 logical/7440 packed objects, zero extras; raw pack
hash/count and footer agree with the retained receipt. Its first post-reader
then raises TypeError because a list shadows `logical()`. The corrected
`--recover` path reads those completed channels without rerunning the native
commands and checks the still-current raw/index bytes. The original post-stat
preimage was not saved and receives no historical identity credit. This does
not close independent native admission30 or outer provenance4.2.

After those consumers finish, `retire_case_raw.py` removes only the two case
packs and completed index:293602904 logical/293609472 allocated file bytes.
It checks exact source receipts, single-link identities/hashes, actual host
lsof and per-file held roots before unlink. A held-inode control refuses.
Metadata and every unrelated old capture remain. The final default measurement
again passes after disposal. These are file-accounting observations, not a
physical/APFS free-space claim; exact old raw replay is intentionally unavailable.

## Historical compatibility and CI source stages

The exact old monitor reviewer rejects current producer source with native1
(`sealed artifact bytes`). The current reviewer resolves only its two evolved
source files through exact Git1c8 mode/path/blob/hash identities using
`historical_sources.py`. It then passes with all original138 seal identities,
artifact populations, counts and historical observations unchanged.

The new canonical CI call is admitted through authored
`doctrine/monitor_retention_ci.json`. Its exact current hashes and retained Git
preimages compose before the existing generated-artifact and RAM inverses.
There are no captured source bodies or generated proof snapshots in this table.
`tools/test_historical_objective_images.py` and the historical objective producer
pass. Fourteen new monitor stage controls are separate from the unchanged714
older governance denials; every earlier falsifier keeps its original stage.
Neither source admission nor historical evidence integrity reruns old objectives.

## Reproduction boundaries

The baseline/capture/crash/control/disposal instruments require a fresh case
name or their exact original activation; inspect existing local results instead
of rerunning one-shot disposal. The recurring test is the maintained repeatable
behavior gate. The historical objective command is:

```bash
bash tools/run_python_project_data.sh tools/test_historical_objective_images.py
bash tools/run_python_project_data.sh docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.2.1-proof.py
```

Authored producers, recipes, dependency declarations and concise outcomes are
tracked. Generated packs, input captures, reports and channels are not. Exact
historical inode/native/toolchain/OS/first-use/per-read/outer custody remains
`TYPE-REFERENCE-BOOK.1.2.23.4.2`-owned. No remote refresh, wire-size forecast,
future byte identity, broad runtime admission or physical reclamation follows.
Exact staged canonical CI and normal hooks govern this infrastructure landing.

## Landing document pressure

The first exact-staged canonical attempt reaches README routing and rejects task
aggregate12585863 bytes against the unchanged12582912-byte cap. Only owned CI
process group34461 is stopped (native143). Duplicated uncommitted narrative is
routed here while the task retains its operative ownership/acceptance/scope/tier/
checks/claim/outcome fields. Accepted predecessor task bytes and every cap stay
unchanged. The corrected staged candidate requires a fresh complete gate; no
receipt from the stopped attempt is credited.
