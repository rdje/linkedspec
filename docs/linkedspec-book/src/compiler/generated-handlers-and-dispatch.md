# Generated Handlers and Dispatch

> **Repeated-action generated parity:** Bare `OR` uses minimum-one repetition and generated
> `rep_acode`/`rep_bcode`; explicit repeated action-edge returns collect per hit, lifecycle returns retain
> whole-rule authority, and pipe remains scalar. Generated-source stays v2. Cross-backend repeated-action parity is closed
> at 8 complete / 0 pending through `tools/check_repeated_action_result_five_backend.sh`.

LinkedSpec generates rule handlers dynamically, but the project has been moving away from opaque, repeatedly-evaled behavior toward a cleaner and more attributable runtime model.

The dispatch **model** in this chapter is backend-neutral: a compiled dependency-regex alternation selects a matched index, the handler dispatches to the corresponding child rule, generated handlers carry stable identity labels, and handler generation is a two-phase **variant builder → HandlerIR → backend emitter** flow. That HandlerIR / backend-emitter seam is precisely the multi-backend decoupling point — a structured intermediate representation that holds everything an emitter needs without raw host-language source (see [Backend Handoff](../appendix/backend-handoff.md)). The concrete utilities and encodings named below — `LinkedRE::or`, `perl/LinkedRE.pm`, the `LinkedSpec::generated_handler:` label spelling, `HandlerVariantEmitter.pm`, `JSON::PP`, `pos($$STRING)`, and the `$BACKEND` package variable — are the **Perl reference backend's** implementation of that model.

## Important themes

- generated handlers are attributed to rule labels and variants
- top-level parser invocation keeps structured entrypoint identity
- dispatch uses compiled dependency regexes explicitly
- runtime failures are normalized into structured error channels

## Backend-neutral generated-source contract

Generated source is a public capability, not merely an internal implementation
detail. Contract v1 is executable at
`capability_conformance/generated_source_contract.json` and deliberately fixes
semantic roles rather than host-language spelling.

Every backend must accept a compiled specification plus stable source identity,
emit deterministic host-language source, independently compile or load it, and
offer ordinary and traced execution. The source model is Unicode scalar text;
when persisted by the current contract, its byte encoding is strict UTF-8. It
carries contract, format-version, and source-identity markers. Perl,
Rust, Dart, and Julia source bytes are not expected to match: their host APIs
remain idiomatic and their source syntax remains native. Results, diagnostics,
trace roles, identity, and plan validation must match.

The generated family plan contains ordered `label` / `family` rows and covers
default and OR acode; AND single-acode and ordered acode sequence; AND and OR
bcode; repetition acode and bcode; and repetition-AND acode and bcode.

Before execution, the backend rejects row-count, label, family, and unknown-
family mismatches. Generated-source failures use stable emission, compile/load,
plan-validation, and execution stages with source identity and available rule/
family attribution. Lua Default blind repetition uses `rep_bcode`; ordinary Default regex scanning keeps `default`. Regenerate older Lua Default blind modules that contain the wrong `and_bcode` row: the corrected validator rejects them with `generated_plan_family_mismatch` at `validate_generated_plan`. The ten-family vocabulary, minimal plan and format 2 are unchanged.

Lua classifies an AND rule with one authored regex slot and its inline action
as `and_single_acode`. The action can resolve to a matcher in another rule.

```text
Top:AND
 /one/ -> Child { return("one") }
Child: /one/
```

A separate cross-rule action after a standalone regex contributes another slot.
The rule then classifies as `and_acode_seq`. If a Lua module generated during the
inline-action regression reports `and_acode_seq` for the example above,
regenerate it from its specification before executing it with the corrected
runtime. Plan validation reports `generated_plan_family_mismatch` for that row.

Conformance remains interpreter-first. The neutral direct fixture proves result,
trace roles, and identity. The initial generated corpus subset contains eight
named fixtures; Rust must broaden to the complete 105-case manifest, while new
emitters prove the accepted subset plus every structural family. The interpreter
manifest stays the primary correctness oracle.

