---
id: lua-frontend-validation
title: Lua validates parsed source ASTs and exact function-name reservations before compilation
answers:
  - does Lua validate parsed spec ASTs
  - where is the Lua spec validator
  - what does Lua validate_spec check
  - does Lua support strict syntax validation
  - does Lua reject duplicate labels and bad edge targets
  - how many helper names are reserved against Lua user functions
  - does Lua validation execute parsers or runtime behavior
date: 2026-07-11
status: current
tags: [lua, validation, parser, AST, strict-syntax, ActionIR, functions]
evidence: "LUA-BACKEND-PARITY.2.3 adds spec_validator.lua and action_call_names.lua; .2.4 composes function projection; .3.1-.4.1 add typed ActionIR/contracts/registry/compiled/matching state. The .4.1 checkpoint recorded 60/60 on both runtimes, 21 shipped and 102 rule-only corpus validations, and 239 names in the cross-language checker."
reverify: "bash tools/run_lua_local.sh && perl tools/check_language_capability_coverage.pl"
---

Public `linkedspec.validate_spec(spec, options)` accepts a typed `SpecFile`. It requires at least one rule and
allows a nonempty spec without an explicit top-rule marker. A zero-rule spec raises `no_rules_defined`.
It checks duplicate rules/functions, user-function
identifiers/params/arity and collisions, raw fallback lines, mixed action/blind edges, grouped action targets without
shared code, undefined targets, regex-slot bounds, and lightweight regex structure. Failures are typed
`SpecValidationException` values with stable messages. Success returns no value.

`validate_spec(spec, { strict_syntax = true })` additionally rejects unused rules. Parsing stays permissive, so a
caller can inspect its AST before choosing validation. Validation does not compile ActionIR or execute source.

`lua/src/linkedspec/action_call_names.lua` supplies the reserved action names for validation and Lua ActionIR
contracts. The 239 names recorded at `.4.1` were that checkpoint's inventory. The current module and
`tools/check_language_capability_coverage.pl` supply and check the shared governed names across native backends
and accounts for compatibility-only names separately. Lua ActionIR has no arbitrary Lua-global fallback.

Focused validation found and fixed a parser defect in empty-body header detection: labels such as `Child:` now
start rules instead of becoming raw body text. At the checkpoint, all 21 then-shipped specs and 102 rule-only corpus
sources validated on PUC Lua and LuaJIT. The other three corpus sources used top-level function shells, which the
composed parsing route projects before validation.

Related facts: [[lua-core-spec-parser]], [[lua-frontend-ast-json-contract]], [[lua-actionir-contract-resolver]],
[[dart-frontend-validation]], [[julia-frontend-validation]], [[text-to-ast-backend-doctrine]].
