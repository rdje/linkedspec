---
id: perl-nonadjacent-literal-source-boundary
title: Nonadjacent Perl literal source pass preserves a negative bounded result
answers:
  - "where are nonadjacent Perl literal declarations qualified"
  - "does a quoted INC key establish a fixed file path"
  - "does variable symbol cooccurrence prove a binding across scopes"
  - "did the nonadjacent pass resolve the122 file operands"
date: 2026-11-17
status: focused bounded source qualification; broader semantics and native admission open
tags: [perl, ppi, io, literals, scope, provenance]
evidence: "TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.1; docs/checkpoints/perl-nonadjacent-literals-2026-11-17/REVIEW.md. Sources159/sites322/open192/quoted3218/bounded188/new0/adjacent1/unresolved122; eight specimens/write RED/eight controls/current160."
reverify:
  - "bash tools/run_python_project_data.sh docs/checkpoints/perl-nonadjacent-literals-2026-11-17/review.py"
  - "bash tools/run_python_project_data.sh docs/checkpoints/perl-nonadjacent-literals-2026-11-17/review.py --current"
---

The complete retained source population from [[perl-other-io-source-forms]]
has no additional match under the restricted single-my/simple quoted ASCII
initializer/same-PPI-parent guarded-open grammar. All188 such declarations are
retained among3218 quoted variable statements. The one adjacent baseline from
[[perl-adjacent-literal-variable-bindings]] and all122 unresolved file operands
remain exact. This negative source result is not complete Perl binding analysis.

A quoted key inside `$INC{...}` does not make the enclosing initializer literal.
The diagnostic retains841 raw symbol cooccurrences across quoted statements and
scopes; these are candidate context, never resolved bindings. Every original
source/site survives, including unresolved constructed, helper and library forms.

Eight independent source specimens distinguish nonadjacent unrelated declarations,
intervening writes, opaque calls, outer scope, quoted-only source, INC expressions,
inert BEGIN and shadowing. An actual changed-source path write produces RED at
both native parser exits0. Eight altered-evidence controls reject. No inspected
program, test or helper executes. PPI1.270 is a source instrument, not an evaluator.

Default recovery reads the retained epoch; optional --current tests160 current
source/target identities. Original verbose reader/result and its exact bounded
presentation delta stay retained with identical results. Broader independent
scope/callee/alias/phase proof remains3.2; native/external/outer-first-use/per-read/
source-origin/physical closure remains4.2/SESSION5. Helper/caller2 follows.
