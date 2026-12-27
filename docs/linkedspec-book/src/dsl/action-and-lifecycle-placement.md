# Action and Lifecycle Placement

> **Rule-local edge default:** ADR `0044` keeps the explicit `->` and `=>`
> meanings documented in this chapter and adds mode-sensitive bare rule-edge
> lines: a bare child member resolves to blind-call ownership
> in AND-family rules and action-edge ownership in OR/default-family rules.
> Explicit cross-family markers remain legal; resolved ownership still cannot
> be mixed. All five backends implement this line-level normalization before
> handler emission, and rollout is closed at 8 complete / 0 pending.

This chapter explains where action blocks and lifecycle blocks sit in a LinkedSpec rule.

Read [Declaration Helper Reference](declaration-helper-reference.md) first if you mainly need to know where to put working state. Read [Value, Container, and Flow Helper Reference](value-container-flow-helper-reference.md) when you need the helper expressions that run inside these blocks.

The short version:

- `I { ... }` is the explicit rule-entry setup spelling.
- All five backends also accept a rule-item-leading `{ ... }` as exact shorthand for `I` at that position.
- `-> Rule[selector] { ... }` is the normal action attached to a matched local slot.
- `LS { ... }` and `LE { ... }` are advanced local-slot hooks around local-match/action processing in regex-driven handler shapes.
- `LX { ... }` is a handler-specific local exit hook, commonly the no-match/failure path.
- `IT { ... }`, `EX { ... }`, and `E { ... }` are advanced iteration/finalization hooks for collection-shaped handlers.

Use the simple forms first. Reach for the advanced lifecycle hooks only when the rule really needs placement-specific behavior.

Unless an example includes a `Top::` wrapper, treat it as a rule-paragraph fragment. Complete public examples should use the two-rule shape: a no-regex `::` entry rule dispatches to one or more normal `:` rules that own the regexes. In a dispatched normal rule, `I { ... }` sees the entry match, while `-> Rule[index] { ... }` actions run for later local slots in that rule.

Selecting a rule starts its handler. The rule's mode and body determine subsequent local matching.
In Default/OR action-edge dispatch, each outgoing `->` edge selects the slot owned by its written target.
A self-edge selects a slot in the same rule. A blind `=>` call enters its target without selecting a slot.
Rust, Dart, Julia, and safe Lua restrict action-edge choice to those outgoing candidates. Complete regex
catalogs still serve incoming selectors and boundary lookahead. No-edge handlers use a separate mode path.
For example, Julia and Dart can match `/x/` in a `Top::` rule with `I`, `E`, and no action edges.

AND retains its required structural or dependency sequence. For a qualifying sparse AND child with
`/H/` and `/cat/`, a caller that already consumed `/H/` needs `HHcat` for the child's full structural sequence.
Cross-rule and reordered dependencies follow authored order.

For example, this entry rule's loop tests `Done`'s `/[a-z]+/`; `Top` needs and owns no regex for that dispatch:

```text
Top::
 -> Done

Done:
 /[a-z]+/
```

Adding `/x/` to `Top` would not make that regex participate in `-> Done`. It would need a self-edge or another
incoming edge that explicitly targets `Top`.

Action-edge identity comes from the written target, never adjacency. Choice compares only outgoing edges: earliest match start wins, and equal starts retain authored edge order, including reversed numeric selectors and duplicate patterns. `-> Document[2]` selects regex
slot 2 declared by `Document`, even when the enclosing rule is `Top`; a regex line immediately before
the edge does not trigger its block. Compact same-rule examples below place declarations and edges in
one paragraph, but their edges still resolve by explicit rule name and zero-based slot index.

## Comments after a bare child

After a complete bare child, `#` starts a line comment even when it touches
the name. The text after it can look like a slot declaration.

```text
Top::|
 Child#=/z/
 E { return(cat("parent-", retv)) }
Child:OR
 /b/
 needed=/x/
 E { return("exit") }
```

On input `bb`, the parent selects the child's first pattern, `/b/`, and
returns `"parent-exit"`. Adding a space before `#` or putting the comment on
the next line gives the same result.

In Dart and Julia, try replacing just the parent member with
`Child[needed]#=/z/`. The OR parent now selects `needed=/x/`. Input `xx`
returns `"parent-exit"` and `bb` returns `null`. Moving `needed=/x/` above
`/b/` keeps the name bound to the same pattern. A numeric selector like
`Child[1]` follows the position and would select `/b/` after that move.

An AND parent treats a bare child as a blind call. Write `-> Child[needed]`
to select a slot explicitly, keeping the other edges in that parent under
action ownership. In Dart and Julia, `Child[missing]` under OR reports
`regex_slot_unknown_name` and `Child[!]` reports `regex_slot_selector_invalid`.
Disabling general source validation still rejects malformed selectors and
indexed bare calls under AND.

Inside a pattern the hash stays literal. Replace the parent member with
`-> Child[needed]` and the child's named declaration with `needed = /x#b/`.
Input `x#bx#b` now gives `"parent-exit"` through the named slot.

The self-hosted `spec.spec` parser follows the same line boundary when you use
it to read a `.spec` as data. It retains `Child[needed]` in the first member
below and the quoted `"#"` in the second. Both trailing comments end at the
newline.

```text
Top::
 Child[needed] # choose one slot
 I { return("#") } # the quoted hash is data
```

## Explicit action match selection

Lua uses the target's matcher even when the edge shares a line with a matcher
declared by the enclosing rule.

```spec
Top::
 /x/ -> Child[second] { return(match_text()) }
Child:
 /a/
 second=/b/
```

Input `xb` returns `"b"` at cursor position 2, and input `x` returns `null`.
`Child[1]` selects the same slot. The declaration `/x/` remains a slot of
`Top` and can be selected by an edge that explicitly targets it.

For an AND rule with cross-rule destinations, the written edges form the sequence.

```spec
Top::AND
 /H/
 /x/ -> Child[1] { cursor_pos() }
 /K/
 /y/ -> Other[0] { return([match_text(), cursor_pos()]) }
Child:
 /a/
 /b/
Other: /c/
```

Input `bc` returns `["c", 2]`, while `HxKy` and `cb` return `null`.
An AND rule whose actions select increasing, distinct slots of the same rule
still consumes its complete local regex sequence, including structural slots
that have no action block.

### Default result shapes in Lua

A static rule query reports a default result shape from its compiled action
blocks. When branch shapes differ or a branch's shape is unknown, the common
shape is `unknown`. An explicit repetition still has an `array` shape.
A known `E` return supplies the rule's default directly.

```lua
local linkedspec = require("linkedspec")

local request = linkedspec.semantic_query_request("get", { subjects = { "rule:Top" } })
local function default_shape(mode, second, exit)
  local source = ([=[
Top::%s
 /x/ -> Top[0] { return("one") }
 /y/ -> Top[1] { return(%s) }
%s
]=]):format(mode, second, exit or "")
  local index = linkedspec.semantic_index(source, {
    logical_name = "action-shapes.spec",
    source_detail_ceiling = "none",
  })
  return index:query(request).records[1].facts.value_shape
end

assert(default_shape("|", "7").kind == "unknown")
assert(default_shape("|", '"two"').kind == "string")

local mixed = default_shape("OR{2}", "7")
assert(mixed.kind == "array" and mixed.element.kind == "unknown")

local declared = default_shape("OR{2}", "7", ' E { return(["done"]) }')
assert(declared.kind == "array" and declared.element.kind == "string")
```

In the mixed choice, input `x` returns `"one"` and input `y` returns `7`.
The mixed repetition returns `[7, 7]` for `yy`. With the shown `E` block,
the same input returns `["done"]`.

### Default result shapes in Rust

The same action branches produce the same static defaults through Rust's
native semantic query API.

```rust
use linkedspec_runtime::semantic_index::{
    SemanticIndex, SemanticIndexOptions, SemanticQuery, SemanticQueryOperation,
    SemanticQueryRecord, SemanticSourceDetail,
};

fn top_rule(mode: &str, second: &str, exit: &str) -> SemanticQueryRecord {
    let source = format!(
        "Top::{mode}\n /x/ -> Top[0] {{ return(\"one\") }}\n /y/ -> Top[1] {{ return({second}) }}\n{exit}\n"
    );
    let index = SemanticIndex::from_utf8(
        source.as_bytes(),
        SemanticIndexOptions::new("action-shapes.spec", SemanticSourceDetail::None),
    )
    .expect("construct semantic index");
    let mut request = SemanticQuery::new(SemanticQueryOperation::Get);
    request.subjects.push("rule:Top".into());
    index.query(&request).records.into_iter().next().expect("Top")
}

fn main() {
    assert_eq!(top_rule("|", "7", "").facts["value_shape"]["kind"], "unknown");
    assert_eq!(top_rule("|", r#""two""#, "").facts["value_shape"]["kind"], "string");
    let repeated = top_rule("OR{2}", "7", "");
    assert_eq!(repeated.facts["value_shape"]["kind"], "array");
    assert_eq!(repeated.facts["value_shape"]["element"]["kind"], "unknown");
    let declared = top_rule("OR{2}", "7", r#" E { return(["done"]) }"#);
    assert_eq!(declared.facts["value_shape"]["element"]["kind"], "string");
}
```

### Default result shapes in Dart

Dart compares the full result shape of every action branch. In an explicit
repetition, disagreement preserves the array and gives its elements an
`unknown` shape. A known `E` return supplies the default directly.

