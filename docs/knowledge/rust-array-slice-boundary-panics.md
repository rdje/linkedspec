---
id: rust-array-slice-boundary-panics
title: "Rust array slice bounds both start and count by available elements"
answers:
  - "does Rust slice return an empty array for an out of range start"
  - "why does slice panic at engine.rs 9776"
  - "can a large array slice count overflow in Rust"
  - "which task owns Rust array slice bounds repair"
  - "how does PUC Lua clip large array slice widths and front-drop counts"
date: 2026-12-15
status: .60.2.1 verifies Rust, .60.2.2 repairs Lua and .60.2.3 through .60.2.5 repair Perl whole numeric bounds. Canonical closure remains with .60.3.
tags: [rust, array, slice, bounds, panic, runtime, parity]
evidence: "SESSION-STARTUP-READING.3.3.21 at 19e943a4b7cbe68a5f538ff3f0ef17c54fc549f3 reads engine.rs 9279-10777, reproduces four small range panics and one Rust-only addition-overflow panic, and compares six bounded cases with Perl Get. Lowered/generated Perl text shows the existing bounds guards. Independent assertions check exact values, exit 101 and panic locations."
reverify:
  - "bash tools/ram_guard.sh -- bash tools/run_cargo_local.sh test -j1 --locked --offline --manifest-path rust/Cargo.toml -p linkedspec-runtime --test integration_test array_slice_bounds_preserve_the_input -- --exact"
  - "bash tools/ram_guard.sh -- bash tools/run_cargo_local.sh test -j1 --locked --offline --manifest-path rust/Cargo.toml -p linkedspec-runtime --test source_emitter array_slice_bounds_survive_rust_carriers -- --exact --test-threads=1"
  - "bash tools/run_lua_project_data.sh puc lua/test/aggregate_numeric_receivers_test.lua"
  - "bash tools/run_lua_project_data.sh luajit lua/test/aggregate_numeric_receivers_test.lua"
---

# Rust bounds repair

The primary CLI at `e7b309071` still reproduced the panics below at
`engine.rs` lines 12573–12574. The repair consumes the already captured
array with `skip(start).take(count)`. No end index is computed. Omission
uses the source length directly. The same calls now return the existing
ordinary results and `[]` for every original panic case. A separate
`slice([1,2,3],1,18446744073709551616)` returns `[2,3]`, ruling out
a fallback that discards a nonempty tail.

Use the scaffold below or the array example in
`docs/linkedspec-book/src/dsl/value-container-flow-helper-reference.md`
with the current Rust CLI. The integration test checks the helper and
receiver against the same source array and reads it back unchanged.
Existing Rust numeric conversion clips negatives to zero and truncates
positive fractions. Shared count policy stays under FUTURE-PARITY-BACKLOG.5.
The book and the Rust carrier regression share `examples/array-slice-bounds.spec`.
The exact result covers omitted, zero and excessive counts, exact and beyond-end
starts, and empty input arrays. The same fixture checks the four neighboring
array edge helpers at the large count. Rust bounds the subtraction in `take_last`
and `drop_back` by the array length, and `take` and `drop_front` use iterators.
The fixture reads back the original array after computing the separate results.
Canonical closure remains with .60.3.

# Lua array bounds repair

`SESSION-STARTUP-READING.60.2.2` ran the shared example with counts of four and
the signed 64-bit maximum. The bounded controls passed. On PUC Lua 5.4.8 the
maximum exposed two additions in `evaluate_array_helper` that ran before the
bounds checks. The nonzero-start slice returned an empty array in place of its
available suffix. The front-drop calculation failed to advance within the
array's index range.

The slice caps its width to the remaining elements before forming the end
index. The front-drop branch caps the count before converting it to a one-based
index. The exact Lua regression covers helper and receiver forms, empty arrays,
zero counts, beyond-end starts and retention of the original array. It passes
in native, generated-plan and freshly loaded emitted code on PUC Lua and
LuaJIT. The shared integer controls return equal arrays in all six CLI routes.
For Perl whole-number bounds in source and array helpers, see [[perl-source-location-slice-compatibility]].

# September reproduction and cause

The public catalog `slice(arr, start, n?)` promises an empty array when start
exceeds length. Each case uses input `xhello` and this exact scaffold:

```text
Top::
 I { return(EXPR) }
 /x/ -> Done
Done:
 /[a-z]+/
```

| Name | EXPR | Rust primary | Perl Get |
| --- | --- | --- | --- |
| slice_valid | `slice(["a", "b"], 1, 1)` | `["b"]` | `["b"]` |
| slice_at_end | `slice(["a"], 1, 1)` | `[]` | `[]` |
| slice_beyond | `slice(["a"], 2, 1)` | range panic | `[]` |
| slice_empty_beyond | `slice([], 1, 0)` | range panic | `[]` |
| slice_receiver_beyond | `["a"].slice(2, 1)` | range panic | `[]` |
| slice_omitted_beyond | `slice(["a"], 2)` | range panic | `[]` |
| slice_count_overflow | `slice(["a"], 1, 18446744073709551616)` | addition overflow | not executed |

Successful Rust controls exit 0 with empty stderr. All five failures exit 101
with empty stdout. Four name `engine.rs:9776:49` and `range start index 2 out of
range for slice of length 1` (the empty-array control instead reports index 1,
length 0). The large-count control names `engine.rs:9775:31` and
`attempt to add with overflow`. These are host panics, not structured DSL errors.

The September helper cast start/count to usize, computed
`let end = (start + n).min(items.len())`, then indexed `items[start..end]`.
Clipping end does not constrain start, and addition occurs before clipping.
The exactly representable 2^64 count saturates the usize conversion, then start
1 overflows that addition in the tested debug executable. This result does not
establish release-mode behavior.

Perl `call_spec_handler_subst` and generated-source capture show the existing
`count > 0 && len > start` guard, followed by a clipped end. The implementation
is in `MethodLowering.pm:5913–5945`. All six executed Perl cases create parsers,
return without build/call errors or warnings, and retain null last_error.
All seven descriptors are ready with zero unresolved helpers. The large-count
Perl fixture was lowered/captured, not executed.

# Historical evidence

All specs, Perl collectors, lowerings, descriptors, generated source and logs were
under `.linkedspec-data/scratch/startup80-helper-boundaries/`. Shared artifact
evidence also includes the scalar controls in
[[rust-scalar-helper-null-and-empty-drift]]: 72 files / 360,400 bytes before the
manifest. The manifest is 14,678 bytes with SHA-256
`7d6398278ab0555a9de0dc3f4395f4c450051a88290895739247465710c73989`.

Primary command: `rust/target/debug/linkedspec-rust --inline-spec <exact spec>
--input xhello` under `tools/project_data_run.sh`. The September executable was
34,992,496 bytes, SHA-256
`ad45555750489b78f7835457a09ecfa174d56b7ebf6242a4db5850570797c81a`.
No compilation was launched. Perl uses `Get` with `runtime_ctx_ref` and a
mutable input reference; generated text was inspected, not independently loaded.

| Artifact | Bytes | SHA-256 |
| --- | ---: | --- |
| rust-cli.jsonl | 1666 | 26e5a2a483ad583be562c99a6dfda4b1c417c7221c8f2233b490b31eae5bedfa |
| perl-results.jsonl | 920 | fea770188b8862fd17f511a8cce00fc308c3d004ff44b3bb92fa90531b20850f |

Reconstruct fixtures from the scaffold/table if scratch is later retired. The
reverify command runs the current Rust integration test.
