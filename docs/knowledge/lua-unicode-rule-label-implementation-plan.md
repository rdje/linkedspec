---
id: lua-unicode-rule-label-implementation-plan
title: Lua Unicode rule labels use one generated Lua-5.1 classifier and five isolated parser routes
answers:
  - "where does the generated Lua Unicode rule-label classifier live"
  - "how is the Lua Unicode rule-label classifier generated"
  - "does the Lua Unicode classifier use the utf8 library"
  - "how does the Lua Unicode classifier stay compatible with LuaJIT"
  - "which Lua parser sites consume rule labels"
  - "does Lua read_word become Unicode aware"
  - "how does Lua reject partial invalid rule labels"
  - "where does Lua validate external AST rule labels"
  - "what diagnostic does Lua use for an invalid rule label"
  - "which tests prove Lua Unicode rule-label identity"
  - "which tests prove Lua Unicode rule-label negative isolation"
  - "how are Lua Unicode rule-label tests registered on both ABIs"
  - "what is the Lua Unicode rule-label implementation dependency order"
date: 2026-07-25
status: Unicode prerequisite closed in FUTURE-PARITY-BACKLOG.10.7.1.4; Lua semantic admission complete
tags: [lua, luajit, unicode, rule-labels, parser, validation, generation, testing]
evidence: "FUTURE-PARITY-BACKLOG.10.7.1.4 recomposes every committed owner unchanged: per ABI classifier 1706, routes 179, identity 359, body-fluent 166, negative/isolation 1542, and package 1..177; PUC primary 66x2/corpus 105; primary 5x2x66; Rust Unicode 5+3, Dart 28, Julia 3831; canonical Rust 81.21s/Dart 1/1/Julia 416 in 28.8s/reference 66x2/Phase 0 1031. Parent .10.7.1 closes without production, contract, format, API, semantic, rollout, or admission movement; governance remains 6/20/89 at 5/9 + 4/6."
reverify: "bash tools/run_python_project_data.sh tools/check_unicode_rule_label_contract.py; bash tools/run_lua_local.sh; rg -n 'parse_header|looks_like_header|parse_action_prefix|parse_bare_prefix|read_word|check_at_least_one_rule|check_rule_labels|fresh emitted host status|adjacent grammar' lua/src/linkedspec/spec_parser.lua lua/src/linkedspec/spec_validator.lua lua/test/unicode_rule_label_identity_routes_test.lua lua/test/unicode_rule_label_negative_isolation_test.lua"
---

# Lua Unicode rule-label implementation

The generated internal artifact is `lua/src/linkedspec/unicode_rule_label.lua`.
Under `LUA-STARTUP-READING.2.8.25`, native preparation regenerates the ignored
file with `bash tools/run_python_project_data.sh unicode_case/generate_unicode_rule_label_contract.py --lua-only`
from the pinned Unicode 17 inputs. The source gate checks the authored producer
and input records. Both generation modes produce the same module, and the Lua
build can recreate it when the file is absent.
It contains contract/version/data-hash/range-count constants, all 806 maximally merged endpoint pairs, a strict
UTF-8 decoder, integer-scalar binary-search membership, nonempty complete-label validation, and longest-prefix
scanning from a one-based byte position. Its implementation uses Lua-5.1-compatible byte/arithmetic operations and
`math.floor`; it assumes neither the PUC `utf8` library, Lua 5.3 bitwise syntax, an integer subtype, locale classes,
an optional module, nor table iteration order. The range table stays closure-private, parser and validator retain
local function references, and root `linkedspec` exports no classifier API.

Only five parser roles change: declaration headers, header-looking body termination, action targets, blind targets,
and bare targets. Headers share one scanner with exact `:`/`::` recognition and explicit third-colon rejection.
The three edge paths use the generated prefix scanner at their current byte cursor, then require an established
delimiter/remainder. Invalid suffixes therefore stay whole malformed syntax instead of becoming a partial edge plus
a raw tail. Generic `is_word_byte` and `read_word` remain ASCII-only for fluent methods and other non-label syntax;
function, parameter/rest, Action expression, helper, lifecycle, split/mark, conditional, bounded-mode, loader-name,
and regex grammars are isolated from the rule-label change.

`spec_validator.lua` checks declarations and action/blind/bare targets immediately after the nonempty-spec check,
before duplicate, raw, structure, and target resolution. Invalid membership uses the cross-backend portable shape:
code `invalid_rule_label`, stage `validate_rule_labels`, role `declaration` or `edge_target`, fields `label`, `line`,
`role`, and target owner `rule_label`, with the message that the value is not a nonempty Unicode 17.0.0
`XID_Continue` rule label. This boundary closes both programmatic and `SpecFile` JSON-reconstructed trust routes.