```dart
import 'package:linkedspec_dart/linkedspec_dart.dart';

Map<String, Object?> topShape(String mode, String second, {String exit = ''}) {
  final source = 'Top::$mode\n'
      ' /x/ -> Top[0] { return("one") }\n'
      ' /y/ -> Top[1] { return($second) }\n$exit\n';
  final index = SemanticIndex.fromSource(
    source,
    options: const SemanticIndexOptions(
      logicalName: 'action-shapes.spec',
      sourceDetailCeiling: SemanticSourceDetail.none,
    ),
  );
  final response = index.query(SemanticQuery(
    operation: SemanticQueryOperation.get,
    subjects: const ['rule:Top'],
  ));
  return response.records.single.facts['value_shape']! as Map<String, Object?>;
}

void main() {
  assert(topShape('|', '7')['kind'] == 'unknown');
  assert(topShape('|', '"two"')['kind'] == 'string');
  final repeated = topShape('OR{2}', '7');
  assert(repeated['kind'] == 'array');
  assert((repeated['element']! as Map<String, Object?>)['kind'] == 'unknown');
  final declared = topShape('OR{2}', '7', exit: ' E { return(["done"]) }');
  assert((declared['element']! as Map<String, Object?>)['kind'] == 'string');
}
```

### Observed result shapes in Lua

An action can return before the exit hook runs. The observed execution
and final event report `unknown` when the possible return paths disagree.
The slot event still reports the shape shared by compatible actions for
that slot. With a required repetition, a final event can describe a miss
below the minimum, even when its status is `succeeded`.

```lua
local linkedspec = require("linkedspec")

local source = [=[
Top::AND
 /a/ -> Top[0] { return("first") }
 E { return(["done"]) }
]=]
local parsed = linkedspec.parse_spec(source)
linkedspec.validate_spec(parsed)
local engine = linkedspec.runtime_engine(linkedspec.compile_spec(parsed))
local events = {}
local result = linkedspec.runtime_parse(engine, "a", {
  semantic_observation_sink = function(event) events[#events + 1] = event end,
})
assert(result.value == "first" and result.cursor_char_offset == 1)

local base = linkedspec.semantic_index(source, {
  logical_name = "observed-shapes.spec",
  source_detail_ceiling = "none",
})
local observed = base:with_execution_observation(events)
local request = linkedspec.semantic_query_request("list", {
  record_kinds = { "execution", "event" },
})
local records = observed:query(request).records
assert(records[1].facts.result_shape.kind == "unknown")
assert(records[2].facts.value_shape.kind == "string")
assert(records[3].facts.value_shape.kind == "unknown")
```

In `OR{2}` with one available `x` match and an action that returns a
number, input `x` returns `null` at cursor 1. Its one slot event has number
shape, and the final event has `unknown` shape. Input `xx` completes the
repetition and has an observed result shape of an array of numbers.

### Observed result shapes in Rust

The static default of this rule is an array of strings from `E`.
On input `a`, the action returns the string `"first"` before `E`.
The observed slot carries a string shape, and the final shape is
`unknown` because both paths are possible in the static graph.

```rust
use linkedspec_core::{compiler::compile, validation::validate};
use linkedspec_runtime::engine::{Engine, ExecutionOptions};
use linkedspec_runtime::semantic_index::{
    SemanticIndex, SemanticIndexOptions, SemanticQuery, SemanticQueryOperation,
    SemanticSourceDetail,
};
use linkedspec_runtime::spec_parser::parse_spec_with_user_functions;
use linkedspec_runtime::RuntimeSemanticObservationSink;
use std::{cell::RefCell, rc::Rc};

fn main() {
    let source = r#"Top::AND
 /a/ -> Top[0] { return("first") }
 E { return(["done"]) }
"#;
    let parsed = parse_spec_with_user_functions(source).unwrap();
    validate(&parsed).unwrap();
    let engine = Engine::new(compile(&parsed).unwrap());
    let events = Rc::new(RefCell::new(Vec::new()));
    let captured = Rc::clone(&events);
    let options = ExecutionOptions::new().with_semantic_observation_sink(
        RuntimeSemanticObservationSink::new(move |event| captured.borrow_mut().push(event)),
    );
    assert_eq!(engine.execute_value("a", &options).unwrap(), "first");
    let base = SemanticIndex::from_utf8(
        source.as_bytes(),
        SemanticIndexOptions::new("observed-shapes.spec", SemanticSourceDetail::None),
    )
    .unwrap();
    let observed = base.with_execution_observation(&events.borrow()).unwrap();
    let mut request = SemanticQuery::new(SemanticQueryOperation::List);
    request.record_kinds = vec!["execution".into(), "event".into()];
    let records = observed.query(&request).records;
    assert_eq!(records[0].facts["result_shape"]["kind"], "unknown");
    assert_eq!(records[1].facts["value_shape"]["kind"], "string");
    assert_eq!(records[2].facts["value_shape"]["kind"], "unknown");
}
```

### Observed result shapes in Dart

An observed Dart slot reports the shape common to its compatible actions.
The execution and final event also consider the rule default and lifecycle
returns. A run below the minimum action matches reports an unknown final
shape, even when execution completed and delivered its final event.

```dart
import 'package:linkedspec_dart/linkedspec_dart.dart';

(Object?, List<String>) observeShapes(String source, String input) {
  final parsed = parseSpec(source);
  validateSpec(parsed);
  final events = <RuntimeSemanticObservationEvent>[];
  final result = LinkedSpecRuntimeEngine(compileSpec(parsed)).parse(
    input,
    semanticObservationSink: events.add,
  );
  final base = SemanticIndex.fromSource(
    source,
    options: const SemanticIndexOptions(
      logicalName: 'observed-shapes.spec',
      sourceDetailCeiling: SemanticSourceDetail.none,
    ),
  );
  final response = base.withExecutionObservation(events).query(SemanticQuery(
    operation: SemanticQueryOperation.list,
    recordKinds: const ['execution', 'event'],
  ));
  return (result.value, [
    for (final record in response.records)
      (record.facts[record.kind == 'execution' ? 'result_shape' : 'value_shape']!
          as Map<String, Object?>)['kind']! as String,
  ]);
}

void main() {
  final (early, shapes) = observeShapes('''Top::|
 /a/ -> Top[0] { return("first") }
 E { return(["done"]) }
''', 'a');
  assert(early == 'first');
  assert(shapes.length == 3 && shapes[0] == 'unknown');
  assert(shapes[1] == 'string' && shapes[2] == 'unknown');

  final (partial, partialShapes) = observeShapes('''Top::OR{2}
 /a/ -> Top[0] { return(7) }
''', 'a');
  assert(partial == null);
  assert(partialShapes.length == 3 && partialShapes.last == 'unknown');
}
```

<a id="direct-edges-in-perl-lua-and-rust-observations"></a>

### Direct edges in Perl, Lua, Rust, and Dart observations

```spec
Top::|
 /x/ -> Child { return(7) }

Child:OR
 /x/
 /y/
```

These backends return `7` on input `x` and record selection of `Child[0]`.
Input `y` misses. With the `/x/` before `->` removed, the edge uses Child's
default matcher and makes the same selection on input `x`. The static
query reports a direct edge with a `dispatches_to` relation to `Child`.
The observed snapshot uses the compiler's resolved slot, so the slot record
has number shape and `Child`'s `/x/` source. The index rejects a slot event
when it cannot correlate the selected slot with its published source. For
example, a slot event claiming that this edge selected `Child[1]` is rejected
even though that slot exists.

<a id="filtered-matcher-positions-in-perl-lua-and-rust-observations"></a>

### Filtered matcher positions in Perl, Lua, Rust, and Dart observations

```spec
Top::|
 -> Child[1] { return(7) }

Child:OR
 /x/ -> Other[0] { return(5) }
 /y/

Other:OR
 /a/
```

On input `y`, these backends return `7` and capture compiled slot `Child[1]`.
The public graph gives the structural `/y/` slot ID `regex:rule:Child:0`.
The `/x/` matcher consumes a compiled position but is filtered from the
public structural slots. The indexed edge relation and the observed
slot source both resolve to `/y/`. If `Top` selects `Child[0]` instead,
the static query reports the rule dispatch and the observed index rejects
the unreported matcher with `semantic_index_invalid_observation`.
A caller-supplied event using public ordinal 0 also fails for the original
specification. Observation ordinals refer to compiled matcher positions.

<a id="structural-slot-observations-in-lua-and-rust"></a>

### Structural slot observations in Lua, Rust, and Dart

```spec
Top::AND
 /a/
 /b/
 E { return("done") }
```

On input `ab`, Lua, Rust, and Dart return `"done"` at cursor 2 and observe both slots.
Each slot record has its own regex source and an `unknown` value shape.
These structural matches carry no action result. The final event and
execution record report a string shape from `E`.

On input `a`, the parser returns `null` at cursor 1. The first slot
is still observable, and the final shape is `unknown` because the ordered
match is incomplete. An AND rule with increasing self-edge selectors can
also observe a structural slot before an action runs on a later slot.
For `Top::AND{2}`, `abab` completes two groups. Input `aba` consumes the
first slot of the second group and reports an `unknown` final shape.
Dart can emit one slot event per action target when a matcher has several
targets. An ordered group still requires its remaining matcher steps.

## Rule paragraph members

A rule paragraph can contain several kinds of members:

| Member | Example | Meaning |
| --- | --- | --- |
| Regex slot | `/[A-Za-z_]+/` | match one local token or anchor. |
| Action edge | `-> Token[0] { ... }` | run action code for a matched local slot. |
| Helper chain action edge | `-> Token[0] .return(hash(...))` | compact method-chain form of a local-slot action edge. |
| Empty action edge | `-> Token` | dispatch to the target rule with default call behavior. |
| Blind-call edge | `=> Child` / `=> Child { ... }` | call another rule as part of the rule body without tying the body to one regex slot action. |
| Lifecycle block | `I { ... }` | run placement-specific setup or hook code. |
| Standalone entry block | `{ ... }` | Portable shorthand for `I { ... }` on all five backends. |
| Split/mark marker | `@capture_slice` / `@mark(body_start)` | request a backend-specific compatibility update; see the scope caveat below. |

Example:

```text
Name:AND /name/ /\s*=/ /[A-Za-z_]+/
 -> Name[1] {
   eq = match_text();
 }
 -> Name[2] {
   return(hash("kind", "name", "entry", entry_text(), "value", match_text()));
 }
```

The structure is:

- the rule starts at `Name:AND`
- `/name/` is the entry regex when a parent dispatches to `Name`
- `/\s*=/` and `/[A-Za-z_]+/` are later local slots
- `-> Name[1] { ... }` and `-> Name[2] { ... }` run when those local slots are the current match

## `I { ... }`: rule-entry setup and its portable shorthand

`I { ... }` remains the clearest explicit spelling. On all five backends, a block that begins a rule-body item
normalizes directly to the same lifecycle `I` node:

```text
Token:
 { set(meta, { "kind" : "token" }) }
 /[A-Za-z_]+/
 -> Token[0] { return(set_key(meta, "text", match_text())) }
```

The standalone block above has the same semantics as:

```text
Token:
 I { set(meta, { "kind" : "token" }) }
 /[A-Za-z_]+/
 -> Token[0] { return(set_key(meta, "text", match_text())) }
```

Normalization happens at the authored position and does not create a second lifecycle phase. It preserves the
block text, opening line, and the explicit twin's ActionIR interior spans. Action-edge, blind-call, resolved bare-
edge, function, callable, and nested blocks keep their earlier owners.

Repeated explicit and standalone entry blocks execute in authored order. Every current backend runs
both blocks below as one ordered `I` preamble rather than letting the second overwrite the first:

```text
Top::
 I { set(out, "first") }
 { return(cat(out, "-second")) }
 -> Done

Done:
 /()/
```

That fixture returns `"first-second"`. The shorthand works in OR/default and AND families, before, between, or
after zero, one, or two regex declarations, and beside another recognized same-line body item. A missing close,
stray close, or genuinely unsupported remainder diagnoses like the explicit twin. Existing serialized Rust
`PlainBlock` values remain readable but inert; new Rust source parsing no longer emits them.

The shorthand rollout is closed on Perl, Rust, Dart, Julia, Lua, and the self-hosted grammar. The recurring
contract executes the five backends through six runtime routes; `I` remains useful when explicit lifecycle intent
is clearer to a reader.

### Inspect lifecycle records in Perl

