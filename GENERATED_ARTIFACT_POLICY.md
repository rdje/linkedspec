# Generated artifacts policy

Director rule,2026-11-18: **Generated artifacts must not be stored in Git,
version controlled or Git tracked. Regenerate them from their sources.**

This policy supersedes older instructions to commit generated proof payloads,
snapshots, caches or derived outputs. Splitting an output into small files does
not make it suitable for version control. A successful check does not authorize
committing its generated output.

## What belongs in Git

- Authored source, generator/build/test recipes and dependency declarations.
- Hand-authored inputs and source data required to regenerate outputs.
- Canonical documentation, decisions and concise records of observed outcomes.

A file is not source merely because it is stored below docs, tests or checkpoints.
Do not rename, encode, compress, chunk or embed a generated output to evade this rule.

## What stays out of Git

- Build products, executables, compiler caches and generated code outputs.
- Test/benchmark output, logs, traces, reports and diagnostic captures.
- Generated source/input snapshots, proof archives and recovery payloads.
- Git packs, indexes, serialized copies of Git objects and derived documentation indexes.

Store needed local output in ignored repository-derived storage on the repository
volume. Persist repository-relative paths. Keep regeneration commands with the
source; regenerate missing output rather than committing it. Do not copy data
into another repository or a global cache to hide its ownership.

Historical observation records and authoritative source metadata are distinct
from bulk output: retain concise facts and their recipes, disclose unavailable
historical replay, and never claim local ignored output is durable Git input.

## Enforcement and adoption

Every adopting project must add ignore rules for its generated destinations and
run a tracked-file/staged-file artifact check in pre-commit and CI. Check the Git
index, so forced additions are also rejected. A size limit alone is insufficient.
Keep the detector and its generation declarations in source control; do not grant
an exception merely because an artifact is small or was committed previously.

Agents must inspect staged changes before every commit. If a tracked output is
found, stop additional artifact commits, remove tracking, repair the generating
workflow and verify regeneration. Ordinary deletion commits do not remove old
blobs from history; inspect the unpublished object range before publishing.
Coordinate any already-published history rewrite explicitly.

For LinkedSpec, preserve existing Git history. When retiring a tracked output,
copy it to `.linkedspec-data/historical-artifacts/` with its repository-relative
path, verify its bytes and mode, and remove its tracked copy in a new commit.
Keep unique authored source outside the generated archive. A later fast-forward
push of the cleanup also publishes the older commits in the outgoing range.

Global agent instructions should contain the rule itself. Projects adopt this
policy and its check into their own repository; another project's agent remains
responsible for its own files and Git history. Adoption does not authorize an
agent to modify other repositories.

## Portable adoption checklist

1. Copy this policy, `tools/check_generated_artifacts.py`, and the source declarations
   in `doctrine/generated_artifacts.json` plus reviewed `doctrine/generated_artifacts/*.json`
   shards into the project you own. Adapt declarations
   to its actual generators; verify that apparent output is not authored source data.
2. Add its generated destinations to `.gitignore`. Wire the checker into the project's
   existing pre-commit hook and CI using `python3 tools/check_generated_artifacts.py`.
3. Add an instruction to every harness entrypoint: “Follow GENERATED_ARTIFACT_POLICY.md.
   Generated artifacts must never be tracked or committed. Keep sources and recipes;
   regenerate outputs in ignored project-local storage. Run the index guard before
   committing.” Global instructions carry the same rule for projects not yet adopted.
4. Test an actual `git add --force` of an ignored output in an isolated index: the guard
   must reject it. An authored source addition must still pass. Preserve the real index.

The LinkedSpec hook and canonical CI run the registered guard. The source declarations
currently cover verified monitor payloads, the derived Knowledge Map, and compiler/tool
cache destinations. They are not a complete classifier of all historical checkpoints.
The unchanged base can be extended with direct JSON source members under
`doctrine/generated_artifacts/`. Each shard declares integer version1, a nonempty
owner and the `paths`, `globs` and `snapshot_globs` lists. These are reviewed policy
inputs, not generated manifests. The detector reads bounded regular blobs from one
Git index snapshot, rejects malformed/duplicate/unsafe declarations, and ignores
weaker working-tree metadata. Add the corresponding ignore rule and test an actual
forced addition in a private index. Test objects/worktree fixtures stay in ignored
managed storage on the repository volume.

Remaining candidates are owned by task `TYPE-REFERENCE-BOOK.1.2.23.4.45.3`; do not remove
an unclassified input merely because its extension resembles output. New generators
must extend the declarations. Manual review remains necessary for undeclared outputs.

Host-level copies are installed in the documented user instruction directories
for Codex, Claude Code and Gemini CLI. New sessions load their global rule; other
harnesses need their own global instruction or the project entrypoint. Already-running agents are not retroactively changed. Project
instruction precedence and bypassable local hooks limit enforcement: policy adoption
is not a claim that every agent or every repository has already been audited.
