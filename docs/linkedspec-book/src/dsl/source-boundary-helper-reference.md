# Source Boundary Helper Reference

This chapter is the public reference for LinkedSpec's source-boundary helper family.

Read [Capture, Marks, and Source Locations](capture-marks-and-source-locations.md) first if the anchor model is still new. That chapter explains the mental model. This chapter is for authors who are already writing `.spec` action blocks and need exact helper choices.

## Core vocabulary

Most helpers in this chapter answer one of four questions:

- Where does the span start?
- Where does the span end?
- Should the helper return text, width, or a position?
- Should the helper leave the boundary stable or advance it after reading?

The important anchors are:

| Anchor | Meaning |
| --- | --- |
| Anonymous capture boundary | The rule-local rolling boundary used by `capture_slice()` and friends. It is moved by `@capture_slice`, `start_capture_slice()`, `capture_take*()`, and `start_capture_slice_from(name)`. |
| Named mark | A rule-local named checkpoint, written by helpers such as `@mark(name)`, `mark_here(name)`, `mark_entry_start(name)`, and `mark_match_end(name)`. |
| Cursor | The live parser cursor, read by `cursor_pos()`, `cursor_line()`, `cursor_col()`, `cursor_rest()`, and `cursor_rest_len()`. |
| Entry match | The immediate match that brought the current action or called rule into this context, read by `entry_*` helpers. |
| Local match | The current local match being processed, read by `match_*` helpers. |
| Whole input | The full current input string, read by `input_*` helpers. |

Positions are absolute string offsets. Lines and columns are human-readable, 1-based values for diagnostics.

## Right-edge choices

Capture helpers with similar names differ mostly by their right edge:

| Right edge | Anonymous helper | Named-mark helper |
| --- | --- | --- |
| Current local-match left edge | `capture_slice()` | `capture_from(name)` |
| Live parser cursor | `capture_slice_until_cursor()` | `capture_until_cursor_from(name)` |
| End of input | `capture_rest()` | `capture_rest_from(name)` |
| Explicit stored mark | Not applicable | `capture_between(start_mark, end_mark)` |

Use the current-edge helpers when a delimiter match should be excluded from the returned text. Use the cursor helpers when consumed text through the live parser cursor should be included. Use the end-of-input helpers for tail captures. Use the two-mark helpers when both boundaries are already named.

## Stable Read Versus Advancing Read

Helpers containing `take` read a span and then advance the relevant boundary.

| Stable read | Advancing read | Boundary advanced |
| --- | --- | --- |
| `capture_slice()` | `capture_take()` | anonymous capture boundary |
| `capture_slice_len()` | `capture_take_len()` | anonymous capture boundary |
| `capture_slice_until_cursor()` | `capture_take_until_cursor()` | anonymous capture boundary |
| `capture_slice_until_cursor_len()` | `capture_take_until_cursor_len()` | anonymous capture boundary |
| `capture_rest()` | `capture_take_rest()` | anonymous capture boundary |
| `capture_rest_len()` | `capture_take_rest_len()` | anonymous capture boundary |
| `capture_from(name)` | `capture_take(name)` | named mark `name` |
| `capture_len_from(name)` | `capture_take_len_from(name)` | named mark `name` |
| `capture_until_cursor_from(name)` | `capture_take_until_cursor_from(name)` | named mark `name` |
| `capture_until_cursor_len_from(name)` | `capture_take_until_cursor_len_from(name)` | named mark `name` |
| `capture_rest_from(name)` | `capture_take_rest_from(name)` | named mark `name` |
| `capture_rest_len_from(name)` | `capture_take_rest_len_from(name)` | named mark `name` |
| `capture_between(start_mark, end_mark)` | `capture_take_between(start_mark, end_mark)` | `start_mark` |
| `capture_len_between(start_mark, end_mark)` | `capture_take_between_len(start_mark, end_mark)` | `start_mark` |

If the rule only needs to inspect text or width, use the stable form. If the rule is splitting a sequence into consecutive segments, use the advancing form so the next segment starts at the new boundary.

Perl, Rust, Dart, Julia and the checked PUC Lua/LuaJIT hosts support direct ordinary String chains from `capture_take()`, `capture_take_until_cursor()` and `capture_take_rest()`. For example, `return(capture_take_rest().coalesce("").split(":")[-1].uppercase())` captures the old origin-to-end text and then selects an uppercase String. At origin `2` and cursor `6` on `αβ:catTAIL`, it returns `"CATTAIL"`, advances the anonymous origin once to `10`, and leaves the live cursor at `6`. `capture_take_rest().coalesce("").length().add(1)` gives `9` in that state. By comparison, `capture_take()` returns `":"` and `capture_take_until_cursor()` returns `":cat"`; both advance the origin to `6`. The returned text is retained before later methods run, defined empty text skips lazy fallback effects, and failed spans keep the existing null/no-advance rule. The named `capture_take(name)` overload keeps its separate mark behavior. Regenerate older Perl modules affected by the direct-chain compiler gap. Rust preserves these effects on native, restored and generated-plan routes without a runtime change; its literal callback also updates the caller capture origin while leaving the live cursor unchanged. Dart also preserves the target across native, restored and generated-plan execution, including its existing caller callback effects and typed function restrictions. Julia also preserves the target across native, reconstructed, generated-plan and same-process freshly loaded emitted Module routes, including caller callback effects and specific function restrictions. PUC Lua 5.5.1 and LuaJIT also preserve the target across native, restored, generated-plan and freshly loaded modules without a runtime change. These are bounded checks on recorded hosts; declared Lua 5.4 and full source/context/portable admission stay separate.

Perl, Rust, Dart, Julia and the checked PUC Lua/LuaJIT hosts support direct ordinary Number chains from `capture_take_len()`, `capture_take_until_cursor_len()` and `capture_take_rest_len()`. For example, `return(capture_take_rest_len().coalesce(0).add(1))` gives `9` at origin `2` and live cursor `6` on `αβ:catTAIL`: the source reads width `8`, advances the origin once to `10`, and leaves the live cursor at `6`. `capture_take_until_cursor_len().coalesce(0).cat(":tail").split(":")[-1].uppercase()` gives `"TAIL"` and advances the origin to `6`. The match-start width is `1`, so `capture_take_len().coalesce(99).add(1).cat("!")` gives `"2!"`, again with origin `6` and live cursor `6`. Defined zero skips lazy fallback effects; missing or reversed spans return null without advancing. A later boundary reset cannot change the completed Number snapshot. Named `*_from` sources retain their separate marks, and pure functions retain parser-state restrictions. Regenerate older Perl modules affected by the direct-chain compiler gap. Rust preserves the target across native, restored and generated-plan routes without a runtime change, including existing caller callback origin updates and function restrictions. Dart also preserves the Number target across native, restored and generated-plan execution without a runtime change, including its existing typed function restrictions and caller callback effects. Julia also preserves the Number target across native, reconstructed, generated-plan and same-process freshly loaded emitted Module routes without a runtime change. PUC Lua 5.5.1 and LuaJIT also preserve the Number target across native, restored, generated-plan and freshly loaded modules without a runtime change. These are bounded checks on recorded hosts; declared Lua 5.4 and full source/context/portable admission stay separate.

## Anonymous capture-boundary helpers

The anonymous capture boundary is the simplest stateful capture tool: one rolling left edge per rule context.

