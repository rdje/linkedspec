# December 22 requested artifact cleanup

The disposal removed 4,196,786,176 allocated file bytes.

| Scope | Removed file names | Allocated file bytes |
| --- | ---: | ---: |
| `rust/target` | 9,290 | 2,987,884,544 |
| Standalone compiler intermediates in `.linkedspec-data` | 1,224 | 935,288,832 |
| 10 older mdBook renders in `.linkedspec-data` | 900 | 273,612,800 |

For `rust/target`, `du -x -k -s rust/target` gave 2,917,856 KiB, matching the
3,155-inode census. Cargo reported the logical per-name total. The archived
compiler and render selection required one link per selected file. These totals
describe the removed files. Volume free space also reflects other writes and
the filesystem's allocation behavior.

The compiled Rust CLI returned the JSON string `"ok"` before the clean. The
target was absent afterward and `cargo metadata --locked --offline` passed.
The guarded archive selection rejected an open compiler file at the actual
disposal boundary. The unattended plan digest matched the reviewed digest on
the apply pass, and the script checked every selected path after removal.

The archived compiler paths contain retained executables and dependency stores.
The 26,336,660 KiB RGX checkout under `rgx-adoption-2162/exact-replay/vendor/rgx`
is a separate repository. Historical reader trees remain covered by
`REPO-HYGIENE.26`. `TYPE-REFERENCE-BOOK.1.2.23.4.45.3` owns the tracked
checkpoint artifact audit.

The commands below show the selection and residue checks. The archived
candidate set reflects the files present when each command runs. The historical
allocated blocks and live-process observations cannot be recreated from Git.

```sh
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.38/rust_cleanup.py
du -x -k -s rust/target
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.40/cleanup.py
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.40/cleanup.py --check-held-file
bash tools/run_cargo_local.sh metadata --manifest-path rust/Cargo.toml --locked --offline --format-version 1
bash tools/run_mdbook_local.sh
```
