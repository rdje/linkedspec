---
id: perl-source-location-slice-compatibility
title: Perl bounds whole-number source slices and array counts
answers:
  - "why does Perl source_slice use substr outside typed source bounds"
  - "do typed Perl capture helper projections deep-copy collections"
  - "where is the complete startup SourceLocation reading recorded"
  - "how does Perl clip a whole numeric input_slice width or drop_front count"
  - "how does Perl clip a wide array slice start or take count"
  - "why does Perl input_slice read text from a wide out-of-range start"
date: 2026-12-24
status: .60.2.3 through .60.2.5 repair native whole-number bounds with focused verification
tags: [perl, source-location, compatibility, privacy, startup-reading]
evidence: "SESSION-STARTUP-READING.3.2.45 reads SourceLocation 1–700 at unchanged baseline baeb984e; canonical da8185b9 passes the three Perl typed-value/projection/recursive suites with 18 tests and typed neutral 14/0/231."
reverify: "bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/typed_source_location_values.t t/typed_source_location_perl_contract.t t/recursive_observation_perl_contract.t && bash tools/run_python_project_data.sh tools/check_typed_source_location_contract.py"
---

The source/value architecture remains in [[typed-source-location-runtime-rollout-plan]]. Its private
authority owns decoded text and conversion tables; opaque typed records retain source identity, offsets,
and provenance without source text or a live authority reference.

With ordinary scalar operands, `SourceLocation::Runtime::source_slice_text`
returns `undef` when a native nonnegative whole-number start exceeds the
input length. At a validated start it clips a finite nonnegative whole-number
width before forming a typed span. A nonnegative ASCII integer width that
fits can also use a typed span. The other existing forms still use host
`substr`. A missing start or width returns `undef`.

Capture list/map projections copy their outer array/hash only. Mark/cursor helpers keep their established
scalar registers, and validated positions/spans materialize the existing primitive results. This does not
promise deep-copy semantics or admit a new public typed-value API.

The complete 700-line / 21,209-byte SourceLocation owner was read and checked against its exact Git
baseline. Separate inside-out stores, monotonic authority ids, LF-based coordinates, strict UTF-8 byte
evidence, ordered copied provenance, and the four value-diagnostic classes were reconciled with the
existing canonical home. The preceding canonical three-suite proof passed 18 tests in 28 wall seconds;
typed neutral proof is 14 complete / 0 pending / 231 mutations. Source, all three test files, checker,
and contract remain byte-identical. Unchanged consumers were not rerun for this documentation checkpoint.

The existing Knowledge home was already 65,511 bytes. An attempted append reached 67,175 and correctly
failed its 65,536-byte gate. This focused card preserves the new detail; the original keeps a direct link
and replaces its long duplicated reverify recipe with the existing six-authority composition driver.
That 33-line driver was read completely; this checkpoint does not claim a newly executed combined run.
No limits, checker, runtime, public-book, or contract changed.

## 2026-12-24 — whole numeric widths and front-drop counts

The shared Perl numeric predicate distinguishes a native whole number from
text with a cached numeric representation. At `991c87713` the public Get probe
and CLI on `xabc` returned `["ab",[1,2]]` for the wide pair below. The repair
returns `["abc",[]]`. `drop_front` validates the explicit count once and
compares it with the array length before selecting elements. A quoted
`"1e+20"` still follows the prior compatibility handling.

```text
Top::
 -> Done {
    return([input_slice(1,100000000000000000000.0),
        drop_front([1,2],100000000000000000000.0)]);
 }
Done:
 /x/
```

Run `bash tools/project_data_run.sh prove -Iperl t/aggregate_numeric_receiver_contract.t t/input_slice_receiver.t t/typed_source_location_perl_contract.t`.
The aggregate test executes the Unicode slice and both front-drop forms in
Get and freshly loaded emitted code. It reads back the original array and
checks direct, quoted, fractional, negative and omitted counts. Canonical
verification remains with `SESSION-STARTUP-READING.60.3`.

## 2026-12-24 — wide array slice starts and neighboring counts

At `8273e6aca`, with `wide=100000000000000000000.0`, the Perl CLI returned
`[[],[],[],[1,2]]` from `take([1,2],wide)`, `slice([1,2],1,wide)`,
`take_last([1,2],wide)` and `drop_back([1,2],wide)`. Slicing with
`slice([1,2],wide)` returned `[1,2]`. The lowered code tested the decimal
spelling of each count and the slice start and reset the wide number to zero.

`SESSION-STARTUP-READING.60.2.4` applies the whole-number rule to each of
these array operands. The four count calls now return `[[1,2],[2],[1,2],[]]`
in the same order, and the large slice start returns `[]`. The slice limits
its width to the remaining elements before forming the last index. The
focused aggregate test checks helper and receiver forms with Perl Get and
emitted code, including quoted counts, omitted widths and once-only operand
evaluation. Earlier emitted front-drop handlers still use the same callable
entry point.

## 2026-12-24 — wide source start outside the input

Before .60.2.5, Perl Get on `xabc` returned `["",null,"c"]` for
`input_slice(4,1)`, `input_slice(5,1)` and
`input_slice(100000000000000000000.0,1)` in order. The ordinary
beyond-end call emitted the host `substr` warning.
The lowered call uses `SourceLocation::Runtime::source_slice_text`.
The native start displays as `1e+20`, misses the ASCII start check, and
the host fallback reproduces the unexpected `"c"`. The repair checks the
native start before host conversion. The CLI now returns `["",null,null]`
without a host warning. The Unicode aggregate test checks the same boundaries
through Get and emitted code, alongside a quoted in-range start and the prior
negative-offset behavior.

## 2026-09-11 — historical floating-count fallback boundary

Julia reading .1.18 compares input_slice(1,100000000000000000000.0) on xabc.
Perl Get returns ab; call_spec_handler_subst and captured generated source retain
SourceLocation::Runtime::source_slice_text. SourceLocation558-571 and a direct
host control confirm scientific string 1e+20 fails the typed ASCII-integer guard,
then host substr returns that same partial suffix. Generated drop_front instead
rejects scientific spelling and resets the count to zero. These results are
compatibility behavior, not a newly accepted count contract. Startup .60.2 now
explicitly owns count-kind/range reconciliation and repair or early rejection.
Exact paired diagnostics: [[julia-input-slice-arity-and-count-boundaries]].
