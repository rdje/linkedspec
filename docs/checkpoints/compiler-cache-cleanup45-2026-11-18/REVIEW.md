# Guarded incremental compiler-cache disposal

Owner: `TYPE-REFERENCE-BOOK.1.2.23.4.45.0`.
Clean activation: `fc5966eaab3f88abaa5133ffd6d1612b3544c2d6`.

The director requests safe cleanup after reporting321.5GB total, including231.6GB
mixed project data and39.5GB regenerable Rust data. The supplied figures are not
this proof's measurements. This slice selects only recognized compiler outputs
from `rust/target/debug/incremental` and
`.linkedspec-data/cache/nested-tree-rust-emitted-target/debug/incremental`.
Package stores, native libraries, executables, source/proof views and every other
repository remain outside disposal. The accepted46.3 pure guard is retained
before adaptation to these exact roots; no old writer is replayed.

Exactly1,410 names/unique inodes are removed. Their original metadata totals
6,585,719,947 logical and6,588,628,992 allocated bytes. This is not a claim about
physical/APFS volume free-space causality. All25,720 other namespace entries
remain. Selected groups are regular/nonexecutable, older than activation, fully
closed by device/inode/link count, recognizable by opaque compiler headers, and
unbound by the complete activation claim namespace in every durability mode.
Full payload hashes and identities are checked again before unlink. Disposable
payload bytes are intentionally not archived; exact historical builds are not
reproducible from this record.

Both old incremental roots are reversibly quarantined before one public offline
Rust target runs with one Cargo worker. All six rule-call-result-selection tests
pass. Actual command/exit/full channels and the after-use executable copy survive.
This is one warm route, not cold bootstrap, the whole Rust suite or native closure.
The build recreates a cache, retained at
`.linkedspec-data/verification/compiler-cleanup45-recreated-0` after restoring the
old roots. Its later `du` observation is912,124 KiB; no physical net-free-space
claim follows.

The original all-entry metadata guard refuses after the passing build. The
qualified snapshot identifies exactly eight retained files whose outside aliases
disappear during that interval. Mode/device/inode/size/mtime/allocated blocks
remain exact; link count decreases without losing a captured name, and ctime
does not move backward. A same-volume actual hardlink/unlink control reproduces
this transition with unchanged payload. Ten controls reject changed payload stat
fields, increased links, missing captured aliases, reversed ctime and any movement
of a selected inode. The original refusal, actual instrument/input epochs and
both before/after snapshots remain. No Rust implementation or original outside
alias pathname is inferred.

All selected inodes remain original-exact. Every retained file preserves its
original payload stat identity; its sealed post-Rust complete stat identity then
remains exact through disposal. Directories preserve mode/device/inode while
deleting children can change their other metadata. The exact final namespace is
independently captured and reconciled with original-minus-selected names. Fresh
successful same-user alias-aware `lsof` observations precede quarantine and
disposal. An actually open private alias is refused at native exit0, distinguishing
activity from inspection denial. Twelve qualified private controls and five
independent retained-evidence corruptions pass. The first private closure control
and its distinct executed metadata-only-model qualification are both retained.

Supported readonly recovery:

```bash
bash tools/run_python_project_data.sh docs/checkpoints/compiler-cache-cleanup45-2026-11-18/review.py
bash tools/run_python_project_data.sh docs/checkpoints/compiler-cache-cleanup45-2026-11-18/review.py --current
```

Default recovery checks the dated snapshot, instruments, aliases/headers/fates,
native Rust/liveness observations and corruption controls. `--current` additionally
compares the dated remaining namespace. Later compiler work can legitimately make
that optional comparison stale. Never replay preparation, capture, phase or
publication writers.

The historical reader verifies the uncompressed size and digest of the Rust
test executable from the ignored archive. Restore the exact captured bytes from
the original Git revision if the local copy is missing:

```bash
packet=docs/checkpoints/compiler-cache-cleanup45-2026-11-18
mirror=".linkedspec-data/historical-artifacts/$packet"
source="05a17b159fa3bd7a506c53d83bdf7e2523310e2e:$packet/actual-test-executable.gz"
git cat-file -e "$source" && mkdir -p "$mirror" &&
  (set -o noclobber
   git cat-file blob "$source" > "$mirror/actual-test-executable.gz")
```

For a current build and run, use Cargo's regular test entrypoint. This command
produces the current target in project-local storage. The historical verifier
uses the captured executable as data.

```bash
CARGO_BUILD_JOBS=1 bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline -p linkedspec-runtime --test rule_call_result_selection
```

Actual owned instruments and logical inputs are retained before their respective
phase uses. Full external toolchain/library/native/cache/OS, per-read/physical/
outer-first-use/source-origin custody remains4.2/SESSION5. Unrelated process
metadata is not retained. Liveness is a successful same-user boundary observation,
not an other-user/future/concurrent-adversary guarantee. No application-feature,
binding, fixture, full semantic/native or registration admission follows.

The post-fc5966eaa monitor estimates111,358,663 non-thin bytes/13 ahead against
cached published3e04, excluding this slice. Its raw pack stays ignored on this
volume. Selected metadata is copied after use; the producer retains its own
before-use logical inputs. No remote refresh, wire/server or future-size promise
is made. Broader actual-pack/native repairs stay30/4.2. Cleanup45.1 qualifies safe
recovery before changing older monitor data; larger source/proof views remain
lifecycle24/native4.2 owned.
