# Managed history-fixture lifetime and ignored report safety

Owner: REPO-HYGIENE.24.1. Activation:288a450e13dc27457a56e2d901aca2aace7722e4.

## Concrete defect and repair

The exact committed helper6ba569e01a06dd8a3b31718561e9b2266c8a3a6f9ff7729a3cd89dd7221e75cc
passes its41 semantic checks but creates repaired-d_sj23v2 under the fixed
.linkedspec-data/scratch/history-rollover-eof namespace. That104124416-byte
allocated view survives after the owned managed child exits. The child run itself
is absent: the fixture was allocated outside its lifetime. This is a dated single
invocation, not a growth-rate projection or permission to remove every old view.

The pure project_report_path helper also accepts README.md as a report path.
The witness calls only the validator and verifies the source hash unchanged;
no source overwrite is attempted. The old final write_text could overwrite an
authored or existing output if given that path.

Current fixtures use the wrapper's live marker-v2 run with directory/device/owner,
symlink/Git-boundary, token/checkout/state and wrapper-liveness checks. Unwrapped
calls have no temporary fallback. The existing wrapper supplies success/default
failure cleanup and explicit failure retention; that shared wrapper is unchanged.

Reports require a fresh .linkedspec-data path outside the active run. A descriptor
walk rechecks directory boundaries before exclusive no-follow creation,0600 mode
and flush. Source paths, existing reports and other Git repositories are refused.
Guard review also caught lexical ROOT/.. acceptance in the new directory validator;
literal parent-component rejection and its distinguishing pure control repair it.

## Actual focused outcomes

Final producer SHA256:
52c8969bf03e4ff64ee8124c652fdb73dc04ce34518281eced539750d3c3838d.

The after-final public invocation exits0 with exactly the same41 ordered semantic
results as the committed before case. It creates no legacy view, its managed run
is absent after group drain and its6270744-byte ignored report survives.
The default-failure and retained-failure cases inject a read-only Git diff command
failure after fixture construction. Only the two ordinary-EOF checks are false;
the other39 semantic results remain healthy. Both native exits are1 and both
explicit reports survive. Default failure removes its run; requested retention
keeps the run until the public purge command removes that single known run in a
fresh isolated scratch namespace. No unrelated retained run is considered.

Thirteen reason-sensitive controls pass: existing-report validation and writer
preserve bytes; source/traversal/absolute/Git destinations, lexical directory
escape, ephemeral report path, symbolic parent, nested Git marker, unwrapped
allocation, outside root and wrong ownership token reject. The positive report
is0600. Outside/source candidates reach pure validators only; all written fixture
bytes remain ignored under this checkout. Earlier candidate/refusal observations
remain local; the final source is what the canonical candidate admits.

## Recipes and boundaries

The authored capture.py and launch.sh run a nested independent managed group,
store only relative project locators and preserve actual stdout/stderr, reports,
source hashes and lifecycle observations under
.linkedspec-data/repo-hygiene24-2026-11-18. Fault shims are generated locally and
permit only public Git source reads. No new Git repository is created; fixture
views use the existing parent's read-only Git metadata.

Dated one-shot commands used before/after source modification:

```bash
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.24/capture.py --kind before --case before
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.24/capture.py --kind after --case after-final
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.24/capture.py --kind failure --case failure-final
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.24/capture.py --kind retained --case retained-final
bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.24/test_paths.py --final
```

Existing cases refuse overwrite. These are bounded source-bound observations,
not a promise of exact historical native replay. The unchanged current regression
runs normally through tools/run_python_project_data.sh; optional reports must
use a fresh ignored path. No generated report/snapshot/archive is staged in Git.

Old fixed-namespace views remain preserved for separate classification/disposal
REPO-HYGIENE.24.2. Retain unmatched authored inputs and every repository boundary.
The final source changes recurring storage behavior and therefore requires exact
staged canonical CI before landing. Full native/outer provenance remains4.2;
focused lifecycle results do not imply broader language/backend admission.