| Helper | Result | Boundary movement | Use it when |
| --- | --- | --- | --- |
| `@capture_slice` | no returned value | moves the anonymous boundary at a rule slot marker | a grammar slot should become the new anonymous slice start. |
| `start_capture_slice()` | no returned value | moves the anonymous boundary to the live cursor | an action block should begin a new anonymous slice now. |
| `capture_slice()` | text or `undef` | none | read from the anonymous boundary to the current local-match left edge. |
| `capture_slice_len()` | width or `undef` | none | read that same span width without materializing text. |
| `capture_slice_pos()` | position | none | expose or compare the current anonymous boundary. |
| `capture_slice_line()` | line | none | report where the current anonymous slice started. |
| `capture_slice_col()` | column | none | report the column where the current anonymous slice started. |
| `capture_slice_until_cursor()` | text or `undef` | none | read from the anonymous boundary through the live cursor. |
| `capture_slice_until_cursor_len()` | width or `undef` | none | read that through-cursor span width. |
| `capture_take_until_cursor()` | text or `undef` | advances anonymous boundary to the live cursor | read through cursor and roll the anonymous boundary forward. |
| `capture_take_until_cursor_len()` | width or `undef` | advances anonymous boundary to the live cursor | record through-cursor width and roll forward. |
| `capture_rest()` | text | none | read from the anonymous boundary through end-of-input. |
| `capture_rest_len()` | width | none | read that end-of-input tail width. |
| `capture_take_rest()` | text or `undef` | advances anonymous boundary to end-of-input | consume the remaining anonymous tail. |
| `capture_take_rest_len()` | width or `undef` | advances anonymous boundary to end-of-input | consume the remaining tail as width metadata. |
| `capture_take()` | text or `undef` | advances anonymous boundary to the live cursor | read to the current local-match left edge, then roll the boundary forward. |
| `capture_take_len()` | width or `undef` | advances anonymous boundary to the live cursor | record that current-edge width and roll forward. |

Anonymous capture readers can be returned directly. For example, `return(capture_slice_len())` and fluent `.return(capture_slice_len())` both return the current anonymous capture span width without materializing the text. On Perl, Rust, Dart, Julia, and the checked PUC Lua/LuaJIT hosts, the six readonly anonymous Number readers and their existing length aliases also support compatible method chains: `capture_rest_len().coalesce(0).cat("!")` and `capture_slice_pos().sub(2).coalesce(9)` preserve their coordinate and defined-zero rules. With capture boundary at offset `2` in `αβ:cat`, `capture_rest_len().coalesce(0).cat(":tail").split(":")[-1].uppercase()` produces `"TAIL"`, composing Number, String, Array, and selected String methods. They remain parser-state helpers, unavailable in pure functions. The existing span and local-match presence contract requires `undef` when the current local-match endpoint is unavailable; `capture_take()` and `capture_take_len()` must then leave their origin unchanged. A real empty match remains present, with defined empty text and zero width. Perl now guards unavailable endpoints using invocation-local match state, including native and freshly generated `I`/blind handlers; older emitted parsers need regeneration for this correction. Rust now checks its existing match-presence flag for these readers and failed takes; rebuild Rust applications against the updated runtime, while emitted source and plans remain valid. Dart now requires its nullable local match for these anonymous readers and zero-argument takes; through-cursor/rest readers retain their endpoints, and a failed take leaves the boundary unchanged. The same emitted sources reuse the updated Dart runtime; rebuild AOT applications. Before a local match, `capture_slice_len().coalesce(7)` gives `7`; a real empty match gives defined `0` and skips that fallback. Dart named match-start readers and takes also require the local endpoint, as described in the named-mark section below. Julia already preserves unavailable endpoints through its nullable local-match register: independent initial/nested, zero/Unicode and take checks pass without a runtime change. Its emitted modules keep the same contract and behavior. The checked PUC Lua 5.5 and LuaJIT hosts also already preserve unavailable endpoints and failed-take boundaries through their existing span guard; independent initial/nested, empty/zero/Unicode and take controls pass without a runtime change. These checks cover the recorded routes and hosts; full backend admission remains separate. Cursor/rest readers retain their own available endpoints. Perl’s and Rust’s seven readonly named-mark Number readers also compose directly in ordinary parser actions; the named-mark section below gives numeric, default, and String/Array examples. Perl, Rust, Dart, Julia, and the checked PUC Lua/LuaJIT hosts also accept `start_capture_slice()` and `capture_slice_here()` as nonfinal statement effects in ordinary value blocks. For example, at boundary `2` on `αβ:cat`, `width=capture_rest_len(); snapshot=width.cat({start_capture_slice();"!"})` keeps `snapshot` at `"4!"`, then `capture_slice_pos()` is `6` and `capture_rest_len()` is `0`. The reset supplies no data value; the explicit final `"!"` supplies this block’s value.

`start_capture_slice()` is a boundary mutation, not a position reader. Use `capture_slice_pos()` after it when the
stored character position is needed. Current Perl lowering still exposes its internal assignment-expression result;
portable `.spec` files must not depend on that implementation leak while `FUTURE-PARITY-BACKLOG.5` removes it.

Perl, Rust, Dart, Julia and the checked PUC Lua/LuaJIT hosts support ordinary direct String chains from `capture_slice()`, `capture_slice_until_cursor()`, `capture_rest()` and the existing `capture_from_rule_start()` alias. At boundary `2` on `αβ:cat`, `capture_slice().coalesce("missing").cat("!")` gives `":!"`; `capture_rest().coalesce("").split(":")[-1].uppercase()` gives `"CAT"`; and `capture_slice_until_cursor().coalesce("").length().add(1)` gives `5`. Defined empty text skips fallback effects, missing or reversed spans use the existing null rules, and selected `"0"` stays a String. The source is read before later consumer effects: a reset inside a subsequent `cat` operand cannot change the completed text snapshot. These remain readonly parser-state helpers; pure user functions cannot read them. Callback context follows the existing backend callable contract: the checked Rust literal callback reads caller input, while invocation inside a user function keeps its state restriction. Regenerate older Perl modules affected by the direct-chain compiler gap; Rust requires no runtime change for this target. Rust and Dart checks cover native, restored and generated-plan routes; Dart retains its existing typed function errors and caller-context callback behavior too. Julia also preserves these results across native, reconstructed, generated-plan and same-process fresh emitted Module routes. PUC Lua 5.5.1 and LuaJIT also preserve the target across native, restored, generated-plan and freshly loaded modules, without a runtime change. These are bounded checks on the recorded hosts; declared Lua 5.4 and full source/context/portable admission remain separate.

Compatibility aliases:

| Compatibility helper | Preferred helper |
| --- | --- |
| `capture_slice_here()` | `start_capture_slice()` |
| `capture_slice_length()` | `capture_slice_len()` |
| `capture_rest_length()` | `capture_rest_len()` |
| `capture_from_rule_start()` | `capture_slice()` |
| `capture_len_from_rule_start()` | `capture_slice_len()` |

Perl, Rust, Dart, Julia, PUC Lua, and LuaJIT execute all five rows identically to their preferred helpers. Together
with `entry_named_map()` and `match_named_map()`, this gives all five backends and both Lua ABIs all seven callable
compatibility aliases. The aliases do not select a legacy coordinate model: text endpoints, Unicode-scalar widths, `undef` for
reversed spans, boundary mutation, named-map shapes, and generated-parser behavior are the same as the preferred
spelling.

Lua keeps the aliases outside the shared 250-name current inventory and canonicalizes them before the
existing preferred runtime branches. Those branches now cross Lua's private immutable typed boundary, exactly like
their preferred spellings, while retaining byte registers and external values. The shared consumer is admitted
once on each ABI in ordinary and canonical typed-source discovery. Portable new code should still use the preferred
names because aliases remain migration spellings.

To re-prove the complete internal typed-source boundary across every runtime, run:

