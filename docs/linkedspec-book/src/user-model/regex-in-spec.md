# Regex in `.spec`

LinkedSpec input recognition is anchored by rules that carry **regular expressions**.
Coordinator rules may carry no regex at all: they connect regex-bearing child rules and
run actions. Understanding regex is therefore central to understanding `.spec`, but a
single rule does not need to do all of the recognition work.

This chapter is the mental model. For the exact grammar of a regex literal, see
[Formal `.spec` Grammar §3.1](../appendix/formal-grammar.md). For the capture-reading
helpers in full, see [Capture, Marks, and Source Locations](../dsl/capture-marks-and-source-locations.md)
and the [Source Boundary Helper Reference](../dsl/source-boundary-helper-reference.md).

Everything here is part of the **backend-neutral `.spec` contract**. The runnable
snippets use the Perl reference backend, but a Rust/Dart/Julia/Lua backend matches the same
patterns with the same results.

## The regex literal

A regex literal is written between forward slashes:

```text
/pattern/
```

- The **delimiter** is `/`. To put a literal forward slash *inside* the pattern, escape
  it as `\/` (for example `/a\/b/` matches `a/b`).
- The **pattern body** is an ordinary regular expression in the host engine's dialect:
  character classes, quantifiers, groups, anchors, alternation, lookaround, and so on.
- **Flags are written inline**, inside the pattern, with modifier groups such as `(?i)`
  (case-insensitive), `(?m)` (multi-line `^`/`$`), and `(?s)` (dot matches newline), or
  scoped forms like `(?s:…)`. The shipped corpus uses exactly this style — `ebnf.spec`
  opens a rule with `/(?m)^\s*([[:alpha:]_]\w*)\s*:{,2}=/` and `Lispish.spec` uses
  `(?s:.*?)`. The `.spec` layer adds no flag system of its own on top of the pattern.

A minimal no-regex entry rule that dispatches to a keyword matcher:

```text
Top::
 -> Keyword .push
LX { return(copy(Top)) }

Keyword:
 /foo/ I.return(entry_text())
```

On input `foo`, this returns `["foo"]`.

## Regex literals in Julia lifecycle actions

The Julia validator counts structural braces outside quoted strings and regex
literals. A brace in a lifecycle action's regex can match input directly:

```text
Top:: I.return(matches("{", /[{]/))
```

This returns `true` on empty input because the init action matches its explicit
subject `"{"`. The same form accepts an escaped brace such as `/\{/` or a
grouped repetition such as `/(x{)+/`. Unclosed lifecycle braces still produce
a validation error.

The braced form ends at the structural closing brace. This example returns
`true` on empty input:

```text
Top::
 I {
   return(matches("}", /[}]/))
 }
```

Spaces and line breaks inside a regex operand remain part of the pattern.
Here the spaces before `}` are members of the character class, so the explicit
subject matches:

```text
Top::
 I {
   return(matches(" ", /[x
   }]/))
 }
```

An unpaired parenthesis inside a character class belongs to the pattern.
The class below matches a digit, `)` or `}`. This action returns `true`:

```text
Top::
 I {
   return(matches("}", /([[:digit:])}])/))
 }
```

A slash immediately before an opening parenthesis can also call the division
helper. In this action, `/(8, 2)` returns `4`:

```text
Top::
 I { return(/(8, 2)) }
```

## Dart lower-bound shorthand

Dart's regex bridge supports `{,n}` as “zero through n occurrences”. It translates
only unescaped quantifier tokens outside character classes. Escaped braces and
class members retain their literal meaning:

| Pattern | Input | Result |
| --- | --- | --- |
| `/^a{,2}$/` | `aa` | match |
| `/^\{,2}$/` | `{,2}` | match literal text |
| `/^\{,2}$/` | `{0,2}` | no match |
| `/^[{,2}]+$/` | `0` | no match |
| `/^[{,2}]+$/` | `2` | match |
| `/^[^{,2}]+$/` | `0` | match |

This complete specification returns `"hit"` on input `{,2}`:

```text
Top::
 -> Done { return("hit") }

Done:
 /^\{,2}$/
```

Escape parity matters: `/^\\{,2}$/` repeats a literal backslash zero through two
times, because the two backslashes form one escaped atom. Escaped class brackets
also retain their role; they do not end a class early. Regex options, capture
numbering and authored alternative identity retain their existing behavior.
Malformed patterns still use the existing regex error boundary.

