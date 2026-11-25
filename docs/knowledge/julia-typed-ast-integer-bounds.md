---
id: julia-typed-ast-integer-bounds
title: Julia typed AST decoding bounds integers before conversion
answers:
  - why can Julia typed AST reconstruction throw InexactError for UInt64
  - what does from_json require for Julia AST integer fields
  - how does Julia AST decoding handle numeric authored edge selectors
  - why is the Julia typed AST integer repair waiting to land
date: 2026-11-25
status: focused product proof passes; broader admission remains pending
tags: [julia, typed-ast, decoding, validation]
reverify:
  - "JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh --project=julia julia/test/spec_ast_integer_bounds_test.jl"
---

`JULIA-STARTUP-READING.2.28` handles required and optional typed AST integers
and numeric authored edge selectors in `julia/src/spec/Ast.jl`. Values outside
the signed host `Int` range raise `SpecAstException` with the field name before
conversion. Booleans and floats retain their existing type diagnostics.
Representable integers, null optional fields and string selectors keep their
existing behavior. The check applies to decoded Julia values. JSON3 decodes the
oversized token used by the test as a float, so it reaches the type diagnostic.

The authored test mutates required line and edge-index fields, an optional
staged-job version and a numeric authored selector in a real staged `SpecFile`
document. It exercises native `UInt64`, `Int128` and `BigInt`, both `Int`
endpoints, preservation of caller inputs and compile/execute after a normal JSON
round trip. The unchanged test reports 16 host conversion errors against the
expected typed diagnostic and passes 59 controls on `cee27d9f7`. All 75 pass
with the range check. Selected named-selector, function numeric-metadata and
function source-coordinate tests pass another 3253 assertions. Broader backend
admission remains pending.

Replay the product and dependent checks together:

```bash
JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 \
  bash tools/run_julia_project_data.sh --project=julia -e '
    include("julia/test/spec_ast_integer_bounds_test.jl")
    include("julia/test/named_selector_identity_validation_test.jl")
    include("julia/test/function_projection_numeric_metadata_test.jl")
    include("julia/test/function_projection_source_coordinates_test.jl")
  '
```

The maintained-reference scope migration `JULIA-STARTUP-READING.2.29` unblocked this slice. It preserved admitted owners and fingerprints, retired the generated ledger and verified the staged candidate through canonical CI.