Generated Perl source declares UTF-8 before executable code when it contains
non-ASCII text. Modules loaded from UTF-8 bytes preserve the decoded rule
labels and source identity. Regex-only Default and single or ordered
structural AND preserve labels such as `9Top`, `009`, and `9` as exact descriptor keys.
Their generated storage uses a legal internal Perl variable name when the
rule label cannot name a lexical variable. Select `009` and `9` independently.
The label `_` uses private storage because Perl reserves `$_` and `@_`.
The selector and descriptor key remain `_`.
Explicit AND action edges preserve the exact parent and target labels when
addressing the dependency matcher. Repeated-choice handlers use the exact
label for regex lookup and internal Perl names for their scalar and collection.
Regex-only repetition returns null after the matches. Repeated actions return
the ordered list of action values. In repeated AND action handlers, the
result list includes each successful group value, including null. Internal
collection names remain valid Perl even when the authored rule label
begins with a digit or combining mark.

The shared five-backend capability ledger remains the version-1 convergence
baseline while ADR `0044` rolls out in dependency order. The Perl reference has
now crossed its generated-source boundary: new Perl artifacts identify
`linkedspec-generated-source-v2` / format 2, retain the same minimal ordered
`label` / `family` rows, and derive cursor policy from the family instead of a
caller-global mode. The five seek families are `default`, `or_acode`,
`or_bcode`, `rep_acode`, and `rep_bcode`; the five consume families are
`and_single_acode`, `and_acode_seq`, `and_bcode`, `rep_and_acode`, and
`rep_and_bcode`. A v1 artifact presented to the active Perl v2 validator fails
at `validate_generated_plan` with
`generated_source_contract_version_mismatch`, including `expected_contract`
and `actual_contract`; regenerate it from the original `.spec` source. Rust and
Dart now implement the same v2/format-2 contract; Julia and Lua also implement the same current v2
contract through their completed ordered cursor migrations.

Perl generated artifacts also preserve root-selection identity without widening
the minimal family plan. `LinkedSpecGeneratedMetadata()` publishes
`entry_rule_contract = linkedspec-root-rule-selection-v1` and ordered
`entry_rules` rows containing each label and its authored `is_top` bit. Direct,
traced, and generated `Get` execution accept an invocation-local `top_rule`;
that selector overrides an emission-time configured selector, which in turn
overrides the first authored marker / first authored rule default. Selection
does not rewrite `is_top`. An unknown label fails at `select_entry_rule` before
user code, and `generated_entry_selection` trace records the effective label
and basis before the existing enter/family/exit roles.

Perl ordered action handlers distinguish structural slots from action dispatch
slots. For a same-rule sparse sequence such as action indices `0, 2` over three
authored regexes, live and generated handlers consume structural indices
`0, 1, 2` and run code only at `0` and `2`. The classification requires valid,
strictly increasing same-owner dependency indices; cross-rule sequences retain
their compiled dependency order. Standalone generated source embeds every local
regex required by the structural walk, including repeated `AND` with only one
sparse action. This prevents cursor-derived consuming execution from silently
skipping an edge-less delimiter while leaving the minimal generated family plan
schema unchanged. Plain multi-regex AND with one qualifying sparse action uses `and_acode_seq` too. This corrects its former `default` classification without changing the minimal v2 schema or family vocabulary; regenerate affected standalone parsers to obtain the repaired structural walk. Emitted CODE table entries are also wrapped once with the same ordinary recursion progress guard used by native handlers; their bodies and minimal metadata remain unchanged. Regenerate older standalone sources to install that guard registration.

Rust's source-emitter implements contract-v2 identity, metadata, and typed
errors. Native callers use
`emit_rust_source_v2(&compiled, "path/to/input.spec")`; the generated module
exports contract/version/identity constants, `metadata()`, and typed `execute`
and `execute_with_trace` roles. `GeneratedSourceError` records the portable
stage, code, summary, identity, and available rule/family/detail attribution;
`GeneratedSourceError::compile_failed(...)` projects the caller-owned Rust
compiler/load boundary into that same record.

Rust duplicate-slot admission adds
`LINKEDSPEC_REGEX_SLOT_IDENTITY_CONTRACT =
"linkedspec-duplicate-regex-slot-identity-v1"` to emitted modules. The embedded
serialized `CompiledSpec` remains the owner of ordered patterns and action-edge
target indices; `GeneratedPlanRow` stays exactly `label` plus `family`. Both
ordinary and generated-plan ordered handlers match the required compiled slot
directly and emit `regex_slot_selected`. Decoding malformed embedded state fails
at `validate_compiled_rule` with `regex_slot_identity_invalid` before family-plan
execution.

