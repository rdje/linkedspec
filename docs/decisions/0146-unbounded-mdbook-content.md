# 0146 — Remove size limits on the mdBook

- Date: 2026-12-22
- Status: accepted
- Owner: `LIVE-DOCUMENT-PRESSURE-CONTAINMENT.17`

The director requires the mdBook to have no size limit. Its chapters can grow
without a project ceiling on lines or bytes. The admission ledger can add pages
as the book gains chapters. Each ledger page records paths, owners and content
fingerprints under its existing per-page format.

Route the local CI chapter through the public reference. Give the five standalone
user and backend guides individual entries for their existing limits. The
`TOOLBOX.md` diagnostics route keeps its existing limits. The book stays in the
maintained reference scope, with the same stable paths and admission history.

## Resulting-tree contracts

### diagnostics

- Routed surface: `diagnostics`
- Previous routed contract: `{"authority":"docs/decisions/0063-bounded-readme-landing-page.md","control":"bounded_collection","lifecycle":"bounded_reference","member_limits":{},"members":["TOOLBOX.md","docs/linkedspec-book/src/development/local-ci-and-regression.md"],"owner":"TOOLBOX.md","route_targets":["TOOLBOX.md","docs/linkedspec-book/src/development/local-ci-and-regression.md"],"state":"current","transition_owners":null,"verifier":"internal:measure"}`
- New routed contract: `{"authority":"docs/decisions/0146-unbounded-mdbook-content.md","control":"bounded_collection","lifecycle":"bounded_reference","member_limits":{},"members":["TOOLBOX.md"],"owner":"TOOLBOX.md","route_targets":["TOOLBOX.md"],"state":"current","transition_owners":null,"verifier":"internal:measure"}`
- Previous routed limits: `{"max_bytes_per_file":196608,"max_files":2,"max_lines_per_file":2048,"max_total_bytes":393216,"max_total_lines":4096}`
- New routed limits: `{"max_bytes_per_file":196608,"max_files":2,"max_lines_per_file":2048,"max_total_bytes":393216,"max_total_lines":4096}`

### public_reference

- Routed surface: `public_reference`
- Previous routed contract: `{"authority":"docs/decisions/0139-approved-archive-reference-contracts.md","control":"scoped_reference","lifecycle":"maintained_reference","member_limits":{},"members":["USER_GUIDE.md","dart/README.md","docs/linkedspec-book/src/**/*.md","docs/linkedspec-book/src/*.md","julia/README.md","lua/README.md","rust/README.md"],"owner":"docs/linkedspec-book/src/SUMMARY.md","route_targets":["USER_GUIDE.md","dart/README.md","docs/linkedspec-book/","docs/linkedspec-book/src/**/*.md","docs/linkedspec-book/src/*.md","julia/README.md","lua/README.md","rust/README.md"],"state":"current","transition_owners":null,"verifier":"maintained_scope"}`
- New routed contract: `{"authority":"docs/decisions/0146-unbounded-mdbook-content.md","control":"scoped_reference","lifecycle":"maintained_reference","member_limits":{"USER_GUIDE.md":{"max_bytes":524288,"max_lines":5000},"dart/README.md":{"max_bytes":524288,"max_lines":5000},"julia/README.md":{"max_bytes":524288,"max_lines":5000},"lua/README.md":{"max_bytes":524288,"max_lines":5000},"rust/README.md":{"max_bytes":524288,"max_lines":5000}},"members":["USER_GUIDE.md","dart/README.md","docs/linkedspec-book/src/**/*.md","docs/linkedspec-book/src/*.md","julia/README.md","lua/README.md","rust/README.md"],"owner":"docs/linkedspec-book/src/SUMMARY.md","route_targets":["USER_GUIDE.md","dart/README.md","docs/linkedspec-book/","docs/linkedspec-book/src/**/*.md","docs/linkedspec-book/src/*.md","julia/README.md","lua/README.md","rust/README.md"],"state":"current","transition_owners":null,"verifier":"maintained_scope"}`
- Previous routed limits: `{"max_bytes_per_file":524288,"max_lines_per_file":5000}`
- New routed limits: `{}`
