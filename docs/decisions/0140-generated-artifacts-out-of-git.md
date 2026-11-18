# 0140 — Generated artifacts stay out of Git

- Date: 2026-11-18
- Status: accepted
- Owner: TYPE-REFERENCE-BOOK.1.2.23.4.45.1.1.1.0
- Tags: git, artifacts, portability, agent-policy
- Routed surface: `knowledge_map`
- Previous routed contract: `{"authority":"docs/decisions/0063-bounded-readme-landing-page.md","control":"generated_projection","lifecycle":"generated","member_limits":{},"members":["KNOWLEDGE_MAP.md"],"owner":"KNOWLEDGE_MAP.md","route_targets":["KNOWLEDGE_MAP.md"],"state":"current","transition_owners":null,"verifier":"knowledge_map"}`
- New routed contract: `{"authority":"docs/decisions/0063-bounded-readme-landing-page.md","control":"generated_projection","lifecycle":"generated","member_limits":{},"members":["KNOWLEDGE_MAP.md"],"owner":"KNOWLEDGE_MAP.md","route_targets":["KNOWLEDGE_MAP.md","knowledge-map/KNOWLEDGE_MAP_ARCHITECTURE.md"],"state":"current","transition_owners":null,"verifier":"knowledge_map"}`

## Context

The director requires generated artifacts to stay out of version control across
projects. LinkedSpec's earlier proof-retention workflow committed generated
payloads and automatically staged the Knowledge Map. The director selected
verified-only removal after automatic review rejected coarse file classification.

## Decision

Adopt `GENERATED_ARTIFACT_POLICY.md`. Keep authored sources, generators, recipes,
inputs and concise canonical records in Git. Regenerate outputs in ignored
same-volume storage. An index guard runs in pre-commit and CI; actual forced-add
rejection is tested. Global Codex, Claude Code and Gemini CLI user instructions carry the rule into
new sessions. Other projects/harnesses adopt it through their authorized owners.

The map is an ignored local projection of tracked fact cards. Retain its existing
freshness and size controls; its pressure reader measures the locally generated
map and its fixed freshness verifier. The README links to tracked generation
instructions rather than an absent generated Git file. This adds that instruction
path as a route target; all limits and the generated lifecycle remain unchanged.

## Consequences

This supersedes earlier requirements to track generated proof payloads, snapshots
or indexes. Concise source metadata and outcome records remain distinct from bulk
output. Missing historical replay is disclosed, not repaired by committing more
archives. Unpublished verified-output removal preserves authored source bytes and
rebinds task-history pointers; already-published history is unchanged. Remaining
candidate classification and proof-consumer repair are owned by task45.3.

## Links

- `GENERATED_ARTIFACT_POLICY.md`
- `AGENTS.md`
- `DOCTRINE_ENFORCEMENT.md`
- `docs/tasks/TYPE-REFERENCE-BOOK.overview.md`