Julia emitted v2 modules likewise publish
`LINKEDSPEC_REGEX_SLOT_IDENTITY_CONTRACT =
"linkedspec-duplicate-regex-slot-identity-v1"`. Their
`_COMPILED_SPEC_JSON_HEX` payload remains canonical normalized `SpecFile` JSON;
ordinary compilation reconstructs action-edge identities before execution. The
generated plan remains label/family only. Native and generated routes call the
same direct authored-slot matcher for ordered steps, emit
`julia_runtime:regex_slot_selected`, and reject malformed caller-constructed
compiled state at `validate_compiled_rule` before emission or plan execution.

Dual-ABI Lua follows the same normalized-spec reconstruction boundary. With the
exact Perl, Rust, Dart, Julia, PUC Lua, and LuaJIT consumers composed by
`tools/check_duplicate_regex_slot_identity_five_backend.sh`, duplicate-slot parity is closed at
7 complete / 0 pending without widening generated v2 plans.

The original `emit_rust_source(&compiled) -> Result<String, String>` remains a
compatibility adapter with `<inline>` identity. Generated `parse` and
`parse_with_trace` likewise retain raw-string diagnostics, so adopting v2 does
not silently alter existing Rust callers.

Rust emits exactly one `GeneratedPlanRow` table with ordered labels and neutral
family strings, plus `plan()` and `validate_plan(...)`. No global mode or derived
cursor policy is serialized. Reconstruction maps the same five seek and five
consume families listed above. Count, label, known-family
mismatch, and arbitrary unknown-family mutations have distinct pre-execution
codes. A v1 contract is rejected before JSON decoding or plan reconstruction
with exact expected/actual contract fields and `.spec` regeneration guidance.

The neutral fixture also locks result projection. Typed v2 `execute` and
`execute_with_trace` return the direct top-rule value, matching the public
native/CLI value contract. Legacy `parse` and `parse_with_trace` retain Rust's
historical accumulator envelope. The three portable generated-rule enter,
family-decision, and exit roles carry source/rule/family context beside native
`rust_runtime:generated_plan:*` detail. The Perl/Rust baseline is admitted.
Perl is pass. Rust's staged classifier now proves all 105 interpreter fixtures
through v2 emission, one isolated host compile, and separate generated tests
with exact direct/compatibility results. That diagnostic is 105/105 green;
Zero-failure closeout found no repair mechanism. The classifier is now an
unconditional ordinary runtime-package test, contract checking prevents it
from becoming ignored or conditional, and complete admission gates pass. Rust
generated source is therefore admitted pass.

Dart generated artifacts likewise keep only ordered label/family plan rows and reconstruct authored marker state
through their compiled payload. Direct, traced, and freshly emitted execution accept the existing optional
`topRule` invocation selector and reuse `CompiledSpec.resolveEntryRule`; no API family, plan field, or format bump
is required. The low `dart_runtime:entry_rule_selection` decision records requested selector, effective rule, and
selection basis. Generated zero/unknown failures retain the neutral stage/code/requested-entry fields, while v1
contract or invalid-plan rejection still occurs before entry selection. Route proof is complete under
`.9.1.1.2.3.2`; admission `.3.3` composes every declared Dart route role exactly once and promotes Dart at its
4/7 root-selection boundary without changing generated behavior.

Julia core `.9.1.1.2.4.1` publishes the same root contract in compiled descriptors and makes native selection use
one ordered compiled-state resolver. Route leaf `.4.2` proves generated direct/traced and independently emitted
direct/traced execution pass optional `top_rule` to that resolver. Low `julia_runtime:entry_rule_selection` trace
records requested/effective/basis; generated zero/unknown failures retain portable stages/codes after plan
validation. Generated-source contract v1/format 1 and its ordered `{label, family}` plan remain unchanged.
Cursor migration `.9.1.6.4` subsequently advanced new Julia artifacts to contract v2/format 2 without widening
that plan or changing the invocation-local root selector. Root admission `.4.3` now executes generated direct,
generated traced, emitted direct, and emitted traced roles through one exact 15-role consumer. This topology proof
does not add a second resolver or widen generated artifacts; Julia alone advances root rollout to 5/7.

