# Source references for the requested publication

The December 23 publication starts with local `73dcfea0d` and fresh
remote `3e04f0830abb0338542027d7bf2d2634c34596e7`. The first outgoing commit,
`a9e2799c5`, added tracked CI logs and recovery archives. The prior repair
tool refuses this range because checked claim records depend on commits
inside it. A fast-forward push would publish those old objects even if a
later commit removed their paths. The current pack estimate does not change
that result.

## Claim source revisions

`TYPE-REFERENCE-BOOK.1.2.23.4.45.3.6.5.1` repairs the `durability.revision`
in the `.7`, `.8` and `.16` claim records. For each changed declaration,
`git ls-tree -rz` on the old and published revisions returns the same regular
file mode and blob ID for every declared input. The original assessment date,
hashes, recorded observations and claim scopes stay as recorded. The native
claim validator recomputes each requested SHA-256 from the published source.
It refuses an otherwise identical record pointed at the base's root commit.
The selected records are `docs/claims/TYPE-REFERENCE-BOOK.1.2.23.4.{7,8,16}.json`.

For example, compare the entry for the `.7` narrative producer, then run the
claim checker.

```bash
git ls-remote --exit-code origin refs/heads/main
input=docs/checkpoints/publication-custody-2026-11-04/narrative_boundary.py
git ls-tree -r 809ce9e4b9131534879b4113cc0939ad8eeb6145 -- "$input"
git ls-tree -r 3e04f0830abb0338542027d7bf2d2634c34596e7 -- "$input"
bash scripts/check_claim_verification.sh
```

For byte/mode comparison, repeat `git ls-tree -rz <revision> -- <input-path>`
for the paths in each affected declaration. Compare the complete tree entry.
The root-commit control changes only `durability.revision` in memory and calls
the same validator. It must reject a missing or mismatched historical input.

The focused run accepted the seven claims in the three records. Each selected
declaration's mode and blob checks and all three wrong-source controls passed.
Only the selected revision field changes in each record. The original source
revision remains in the dated history.

## Remaining source and publication prerequisites

The director instructed us on December 23 to preserve all Git history and
approved a fast-forward push after the generated-file cleanup is addressed.
The cleanup moves verified outputs to an ignored location and commits their
removal from the current tree. The older blobs remain in their original commits.
Keep existing claim and CI preimages that the preserved ancestry provides.

The Dart diagnostic claims `.2.17.1.1` and `.2.17.3` and the repeated Cargo
diagnostic claim in `SESSION-STARTUP-READING.80.1.1` require source versions
from the unpublished range. Verification of those lives with `.45.3.6.5`,
along with the artifact CI stage and the epoch and activation records.
The outgoing object classification and removal remain under `.45.3`.
Before pushing, check the candidate against the fresh remote, prove a clean
exact-HEAD canonical gate and verify the resulting remote ref. The director's
requested 500-commit normal cadence takes effect after publication.
