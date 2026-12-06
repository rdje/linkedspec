---
id: julia-selected-slot-mode-validation-gap
title: Julia selected-slot matching validates mode before running the regex
answers:
  - "does Julia selected regex slot matching reject invalid modes on a miss"
  - "why does Julia match_runtime_regex_slot ignore an invalid mode"
  - "do Julia ordinary and selected-slot matchers validate mode at the same time"
  - "which task owns Julia selected-slot mode preflight"
date: 2026-12-06
status: verified-focused
tags: [julia, matching, regex, validation, startup]
evidence: "JULIA-STARTUP-READING.2.12.1; direct matcher 4 RED/21 controls before repair, then 25 pass; duplicate authored slots 121 pass. The .2.12.2 carrier proof stays deferred."
reverify: "bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no julia/test/selected_slot_mode_test.jl"
---

# Selected-slot mode validation

`match_runtime_regex_slot` checks the slot index and UTF-8 cursor, then runs
the shared mode normalizer before regex execution. Malformed names and values
now reject on hits, misses and empty input. Both low-level matchers reject
`"scan"` and `7`. Valid `seek` and `consume` still preserve the original slot,
named captures, byte offsets and ordinary misses. This API argument belongs
to the matcher. Rule-local cursor policy and global parser options are separate.

The focused regression runs 25 assertions, with four expected failures on the
original production source. It locks exact index, cursor and mode errors,
authored identity, UTF-8 offsets and an empty zero-width success. The direct
duplicate-slot contract repeats 121 assertions. Broader carrier proof stays
under `.2.12.2`.

The adjacent rule-local cursor test expected null for all consuming families.
The clean `3ccd69e2b` Julia source reproduced all four mismatches: authored
`AND{,3}` allows zero groups, so a no-hit returns an empty result array for
both body and top spellings through live and normalized compilation. The Lua
cursor contract already expects an empty array in these cases. Julia's test now
asserts that same value and rejects an exception for these two rows. Replay
`julia/test/rule_local_cursor_execution_test.jl` with `using JSON3, LinkedSpecJulia,
Test` and `const REPO_ROOT = pwd()` through the managed wrapper from the root.

## Historical baseline from `.1.19`

Activation `c746951cf298f103e48d1b20c6510c425109ca5c` owns the original 28
assertions. The following observations and fence describe the pre-repair source.

Both runtime_match and match_runtime_regex_slot are exported low-level match APIs.
For a single pattern x at cursor0, ordinary runtime_match rejects invalid mode
name scan and integer7 for both input x and y. Selected-slot matching rejects
both bad modes on x but returns nothing with no error on y. Four seek/consume
controls retain expected matching/missing behavior and offsets.

Matching175-205 selects the slot, checks the cursor, performs native match, and
returns immediately on a miss. Only a successful match reaches _normalize_parse_mode.
The ordinary runtime_match normalizes first. This is a validation-order defect in
the low-level API. It neither restores the removed global engine/CLI mode option
nor establishes a failing authored rule-local mode path: normal callers pass a
valid mode. Julia .2.12.1/.2 own deterministic preflight and dependent proof.

Existing matcher60/diagnostic7/duplicate-slot121/recognition207/gap319 assertions
pass (714 plus one selected-set equality); neutral recognition138/250/58 and
gap63/public34 also pass. Fresh generated/emitted reproduction of this invalid
host-argument defect is not claimed; that intake changed no source or tests.

```bash
bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no - <<'JULIA_SLOT19_PROBE'
using LinkedSpecJulia,JSON3,Test
alt=RuntimeRegexAlternation(["x"])
@testset "Julia selected-slot mode validation order" begin
 for mode in Any["scan",7], input in ["x","y"], route in ["ordinary","selected"]
  result=nothing;error=try result=route=="ordinary" ? runtime_match(alt,input;parse_mode=mode) : match_runtime_regex_slot(alt,0,input;parse_mode=mode);nothing catch error;error end
  rejects=route=="ordinary" || input=="x"
  @test rejects ? error isa RuntimeRegexException : error===nothing
  @test rejects ? occursin(mode isa String ? "unsupported parse mode 'scan'" : "parse mode must be seek or consume",sprint(showerror,error)) : result===nothing
  println(JSON3.write(Dict("mode"=>mode,"input"=>input,"route"=>route,"error"=>error===nothing ? nothing : sprint(showerror,error))))
 end
 for (mode,input,expected) in [("seek","yx",1),("consume","yx",nothing),("seek","y",nothing),("consume","x",0)]
  error=nothing;result=try match_runtime_regex_slot(alt,0,input;parse_mode=mode) catch problem;error=problem;nothing end
  @test error===nothing
  @test expected===nothing ? result===nothing : result!==nothing
  @test expected===nothing ? result===nothing : result.codeunit_start==expected
 end
end
JULIA_SLOT19_PROBE
```

## Exact JULIA-STARTUP-READING.1.19 task record detail

```text
  Comprehension: Completes interpreter diagnostic/event/result serialization and all matching code. Native PCRE alternatives preserve authored slots, earliest-position/source-order ties and consume-at-cursor selection. Full/compact/named captures remain distinct; only live regex offsets grant staged capture provenance. UTF-8 offset checks, character/LF projections and immutable register replacement preserve child entry/local separation. Recognition authority prefixes own copied frame marks, monotonic source/invocation/token generations, parent/entry-slot identity, gap candidates/tails and snapshot-backed checkpoint/attempt state. Active misuse restores before invalidation; invalidated-token restoration is an early no-op. Commit and effect/progress suffixes continue in .1.20.
  Findings: New .2.12.1/.2 own selected-slot mode preflight: invalid scan/integer7 rejects on x but silently misses on y for pattern x, while ordinary runtime_match rejects both. Four valid seek/consume controls remain correct. This does not reintroduce global parser mode or prove an authored failure. No new transaction failure or source repair; existing effects .2.3, attempt preflight .2.7 and startup .38 remain open.
```