Lua route leaf `.9.1.1.2.5.2` historically kept generated source at
`linkedspec-generated-source-v1` / format 1. Its plan remains only ordered `{label, family}` rows; neither
`top_rule` nor authored `is_top` is copied into a plan row. Generated direct/traced and freshly persisted emitted
direct/traced calls pass the optional per-invocation `top_rule` to the ordinary runtime resolver. The resolver
therefore owns explicit > first marker > first rule for every route without an emitter-local selection algorithm.

Generated-plan validation runs before entry selection. After a valid plan, an unknown selector becomes
`entry_rule_not_found` at `select_entry_rule` with `entry_rule` and `rule_label`; a zero-rule compiled state becomes
`no_rules_defined` at `validate_spec`. Both use summary `Generated Lua parser entry-rule selection failed` and
retain the source identity. Other runtime failures remain `generated_execution_failed`. This behavior and the low
selection trace are identical on PUC Lua and LuaJIT. Root-selection admission now composes generated direct,
generated traced, emitted direct, and emitted traced roles in one exact 15-role shared-source consumer on each ABI
without adding another resolver. Cursor leaf
`.9.1.7.4` subsequently advances new Lua artifacts to v2/format 2 without widening the plan or changing that
invocation-local selector. V2 derives family-owned cursor/structure at each generated entry and rejects a v1
identity before embedded payload decoding.

When calling Lua's `validate_generated_rule_plan_v2` directly, omit the fourth
argument to use the current contract. A supplied contract must be a non-empty
string. The validator reports a typed contract-version mismatch for an older
contract string and a string validation error for a Boolean or number.

```lua
local ls = require("linkedspec")
local compiled = ls.compile_spec(ls.parse_spec("Top::\n /x/\n"))
local plan = ls.build_generated_rule_plan(compiled)
ls.validate_generated_rule_plan_v2(compiled, plan, "example.spec")
local ok = pcall(ls.validate_generated_rule_plan_v2, compiled, plan, "example.spec", false)
assert(ok == false)
```

Across all five backends, root-selection parity is closed without widening any generated family plan. Run
`bash tools/check_root_rule_selection_five_backend.sh` to recheck generated direct/traced and emitted-source
direct/traced admission roles beside the native, descriptor, diagnostic, trace, and primary projections.

```rust
use linkedspec_runtime::source_emitter::{
    GeneratedSourceError, emit_rust_source_v2,
};

let generated = emit_rust_source_v2(&compiled, "specs/example.spec")?;
let host_failure = GeneratedSourceError::compile_failed(
    "specs/example.spec",
    "rustc rejected generated.rs",
);
assert_eq!(host_failure.source_identity, "specs/example.spec");
# Ok::<(), Box<dyn std::error::Error>>(())
```

Dart now emits current contract-v2 source. Native callers pass the compiled
state and identity to `emitDartSourceV2(...)`; `emitDartSource(...)` is the
`<inline>` compatibility adapter. The emitter uses the effective compiled
function/rule order to build a normalized specification, then emits a Dart
library with metadata plus `execute(...)` and `executeWithTrace(...)` direct-
value roles. Generated execution failures retain the source identity and the
requested rule when available.

```dart
final compiled = compileSpec(parseSpec(source));
final generated = emitDartSourceV2(
  compiled,
  'specs/example.spec',
);

try {
  // Persist `generated` as UTF-8 in a caller-owned Dart package, then import it.
} on GeneratedSourceException catch (error) {
  print(error.toJson());
}
```

The generated file is Unicode Dart source. Its normalized specification
payload is serialized to strict UTF-8 and embedded as Base64, which preserves
arbitrary Unicode and prevents Dart `$` interpolation from changing the data.
This is an encoding choice at the generated-file boundary: Unicode itself is
not synonymous with UTF-8, and UTF-16/UTF-32 are other Unicode encodings.

The scaffold proof creates a caller-owned temporary package and private package
cache, resolves offline, analyzes the emitted library, runs its direct result,
checks structured execution failure, and deletes the package/cache.