```bash
bash tools/check_typed_source_location_six_runtime.sh
```

That recurring driver executes the neutral contract, the five backend consumer groups through six runtime routes,
and the generated-source, capability, and language-coverage ledgers. It changes none of the helper results in this
reference. Canonical CI offers the same all-toolchain route through `LINKEDSPEC_RUN_TYPED_SOURCE_MATRIX=1`.

No-change closeout `.14.2.7` reruns that driver and composition-closes the internal value/helper implementation.
The preferred names, compatibility aliases, return values, and final `.14.8` public no-drift owner stay unchanged.

For example, this migration-only fixture returns `["é🙂  ", 4, 4, 6]` for input `é🙂  ab` on Perl, Rust, Dart,
Julia, PUC Lua, and LuaJIT:

```text
Top::OR{1,1}
 /ab/
 I { capture_slice_here() }
 E {
   return(array(
     capture_from_rule_start(),
     capture_len_from_rule_start(),
     capture_slice_length(),
     capture_rest_length()
   ))
 }
```

Replacing those five compatibility calls with `start_capture_slice()`, `capture_slice()`, two
`capture_slice_len()` calls, and `capture_rest_len()` produces the same value. Prefer that explicit form in new
public examples.

The delimiter-body examples below use seek-mode matching. In consume mode, model the intervening body tokens
explicitly so the closer is reached contiguously.

### Example: split a comma-separated body

```text
Top::AND
 => Tuple

Tuple:AND
 I { set(parts, []); }
 /\(/
 /[^,]+/
 /,/
 /[^)]+/
 /\)/
 -> Tuple[0] { start_capture_slice() }
 -> Tuple[2] { push(parts, capture_take()) }
 -> Tuple[4] { push(parts, capture_slice()); return(array("?Tuple:", copy(parts))) }
```

Reading this example:

- `start_capture_slice()` begins the anonymous slice after the opening `(`.
- The first `capture_take()` returns the text before the first comma and advances the slice boundary past that comma.
- The final `capture_slice()` reads the last segment before the closing `)`.

Use this pattern when one rolling boundary is enough. If multiple independent boundaries must survive at the same time, use named marks instead.

### Example: report where a slice started

```text
Top::AND
 => Block

Block:AND
 /\{/
 /[^}]*/
 /\}/
 -> Block[0] { start_capture_slice() }
 -> Block[2] {
   return(hash(
     "body", capture_slice(),
     "body_start_line", capture_slice_line(),
     "body_start_col", capture_slice_col()
   ))
 }
```

The line and column helpers are for diagnostics and metadata. They should replace raw newline counting in user-facing specs.

## Named mark helpers

Named marks are stable, rule-local checkpoints. Use them when one anonymous rolling boundary is not enough, when a boundary needs a name, or when two saved boundaries define a span. An unquoted mark-name identifier is symbolic: even if the working variable `finish` contains `"begin"`, `mark_pos(finish)` still reads the mark named `finish`. For the seven ordinary Perl Number readers below, names may also be quoted or computed String word names: `mark_pos("finish")`, `mark_pos(cat("fin","ish"))`, and `capture_len_between("begin","finish")`. All names finish once, left to right, before offsets are read. `mark_pos({return("finish"); "unused"}).cat("!")` keeps the return local and produces `"6!"` when `finish` is at `6`. Computed names must be Strings matching the existing word-key domain; Fresh generated execution reports a helper-specific argument failure for Number/container, empty and punctuation results. Native Perl reports actual child handler failures through structured context and its undefined-result/inner-error channel; valid null returns remain distinct. Static wrong arity or unsupported argument syntax is unready and does not execute argument effects. Perl’s ten ordinary writer/copy/clear statements also accept these String word names, including quoted Unicode word keys: `mark_input_end("τέλος"); mark_copy("saved",cat("τέ","λος")); clear_mark("τέλος")` leaves `saved` at input end. Both copy names finish before the source mark is read; an absent source deletes the target. These writes work as standalone or nonfinal block statements and gain no new data-value or fluent role. The four readonly named text readers and `mark_exists` also accept String word-name expressions. With `begin` at `0` and `finish` at `6` on `αβ:cat`, `capture_from("begin").cat("!")` gives `"αβ:!"`, `capture_between(cat("be","gin"),"finish")` gives `"αβ:cat"`, and `mark_exists("begin")` gives `1`. Equal endpoints give an empty String, which stays defined for `.coalesce(...)`; missing or reversed spans give `undef`. Match-start reads also require a present current local match; an unavailable endpoint gives `undef` after accepted name effects, and a failed take adds no mark movement. Named `capture_take(name)` reads and advances that named mark while leaving the anonymous boundary alone; `capture_take()` remains anonymous. Perl now guards unavailable local endpoints and readonly reversals through the same named factories used by native and newly emitted parsers; accepted name effects and valid zero remain. With a mark at `0` before any local match, `capture_len_from(begin).coalesce(7)` gives `7`; a real empty match gives defined `0`. Regenerate previously emitted Perl parsers for this correction. Rust now checks its existing match-presence flag for named match-start reads and takes, and its named `capture_take(name)` advances only that mark without changing the anonymous boundary; rebuild Rust applications against the updated runtime, while emitted sources and plans remain valid. Dart also requires its nullable local match after name evaluation for named match-start readers and takes. Its named `capture_take(name)` reads and advances that mark independently of the anonymous boundary; a failed read leaves the mark unchanged apart from effects explicitly written in its name expression. For example, before a local match, `capture_take("begin").coalesce("fallback")` returns `"fallback"` without advancing `begin`. Existing emitted Dart sources reuse the updated runtime; rebuild AOT applications. Julia already guards unavailable named endpoints; its named `capture_take(name)` now uses the named span and advances only that mark, while `capture_take()` stays anonymous. Existing emitted Julia modules remain valid with the updated runtime and precompile image. The checked PUC Lua 5.5 and LuaJIT hosts already preserve these named endpoint and take-origin rules, including effectful names, real empty matches and failed takes; their runtime and emitted modules need no change. Without a current local match, `mark_match_start(name)` and `mark_match_end(name)` leave their target unchanged after accepted name effects: an existing mark survives and a fresh name stays absent. They must not substitute the live cursor or an artificial zero. A real empty match still writes its defined edge. Perl now guards these two local writers before storage and tracing, preserving accepted name effects and valid empty matches without missing-state warnings. Regenerate previously emitted Perl parsers for this correction. Rust also checks its existing match-presence flag before either local writer updates a mark; names still evaluate and existing targets survive missing endpoints. Rebuild Rust applications against the updated runtime; emitted sources and plans remain valid. Dart, Julia, and the checked PUC Lua 5.5/LuaJIT hosts already follow this local-writer rule through nullable endpoints, including computed-name effects and preexisting targets; their runtimes and emitted modules need no change. For example, before local matching on `"x"`, `mark_input_end(saved); mark_match_start(saved)` leaves `saved` at `1`; `mark_match_end(fresh)` leaves a new `fresh` absent. Its root entry writers retain the documented entry-boundary fallback even without entry-match text; see the entry-boundary section below. Unused readonly calls evaluate their names once and discard their results. Keep a receiver chain on one statement: a depth-zero newline before `.cat(...)` starts a new statement. The eight named advancing forms also accept String word-name values. On `αβ:catTAIL` with a mark at `0`, `capture_take("begin")` returns `"αβ:"` and moves that mark to live cursor `6`; `capture_take_rest_from("begin")` returns through EOF and moves it to `10`. `capture_take_between("begin","finish")` moves the start mark to the saved end mark. New `start_capture_slice_from(cat("be","gin"))` names work as standalone or nonfinal statements, copying a saved mark into the anonymous boundary while leaving the live cursor unchanged. `capture_take()` remains the anonymous overload. Wider keys and bare Unicode readiness remain under review. Perl’s `mark_pos`, `mark_line`, `mark_col`, `capture_len_from`, `capture_until_cursor_len_from`, `capture_rest_len_from`, and `capture_len_between` feed compatible Number/default/String/Array methods directly. On `αβ:cat` with `begin` at `0` and `finish` at `6`, `mark_pos(finish).coalesce(0).sub(1)` gives `5`, `mark_col(finish).cat("!")` gives `"7!"`, and `capture_len_from(begin).coalesce(0).cat(":tail").split(":")[-1].uppercase()` gives `"TAIL"`. A stored position `0` skips a `.coalesce(...)` fallback; an absent mark uses it. A Number/String already read stays unchanged after a later `clear_mark(...)`, while later getters see the missing mark. These remain parser-state readers, unavailable in pure functions; Perl’s interpreted callback vocabulary remains narrower. Rust, Dart, Julia, and the checked PUC Lua/LuaJIT runtimes also support these chains in ordinary actions and already accept quoted or computed mark-name values. Dart, Julia, and the checked Lua callbacks preserve the caller’s named marks, including writes and call-time changes, while different rule labels stay isolated. Rust callable blocks use the invoking rule’s marks: after a callback executes `mark_input_end(inside)`, its caller can read `mark_pos(inside)`. Equal callback variable names in different rules do not share marks. If `First` returns a callback and `Top` invokes it, the callback reads `Top`’s marks at call time. This retains dynamic context without capturing the construction rule. Pure functions still cannot read parser state through callbacks.