In the [semantic query envelope](../public-api/semantic-introspection.md#worked-semantic-query-patterns),
use `{"operation":"list","record_kinds":["lifecycle"]}`. These two Perl
specifications both expose `lifecycle:rule:Top:I:0`.

```spec
Top:: I { return(7) }
```

```spec
Top::
 I { return(7) }
```

With `source.detail` and the index's source ceiling set to `text`, each
record keeps the authored excerpt `I { return(7) }`. Its span begins at
the `I` on the corresponding line.

An explicit block and a bare block share the lifecycle marker `I` and
the same occurrence sequence, even on one line.

```spec
Top:: I { set(out, 7) } { return(out) } # entry setup
```

The excerpts for `lifecycle:rule:Top:I:0` and `lifecycle:rule:Top:I:1`
are `I { set(out, 7) }` and `{ return(out) }`. Each span starts at the
written marker or the opening brace and ends at the closing brace. The
same boundaries apply when a rule mode or regex precedes the block.

Fluent and marker-only members share that occurrence sequence.

```spec
Top::
 I
 I.return(7)
```

The first record has the excerpt `I` and an `unknown` value shape. The
second has the excerpt `I.return(7)` and a `number` value shape. A fluent
member's source includes the clauses attached to that member.

An adjacent action edge has its own source excerpt.

```spec
Top::
 I.return(7)
 /x/ -> Child { return(cat("edge", "!")) }
Child: /x/
```

With `edge` and `call` included in `record_kinds`, `edge:rule:Top:0`
points to `/x/ -> Child { return(cat("edge", "!")) }`. Its `cat` call
points to `cat("edge", "!")` inside the edge's action block.

### Early returns and observed shapes

For example, parsing `x` with this rule returns `true` before selecting a slot.

```spec
Top::AND
 I { return(true) }
 /x/ -> Top[0] { return("one") }
 E { return(["done"]) }
```

Perl's static rule default is an array of strings. Its observed execution
and final event both report `unknown` because compatible exits disagree.
A completed invocation with fewer selections than the action rule's minimum
also reports `unknown`. A successful `OR{2}` with two selections and an
array-valued `E` can retain its precise array shape. The semantic index
derives these shapes from static descriptors and the captured events.

### Header-line blocks and following items

Rust accepts lifecycle blocks on the rule header, including blocks whose closing brace is on a later line.
Recognized items after the closing brace remain part of the rule, and comments can end that line:

```text
{{#include ../../../../examples/header-lifecycle-items.spec}}
```

Run the example after building the Rust CLI:

```sh
rust/target/debug/linkedspec-rust --spec-file examples/header-lifecycle-items.spec --input xy
```

It returns `"header-tail"`. The initializer sets `message`, `/x/` selects the action, and `Done` matches `y`
before the action returns the concatenated text. Writing the block as `{ ... }` without `I` has the same
entry-lifecycle meaning.

Unsupported text after that block must not disappear just because the block began on the header. Both of
these Rust specifications fail validation before execution:

```text
Top:: I { return("ok") } @unexpected
 /x/
```

```text
Top::
 I { return("ok") } @unexpected
 /x/
```

The validation error identifies `Top`, the unsupported text and its source line. For a multiline block,
the suffix belongs to the closing-brace line. The same rule applies to the standalone `{ ... }` spelling.
A compact multiline call also rejects unsupported text at its closing line, during parsing:

```text
Top:: I.return(
 "ok"
) @unexpected
 /x/
```


Use `I { ... }` for state that belongs to one invocation of the rule.

Typical uses:

- initialize accumulators
- initialize a child-result scalar such as `retv`
- initialize metadata that all return paths should share
- start a capture slice when the rule should begin with a known boundary

Example:

```text
Token: /[A-Za-z_]+/
 I {
   set(meta, { "kind" : "token" });
   text = lowercase(trim(entry_text()));
   return(set_key(meta, "text", text));
 }
```

`I { ... }` is usually the right place for initialization because it runs before later action-edge logic needs those variables. It is also the right place to transform the entry match of a dispatched child rule, because `entry_text()` and `entry_group(...)` are available there.

## Action edges: `-> Rule[selector] { ... }`

Action edges attach code to one regex slot declared by their named target rule. The enclosing rule
owns selection/action orchestration; the target rule owns the regex and retains its lifecycle code.

Example:

```text
Name:AND /name/ /\s*=/ /[A-Za-z_]+/
 -> Name[1] {
   eq = match_text();
 }
 -> Name[2] {
   return(hash("kind", "name", "separator", eq, "value", match_text()));
 }
```

Here `Name[2]` refers to the third regex slot in the rule. Slot numbering is zero-based, and `match_text()` reads the current local slot. When the rule is reached through a parent `-> Name` dispatch, the first regex (`/name/`) is the entry match and is available through `entry_text()`.

The Perl reference also accepts a named regex member and selector:

```text
Name:AND
 key = /name/
 separator = /\s*=/
 value = /[A-Za-z_]+/
 -> Name[separator] { eq = match_text() }
 -> Name[value] { return(hash("value", match_text())) }
```

`Name[2]` follows authored position; `Name[value]` follows stable exact identity if declarations are reordered.
Both retain their authored selector kind across all five backends and six runtime routes. The dot before a fluent
method chain remains mandatory after every selector form.

In Perl, Rust, Dart, and Julia semantic queries, numeric and named selectors both produce an `indexed`
edge related to its resolved slot. At `text` source detail, the slot and edge
excerpts show the exact authored name. For example:

```spec
Top::|
 -> Child[second] { return(7) }

Child:OR
 /x/
 second = /y/
```

Input `y` returns `7`. The edge selects `regex:rule:Child:1` and the slot
observation retains `second = /y/` as source. Reordering the declarations
moves the slot's ordinal while `Child[second]` still targets the same named
matcher. The response uses the existing v1 records and relations.

In Julia, `-> Child` projects a `direct` edge to the rule. `-> Child[0]`
projects an `indexed` edge with a regex-slot target shape. The same text
inside a regex, action string, or comment is ordinary member content.
For `-> Child|Peer[second]`, each rule resolves `second` independently.
The edge records share their authored excerpt, and each `selects_regex`
relation points to that rule's public slot when the matcher is retained.

Use an action edge when:

- the rule should transform the current match into a value
- the action needs `match_text()`, `match_group(...)`, or source-location helpers for the current local slot
- the action should call another rule and store the returned value
- the action should return the final payload for the rule

Action bodies should use helper statements:

```text
name = match_text();
push(items, retv);
return(hash("kind", "name", "value", name));
```

Prefer those forms over raw Perl assignment, push, and return statements in new examples.

### Multiple Perl matchers on one line

```spec
Top::|
 -> Child[second] { return(7) }

Child:OR /x/ second=/y/
```

Input `y` selects `Child[1]` and returns `7`. The static slot records have
separate byte ranges for `/x/` and `second=/y/`. The captured slot event
resolves to the same `second=/y/` range. These ranges also apply when the
two declarations share a rule-body line. A regex operand inside a lifecycle
block stays in the block's expression.

<a id="multiple-rust-matchers-on-one-line"></a>

### Multiple Rust and Dart matchers on one line

```spec
Top::|
 -> Child[second] { return(7) }

Child:OR /x/ second=/y/
```

Input `y` selects `Child[1]` and returns `7`. A static query at `text`
detail gives `regex:rule:Child:0` the `/x/` excerpt and `regex:rule:Child:1`
the `second=/y/` excerpt. The observed selection points to the exact
second range. Separate positions also distinguish repeated literals such
as `/x/ /x/`. Each matcher on a shared line has its own source extent.
A matcher that anchors only cross-rule actions is filtered. Other
structural matchers on the line keep their source ranges.

### A named matcher after a block

```spec
Top::|
 -> Child[second] { return(7) }

Child:OR /a/ /x/ -> Other[0] { return(5) } second = /β/
Other:OR /q/
```

Julia and Dart resolve `second` to `Child[2]`. On input `β`, `Top`
returns `7` and records selection of that matcher. The action block
belongs to `/x/`, and `second = /β/` is the following declaration.
A declaration can also follow an explicit or bare lifecycle block.
Julia and Dart semantic queries accept `Child[second]` directly and
give the selected matcher the exact `second = /β/` source span.

The compiled event identifies `Child[2]`. The static `selects_regex`
relation points to `regex:rule:Child:1` because the anchor `/x/` is
filtered from the public slot records. The same relation can be queried
from a Julia index built from text or UTF-8 bytes.

With `Peer:OR second = /δ/ /r/` and an edge `-> Child|Peer[second]`,
the graph also selects `regex:rule:Peer:0`. On `β`, Julia's loaded,
reconstructed, generated-plan, and emitted executions still select
the exact `second = /β/` source. Both edge relations and that observed
source are available over MCP decoded dispatch and stdio.

## Method-chain action edges

Short helper-only action edges can be written as method chains.
Whitespace after `->` is optional; examples usually include a space for readability,
but compact forms such as `->Item.push` and `Top::->Item.push` are valid.

Example:

```text
/[A-Za-z_]+/ -> Name[0]
  .set(text, lowercase(trim(match_text())))
  .return(hash("kind", "name", "text", text));
```

This lowers through the same helper surface as the block form:

```text
/[A-Za-z_]+/
-> Name[0] {
  text = lowercase(trim(match_text()));
  return(hash("kind", "name", "text", text));
}
```

Use chains when they stay short. Use blocks when the rule contains branching, multiple updates, or examples meant to teach the shape.

Action-edge continuations are also portable when they stay edge-scoped:

```text
-> Item .push
-> Item .push(items)
-> Item .if(on).push(Item, items).else().return_undef().endif()
-> Item[1] .return(array("?items:", copy(Item)))
```

`-> Item .push` dispatches the matched child and appends the child rule return to the
current rule accumulator named after the current rule. `-> Item .push(items)` dispatches
the same child and appends the child return to the `items` accumulator. `.push(Item, items)`
is the explicit child-and-target form used inside fluent flow chains. `-> Item[1] .return(expr)`
returns `expr` for that action edge without separately dispatching the close-edge child.

Action edges can also use receiver-fluent attached `when/otherwise` blocks when a short conditional payload is
clearer than a full structured block:

```text
-> Item.when(is_defined(retv)) {
  return(retv)
}.otherwise {
  return("missing")
}
```

The no-dot fallback tail is equivalent:

```text
-> Item.when(is_defined(retv)) {
  return(retv)
} otherwise {
  return("missing")
}
```

Lifecycle markers accept the same branch shape, for example `I.when(cond) { ... }.otherwise { ... }`.
They also accept compact receiver chains for short ordered lifecycle statement lists:

```text
token : /[A-Za-z_]\w*/
 I.set(text, lowercase(entry_text()))
  .return(hash("kind", "token", "text", text))
```

Spaces and tabs may appear between a fluent method name and its argument list. For example, `I.return ([])`
and `I.return([])` both mean `return([])`. Rust also preserves this spelling on action, blind and bare edges and
continued chains. It is useful when aligning compact calls in tabular grammar sources; the dot before the
method remains required. Rust reports an unterminated compact argument list as a parse error, rather than
silently treating the unfinished call as parameterless.

```text
Top::
 I.set (message, "ok").return (message)
 /x/
```

The `Top` example is equivalent to `I { message = "ok"; return(message) }`: each method in the
chain executes as a lifecycle statement for the receiver marker.

### Literal parentheses in compact calls

Rust, Perl and Dart find argument boundaries without counting parentheses inside single-quoted, double-quoted
or supported regex-helper literals. Escaped quotes stay inside their literal and decode according to the
[DSL string value rules](values-containers-and-flow-helpers.md).
Nested calls, multiline lifecycle arguments and attached `.when(...)` conditions use the same boundary rule.
Division calls such as `/(9, 3)` retain their existing call syntax.

```text
{{#include ../../../../examples/compact-fluent-literals.spec}}
```

After building the Rust CLI as described in the Rust guide, run:

```sh
rust/target/debug/linkedspec-rust --spec-file examples/compact-fluent-literals.spec --input x
```

The initializer returns `[")", "(", ")(", "é🦀)(", ")(", true, true]`. A closing parenthesis
inside a literal cannot end the argument list, and an opening one cannot turn the call into a parameterless
call. An unfinished list still reports its source line as a parse error.

Run the same authored example with the Perl CLI:

```sh
perl bin/linkedspec --spec-file examples/compact-fluent-literals.spec --input x
```

Perl returns the same strings with predicate values `1, 1` in place of Rust's `true, true`.
This preserves the existing predicate representation on each backend. Compact regex arguments also work
on action, blind and bare edges, and inside attached conditions:

```text
Top::
 I.when(matches(")", /\)/)) { return("yes") }.otherwise { return("no") }
 /x/
```

On input `x`, this initializer returns `"yes"`. An unfinished compact argument list is rejected with its
source line; it cannot silently become a parameterless call. Generated Perl source retains the same
behavior when independently loaded and reused.

Dart runs the same authored compact example:

```sh
bash tools/run_dart_project_data.sh run dart/bin/linkedspec_dart.dart --spec-file examples/compact-fluent-literals.spec --input x
```

It returns `[")","(",")(","é🦀)(",")(",true,true]`. Dart preserves spaces and tabs
between the method name and `(`, nested arguments, and multiline arguments on
lifecycle, action, blind and bare-edge calls. Lifecycle and action `.when(...)`
conditions may span lines and retain their body and otherwise branch. A call that
opens `(` must close it. Programmatic parsing raises `SpecParseException` with the
opening call's source line; the CLI rejects the malformed source.
Bare method calls and explicit empty argument lists keep their existing meanings.

Literal whitespace is meaningful. This Dart initializer returns `"a\n  ("`,
including the two spaces before the parenthesis:

```text
Top::
 I.return("a
  (")
 /x/
```

The braced form preserves those spaces too. Grouped/class regex operands may span
lines, and division calls retain their own argument boundary even when a rule
regex follows the compact call. Closing-line successor elements retain their source
lines. JSON-restored specs, generated plans and independently loaded emitted Dart
libraries retain the tested values on repeated execution. This focused repair leaves
broader backend admission and the separate invalid-suffix limitation open.

Julia uses the action delimiter scanner for compact arguments on
lifecycle, action, blind and bare edges, for body and continuation calls, and
for attached lifecycle and action conditions. Quotes, escapes and regex
literals keep their parentheses inside the argument. This inline header
returns `["(", ")", true, 4]` on empty input:

```text
Top:: I.return(["(", ")", matches("{/", /\{\//), /(8, 2)])
```

The slash in the subject stays next to the brace, including when the call is
written on the rule header. A separate line works the same way:

```text
Top::
 I.when(matches(")", /\)/)) { return("yes") }.otherwise { return("no") }
```

This returns `"yes"` on empty input.

Multiline calls retain whitespace inside quoted and slash-delimited operands.
The opening line owns the compact call. A body element after the closing
parenthesis belongs to the line on which it appears. This example returns
`"a\n  ("` on input `x`:

```text
Top::
 I.return("a
  (") /x/
```

An unfinished argument list reaches validation as malformed body syntax at
the opening line. In the following source, validation reports line 2 and the
parser still identifies the separate `Next` rule:

```text
Top::
 I.return("unfinished
Next: /x/ I.return(")")
```

An action-edge continuation keeps a multiline argument together. This rule
returns `"é\n  )"` for input `xy`:

```text
Top::
 /x/ -> Child
 .return("é
  )")
Child: /y/
```

Native and staged parsing agree with a JSON-restored `SpecFile` on these
compact calls. The file loader, both CLI source options, the generated rule
plan, and a separately loaded emitted Julia module produce the same values.
The semantic index exposes a compiled plan for accepted source. For unfinished
source, it records the validation error with the same opening line and text
reported by the file API. The CLI exits with status `1` and reports
`parser compilation failed`.

### Unsupported rule-body suffixes

Julia keeps unrecognized text after a valid rule member for validation. For
example, this rule reports `unrecognized body syntax at line 1: unexpected`:

```text
Top:: /x/ -> Top { return("ok") } unexpected
```

A comment at the same position is accepted:

```text
Top:: /x/ -> Top { return("ok") } # comment
```

The same check applies after regexes, edge actions, lifecycle blocks and
dot calls. A multiline member uses the line where its suffix appears.
Malformed method names such as `.Töp()` and `.Top-Rule()` are reported in
full. Julia retains the existing ASCII method-name grammar.

When an initial action has a syntax error and a header-shaped suffix follows,
Julia reports the earlier action diagnostic during validation. The parsed
source still retains the suffix. A valid action followed by a header-shaped
suffix reports the ordinary unrecognized-body error.

Rust reports an unsupported suffix following an ordinary rule member as a
source parse error. The rule parser and file-loading APIs report the physical
line and the unrecognized text. For example, this source reports
`parse error at line 1: unsupported rule body remainder: @unexpected`:

```text
Top:: /x/ E { return("ok") } @unexpected
```

The primary Rust CLI exits with status `1` and reports `parser compilation failed`.
Replace the suffix with a comment and the same rule returns `"ok"` for input `x`:

```text
Top:: /x/ E { return("ok") } # comment
```

For a multiline member, the error uses the physical closing line. The parser
accepts supported members and comments after a closing delimiter. Suffixes after
braced initial (`I`) blocks retain their existing validation-stage diagnostic.

### Regex braces in rule blocks

Perl, Rust, Dart, Julia and Lua support slash-delimited pattern operands containing braces. The example below keeps each
`}` in `/}/` inside its surrounding rule block. Escaped slashes, character classes and quantifiers retain
their original text. These operands work in explicit lifecycle blocks, standalone `{ ... }` entry blocks, action
blocks, blind-call blocks, bare-edge blocks and nested blocks.

```text
{{#include ../../../../examples/regex-brace-blocks.spec}}
```

Run this example with Perl:

```sh
perl bin/linkedspec --spec-file examples/regex-brace-blocks.spec --input x
```

It returns `[1,1,1,1,0,4,"é🦀}"]`. The first four patterns match, the fifth does not, and `/(8, 2)` is
numeric division rather than a regex literal. Perl predicates retain their existing `1`/`0` representation.

Perl also preserves literal closing braces after a comma in a grouped regex.
The brace in `/(a,b),c}/` follows the first group. The brace in `/(a,b),(c})/`
is inside the second group. Both patterns match `a,b,c}`.

```spec
Top:: I { return([comma("a,b,c}"), matches("a,b,c}", /(a,b),(c})/), /(8, 2)]) }
fn comma(value) { return(matches(value, /(a,b),c}/)) }
```

This example returns `[1,1,4]` through the primary Perl command and the
generated parser.

Run the same file with Rust:

```sh
rust/target/debug/linkedspec-rust --spec-file examples/regex-brace-blocks.spec --input x
```

Rust returns `[true,true,true,true,false,4,"é🦀}"]`. Both backends preserve multiline quoted text and
patterns, including physical CRLF line endings. Rust's reconstructed and generated parsers retain the result.
Dart runs the same file through its ordinary command:

```sh
bash tools/run_dart_project_data.sh run dart/bin/linkedspec_dart.dart --spec-file examples/regex-brace-blocks.spec --input x
```

Dart returns `[true,true,true,true,false,4,"é🦀}"]`. Its explicit and shorthand entry
blocks, action/blind/bare-edge blocks and nested conditions retain regex braces:

```text
Top::
 I { if(true) { return(matches("}", /(})/)) } }
 /x/
```

This returns `true`. Whitespace-prefixed grouped operands such as `/ (}) /x` also
retain their braces. Multiline pattern and quoted-text state survives collection;
LF and CRLF source keep the existing normalized block-source and opening-line
contract. Programmatically constructed specs, JSON-restored specs, generated plans
and emitted Dart libraries retain the tested values, including repeated emitted
invocations. A missing block close or a close before its opener is rejected.
A division call in one block cannot borrow its slash delimiter from a later rule's
pattern. Genuine multiline grouped patterns keep their regex precedence.
Dart's compact fluent argument handling has separate known limitations; this block
support does not establish broader backend admission.

A pattern can also be bound and reused:

```text
I { pattern = /}/; return(matches("}", pattern)) }
```

Quoted text may contain braces without changing block depth; Perl comments may also contain braces.
Missing block closes reject with diagnostic context. Generated Perl source preserves the
same result when loaded independently, including in a fresh process and on repeated invocation.

Rust accepts a semicolon between a numeric division call and a following brace-pattern binding:

```text
I { a = /(8, 2); pattern = /}/; return([a, /(8, 2), matches("}", pattern)]) }
```

This returns `[4,4,true]`. An authored newline can also separate the statements:

```text
{{#include ../../../../examples/compound-slash-braces.spec}}
```

```sh
rust/target/debug/linkedspec-rust --spec-file examples/compound-slash-braces.spec --input x
```

The same source runs through the Dart file CLI:

```sh
bash tools/run_dart_project_data.sh run dart/bin/linkedspec_dart.dart --spec-file examples/compound-slash-braces.spec --input x
```

This example returns `[4,true]`: the first slash starts numeric division, and the next starts the pattern.
The same body works in lifecycle, standalone, action, blind, bare and nested blocks. Grouped multiline
patterns keep their regex meaning. Reconstructed and independently emitted Rust parsers preserve these
results; genuinely missing block closes still reject. Broader backend admission remains separate.

Dart also keeps division and a brace pattern separate inside one argument list:

```text
Top:: I.return([/(8,2), matches("}", /}/)]) /x/
```

This returns `[4,true]`. The same operands can form an attached condition:

```text
Top:: I.when(and(/(8,2), matches("}", /}/))) { return("yes") }.otherwise { return("no") } /x/
```

This returns `"yes"`. A complete pattern such as `/(x),abc/` or `/(8,2);x/`
keeps its comma or semicolon inside the pattern, including beside a division
call. Quoted operands and multiline patterns retain their literal contents;
meaningful spaces after a physical newline are preserved. Missing or extra
outer block braces still reject with their existing unmatched-brace diagnostic.
These Dart examples retain their values through SpecFile JSON restoration,
generated plans and independently loaded emitted libraries on repeated calls.

Julia runs both shared files through its ordinary file command:

```sh
bash tools/run_julia_project_data.sh --project=julia julia/bin/linkedspec_julia.jl --spec-file examples/regex-brace-blocks.spec --input x
bash tools/run_julia_project_data.sh --project=julia julia/bin/linkedspec_julia.jl --spec-file examples/compound-slash-braces.spec --input x
```

The results are `[true,true,true,true,false,4,"é🦀}"]` and `[4,true]`.
A grouped character class can include a closing parenthesis and a brace.
This initializer returns `true` on input `x`:

```text
Top:: I { return(matches("}", /([})])/)) } /x/
```

The same operand works in standalone, action, blind and bare-edge blocks
and nested conditions. A multiline pattern preserves internal whitespace
and CRLF. A following rule member keeps its physical source line. Native,
staged and JSON-restored specs retain the same source and execute to the
same values as the generated rule plan and a separately loaded emitted module.

A missing structural close still produces `rule 'Top' has unbalanced braces: 1 unmatched open`:

```text
Top::
 I { return(matches("}", /}/))
```

The file loader and semantic index report this validation error. The CLI
exits with status `1` and reports `parser compilation failed`.

Lua preserves regex braces in the source of an action edge. This example
returns `true` on input `xy`:

```text
Top::
 /x/ -> Child { return(matches("}", /}/)) }
Child: /y/
```

Lua's lifecycle validator distinguishes regex braces from actual block
delimiters. This compact initializer returns `true` on empty input:

```text
Top:: I.return(matches("}", /}/))
```

Native and JSON-restored specs report the first lifecycle block with unmatched
structural braces.

Lua preserves quoted slashes in an action on the rule header. The subject
remains `"{/"`, and this initializer returns `true` on input `x`:

```text
Top:: I.return(matches("{/", /\{\//)) /x/
```

Moving the initializer and its following regex to the next line gives the same
result.

In Lua action code, a semicolon can separate numeric division from a statement
that uses a regex. This edge returns `[4,true]` on input `xy`.

```text
Top::
 /x/ -> Child {
  a = /(8, 2); return([a, matches("}", /}/)])
 }
Child: /y/
```

Commas still separate arguments, including when division and a regex appear
in the same list. A comma inside a complete grouped pattern such as
`/(x),abc/` remains literal.

Lua keeps assignments inside a same-line block. Here `a` is an action
variable, and the rule has a named regex slot `head`. On input `x` it returns
`4`.

```text
Top:: I { a = /(8, 2); return(a) } head = /x/
```

An unclosed Lua edge or attached handler reports a parse error at the line
where its block opens. The brace inside the regex below is part of the pattern.

```text
Done: /x/
Top::
 -> Done { return(matches("}", /}/))
```

The Lua `parse_spec` API reports
`SpecParseException(line 3): unclosed action edge block`. Adding the final
structural brace lets the action return `true` on input `x`.

Compact Lua fluents can contain a division call followed by a rule regex.
This initializer returns `4` on input `x`.

```text
Top:: I.return(/(8, 2)) /x/
```

An unfinished call such as `Top:: I.return(7` raises
`SpecParseException(line 1): unclosed arguments for fluent .return`.
An authored `.return()` still has zero arguments.

Lua braced blocks preserve the physical newline and the spaces inside a
quoted string. On input `x`, this initializer returns `"alpha\n  }beta"`
in JSON:

```text
Top:: I { return("alpha
  }beta") } /x/
```

The quoted brace belongs to the string. The following rule regex is on line
2, where the block closes. Diagnostics for later members use their
physical source lines.

The equivalent compact Lua initializer preserves the same string and line
boundary. This also returns `"alpha\n  }beta"`.

```text
Top:: I.return("alpha
  }beta") /x/
```

Literal whitespace stays significant in multiline regex arguments too.
Indentation around ordinary arguments is still formatting.

The two shared files return `[true,true,true,true,false,4,"é🦀}"]` and
`[4,true]` on PUC Lua 5.4.8 and LuaJIT. To run them with LuaJIT:

```sh
bash tools/run_lua_project_data.sh luajit lua/bin/linkedspec-lua --spec-file examples/regex-brace-blocks.spec --input x
bash tools/run_lua_project_data.sh luajit lua/bin/linkedspec-lua --spec-file examples/compound-slash-braces.spec --input x
```

## Lua fluent continuations

Lua attaches a continued fluent chain to the preceding edge or lifecycle
marker. This action still belongs to `-> Done` when the edge starts on the
rule header. On input `x`, the rule returns `7`.

```text
Done: /x/
Top:: -> Done
 .return(7)
```

A blank line can separate the edge from the next method. A comment on its
own line, another body member, or a closed action block ends the
continuation. A continued initializer still runs during rule
initialization. This rule also returns `7` on input `x`.

```text
Top:: I
 .return(7) /x/
```

In `Top:: /x/ .return(7)`, the method has no edge or marker. Lua's
`parse_spec` preserves the method and its arguments for inspection.
`validate_spec` and the default compiler report a `SpecValidationException`
at line 1, where the detached chain begins.

## Empty action edges

An empty action edge is a compact call shape:

```text
-> Child
```

The edge dispatches the child. In a single-choice rule (`Top::|`), a successful
empty edge yields null when the parent has no explicit return or `E` block.
The child still matches and advances the cursor. Focused examples cover Perl,
Rust, Dart, Julia, Lua 5.4 and LuaJIT.

```spec
Top::|
 -> Child[1]
Child:OR
 /a/
 /b/
 -> Child[0] { return("edge") }
 E { return("exit") }
```

On input `bb`, the edge selects the child's second slot, the child matches
the second `b`, and the final cursor is `2`. The parent returns null.
Replace the edge with `-> Child[1] { return(call(Child)) }` to return `"exit"`
at the same cursor.

To keep the empty edge and use the child's result at finalization, add this
block to `Top` after the edge:

```spec
 E { return(cat("parent-", retv)) }
```

On `bb`, `retv` contains `"exit"`, so `Top` returns `"parent-exit"` at cursor
`2`. If you use an older emitted Perl parser, regenerate it to carry the
child result through this path.

Try the same child under different parent rules from the repository root.

```bash
perl -Iperl bin/linkedspec --spec-file examples/single-choice-empty-actions.spec \
  --top-rule ParentEnd --input bb
```

| Top rule | Input | JSON result |
|---|---|---|
| `IndexedEmpty` | `bb` | `null` |
| `NamedEmpty` | `bb` | `null` |
| `UnindexedEmpty` | `aa` | `null` |
| `ExplicitParent` | `bb` | `"exit"` |
| `ParentEnd` | `bb` | `"parent-exit"` |
| `RepeatedEmpty` | `bb` | `[]` |

The shared manifest `tests/lifecycle/empty-single-choice.json` uses that spec
for all six runtime variants and checks the exact JSON line, stderr and exit
status.

When the parent needs to inspect or reshape the child result, use the explicit helper form instead:

```text
-> Parent[0] {
  retv = call(Child);
  return(hash("kind", "parent", "child", retv));
}
```

The explicit form is better for public examples because it shows where the child result goes and how the return payload is shaped.

## Grouped action-edge targets

One action block can be **shared across several target rules** by joining the targets with `|`:

```text
-> RuleA | RuleB { ... }
```

The shared block is bound to every listed target, so the same action runs for whichever target the dispatch resolves to. Use this when two (or more) alternative child rules should be handled identically and duplicating the block would be the only other option.

Grouped action-edge targets require that shared `{ ... }` block. The block-less form `-> RuleA | RuleB` is invalid; use separate edges when there is no shared action to factor.

A compact grouped-edge example is a lexer-like rule where two child tokens
return the same normalized payload:

```text
token::
-> quoted_string | bare_word {
  return(hash("kind", "token", "text", retv));
}
```

Here the identical cleanup-and-return code applies whether the dispatch lands on
`quoted_string` or `bare_word` - the targets are alternatives, and the block sees
whichever child result was produced. Use grouped targets when:

- two or more alternative child rules need the **identical** action, and
- duplicating the block would otherwise be the only way to express it.

The grouped-target form is defined in the
[Formal `.spec` Grammar §3.2](../appendix/formal-grammar.md).

## Blind-call edges

Blind-call edges use `=>`:

```text
=> Child
```

Whitespace after `=>` is optional; `=>Child` is the same edge written compactly.

They are often used in ordered wrapper rules:

```text
Wrapper::AND
 I { retv = undef; }
 => Header
 => Body
 => Trailer
 LX { return(retv); }
```

Use this family when the rule needs a child-rule call as part of the body rather than one local regex-slot action.

The full parser-orchestration model for `=>`, including rule-label semantics and post-call processing, is documented in [Blind Calls and Parser Orchestration](../user-model/blind-calls-and-parser-orchestration.md).

In new public examples, prefer the more explicit child-result pattern unless the rule is specifically teaching blind-call behavior:

```text
retv = call(Child);
push(children, retv);
```

That pattern makes the dataflow visible.

## Local match variables inside action placement

Action and local lifecycle code can read match-local context through helper methods.

Prefer:

```text
entry_text()
entry_group(0)
entry_groups()
entry_line()
entry_col()
match_text()
match_group(0)
match_line()
match_col()
```

over raw variables such as `LMATCH`, `IMATCH`, or manual capture-list indexing in new public examples.

Use `entry_*` helpers when code wants the match that entered the current rule, typically from `I { ... }` in a dispatched child. Use `match_*` helpers when an action is about the current local slot being processed. The [Source Boundary Helper Reference](source-boundary-helper-reference.md) documents the exact `entry_*` and `match_*` families.

A rule's implicit accumulator starts fresh for each invocation. For example,
if `Middle` collects `"x"` on its first call and reaches EOF on its second call,
two direct calls return `[["x"],[]]`; the second call does not reuse the first
array. Rust now preserves this on native and generated-plan execution, including
restoration across consuming recursion. Rebuild Rust runtime consumers; existing
emitted source can be reused.

## `LS { ... }` and `LE { ... }`: local-slot hooks

`LS { ... }` and `LE { ... }` are advanced hooks around local slot processing in regex-driven handler shapes.

Practical model:

```text
local match found
LS { ... }
matching action edge runs
LE { ... }
continue matching
```

Use `LS { ... }` when code must run after the local match is known but before the action body for that slot. `@capture_gaps` installs the selected match before `LS`; unflagged native handlers preserve historical timing and can run `LS` before selection. With `@capture_gaps`, Dart, Julia, and the recorded PUC Lua 5.5/LuaJIT hosts advance the live cursor before LS and preserve explicit LS rewinds through the action or early return. For entry `/H/` and selected `/cat/` on `Hcat`, These backends and Perl report position `4` in LS and the caller. A broad `/(?<head>..)/` carrier on `αβ:cat` also returns one payload with gap `:` and span `[2,3)`, ending at position `6` without null suffixes. The bounded early-LS repair is targeted-checked on the recorded hosts; declared Lua 5.4 and complete portable admission remain separate. The required model distinguishes live cursor from committed gap boundary: LS sees the selected match end, an explicit `rewind_match_start()` in LS remains effective for the following action or early return, and only accepted post-LE completion commits the gap boundary. A repeated edge that finishes behind its selected end retains the existing `source_location_cursor_regression` error.

Use `LE { ... }` when code must run after local action processing for a slot and before the handler continues.

Important caveat: if an action body returns from the rule, later hook code in that same generated path does not get a chance to run. Do not rely on `LE { ... }` for cleanup that must happen after a `return(...)` action.

In repeated Perl AND, `LS` runs before each group attempt. `LE` runs after
each successful slot whose action falls through. An explicit return from
either hook gives the whole rule its value. An explicit edge action return
completes the current group and continues to `IT`.

```spec
Top::AND{1,2}
 I { seen = [] }
 LS { push(seen,["LS",cursor_pos()]) }
 LE { push(seen,["LE",match_text()]) }
 IT { push(seen,["IT",cursor_pos()]) }
 /x/
 /y/
 E { return(copy(seen)) }
```

On `xy`, this returns `[["LS",0],["LE","x"],["LE","y"],["IT",2],["LS",2]]`.
On `xyx`, the trailing `x` also adds `["LE","x"]`. The last attempt is
incomplete, so only the first group reaches `IT`. You can also write `IT`
after the regex declarations in this Perl rule.

Example:

```text
Delimited:AND
 I {
   body = undef;
   body_text = undef;
 }
 /\{/
 /[^}]+/
 /\}/
 -> Delimited[0] {
   mark_here(body_start);
 }
 -> Delimited[1] {
   body_text = match_text();
 }
 -> Delimited[2] {
   body = capture_from(body_start);
   return(hash("kind", "delimited", "body", body));
 }
```

The opener action records the boundary after `{`, and the closing action reads
from that saved boundary to the current local-match edge. The middle action keeps
the body slot explicit in this consume-mode pattern. If you use the marker form
`@mark(body_start)`, read it from a later slot; an action on the same slot should
not expect the newly written mark yet.

## Lifecycle blocks are statement blocks

Lifecycle blocks should be written as statement blocks: use assignments and helper calls for side effects, and use `return(...)` when the rule or action should produce a value. Do not rely on the ordinary value of the final statement in a lifecycle block.

```text
Example: /x/
 I {
   set(out, "from_i");
   set(ignored, "not_a_return");
   return(hash("out", out, "ignored", ignored));
 }
```

The final `set(ignored, ...)` statement mutates `ignored`; the result is produced by the explicit
`return(...)`. A top-level lifecycle `return(expr)` is different from `return(expr)` inside an
expression-valued block: the lifecycle form writes the surrounding rule/action return channel,
while the expression-valued block form yields only that local block's value.

An entry-only Perl Default rule returns null when `I` reaches its end.

```spec
Top::
 I { set(out, "INITIAL_VALUE") }
```

On input `x`, this runs the assignment and returns null. Adding `return(0)`
inside `I` returns zero. Some other Perl handler shapes can still surface
the final statement's value, so write an explicit return when the rule
needs to produce a value.

A Perl Default rule scans its own regex declarations even when its body
contains only patterns.

```spec
Top::
 /x/
```

On `xx`, the rule selects the slot twice and returns null at cursor 2.
On `y`, it returns null at cursor 0 with no slot selected. An action edge
such as `-> Part[1]` selects the declared slot on `Part`. For a Default
target with local regexes, no outgoing edges and no `E`, a plain edge
uses that entry for the target's `I` preamble and leaves the scan with
the caller. An explicit `call(Part)` starts the target's own scan at the
current cursor.

## `LX { ... }`: local exit and failure paths

`LX { ... }` is the local no-match or local failure hook for handler paths that otherwise default to `return undef`.
On Perl's single blind OR handler (`|` with `=>` choices), it instead runs for an
accepted choice; `E` is the all-miss exit. Make the intended return explicit.
Word `OR` selects repetition, so use `|` for the single-choice example below.

Example:

```text
MaybeName:|
 I { set(meta, { "kind" : "maybe_name" }); }
 LX {
   return(hash("kind", "missing_name"));
 }
 /[A-Za-z_]+/
 -> MaybeName[0] {
   return(set_key(meta, "name", match_text()));
 }
```

In regex-driven single-choice handlers, `LX { ... }` can supply the failure
value. An authored `E` can supply the value after `LX` falls through.
The default miss value is null. The blind-OR placement above has its own
success/default behavior.

A Perl `|` rule with action edges and no `E` keeps a legacy fallback: if
`LX` runs without returning, the first action can still return a value.

```text
Top::|
 /x/ -> Top[0] { return("fallback") }
 LX { length(input_text()) }
```

This returns `"fallback"` on `y` with the cursor still at 0. No regex slot
was selected, and `recognize_once` reports a miss if it calls the rule.
Use an explicit `return(...)` in `LX` to supply the miss value directly.

In Rust, Dart, Julia, PUC Lua and LuaJIT, a required match failure in a non-repeating
AND action rule finishes through `LX`. An explicit `LX` return supplies the
result. If the hook is absent or falls through, the result is null and any
consumed prefix stays consumed. `E` runs only on paths that reach finalization.

```text
Top::AND
 /x/ -> Top[0] { set(flag, true) }
 /y/ -> Top[1] { return("action") }
 E { return("exit") }
```

On these runtimes, input `x` stops after the first slot and returns null at cursor 1.
Input `xy` returns `"action"` at cursor 2.

Perl, Rust, Dart, Julia, PUC Lua and LuaJIT apply the same miss path to a
non-repeating AND rule that uses its declared regex slots and a rule end block:

```text
Top::AND
 /x/
 /y/
 E { return("exit") }
```

Input `x` returns null at cursor 1. Input `xy` completes both slots and returns
`"exit"` at cursor 2. Add an explicit rule-level `LX` before the regexes if you
want to supply a result on failure.

Perl's non-repeating AND action handlers also end a required-slot miss at
`LX`. A non-returning `LX` can still emit a diagnostic output event:

```text
Top::AND
 LX { print("miss-hook") }
 /x/ -> Top[0] { set(flag, true) }
 /y/ -> Top[1] { return("action") }
```

Input `x` returns null at cursor 1 and delivers one `miss-hook` event to a
caller-supplied diagnostic sink. Input `xy` returns `"action"` at cursor 2.

A repeated Perl AND action rule runs `LX` at rule scope when it misses
its minimum. After satisfying the minimum, an exit before the maximum
runs `EX`, then `LX`, then `E` as each hook falls through. At the maximum,
the rule goes directly to `E`.

```spec
Top::AND{1,2}
 LX { print("miss-hook") }
 /x/ -> Top[0] { set(flag, true) }
 /y/ -> Top[1] { return("action") }
```

Input `x` returns null at cursor 1 and emits `miss-hook` once. Input `xyx`
retains the first group's result `["action"]` at cursor 3 and emits the same
event once. Input `xyxy` reaches the maximum and returns `["action","action"]`
at cursor 4. An explicit `LX` return supplies the rule value. Regenerate
standalone Perl parsers to apply these miss branches.

This is an advanced hook. A surprising `LX { ... }` can make a parser look successful when the intended behavior was failure. Document the intent when you use it.

## Per-regex `I` blocks in Perl AND rules

An `I` block immediately after a regex runs after that slot matches. It can be
the rule's only payload; an action edge is not required. For example, input `x`
returns `[7]`, while `y` returns null:

```text
Top:: I { return(call(Child)) }
Child:AND
 /x/ I { return(7) }
```

The per-regex `return` places its value in the rule's collection and execution
continues. This differs from an explicit action-edge return, which can exit the
rule. Each block sees its own slot's captures. Multiple blocks preserve their
authored slot order:

```text
Top::AND
 /(a)/ I { return(array(1,entry_group(0))) }
 /(b)/ I { return(array(2,entry_group(0))) }
```

Input `ab` returns `[[1,"a"],[2,"b"]]`; input `ac` returns null because the second
required slot fails. AND consumes in order, so a later miss does not automatically
undo an earlier match. Regex slots without an I-block are still required and add
no lifecycle item. An empty I-block still matches its regex and currently collects
null. Reusing a parser or loading an emitted module preserves these distinctions.

Per-regex payloads run before LS, the selected action and LE for their slot.
They keep lifecycle ownership: descriptor action/blind counts and authored edges
are not inflated to activate the handler. Recognition admission checks the actual
slot payloads and rejects unsafe work before execution.

In a non-repeating Perl AND rule, an `E` block written after a regex is the
rule's finalizer. It runs after all required slots and their local hooks
complete. An earlier explicit action return ends the rule at that point.

Focused Perl verification covers literal return values, nested subroutine
returns, and authored variables that share the rule label. Public blind AND
generation uses the authored child calls and rule lifecycle. Wider backend and
canonical verification remain under `SESSION-STARTUP-READING.14`. The proof
commands are in `docs/knowledge/perl-and-per-regex-lifecycle-dispatch.md` and
`docs/knowledge/perl-and-icode-literal-and-state-corruption.md`.

## `IT { ... }`, `EX { ... }`, and `E { ... }`: iteration and finalization hooks

These lifecycle hooks are for collection-shaped or rule-finalization behavior. Their exact placement depends on the generated handler variant selected for the rule mode and rule body shape.

Practical model:

| Hook | Practical meaning | Common use |
| --- | --- | --- |
| `IT { ... }` | iteration item hook | customize what happens after one repeated item is accepted. |
| `EX { ... }` | repetition exit hook | customize what happens when a repetition stops after satisfying its minimum. In Rust, falling below the minimum is an ordinary no-match: e.g. `OR{2}` with one `/hello/` returns null through the direct-value API and adds nothing to the legacy accumulator (an otherwise empty result is `[]`). Consumed input is retained for caller recovery; EX/E do not override that minimum miss. A successful parse returning null remains distinguishable through recognition’s match boolean. |
| `E { ... }` | rule end/finalization hook | customize the final value for a completed handler path. |

In Perl, a repeated regex choice can use `E` after either its local regexes
or its action edges. The rule runs the finalizer once after satisfying its
minimum. It passes the last accepted match to `E`.

```spec
Top::OR{2,3}
 /x/
 E { return([match_text(),cursor_pos()]) }
```

On `x`, the rule returns null at cursor 1 because it needs two choices.
On `xx`, it returns `["x",2]` at cursor 2 after the matcher exhausts its
choices. On `xxx`, it returns `["x",3]` at cursor 3 when it reaches the
maximum. Moving `E` above `/x/` gives the same values. A bound of zero
reaches `E` without trying a choice.

For this Perl handler, a satisfied exhaustion can run `EX` before `E`.
An explicit `EX` return supplies the rule value. If `EX` falls through,
`E` runs next. At the maximum, Perl, Rust, Dart, Julia, PUC Lua, and LuaJIT
run `E` directly. A Perl `E` block without an explicit return keeps the action
collection for a rule with action edges. A rule with only local regexes
returns null in that case.

A Perl repeated choice can also contain only regexes. It still matches
its local slots up to the declared bound and returns null.

```spec
Top::OR{2}
 /x/
 /y/
```

On `xyx`, this rule selects slots 0 and 1 and stops at cursor 2. On `y`, it
consumes slot 1 and stops at cursor 1 below the minimum. A bound of
`OR{0,0}` stops at cursor 0 with no selected slots.

A regex choice with action edges also stops after a successful iteration
that leaves the cursor where it began. For example, on input `y`, this rule
returns `["action"]` at cursor 0 with one selected slot:

```spec
Top::OR{1,2}
 /x?/ -> Top[0] { return("action") }
```

Increasing the minimum to two makes this a miss at cursor 0. A zero
maximum returns `[]` without selecting a slot. If a matcher exhausts its
choices after meeting the minimum, an `EX` block without an explicit
return leaves the collected action results intact.

A repeated Perl AND rule counts complete groups of required slots.
When the rule meets its minimum, `E` can read the last slot that matched,
including a slot from an incomplete trailing group:

```spec
Top::AND{1,2}
 /x/
 /y/
 E { return([match_text(), cursor_pos()]) }
```

On `xy`, this returns `["y",2]`. On `xyx`, one group completes and the
last `x` also matches, so `E` returns `["x",3]`. On `xyxy`, the rule reaches
the maximum and `E` returns `["y",4]`. On `x`, the minimum is unmet and
the rule returns null at cursor 1. Put `E` above or below the regexes to
express the same finalization. After exhaustion at a satisfied minimum,
an explicit `EX` return supplies the rule value. If `EX` falls through,
`E` runs next.

Perl, Rust, Dart, Julia and Lua separate those terminal phases for repeated regex
AND.

```spec
Top::AND{1,2}
 EX { return(["EX",cursor_pos()]) }
 /x/
 /y/
 E { return(["E",cursor_pos()]) }
```

Input `xy` exhausts the matcher after one complete group and returns `["EX",2]`.
Input `xyxy` reaches the maximum and returns `["E",4]`. With `{0,0}`, the same
rule returns `["E",0]` before trying a group. A one-regex group with
`{0,0}` also reaches `E` at cursor 0. Input `x` with the original
bounds misses at cursor 1 because the first group is incomplete.

A repeated Perl AND rule can return from `IT` after a complete local group.

```spec
Top::AND{1,2}
 /x/
 /y/
 IT { return([match_text(),cursor_pos()]) }
```

On `xyxy`, `IT` returns `["y",2]` after the first group. On `x`, the rule
returns null at cursor 1. The same results apply with `IT` before the regexes.

In Perl, non-repeating AND action handlers run their end block after all
required slots succeed. The end block can read the last local match:

```spec
Value::AND
 I { seen = [] }
 /a/
 /b/
 -> Value[1] { push(seen, match_text()) }
 -> Value[0] { push(seen, match_text()) }
 E { return([copy(seen), match_text(), cursor_pos()]) }
```

Input `ba` returns `[["b","a"],"a",2]`. Input `b` fails at the second
required slot and returns null at cursor 1. An explicit action return exits
before the end block.

For a single required slot, the action can pass its result through a binding:

```spec
Value::AND
 /x/ -> Value[0] { set(out, match_text()) }
 E { return([out, match_text(), cursor_pos()]) }
```

Input `x` returns `["x","x",1]`. Input `y` misses at cursor 0 and returns null.

Recognition validation follows these two paths. A required-slot miss can
finish its transaction in `LX`, and a successful sequence can finish in `E`.

```spec
Top::AND
 I {
   tx = recognition_checkpoint();
   matched = recognize_once(tx, call(Probe));
 }
 /x/
 -> Top[0] { length(input_text()) }
 LX { recognition_rollback(tx); return(0) }
 E { recognition_rollback(tx); return(7) }

Probe:AND
 I { return(7) }
 /p/
```

Input `px` returns `7` through `E`. Input `p` misses `/x/` and returns `0`
through `LX`. A return from an earlier action also ends the rule, so that
path must complete its transaction before returning.

In a Perl Default rule with action edges, `E` runs when the dispatch loop
finishes. An authored `LX` runs first. An explicit return from `LX` or an action
ends the rule immediately.

```spec
Top::
 I { seen = [] }
 /x/ -> Top[0] { push(seen, match_text()) }
 E { return([copy(seen), match_text(), cursor_pos()]) }
```

Input `xx` returns `[["x","x"],"x",2]`. Input `y` completes with no accepted
match and returns `[[],null,0]`.

A recognition transaction can complete in `E` on this exhaustion path. If
`LX` or an action returns while a transaction is active, that earlier path
needs its own commit or rollback.

A Perl Default rule with zero regexes and edges can return through `LS`,
`EX`, `LX`, or `E`. After `I`, the authored phases run in that order. An
explicit return ends the rule at that block. `LE` and `IT` require an
accepted match.

```spec
Top::
 I { seen = [] }
 LS { push(seen, "LS") }
 EX { push(seen, "EX") }
 LX { push(seen, "LX") }
 E { return([copy(seen), match_text(), cursor_pos()]) }
```

On input `x`, this returns `[["LS","EX","LX"],null,0]`. An `E` block used
solely for side effects yields null on fallthrough.

A Perl Default rule with `E`, local regexes and zero outgoing edges scans
those local slots. `LS` runs for each attempt, followed on a match by `LE`
and `IT`. Exhaustion runs `EX`, `LX`, and `E` in order. In an ordinary
parse, a match with no cursor advance completes the scan after its local
hooks. Inside recognition, that iteration raises
`recognition_zero_progress_repetition`.

```spec
Top::
 I { seen = [] }
 LE { push(seen, match_text()) }
 /x/
 E { return([copy(seen), match_text(), cursor_pos()]) }
```

Input `xx` returns `[["x","x"],"x",2]`. Input `y` returns `[[],null,0]`.
When a parent edge selects a child slot, the child's local scan starts
at the cursor left by that entry match. `entry_text()` retains the incoming
match throughout the rule.

A regex-driven Perl `|` rule can finalize after a single choice. On a
match, the selected action and `LE` run before `E`. On a miss, `LX` runs
before `E`. An explicit return from the action or `LX` ends the rule early.
When the rule has zero outgoing edges, its local regex slots supply the
candidates.

```spec
Top::|
 /x/
 E { return([match_text(),cursor_pos()]) }
```

Input `xx` returns `["x",1]`. Input `y` returns `[null,0]`.

Example:

```text
Items:*
 I {
   items = [];
   item = undef;
 }
 /[A-Za-z_]+/
 -> Items[0] {
   item = match_text();
 }
 IT {
   push(items, item);
 }
 E {
   return(hash("kind", "items", "items", copy(items)));
 }
```

Use these hooks when the default collection behavior is not the shape you want. Otherwise prefer explicit action-edge returns or normal accumulator logic in action blocks because they are easier for readers to follow.

## Marker members currently differ by backend

Marker forms such as:

```text
@capture_slice
@mark(body_start)
```

are rule members, not ordinary return-value helpers, but they do not currently have one portable
execution contract. Perl treats the three anonymous spellings as one rule-level rolling switch;
Perl's named marker alone is guarded by the preceding regex index. Lua/LuaJIT treat both anonymous
and named markers as preceding-slot events. Rust, Dart, and Julia parse marker members but do not
execute them in their native runtime paths.

This example demonstrates Lua's current positional behavior only:

```text
Top::AND
 => MarkerBody

MarkerBody:AND
 /foo\(/
 @capture_slice
 @mark(body_start)
 /[A-Za-z]+/
 /\)/
 -> MarkerBody[0] {
   opened = 1;
 }
 -> MarkerBody[2] {
   mark_match_start(close_start);
   return(hash(
     "anonymous", capture_slice(),
     "named", capture_from(body_start),
     "between", capture_between(body_start, close_start),
     "body_start", mark_pos(body_start),
     "close_start", mark_pos(close_start)
   ))
 }
```

On Lua/LuaJIT, with seek cursor policy, input `foo(alpha)` returns
`[{"anonymous":"alpha","between":"alpha","body_start":4,"close_start":9,"named":"alpha"}]`.
The opener slot establishes both the anonymous boundary and the named mark after
its action runs; the closing slot can then read the same span through
`capture_slice()`, `capture_from(...)`, and `capture_between(...)`.

Lua preserves these markers as typed compiled rule-slot events, including
`@capture_from_here` and `@move_pos` as compatibility spellings for the anonymous
boundary. It applies each event after the owning slot's action/child dispatch and
before `LE`, matching the timing above. Malformed marker names and trailing marker
fragments are rejected rather than silently ignored.

Use explicit helper calls such as `start_capture_slice()` and `mark_here(name)` when portable timing
matters. Marker members remain compatibility surfaces. The current `@capture_gaps` directive provides separate,
typed, invocation-local automatic gap capture and does not redefine these markers; combining it with an anonymous
marker member remains a diagnosed conflict.

## Choosing the right placement

Use this as the default decision guide:

| Goal | Prefer |
| --- | --- |
| Initialize state shared by the rule | `I { items = []; retv = undef }` |
| Initialize metadata shared by return paths | `I { set(meta, { "kind" : "node" }) }` |
| Transform one matched token | `-> Rule[selector] { ... }` |
| Capture and reshape one child result | `retv = call(Child)` inside an action body |
| Append repeated child results | `push(items, retv)` inside action/iteration logic |
| Mark or move a boundary portably | `mark_here(name)` or `start_capture_slice()` inside a block |
| Maintain a backend-specific marker member | `@mark(name)` / `@capture_slice`, only with the backend-scope caveat above |
| Return a shaped optional fallback | `LX { return(...) }`, used sparingly |
| Customize repetition collection | `IT { ... }`, `EX { ... }`, or `E { ... }`, used only when default behavior is not enough |

## Worked example: source span with a named mark

```text
Block:AND
 I {
   set(meta, { "kind" : "block" });
   body = undef;
   body_text = undef;
 }
 /\{/
 /[^}]+/
 /\}/
 -> Block[0] {
   mark_here(body_start);
 }
 -> Block[1] {
   body_text = match_text();
 }
 -> Block[2] {
   body = capture_from(body_start);
   set(meta, set_key(meta, "body", body));
   set(meta, set_key(meta, "body_start_line", mark_line(body_start)));
   return(copy(meta));
 }
```

The placement logic is:

- `I { ... }` creates state for this rule invocation.
- The opening brace slot establishes the named mark for later use.
- The body slot is explicit, so consume-mode matching advances through it before
  the closing delimiter action.
- The closing brace action reads from the earlier mark to the current local-match edge.
- The returned payload is shaped with value and source-location helpers.

## Worked example: explicit child-result dataflow

```text
Pair:AND /[A-Za-z_]+/ /\s*=\s*/ /\d+/
 -> Pair[0] {
   lhs = match_text();
 }
 -> Pair[1] {
   sep = match_text();
 }
 -> Pair[2] {
   rhs = match_text();
   return(hash("kind", "pair", "lhs", lhs, "rhs", rhs));
 }
```

The explicit assignments make the value flow visible. That is usually better than hiding the same logic behind empty edges when the rule needs to reshape the result.

## Practical guidance

- Put shared state in `I { ... }`.
- Put entry-match transformation in `I { ... }`; put later local-slot transformation in `-> Rule[selector] { ... }`.
- Prefer helper statements inside action bodies; avoid raw Perl in new examples.
- Use method chains only when the action stays compact and readable.
- Treat `LS`, `LE`, `LX`, `IT`, `EX`, and `E` as advanced placement hooks, not as the normal way to write every rule.
- Use marker forms such as `@mark(name)` only when the grammar slot is the boundary; use helper-call forms inside blocks.
- Keep lifecycle examples explicit about why the hook is needed, because placement hooks can make parse behavior harder to infer if used casually.

## Deeper reference

For the full lifecycle-block contract catalog with emitted-Perl examples, see `USER_GUIDE_ActionIR_Contracts.md` and `USER_GUIDE_ActionIR_EmittedPerlReference.md` in the repo root. These are the exhaustive working references while the book continues growing.

### Unsupported source tails in Dart

Several recognized rule items can share a line:

```text
Top:: I { set(out, "ok") } /x/ E { return(out) } # comment
Other: /y/
```

On input `x`, `Top` returns `"ok"`. New rule definitions belong on separate lines.
A `#` comment ends the current line; text inside quoted or regex literals remains
data. Other unrecognized suffixes reach validation. For example, each of these
Dart sources is rejected:

```text
Top:: /x/ @unexpected
Top:: E { return("ok") } @unexpected
Top:: .Top() @unexpected
Top:: .Töp()
Top:: .Top-Rule()
```

Fluent method spelling stays ASCII; Unicode rule labels are a separate feature.
For embedded Dart users, `parseSpec` preserves unsupported text as Raw for inspection,
while `validateSpec` and default `compileSpec` report its source line. Multiline
closing-line tails retain their actual line, including with CRLF source. The CLI
rejects malformed source with compilation failure. Existing lifecycle-I typed
error precedence remains intact.

```sh
bash tools/run_dart_project_data.sh run dart/bin/linkedspec_dart.dart --inline-spec 'Top:: /x/ @unexpected' --input x
```

This exits with status1. Valid source still works through JSON restoration,
generated plans and independently loaded emitted libraries; the tested emitted
modules preserve distinct values on repeated use. Broader admission remains separate.
