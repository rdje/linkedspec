# Frozen cohort and largest-pack seed

Owner: `TYPE-REFERENCE-BOOK.1.2.23.4.45.1.1.0`.
Activation: `3e680ddb6b60ccd8bdcff04d865269cf5c22418d`.

## Scope

The freezer stream-hashes all52 older main monitor estimates against their
captured operational receipts:55,471,996,809 bytes. Each dated stat identity is
unchanged at the end of encoding. The latest operational estimate and separate
no-sparse pack remain excluded and retained. All adjacent metadata remains.
The census is not a recoverable copy of all52 files.

The largest selected pack is
`.linkedspec-data/push-monitor/20261117T150115.671118Z/outgoing-estimate.pack`:
1,499,665,864 bytes, SHA256
`e02f8884315c897cc862e5e3555b36bd792cf8b33645962ef3a8a288dec61912`.
Its exact inverse uses50,923 unique ranges, including1,524 recipes, and
670,490,328 payload bytes. Supporting metadata and existing Git dictionaries are
excluded from that payload count. The actual result stays below768 MiB; it
provides no whole-cohort, future, physical or net-space projection.

## Readonly verification

```sh
bash tools/run_python_project_data.sh docs/checkpoints/monitor-cohort-seed45-2026-11-18/review_local.py
```

Task `TYPE-REFERENCE-BOOK.1.2.23.4.45.3.6.1` moved the generated manifest and
21 payload parts to their original relative paths under
`.linkedspec-data/historical-artifacts/`. The tracked manifest was compared
against the Git index. Each payload was verified against its recorded size and
SHA-256 before retiring its previous path. Cohort selection, dictionaries and
the sealed reviewer stay available at their recorded source paths.

The entrypoint links the exact inputs into managed scratch and runs the
original reviewer with its original relative layout. The inverse uses local
payloads and activation-reachable Git blobs. To restore a missing manifest
from an existing checkout with the recorded ancestry:

```bash
artifact=docs/checkpoints/monitor-cohort-seed45-2026-11-18/manifest.json
local_dir=.linkedspec-data/historical-artifacts
mkdir -p "$local_dir/$(dirname "$artifact")"
git show "4378be2dd:$artifact" > "$local_dir/$artifact"
chmod 644 "$local_dir/$artifact"
```

The original raw pack is absent from the current host. The original
`review.py --originals` requires the original cohort paths. The verified local
inverse checks the recorded source digest. It does not rerun the original
comparison. Retain the local payload parts for historical replay and keep the
one-shot writers retired.

An actual work-directory unavailability control independently checks that boundary.
Its first strict namespace guard refuses an additional native reverse-index
sidecar before any rename; that candidate/refusal is retained. The qualified
controller preserves both regular sidecars and the pack alias, makes the entire
encoder work directory unavailable for complete readonly recovery, then restores
the exact entries. No default-configuration cause or Git implementation is inferred.

Before-use archives preserve freezer/encoder/control inputs. Final source and
data identities are sealed before readonly review. Eight semantic controls
reject changed copy bounds/types/content, operation omission, dictionary
identity, coherent trailing recipe bytes and encoded payload identity. Reversing
valid decoded ranges is independently RED against live original bytes.

Public native Git index/verify runs on one worker. Dictionary type/size metadata
precedes its first body fetch; each body is Git-address/SHA256 verified. Its
actual stdout is retained by exact logical Git-blob identity, with full stderr
and command/result metadata, instead of another duplicate body file. Full other
native channels remain captured. The final review re-fetches and verifies those
exact logical stdout bodies. This is logical byte custody, with native/toolchain,
outer-first-use, physical, per-read and source-origin closure still4.2/SESSION5
owned. Native-pack admission owner30 is unchanged.

All originals remain untouched. The other51 frozen sources need complete cohort
integration; two already have qualified inverses in the earlier prototype.
Remaining-cohort45.1.1.1 and canonical45.2 admission precede
any original disposal. Nothing here promotes a runtime, fixture or native proof.

## Task-source pressure and next order

The first normal hook rejects aggregate task evidence at12,584,805/12,582,912
bytes. Its actual output is retained in commit-pressure-refusal.log.gz. Only new
uncommitted record prose/child summary is routed to task-record-before.md here;
all accepted/predecessor bodies remain unchanged. route_check.py reconstructs
the complete source and rejects four actual corruptions. No cap/tool change.
Capacity44 precedes further expansion, followed by new-monitor retention/reuse
and remaining-cohort integration under45.1.1.1; see FOLLOWUP.md in this checkpoint.

Task routing has a separate readonly entrypoint:

```sh
bash tools/run_python_project_data.sh docs/checkpoints/monitor-cohort-seed45-2026-11-18/route_check.py
```

Default mode checks the retained before/after images and controls. Optional
`--current` additionally compares the exact dated live overview; later task
evolution is outside that current boundary. The initial reader/result survive.
