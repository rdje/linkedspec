# LIVE ACHIEVEMENT STATUS

## Current Activity

Perl action parsing work moves to grouped regex operands containing commas.

## Latest Completed Slice

SUPPORTING-SOURCE-READING.2.14 preserves a division call before a regex in Perl function bodies.

## Next Action

Trace grouped regex selection through Perl validation and function lowering under SUPPORTING-SOURCE-READING.2.15.

## Recent Completions

- SUPPORTING-SOURCE-READING.2.14 — Preserves complete function bodies with division before a regex.
- SUPPORTING-SOURCE-READING.2.7 — Preserves regex tokens and the later rule after an unclosed declaration.
- SUPPORTING-SOURCE-READING.2.5 — Keeps lifecycle source and marker ownership at indented member starts.
- SUPPORTING-SOURCE-READING.2.13 — Preserves callback effects and restoration through statement discard.
- SUPPORTING-SOURCE-READING.2.11 — Preserves scoped effects in standalone contextual `with` calls.
- SUPPORTING-SOURCE-READING.2.12.3 — Diagnoses detached Rust continuation blocks at the method line.
- SUPPORTING-SOURCE-READING.2.12.2 — Diagnoses Dart detached blocks on explicit edges and dotted continuations.
- SUPPORTING-SOURCE-READING.2.12.1 — Reports an explicit fluent edge's unowned block at the Rust source line.
- SUPPORTING-SOURCE-READING.2.8 — Diagnoses unsupported contextual edge blocks with source location.
- SUPPORTING-SOURCE-READING.2.3.3 — Preserves rest-only and fixed-prefix signatures with their bodies.
- SUPPORTING-SOURCE-READING.2.10 — Preserves Perl caller continuation and local value-block returns.
- SUPPORTING-SOURCE-READING.2.3.2 — Preserves fixed empty parameters and complete bodies.
- SUPPORTING-SOURCE-READING.2.3.1 — Verifies target, selector and chain across three selector forms.
- SUPPORTING-SOURCE-READING.2.2 — Retains attached bare fluent blocks and owns separate compiler and recognition gaps.
- SUPPORTING-SOURCE-READING.2.1 — Retains typed declaration bodies and staged provenance in the self-hosted tree.
- SESSION-STARTUP-READING.87.4 — Preserves grouped numeric values and corrects grouped-index diagnostics.

## History

Exact prior chronology is immutable, repository-local, byte-reconstructable from clean Git source
`dc8dd8969205b19e6bae7ddaae2dacf19504b7e1`, and queryable without expanding this current view.

- Manifest: [`docs/history/live-achievement-status/manifest.jsonl`](docs/history/live-achievement-status/manifest.jsonl)
- Reconstruct all prior bytes: `perl tools/read_document_history.pl --surface live_status --all`
- Read one bounded segment: `perl tools/read_document_history.pl --surface live_status --segment 0001`
- Search prior chronology literally: `perl tools/read_document_history.pl --surface live_status --grep '<literal>'`