Dart also emits `plan()`, `validatePlan(...)`, and
`validatePlanForContract(...)`. The ordered plan uses the same ten family
strings listed above and contains exactly `label` plus `family`; it carries no
cursor field. Row-count, label, known-family mismatch, and unknown-family errors
are distinct. A v1 contract fails before payload reconstruction with
`generated_source_contract_version_mismatch`, exact expected/actual ids, and
`.spec` regeneration guidance. Once validated, each typed family derives both
seek/consume and whether that rule takes choice/sequence plus acode/regex or
bcode/blind execution; the plan is executable authority, not merely descriptive.

Generated traced execution adds `generated_rule_enter`,
`generated_family_decision`, and `generated_rule_exit` beside Dart's richer
native trace. One isolated host package compiles and runs all ten families
against native interpreter values.

Dart duplicate-slot admission keeps that v2 boundary unchanged. Emitted source
adds `linkedspecRegexSlotIdentityContract`, while the normalized `SpecFile` JSON
payload remains the owner from which compiled target/index identities are
reconstructed. Ordered native and generated-plan execution call the same
`matchAlternative` required-slot primitive; OR/default still evaluates the
complete alternation. Both emit `dart_runtime:regex_slot_selected` with rule,
selection role, target rule, and regex index. Malformed reconstructed slots fail
as `regex_slot_identity_invalid` at `validate_compiled_rule` before plan
execution or source emission; the plan remains exactly `{label, family}`.

Dart inter-match-gap carrier proof keeps the same boundary. A repository-routed offline caller now strictly
analyzes ten emitted value libraries and two typed-error libraries, then runs every module through `execute(...)`
and `executeWithTrace(...)`. Normalized `SpecFile` state—not a widened plan—reconstructs named slot provenance,
the capture directive, and the existing private recognition lifecycle. Values cover Unicode/empty gaps, falsey
children, lifecycle order, child cursors, nested owners, rollback, terminal behavior, direct entry, and legacy
compatibility; failures retain typed unavailable-context and cursor-regression detail. The caller's package cache,
modules, traces, and temporary workspace are all managed repository-local data and are removed after proof.
Private Dart admission then composes this emitted role with the other eight contract roles exactly once and runs
the consumer ordinarily, canonically, and in rooted order after Rust. The primary adapter, emitter, v2 plan, and
public facade remain unchanged.

Dart admission now consumes the contract's exact eight-case list rather than
copying a backend-local list. Every fixture—including staged user-function
execution—must first equal its checked-in interpreter result. One isolated
offline host package then analyzes and runs the eight emitted libraries with
exact values, metadata, plans, portable trace roles, and source identity. The
contract checker locks that test path and proof shape. Dart generated source is
therefore admitted pass.

Julia emits the current contract-v2 scaffold through
`emit_julia_source_v2(compiled, "specs/example.spec")` and the `<inline>`
compatibility adapter `emit_julia_source(compiled)`. The generated native
module exposes contract/version/identity metadata plus direct-value `execute`
and `execute_with_trace` entrypoints. Emission reconstructs the effective
ordered specification from compiled state and recompiles it through Julia's
ordinary public AST/compiler pipeline; native interpreter and CLI behavior do
not change.

```julia
compiled = compile_spec(parse_spec(source))
generated = emit_julia_source_v2(compiled, "specs/example.spec")

# Persist `generated` as UTF-8 in caller-owned storage, then load it.
include("generated_parser.jl")
value = LinkedSpecGeneratedParser.execute(input)
```

Generated Julia source is Unicode text. Canonical normalized-spec JSON and the
source identity are encoded as strict UTF-8 bytes and rendered as ASCII
hexadecimal, protecting arbitrary Unicode and Julia interpolation characters.
Unicode defines characters/code points; UTF-8, UTF-16, and UTF-32 are encoding
forms. LinkedSpec selects strict UTF-8 for this persisted boundary without
equating Unicode with UTF-8.

Contract validation runs before normalized payload reconstruction. A v1 artifact identity therefore raises
`generated_source_contract_version_mismatch` with exact expected/actual contract fields and regeneration guidance,
even when its payload is corrupt. Standalone v1 files are legacy artifacts and must be regenerated from `.spec`.

