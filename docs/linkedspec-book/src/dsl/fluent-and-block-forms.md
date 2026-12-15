# Fluent and Block Forms

LinkedSpec actions can be written in two styles: **fluent** (chained method calls separated by
dots) and **structured** (statements inside a lifecycle block). This chapter covers both styles,
the currently portable control-flow forms, and the attached-block flow syntax being implemented in
Round 2.

## The two expression styles

Most ordinary LinkedSpec helper statements — assignment, push, return, and pure
value helpers — can be written in either fluent or structured style. No-arg action-edge
continuations such as `-> child .push` and `-> child[1] .return(expr)` are portable on the
Perl reference and Rust. Receiver-fluent attached `when/otherwise` block chains are portable on
action-edge and lifecycle-marker surfaces. Compact lifecycle receiver chains such as
`I.return(...)` and `I.set(...).return(...)` are also portable on lifecycle-marker surfaces:
they execute as the same ordered lifecycle statements as the equivalent `{ ... }` block.

**Fluent style** chains calls on action edges with `.method(args)`. A final zero-argument receiver method may use
the punctuation-light `.method` spelling.

`values.sorted().count` keeps parentheses on the intermediate `sorted` call.
`values.sorted.count()` rejects because a bare method is allowed only at the end
of its chain. Indexed results remain expression receivers:
`values.copy()[0].count()` counts the first copied Array; for
`values = [[1, 2], [3]]`, its result is2.

Copy preserves null/missing values. On Perl and Dart,
`missing.copy().count_keys()` yields `undef`: the copied value is not a Hash.
An actual empty Hash remains countable: `{}.copy().count_keys()` yields0.

```text
/[A-Za-z_, ]+/ -> FieldList
  .set(parts, [])
  .set(raw, entry_text())
  .split(parts, raw, /,/)
  .filter_nonempty(parts)
  .return(hash("kind", "field_list", "fields", copy(parts)));
```

In Perl, attaching a block to `.with()` on a fluent rule edge reports
`unsupported_contextual_edge_helper`. The edge target identifies a rule
and selector. Use a structured edge to pass the matched text as the value.

```spec
Top::
 -> Child[1] {
  return(with(match_text()) { return(cat(value, "!")) })
 }
Child:
 /a/
 second=/b/
```

Input `b` returns `"b!"`. The `with` block reads `b` in its scoped `value`
binding. The outer `return` returns the block's result from the edge.

Rust and Dart also accept this structured edge. An attached block after a
generic explicit fluent edge call such as `-> Child[1].with() { ... }`
produces a source error at that edge. Both runtimes also diagnose a
block attached to a fluent call on a continued line. Supported action-edge
`.when(...)` branches keep their blocks. A standalone block on its own
line still defines an initial lifecycle action.

A plain dotted continuation can follow its edge on the next line. Input
`b` returns `"b"` through the selected child regex.

```spec
Top::
 -> Child[1]
  .return(match_text())
Child:
 /a/
 /b/
```

The initializer supplies the first item in the returned array. On input
`b`, Rust and Dart return `["outer","b"]`.

```spec
Top:: -> Child[1].return(array(value, match_text()))
 { value = "outer" }
Child: /a/ /b/
```

**Structured style** places calls inside a lifecycle block:

```text
I {
  items = [];
  retv = undef;
}
```

For ordinary helper statements, both styles lower to the same action model. The choice between them is
readability: use fluent chains for short action edges and structured blocks when the action needs multiple
updates or branch logic. Pure receiver results can change family: on Perl/Rust/Dart/Julia/Lua, `{"a":false}.has_key("a").cat(",x").split(",").last().uppercase()` returns `"X"`; `{}.has_key("a").coalesce_nonempty("late").cat("!")` keeps the false result and returns `"0!"`. The presence result reaches existing scalar/text helpers, then the explicit split produces an Array. A direct Hash-only consumer such as `.has_key("a").sorted_values()` returns undef. Lua uses available PUC5.5.1/LuaJIT; declared5.4/full fluent admission remain separate. Perl/Rust/Dart/Julia/Lua also support `[].is_empty().cat("!")` → `"1!"` and `{}.is_nonempty().coalesce_nonempty("late").cat("!")` → `"0!"`, preserving actual source kinds and false results. Broader conditional emptiness repairs remain tracked. Perl/Rust String predicates also continue: `"abc".starts_with("a").cat("!")` → `"1!"`; `"abc".contains_substr("z").coalesce_nonempty("late").cat("!")` → `"0!"`. Matches, ends_with and explicit String/Array bridges follow the same scalar-result boundary; other backends/full regex admission remain separate.

