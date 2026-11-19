# Verified history-fixture copy disposal

Owner: REPO-HYGIENE.24.2. Clean activation:
07b219cbf0eb16262d5aa688e8bbdbf7c7bd9e2c, the canonical fixture-lifetime repair.

## Selection and preservation

The old history-rollover-eof namespace contains588 runs and942973 entries:
819068 regular files,120965 directories and2940 symlinks. The current producer
declares Git source b2156813fffed53622e640583a46a4ca94186a08. Its88 canonical
history inputs remain in Git. The classifier accepts only ordinary fixture-view
copies with the exact canonical path, mode, byte length and full SHA256, current
owner/device and a single link. Every other entry remains outside the selection.
No repository/device boundary was present in this census; links are never followed.

The final plan qualifies716184 distinct inodes/names across all588 runs:
57546479256 logical bytes and58872102912 allocated file bytes. All716184 are now
removed. Final residue is exactly226789 entries:102884 unmatched regular files,
120965 directories and2940 symlinks. Every retained regular payload and logical
stat identity matches its before record; link targets and directory identities
remain unchanged. Allocated-block counts are diagnostic, following the qualified
Rust cleanup observation. No authored canonical source or unique unmatched input
is removed. Further unmatched-copy classification is owned by REPO-HYGIENE.24.4.

## Actual controls and use

The first private closed-alias test accidentally observes the production namespace
while its real census is active. lsof correctly refuses it. Passing the private
namespace explicitly repairs the test without weakening the observer. That first
read-only census finishes before a requested stop; its unused plan remains local.

Review adds a per-file check that the named root still equals the held root.
Actual root replacement passes the former directory/marker conditions without any
unlink; the repaired check refuses it. The complete plan is regenerated against
the final source before production disposal. Twelve final controls pass, including
ten refusals: payload digest/corruption, inode/root replacement, hardlink, symlink,
repository marker, lexical escape and an actual open inode alias. Healthy copy and
closed-alias observations pass. An earlier stdout count conflates controls and
refusals; the qualified run reports both accurately and supersedes that label only.

The production observer returns0, empty stderr and zero hits. Before every unlink,
the instrument checks the root, rewalks checked directory handles without following
links, verifies current file identity and hashes the actual bytes. A per-file local
journal records disposal. The final census verifies complete selected absence and
retained-file byte preservation. No bulk payload archive is created or committed.

After disposal, the maintained public regression regenerates its source views
from Git and passes all41 checks. Its managed run is absent after group drain,
its ignored report survives, and the same588 legacy run directories remain.

## Dated footprint and recipes

GNU du, `gdu -sx -B1`, measures the legacy namespace61203636224 ->2331533312 bytes.
The whole repository measures269986222080 ->211270926336 bytes, a58715295744-byte
reduction by that method, including local plan/journal/report overhead and prior
canonical build regeneration. These are file-allocation observations, not physical
APFS free-space causation or a promise of identical historical metadata replay.

The exact dated one-shot commands below refuse reuse of existing outputs. They
require the activation boundary and final source identities; do not rerun them as
generic cleanup commands in a later session.

```bash
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.24.2/controls.py
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.24.2/cleanup.py plan
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.24.2/cleanup.py dispose
bash tools/project_data_run.sh bash docs/checkpoints/REPO-HYGIENE.24/launch.sh .linkedspec-data/repo-hygiene24-disposal-2026-11-19/regeneration.json .linkedspec-data/repo-hygiene24-disposal-2026-11-19/regeneration-run.txt
```

Authored producers/controls and the public source inputs remain tracked. Plans,
journals, reports and channels remain ignored under
.linkedspec-data/repo-hygiene24-disposal-2026-11-19 and
.linkedspec-data/generated-artifact-repair. Exact historical inode recreation and full
native/first-use/outer replay remain unavailable, owned by broader4.2. This focused
local disposal does not claim full native/backend admission or published-history
repair. The earlier canonical producer repair remains independently accepted.
