# ADR0144: Empty single-choice action dispatch returns null

- Date: 2026-12-10
- Status: accepted; primary CLI fixtures pass on all six variants; carrier verification pending.
- Owner: `JULIA-STARTUP-READING.2.16.11.3.3`.
- Tags: action-edge, single-choice, lifecycle, result-shape, portability

## Context

An empty action edge in a `Parent::|` rule still dispatches the selected
child. On the indexed comparison in the [runtime observation card](../knowledge/rust-semantic-runtime-observation.md),
Perl and both Lua ABIs returned the child's `"exit"` value. Rust, Dart and
Julia after the selector repair returned null. Each route consumed both
matches on `bb`. Adding `return(call(Child))` made the parent return `"exit"`
on every route.

[ADR0044](0044-rule-local-cursor-and-mode-sensitive-bare-edges.md) establishes
dispatch ownership and [ADR0048](0048-explicit-repetition-action-result-collection.md)
defines explicit iteration values. Neither sets the implicit scalar result
of a successful, empty, single-choice action edge. The director selected
null on 2026-12-10.

## Decision

After a successful empty action edge in single choice, preserve the selected
child dispatch, match evidence and cursor. The parent returns null when no
parent return executes and it has no `E` block. An existing explicit parent
return or `E` follows its normal lifecycle rules. After the empty action,
`E` can read the child's return through `retv`. An explicit
`return(call(Child))` can return the child's value. Unindexed and selected
empty edges use the same result rule.

## Consequences

The Perl emitter uses the existing entry-only action identity and keeps the
dispatched child's result in the parent invocation when it has an `E`. Lua carries
the selected empty action through nonrepeating completion and preserves the
child value for lifecycle reads. `tests/lifecycle/empty-single-choice.json`
checks exact results across the primary commands.
`SESSION-STARTUP-READING.27.3` owns shared carrier verification. Choice
selection, blind dispatch and repeated action collection keep their existing
contracts.
