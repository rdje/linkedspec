---
id: lua-declared-runtime-package-failures
title: Lua declared-runtime package verification and reached failure owners
answers:
  - which Lua package failures blocked complete declared-runtime conformance
  - does the complete Lua gate pass on PUC 5.4.8 and LuaJIT
  - why could Lua accept a nonfinal bare receiver method
date: 2026-11-27
status: Complete Lua component gate passes on the declared pair.
tags: [lua, conformance, actionir, diagnostics]
evidence: "The complete Lua gate passes at 5e4d37ec5feb27045eadf32655b831c478312c0a with PUC 5.4.8 and LuaJIT 2.1.1788460057. The prior 9d1935782f1094cf9efb57f8ae6e8c5fc8e7577c run stopped before LuaJIT after twelve first assertion failures."
reverify: "Configure the matching Lua pair from lua-staged-diagnostic-hard-caps.md and run bash tools/run_lua_project_data.sh puc lua/test/run.lua for the package, or bash tools/run_lua_local.sh for the component. Use the named test group for focused repair."
---

At `9d1935782f1094cf9efb57f8ae6e8c5fc8e7577c`, `tools/run_lua_local.sh`
passes the PUC 5.4.8 observation, generated-observation and cursor consumers.
`lua/test/run.lua` reaches its last TAP line on that host and reports the
following failures. A group's earlier assertions may pass. Later assertions
in a failed group needed fresh execution during repair. This run stopped before
the LuaJIT phase.

| Group | First observed difference and impact | Repair owner |
| --- | --- | --- |
| 95 | Generated family failure test expects a thrown error and receives a normal result. Generated minimum-miss coverage is blocked. | `.2.2.4.2` |
| 112 | Bounded native failure also expects a thrown error and receives a normal result. Later guard checks are unverified. | `.2.2.4.2` |
| 113 | Debug-traced action expects `gap ` and gets null. Boundary result and later trace assertions need reconciliation. | `.2.2.4.3` |
| 115 | Iteration control expects `keep` and gets `skip`. Compare authored eligibility with the peer `next` case. | `.2.2.4.4` |
| 122 | Entry rewind expects 0 and gets 2. Verify entry capture and cursor source. | `.2.2.4.5` |
| 137 | `values.sorted.count()` parses as a fluent chain. An excluded bare intermediate call can enter execution. | `.2.2.4.1` |
| 142, 143 | Hash and Array reduction continuation no longer yields null. Compare against the current result-continuation contract. | `.2.2.4.6` |
| 151 | Numeric aggregate receiver continuation expects null and gets 13. Check current numeric-result policy. | `.2.2.4.7` |
| 168 | Copied missing receiver count expects 0 and gets null. Check missing-versus-empty semantics. | `.2.2.4.8` |
| 169 | Count and membership result continuations expect null and get 4 and 2. Check current receiver kind and arithmetic. | `.2.2.4.9` |
| 172 | Join result continuation expects null and gets `A`. Check the current String continuation contract. | `.2.2.4.10` |

The contract and the original inputs remain authoritative. The current
minimum behavior is recorded in [[lua-ordinary-repetition-minimum-misses]].
The peer finite `next` and alias cases are in [[dart-complete-gate-current-failures]].

## Final-only aliases

The public Lua action parser previously parses `values.sorted.count()` and
`data.child.count()` into nested fluent chains on both hosts. The backwards
walk stops at the nonfinal bare name, then parses the prefix as a new expression.
That makes the bare name appear final. The value-access parser similarly gives
`values.sorted` standalone authority before a bracket. Reproduce through
`linkedspec.parse_action_expression` in the managed Lua wrapper.

The governing scope and example fixtures are in
[[punctuation-light-zero-argument-calls]]. The parenthesized forms
`values.sorted().count()` and `values.sorted()[0].lowercase()` remain controls.

The repair allows receiver-prefix reparsing only when a postfix index can
extend that prefix. Prefixes immediately followed by an index also require
explicit method parentheses. `lua/test/fluent_receiver_alias_boundary_test.lua`
distinguishes four failing cases on both hosts before the correction and
preserves the final alias, a contiguous call chain and an indexed receiver.
The unchanged `computed_selection_test.lua` exercises the resulting native,
generated-plan and fresh emitted paths. The exact neutral package group is
`lua/test/run.lua` lines 7186–7274 with its maintained helper definitions.

## Bounded repetition misses

Both original cases produce ordinary results on PUC 5.4.8 and LuaJIT. The
generated `RepBcode` entry returns null on `a`. The native regex rule that
requires two `a` hits returns an unmatched null and keeps its cursor at 1.
These results follow [[lua-ordinary-repetition-minimum-misses]]. The stale
package assertions expected exceptions. `.2.2.4.2` updates those assertions
and keeps the plan mutation, recursion, zero-progress and unknown-helper
checks in their original groups. Run the two complete groups and the maintained
`lua/test/minimum_miss_routes_test.lua` consumer on both supported hosts.

## Parent match in the boundary trace fixture