The scaffold proof runs valid and deliberately corrupted generated modules in
fresh processes from a caller-owned temporary project. Compiled modules are
disabled, the writable depot layer is private to the test, execution and typed
failures are exact, and the owned project/depot are deleted afterward. Julia
was the only generated-source capability gap before its family and manifest
proofs landed.

Julia's plan/direct layer is now implemented. `GeneratedRuleFamily` names the
same ten families as the neutral contract, while `GeneratedPlanRow` carries
ordered label/family pairs. `build_generated_rule_plan(...)` classifies
effective compiled rules; `validate_generated_rule_plan_v2(...)` rejects row-
count, label, known-family mismatch, and unknown-family mutations before any
parser action runs.

Validated families are not decorative. Every generated root and nested rule
entry reads the typed plan, derives seek for default/OR/repetition families and
consume for the five AND families, and selects regex/acode or blind/bcode
structural dispatch from the same family. No cursor field is serialized.
Generated traced execution adds
`generated_rule_enter`, `generated_family_decision`, and
`generated_rule_exit` with source/rule/family identity beside the native Julia
trace. One emitted module independently executes all ten families against
native interpreter values in a caller-owned offline host.

Julia admission consumes the contract's exact eight-case list. Every ordinary
or staged-function fixture equals its checked-in interpreter value before
emission. One fresh offline host loads the eight modules in separate namespaces
and checks exact values, metadata, ordered plans, trace roles, and source
identity before recursive cleanup. Contract checking locks the proof path,
count, ordering, independent load, tracing, cleanup, and absence of skips.
Julia generated source was admitted pass with all four implemented backends at
the then-current census 60/0/0. The broader live census may grow as later
capabilities are admitted.

## Why this matters

Dynamic generation is powerful, but without structure it becomes hard to trust.

LinkedSpec’s current direction is to keep the flexibility of generated handlers while making them:

- more inspectable
- more attributable
- more deterministic
- and less fragile

## What a generated handler is

A generated handler is the runtime implementation of one compiled rule.

At compile time, LinkedSpec takes the parsed rule paragraph and lowers it into runtime behavior:

```text
rule paragraph
  -> RuleIR
  -> emit context
  -> generated handler
  -> parser invocation path
```

The handler is where regex dispatch, child-rule calls, action code, lifecycle code, and returned payloads come together.

## Dispatch through dependency regexes

When a rule references child rules, LinkedSpec builds derived dependency-regex dispatch data.

The public descriptor name for that derived map is:

```text
dependency_regex_map
```

Generated handlers use it to dispatch efficiently:

```perl
LinkedRE::or($STRING, $$descr{dependency_regex_map}{Top}, $info)
```

With a `consume` cursor policy, the generated dispatch is contiguous:

```perl
LinkedRE::or($STRING, $$descr{dependency_regex_map}{Top}, 'consume', $info)
```

`LinkedRE::or` is the core regex composition utility (`perl/LinkedRE.pm`, 56 lines). It executes a compiled alternation of dependency regexes against the input string in either seek mode (matches anywhere) or consume mode (contiguous from the current cursor). The returned match-info hash carries an `index` field identifying which alternative matched, which the handler uses to select the correct child-rule dispatch path.

This is why dependency-regex state is part of the compiled descriptor model rather than a random sidecar.

## Handler identity

Generated handlers are attributed using stable labels.

The structured identity can include:

- rule label
- handler variant
- handler source label

The label-only form looks like:

```text
LinkedSpec::generated_handler:<rule_label>
```

When the exact variant is known, the label can become more specific:

```text
LinkedSpec::generated_handler:<rule_label>:<handler_variant>
```

This identity is valuable because dynamic code needs attribution. If a generated handler fails, the user should not have to reverse-engineer the rule from a Perl stack string.

## RuleIR and emit context

Rule compilation passes through RuleIR and an emit context.

The emit context carries the normalized action/lifecycle material consumed by `SpecEntry`.

Important active fields include:

- `ACODEs`
- `BCODEs`
- `BCALLs`
- `DEPENDENCY_REFS`
- lifecycle chunks such as `icode`, `ecode`, `lxcode`, `lscode`, `lecode`
- action-rewriter metadata