Compact lifecycle receiver chains are useful when the lifecycle hook is short:

```text
value : /[A-Za-z_]\w*/ I.return(hash("kind", "name", "text", entry_text()))
```

For multiple lifecycle statements, the chain runs left to right:

```text
item : /[A-Za-z_]\w*/
 I.set(text, lowercase(entry_text()))
  .return(hash("kind", "item", "text", text))
```

This is equivalent to:

```text
item : /[A-Za-z_]\w*/
 I {
   text = lowercase(entry_text());
   return(hash("kind", "item", "text", text));
 }
```

## Structured lifecycle blocks

The seven lifecycle markers open structured blocks where statements execute in a defined
order:

| Marker | Phase | When it runs |
| --- | --- | --- |
| `I` | Initial | Before any child rule dispatch |
| `LS` | Loop Start | Before each repeated child attempt |
| `LE` | Loop End | After each successful repeated child match |
| `E` | Each | After each child rule match (any position) |
| `EX` | Exit | After all children have matched |
| `IT` | Iteration | After each iteration of bounded repetition |
| `LX` | Late Exit | After the rule completes (final cleanup/return) |

A rule can use any subset of these blocks. Statements inside a block run in source order.
Lifecycle blocks are statement blocks, not expression-valued blocks: the value of the
last statement is discarded unless that statement is an explicit `return(...)`.
Use `return(...)` when the lifecycle block is meant to write the surrounding rule
return channel.
Expression-valued blocks are the separate value form used inside value-consuming
expressions. They can also be receiver-dot receivers when their yielded value matches
the helper family, for example `{ [3, 1, 2] }.sorted().join_values(",")` or
`{ " a-b " }.trim().split("-").count`. Within an expression-valued block, `return(expr)` supplies only that block’s value, skips its later statements, and lets the enclosing action continue. Perl, Rust, Dart, Julia, and the checked PUC Lua/LuaJIT hosts support zero-argument `start_capture_slice()` and `capture_slice_here()` as nonfinal statement effects in this ordinary value form. A return before the reset skips it; a return after it keeps the reached boundary change, and both let the enclosing action continue. This statement support adds no reset-as-data or deferred callback vocabulary. Current Perl caveat: a collecting parent can conceal an excluded callback helper’s child error as `[undef]`; fresh emitted execution still reports the error, and native error delivery is tracked for repair.

```text
rule:AND+
 I   { acc = []; n = 0; }
 E   { push(acc, call(child)); n = num_add(n, 1); }
 LX  { return(hash("items", copy(acc), "count", n)); }
```

## Statement separators

Inside structured action and lifecycle blocks, a newline is an implicit separator between
top-level helper statements:

```text
-> child {
  set(name, "field")
  return(name)
}
```

A semicolon separates adjacent statements when multiple statements share one physical
line:

```text
-> child { set(name, "field"); return(name) }
```

A trailing semicolon at the end of a line in a `.spec` codeblock is optional: both
including it and omitting it are valid. It is required between separate statements
on the same line. Plain spaces between same-line helper calls are not statement separators.
Semicolons inside nested expressions or literal payloads stay inside that expression and
do not split the outer statement.

This applies equally to function-style helpers, assignment statements, cursor/capture
operations, and marker-style control statements. Newlines nested inside parentheses,
brackets, blocks, quoted strings, or regex payloads remain part of the surrounding statement.

