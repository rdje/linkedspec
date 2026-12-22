# Reclaim post-CI build artifacts

Canonical CI passed at `c5a090a43`. Its wrapper removed the 13,718,112 KiB
managed run directory at exit. That directory was observed during the active
run. The cleanup below started after the receipt had been promoted and Git
was clean.

| Scope | Removed file names | Allocated file bytes |
| --- | ---: | ---: |
| Idle `rust/target` | 34,349 | 9,139,625,984 |
| Four superseded verification logs | 4 | 602,112 |
| Total | 34,353 | 9,140,228,096 |

The target inventory found 13,106 unique inodes and zero externally linked
inodes. `du -x -k -s rust/target` independently measured 8,925,416 KiB.
Cargo's per-name result was 13.6 GiB. The target was absent immediately after
the clean, and locked offline `cargo metadata` completed with the same manifest
and lockfile. The metadata command recreated only 4 KiB of compiler metadata.
The committed CI receipt remained valid through the disposal.

The four logs in `.linkedspec-data/logs` had the prefix
`mdbook-no-size-limit-ce6c65b3-` and these suffixes and fingerprints. The
read-only receipt check and the existing `REPO-HYGIENE.38` regular-file,
ignore, liveness and deletion helpers qualified them. A tracked-source search
at the activation commit found no reader for those paths. The current successful
`canonical-puc54.log` transcript kept its inode and metadata.

| Log suffix | SHA-256 |
| --- | --- |
| `canonical.log` | `c7d76a1be69f868e5257bc01296eb5e8439e2aa654419fb3f36eebe5ff1a7285` |
| `canonical-retry.log` | `ff07d65f3c11788b7829e85bb4198682265b467d5732276f4a023ca0677e952d` |
| `replay.log` | `5f4f7e5c1d11e7b49157ea27e5dc62c85c5e1f4fcb30ed76d5d6bb299b2336c9` |
| `carriers.log` | `d5a6ecfd9fb5e85f38f425904e307472ea943444657af54e0880f6cb46576927` |

The review kept the older logs named by existing readers, historical replay
inputs, nested repositories and package stores. Allocation describes the
selected files. Shared volume free space is a separate observation.

After disposal, `du -x -k -d 1 .` reported 160,068,824 KiB for the checkout,
106,364,428 KiB for `.linkedspec-data` and 5,868 KiB for `rust`.

```sh
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.38/rust_cleanup.py
du -x -k -s rust/target
bash tools/run_cargo_local.sh metadata --manifest-path rust/Cargo.toml --locked --offline --format-version 1
bash tools/run_mdbook_local.sh
```
