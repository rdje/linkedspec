# ADR0145: `cat` renders finite numbers in plain decimal

- Date: 2026-12-10
- Status: accepted. Perl, Dart, Julia, Lua 5.4 and LuaJIT pass focused rollout checks. Rust has existing comparison evidence. Shared verification remains pending.
- Owner: `SESSION-STARTUP-READING.55.2.2`.
- Tags: scalar, number, string, portability

## Context

[ADR0028](0028-portable-scalar-to-text-coercion.md) specifies shortest stable decimal text
for finite numeric fragments. The original fixture covered ordinary values
and signed zero. The [six-route comparison](../knowledge/scalar-to-text-coercion-cross-backend-gap.md)
showed that a large magnitude and a small fraction could produce different
strings. On December 10 the director chose plain decimal for every finite
number in `cat`.

## Decision

Write finite numeric fragments without an exponent. For a finite floating
value use the fewest significant digits that round-trip that numeric value,
then place the decimal point and any required zeros. Exact native integer
values keep all their digits. Both signs of numerical zero render as `0`.
Omit an unnecessary fractional zero suffix. For example, `100000000000000000000.0`
renders as `100000000000000000000`, and `0.0000001` renders as `0.0000001`.

String fragments retain their exact characters, including `"-0"` and `"1e+20"`.
ADR0028 continues to govern booleans and non-text fragments. The text rule
applies to free and receiver `cat` calls. Numeric arithmetic and JSON value
transport keep their own contracts.

## Consequences

Perl uses one conversion in generated actions and deferred call evaluation.
At binary64 values such as `2^-24`, the nearest decimal at a given precision
can miss the rounding interval even when its adjacent decimal succeeds.
The Perl implementation checks both candidates and the regression expects
`0.00000005960464477539063` for `num_div(1, 16777216)`.

Lua uses the same precision search in `cat` on both ABIs. The interpreter
preserves its other string and numeric conversions. Dart expands its native
shortest double spelling and keeps exact integer fragments in decimal.
Julia expands its native shortest floating spelling and delegates exact
integers and other fragments to the existing scalar conversion.
Startup `.55.3` owns the shared executable fixture and carrier verification.