| Helper | Writes or reads | Meaning |
| --- | --- | --- |
| `@mark(name)` | write | mark the current parser position at a rule slot marker. |
| `mark_input_start(name)` | write | store absolute input start. In ordinary Perl action value blocks it can be a nonfinal statement: `"seen".cat({mark_input_start(begin); "!"})` gives `"seen!"` and sets `begin` to `0`. |
| `mark_input_end(name)` | write | store absolute input end. On `αβ:cat`, `"seen".cat({mark_input_end(finish); "!"})` gives `"seen!"` and sets `finish` to `6`; these nonfinal statements preserve the live cursor and anonymous capture boundary. |
| `mark_here(name)` | write | store the live parser cursor now. |
| `mark_entry_start(name)` | write | store the immediate entry-match left edge. |
| `mark_entry_end(name)` | write | store the immediate entry-match right edge. |
| `mark_match_start(name)` | write | store the current local-match left edge. |
| `mark_match_end(name)` | write | store the current local-match right edge. |
| `mark_copy(target_mark, source_mark)` | write | copy one stored mark into another; clears target when source is absent. |
| `mark_capture_slice(name)` | write | copy the anonymous capture boundary into a named mark. |
| `clear_mark(name)` | write | delete a named mark. |
| `mark_exists(name)` | read | return `1` if the mark exists, else `0`. |
| `mark_pos(name)` | read | return the stored absolute position, or `undef`. |
| `mark_line(name)` | read | return the stored mark line, or `undef`. |
| `mark_col(name)` | read | return the stored mark column, or `undef`. |
| `start_capture_slice_from(name)` | bridge | reset the anonymous capture boundary from a named mark when it exists. |

The four entry/local writers, both location readers, and `clear_mark` have one exact neutral contract. Perl, Rust,
Dart, Julia, and Lua consume that contract through their native and available generated or serialized routes.
Lua keeps marks as UTF-8 byte offsets in parse-scoped rule-label buckets, then converts only public positions and
locations to Unicode characters; PUC Lua and LuaJIT pass the unchanged fixture at 119/119. The seven names are
admitted into the aligned 250-name backend inventories. Canonical coverage combines the 105-case corpus with the
exact named-mark fixture and the public gap-contract example, and independently requires all 126 public
identifier-shaped Perl contracts.

Lua also executes the complete governed writer/span/bridge family through that same store on PUC Lua and LuaJIT.
The unchanged exhaustive named fixture passes both native execution and reconstruction from public serialized
`SpecFile` state at 120/120. Internal endpoints remain UTF-8 byte offsets, public positions and lengths use
Unicode characters, and absent or reversed spans return `undef` without advancing a mark. The overloads remain
deliberate: `capture_take()` uses the anonymous capture boundary, while `capture_take(name)` uses a named mark.

Lua's placement-sensitive marker path is executable at 121/121 on PUC Lua and LuaJIT. `@capture_slice`,
`@capture_from_here`, `@move_pos`, and `@mark(name)` compile into typed events on the preceding regex slot and
write the same anonymous boundary or named-mark store used by these helpers. The write occurs after that slot's
action/child dispatch and before `LE`: use a later slot to observe a marker, or use `start_capture_slice()` /
`mark_here(name)` when the mutation must happen inside an action block.

This Lua marker path is not current five-backend parity. Perl's anonymous marker is an unconditional
rule-level post-action roll, while Rust, Dart, and Julia do not execute parsed marker members in their
native runtime paths. The explicit helper contracts above remain separate; use them when portable
timing is required. The exact legacy matrix is recorded in the Knowledge Map under
`split-marker-cross-backend-semantics`.

Lua's native family is closed at exact no-drift: 62 unique current capture/mark/input/cursor/control calls agree
across contract classification, runtime dispatch, and focused execution sources, while the four placement
spellings above remain separately timing-tested. Emitter core `LUA-BACKEND-PARITY.8.1.1` now preserves this typed
effective state in deterministic native Lua, and `.8.1.2` proves fresh-process valid/corrupt execution and cleanup
on both Lua ABIs. `.8.2` adds authoritative family routing and portable generated trace; subset proof closes under
`.8.3` with exact interpreter-first 8/105 fresh-host proof. Final census admission `.8.4` is now complete at
five-backend 80/0/0; the earlier native closeout did not claim that later surface prematurely.

Named mark span readers return `undef` when their needed mark is absent or when an invalid span would run backwards. Perl `capture_take(name)` and `capture_take_len_from(name)` guard that case too: after a first take moves a mark beyond the same local-match start, a second take returns `undef` and leaves the mark there. An empty String or width `0` at equal endpoints stays defined, skips `.coalesce(...)` and advances the mark normally.

| Helper | Result | Right edge | Boundary movement |
| --- | --- | --- | --- |
| `capture_from(name)` | text or `undef` | current local-match left edge | none |
| `capture_len_from(name)` | width or `undef` | current local-match left edge | none |
| `capture_take(name)` | text or `undef` | current local-match left edge | advances `name` to the live cursor |
| `capture_take_len_from(name)` | width or `undef` | current local-match left edge | advances `name` to the live cursor |
| `capture_until_cursor_from(name)` | text or `undef` | live cursor | none |
| `capture_until_cursor_len_from(name)` | width or `undef` | live cursor | none |
| `capture_take_until_cursor_from(name)` | text or `undef` | live cursor | advances `name` to the live cursor |
| `capture_take_until_cursor_len_from(name)` | width or `undef` | live cursor | advances `name` to the live cursor |
| `capture_rest_from(name)` | text or `undef` | end-of-input | none |
| `capture_rest_len_from(name)` | width or `undef` | end-of-input | none |
| `capture_take_rest_from(name)` | text or `undef` | end-of-input | advances `name` to end-of-input |
| `capture_take_rest_len_from(name)` | width or `undef` | end-of-input | advances `name` to end-of-input |
| `capture_between(start_mark, end_mark)` | text or `undef` | stored `end_mark` | none |
| `capture_len_between(start_mark, end_mark)` | width or `undef` | stored `end_mark` | none |
| `capture_take_between(start_mark, end_mark)` | text or `undef` | stored `end_mark` | advances `start_mark` to `end_mark` |
| `capture_take_between_len(start_mark, end_mark)` | width or `undef` | stored `end_mark` | advances `start_mark` to `end_mark` |