The important naming point is `DEPENDENCY_REFS`. It describes rule dependency references carried from action-code edges into compiled rule info, where the outward rule field becomes `dependency_refs`.

## Why generated handlers still matter

LinkedSpec remains a dynamic parser system. Generated handlers keep it flexible and fast for the current Perl backend.

The modernization goal is not to pretend generation does not exist. The goal is to make generation:

- compiled once where possible
- structured around explicit state
- attributed in diagnostics
- backed by regression tests
- and less dependent on opaque runtime eval behavior

## HandlerVariantEmitter and HandlerIR

The `HandlerVariantEmitter` module (`perl/LinkedSpec/HandlerVariantEmitter.pm`, about 1.6k lines) is the handler code generator. It was extracted from `SpecEntry.pm` to keep variant construction and emission in one focused module. It operates in two phases: first, a variant builder produces a `HandlerIR` hashref AST describing the handler structure; second, a backend-specific emitter consumes the IR and produces the final output (Perl source, or JSON for diagnostics).

### HandlerIR: the intermediate representation

HandlerIR is a hashref-based AST that captures everything the emitter needs without raw Perl source strings. Its keys:

- `kind` — the variant kind (one of ten: `default`, `and_bcode`, `and_single_acode`, `and_acode_seq`, `or_bcode`, `or_acode`, `rep_bcode`, `rep_and_bcode`, `rep_and_acode`, `rep_acode`)
- `label` — the rule label
- `cursor_policy` — `'seek'` or `'consume'`, derived from the authored rule family and controlling how
  `LinkedRE::or` matches
- Lifecycle blocks: `preamble` (icode), `lxcode` (loop exit / no-match), `lscode` (loop start / after match), `lecode` (loop end / before collection), `ecode` (end / exhaustion), `excode` (REP exhaustion fallback), `itcode` (REP per-iteration collection)
- Dispatch refs: `acodes_ref` (array of action-code strings), `bcodes_ref` (hash of call-name to bcode string), `bcalls_ref` (ordered list of bcode call names)
- Repetition bounds (REP variants only): `rep_min`, `rep_max`
- Sequence count (AND_ACODE_SEQ only): `acode_count`
- Optional: `and_icode` (per-regex I-block, for AND rules with a regex match), `REs` (regex array, for AND_BCODE with match)

### Ten variant builders

Each `_build_*_variant` function takes a normalized argument hash (label, derived cursor policy, lifecycle code strings, dispatch refs, node type, and optional repetition bounds) and returns either a HandlerIR hashref or `undef` if preconditions are not met (e.g., no acodes present for an acode variant).

| Builder | Returns | When used |
|---|---|---|
| `_build_default_handler_variant` | `default` | Base case: acodes present |
| `_build_and_bcode_variant` / `_build_and_bcode_sequence_body` | `and_bcode` | AND rules with bcodes |
| `_build_and_single_acode_variant` | `and_single_acode` | AND rules with single regex + acodes or I-block |
| `_build_and_acode_variant` / `_build_and_acode_sequence_body` | `and_acode_seq` | AND with multiple dependencies, or qualifying sparse local structural slots even with one acode |
| `_build_or_bcode_variant` / `_build_or_bcode_choice_body` | `or_bcode` | OR rules with bcodes |
| `_build_or_acode_variant` | `or_acode` | OR rules with acodes |
| `_build_rep_bcode_variant` | `rep_bcode` | REP rules (or default with bcodes), inner OR_BCODE |
| `_build_rep_and_bcode_variant` | `rep_and_bcode` | REP_AND rules with bcodes, inner AND_BCODE |
| `_build_rep_and_acode_variant` | `rep_and_acode` | REP_AND rules with acodes, inner AND_ACODE |
| `_build_rep_acode_variant` | `rep_acode` | REP rules with acodes, LinkedRE::or + acode dispatch |

Repetition bounds are resolved by `_resolve_rep_bounds`, which maps node types (`REP_PLUS` → `[1, 10^9]`, `REP_STAR` → `[0, 10^9]`, `REP_OPT` → `[0, 1]`, `REP_OR_PLUS` → `[1, 10^9]`) or accepts explicit `rep_min` / `rep_max` overrides.

### Backend dispatch

`_emit_handler($ir, %opts)` dispatches by backend name through the `%BACKEND_EMITTERS` hash. The default backend is `perl`.