The implementation landed in this order. `.10.7.1.1` owns generation/checking, classifier/parser/validator behavior, and
classifier/native-route suites. `.2` owns exact positive/distinct identity through AST, compiled/descriptor/plan,
reconstruction, direct/generated/fresh-emitted execution, selector, diagnostic, trace, loader, and primary routes.
`.3` owns every negative/trust route and all adjacent-grammar isolation. Its `.0` audit freezes one measured
pre-existing body-fluent suffix-loss repair, `.1` repairs only that complete-token boundary, and `.2` owns the
exhaustive dual-ABI negative/isolation proof and parent closeout. `.4` only recomposes committed proof and closes
the Unicode parent. Each Lua test file is run unchanged under PUC Lua and LuaJIT by `tools/run_lua_local.sh`, while
the Unicode checker and canonical CI independently lock artifact and registration topology. Related facts:
[[lua-unicode-rule-label-preflight]], [[unicode-rule-label-contract]], and
[[lua-semantic-introspection-authority-map]].

Implementation `.10.7.1.1` completed the first stage. The generated module is byte-identical
under regeneration, all 1,612 range endpoints and every 9/8/2 neutral fixture are classifier-checked, malformed
UTF-8 is rejected without host-library help, and prefix positions stay one-based UTF-8 byte offsets. Headers and
header-looking body termination share one field scanner; action, blind, and bare targets use the same generated
prefix authority with whole-edge remainder guards. `Top:::` is no longer a partial header, and malformed target
suffixes remain raw. The first validator pass rejects programmatic and reconstructed declaration/target labels
with the exact portable diagnostic. Root `linkedspec` still exports no classifier API, and the generic ASCII word
reader remains unchanged for non-label identifiers. The subsequent `.2`, `.3`, and `.4` supplied exact downstream
identity, the negative/isolation matrix, and composition proof before the semantic rollout advanced.

Exact identity `.10.7.1.2` is now complete without a production change. One suite derives ten unique byte strings
from every positive/distinct fixture and proves exact order/key/value identity across AST, compiled/native JSON,
descriptor, generated plan, strict loader, reconstructed/direct/generated/in-process emitted/fresh emitted runtime,
selector, diagnostic, trace, and both primary source forms. The normalization-sensitive pair remains two separate
rules; portable artifacts exclude loader paths and Lua table/userdata identities. All 359 assertions pass unchanged
on PUC Lua and LuaJIT. The subsequent `.3` covered negative trust routes and adjacent grammar isolation, and `.4`
recomposed the prerequisite.

The `.3.0` audit found one adjacent-grammar defect that predates Unicode rule labels: body fluents keep their ASCII
method scanner, but `parse_single_element` discards the unconsumed remainder returned by `parse_fluent_chain`.
Consequently `.Töp()` validates as method `T`, `.A·B()` as method `A`, and hyphen/space/emoji/colon/slash suffixes
after `.Top` validate only as method `Top`, byte-identically on PUC Lua and LuaJIT. Empty, dollar-prefixed, newline,
and conditional controls retain their malformed syntax and fail, isolating the defect to a same-line body-fluent
adapter boundary. Repair `.3.1` now propagates the existing remainder without widening method identifiers. All
seven measured suffix classes become exact raw tails and validation failures; valid `_method9`, chained methods,
empty/dollar/no-prefix and newline controls, comments, lifecycle, regex, and action continuations remain intact at
166 assertions per ABI. Exhaustive `.3.2` now derives all eight neutral negatives and proves every four-role/two-
trust-path validation, artifact, loaded/generated/emitted/fresh runtime, selector, diagnostic, trace, loader,
primary, host-denial, and adjacent-grammar boundary at 1,542 assertions per ABI. Recomposition `.10.7.1.4` closed
the Unicode prerequisite. The subsequent `.10.7.2.0` plan led to the completed strict semantic source and outcome
owner in `.10.7.2`. See [[lua-body-fluent-suffix-loss]], [[lua-unicode-rule-label-negative-isolation]], and
[[lua-semantic-introspection-admission]].

# Exact closed .2.8.25 verification field

```text
  Verification: Both hosts reject false positions and regenerate the ignored classifier. Exact Git transitions preserve historical inputs. After restoring the fluent fallback, `bash tools/run_lua_local.sh` passes 269 groups per host, primary CLI in both environments, corpus and storage. Independent proof stays .2.8.26-owned.
```
