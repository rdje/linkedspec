# Two-pack opaque-byte recovery review

Owner: `TYPE-REFERENCE-BOOK.1.2.23.4.45.1.0`.
Activation: `08e40f997d93e20128cf1ce22edfe531dbd3c344`.

## Result and recovery

Both dated source packs in `source-before.json` remain untouched. The independent
inverse reproduces all 175,920,419 original bytes, including direct comparison
with the live originals. Qualified output contains 2,841 unique ranges, including
121 COPY/literal recipes, and 47,583,349 payload bytes. This excludes supporting
evidence and dictionary blobs already in Git. No physical or net-space saving,
whole-cohort projection, native-pack admission or deletion is claimed.

```sh
bash tools/run_python_project_data.sh docs/checkpoints/monitor-pack-recovery45-2026-11-18/review.py
bash tools/run_python_project_data.sh docs/checkpoints/monitor-pack-recovery45-2026-11-18/review.py --originals
```

Use the readonly review, never replay the one-shot writers. Full repository Git
history supplies the hash-verified dictionary blobs, all reachable from the
activation. Public Git index/verify observations provide optional segmentation
and dictionary hints; complete ordered ranges and original-byte comparisons are
the preservation oracle. No dependency implementation is examined or executed.

## Refusals and qualification

The original conservative encoder retains 111,443,113 payload bytes with three
recipes. Its actual diagnostic shows useful byte matches abandoned after a
257-byte literal gap. That attempt and its inputs remain intact. The qualified
encoder retains longer literal gaps and selects recipes by actual encoded size;
unhelpful ranges stay literal. It scans bounded content anchors and slices large
ranges without inferring compression semantics.

Eight semantic controls reject negative/outside/Boolean COPY parameters, omitted
operations, an in-bounds wrong COPY, changed dictionary identity, coherent trailing
recipe bytes and changed encoded payload. A valid-range reorder is independently
RED against the actual original bytes. All originals remain unchanged.

A real Git README blob under a private eight-byte limit exposes body fetching
before the original reader's size check. The qualified reader checks native Git
type/size metadata first and refuses before fetching the body. This establishes
the ordering at that private limit, not a measured 64 MiB oversized-body test.
The final bounded reader verifies both encoder epochs. Payload parts are at most
31 MiB with four retained; dictionaries are at most 64 MiB with four retained;
recipes inflate to at most 8 MiB. Native index work uses one worker.

## Evidence boundary

`review-input-identities.json` seals the actual final reader, earlier producer
epochs, manifests, payloads, full native channels and controls. Before-use archives
retain the operational pack receipts, codec/reader/wrapper inputs and later
qualified/control inputs. Preparation generators and outer capture are not all
established before their own first uses. Full native/toolchain, physical,
per-read and source-origin custody remains owned by4.2/SESSION5. Earlier native
pack-admission owner30 remains open. These are exact byte preservation checks,
not proof of the original producer's input origin or semantic correctness.

Full frozen-cohort copy45.1.1 follows; canonical admission and any original-pack
disposal remain45.2. Neither source pack has been moved or removed.