### Example: capture between a named opener and the closing match

```text
Top::AND
 => Paren

Paren:AND
 /\(/
 /[^)]*/
 /\)/
 -> Paren[0] { mark_here(body_start) }
 -> Paren[2] {
   return(hash(
     "body", capture_from(body_start),
     "line", mark_line(body_start),
     "col", mark_col(body_start)
   ))
 }
```

`mark_here(body_start)` stores the cursor just after the opening delimiter. `capture_from(body_start)` later reads from that mark to the left edge of the closing delimiter, excluding the delimiter itself.

### Example: entry/local edges and rule-local isolation

The same mark name may safely occur in a caller and a child. In this example `Top.shared` remains the end of the
whole input after `Child` writes its own `shared` at the right edge of `β`:

```text
Top::
 I { mark_input_end(shared) }
 /é\nA/ -> Top {
   child = call(Child)
   return(hash(
     "child", child,
     "parent_shared", mark_pos(shared)
   ))
 }

Child::
 /β/ -> Child {
   mark_entry_start(entry_start)
   mark_entry_end(entry_end)
   mark_match_start(match_start)
   mark_match_end(match_end)
   mark_match_end(shared)
   return(hash(
     "entry", array(mark_pos(entry_start), mark_pos(entry_end)),
     "local", array(mark_pos(match_start), mark_pos(match_end)),
     "local_line", mark_line(match_start),
     "local_col", mark_col(match_start)
   ))
 }
```

For input `é\nAβ\nZ`, the child returns entry edges `[0, 3]`, local edges `[3, 4]`, line `2`, and column `2`.
The parent still reads `shared == 6`. All positions are character offsets: the multibyte `é` and `β` each count
as one. `clear_mark(name)` removes only the current rule's mark; afterwards `mark_exists(name)` is `0`, while
`mark_pos(name)`, `mark_line(name)`, and `mark_col(name)` return `undef`.

On the recorded Perl native/generated routes, the existing readonly named String helpers already support ordinary chains: `capture_until_cursor_from(begin).coalesce("").split(":")[-1].uppercase()` returns `"CAT"` when `begin` is at `2` and the live cursor is at `6` on `αβ:catTAIL`. `capture_from(begin)` stops at the local-match start, `capture_until_cursor_from(begin)` at the live cursor, and `capture_between(begin,finish)` at the stored finish mark. These observations preserve existing name/rule scopes and do not establish full cross-backend method admission.

### Example: two explicit marks

```text
Top::AND
 => Pair

Pair:AND
 /\[/
 /\w+/
 /:/
 /\w+/
 /\]/
 -> Pair[0] { mark_here(body_start) }
 -> Pair[2] { mark_match_start(colon_start); left = capture_between(body_start, colon_start); mark_here(right_start) }
 -> Pair[4] {
   mark_match_start(close_start);
   return(hash(
     "left", left,
     "right", capture_between(right_start, close_start)
   ))
 }
```

If a rule needs an exact right edge, store it explicitly with `mark_match_start(name)` or `mark_match_end(name)` and use `capture_between(...)`. That avoids making the current local match carry too much meaning.

### Example: bridge anonymous and named boundaries

```text
Top::AND
 => Body

Body:AND
 /\(/
 /[^,]+/
 /,/
 /[^)]+/
 /\)/
 -> Body[0] { start_capture_slice(); mark_capture_slice(body_start) }
 -> Body[2] { first = capture_take() }
 -> Body[4] {
   second = capture_slice();
   start_capture_slice_from(body_start);
   return(hash(
     "first", first,
     "second", second,
     "whole_body", capture_slice()
   ))
 }
```

`mark_capture_slice(body_start)` promotes the anonymous boundary to a durable mark. `start_capture_slice_from(body_start)` restores it later. This is useful when the rule wants both incremental segments and the whole body.

### Example: marker syntax plus named helpers

Marker members are useful when a grammar slot itself is the boundary. The example
below sets both the anonymous capture boundary and a named mark after the opener
slot, then reads both boundaries from the closing-delimiter action.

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

With the shown AND-family rules' intrinsic contiguous policy, input `foo(alpha)` returns
`[{"anonymous":"alpha","between":"alpha","body_start":4,"close_start":9,"named":"alpha"}]`.
The three text readers all see the same body span:

- `capture_slice()` reads from the anonymous boundary set by `@capture_slice`.
- `capture_from(body_start)` reads from the named mark set by `@mark(body_start)`.
- `capture_between(body_start, close_start)` reads between the marker-written
  start mark and the explicit `mark_match_start(close_start)` endpoint.

If the boundary belongs inside action code rather than at a grammar slot, prefer
`start_capture_slice()` and `mark_here(...)`; their timing is local to the block.

## Cursor and whole-input helpers

Cursor helpers read the live parser cursor. Whole-input helpers ignore the cursor and read from the entire current input.

| Helper | Result | Use it when |
| --- | --- | --- |
| `cursor_pos()` | live cursor position | machine logic needs the current parser position. |
| `cursor_line()` | live cursor line | diagnostics need the current parser line. |
| `cursor_col()` | live cursor column | diagnostics need the current parser column. |
| `cursor_rest()` | text from cursor to end-of-input, or `undef` | a rule needs the remaining input text at the live cursor. |
| `cursor_rest_len()` | width from cursor to end-of-input, or `undef` | a rule needs the remaining input width. |
| `input_text()` | whole input text | diagnostics or metadata need the full source. |
| `input_slice(start, width)` | whole-input substring, or `undef` | logic already has absolute source boundaries and needs that span as text. |
| `input_len()` | whole input width | logic needs the total width. |
| `input_end_pos()` | whole-input right-edge position | the value is a boundary rather than merely a width. |
| `input_end_line()` | whole-input right-edge line | diagnostics need where the file ends. |
| `input_end_col()` | whole-input right-edge column | diagnostics need the final column. |

`input_slice(start, width)` evaluates both boundary expressions once, then reads from the whole current input. `input_len()` and `input_end_pos()` are numerically the same today because the input starts at position zero. Use `input_len()` when the concept is width. Use `input_end_pos()` when the concept is a boundary.

