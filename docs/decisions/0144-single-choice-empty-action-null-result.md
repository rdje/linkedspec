# ADR0144: Empty single-choice action dispatch returns null

- Date: 2026-12-10
- Status: accepted; Perl implementation in `.2.16.11.3.3`, Lua and shared verification pending.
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
return or `E` follows its normal lifecycle rules. An explicit
`return(call(Child))` can return the child's value. Unindexed and selected
empty edges use the same result rule.

## Consequences

The compiled emitter can use the existing entry-only action identity.
The Lua runtime must distinguish an empty action's completion from its
available child value. `.2.16.11.3.4` owns that repair, and
`SESSION-STARTUP-READING.27.3` owns carrier verification. Choice selection,
blind dispatch and repeated action collection keep their existing contracts.
