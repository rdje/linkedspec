# 0141 — Source-driven task indexes

- Date: 2026-11-19
- Status: accepted
- Owner: GENERATED-TASK-INDEX.1.1
- Tags: tasks, generated-artifacts, staged-inputs, continuity
- Routed surface: `task_evidence`
- Previous routed contract: `{"authority":"docs/decisions/0125-startup-task-partitions.md","control":"bounded_collection","lifecycle":"partitioned","member_limits":{"docs/tasks/FUTURE-PARITY-BACKLOG.00-08.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.09.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.10.0-6.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.10.7-10.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.11-13.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.14.6.5-8.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.14.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.15-24.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.history.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.index.jsonl":{"max_bytes":16384,"max_lines":10},"docs/tasks/FUTURE-PARITY-BACKLOG.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/SESSION-STARTUP-READING.01-03.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/SESSION-STARTUP-READING.04-49.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/SESSION-STARTUP-READING.50-99.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/SESSION-STARTUP-READING.history.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/SESSION-STARTUP-READING.index.jsonl":{"max_bytes":16384,"max_lines":5},"docs/tasks/SESSION-STARTUP-READING.md":{"max_bytes":32768,"max_lines":256},"docs/tasks/TYPE-REFERENCE-BOOK.helpers-01-39.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/TYPE-REFERENCE-BOOK.helpers-40-59.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/TYPE-REFERENCE-BOOK.helpers-60plus.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/TYPE-REFERENCE-BOOK.index.jsonl":{"max_bytes":16384,"max_lines":5},"docs/tasks/TYPE-REFERENCE-BOOK.md":{"max_bytes":65536,"max_lines":512},"docs/tasks/TYPE-REFERENCE-BOOK.overview.md":{"max_bytes":786432,"max_lines":5000}},"members":["docs/tasks/*.md","docs/tasks/FUTURE-PARITY-BACKLOG.index.jsonl","docs/tasks/SESSION-STARTUP-READING.index.jsonl"],"owner":"LIVE-DOCUMENT-PRESSURE-CONTAINMENT.16.2","route_targets":["docs/tasks/"],"state":"current","transition_owners":null,"verifier":"task_tree_metadata"}`
- New routed contract: `{"authority":"docs/decisions/0125-startup-task-partitions.md","control":"bounded_collection","lifecycle":"partitioned","member_limits":{"docs/tasks/FUTURE-PARITY-BACKLOG.00-08.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.09.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.10.0-6.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.10.7-10.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.11-13.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.14.6.5-8.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.14.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.15-24.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.history.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/FUTURE-PARITY-BACKLOG.index.jsonl":{"max_bytes":16384,"max_lines":10},"docs/tasks/FUTURE-PARITY-BACKLOG.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/SESSION-STARTUP-READING.01-03.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/SESSION-STARTUP-READING.04-49.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/SESSION-STARTUP-READING.50-99.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/SESSION-STARTUP-READING.history.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/SESSION-STARTUP-READING.index.jsonl":{"max_bytes":16384,"max_lines":5},"docs/tasks/SESSION-STARTUP-READING.md":{"max_bytes":32768,"max_lines":256},"docs/tasks/TYPE-REFERENCE-BOOK.helpers-01-39.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/TYPE-REFERENCE-BOOK.helpers-40-59.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/TYPE-REFERENCE-BOOK.helpers-60plus.md":{"max_bytes":786432,"max_lines":5000},"docs/tasks/TYPE-REFERENCE-BOOK.index.jsonl":{"max_bytes":16384,"max_lines":5},"docs/tasks/TYPE-REFERENCE-BOOK.md":{"max_bytes":65536,"max_lines":512},"docs/tasks/TYPE-REFERENCE-BOOK.overview.md":{"max_bytes":786432,"max_lines":5000}},"members":["docs/tasks/*.md"],"owner":"LIVE-DOCUMENT-PRESSURE-CONTAINMENT.16.2","route_targets":["docs/tasks/"],"state":"current","transition_owners":null,"verifier":"task_tree_metadata"}`

## Context

Director policy0140 excludes generated indexes from Git. TYPE's index is entirely
derived; FUTURE/SESSION also carried authored partition choices and expected
historical source constraints. Removing their tracking before preserving those
inputs and replacing output-dependent consumers would break fresh checkout.

The old partition gate also read working files: a healthy local body concealed
the indexed loss of FUTURE-PARITY-BACKLOG.0. The controlled old gate accepts0;
the source-snapshot gate rejects1 and restored indexed input passes0.

## Decision

Keep reviewed configuration under doctrine/task_partitions/: partition identity,
path, mutability, semantic ownership, authority/bounds, representative lookup IDs
and expected original Git source identity/ranges. These are required authored
inputs. Compute current counts/hashes and source-slice/root hashes; store no
copied index, proof report or source-body snapshot as new configuration.

tools/task_tree_index.py constructs the existing schema-v1 records directly from
those inputs. Lookup/gates do not read generated index files. With a staged
candidate, immutable staged blobs are authoritative; otherwise use a checked
working view. Native Perl consumers share the captured source view. Immutable
history exclusions come from authored declarations. Retain independent topology,
stable-ID/source-coverage, immutable-history and format-bound checks.

The explicit updater regenerates ignored local indexes atomically in their
existing repository-relative destinations. Refuse unsafe destination files and
parents; keep temporaries on the repository volume. Declare both outputs and
temporaries in ignore rules and the indexed artifact guard. Preserve local files
while removing only the three verified tracking entries. Pre-commit and CI reject
forced additions; canonical CI exercises actual private-index controls.

The routed task collection contains authored Markdown only. Existing collection
ceilings and all per-file/virtual-index format bounds remain unchanged. This
supersedes earlier requirements to track generated index snapshots in0084/0125/0139;
their historical topology, source constraints and bounds remain the basis of v1.

## Consequences

Fresh lookup needs no generated output. Full retained Git history supplies the
original source constraints; unavailable history is disclosed rather than replaced
with invented evidence. New source-backed CI admission preserves older source
stages and control populations without storing generated preimages or reports.
This index repair does not classify all remaining checkpoint candidates or rewrite
published history; parent TYPE45.3 owns remaining migration/publication repair.

## Links

- GENERATED_ARTIFACT_POLICY.md
- docs/tasks/GENERATED-TASK-INDEX.md
- docs/checkpoints/task-index-integration45-2026-11-19/PLAN.md
- docs/checkpoints/task-index-integration45-2026-11-19/REVIEW.md