On both Lua hosts, a whole width larger than the available suffix returns that
suffix. A start at or beyond the end returns the empty string. For Unicode and
maximum-width examples, see [Lua input-slice clipping](values-containers-and-flow-helpers.md#lua-input-slice-clipping).

Perl returns `undef` when a finite nonnegative whole-number start exceeds
the input length. A start at the end returns the empty string for a
nonnegative whole-number width. Within the input, Perl clips such a width
to the available text before computing the end offset. Quoted operands keep
Perl's existing text conversion.

| Expression on `xabc` | Perl result |
| --- | --- |
| `input_slice(1,100000000000000000000.0)` | `"abc"` |
| `input_slice(4,1)` | `""` |
| `input_slice(5,1)` | `undef` |
| `input_slice(100000000000000000000.0,1)` | `undef` |

Dart and Perl enforce two positional arguments before evaluating the operands
of a reached `input_slice` call. Missing, surplus and colon-keyword arguments
raise `helper_arity_mismatch`; they do not supply defaults or ignore extras.
The diagnostic names the helper and rule and records the actual positional
count and expected `exactly 2 positional arguments`. Whole-input reads use
`input_text()`.

Julia checks the same two-positional signature while compiling action payloads
and repeats the check before runtime operands execute. Julia also rejects the
receiver form before receiver or method effects. Calling `input_slice(1, 2)`
and then applying a method to its result remains supported.

Examples on input `xabc`:

| Expression | Result |
| --- | --- |
| `input_slice(1, 2)` | `"ab"` |
| `input_slice(4, 0)` | `""` |
| `input_text()` | `"xabc"` |
| `input_slice(1, 2).uppercase()` | `"AB"` |
| `input_slice()` | arity diagnostic |
| `input_slice(1)` | arity diagnostic |
| `input_slice(1, 2, 3)` | arity diagnostic before operands |
| `input_slice(start: 1, width: 2)` | positional-signature diagnostic |

Perl also rejects a surplus bare leading token instead of treating it as an
implicit scope. Result-method chains remain supported; `value.input_slice(...)`
is outside this function signature. Dart and Perl reject that typed receiver
shape before evaluating the receiver, its arguments, or earlier methods in the
same chain. For example:

| Expression | Behavior on `xabc` |
| --- | --- |
| `input_slice(1,2).uppercase()` | `"AB"` |
| `cat("x",input_slice(1,2))` | `"xab"` |
| `"x".input_slice(1,2)` | unsupported receiver |
| `{print("R");"x"}.input_slice(1,2)` | unsupported receiver; no `R` event |
| `"x".input_slice(1,2).cat({print("C");"!"})` | unsupported receiver; no `C` event |

Dart raises its existing `RuntimeInterpreterException` with an unsupported fluent
method diagnostic. Perl uses its existing unsupported ActionIR helper marker:
the receiver expression yields `undef`, and the descriptor lists `input_slice`
in `unresolved_helpers` and marks the rule unready. Consequently,
`cat("ok","x".input_slice(1,2))` also yields `undef`, because `cat` rejects an
undefined operand. The runtimes retain these different rejection APIs.

An unselected `if` branch does not execute the invalid expression. Perl's
descriptor still reports unsupported source present in that branch. Explicit
raw-Perl concatenation remains a compatibility path with raw dependencies; use
`cat` for portable concatenation. Previously emitted Perl parsers need
regeneration to gain this correction. These are focused Dart native/restored
and Perl public-parser/source checks; wider backend and carrier admission remains
separate in the [current implementation status](../overview/project-status.md).

Perl eager operands now retain diagnostic output while computing their values.
For input `xabc`, this specification returns `"ab"` and delivers `"S"`, then `"W"`,
once each to an installed diagnostic sink:

```text
Top::
 -> Done { return(input_slice({print("S");1},{print("W");2})) }

Done:
 /x/
```

The same composition works for `substr({print("S");"xabc"},1,2)`, which returns
`"ab"` after the `"S"` event. `say` and `print_each` also work inside eager blocks.
Block-local returns remain local, result-method chains still run, and input slicing
leaves the cursor unchanged. Output stays quiet without a sink. Nested output calls
retain their own arity checks before evaluating their arguments. Previously emitted
Perl parsers using these forms must be regenerated with the updated compiler.

Dart now clips an oversized accepted width to the remaining Unicode-scalar input
before adding the bounded start. With `xabc`, `input_slice(1,9223372036854775807)`
returns `"abc"` and a start at the end returns `""`; the read leaves the live
cursor unchanged. These focused native/restored examples and their wider
admission scope are described in [Dart slice clipping](values-containers-and-flow-helpers.md#current-dart-slice-clipping).

Example:

```text
Top::AND
 => AtEnd

AtEnd:AND
 /END/
 -> AtEnd[0] {
   return(hash(
     "cursor_pos", cursor_pos(),
     "remaining", cursor_rest(),
     "prefix", input_slice(0, cursor_pos()),
     "source_len", input_len(),
     "source_end_line", input_end_line(),
     "source_end_col", input_end_col()
   ))
 }
```

## Entry-match helpers

Entry helpers read the immediate match that brought the action or called rule into the current context. Use them when a child rule needs data from the match that invoked it.

| Helper | Result |
| --- | --- |
| `entry_text()` | immediate match text |
| `entry_len()` | immediate match width |
| `entry_start_pos()` | immediate match left-edge position |
| `entry_end_pos()` | immediate match right-edge position |
| `entry_line()` | immediate match left-edge line |
| `entry_start_line()` | explicit alias for immediate match left-edge line |
| `entry_end_line()` | immediate match right-edge line |
| `entry_col()` | immediate match left-edge column |
| `entry_start_col()` | explicit alias for immediate match left-edge column |
| `entry_end_col()` | immediate match right-edge column |
| `entry_group(index)` | positional capture group by zero-based index, or `undef` |
| `entry_groups()` | snapshot array of all immediate-match positional capture groups |
| `entry_named(name)` | named capture value, or `undef` |
| `entry_has(name)` | `1` if that named capture exists, else `0` |
| `entry_map()` | snapshot hash of immediate-match named captures |
| `entry_named_map()` | compatibility alias for `entry_map()` |

Prefer the explicit `entry_start_*` names when the surrounding code also talks about `entry_end_*`. The shorter `entry_line()` and `entry_col()` names are still valid and mean the left edge.

`entry_group(index)` (and the `match_group(index)` counterpart below) index the **captured groups** 0-based: index `0` is the *first* capture group, not the whole match — read the whole match with `entry_text()` / `match_text()`. The numbered list is **compacted**, so a group that did not participate in the match is dropped and shifts the indices after it; prefer named groups (`entry_named(name)` / `match_named(name)`) when a pattern has optional captures. See [Regex in `.spec`](../user-model/regex-in-spec.md#capture-groups).

In Lua, an incoming match and the current local match can have different
starts. Give the child an explicit incoming match to observe both:

```text
Top::AND
 /é/ -> Value { return(call(Value)) }

Value:OR+
 /ab🙂/ -> Value[0] {
   save_cursor()
   rewind_match_start()
   local_start = cursor_pos()
   rewind_entry_start()
   entry_start = cursor_pos()
   restore_cursor()
   return([entry_text(), local_start, entry_start])
 }
```

On `é\nab🙂z`, PUC Lua and LuaJIT return `[["é",2,0]]`. The child sees `é`
as its incoming match. Its local match `ab🙂` begins at character 2. Restoring
the saved cursor leaves it at character 5 after the local match.

### Perl entry boundaries without an incoming match

A direct Perl root invocation starts without an incoming match. Its `I` block sees `undef` for
`entry_text()` and `entry_len()`, and its entry coordinates identify the cursor at rule entry.
In a root choice action, the first selected local match supplies the entry span. Later selections advance
the live cursor while the entry span stays on the first selection. `mark_entry_start(saved)` records
the entry start, and `rewind_entry_start()` moves back to it. A rule using legacy `@move_pos` still
captures the prefix before its first match and the text between matches with `capture_slice()`.

These examples are checked through native and freshly emitted Perl parsers, with repeated executions and warnings
enabled in the emitted host. Positions count Unicode scalars; lines and columns are one-based.

| Context and input | Entry text / width | Entry start / end | Cursor before / after entry rewind |
| --- | --- | --- | --- |
| Root `I`, empty input | `undef` / `undef` | `0` / `0` | `0` / `0` |
| Root edge matches `x` | `"x"` / `1` | `0` / `1` | `1` / `0` |
| Root edge matches `x` after input `\n# β\nx` | `"x"` / `1` | `5` / `6` | `6` / `5` |
| Child entered by a match of `🙂\nβ` | `"🙂\nβ"` / `3` | `0` / `3` | `3` / `0` |
| Child entered by a named empty capture | `""` / `0` | `0` / `0` | `0` / `0` |
| Child entered by a named capture of `0` | `"0"` / `1` | `0` / `1` | `1` / `0` |

The leading-trivia root entry is at line3, column1. The Unicode child spans line1, column1 through line2, column2.
An absent entry and a present empty match retain distinct text, width and capture values. A matched `"0"` string
is present and keeps its one-scalar width; false-looking text must not trigger the absent-entry fallback. All five entry-start
position/line/column helpers, entry marks and entry rewinds preserve these results without uninitialized-value
warnings. Previously emitted Perl artifacts must be regenerated to receive this lowering correction; the generated
format and typed source-location contract are unchanged. This repair is bounded to Perl and does not claim a new
cross-backend absence contract.

## Match helpers

Match helpers read the current local match being processed. Use them when the action wants the local slot's match, not the broader entry match.

| Helper | Result |
| --- | --- |
| `match_text()` | current local match text |
| `match_len()` | current local match width |
| `match_start_pos()` | current local match left-edge position |
| `match_end_pos()` | current local match right-edge position |
| `match_line()` | current local match left-edge line |
| `match_start_line()` | explicit alias for current local match left-edge line |
| `match_end_line()` | current local match right-edge line |
| `match_col()` | current local match left-edge column |
| `match_start_col()` | explicit alias for current local match left-edge column |
| `match_end_col()` | current local match right-edge column |
| `match_group(index)` | positional capture group by zero-based index, or `undef` |
| `match_groups()` | snapshot array of all current local-match positional capture groups |
| `match_named(name)` | named capture value, or `undef` |
| `match_has(name)` | `1` if that named capture exists, else `0` |
| `match_map()` | snapshot hash of current local-match named captures |
| `match_named_map()` | compatibility alias for `match_map()` |

Prefer the explicit `match_start_*` names when the surrounding code also talks about `match_end_*`. The shorter `match_line()` and `match_col()` names are still valid and mean the left edge.

An absent local match is not a zero-width match. Without a local match, `match_text()`, `match_group(...)`,
`match_named(...)`, `match_len()`, `match_start_pos()`, and `match_end_pos()` return `undef`; groups and maps are
empty, `match_has(...)` returns `0`, and line/column readers use the 1-based default `1`. By contrast, a real
zero-width match has length `0` and concrete start/end positions, even when both positions are `0`.

## Entry versus match example

```text
Top::
 -> Name .push
 LX { return(copy(Top)) }

Name:
 /(?<head>name)/
 /\s*=\s*/
 /(?<value>[A-Za-z_]+)/
 -> Name[1] {
   eq = match_text();
 }
 -> Name[2] {
   return(hash(
     "entry_text", entry_text(),
     "entry_name", entry_named(head),
     "local_text", match_text(),
     "local_name", match_named(value),
     "entry_group_count", count(entry_groups()),
     "local_group_count", count(match_groups()),
     "separator", trim(eq)
   ))
 }
```

The parent has already consumed the entry slot; the default child seeks its local matches:

- `entry_*` sees the captured first slot `name` from the match that brought `Name` into the current context.
- `match_*` sees the current local `Name` match, here the final slot `Alpha` when the input is `name=Alpha`.
- If this inline example is built directly, select `top_rule => Top` so the public entrypoint is explicit.

On input `name=Alpha`, the top accumulator returns
`[{"entry_group_count":1,"entry_name":"name","entry_text":"name","local_group_count":1,"local_name":"Alpha","local_text":"Alpha","separator":"="}]`.

This split is the main reason both helper families exist.

## Legacy compatibility helpers

The following older helpers remain useful when reading or migrating legacy specs:

| Helper | Preferred modern direction |
| --- | --- |
| `$CAPTURE` | `capture_slice()` or `name = capture_slice()` |
| `capture(label)` | `push(target, capture_slice())` when the target is explicit |
| `capture_if(label)` | `part = trim(capture_slice()); if(is_nonempty(part)) { push(target, part) }` for the common trimmed-and-nonempty append case; explicit `if(...)` around `capture_slice()` when custom filtering is needed |
| `CAPTURE_IF()` | `part = trim(capture_slice()); if(is_nonempty(part)) { push(current_rule, part) }` when replacing the legacy current-rule append shape |

The `label` argument on the legacy capture helpers is compatibility syntax. The active lowering uses the current rule context, not a new independent target selected by that label text. For `capture(label)`, `capture_if(label)`, and `CAPTURE_IF()`, that means the captured value is appended to the rule-local default accumulator array named after the current rule. New docs and examples should normally prefer explicit helper composition.

### Explicit cursor controls

Cursor-control helpers move or remember the live parser cursor. They do not
unwind parser state, do not restore side effects, and do not implement systemic
search-tree backtracking.

| Helper | Behavior | Use it when |
| --- | --- | --- |
| `save_cursor()` | Push the current live cursor onto the explicit cursor stack. | later action code may need to return to this exact cursor. |
| `restore_cursor()` | Pop the explicit cursor stack and move the live cursor to that saved position. Empty stack is a no-op. | paired code should retry or inspect from a previously saved cursor. |
| `rewind_match_start()` | Move the live cursor to the current local-match start. | the current local match was consumed only to inspect a boundary and should be re-scanned by the next rule-level match. |
| `rewind_entry_start()` | Move the live cursor to the entry/initial-match start for this context. | the whole entry match should be re-scanned by the next rule-level match. |
| `capture_until_boundary(rule[, ...])` | From the live cursor, seek for the earliest match of any named boundary rule, capture the text before it, and leave the cursor at that boundary start. Regenerated Perl parsers retain complete private boundary regex catalogs, including flags; previously emitted parsers using this helper must be regenerated because accepted v2 metadata does not detect their missing catalog. | an open-ended payload should stop before the next structural token without consuming and rewinding that token. |

Keep these semantics separate. `save_cursor()` / `restore_cursor()` are an
explicit stack. `rewind_match_start()` / `rewind_entry_start()` are direct
lifecycle-anchor rewinds and do not use hidden stack state.

In Perl, the two rewind helpers return their validated position while moving the
cursor. A bound result can already compose with Number/text methods:

```text
position = rewind_entry_start();
formatted = position.add(1).cat("!");
```

Perl also supports the direct form `rewind_entry_start().add(1).cat("!")`.
The physical rewind happens before its consumers, and the position value is
captured before later operand effects. Defined zero skips lazy defaults.
Incompatible Array/Hash consumers return null without evaluating their operands;
the rewind itself still happens.

A noncontainer read may recover another type:
`rewind_match_start()[0].coalesce(["a","tail"])[-1].uppercase()` returns `"TAIL"`
after rewinding. The Number is not indexed as an Array: that read is null, then
the explicit default supplies an Array. Compatible `with` bodies can likewise
return Arrays for signed selection and String methods. Pure functions should
receive the resulting Number explicitly from the ordinary parser action.

`save_cursor()` and `restore_cursor()` return null in Perl and remain statement
controls. Regenerate affected previously emitted Perl parsers with the updated
builder to use the direct rewind-result forms.
Rust also returns and composes the character-based position from these documented
zero-argument rewind calls across native, reconstructed and generated-plan
execution. Rebuild applications with the updated Rust runtime. The original
physical cursor setters and generated format stay the same. All four Rust cursor
controls require zero arguments. For example, `rewind_entry_start(1)` and
`restore_cursor(extra:1)` fail with `helper_arity_mismatch` before evaluating
arguments or running the helper. Adding a trailing codeblock fails during
compilation. The existing parser-state restriction in pure functions takes
priority over argument validation.

Dart now also returns character-based Numbers from successful zero-argument
rewinds and supports the same guarded continuations and Array recovery. Missing
anchors still yield null. Rebuild applications with the updated Dart runtime.
All four Dart cursor controls now reject surplus arguments with
`helper_arity_mismatch` before helper effects, retaining pure-function priority
and the compiler rejection of trailing codeblocks. For example,
`save_cursor(1)` fails before adding a cursor checkpoint.

Julia now also returns validated character-based Numbers
from the two successful zero-argument rewinds, including direct guarded methods
and Array recovery; absent anchors remain null. Rebuild Julia runtime/apps.
All four Julia cursor controls reject surplus arguments with
`helper_arity_mismatch` before helper effects. For example,
`rewind_match_start(extra:1)` fails without rewinding. Pure-function restrictions
still take priority; trailing codeblocks still fail at compilation.

The installed PUC Lua 5.5.1 and LuaJIT runtimes also return and compose these
character-based rewind Numbers, preserving zero, missing-anchor null and
`save_cursor()`/`restore_cursor()` null results. Existing zero-argument checks
remain in force. Rebuild applications with the updated Lua runtime. This
focused implementation does not establish support on the declared Lua 5.4 host.

Ordinary Perl eager blocks and `with`
bodies also support these four cursor statements while keeping block returns
local. For example:

```text
save_cursor();
text = "kept".with() { rewind_entry_start(); return(value) }.uppercase();
restore_cursor();
```

The body rewinds and returns its local value; `.uppercase()` still runs, then the
outer action restores its saved cursor. Previously emitted Perl parsers affected
by the earlier eager-body return escape must be regenerated.

A parent default loop must also advance or terminate after a child rewind. An
existing Perl loop can reselect the same child indefinitely after it rewinds to
the iteration origin. For a one-child result wrapper, an explicit action
`-> Value { return(call(Value)) }` returns directly. The general progress/count/
lifecycle repair is tracked separately from Number result composition.


The previous `BACKTRACK()` / `IBACKTRACK()` and lowercase `backtrack(label)` /
`ibacktrack(label)` spellings are not current portable API. Use the explicit
helpers above in new specs.

Because a rewind is just a local cursor move, the family of the rule entered for
the next match still determines its policy. An AND-family rule must succeed
contiguously from the rewound cursor; a default/OR-family rule may seek forward
from that position.

For open-ended captures, prefer a structural boundary when available:
`capture_until_boundary(rule[, ...])` can detect that the next named structural
rule would match without consuming that token, capture up to the boundary, and
leave the cursor ready for the normal rule path. If the named boundary rules are
valid but no later boundary is found, it captures through end-of-input and moves
the cursor to end-of-input. If none of the requested boundary rules can be
resolved, it returns `undef` and leaves the cursor unchanged.

Perl, Rust, Dart, Julia and the checked PUC Lua/LuaJIT hosts support direct ordinary String and Number chains from `capture_until_boundary(...)`. With an `End` rule matching `END`, `return(capture_until_boundary(End).coalesce("missing").cat("!"))` on `αβ:ENDTAIL` returns `"αβ:!"` and leaves the live cursor at `3`; `END` remains unconsumed and the anonymous capture origin stays at `0`. `capture_until_boundary(End).coalesce("").length().add(1)` returns `4` in the initial state. Repeated reads at that boundary return defined empty text and skip lazy fallbacks. A usable boundary with no later match captures through EOF; an unresolved boundary returns null without moving. The captured String is retained before later consumer effects. Malformed missing argument slots keep their existing rejection and error phase. Regenerate older Perl modules affected by the direct-chain compiler gap. Rust preserves these results across native, restored and generated-plan routes without a runtime change, including its existing caller callback effects and function restrictions. Quoted-comma and earliest-boundary checks cover the recorded forms. Dart also preserves the target across native, restored and generated-plan execution without a runtime change, including existing caller callback effects and typed function restrictions. Julia also preserves the target across native, reconstructed, generated-plan and same-process freshly loaded emitted Module routes without a runtime change. PUC Lua 5.5.1 and LuaJIT also preserve the boundary-result target across native, restored, generated-plan and freshly loaded modules without a runtime change. Declared Lua 5.4 and full source/context/portable admission are assessed separately.

In Perl, a quoted argument is one boundary label even when it contains commas.
Quotation does not make an unknown label usable. This example defines only `b`
and `end`; the label `a,b,c` stays unresolved and never selects the `b` rule:

```text
Top::
 I { body = capture_until_boundary("a,b,c", end); return(hash("body", body, "cursor", cursor_pos(), "rest", cursor_rest())) }
b: /b/
end: /END/
```

For input `body b rest`, Perl returns
`{"body":"body b rest","cursor":11,"rest":""}`: `end` is usable but absent,
so the helper captures through EOF. With only `capture_until_boundary("a,b,c")`,
it returns `undef` and leaves the cursor at zero. A matching boundary still remains
unconsumed:

```text
capture_until_boundary("end", 'b')  # input: xx b END; body: "xx "; cursor: 3
capture_until_boundary("", '', end) # empty labels omitted; input: xx END; cursor: 3
```

Perl decodes escaped quotes and backslashes inside a recognized label before
lookup; surrounding spaces inside quotes remain label data. Commas need no
backslash escape. An unknown escape such as `\,` retains its backslash as label
data. It also works inside assignments, returns and hash values:

```text
Top::
 I { body = capture_until_boundary("a\,b", end); return(hash("body", body, "cursor", cursor_pos(), "rest", cursor_rest())) }
end: /END/
```

With input `xx END`, Perl returns `{"body":"xx ","cursor":3,"rest":"END"}`.
Only `end` resolves; the whole `a\,b` label stays unresolved. The same input with
`return(capture_until_boundary('a\,b', end))` returns `"xx "`. Repeated calls at
that cursor return an empty capture and keep `END` unconsumed. These observations
cover the Perl route; they do not establish the other backends' escape handling.

The Julia interpreter implements this full cursor-control and structural-boundary
contract as of `JULIA-BACKEND-PARITY.4.4`, including character-based public
offsets over its internal UTF-8 code-unit cursor and consume-mode continuation
from explicitly restored or rewound positions.

Lua implements the same boundary behavior as of `LUA-BACKEND-PARITY.4.3.7.5`:
it caches usable compiled rule alternations, always seeks regardless of surrounding
parse mode, and passes the shared semantics on PUC Lua and LuaJIT.

The public signature requires at least one rule. Do not rely on a zero-argument
call: Perl currently leaves it unresolved until a generated-handler failure,
while Rust, Dart, Julia, and Lua return `undef` without moving. Cross-backend
normalization belongs to `FUTURE-PARITY-BACKLOG.5`.

## Choosing the smallest helper

Use this rule of thumb:

- Use anonymous `capture_slice*` helpers when one rolling boundary is enough.
- Use `capture_take*` when the read should also advance that rolling boundary.
- Use named `mark_*` plus `capture_*_from(...)` when multiple boundaries must survive.
- Use `capture_between(...)` when both span edges are explicit marks.
- Use `cursor_*` when the live parser cursor is the concept.
- Use `input_*` when the whole input is the concept.
- Use `entry_*` for the match that brought this context into existence.
- Use `match_*` for the current local match.

The goal is not to memorize every helper at once. The goal is to make the boundary and movement semantics visible at the call site.

## Deeper reference

For the full boundary-helper contract catalog including cursor helpers, immediate-match helpers, and whole-input helpers with emitted-Perl lowering, see `USER_GUIDE_ActionIR_Contracts.md` in the repo root. The source-boundary section there is the exhaustive working reference while this chapter remains the high-level map.
