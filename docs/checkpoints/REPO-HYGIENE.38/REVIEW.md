# December 16 artifact cleanup

At `67e2bb0d5`, `docs` occupied about 15.1 GiB. About 15.0 GiB was under
`docs/checkpoints`, mostly historical captures, compressed checkpoint inputs
and patch snapshots. Git tracked about 12.6 GiB under `docs`. The mdBook
source occupied 3,500 KiB. After cleanup, `docs` occupied about 13.65 GiB.

| Reviewed group | Allocated file bytes removed |
| --- | ---: |
| Idle Cargo target, counted once per inode | 15,906,160,640 |
| Five checkpoint aliases reconstructed from tracked chunks | 1,556,574,208 |
| 27 complete historical audit replays | 2,296,332,288 |
| 20 idle managed runs | 1,656,184,832 |
| Four superseded canonical CI logs | 175,747,072 |
| Total | 21,590,999,040 |

The Rust census also agreed with `du -ks rust/target` at 15,533,360 KiB.
Cargo's logical size includes repeated hardlink names. The table counts
allocated file blocks and excludes directory metadata, disposable new build
output and unrelated free-space changes on the shared volume.

`copies_cleanup.py` checks the current checkout and Git ignore state,
compares each alias against the reconstructed chunk digest, and compares
each complete audit replay against the retained ZIP manifest. Managed runs
require a valid marker, a drained process group and an idle directory. The
eight older runs with rollover fixture links qualified after those exact
links were identified. The cleanup traverses directory entries without
following links. The scoped removal control preserved its adjacent file.

Four groups of historical fixture trees contain 164 large files identical
to retained Git blobs. Their 4,923,334,656 allocated bytes are outside the
disposal totals. Each tree appears in a historical report, and some readers
open the recorded path. `REPO-HYGIENE.26` owns rebuilding the input trees
before use. The task `TYPE-REFERENCE-BOOK.1.2.23.4.45.3` owns tracked artifact
classification, source preservation and coordination for any history repair.

## Verification commands

The dated cleanup first ran each selection without `--apply` and reviewed
the boundaries. The same selections then ran with `--apply` and checked
for residue. The successful receiver-guard receipt stayed available for
the `superseded-logs` check.

```bash
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.38/controls.py
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.38/rust_cleanup.py
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.38/copies_cleanup.py aliases
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.38/copies_cleanup.py replays
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.38/copies_cleanup.py abandoned
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.38/copies_cleanup.py superseded-logs
```

The offline CLI check used an empty target inside a managed run. The wrapper
removed the build when the run ended. Later wrapper use may recreate an empty
`rust/target` directory.

```bash
bash tools/project_data_run.sh bash -s <<'SH'
set -eu
export CARGO_TARGET_DIR="$TMPDIR/cargo-proof"
export CARGO_BUILD_JOBS=1
export CARGO_NET_OFFLINE=true
bash tools/run_cargo_local.sh build --manifest-path rust/Cargo.toml --locked --offline -p linkedspec-runtime --bin linkedspec-rust
actual=$("$CARGO_TARGET_DIR/debug/linkedspec-rust" --inline-spec 'Top:: /x/ I { return("ok") }' --input x)
test "$actual" = '"ok"'
SH
```