Marker-style `endswitch` (or `endswitch()`) follows the same rule. When another statement starts on the next
line, the compiler preserves the newline as the LinkedSpec separator and emits whatever
host-language boundary its switch representation requires. Authors do not add a trailing
semicolon merely because the statement is `endswitch`.

Perl's marker-style `case(...)` and `default()` headers also accept a newline
before their first body statement, including a later case after an earlier branch:

```text
Top::
 /x/ -> Top {
   result = 0;
   switch("b")
   case("a")
   result = 7
   case("b")
   result = 8
   default()
   result = 9
   endswitch()
   return(result)
 }
```

Input `x` returns `8`. Changing the selector to `"z"` returns the default value
`9`. Explicit semicolons between these same statements give the same behavior.

### Action-choice iterations in Dart and Lua

In Dart and Lua's Default/OR action-choice execution, authored outgoing edges select
the eligible regex slots. Add an edge for a declaration that should participate
in that choice. For example:

```text
Top::
 I { after_next = 0 }
 -> Skip { next(); after_next = 1 }
 /keep/ -> Top
 E { return(array(match_text(), after_next)) }

Skip:
 /skip/
```

On `skipkeep`, this returns `["keep",0]` at cursor 8. The next statement skips
the rest of that action before the following iteration. Both `next` and
`next()` support ordinary statement separators. Removing the whole next
statement returns `["keep",1]`. The `/keep/ -> Top` edge explicitly adds the
keep slot to the action choice.

## Control-flow expression forms

LinkedSpec currently supports four portable control-flow families:

- `if/elseif/else` as attached-block statements, with `when/otherwise` as readable aliases for
  the first and fallback attached branches.
- `if/elseif/else` as statement-marker chains.
- `switch/case/default` as attached-block statements.
- `while(cond) { ... }` as an attached-block statement loop with a deterministic iteration-safety guard.

Attached statement-level `switch(...) { case(...) { ... } default { ... } }` is portable on the
Perl reference and Rust backend. Attached statement-level `while(...) { ... }` is also portable on both
variants; the condition is evaluated before each iteration, and non-terminating loops hit the same
10000-iteration safety diagnostic on both implementations. Inline-composite `if(...)` and `switch(...)` are
portable value expressions in supported value positions: `return(...)`, assignment RHS, and fluent
`.return(...)`.

### If family: marker style

Open and close markers build the branch structure explicitly. Every `if` must be closed by `endif`.
Every `elseif` and `else` switches the active branch.

```text
rule:AND+
 I {
   on = 0;
 }
 -> child {
   if(on);
   push(acc, call(child));
   elseif(is_nonempty(tmp));
   push(acc, first(tmp));
   else;
   push(acc, "default");
   endif;
 }
```

The parenthesized `else()` / `endif()` spellings remain valid. The same block can therefore be written with
either spelling; new examples prefer the lighter form shown above.

The compact form remains readable even when adjacent statements use semicolon separators:

```text
-> child {
  if(is_nonempty(src));
  push(acc, first(src));
  else;
  push(acc, "default");
  endif;
}
```

The fluent equivalent chains the markers with dots:

```text
-> child
  .if(is_nonempty(src))
  .push(acc, first(src))
  .else
  .push(acc, "default")
  .endif;
```

The parenthesized spellings remain valid. Bare control-marker suffixes are established on rule-edge
and lifecycle fluent chains. Perl, Rust, Dart, Julia, and Lua accept the six standalone aliases `else`, `endif`,
`default`, `endcase`, `endswitch`, and `next`, plus a generic final zero-argument receiver segment such as `.trim`.
Write parentheses when another call or an index follows the method. In Lua,
the action parser enforces this boundary before either form of continuation.

```text
Top::
 I {
   values = ["b", "a"]
   return([values.sorted().count, values.sorted()[0].uppercase()])
 }
```

This returns `[2,"A"]`. The final `.count` uses the short spelling. Both
`sorted()` calls have parentheses because a call or index follows them.