This correction has focused public-matcher, native-parser and JSON-restored
Dart checks, with independent Perl reference cases. Wider generated/emitted and
primary-carrier admission remains separate. The other bridge policies, including
scoped-flag lifting and possessive-marker removal, retain their existing limits.
See also the named-capture boundary below and the
[current implementation status](../overview/project-status.md).

## Dart named-capture syntax

Dart's bridge translates Python-style `(?P<name>...)` to its host spelling
`(?<name>...)` only for unescaped capture tokens outside character classes.
Names use the existing ASCII grammar `[A-Za-z_][A-Za-z0-9_]*`; the bridge does
not broaden that grammar. Existing Dart-style named captures remain supported.
Literal text that resembles a capture header keeps its original meaning:

| Pattern | Input | Result |
| --- | --- | --- |
| `/^(?P<word>a)(\d+)$/` | `a42` | match; named `word` is `a`, positional groups are `a`, `42` |
| `/^[(?P<word>)]$/` | `P` | match one literal class member; no captures |
| `/^[^(?P<word>)]$/` | `P` | no match; the negated class excludes `P` |
| `/^\(\?P<word>a\)$/` | `(?P<word>a)` | match literal text; no captures |
| `/^(?P<word>[(?P<literal>)]+)$/` | `P` | one capture named `word`; the class creates no capture |
| `/^[[:digit:](?P<word>)]$/` | `P` | match one literal member of the compound class; no captures |
| `/^[[:digit:](?P<literal>)](?P<word>a)$/` | `Pa` | match; only `word` captures `a` |

This complete specification returns `"hit"` on input `P`:

```text
Top::
 -> Done { return("hit") }

Done:
 /^[(?P<word>)]$/
```

Escaping the opening parenthesis prevents capture-token translation, even when
an immediately following `?` is an ordinary quantifier. Backslash parity and
escaped class closers retain the host regex meaning. Capture numbering,
authored pattern/alternative identity and regex options stay intact. Invalid
patterns retain the host error boundary; unsupported Python-style names are not
silently accepted.

Focused public-matcher, native-parser and actual JSON-restored checks pass,
with independent Perl regex/Get/source comparisons. Wider generated/emitted and
primary-carrier admission remains deferred. Scoped inline flags still use the
existing whole-regex lifting policy; this repair does not add local flag scope.

## Dart inline flag literals

The basic Dart bridge recognizes `i`, `m` and `s` modifier groups only outside
escaped text and character classes. Text such as `(?i)` inside a compound POSIX
class contributes literal members; it does not enable an option or disappear.
This also applies to scoped-looking class text:

| Pattern | Input | Dart result |
| --- | --- | --- |
| `/^[[:digit:](?i)]$/` | `i` | match a literal member; case-sensitive |
| `/^[[:digit:](?m)]$/` | `m` | match a literal member; multiline remains off |
| `/^[[:digit:](?s)]$/` | `s` | match a literal member; dotAll remains off |
| `/^[^[:digit:](?i)]$/` | `i` | no match; the negated class excludes it |
| `/^[[:digit:](?s:a)]$/` | `s` | match literal text; dotAll remains off |
| `/^[[:digit:]](?i)a$/` | `3A` | match; the real modifier enables case-insensitivity |

This complete specification returns `"hit"` for input `i`:

```text
Top::
 -> Done { return("hit") }

Done:
 /^[[:digit:](?i)]$/
```

Existing scoped groups still lift their options to the whole compiled Dart
regex. For example `/^(?i:a)b$/` matches `AB` in Dart; Perl's local scoped option
does not make the final `b` case-insensitive, so that same input does not match
there. This compatibility limitation remains unchanged. The repair preserves
literal class text; it does not introduce local scope or new inline flag letters.
Explicit caller options, authored source, capture numbering and host errors keep
their existing boundaries.

Public matcher, native parser and actual JSON-restored tests pass with an
independent Perl reference and the explicit scoped-policy contrast. Wider
carrier/recurrence admission remains deferred; see the
[current status](../overview/project-status.md).

## Keep regexes at readable boundaries

Prefer a linked graph of small regex responsibilities:

