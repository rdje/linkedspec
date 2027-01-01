---
id: perl-lispish-strict-stream
title: Strict Perl Lispish document and stream entry
answers:
  - "how can Perl Lispish preserve historical ASTs and reject malformed input"
  - "how does OneForm reuse typed source positions between calls"
  - "why did repeated Perl Lispish handler calls re-index the input"
  - "how can FSMGEN pin the strict Lispish grammar and interpret typed offsets"
date: 2027-01-01
status: current
tags: [perl, lispish, diagnostics, source-location, integration]
evidence: "SEXPR-DOCUMENT-INTEGRATION.4 exercises Document and OneForm via the native loader and descriptor in t/lispish_strict_perl.t. The FSMGEN comparison uses its checked-in 67911ef1b10f42f73916d34d39b7694c01319a22 wrapper on raw ISF and PPIF and SourceFrontend-prepared FSM text."
reverify: "bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/lispish_strict_perl.t"
---

`specs/LispishStrict.spec` keeps Lispish head/tail forms and checks the complete
input through `Document`. The grammar anchors each choice at the current
position. Flat bracket and brace alternatives preserve exact fragments, and
recursive alternatives handle nested ones. The verifier compares the exact
AST and final input position across both entries.

The Perl handler preamble calls
`LinkedSpec::SourceLocation::Runtime::ensure_authority`. A generated handler
with no match-info hash constructs a new line, column and UTF-8 byte position
index for the full input. Successive two-argument calls therefore repeat the
indexing. Pass one fresh match-info hash per unchanged input scalar to the
`OneForm` handler and reuse it while stepping that stream. Its first call
creates the index and subsequent calls use the same authority and absolute
cursor. Use a new hash when the source scalar or text changes.

`Document` constructs one authority for the full call and passes it through
its children. For FSMGEN, use it for whole-file `multi` and use the stream
descriptor for `single`. Run the latter with the same full scalar reference
throughout. The test verifies a single authority construction, the exact
offset after earlier forms, clean EOF, typed exits, and quiet output and log
behavior. The mdBook's Perl integration guide owns the status table.

The historical objective verifier also owns exact successor checks for the
generated-source regression fixture, the live CI runner, and the Perl
temporary-owner inventory. The standalone verifier uses an isolated working
directory to check that quiet parsing creates no files. The live storage
census requires its inventory entry. Preserve reviewed source preimages and run
`bash tools/run_python_project_data.sh tools/test_reference_scope.py` before
the canonical gate. The source stages retain hashes and Git identities.