The original source gives `Top` a separate `/BEGIN[ ]*/` and a detached
`-> Child` edge. Both Lua hosts start with required slot 1, the child's regex,
and miss at cursor 0. Neither the child dispatch nor boundary call runs.
The `cross_owner` and `cross_distinct_indices` structural tests independently
require this detached edge behavior. The reference `LinkedSpec::Get` also
fails to produce a captured value for the original source.

The traced fixture now explicitly attaches the child edge to the parent regex
`/BEGIN[ ]*CHILD[ ]*/`. The action begins at byte 12, captures `gap ` to byte
16, and exercises the saved-cursor and rewind controls. Capture and named-mark
events still fire for the matching slot. The complete existing trace group
passes on both hosts, including trace/no-trace result equality, miss and
recursion controls. The structural sequence and boundary capture suites remain
green. `.2.2.4.3` owns the fixture correction.

## Eligible keep slot in the next fixture

The original source leaves `/keep/` as a catalog declaration while the only
outgoing action edge is `-> Skip`. Both Lua hosts trace the `skip` match
through byte 4 and then report no eligible match. See
[[lua-active-edge-body-candidate-ownership]] for the governing rule.

The fixture explicitly adds `/keep/ -> Top` and tracks the statement after
`next()`. With `next()` the result is `["keep",0]` at cursor 8. Removing
the statement gives `["keep",1]` at cursor 8, distinguishing control flow
from ordinary repetition. Both hosts execute the book's complete example
and pass the full control/local-store group. `.2.2.4.4` leaves the runtime
and its authored outgoing slot rules unchanged.

## Unicode entry and local rewind

The original blind entry selects `ab🙂` because only that slot has an outgoing
action. Both hosts report entry text `ab🙂` and both rewind targets at character
2, byte 3. The catalog's separate `é` regex is outside that action choice.

`.2.2.4.5` gives `Value` an incoming `é` match from the parent. With the
child's explicit local match, both hosts report entry text `é`, entry start
character 0 and local start character 2. The saved cursor restores to the
same end after the rewinds. The complete original package group still checks
Unicode input views, nested and absent cursor controls, same-position
continuation and typed invalid arity.

## Hash and Array reduction results

The two traversal groups expect `.trim()` on a String reduction result to
produce null. Both supported Lua hosts return a String under the accepted
actual-kind continuation contract. See [[array-tree-traversal-contract]].
The corrected groups pass a padded String accumulator through the callbacks
and require `"kept"` from `.trim()`. This distinguishes the method's result
from the untrimmed seed and preserves the existing traversal, result, copying
and scope assertions. The direct reduction suite and shared example pass on
both hosts. `.2.2.4.6` corrects the fixtures and book wording.

## Number methods after an Array reduction

The aggregate group expected `scores.sum().add(1)` to yield null. Both
hosts yield 13 from the selected Array per the bounded continuation contract.
`.2.2.4.7` verifies the Number result, retains the original aggregate controls
and qualifies historical terminal wording in [[lua-numeric-aggregate-reducers]].

## Copied missing and empty receivers

The old copy group expects a zero count after a missing binding is copied.
ADR0138 preserves the missing value as null and dispatches continuations
on the copied kind. Both Lua hosts and `LinkedSpec::Get` distinguish
`missing.copy().count_keys()` from `{}.copy().count_keys()` as `[null,0]`.
`.2.2.4.8` asserts both values and retains the group's evaluated-once and
copy-preservation checks.

## Hash count and presence continuations

The Hash views group expected terminal null results for `count_keys().add(1)`
and `has_key("a").add(1)`. Both Lua hosts return 4 and 2 for the original
three-key fixture with a stored null at `a`. See
[[lua-presence-result-source-guards]] for the Number identity and key guards.
`.2.2.4.9` verifies both Number results and preserves copied views, key order,
missing keys and wrong-receiver cases.

## String methods after Array joins

Both supported hosts return `"A"` from `["a"].join_values(",").uppercase()`.
The old group expected a terminal null. The bounded String result contract in
[[terse-array-receiver-value-chains]] admits compatible methods after joins.
`.2.2.4.10` asserts the String result and preserves every existing copied-array,
pipeline, split and mutation control. The full affected group and the focused
joined-String tests pass on both hosts.

## Complete supported-host gate

At `5e4d37ec5feb27045eadf32655b831c478312c0a`, run
`bash tools/run_lua_local.sh` with the matching selections in
[[lua-staged-diagnostic-hard-caps]]. PUC Lua 5.4.8 and LuaJIT 2.1.1788460057
use matching headers and PCRE2 10.48. Both package phases pass 269 groups,
including 121 native and 80 generated observation assertions per host.
The primary CLI passes all 66 cases in each environment. The primary corpus
runner validates all 105 fixtures and executes them with zero failures.
Storage verifies 19 owners, three modules on both ABIs, generated output,
trace routing and 30 legacy-residue checks. This is the complete maintained
Lua component gate. Carrier and cross-backend parity have separate owners.