- Use a zero-regex rule to coordinate child rules.
- Use a one-regex leaf for an unstructured token or field.
- Use two regexes when a structural node owns readable start and end boundaries.

These are common shapes, not a syntactic maximum. A rule may contain more regex slots
when the input genuinely calls for them, and an entry rule may itself carry a regex.

Put nested structure and deep recursion in rule connections where possible. Action-edge
OR/default rules (`->`) are a natural fit for choosing a child by its boundary. Blind-call
AND rules (`=>` under an explicit `:AND` label) are a natural fit for ordered composition.
Every recursive cycle must consume input before it re-enters the graph.

This guidance keeps each regex local enough to read and test. LinkedSpec still supports
elaborate host-engine regex features, and some shipped compatibility specs use them; that
support does not make a recursive or multi-purpose regex the preferred general design.

For worked zero/one/two-regex structure and the consume-before-recurse rule, see
[`.spec` Files and Rule Paragraphs](spec-files-and-rule-paragraphs.md#choose-rule-shapes-by-responsibility).

## Regex slots: more than one pattern per rule

A rule paragraph may contain **several** regex literals. Each is a numbered **slot**, in
source order, starting at `0`:

```text
ThirdChild:AND
 /first/ -> A
 /second/ -> B
```

Here `/first/` is slot `0` and `/second/` is slot `1`. How the slots combine is decided
by the **rule mode** (see [Rule Modes and Cursor Policy](rule-modes-and-parse-modes.md)):

- In an **AND** rule, the slots form an **ordered sequence**: slot `0`, then slot `1`, …
  each must match in turn.
- In an **OR** rule, the slots are **alternatives**: the engine tries them and the first
  that matches wins. The engine records **which** alternative matched, and that decision
  drives dispatch.

An action edge targets a specific slot. `-> Rule` is shorthand for `-> Rule[0]`;
`-> Rule[N]` selects slot `N` (mainly used for same-rule recursive entry):

```text
Name:AND
 /alpha/ -> Name[0] { ... }
 /beta/  -> Name[1] { ... }
```

A slot may also have a stable rule-local name:

```text
Token:
 word = /[[:alpha:]]+/
 /[[:digit:]]+/

Top::OR
 -> Token[word] { ... }  # stable name
 -> Token[1]    { ... }  # positional compatibility
 -> Token       { ... }  # unindexed shorthand for slot 0
```

Horizontal whitespace around `=` is insignificant. Named and anonymous declarations share one source-ordered,
zero-based slot list. A slot name uses the pinned Unicode 17.0.0 `XID_Continue` class, with exact case- and
normalization-sensitive identity; an all-ASCII-digit name is invalid because bracket digits are reserved for
positional selectors. A name is unique within its rule. Perl, Rust, Dart, Julia, PUC Lua, and LuaJIT admit this
surface and its gap runtime as one current cross-backend language contract. Shared PUC Lua/LuaJIT parse, validate,
normalize, compile, and execute the same native gap lifecycle through one shared consumer. Normalized reconstruction, detached compatible descriptors,
same-engine direct/traced generated-v2 execution, and independently loaded emitted-source parity in fresh
PUC-Lua/LuaJIT children are also proven. Existing-primary parity and the exact nine-role ledger now run once per
ABI in ordinary, canonical, and rooted routes. Recurring and public no-drift are complete at governance 9/0/63;
the four gap calls are members of the 250-name shared inventory without widening outward facades or schemas.

Named selection survives declaration reorder. Positional selection deliberately does not: if another slot is
inserted before `word`, `Token[word]` follows the name while `Token[0]` continues to mean the first authored slot.
Duplicate regex text does not merge identities.

For Dart's native AST and `SpecFile.fromJson` inputs, a named selector must contain a
nonempty string naming an actual declaration. For example, this target fragment
selects the declaration named `word`:

```json
{"label":"Token","index":0,"selector_kind":"named","authored_selector":"word"}
```

A null, number, container, malformed name, or unknown name cannot select an anonymous
slot. Dart raises `SpecValidationException` with code `regex_slot_unknown_name` and
stage `resolve_selector`, retaining the source ID, rule, line, target and supplied
name in its diagnostic. This resolution requirement also applies to
`compileSpec(spec, validateSource: false)`: that option skips general source validation,
while a named edge still needs an exact resolved identity.

Existing Dart carrier defaults remain compatible. An omitted `selector_kind` defaults
to `unindexed`; numeric and unindexed carriers retain their supplied `index`, including
historical nonzero indices. Legacy authored provenance is retained unchanged. Newly
authored specs should use the DSL forms above, which supply canonical selector metadata.

Julia applies the same exact-name requirement to stored selector identities in
native AST and `from_json(SpecFile, ...)` inputs. JSON null becomes `nothing`, which
cannot name an anonymous declaration. The existing Julia keyword constructor and
JSON loader reject booleans and containers before validation. Missing, integer,
malformed or unknown stored names raise `SpecValidationException` with
`regex_slot_unknown_name / resolve_selector` and the original source context.
`compile_spec(spec; validate_source=false)` still requires a real resolved name.
Julia's legacy numeric/unindexed metadata and positional defaults remain compatible.

> The matched-alternative index is an internal dispatch signal — it selects which
> edge/branch runs. It is *not* exposed as a capture-reader helper; read matched text and
> groups with the helpers below.

## Anchoring: `seek` versus `consume`

Where a regex is *allowed* to match is controlled by the runtime **parse mode**:

- **`seek`** (the default): the pattern may match **anywhere ahead** of the cursor — the
  parser can skip leading text to reach the next anchor. This is what makes LinkedSpec
  good at coarse-to-fine extraction.
- **`consume`**: the pattern must match **contiguously at the cursor** (`\G`-anchored).

The same rule behaves differently per mode — see
[Derived cursor policies](rule-modes-and-parse-modes.md#current-cursor-policies) for worked input examples.

## Capture groups

Capture groups are how a rule pulls structured pieces out of a match. `.spec` exposes
them through reader helpers. **This is the single most important detail to get right**, so
read it carefully.

### Numbered groups

A `(...)` group in the pattern is a **numbered capture**. In the common two-rule shape,
a no-regex `Top::` wrapper dispatches into a regex-bearing child rule, and the child reads
the entering captures with `entry_group(N)`. A post-match action attached directly to a
rule's own regex slot reads the local slot with `match_group(N)`. The
[entry-versus-match](#entry-versus-match) distinction is below.

```text
Top::
 -> Pair .push
LX { return(copy(Top)) }

Pair:
 /(\w+)=(\w+)/ I.return(hash("key", entry_group(0), "val", entry_group(1)))
```

The numbering follows three rules:

1. **Zero-based.** `entry_group(0)` is the **first** capture group, `entry_group(1)` the
   second, and so on. In the example, `entry_group(0)` is the `(\w+)` before `=` and
   `entry_group(1)` is the `(\w+)` after it. The same numbering applies to `match_group(N)`
   when you are reading a local post-match slot.
2. **Captures only — group `0` is *not* the whole match.** Unlike many regex libraries
   where group `0` means "the entire match", in `.spec` the group list holds *only* the
   parenthesised captures. To read the whole matched text, use `entry_text()` /
   `match_text()`.
3. **Compacted.** Capture groups that did **not** participate in the match are removed
   from the list, which **shifts the indices of the groups that follow** (see the gotcha
   below).

`entry_groups()` / `match_groups()` return the whole (compacted) capture list as an array.

### Named groups

A `(?<name>...)` group is a **named capture**. Read it by name (the name is a bareword,
not a quoted string):

```text
Subdef:
 /(?<subname>\w\S*)/ I.return(hash("name", entry_named(subname)))
```

- `entry_named(name)` / `match_named(name)` return the captured value, or `undef` if that
  name did not participate.
- `entry_has(name)` / `match_has(name)` return whether the name participated.
- `entry_map()` / `match_map()` return all named captures as a hash.

**Prefer named groups when a pattern has optional or alternative captures.** Names are
keyed by name, so they are *stable* — a group that does not participate simply reports
absent, and the others keep their names. Numbered groups, by contrast, are compacted
(next section).

### The compaction gotcha

Because non-participating numbered groups are dropped, indices are **positional in the
result, not in the pattern**:

```text
Unit:
 /(\d+)?([a-z]+)/ I.return(hash("amount", entry_group(0), "name", entry_group(1)))
```

Match this against `abc`:

- `(\d+)?` matched nothing (no leading digits), so it is dropped.
- `([a-z]+)` matched `abc`.
- The compacted list is therefore `["abc"]`: `entry_group(0)` is `"abc"`, and
  `entry_group(1)` is `undef`.

So `"amount"` becomes `"abc"` and `"name"` becomes `undef` — almost certainly not
intended. Against `12abc`, both groups participate and the mapping is the expected
`entry_group(0) == "12"`, `entry_group(1) == "abc"`.

The fix is to name the groups so absence does not shift anything:

```text
Unit:
 /(?<amount>\d+)?(?<name>[a-z]+)/ I.return(hash("amount", entry_named(amount), "name", entry_named(name)))
```

Now `abc` yields `amount => undef`, `name => "abc"`, and `12abc` yields `amount => "12"`,
`name => "abc"`, regardless of which optional groups fired.

### Entry versus match

There are two numbered/named capture families because there are two matches in play:

- **`entry_*`** reads the match that **entered** the current context — the regex match
  that dispatched into this rule/action. This is what the regex-bearing child rules above
  use when entered by a no-regex `Top::` wrapper.
- **`match_*`** reads the **current local** match being processed inside the rule, typically
  from a post-match edge action attached to that rule's own regex slot.

In simple one-slot flows they may point at the same text, but they are different channels.
They diverge in nested or dispatched rules, where the action runs against a local match
different from the one that brought it in. The full mental model and a side-by-side example live in
[Capture, Marks, and Source Locations](../dsl/capture-marks-and-source-locations.md).

## What a backend's regex engine must support

Because `.spec` is the universal contract, a backend in any language must provide a regex
engine with the capabilities below. This is the feature set defined by the Perl reference
engine (`LinkedRE`), the canonical behavioral oracle; a conforming backend reproduces the
same observable behavior (the Rust runtime, for example, builds these on the `rgx` engine):

1. **Position-tracked matching** — query and set the current match position, so matching
   resumes from the cursor.
2. **Two anchoring modes** — unanchored forward search (`seek`) and current-position
   anchoring (`consume`, i.e. `\G`).
3. **N-way alternation with branch identification** — combine a rule's regex slots into
   one alternation and report **which** alternative (0-based) matched. The Perl reference
   does this with embedded-code position tracking (`(?{$pos=N})`); the Rust runtime uses
   the engine's native matched-branch number. A backend whose engine lacks embedded-code
   tracking can iterate the alternatives individually instead.
4. **Numbered capture groups** — 0-based, **captures only** (the whole match is read
   separately), with **non-participating groups compacted out** of the list.
5. **Named capture groups** — read by name, with presence testable.
6. **Lookaround used by governed specs** — zero-width lookahead and fixed-width
   positive/negative lookbehind must execute where they occur. In particular,
   `spec.spec` uses the one-character negative assertion `(?<!\\)` to reject an
   escaped regex delimiter. PUC Lua/LuaJIT provide this through PCRE2, Dart
   through ECMAScript `RegExp`, and current Rust through RGX rather than Rust's
   default basic `regex` crate.

**Current Rust context limitation:** matching after the cursor advances searches
an input suffix. An input/line-start anchor can therefore match at that suffix's
start, and lookbehind or word boundaries can lose preceding input context. The
cursor must not be treated as a new input boundary; this remains an open runtime
repair. It also affects self-hosted grammar projection: a same-line final `E`
block can be classified as a complete-line block and acquire an extra
`source_form: "explicit"` field. Named-slot identity support does not imply that
this separate projection difference is fixed.

Determinism is required throughout: first-match-wins for alternation, and no reliance on
engine-specific group-iteration order. The [Backend Handoff](../appendix/backend-handoff.md)
chapter collects this alongside the other backend obligations.

## Where to go next

- [Rule Modes and Cursor Policy](rule-modes-and-parse-modes.md) — how slots combine
  (AND/OR) and how `seek`/`consume` anchor them.
- [Capture, Marks, and Source Locations](../dsl/capture-marks-and-source-locations.md) —
  the full `entry_*` / `match_*` / `capture_*` / `mark_*` / `cursor_*` mental model.
- [Source Boundary Helper Reference](../dsl/source-boundary-helper-reference.md) — every
  capture/group reader with its result.
- [Formal `.spec` Grammar §3.1](../appendix/formal-grammar.md) — the exact syntax of regex
  clusters and slots.
- [Backend Handoff](../appendix/backend-handoff.md) — the full contract for building a new
  backend.