This narrow surface does not
change `if(condition)` / `while(condition)` headers or the general parenthesized call grammar. Action-edge
fluent continuations are portable on the Perl reference and Rust for the edge-scoped child-return
surface: no-arg `.push`, `.return(expr)`, `.return_undef()`, explicit-target `.push(target)`, and
`.push(child,target)` inside fluent control chains. Multiline dotted continuations remain attached
to the preceding action edge, so this form is equivalent to keeping the same calls on one chain.
Compact lifecycle-marker chains such as `I.return(...)` are portable too.

### Return values on blind edges

Perl and Rust preserve the existing distinction between general return payloads
and bare-name scoped forms on a blind edge. For example:

```text
Top::AND
 => Child.return(hash("kind", "result", "items", array(1, "x")))
Child:
 I { return("child") }
```

The result is `{"kind":"result","items":[1,"x"]}`. Literal strings and
numbers, array/hash constructors and supported general-value helpers evaluate
their payload normally: `.return("OK")` yields `"OK"`, `.return(42)` yields
`42`, and `.return(cat("O", "K"))` yields `"OK"`. Argument effects run once.

Bare-name forms retain their scoped shape. In the same parent,
`.return(retv)` yields `["?Top:","child"]`, `.return(false)` yields
`["?Top:",false]`, and `.return(undef)` yields `["?Top:",null]`.
`.return_undef` yields null directly. `.return()` returns the parent's own
array, which is empty in this example. A reached return stops later fluent
calls: `.return("first").return("later")` yields `"first"`.
Rebuild Rust runtime consumers for this correction; existing emitted source
can be reused. The example's child returns in `I`, before matching input.

### Repeated blind post-call returns

In a repeated blind parent, a return in attached post-call code or its fluent
chain completes the current iteration. Repetition then continues:

```text
Top::OR{2}
 => Atom { return(["C",cursor_pos()]) }
Atom:AND
 /a/ -> Atom[0] { return("A") }
```

Perl and Rust return `[["C",1],["C",2]]` on `aa`. On `a`, the minimum of two
iterations is not met, so the result is null after the first input character.
The fluent `.return(["C",cursor_pos()])` form has the same behavior. An
unadorned default blind parent also repeats and collects returned iterations.

In repeated AND, a reached post-call return completes that group and skips
its remaining children. Zero and null payloads still count when input advanced:
two successful iterations returning `0` produce `[0,0]`; returning `undef`
produces `[null,null]`. A returned group skips its post-return local hook.
Where lifecycle hooks are entered, their returns retain whole-rule authority;
custom `IT` still replaces implicit collection.

An ordinary returned iteration that consumes no input is discarded before
counting and checking the minimum. In a protected recognition attempt, the
same zero progress reports `recognition_zero_progress_repetition` before
count, `IT` or maximum can hide it. Rust consumers need a runtime rebuild;
existing emitted source and plans can be reused.

### If family: attached blocks

Attached blocks put each branch body directly after its condition. The parser lowers them to the
same control markers as marker style, with an implicit `endif()` at the end of the chain.

```text
-> child {
  if(is_nonempty(src)) {
    push(acc, first(src))
  } elseif(is_defined(fallback)) {
    push(acc, fallback)
  } else {
    push(acc, "default")
  }
}
```

`when(...) { ... }` is an alias for the first attached `if(...) { ... }` branch, and
`otherwise { ... }` is an alias for the fallback `else { ... }` branch:

```text
-> child {
  when(is_nonempty(src)) {
    return(first(src))
  } otherwise {
    return("default")
  }
}
```

Use the aliases when they read better for classification-style rules. They are not host-language
`when` blocks; both the Perl reference and Rust backend normalize them to canonical `if/else`
control flow.

The same branch shape can also be written as a fluent block chain on an action edge:

```text
-> child
  .when(is_nonempty(src)) {
    return(first(src))
  }.otherwise {
    return("default")
  }
```

The fallback can also be written as a no-dot continuation after the first block:

```text
-> child
  .when(is_nonempty(src)) {
    return(first(src))
  } otherwise {
    return("default")
  }
```

Lifecycle markers accept the same receiver-fluent branch shape:

```text
I.when(is_defined(input_kind)) {
  set(kind, input_kind)
}.otherwise {
  set(kind, "default")
}
```

These fluent block chains use the same statement controls as the structured
block spelling. Dart and Julia retain the conditional text from `when`
through the last branch, so diagnostic offsets count the original line
breaks, spaces and fallback punctuation. Use whichever form keeps the rule
easier to scan. The structured spelling gives long branch bodies more room.

### If family: inline composite

Inline-composite `if` supports a full `if`/`elseif`/`else` chain as a portable value expression in supported
value-consuming positions. It evaluates conditions left-to-right and evaluates only the selected branch
payload:

```text
set(result,
  if(on,
    first(acc),
    elseif(is_nonempty(tmp), first(tmp)),
    else("default")
  )
);
```

The portable attached-block spelling writes the selected value from branch statements:

```text
I {
  if(on) {
    set(result, first(acc))
  } elseif(is_nonempty(tmp)) {
    set(result, first(tmp))
  } else {
    set(result, "default")
  }
}
```

The fluent `.return(if(...))` spelling follows the same portability boundary:

```text
-> child
  .return(if(on,
    first(acc),
    elseif(is_nonempty(tmp), first(tmp)),
    else("default")
  ));
```

### If family: attached block

Attached-block `if` is the portable block-bodied statement form on Perl and Rust. It accepts compact
same-line `} elseif/else {` continuations and lowers to the same branch-control model as the marker style:

```text
-> child {
  if(on) {
    push(acc, call(child));
  } elseif(is_nonempty(tmp)) {
    found = first(tmp);
    push(acc, found);
  } else {
    push(acc, "default");
  }
}
```

If a statement follows the attached chain on the same physical line, keep the normal separator rule: add a
semicolon after the closing `}` or put the next statement on a new line.

### Switch family: inline composite

Inline-composite `switch` is a portable value expression when one driving value chooses a payload. The first
argument is the switch expression; remaining arguments are `case`/`default` branches. The source is evaluated
once, branches are tested in order, and the selected branch payload becomes the value:

```text
LX {
  return(switch(kind,
    case("token", "found a token"),
    case("list", "found a list"),
    default("unknown")
  ));
}
```

The fluent equivalent returns the same selected payload. Compatibility return arrays may contain ordinary
string tags on legacy/action-edge surfaces, but those tag strings are not part of the inline value-control
contract:

```text
LX
  .return(switch(kind,
    case("token", "found a token"),
    case("list", "found a list"),
    default("unknown")
  ));
```

Expression-valued branch blocks are accepted too:

```text
LX {
  return(switch(kind,
    case("token", { "found a token" }),
    case("list", { "found a list" }),
    default({ "unknown" })
  ));
}
```

In a `switch`, a bare subject name is a scalar read, but a bare case label is a literal tag. For example,
`switch(kind, case(token, "found"), default("unknown"))` reads scalar `kind` and matches the literal label
`"token"`. Use quoted labels in new examples when that is clearer; use a value expression such as
`case(cat(name, ""), body)` when the case label itself must be read dynamically.

### Switch family: attached block (outer block body)

Use attached-block `switch` when each branch has statement bodies, side effects, or early `return(...)`
statements. The switch subject is evaluated once, `case(...)` branches are tested in order, the first matching
branch runs, and `default` runs only when no prior case matched:

```text
LX {
  switch(kind) {
    case("token") {
      return(cat("token: ", name));
    }
    case("list") {
      return(cat("list: ", count(items)));
    }
    default {
      return("unknown");
    }
  }
}
```

The same case-label rule applies to attached blocks: `switch(kind)` reads scalar `kind`, while `case(token)`
matches the literal tag `"token"`.

The outer block form requires branch bodies on each `case(...)` or `default` branch:

```text
LX {
  switch(kind) {
    case("token") {
      return(cat("token: ", name));
    }
    case("list") {
      return(cat("list: ", count(items)));
    }
    default {
      return("unknown");
    }
  }
}
```

### While family: attached block (Perl reference status)

Use attached-block `while` when a statement body must repeat while a DSL condition stays true. The condition
is evaluated before every iteration, so body mutations can make the loop terminate:

```text
LX {
  set(count, 0);
  while(num_lt(count, 3)) {
    set(count, num_add(count, 1));
  }
  return(count);
}
```

`return(expr)` inside the loop returns from the surrounding rule/action, just like it does inside attached
`if` or `switch` bodies:

```text
-> child {
  while(is_nonempty(queue)) {
    return(first(queue));
  }
  return("empty");
}
```

The Perl reference guards each attached `while` with a deterministic 10000-iteration safety limit. A loop whose
condition never becomes false fails the rule instead of hanging the generated parser. A same-line statement
after the loop still needs the normal semicolon separator after the closing `}`.

## Equivalence Guarantee

The current portable equivalence guarantee is intentionally narrower:

- Fluent chains and structured-block statements produce the same ordinary helper statements.
- Inline-composite `if(...)` and statement-marker `if(...); ... endif()` select one branch.
- Inline-composite `switch(...)` evaluates the switch expression once and returns the first matching branch.
- Attached-block `switch(...) { case(...) { ... } default { ... } }` evaluates the switch expression once
  and executes only the first matching branch or the default branch.
- Attached-block `while(...) { ... }` evaluates its condition before every iteration, executes its body while
  true, and fails deterministically after 10000 iterations if the condition never becomes false.

## When to use which form

| Situation | Preferred form | Reason |
| --- | --- | --- |
| Short helper-only sequences (1–3 calls) | Fluent chain | Compact, scans quickly |
| Substantial branch logic (4+ statements) | Structured block | Easier to read and maintain |
| Single-branch if/else choice | Attached block or marker style | Portable on Perl and Rust |
| Multi-branch switch with simple bodies | Attached switch | Portable first-match/default behavior |
| Multi-branch switch with complex bodies | Attached switch | Branch bodies can span lines and contain statements |
| Repeated statement body in the Perl reference | Attached while | Re-evaluates the condition and has a deterministic safety guard |
| Deeply nested if/else chains | Marker-style | Explicit open/close markers prevent ambiguity |
| Return payload construction from simple branch values | Inline value `if`/`switch` | Returns the selected payload lazily |
| Return payload construction with substantial statement bodies | Attached block or marker style | Easier to read and maintain |
| Conditional accumulation | Attached block or marker style | Branch body can contain multiple statements |

## Worked example: all forms together

This rule accumulates child results, chooses a return shape based on count, and uses
multiple forms in combination:

```text
Items::
 I {
   acc = [];
   kind = "list";
   retv = undef;
 }
 -> Item {
   retv = call(Item);
   push(acc, retv);
   next();
 }
 LX {
   if(is_empty(acc));
   return(hash("kind", kind, "items", array()));
   else();
   switch(count(acc)) {
     case(1) {
       return(hash("kind", "singleton", "item", first(acc)))
     }
     case(2) {
       return(hash(
         "kind", "pair",
         "first", first(acc),
         "second", first(drop_front(acc))
       ))
     }
     default {
       return(hash(
         "kind", kind,
         "items", copy(acc),
         "count", count(acc)
       ))
     }
   }
   endif();
 }

Item: /\s*[A-Za-z_]+/
 I { return(hash("text", trim(entry_text()))) }
```

This rule uses:
- Structured lifecycle blocks (`I { }`, `LX { }`)
- An action edge that calls `Item`, records its payload, and continues scanning
- Statement-marker `if` inside `LX`
- Inline-composite `switch` inside the `else` branch

Short action-edge helper sequences can use fluent chains when they stay readable. Use structured blocks when
state updates, lifecycle phases, or branch bodies need more room, and prefer the structured attached-block
forms for portable block-bodied control flow.
