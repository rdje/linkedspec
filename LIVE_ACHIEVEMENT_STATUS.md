# LIVE ACHIEVEMENT STATUS

## Current Activity

Primary Perl compiler work moves to standalone explicit and bound `with` callbacks.

## Latest Completed Slice

SUPPORTING-SOURCE-READING.2.11 runs standalone contextual `with` blocks and discards their results.

## Next Action

Verify and lower explicit and bound callbacks in the standalone form under SUPPORTING-SOURCE-READING.2.13.

## Recent Completions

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
- PERL-TRACE-UNICODE-SINK.2 — Loads the warning-enabled compiler quietly and preserves emitted child calls.
- PERL-TRACE-UNICODE-SINK.1 — Encodes decoded trace text for raw sinks and preserves configured consoles.
- SESSION-STARTUP-READING.87.4 — Preserves grouped numeric values and corrects grouped-index diagnostics.
- SESSION-STARTUP-READING.96 — Skips generated storage and chooses deterministic legacy name matches.
- SESSION-STARTUP-READING.99 — Preserves the original JSON kinds through Perl array reductions.

## History

Exact prior chronology is immutable, repository-local, byte-reconstructable from clean Git source
`dc8dd8969205b19e6bae7ddaae2dacf19504b7e1`, and queryable without expanding this current view.

- Manifest: [`docs/history/live-achievement-status/manifest.jsonl`](docs/history/live-achievement-status/manifest.jsonl)
- Reconstruct all prior bytes: `perl tools/read_document_history.pl --surface live_status --all`
- Read one bounded segment: `perl tools/read_document_history.pl --surface live_status --segment 0001`
- Search prior chronology literally: `perl tools/read_document_history.pl --surface live_status --grep '<literal>'`
