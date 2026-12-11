# Rule Modes and Cursor Policy

LinkedSpec rule execution has two related axes:

- the rule mode, which is written on the rule label and controls how that rule composes its body,
- the cursor policy derived from that rule family, which controls whether matching may seek forward or must consume
  contiguously.

Keep composition and cursor discipline conceptually separate even though one authored family now determines both.
A label such as `Item:AND` says "compose this body as an ordered sequence" and gives that rule the `consume` policy.
A default/OR-family label composes choices or repetition and gives that rule the `seek` policy.

> **Current implementation:** ADR `0044` is implemented and admitted across Perl, Rust, Dart, Julia, PUC Lua,
> and LuaJIT. Default/OR families intrinsically seek; AND families intrinsically consume; every child derives its
> own policy at entry. Bare declared-rule members normalize to blind ownership in AND and action ownership in
> OR/default, while explicit `->` / `=>` remain legal cross-family exceptions. Public `parse_mode` / `parseMode`
> options and `--parse-mode` are removed with targeted diagnostics. Descriptors publish
> `linkedspec-rule-local-cursor-v1` plus derived per-rule facts, and generated source v2 derives policy from its
> ordered label/family plan. The recurring gate composes all six runtime legs, selected 5x2x5 primary cases, and
> support ledgers. Public no-drift closes the executable ledger at 82 migration files, 8 complete / 0 pending,
> and 60 rejected mutations. ADR `0048` now accepts per-hit action-result collection for explicit repetition
> (`*`, `+`, `?`, `OR`, `OR+`, and bounded `OR`) while preserving scalar `|`. Perl, Rust, Dart, Julia, PUC Lua,
> and LuaJIT implement that rule. The executable neutral contract plus ten-role Perl and byte-identical 15-role
> Rust/Dart/Julia/Lua admissions now compose through one recurring gate. Repeated-action rollout is closed at
> 8 complete / 0 pending with 54 rejected mutations. Run
> `tools/check_repeated_action_result_five_backend.sh` for the exact proof.

## Rule targets and regex slots

An action edge such as `-> Middle` selects a declared regex slot on `Middle`.
A blind edge such as `=> Middle` calls the declared rule itself, so `Middle`
may coordinate other rules without having regexes of its own. Bare targets in
AND mode are blind; bare targets in the default mode select action slots.
Entry markers do not change these rules. Blind indexes and indexed bare AND
targets remain invalid.

In Dart, Julia and Perl, a positive entry selector controls the first repeated choice
attempt when the caller enters the target with `call`. This also applies when
the target uses `@capture_gaps`.

```spec
Top::|
 -> Child[1] { return(call(Child)) }
Child:OR
 /a/
 /b/
 -> Child[0] { return("edge") }
 E { return("exit") }
```

On `bb`, the caller consumes the first `b` and `Child` selects its slot 1
for the second `b`. The rule returns `"exit"` at cursor 2. Later attempts
use the child's ordinary choice matcher. On `bbba`, `Child` selects slot 1
at cursor 2 and its action slot 0 at cursor 4 before returning `"exit"`.
The named form `Child[second]` works the same way if the second pattern is
declared as `second=/b/`. In Perl, a selected slot with no outgoing action
still counts as a match and adds no action value to the repeated result.
Perl's semantic index links that structural event to the matched regex, with
an unknown action value shape. A zero maximum skips the child matcher, and
the Perl, Dart and Julia semantic indexes reject a child slot event for that bound.
Regenerate standalone Perl parsers to apply the selector repair.

Dart's native, restored, plan and emitted controls execute no-regex direct
calls and AND blind literal returns. Blind `.push` now
calls its enclosing parent on the13 recorded single-pass/repeated routes. Conventional arrays
are fresh per invocation. Three qualified coordinator examples still collect an
extra empty nonconsuming iteration; ordinary cutoff/lifecycle authority remains
under review. A pure-code blind child can contain only lifecycle code, with no regex
or dependencies. Dart retains its call reference without creating a regex slot.
Portable blind-parent `LX` phase authority remains separately tracked.

A pure-code child can return a value without consuming input. This one-shot
AND example returns `["C",0]` on `x`:

```text
Top::AND
 => Child { return(array(retv,cursor_pos())) }
Child:
 I { return("C") }
```

The same attached return works with a bare AND target or a pipe parent.
`entry_slot()` inside this child is null because the call does not manufacture
a regex slot. A mixed blind sequence can call a pure-code child and a regex
child; both remain call dependencies, while only the latter supplies a regex.
Action targets still require real slots. These one-shot examples do not depend
on the ordinary repetition policy currently under review.

Julia also compiles the pure-code examples above. The recorded native,
restored, plan and emitted routes preserve `entry_slot()` as null, call both
children in the mixed sequence and retain only real regexes in the dependency
map. Referenced AND literal-return and direct-call examples pass too. Blind
fluent `.push` now calls its enclosing parent on the recorded13 Julia routes.
Conventional rule arrays are now fresh per Julia invocation. Three
coordinator examples still collect a final empty nonconsuming iteration;
ordinary progress and lifecycle authority remains under review. This compiler support does not establish
complete repeated coordinator or lifecycle parity.

Blind fluent `.push` calls the enclosing parent after its child. For example,
this pipe rule returns `["TAIL"]` on `x` on the recorded Perl/Rust/Dart/Julia
routes:

```text
Top::|
 I { if(gt(cursor_pos(),0)) { return("TAIL"); } }
 => Value.push.return(copy(Top))
Value:AND
 /x/ -> Value[0] { return("X") }
```

`Value` first consumes `x`. The fluent push then invokes `Top`, whose initializer
returns `"TAIL"`, and appends that result. A parent result of zero, false, null
or an Array retains its kind; an Array is appended as one nested value.
`.push(out)` selects the output binding. A default repeated parent collects
the explicit iteration result, so the equivalent default example returns
`[["TAIL"]]`. Existing emitted Julia modules reuse the runtime repair.

The installed PUC Lua5.5 and LuaJIT routes also compile and execute these
pure-code examples, preserving null `entry_slot()` and complete call references
without invented regex slots. Direct and AND literal-return coordinator controls
pass. Three default coordinators still collect a final empty ordinary iteration,
as in Dart and Julia; ordinary progress/lifecycle authority remains under review.
This bounded compiler support does not establish Lua5.4 or full backend parity.

Standalone Perl source for single-action AND and OR action rules now loads without
duplicate match-register declarations on the recorded controls, including zero-width and
Unicode matches, per-regex initializers and callback arguments. Regenerate older
emitted modules to remove those loading warnings; their behavior, public metadata
and generated-source format remain valid. The entry/local composition control
also loads without warnings after the OR action repair. Default and repeated
regex-control emissions remain unchanged.

Blind Perl scalar declarations also have one owner. For example:

~~~text
Top::AND
 => Child.return()
Child:
 I { return("CHILD") }
~~~

On x, this returns an empty Array at cursor0. Regenerated standalone source
now loads without the duplicate parent-scalar warning. General and scoped
return values keep their existing kinds and meanings; explicit-target push
is preserved too. Nested repeated blind calls retain their own scalar locals.
Public metadata, diagnostic JSON and source format remain unchanged.

## Current rule-label surface

A rule label is one or more Unicode 17.0.0 `XID_Continue` characters. The class is the same at the first and later
positions, so the historical ASCII forms—including `1Rule` and `_`—remain valid while names such as `Töp`,
`Δelta`, and `變體` are also valid. Punctuation such as `-`, `/`, and `:` is not part of a label.

Headers begin at a physical line boundary. Bare action and blind-call references own their complete physical line,
so an invalid token is not accepted by truncating its longest valid prefix:

```text
Top-Rule::     # not a header named Rule
 -> Top-Rule   # not an action targeting Top
 => Top😀      # not a blind call targeting Top
```

Use block or fluent edge syntax when more syntax belongs on the same line. A newline ends a label token; for
example, `-> Top` followed by a line containing `Rule` denotes two separate physical-line forms.

Labels are exact, case-sensitive, and normalization-sensitive. LinkedSpec does not normalize or fold them:

```text
Töp:          # precomposed ö
Töp:          # o followed by U+0308
töp:          # lowercase t
```

Those are three distinct declarations and selectors. Files are decoded as strict UTF-8 before label parsing.
The pinned class comes from Unicode data shipped in this repository, so it does not change with the host regex
engine or toolchain. ADR `0051` and the [formal grammar §2.1](../appendix/formal-grammar.md#21-rule-labels) are the
normative references.

Perl runtime invocation and recursive-observation callee guards use that same
pinned class. For example, this root consumes `x` and returns `"OK"`:

```text
Ω::|
 /x/ -> Ω[0] { return("OK") }
```

The recorded Perl native and emitted routes also execute `Töp`, `Töp` and
`töp` as blind and direct-call targets. Existing emitted modules need the
updated runtime; these guards require no source regeneration. Static Unicode
operands inside `recognize_once` and `observe_recognition` use the same pinned
rule-label class through scanning, lowering and execution. This does not change the ASCII grammar of
transaction tokens, result bindings or observation target variables.

Static operands remain unevaluated rule references. `call( Ω )` is valid when
`Ω` is declared; `call("Ω")`, computed names, extra arguments and undeclared
rules remain invalid in recognition and observation.

For example, this recursive observation consumes `x` and returns `["OK","Ω"]`:

```text
Top::
 I {
  value = observe_recognition(observation, call(Ω))
  return(array(value, observation["rule_label"]))
 }
Ω:AND
 /x/ -> Ω[0] { return("OK") }
```

This transaction consumes `cd` and returns `"OK"`:

```text
Top::
 I {
  tx = recognition_checkpoint()
  matched = recognize_once(tx, call(Ω))
  payload = recognition_commit(tx)
  return(payload)
 }
Ω:AND
 /c/ -> Payload { return("OK") }
Payload:AND
 /d/
```

Unicode rule identity does not turn the transaction token `tx`, result variables
or the observation target into Unicode variable names. The selected native,
emitted and fresh-process controls also preserve precomposed, decomposed and
case-distinct labels as authored.

A rule label is followed by a colon form. The ordinary form uses one colon:

```text
Item:
```

The entry-style form commonly used for top-level examples uses two colons:

```text
Top::
```

For stream-of-records examples, this book often uses `::` as a no-regex entry or dispatcher wrapper and puts regex-carrying rules behind it with the ordinary single-colon form:

```text
Top::
Item:AND
```

Here `Top::` is the no-regex entry wrapper, and `Item:AND` is the regex-carrying ordered sequence. A no-regex entry or dispatcher can still carry a mode suffix when it composes child parser calls, as shown later in this chapter.

Mechanically, `::` is an authored **default-entry marker**. Without an explicit selector, the first marked rule is entered; a selector may enter any declared rule instead. The Perl reference engine treats a marked rule as an ordinary rule at runtime (see [.spec Files and Rule Paragraphs](spec-files-and-rule-paragraphs.md#default-entry-markers-are-ordinary-rules)). After entry selection, `::` and `:` have the same rule feature surface: either form can carry regex slots, rule modes, action or blind-call edges, lifecycle blocks, and recursion. Recursion through any rule — including the entry rule — must consume input before it recurses; a non-progressing (no-consume) cycle is cut so the parser terminates (see the [formal grammar §5.4](../appendix/formal-grammar.md)).

Entry selection is separate from cursor policy. An explicit selector such as `--top-rule`
wins over authored `::` markers and may name any declared rule. Otherwise the first marker,
then the first authored rule, wins. Perl, Rust, Dart, and Julia library/primary routes implement all three
branches and are admitted; Lua implements and admits the same selection on both ABIs. Cross-backend root-selection
parity is closed, and `bash tools/check_root_rule_selection_five_backend.sh` is its recurring gate. See [`.spec`
Files and Rule Paragraphs](spec-files-and-rule-paragraphs.md#entry-selection-precedence-and-current-rollout).
Cross-backend root-selection parity is closed.

The current public suffix surface is intentionally small and exact:

- `Rule:` is the historical baseline repeated-alternative rule shape.
- `Rule::` is a default-entry marker; its body supports the same modes and regex slots as `Rule:`.
- `Rule:&` is ordered sequence.
- `Rule:AND` is the worded ordered-sequence spelling.
- `Rule:AND+` is open-ended repeated ordered sequence with an implicit lower bound of one.
- `Rule:AND{N}` is exact bounded repeated ordered sequence.
- `Rule:AND{N,M}` is ranged bounded repeated ordered sequence.
- `Rule:AND{N,}` is repeated ordered sequence with a lower bound and no DSL-level upper bound.
- `Rule:AND{,M}` is repeated ordered sequence with an implicit lower bound of zero and an upper bound.
- `Rule:|` is single-choice dispatch.
- `Rule:+` is compact one-or-more repeated choice.
- `Rule:*` is compact zero-or-more repeated choice.
- `Rule:?` is compact zero-or-one repeated choice.
- `Rule:OR` is explicit open-ended repeated choice with an implicit lower bound of one.
- `Rule:OR+` is the explicit shorthand spelling for the same open-ended repeated-choice family.
- `Rule:OR{N}` is exact bounded repeated choice.
- `Rule:OR{N,M}` is ranged bounded repeated choice.
- `Rule:OR{N,}` is repeated choice with a lower bound and no DSL-level upper bound.
- `Rule:OR{,M}` is repeated choice with an implicit lower bound of zero and an upper bound.

Use exact spellings. `AND`, `AND+`, `AND{...}`, `OR`, `OR+`, and `OR{...}` are not fuzzy prefixes. A misspelling such as `ANDX` should fail validation rather than accidentally compiling as `AND`.

## Choice, sequence, and repetition

Most rule-mode confusion disappears if you distinguish three concepts.

Choice asks which alternative fits. With regex/action-edge rules, the alternatives are the rule's own regex slots. With blind-call rules, the alternatives are child parser calls such as `=> Header` or `=> Body`.

Sequence asks whether all configured parts fit in order. A sequence rule is not trying to pick only one part; it expects each required part to participate.

Repetition asks how many complete iterations are accepted. For repeated choice, each iteration chooses one successful alternative. For repeated sequence, each iteration repeats the whole ordered sequence as a group. Bounds such as `{2,4}` count complete iterations, not individual regex tokens in isolation.

That distinction is why `Pair:AND{2}` means "match the whole `Pair` sequence exactly twice", while `Token:OR{2}` means "collect exactly two repeated choice hits."

## Baseline repeated alternative rules

Bare single-colon rules keep LinkedSpec's historical repeated-alternative extraction model:

```text
TokenStream:
 /[A-Za-z_]\w*/ -> TokenStream
 /"(?:[^"\\]|\\.)*"/ -> TokenStream
 /'(?:[^'\\]|\\.)*'/ -> TokenStream
```

For authoring purposes, read bare `Rule:` as the historical member of the same repeated-choice family as:

```text
Rule:OR
Rule:OR+
Rule:OR{1,}
```

That is a conceptual authoring model, not a promise that every low-level emitted handler path is textually identical. The important practical point is that bare `Rule:` is not a single-choice wrapper and is not an implicit ordered sequence. If you want those meanings, say them explicitly.

For a top-level stream parser, wrap a regex-bearing baseline matcher with a no-regex entry rule:

```text
Top::
 -> Token .push
LX { return(copy(Top)) }

Token:
 /[A-Za-z_]\w*/ I.return(entry_text())
 /"[^"]*"/ I.return(entry_text())
 /'[^']*'/ I.return(entry_text())
```

Use bare labels when reading older specs or when the historical repeated-choice style is already clear in local context. Prefer explicit `OR`, `OR+`, or `OR{...}` when teaching, documenting, or writing a new spec whose repetition intent should be obvious from the label.

## Ordered sequence: `:&` and `:AND`

`:&` means ordered sequence:

```text
Pair:&
 /[A-Za-z_]\w*/ -> Pair[0]
 /\s*=\s*/
 /[^,\n]+/ -> Pair[2]
```

The rule succeeds when the parts fit in order. In this sketch the name must appear first, the equals sign second, and the value third.

`:AND` is the worded spelling for the same ordered-sequence contract:

```text
Pair:AND
 /[A-Za-z_]\w*/ -> Pair[0]
 /\s*=\s*/
 /[^,\n]+/ -> Pair[2]
```

Use `:AND` when readability matters more than compactness. It is especially useful in public examples, wrapper rules, and specs where a reader should not have to remember that `&` means ordered sequence.

A helper-style action can still shape the final result in the usual way. Because this
single-colon `Pair:AND` rule owns its regex slots, post-match edge actions read each
slot's match with the `match_*` family:

```text
Pair:AND
 I { pair = {} }
 /([A-Za-z_]\w*)\s*=\s*/ -> Pair[0] {
   set(pair, set_key(pair, "name", match_group(0)));
 }
 /([^,\n]+)/ -> Pair[1] {
   return(set_key(pair, "value", match_group(0)));
 }
```

Embed this matcher behind a no-regex `Top::` wrapper when it is part of a stream parser.
The rule mode controls the ordered matching; the action code controls what value the rule
returns.

Actions may be sparse; structural matching is not. For valid increasing same-owner sparse references, every authored regex in an
`AND` rule remains a required, consuming slot even when that slot has no `->`
edge. The handler walks all slots in order and runs code only at the authored
action indices; an explicit action return still exits the current handler before later slots:

```text
CaptureSpan:AND
 /A/   -> CaptureSpan[0] { start_capture_slice() }
 /xxB/
 /C/   -> CaptureSpan[2] { return(capture_slice()) }
```

On `AxxBC`, the middle `/xxB/` is consumed even though it has no action; the
final action sees the span between the first and last action sites. Omitting an
edge means "no code for this slot," not "remove this slot from the sequence." Incoming entry matching belongs to the caller and does not silently skip the child's first structural slot. Cross-rule or reordered dependency sequences retain compiled order.
The same structural rule applies inside each `AND+` or `AND{...}` iteration. Rust now supports increasing sparse slots and edge-only reordered, cross-rule and duplicate dependency steps: for example, references `[1], [0]` consume in that order, while `[0], [0]` require two matches and execute one action each. Compact `&` follows the ordered algorithm too. Parent-owned and mixed pattern forms retain their existing catalog behavior. Rebuild generated Rust applications with the updated runtime; their source and plans remain valid. An indexed caller consumes its entry first: selecting child `[1]` on `catHcat` consumes the first `cat`, then an AND child with `/H/`, `/cat/` consumes its full sequence and keeps entry `cat` distinct from local matches `H` then `cat`. Default/OR indexed selection retains its existing priority. Perl, Rust, Dart and Julia repeated AND action groups now distinguish acceptance from their action result: two accepted groups returning `0`, `false`, empty String or null produce two values of that same kind, while a real miss below the minimum returns null. An early action return skips remaining slots in that group and still counts the accepted group once; a complete group without an explicit return contributes `[]`. Custom IT replaces the default collection step; its explicit return keeps whole-rule authority. Regenerate older standalone Perl parsers to install this fix. Rust ordinary minimum misses and implicit blind choice/group collections are now targeted-checked on native/restored/generated-plan routes; broader lifecycle attribution and admission remain tracked. Dart now supports the same structural/dependency distinction: reordered references keep authored order, duplicate references require separate matches and execute one action each, and cross-rule references use the target slot while preserving captures and logical observation identity. Local sparse, incoming/indexed, parent-anchored and mixed forms retain their existing structural behavior. Rebuild Dart applications with the updated runtime; generated source and plans remain valid. Dart repeated AND groups now follow the result rules above: `AND{2}` returning null yields `[null, null]` after two accepted groups; below-minimum groups return null with a failed match, retaining consumed input. A returned Array remains one nested group value. Dart ordinary regex and blind repetition minima now return null with a failed match when too few iterations succeed. Consumed input remains consumed: requiring two `a` hits from input `a` misses at cursor 1; a caller can continue from there. Successful rules may also return null, so use the match status to distinguish acceptance. Real helper and recognition errors retain their diagnostics. Dart implicit blind choice now retains flat child values, and repeated blind AND retains complete nested groups: children returning `A`, then `B` give `[[A, B], [A, B]]` after two groups. A partial final group adds no value while keeping consumed input. Custom IT replaces the default append. Default blind rules with no hit retain null; explicit zero-min repetition returns `[]`. These repairs preserve existing bounds and iteration. Perl now exposes the latest child result through `retv` before attached blind code and IT; regenerate existing standalone Perl parsers to install this fix, retaining the same DSL and v2 metadata. Dart repeated blind block/fluent post-call returns now complete one choice/Default iteration or one AND group, retaining bounds and progress checks. A nonconsuming returned iteration is discarded before counting; recognition rejects it with the existing typed progress diagnostic. Plain and lifecycle returns retain whole-rule authority. Perl repeated blind post-call results now keep acceptance separate from `0`, false, empty String and null payloads: two accepted iterations preserve two values of the same kind, with real misses still enforcing the minimum. Regenerate older standalone sources to install this fix. Perl completed repeated blind parents now publish accepted status independently of null payloads and a final partial child miss. Failed repeated blind observations report failure with no accepted exit; pure coordinators remain accepted on normal return without an invented match span. Use the updated runtime and regenerate existing standalone Perl sources. Dart accepted null action and lifecycle returns now preserve match status independently of payload. For example, an accepted `AND /a/` action returning null still matches at cursor 1; completed blind `OR{2}` followed by `EX {return(undef)}` commits null with recognized status true. Early null I/LS and genuine minimum/no-hit failures remain unmatched. Non-null whole-rule returns and legal early LE exits keep their existing authority. Use the updated Dart runtime with the same generated source/plans. Dart observation also accepts a pure coordinator that returns normally with null, including an implicit return: its accepted exit is the current cursor and selected match stays null. This observation does not change the coordinator’s ordinary parser match flag. A rule with regex, action or blind matching structure still needs an accepted match; failed minima and real errors retain their outcomes. Julia now supports authored reversed, duplicate and cross-rule AND steps: `[1], [0]` matches in that order, and `[0], [0]` consumes two hits with one action per occurrence. Increasing local sparse actions still require every structural regex, including edgeless delimiters; parent, mixed, entry and boundary catalogs remain complete. Logical target/index and captures follow the selected dependency. Julia repeated AND now follows the group rules above: two accepted groups returning null produce `[null, null]`, while an AND-action minimum miss returns null with a failed status and keeps consumed input. Early returns finish one group, a returned Array stays one group value, and custom IT replaces default append. Lifecycle returns retain whole-rule authority. Julia noncollecting regex and blind minimum misses now also return null with failed status and retain consumed input: requiring two `a` hits from input `a` misses at cursor 1, allowing a caller to continue. Explicit LX returns keep their authority, and real helper/progress errors still propagate. The ordinary Julia and Lua unknown-helper fallbacks currently lack a diagnostic code; reconciliation and repair are tracked before admission. Julia implicit blind choice now retains flat child values, and repeated blind AND retains complete nested groups: children returning `A`, then `B` give `[[A, B], [A, B]]` after two groups. Partial final groups add no value and keep consumed input; custom IT replaces default append. Default no-hit stays null, explicit zero-min gives `[]`, and plain AND/one-shot behavior remains. Julia repeated blind block/fluent post-call returns now finish one iteration or early-return AND group, including Default: two consuming returns of `[C, cursor_pos()]` produce `[[C, 1], [C, 2]]`. Null and zero returned payloads still count accepted consuming iterations. A nonconsuming returned iteration is discarded before ordinary minimum counting and rejected by existing typed progress during recognition. Plain and lifecycle returns keep whole-rule authority. Julia selected and completed null returns now preserve accepted match status independently of payload: an accepted `/a/` action returning null matches at cursor 1, and completed blind iterations followed by EX/E/IT null returns retain their accepted context. Matched-null observations keep the selected span and accepted exit. Early null I/LS, true misses, no-hit/zero-min and under-minimum LX remain unaccepted; non-null whole-rule returns retain their authority. Julia observation now also accepts a coordinator that returns normally with null and has no regex, action or blind matching structure: accepted exit is the current cursor, selected match stays null, and invocation lineage is preserved. This does not change its ordinary parser match flag. Actual matcher/minimum failures and aborted or rejected execution retain their outcomes. The bounded Julia structural/repetition/nullable repairs are targeted-checked; safe Lua intake and full portable admission remain separate. Julia now rejects accepted nonconsuming repetitions inside `recognize_once` with `recognition_zero_progress_repetition`, including bounded and blind forms, before IT or maximum-count exits can hide the failure. Ordinary zero-width parsing, one-shot recognition and early whole-rule LE returns keep their existing behavior. Use the updated Julia runtime; generated source and plans remain valid. The bounded Julia repairs are targeted-checked. Independent safe Lua intake on installed PUC Lua 5.5 and LuaJIT confirms gaps in reordered/duplicate/cross-rule steps, repeated AND group values, ordinary minimum misses, implicit blind collections and recognition progress. Lua now rejects accepted nonconsuming repetitions inside `recognize_once` with `recognition_zero_progress_repetition`, including bounded, AND, blind and IT/max-exit paths. The diagnostic identifies the failing rule and runtime phase; trace records the caller origin and start/end offsets. Ordinary zero-width parsing, one-shot recognition and legal whole-rule LE returns keep their behavior. The remaining bounded Lua repairs are scheduled before portable admission. Lua now executes reversed, duplicate and cross-rule AND references in authored occurrence order: `[1], [0]` consumes in that order, and `[0], [0]` needs two hits with one action each. Increasing local sparse references continue to consume every structural regex, including edgeless delimiters. Trace and semantic events report the selected logical target/index and position; full entry and boundary catalogs remain available. Lua repeated AND now retains one copied value for each accepted group: two groups returning null give `[null, null]`, a returned Array stays one nested group value, and complete nonreturning action groups add `[]`. Partial groups append nothing and retain consumed input; custom IT replaces default append. Early action return completes one group, lifecycle return keeps whole-rule authority, and AND-action minimum misses return failed null. Early and normal groups use the same recognition progress check. Lua ordinary no-action regex and blind minimum misses now also return failed null after LX, retaining consumed input: two required `a` hits on input `a` miss at cursor 1, and a caller can continue from there. Explicit LX returns keep their authority; real helper and progress errors still propagate. Lua implicit repeated blind choice now retains flat child values, and complete repeated blind AND groups stay nested; partial groups add no value and retain consumed input, custom IT replaces default append, and plain AND stays flat. Default blind native and generated execution now both use repeated choice and retain flat values. Regenerate older emitted Lua modules for Default blind rules: the corrected runtime rejects their stale AND family with `generated_plan_family_mismatch` before execution. The contract remains v2/format 2. Lua repeated blind block and fluent post-call returns now finish one accepted iteration or early AND group, including Default. For example, two consuming `return(["C", cursor_pos()])` calls contribute `[["C", 1], ["C", 2]]`; null and zero payloads still count accepted consuming iterations. A returned Array stays one value and replaces implicit child collection. Ordinary nonconsuming returned iterations are discarded before minimum counting; recognized nonprogress raises `recognition_zero_progress_repetition` before count or IT can hide it. Plain and lifecycle returns keep whole-rule authority, and latest-child `retv` stays available. Broader lifecycle placement conformance remains tracked before full admission. Lua preserves a selected null action as matched. Lua now accepts a null return only when its owning action, child, or lifecycle context completed successfully. For example, a selected `/a/` action returning null still matches at offset 1, while an initial `I { return(undef); }` has no accepted match. A pure coordinator completing normally with implicit or explicit null remains an accepted observation, independently of its ordinary parser match flag; it creates no selected span. Actual matcher misses and errors retain their failure status. Blind-parent LE remains a compatibility caveat: current Perl runs it in a plain AND shape but omits it in a repeated blind shape; Lua omits it in both. The portable blind-phase contract is under explicit reconciliation before admission. Do not rely on these shapes for portable LE effects or infer hook execution from a null result. Declared Lua 5.4 conformance and unsafe-pattern error handling remain separate work. `@capture_gaps` remains intentionally ineligible on AND rules. Consecutive Perl zero-width slots retain a separately owned matching/progress gap. Repeated Perl ordered handlers run LS before each group attempt and LE after each matched slot whose action falls through. If an
edge-less separator should contribute to a captured value directly, fold it
into an action-owning regex or use the explicit capture-boundary helpers.

Regex text does not define slot identity. Two ordered slots may deliberately use
the same pattern:

```text
Top::AND
 /a/ -> Top[0] { set(first_seen, true) }
 /a/ -> Top[1] { return("ordered-ok") }
```

On input `aa`, the first step matches `Top[0]` and the second matches `Top[1]`.
The second action is not mistaken for the first merely because both patterns are
`/a/`. Each action edge selects a structural `{target rule, regex index}` slot,
and a repeated `AND{...}` rule restarts that ordered slot sequence on every
iteration.

Choice is intentionally different. When two eligible choice slots match at the
same earliest position, the first authored slot wins. This is stable source
priority, not an attempt to recover identity from pattern text. A genuine
single-choice `::|` rule therefore returns the first authored equal-start
alternative. The contract is `linkedspec-duplicate-regex-slot-identity-v1`;
Perl, Rust, Dart, Julia, PUC Lua, and LuaJIT implement and admit it. Rollout is
closed at 7 complete / 0 pending. Explicit repeated `::OR` is a different family;
ADR `0048` makes its action-edge results a per-hit collection. The recurring six-runtime/five-command proof is
complete. Repeated-action rollout is closed at 8 complete / 0 pending through
`tools/check_repeated_action_result_five_backend.sh`.

Perl preserves the declared slot number when a choice uses only some of its
patterns as action targets.

```spec
Top::|
 /a/
 second=/b/
 -> Top[second] { return("selected") }
```

On `b`, both the loaded and standalone parsers return `"selected"` and report
slot 1 in the selection event. Regenerate standalone Perl parsers to update
their slot records for sparse choices.

## Single choice: `:|`

`:|` means one successful choice among the configured alternatives:

```text
Atom::|
 => QuotedString
 => IntegerLiteral
 => BareIdentifier
```

This is the clearest spelling for wrapper rules whose job is to try child parsers and keep the first one that succeeds.

The same single-choice shape can be used with regex slots:

```text
Literal:|
 /"(?:[^"\\]|\\.)*"/ -> QuotedString
 /\d+/ -> IntegerLiteral
 /[A-Za-z_]\w*/ -> BareIdentifier
```

Use `:|` when exactly one alternative should provide the rule's result. Do not use `:|` when the rule should keep collecting repeated alternatives; use the repeated-choice family for that.

For action edges, a selected `return(value)` in a pipe rule is the direct scalar
rule value. It is not wrapped in a one-element collection.

An incoming positive selector also controls the body match of a Perl single
choice. The child tries that slot from its current cursor.

```spec
Top::|
 -> Child[second] { return(call(Child)) }
Child:|
 /a/
 second=/b/
 -> Child[0] { return("other") }
 E { return(["done", cursor_pos()]) }
```

On `bab`, `Child` selects slot 1 and `E` returns `["done", 3]`. On `ba`,
the requested slot misses. `E` returns `["done", 1]`, with only the caller's
slot in the observed events. A configured `LX` can still return its own value
on a miss. Ordinary choices retain their existing `LX` fallthrough behavior.
Regenerate standalone Perl parsers to apply the selector repair.

## Compact repetition: `:+`, `:*`, and `:?`

`:+` is compact one-or-more repeated choice:

```text
NameRun:+
 /[A-Za-z_]\w*/ -> NameRun
```

It requires at least one successful iteration. If the first iteration cannot match, the rule fails.

`:*` is compact zero-or-more repeated choice:

```text
Whitespace:*
 /\s+/ -> Whitespace
 /#.*(?:\n|$)/ -> Whitespace
```

It can succeed with an empty collection. That is useful for ignorable material, but be careful when composing optional repetition inside another repeated rule: a zero-progress success must not become an infinite loop.

`:?` is compact zero-or-one repeated choice:

```text
OptionalComment:?
 /#.*$/ -> OptionalComment
```

It accepts no match or one match, but it does not keep collecting beyond one.

These sigils are concise and useful in established specs. For new explanatory material, the worded `OR` family is often easier to read because the label says "choice" out loud.

## Explicit repeated choice: `OR`, `OR+`, and `OR{...}`

`:OR` is explicit open-ended repeated choice with an implicit lower bound of one:

```text
TokenStream:OR
 /[A-Za-z_]\w*/ -> TokenStream
 /"(?:[^"\\]|\\.)*"/ -> TokenStream
 /'(?:[^'\\]|\\.)*'/ -> TokenStream
```

On each iteration, the rule tries the alternatives and collects one successful hit. It repeats until no configured alternative matches or until a bound stops it.

When a selected action edge explicitly returns a value, that value is the
iteration result. The default result of an explicit repetition is the flat,
ordered collection of those per-hit values:

```text
Letters::OR
 /a/ -> Letters[0] { return("A") }
 /b/ -> Letters[1] { return("B") }
```

Input `ab` has the accepted result `["A", "B"]`. Use `::|` instead when the
intended result is one scalar choice. Returned arrays remain nested as one outer
element, and an explicit null result remains one null element.

An empty action edge can consume input through its child without adding a value
to the parent's collection.

```text
Top::OR{2}
 -> Child[1]
 /n/ -> Top[0] { return(undef) }
Child:OR{1}
 /a/
 /b/
 E { return("child") }
```

On input `bbn`, the empty edge and the `/n/` edge both count toward the bound.
The parent ends at cursor 3 and returns `[null]` from the explicit
`return(undef)`. Regenerate existing standalone Perl parsers to install
this correction.

This is the accepted ADR `0048` contract and current Perl/Rust/Dart/Julia/Lua behavior.
All five backends publish bare `OR` as minimum-one repetition and generated
`rep_acode`/`rep_bcode` without a generated-source format bump. PUC Lua and LuaJIT
share the same consumer source and return `["A", "B"]` for the example above.

`:OR+` is the shorthand spelling for the same open-ended repeated-choice family:

```text
TokenStream:OR+
 /[A-Za-z_]\w*/ -> TokenStream
 /"(?:[^"\\]|\\.)*"/ -> TokenStream
 /'(?:[^'\\]|\\.)*'/ -> TokenStream
```

Use `:OR+` when you want the plus sign visible in the label. Use `:OR` when the bare word is clearer. Both have the same "at least one repeated choice hit" authoring contract as `OR{1,}`.

The same per-hit action-result rule applies to `:*`, `:+`, `:?`, `:OR+`, and
bounded `:OR{...}`. Bounds count accepted hits before shaping the result:
zero permitted hits produce `[]`, `:?` produces zero or one element, and a miss
below the minimum produces the reference null/failure result. A return from a
rule lifecycle block (`I`, `LS`, `LE`, `LX`, `IT`, `EX`, or `E`) remains a
whole-rule return and may deliberately override the default collection.

`OR{N}` requires exactly `N` successful choice iterations:

```text
HexByte:OR{2}
 /[0-9A-Fa-f]/ -> HexByte
```

On input `A`, this rule consumes one digit and falls short of its minimum.
Lua's native parse result has `matched = false`, `value = null` and a cursor
at byte 1. The generated Lua parser returns null for the same input.

`OR{N,M}` requires at least `N` and at most `M` successful choice iterations:

```text
FlagRun:OR{1,3}
 /--debug/ -> FlagRun
 /--trace/ -> FlagRun
 /--strict/ -> FlagRun
```

`OR{N,}` requires at least `N` successful choice iterations and then remains open-ended:

```text
TwoOrMoreNames:OR{2,}
 /[A-Za-z_]\w*/ -> TwoOrMoreNames
```

`OR{,M}` allows zero through `M` successful choice iterations:

```text
OptionalPrefixes:OR{,2}
 /\+/ -> OptionalPrefixes
 /-/ -> OptionalPrefixes
```

The shorthand is useful when the exact count matters:

- `OR{2}` means exactly two iterations.
- `OR{2,4}` means two, three, or four iterations.
- `OR{2,}` means two or more iterations.
- `OR{,4}` means zero, one, two, three, or four iterations.

Invalid bounds such as `OR{,}` or descending ranges such as `OR{3,2}` should be rejected. Write the count contract explicitly enough that a reader can tell what empty input, short input, and over-long input should do.

## Explicit repeated sequence: `AND+` and `AND{...}`

`:AND+` is open-ended repeated ordered sequence with an implicit lower bound of one:

```text
AssignmentStream:AND+
 /[A-Za-z_]\w*/ -> AssignmentStream[0]
 /\s*=\s*/
 /[^,\n]+/ -> AssignmentStream[2]
```

The whole ordered sequence repeats. In this example, one iteration is `name`, then `=`, then `value`. The next iteration starts over at `name`.

`AND{N}` requires exactly `N` complete sequence iterations:

```text
TwoPairs:AND{2}
 /[A-Za-z_]\w*/ -> TwoPairs[0]
 /\s*=\s*/
 /[^,\n]+/ -> TwoPairs[2]
```

`AND{N,M}` requires at least `N` and at most `M` complete sequence iterations:

```text
TwoToFourPairs:AND{2,4}
 /[A-Za-z_]\w*/ -> TwoToFourPairs[0]
 /\s*=\s*/
 /[^,\n]+/ -> TwoToFourPairs[2]
```

`AND{N,}` requires at least `N` complete sequence iterations and then remains open-ended:

```text
TwoOrMorePairs:AND{2,}
 /[A-Za-z_]\w*/ -> TwoOrMorePairs[0]
 /\s*=\s*/
 /[^,\n]+/ -> TwoOrMorePairs[2]
```

`AND{,M}` allows zero through `M` complete sequence iterations:

```text
UpToTwoPairs:AND{,2}
 /[A-Za-z_]\w*/ -> UpToTwoPairs[0]
 /\s*=\s*/
 /[^,\n]+/ -> UpToTwoPairs[2]
```

The implicit minimum of zero affects the result on an anchored miss:

```text
Top::AND{,3}
 /x/ -> Top { return("hit") }
```

On input `prefix x`, the sequence begins at the current cursor and cannot
consume `x` there. This rule returns `[]` because it permits zero iterations.
Changing the header to `Top::AND{1,3}` requires a hit and returns null on the
same input. The selected body form `Top:AND{,3}` follows the same rule.

Use the repeated `AND` family when a whole group needs to recur. Do not model a repeated ordered group as a repeated choice unless each iteration should pick only one alternative.

## Bare child members derive edge ownership

A complete child rule name may be written without an explicit edge token at the start of a physical body line.

```text
Record::AND
 Header
 Body.return("complete")

Header:
 /HEADER/

Body:
 /BODY/
```

The parent family supplies the default ownership:

- a bare member in an AND-family rule normalizes to blind ownership, like `=> Child`;
- a bare member in an OR/default-family rule normalizes to action ownership, like `-> Child`.

That default is only for bare syntax. An explicit `->` or `=>` remains legal in either family and keeps its
written ownership. A rule may not mix action and blind ownership after normalization.

Bare syntax can retain one child, an action-owned group, a shared block, or a fluent continuation:

```text
Choice::|
 Word | Number { return(child_result) }

Word:
 /[A-Za-z_][A-Za-z0-9_]*/

Number:
 /[0-9]+/
```

Grouped or indexed bare members require action ownership, so they are invalid in an AND parent unless written
explicitly with `->`. A grouped action also requires a shared block. `=> Child[0]` is invalid because a blind call
does not select a child regex slot.

In a Default rule, a numeric or named bare selector can carry an action block
or a fluent continuation. The Perl and Lua parsers resolve this example to
the second slot of `Child`.

```spec
Top::
 Child[1] { return(match_text()) } # Select the second slot.
Child:
 /a/
 second=/b/
```

Input `b` returns `"b"` and input `a` returns `null`.
`Child[second].return(match_text())` produces the same results.
Use `-> Child[second]` in Dart or Julia when selecting a named child slot.
Those two parsers currently require the explicit arrow for a named selector.

On LF and CRLF, Perl also preserves a plain bare member before `#`, such as
`Child # try the child here`. Start the member on a new line or immediately
after the header. The comment may follow the target, brackets, block, or
fluent chain. Rust, Dart, Julia, and Lua currently reject
`Child#=/example/` because it resembles an invalid regex-slot declaration.
Use a separate comment line for that spelling.

A fluent conditional accepts a block after `.if(...)`.

```spec
Top::
 Child[second].if(1) { return("marked") }
Child:
 /a/
 second=/b/
```

Input `b` returns `"marked"`. The `spec_file` comparison parser preserves the
edge's target, selector, chain, and exact block text.

```json
{"code":"{ return(\"marked\") }","fluent":".if(1)","index":"second","source_form":"bare","target":"Child","type":"bare_edge"}
```

The `code` field appears when the edge has an attached block.

When a bare edge omits selector brackets, the comparison AST uses `null` for
`index`. The `fluent` field keeps the whole call sequence and its arguments.

```spec
Top:: Child.if(1).return(match_text()).endif()
Child:
 /a/
```

```json
{"fluent":".if(1).return(match_text()).endif()","index":null,"source_form":"bare","target":"Child","type":"bare_edge"}
```

Perl and Lua also recognize a bare edge as the first member after the rule
header. This example uses a named selector and a fluent action.

```spec
Top:: Child[second].return(match_text())
Child:
 /a/
 second=/b/
```

Input `b` returns `"b"` and input `a` returns `null`. Use an explicit
edge after another member on the same line.

When inspecting a spec with the comparison grammar `spec_file`, the first
member after the header can carry nested braces. The same applies to a
physical-line member.

```spec
Top:: Child[second].return(match_text()) { if(1) { return("marked") } return(2) }
Child:
 second=/b/
```

The comparison node retains the complete source of its `code` value.

```json
{"code":"{ if(1) { return(\"marked\") } return(2) }","fluent":".return(match_text())","index":"second","source_form":"bare","target":"Child","type":"bare_edge"}
```

A lifecycle marker followed by a fluent call keeps its lifecycle meaning at
the start of a member line, with or without spaces or tabs. Labels that
begin with a marker, such as `IChild`, still name child rules.

```spec
Top::
  I.return("ready")
  IChild.return(match_text())
IChild: /x/
```

The self-hosted comparison grammar (`spec_file`) returns these two members
for `Top`.

```json
[
  {"fluent":"1","marker":"I","raw":"I.return(\"ready\")","type":"lifecycle"},
  {"fluent":".return(match_text())","index":null,"source_form":"bare","target":"IChild","type":"bare_edge"}
]
```

The same fluent rule applies to `LS`, `LE`, `LX`, `E`, `EX`, and `IT`.
Use `=> I` to explicitly call a rule named `I`. Forward-declared bare
targets resolve after the compiler has collected all rule labels.

## Blind calls follow the rule label

A blind call directly invokes another rule as a parser step:

```text
=> Header
```

That is different from an action edge:

```text
-> Header
```

The short version is:

- `-> Header` is regex-slot oriented: the enclosing rule selects slot zero declared by `Header`, then runs the action path.
- `=> Header` is parser-step oriented: the parent directly calls the child rule and works with the child result.

A blind target may itself be a coordinator with no regex slots; its body performs the parser steps. A `->` action edge still requires the selected target regex slot. Dart, Julia and the recorded safe Lua hosts now validate blind declarations independently of action-slot requirements, including bare AND members. Perl compiles the documented blind forms. Its ordinary regression checks the valid blind and direct-call forms through native and emitted execution, and separately checks that action edges without a target regex still reject.

Perl and Rust execute the following coordinator through native and generated parsers. The default parent collects its child results implicitly:

```text
Top::
 => Middle

Middle:
 -> Value .push
 LX { return(copy(Middle)) }

Value:
 /x/
 I { return(entry_text()) }
```

On `x`, Perl and Rust return `[["x"]]`: `Middle` collects the matched value, then `Top` collects that child result. Dart currently produces `[["x"],[]]` here; its extra empty ordinary iteration remains under authority review.
Replacing Top's body with `I { return(call(Middle)) }` returns `["x"]` directly. An ordered parent
`Top::AND` with `=> Middle .return("OK")` returns `"OK"` after the child consumes its input. A bare
`Middle.return("OK")` in that AND parent has the same blind ownership. Use a real expression or a bound
value in return examples; the name `child_result` is not an automatic binding.

Dart and Julia create a fresh conventional Array for each invoked rule and restores
the caller binding on exit. Calling the same rule twice does not reuse its
first result:

```text
Top::
 I { return(array(call(Middle),call(Middle))) }
Middle:
 -> Value.push
 LX { return(copy(Middle)) }
Value:
 /x/
 I { return(entry_text()) }
```

On `x`, the result is `[["x"],[]]`: the first call consumes the input and the
second starts with an empty `Middle` array. Explicit initializers remain local
to each call. In Dart and Julia, mutations to other undeclared working arrays remain visible
to the caller. Current Perl keeps an undeclared child working variable local to
its handler; this cross-rule scope difference is under explicit authority
review before admission. Avoid relying on implicit cross-rule working-variable
sharing in portable sources. The conventional-array repair does not reset every
working variable.

Portable blind-parent `LX` behavior remains under authority review. Rust, Dart and Julia now preserve blind `.push` parent-call effects on the checked single-pass and repeated routes. The example above uses implicit collection; use an attached `.push` when the parent call is intended.

On a blind chain, `.push` calls the enclosing parent after the child returns.
This single-pass example makes the second call visible:

```text
Top::|
 I { if(gt(cursor_pos(),0)) { return("TAIL") } }
 => Value .push.return(copy(Top))
Value:AND
 /x/ -> Value[0] { return("X") }
```

On `x`, Perl, Rust and Dart return `["TAIL"]`: `Value` consumes `x`, then `.push`
calls `Top` at the advanced cursor and stores its `"TAIL"` result in the
current parent array. `.push(out)` stores that parent-call result in `out`.
Changing the value returned by the `I` branch preserves its kind:

| Parent branch payload | Result on `x` |
| --- | --- |
| `0` | `[0]` |
| `false` | `[false]` |
| `undef` | `[null]` |
| `array(1,"x")` | `[[1,"x"]]` |

On empty input, the ordinary same-position recursion guard cuts the parent
call and its stored value is null. Rebuild Rust and Dart runtime consumers for
this correction; existing emitted source can be reused. Rust repeated blind
post-call returns also preserve iteration grouping, minima and progress on the
focused native/restored/plan/emitted routes.


Blind calls do not secretly turn a rule into a sequence. The rule label still decides the composition model.

For ordered orchestration, say `AND` or `&`:

```text
Record::AND
 => Header
 => Body
 => Trailer
```

That reads as "call `Header`, then `Body`, then `Trailer`."

For repeated ordered orchestration, use the repeated `AND` family:

```text
ChunkStream::AND+
 => ChunkHeader
 => ChunkBody
```

or with bounds:

```text
ChunkStream::AND{2,4}
 => ChunkHeader
 => ChunkBody
```

Each iteration repeats the whole child-call sequence.

For wrapper choice, say `:|`:

```text
Atom::|
 => QuotedString
 => IntegerLiteral
 => BareIdentifier
```

That reads as "try these child parsers as alternatives."

For repeated-choice blind-call behavior, say `OR`, `OR+`, `:+`, or `OR{...}`:

```text
ChunkStream::OR
 => HeaderChunk
 => BodyChunk
 => TrailerChunk
```

That reads as "on each iteration, try the child parsers as alternatives, collect the successful child result, then repeat."

The important rule is: `=> Child` tells LinkedSpec to call a child parser, but the label tells LinkedSpec whether those calls are sequenced, chosen, or repeated.

For a deeper walkthrough of `=>`, post-call processing, edge-family selection, and parser-orchestration examples, read [Blind Calls and Parser Orchestration](blind-calls-and-parser-orchestration.md).

Do not mix action edges and blind calls in the same rule body:

```text
ChildA: /.../
ChildB: /.../

BadRule:
 -> ChildA
 => ChildB
```

Keep one rule body on one execution model. Use `->` when the enclosing rule selects explicitly
targeted regex slots. Use `=>` when it is a composition shell around child parsers.

### Forward-moving, non-backtracking model

The LinkedSpec parser engine is forward-moving and non-backtracking. When a regex rule tries to match at the current cursor, one of two things happens:

- The regex succeeds and the cursor advances past the matched characters.
- The regex fails and the cursor stays where it was.

The engine does not maintain a search tree. It does not remember which alternatives were tried, does not unwind partial rule matches to try a different branch, and does not implement any form of systemic backtracking. A rule match either advances the cursor or leaves it unchanged on failure.

This means the parser will not automatically reorder alternatives to find a successful match, will not retry a different decomposition of the input, and will not explore multiple parse paths. The only way the cursor moves backward is through explicit cursor controls such as `restore_cursor()`, `rewind_match_start()`, or `rewind_entry_start()` — not search-tree operations.

This design is intentional. LinkedSpec is built for extraction and recognition, not for exhaustive ambiguity resolution. The rule modes (`AND`, `OR`, `:|`, etc.) control composition within this forward-moving framework; their derived cursor policies (`seek`, `consume`) control cursor discipline within it. Neither implies systemic backtracking.

For more detail on cursor-stack helpers, anchor rewinds, and their interaction with rule-local cursor policy, see the [Source Boundary Helper Reference](../dsl/source-boundary-helper-reference.md#explicit-cursor-controls).

## Current cursor policies

Cursor policy controls where a rule may find its next match. It does not replace the rule's composition meaning.
The two low-level algorithms are `seek` and `consume`, but normal Perl, Rust, Dart, Julia, and Lua live execution
select them from the rule family rather than a parser-wide override. Their loaded, reconstructed, and
ordinary runtime routes preserve that identity at every entered rule. Perl, Rust, Dart, and Julia generated-v2
routes do too. Lua generated-v2 now derives the same policy from its minimal label/family plan on both PUC Lua and
LuaJIT; v1 artifacts must be regenerated from their `.spec` source.

### `seek`

`seek` preserves LinkedSpec's progressive extraction behavior: a rule can move forward to a later anchor. Every
default/OR-family rule owns this policy.

```text
Word::
 /foo/ -> Word { return(entry_text()) }
```

Given `junk foo`, `Word` seeks to `foo` and returns `"foo"`.

### `consume`

`consume` requires a match to begin at the current cursor. Every AND-family rule owns this policy.

```text
Word::AND
 /foo/ -> Word { return(entry_text()) }
```

Given `junk foo`, `Word` fails because its cursor begins at `j`. Given `foo`, it returns `"foo"`.

The parent does not lend its policy to the child. This ordered wrapper consumes its own structural steps, but its
default-family child still seeks from the cursor at which it was called:

```text
Top::AND
 Word.return(child_result)

Word:
 /foo/ -> Word { return(entry_text()) }
```

That separation is what makes a reusable extraction rule remain an extraction rule inside a strict ordered parent.

The inverse composition is equally important. An OR/default parent may seek to a
structural landmark and then call an AND child that must begin exactly at the cursor it
receives:

```text
Top::|
 /BEGIN/ -> Top { return(call(Fields)) }

Fields:AND
 /name=/
 /[A-Za-z_]\w*/ -> Fields { return(entry_text()) }
```

`Top` may seek to `BEGIN`; `Fields` does not inherit that permission. Its first regex
must consume where `Top` calls it. Action edges, blind calls, explicit calls, and
recursion all obey this same child-owned rule.

### Rust live and reconstruction boundary

Rust normal compiled state stores the authored family, not a second mutable cursor
field. Serializing a `CompiledSpec` to ordinary JSON and reconstructing it therefore
re-derives the same policy. A legacy JSON field can be tolerated as unknown input, but
it cannot change behavior. File loading feeds the same compiled state into the same
runtime, so loaded and in-memory execution agree.

Rust trace records the policy used by the rule that performed each match. In an AND
parent calling a default child, the parent match row reports `Consume`; a later child
match may report `Seek` from the cursor passed by the parent. That is evidence of two
rule entries, not a mid-run global mode change.

Rust descriptor v1 now uses the same derived state as live execution. Root metadata identifies
`linkedspec-rule-local-cursor-v1`; rule metadata publishes normalized `family`, derived `cursor_policy`, aggregate
`edge_ownership`, and ordered `resolved_edges`, with no root or rule global cursor field. Direct, loaded, and
ordinary reconstructed descriptors agree. Resolved rows expose action/blind ownership, target, child regex index,
compiled block presence, and fluent continuation. Bare-versus-explicit provenance is optional and non-semantic,
so Rust omits it after normalization rather than inventing it.

Generated-source v2 now derives the same policy from its minimal ordered family plan and carries no serialized
cursor field. Rust execution options now select only an entry rule; the primary command rejects the retired
global flag and request traces carry no global cursor field. Express cursor semantics with rule families.

## Removed public option boundaries

The Perl reference rejects `parse_mode` in inline, file-oriented, and generated-source construction. The failure
occurs before source parsing with `stage = "prepare_options"`, `code = "parse_mode_override_removed"`, and
`option_name = "parse_mode"`:

```perl
my $parser = LinkedSpec::Get(
  \$and_spec_text,
  parse_mode => 'seek', # rejected
  runtime_ctx_ref => \%ctx,
);

die $ctx{last_error}{code}; # parse_mode_override_removed
```

Construct the intended structure instead. Descriptor v1 and generated-source v2 expose only the resulting derived
rule facts; no caller override is projected into descriptor metadata or serialized into emitted source:

```perl
my $descriptor = LinkedSpec::Get(
  \$spec_text,
  return_descriptor => 1,
);

my $cursor_contract = $descriptor->{meta}{cursor_contract};
# linkedspec-rule-local-cursor-v1
```

Inspect each rule's family-derived `cursor_policy`. Every primary `--parse-mode` flag is
recognized only far enough to produce usage exit 2 and the targeted structural-migration message.
The flag is never accepted or ignored. Rust native callers use `ExecutionOptions` only to select an entry rule.
Dart native callers construct `LinkedSpecRuntimeEngine(compiled)` and loaded callers use
`loaded.createEngine()`; neither accepts a cursor override. There is no engine/runtime-context effective-mode
state in either backend:

```dart
final compiled = compileSpec(parseSpec(source));
final engine = LinkedSpecRuntimeEngine(compiled);
final value = engine.execute(input, topRule: 'Top').value;

final loaded = loadAndCompileSpec(request, loadOptions);
final loadedValue = loaded.createEngine().execute(input).value;
```

Dart still exports `LinkedSpecParseMode` for the low-level regex matcher primitives that implement seek and
consume. That primitive is not a parser, loader, corpus, or staged-parser option.

Julia has the same boundary. Construct an engine without a cursor option; a
loaded engine and corpus execution do the same:

```julia
using LinkedSpecJulia

compiled = compile_spec(parse_spec(source))
value = runtime_execute(LinkedSpecRuntimeEngine(compiled), input; top_rule="Top").value

loaded = load_and_compile_spec(request, load_options)
loaded_value = runtime_execute(create_engine(loaded), input).value
```

The retired dynamic `parse_mode` and `parseMode` keywords are not silently
ignored. They fail before input or user code with
`prepare_options/parse_mode_override_removed` and
`option_name = "parse_mode"`. Julia retains `LinkedSpecParseMode`,
`runtime_match`, `seek_match`, and `consume_match` only as low-level matching
primitives. The primary command retains `--top-rule`, omits global cursor state
from help and request trace, and returns the same targeted usage error for the
retired flag.

## Choosing a mode

Use `:AND` or `:&` when the rule's body is an ordered list of required parts.

Use `:|` when the rule is a one-of-many wrapper around alternatives.

Use `:OR`, `:OR+`, or `:+` when the rule should collect one or more repeated alternatives.

Use `:*`, `:?`, `OR{,M}`, or `AND{,M}` when zero successful iterations should be acceptable. Review those rules carefully inside repeated parents because empty success is semantically real.

Use `AND+` or `AND{...}` when the whole ordered group needs to repeat.

Use `OR{...}` when the repeated-choice count matters.

Use `AND{...}` when the repeated-sequence count matters.

Choose an AND-family label when contiguity matters. Choose a default/OR-family label when extraction from a larger
input is the goal. Compose strict and progressive rules structurally when one grammar needs both behaviors.

Rule composition, action/lifecycle placement, and cursor discipline remain distinct diagnostic axes. If a rule
does not behave as expected, inspect the label-derived family/policy first, then the body edge family (`->` versus
`=>`), then the exact cursor at which the rule was entered. Do not try to debug normal Perl execution with the
removed `parse_mode` option on a migrated backend; author or inspect the rule structure instead.

## Rule-local rollout

ADR `0044` replaces the former global option during `.9.1.3-.9` rollout. The
target is already executable, before backend changes, in
`capability_conformance/rule_local_cursor_contract.json`; run
`bash tools/run_python_project_data.sh tools/check_rule_local_cursor_contract.py` from the repository root.
The authored family becomes the only cursor authority:

| Rule family | Derived cursor policy |
| --- | --- |
| bare/default, `|`, `+`, `*`, `?`, `OR`, `OR+`, `OR{...}` | `seek` |
| `&`, `AND`, `AND+`, `AND{...}` | `consume` |

`::` remains only authored default-entry identity; it is not cursor policy. An
explicit selector may enter any declared rule. A parent starts a child at its
current cursor, but the child then applies its own family policy.
Edge kind never overrides either family.

The four low-level combinations still have structural expressions. An ordered
landmark grammar is an AND parent over seek-owning OR/default children. An
anchored choice is an OR parent over consume-owning one-anchor AND children.
This keeps each reusable rule stable instead of reviving a caller or rule-local
escape hatch.

The Perl reference implements both the decision's bare-edge normalization and normal live cursor spending. Rust
implements the same typed normalization and portable validation through `.9.1.4.2`, `.9.1.4.3` applies the
derived policy to normal live, loaded, and ordinary reconstructed execution, and `.9.1.4.4` projects the same
family/policy/edge facts through descriptor v1. Dart `.9.1.5.1-.5` now implements the same typed normalization,
live/loaded/reconstructed policy, descriptor, generated-v2, and public-removal boundary. Julia `.9.1.6.1-.5` now
implements typed normalization, live/loaded/normalized/recursive/traced entered-rule policy, descriptor v1, and
generated-source v2, then removes the public/primary override:
every family and edge shape is exact in AST/validation/compiled state, every ordinary rule spends its own derived
policy, outward descriptors project those same normalized facts, and generated artifacts derive the same policy
from their minimal family plan. Composed admission is current through `.9.1.6.6`. A
complete bare paragraph member such as `Child`, `Child { ... }`, or `Child.return(...)` normalizes to:

- `=> Child...` in an AND-family rule;
- `-> Child...` in an OR/default-family rule.

Explicit `->` remains legal in AND rules and explicit `=>` remains legal in
OR/default rules. After bare normalization, one rule still cannot mix action
and blind ownership. An indexed bare target in AND is invalid because blind
calls cannot index; use explicit `-> Child[N]`. A grouped bare target is valid
only in OR/default and still requires a shared block. Lifecycle markers `I`,
`LS`, `LE`, `LX`, `E`, `EX`, and `IT` retain lexical priority, so an edge to a
same-named rule must be explicit.

For example, this AND parent resolves both bare child lines as blind calls. It
consumes at the parent level, while each default child still seeks from the
cursor at which it was entered:

```text
Top::AND
 Header
 Body.return("complete")

Header:
 /BEGIN/

Body:
 /payload=(\w+)/
```

This OR parent resolves a bare grouped line as an action edge; the shared block
is still required:

```text
Top::OR
 Header | Body { return(child_result) }
```

Cross-family exceptions remain explicit. An AND rule that intentionally owns
action edges writes every edge with `->`; an OR rule that intentionally makes
blind calls writes every edge with `=>`. Mixing a bare AND child (resolved
blind) with `-> Other` fails as `mixed_edge_ownership`. `Child[0]` in AND fails
as `bare_edge_index_requires_action`; spell `-> Child[0]` when indexed action
dispatch is intended.

Perl, Rust, Dart, and Julia now remove `parse_mode` / `--parse-mode` with targeted diagnostics rather than preserving an
accepted-and-ignored option. Their descriptors replace root
`meta.parse_mode` with `meta.cursor_contract`, retain per-rule `meta.cursor_policy`, and expose ordered
`meta.resolved_edges` rows with ownership/target/index/block/fluent facts.
Generated source now emits v2 and derives policy from its handler-family plan;
version-1 artifacts must be regenerated. Bare-edge source, per-rule `family`,
`cursor_policy`, `edge_ownership`, descriptor identity/resolved-edge metadata, and normal live/loaded cursor spending
in Perl and Rust are current. Primary-command/API removal is also current in both backends.
In Dart, authored family identity, typed bare edges, family-derived ownership, compiled action/blind lowering,
the six neutral normalization/validation diagnostics, live/reconstructed policy spending, descriptor-v1
projection, generated-source-v2 reconstruction, and public option/CLI removal are current and admitted.
In Julia, authored family identity, typed bare edges, family-derived ownership, compiled action/blind lowering,
the same six portable diagnostics, normal live/loaded/reconstructed policy spending, and descriptor v1 are
current. Descriptor root metadata has no global cursor field; each rule publishes family, derived policy,
ownership, and exact semantic edge rows, and direct/normalized/loaded bytes agree. Generated-source v2 emits
format 2 with no cursor field, derives five seek/five consume policies, rejects v1 before reconstruction, and
requires regeneration of legacy v1 files. Option/CLI removal and one exact composed 15-role admission are current
through `.9.1.6.6`, so Julia now advances the rollout row.
Lua and LuaJIT now share exact authored family identity, typed bare edges, family-derived compiled ownership, and
the six portable diagnostics through normalization `.9.1.7.1`. Runtime `.2` makes omitted-policy normal, loaded,
normalized, recursive, and traced execution intrinsic at each entered rule; all eight child mechanisms rederive
independently. Descriptor `.3` publishes cursor v1 with exact per-rule facts, and generated-source `.4` emits v2,
derives the five seek/five consume policies, and rejects v1 before reconstruction. Public-option `.5` removes
caller-global engine/parse/loader/corpus/generated ownership and primary help/request-trace exposure. Legacy API
keys and the retired CLI flag receive targeted migration diagnostics rather than being accepted or ignored.
Composed admission `.6` now runs one exact 15-role consumer on both ABIs and advances only Lua.
The canonical Perl consumer composes 14 live default/AND, descriptor, emitted,
generated direct/trace, loaded, mixed/recursive, structural, removal, primary,
and diagnostic roles. The Rust consumer separately composes 15 native default/
AND, ordinary serialized, loaded, descriptor, emitted/generated direct/trace,
mixed/recursive, structural, static-removal, primary, and diagnostic roles. The
neutral checker requires every declared role and canonical registration. Dart adds its own 15-role native/
normalized/loaded/descriptor/emitted/generated/trace/composition/removal/primary/diagnostic consumer. It
also requires exact Julia and dual-ABI Lua consumers over the same normalized topology. One recurring gate now
runs all six runtime legs, five cursor-owned primary cases across five commands and two environments, and the
support ledgers. With public no-drift admitted, it reports 36 family spellings, 18 edge cases, eight parent/child
cases, 82 migration files, 8 complete / 0 pending, and 60 rejected drift mutations.