**Perl backend** (`_emit_handler_perl`). Dispatches on `kind` to one of ten template functions (`_emit_default_handler`, `_emit_and_bcode_handler`, etc.). Each template assembles a Perl source string from HandlerIR fields using helper functions:

- `_linkedre_or_expr` — builds the `LinkedRE::or(...)` call expression from label and derived cursor policy
- `_build_acodes_dispatch_block` — builds the `if/elsif` chain over `$$minfo{index}` values
- `_build_bcodes_dispatch_block` — builds the `if/elsif` chain over `$call` values
- `_build_lmatch_extraction` — emits the common `$LMATCH`, `@LMATCH_LIST`, `%LMATCH_HASH`, `$LINDEX`, `$LSPOS` extraction block

REP variants (rep_bcode, rep_and_bcode, rep_and_acode) compose inner handlers as anonymous coderefs (`$or_code`, `$and_code`) with progress-detection guards that check whether `pos($$STRING)` advanced between iterations.

Generated Perl templates also route branch decisions through `LinkedSpec::Trace::trace_generated_handler_branch(...)`.
The emitted preamble loads `LinkedSpec::Trace` itself, so plain `Execute` works
in a fresh Perl process without the caller preloading tracing. `ExecuteWithTrace`
additionally accepts trace configuration; both routes use the same handlers.
At `debug` trace level, non-repetition templates report match/no-match, acode/bcode dispatch, AND sequence, `LX`,
and child-result decisions. Repetition templates report loop entry, per-iteration success/failure, min-satisfied
stops, max-bound continuation/cutoff, and the bcode REP zero-progress cutoff. These trace calls return the original
branch boolean, so tracing should not change parser behavior.

**JSON diagnostic backend** (`_emit_handler_json`). Uses `JSON::PP` (Perl core since 5.14) with canonical key ordering and pretty printing. It strips `undef` and empty values, producing a clean serialized HandlerIR document. The backend is selected by setting the `$BACKEND` package variable in `SpecEntry.pm` (line 19) to `'json'`, or by passing `backend => 'json'` to `_build_handler_variants`.

### The and_icode mechanism

For AND rules that combine a regex match with per-regex I-block code, `HandlerVariantEmitter` supports an `and_icode` field on the HandlerIR. When present:

1. The emitter injects an `IMATCH ← LMATCH` bridge so I-block code can read regex captures through `$IMATCH`, `@IMATCH_LIST`, `%IMATCH_HASH`, `$IINDEX`, and `$IPOS`.
2. `return` statements in the I-block code are rewritten to `$label =` assignments, so the handler collects the result in `@collect` instead of exiting early.
3. The collected value is pushed onto `@collect` after the I-block code runs.

The Perl compiler uses this mechanism in `and_single_acode` and `and_acode_seq`
to avoid `MIXED_ACTIONS`. For blind AND, `SpecEntry` builds `and_bcode` from the
authored child calls and the rule lifecycle. Entry starts the child-call sequence
at the current cursor. The low-level `and_bcode` emitter can render a regex
section when its HandlerIR explicitly supplies one. Its I-block uses the
same literal-safe return capture as the regex-slot handlers.

The single-action AND and repeated-action templates keep the result slot within the
handler invocation. When an authored working variable has the rule's name, capture
uses a separate slot. In that case each repeated iteration starts with an empty
capture slot. Effects-only actions use the rule-variable fallback. A filled capture
slot holds the returned value, including null.

Single-slot and ordered AND I-blocks, and repeated edge actions, capture executable
`return` tokens in the enclosing action. A capture supplies the value for the handler's
collection and execution continues through the remaining action and lifecycle code.
Quoted text, patterns, identifiers, comments, and returns within a nested Perl subroutine
retain their original spelling or scope.

### Full compilation flow

```
RuleIR
  → EmitContext (normalized lifecycle/action material)
  → SpecEntry::_build_handler_variants
  → HandlerVariantEmitter::_build_*_variant  (produces HandlerIR)
  → HandlerVariantEmitter::_emit_handler      (backend dispatch)
  → _emit_handler_perl                        (Perl source string)
    or _emit_handler_json                     (JSON diagnostic output)
```
