---
id: terse-user-function-extension-deferrals
title: SPEC-FORMAT-TERSE.4.4 user-function extension deferral ledger
answers:
  - "what user function syntax is accepted after SPEC-FORMAT-TERSE.4.4"
  - "are function endfunction definitions supported"
  - "is fn endfn supported"
  - "can zero arg user functions omit parentheses"
  - "are brace-less user function bodies supported"
  - "are recursive user functions supported"
  - "are user functions allowed to mutate caller state"
  - "are closures lambdas currying supported in user functions"
  - "are user function namespaces supported"
  - "what did SPEC-FORMAT-TERSE.4.4 finalize"
  - "who owns future closure design for codeblock types"
  - "what closure capture decisions remain open"
  - "did the closure discussion approve implementation"
date: 2026-11-21
status: current deferral ledger; closure design PARSER-AUTHORING-APIS.6 deferred
tags: [spec-format-terse, user-functions, deferrals, mdbook, task-tree]
evidence: "SPEC-FORMAT-TERSE.4.4 closed the user-function docs/retrieval surface after Perl/Rust MVP parity. The formal grammar, backend handoff, pipeline overview, descriptor/state model docs, task tree, and live docs now state that the accepted MVP is top-level fn name(args) { ... } with explicit parentheses for every arity, braced value-oriented bodies, exact arity, fresh function-local stores, final-expression or return(expr) results, value-call composition, receiver-chain continuation, and standalone result discard. The same sources explicitly defer alternate spellings, optional zero-arg parentheses, brace-less bodies, caller-state/parser-state/persistent side-effect functions, recursive user functions, closures, lambdas, currying/partial application, and namespace/module features."
reverify: "rg -n 'function MVP|function surface|explicit-paren|zero-arg|function \\.\\.\\. endfunction|fn \\.\\.\\. endfn|brace-less|caller-state|recursive user functions|closures/lambdas/currying|namespaces' docs/tasks/SPEC-FORMAT-TERSE.md docs/linkedspec-book/src docs/knowledge/terse-user-function-extension-deferrals.md"
---

The historical July 2 `SPEC-FORMAT-TERSE.4.4` finalizes the user-function MVP surface after the Perl and Rust
implementations reached parity.

Accepted MVP:

- top-level `fn name(args) { ... }`
- explicit parentheses for every arity, including `fn name() { ... }`
- braced, value-oriented function bodies
- exact arity
- eager caller-context argument evaluation
- fresh function-local scalar/array/hash stores
- final-expression or `return(expr)` results
- calls usable as ordinary values, compatible receiver-chain receivers, and standalone
  discarded statements

Deferred until a future owning task-tree leaf and contract:

- `function name(args) ... endfunction`
- `fn name(args) ... endfn`
- omitted zero-argument parentheses such as `fn ready { ... }`
- brace-less or single-expression body forms
- functions whose observable purpose is caller-state, parser-state, or persistent side
  effects rather than returned values
- direct or mutual recursive user functions
- closures, lambdas, currying, or partial application
- namespace/module features for functions

## Closure design agenda — November 21 director discussion

Intake owner: `PARSER-AUTHORING-APIS.5`; future review owner:
`PARSER-AUTHORING-APIS.6` in `docs/tasks/PARSER-AUTHORING-APIS.md`.
The director requests eventual discussion of every point below, decisions wherever
the evidence permits, and task-tree ownership for agreed follow-up. The commitment
is to resolve the design. Closure implementation, syntax and capture semantics
have not been adopted. The review remains deferred under director rule24; current
product repairs continue. Mere proximity to codeblock work does not activate it.

Current callable codeblocks use dynamic caller bindings and retain no captured
lexical environment; see [[callable-codeblock-literal-contract]] and
[[perl-callable-codeblock-dynamic-invocation]]. A type/signature foundation can
support future closure values, but does not itself supply capture semantics.
Callback factories, parameterized transforms and reusable parsing behavior are
the motivating use cases. This is an engineering assessment, not new capability
or a runtime measurement.

Settled scope constraints: preserve existing callable behavior, define a portable
language contract, record decisions and their examples, and own any agreed
implementation before changing code. Recommended direction, still to discuss:
make lexical capture explicit and govern access to live parser state separately.
No copy/reference, mutable-capture or parser-capability choice is settled here.

| Discussion | Decisions and distinguishing examples required |
| --- | --- |
| Capture model | Values versus shared bindings; explicit capture versus free-variable discovery; creation-time versus invocation-time lookup. Change a surrounding variable after constructing a callback and specify which value it sees. |
| Mutation and aliasing | Immutable captures, writable cells, shallow/deep aggregate copies, identity and sharing between closures. Compare two callbacks sharing a counter with two independent factory instances. |
| Lifetime | Escaping the creating rule/function, nested closures, retention/cycles, copying and failure cleanup. Invoke a factory result after its creator has returned. |
| Cursor and transaction state | Whether any parser context may be retained, through which explicit capability and lifetime checks; effects after rollback, terminal actions or parser reuse. Contrast captured ordinary data with an escaped live transaction token. |
| Invocation and effects | Signature/rest arguments, once-only argument evaluation, shadowing, local returns, reentrancy/recursion and errors. Relate actual invoked-body effects to recognition admission; inert construction is a separate event. |
| Portable carriers | Direct execution, stored/reconstructed values, staged parsers, generated runtimes and fresh emitted modules; environment identity, mutable sharing, versioning and nonserializable state. Define rejection instead of silently losing captures. |
| Five runtimes and cost | Perl/Rust/Dart/Julia/Lua, including supported Lua engines; equivalent results, diagnostics, cleanup and resource bounds. Reuse one closure and reload a generated module to distinguish state lifetimes. |

The future review records each point as resolved, rejected or still open with a
reason and an owner. Use worked accepted/rejected examples before choosing syntax.
Resolve engineering choices autonomously within agreed constraints; bring genuine
product tradeoffs to the director. Keep a dated decision log rather than silently
turning recommendations into requirements. Once a coherent contract is agreed,
split its neutral contract, backend/compiler/runtime, carrier, documentation and
verification work into bounded leaves. Public/format admission requires its
designated canonical proof. No closure implementation leaf is activated by this
intake, and broad language expansion is outside the commitment.
