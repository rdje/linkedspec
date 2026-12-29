# Values, Containers, and Flow Helpers

This chapter gives the public mental model for LinkedSpec’s value and control-flow helpers.

For the method-by-method public reference, read [Value, Container, and Flow Helper Reference](value-container-flow-helper-reference.md) after this chapter. This chapter explains how to think about the surface before diving into exact helper choices.
## Typed values and constructors

The core typed working-value reads are bare identifiers:

```text
name
items
meta
```

These are DSL spellings. They are not Perl sigils. Public examples and migrated specs use the canonical forms above.

`items` reads the array/list value currently bound to `items`, and `meta` reads the harray value currently bound to `meta`. Quoted strings are literal values, not variable-name aliases: `array("items")` constructs an array payload containing the string `"items"`, and `hash("key", value)` constructs a key/value hash. Prefer direct shape literals (`["literal"]`, `{ "key" : value }`, `[]`, `{}`) as the terse constructor spellings in new examples.

Single and double quotes have the same value rules. Within either form, `\\`,
`\"`, and `\'` insert a backslash or quote. Other backslash sequences keep the
backslash and the following character. For example, `\r` and `\n` keep their
written characters, and `\s` retains its meaning when a helper uses the string
as a regex pattern. Dollar signs and at-signs are literal inside either quote
style.

```text
Top::
 I { return(["a\r\nb", 'a\r\nb', "@capture_gaps"]) }
```

The JSON result is `["a\\r\\nb","a\\r\\nb","@capture_gaps"]`.

```text
Top::
 I { return(["\\", "\"", '\'']) }
```

This returns a backslash, a double quote, and a single quote. The JSON result is `["\\","\"","'"]`.

Multi-argument constructors read values inside user functions too: `array(value, value)` and `[value, value]` produce the same pair. See the
[complete function example](value-container-flow-helper-reference.md#array-constructors-inside-functions), including a local assignment separated from its return by a newline.
## Value kinds, numeric notation and callable results

One working name holds one current value: scalar, array, harray (hash), or codeblock. Assigning a different kind replaces that binding. Integer and real notation describe numeric values, rather than separate variable namespaces. Strings, numbers, booleans and null (`undef`) remain observably different: numeric helpers accept finite numbers and their contracted decimal strings, reject boolean/null, and return numeric `1`/`0` for comparisons. Logical helpers return booleans. Scalar text normalization converts false to `"0"`, so `flag = false; return(flag.cat("q"))` returns `"0q"`.

An eager expression block executes now; a deferred `{|parameters| ... }` codeblock executes when called and reads the caller's current working bindings. Receiver operations apply to the yielded value. For example, this returns `["a", "b"]`:

```text
Top: /x/
 I { cb = {|| return(["b","a"]) }; return(cb().sorted()) }
```

This demonstrates an array operation on the call result. It supplies no separate codeblock method table or guarantee that every operation accepts every kind. Literals, bare reads, direct indexing, assignment, eager blocks and deferred literals are distinct syntax roles; helper calls and receiver methods are separate operations. Use each helper’s signature to choose its inputs and continuations: `split` reads a string and produces an array, while a parser-state statement has different rules from a pure value method. A recognized helper name alone does not establish a receiver method or support in every callable context.
### Rust numeric transport

Rust numeric values use binary64 precision. Large finite values keep that value through JSON output and serialized/generated parsers; this does not provide arbitrary-precision integer arithmetic.

Whole values within signed64 or unsigned64 bounds use exact integer JSON tokens. Wider finite values use floating JSON. Rust preserves negative zero in JSON, while scalar text spells it `0`. This parser demonstrates wide values beside an ordinary integer:

```text
Top: /x/
 I { return([100000000000000000000,-100000000000000000000,42]) }
```

For input `x`, the result contains the numeric values `1e20`, `-1e20` and `42`. Decimal versus exponent notation does not change those values. Numeric text consumers also preserve the value:

```text
Top: /x/
 I { value=100000000000000000000; return([trim(value),length(value),hash(value,7)]) }
```

On Rust this returns `["100000000000000000000",21,{"100000000000000000000":7}]`. The hash constructor converts its key to text; a numeric bracket in a nested write selects an array. Positive nested-write selectors and integer source metadata are checked against the host index bound. Out-of-range writes fail before structural changes. Ordinary array reads and bounded counts keep their existing coercions.

Embedding a nonfinite Rust numeric value produces JSON null. The portable `cat` spelling contract remains distinct from this numeric transport behavior.

### Current Dart numeric limits

Dart numeric helpers now preserve finite wide values and prevent signed integer
wrap. Exact signed64 inputs and in-range integer results stay integers; wider
results use finite binary64 numbers. This provides no arbitrary-precision public
value. The following expressions are checked through native and JSON-restored
specifications:

| Expression | Dart result |
| --- | --- |
| `num_add(100000000000000000000,0)` | number `1e20` |
| `num_add(-100000000000000000000,0)` | number `-1e20` |
| `cat(100000000000000000000,"")` | `"100000000000000000000"` |
| `cat(-100000000000000000000,"")` | `"-100000000000000000000"` |
| `num_add(9223372036854775807,1)` | number `9223372036854775808.0` |
| `num_abs(-9223372036854775808)` | number `9223372036854775808.0` |
| `num_add(9223372036854775807,1,-1)` | integer `9223372036854775807` |
| `num_mod(9223372036854775807,3)` | integer `1` |
| `num_mod(100000000000000000000,-3)` | integer `-2` |
| `num_avg([9223372036854775807,9223372036854775807])` | integer `9223372036854775807` |
| `num_median([9223372036854775807,9223372036854775807])` | integer `9223372036854775807` |
| `num_floor(100000000000000000000)` | number `1e20` |

Integer addition, subtraction, multiplication and sum retain exact intermediate
values until the final result is projected. Integer division retains an exact
integral quotient when available. Absolute value, rounding, remainder, range and
mean/median avoid the former wrapped or saturated intermediates. Whole doubles
normalize to integers only within `[-2^63,2^63)`; the upper bound is exclusive.
Other binary64 rounding still applies and nonfinite results return `undef`.

Strict decimal inputs, arities and invalid-to-null behavior retain their existing
rules. Helper `-0.0` becomes integer `0`; a direct `-0.0` literal retains its sign,
and scalar text renders zero as `"0"`. Wider number text uses Dart's finite-number
spelling without a redundant `.0`; scientific versus decimal spelling across
backends remains a separate policy. Hash key conversion has its own adapter.

The focused contract and direct dependent checks pass. Generated-plan, fresh
emitted and primary numeric admission remain deferred under the separate carrier
verification task.

At the adjacent mixed-number boundary, both Perl and Dart currently return `1`
for `num_eq(9223372036854775807,9223372036854775808.0)` and `0` for the corresponding
`num_lt`. These qualified reference observations are preserved; the separate
precision/coercion decision remains pending.

### Perl rounding

Perl's `num_round` rounds exact halves away from zero. A represented value just
below half rounds to the nearest integer, and an already represented integer
keeps its exact value. On the supported 64-bit Perl, this spec returns
`[0,0,1,-2,9007199254740993]` for input `x`.

```text
Top::
 /x/ -> Done {
   return([
     num_round("0.49999999999999994"), round("-0.49999999999999994"),
     num_round(0.5), num_round(-1.5), num_round(9007199254740993)
   ])
 }
Done:
 /x/
```

### Perl remainders

`num_mod` accepts whole operands and gives a nonzero remainder the divisor's
sign. Perl computes the remainder before converting it to the runtime's
number representation. An exact result within the native integer range keeps
all its digits, including when an operand exceeds that range. Dividing by zero
and passing a fractional operand both return `undef`.

On 64-bit Perl, this spec returns `[1,-2,7766279631452241930,null,null]` for input `x`.

```text
Top::
 /x/ -> Done {
   return([
     num_mod(9223372036854775807,3), mod(9223372036854775807,-3),
     num_mod("100000000000000000000",9223372036854775807),
     num_mod(7,0), num_mod(4,2.25)
   ])
 }
Done:
 /x/
```

### Lua absolute value and rounding

`num_abs` returns the positive magnitude of the smallest PUC Lua integer,
`-2^63`, using a finite floating-point result. `num_round` leaves a represented
integer intact and rounds exact halves away from zero. Both supported Lua hosts
return `[9223372036854775808,0,-2]` for this spec on input `x`.

```text
Top::
 /x/
 E { return([num_abs(-9223372036854775808), num_round("0.49999999999999994"), num_round(-1.5)]) }
```

### Lua sums, differences and means

PUC Lua preserves exact integer addition, subtraction, sums and ranges across an
intermediate overflow. The final result stays an integer when it fits and uses a
finite floating-point value for a wider magnitude. An integer-only average or
even median uses its exact sum before converting the result. Both Lua hosts can
also compute a finite mean when the sum of the floating operands overflows.

For input `x`, PUC Lua returns `[9223372036854775808,9223372036854775807,-0.5]`.
LuaJIT uses its own represented operands and returns
`[9223372036854775808,9223372036854775808,0]`.

```text
Top::
 /x/
 E {
   return([
     num_add(9223372036854775807,1),
     num_add(9223372036854775807,1,-1),
     num_avg([-9223372036854775808,9223372036854775807])
   ])
 }
```

### Lua products

PUC Lua keeps an all-integer product exact until it selects the result's host
number. A final signed integer stays exact. A wider finite magnitude becomes a
floating-point value. Both Lua runtimes return zero when a validated operand
is zero and return `undef` for a product outside the finite range.

For input `x`, this spec returns `[18446744073709551616,-9223372036854775808,0]`
on both hosts.

```text
Top::
 /x/
 E { return([num_mul(4611686018427387904,4), num_mul(4611686018427387904,2,-1), num_mul(99,0)]) }
```

### Lua quotients and remainders

When division of whole operands produces an exact integer, PUC Lua can retain
that integer even if a floating conversion of an operand would lose bits.
`num_mod` uses the divisor's sign for nonzero remainders. Both runtimes return
`undef` for a zero divisor, and modulo also requires whole operands.

For input `x`, PUC Lua returns `[9223372036854775807,1,-2]`. LuaJIT represents
the literal as `2^63` and returns `[9223372036854775808,2,-1]`.

```text
Top::
 /x/
 E {
   return([
     num_div(9223372036854775807,1),
     num_mod(9223372036854775807,3),
     num_mod(9223372036854775807,-3)
   ])
 }
```

### Current Dart lexical ordering

Dart lexical helpers now compare valid strings in Unicode scalar order. The
shorter exact prefix comes first and no Unicode normalization is performed.
Composed `é` and the sequence `e` plus U+0301 stay distinct. Sorting is lexical
even for numeric values: `sorted([2,10])` returns `[10,2]`, preserving the integer
elements.

For U+E000 (low below) and U+10000 (high), the checked native/restored results are:

| Operation | Dart result |
| --- | --- |
| sort `[low,high]` | `[low,high]` |
| keys of `{low:1,high:2}` | `[low,high]` |
| values ordered by those keys | `[1,2]` |
| `str_lt(low,high)` | `true` |
| `str_gt(low,high)` | `false` |

For input `x`, this returns `["e","é","é"]`, preserving the two different Unicode
spellings:

```text
Top::
 -> Done { return(sorted(["é","é","e"])) }

Done:
 /x/
```

Hash `walk_leaves`, `map_leaves`, `reduce_leaves` and `map_leaves!` follow the same
scalar key order at each depth. Source copies, callback scope restoration and
the mutating form's final rebinding retain their existing behavior. Array-tree
traversal remains in index order. Focused native/restored contract and direct
dependent checks pass; generated and primary lexical admission remain deferred.

The maximum-scalar Perl reference case returns the expected sort but emits source
validation diagnostics for U+FFFF/U+10FFFF. That source boundary has a separate
repair owner; no clean file/transport admission is claimed for those characters.

### Lua input-slice clipping

`input_slice` uses zero-based Unicode scalar offsets into the whole input.
Lua clips the start to the end of input and clips the width to the available
length. A zero width or a start at or beyond the end returns the empty string.

| Expression on `x🙂éZ` | Result on PUC Lua and LuaJIT |
| --- | --- |
| `input_slice(1,9223372036854775807)` | `"🙂éZ"` |
| `input_slice(3,9223372036854775807)` | `"Z"` |
| `input_slice(4,9223372036854775807)` | `""` |
| `input_slice(7,9223372036854775807)` | `""` |
| `input_slice(1,1)` | `"🙂"` |
| `input_slice(1,"2.0")` | `undef` |

This spec returns `["🙂éZ","","🙂"]` for input `x🙂éZ`.

```text
Top::
 -> Done {
   return([input_slice(1,9223372036854775807), input_slice(4,9223372036854775807), input_slice(1,1)])
 }
Done:
 /x/
```

### Current Dart slice clipping

Dart array `slice`, character `substr` and whole-input `input_slice` clip an
accepted nonnegative width to the remaining source before calculating the end.
A maximum integer width therefore returns the remaining suffix safely.
Character and input offsets count Unicode scalars, so an emoji occupies one
position. At or beyond the end, the result is an empty array or string.

| Expression | Input when needed | Dart result |
| --- | --- | --- |
| `slice([1,2,3],1,9223372036854775807)` | — | `[2,3]` |
| `"abc".substr(1,9223372036854775807)` | — | `"bc"` |
| `substr("a🙂é",1,9223372036854775807)` | — | `"🙂é"` |
| `input_slice(1,9223372036854775807)` | `xabc` | `"abc"` |
| `input_slice(4,9223372036854775807)` | `xabc` | `""` |
| `input_slice(1,1)` | `x🙂éZ` | `"🙂"` |

For input `xabc`, this returns `"abc"`. The slice reads absolute input positions;
it does not advance the cursor beyond the child match:

```text
Top::
 -> Done { return(input_slice(1, 9223372036854775807)) }

Done:
 /x/
```

Array results remain independent copies. Boundary expressions execute once in
their authored order. Omitted substring length still reads the suffix; explicit
null retains its documented null result. Use `input_text()` for whole input.
Focused native/restored and direct dependent checks pass; wider generated and
primary slice admission remain deferred.

### Evaluated values and later side effects

Perl retains each evaluated array element, hash key/value and callable argument before the next operand executes. A later assignment or mutation updates the working binding; earlier values retain what was read. This returns `["before","inside","inside"]`:

```text
Top: /x/
 I { marker = "before"; change = {|| marker = "inside"; return(marker) }; return([marker, change(), marker]) }
```

The same rule covers `array(...)`, `hash(...)`, dynamic hash keys, eager blocks and assignment expressions. Explicit `flat`, `flat_array` and `flat_hash` splices keep their list behavior; ordinary container values stay nested.

A pipeline in a value position preserves its source. With `items=["alpha","beta","beta"]`, `parts=filter_match(uniq(uppercase_each(items)),/^B/)` sets `parts` to `["BETA"]` and leaves `items` unchanged. Standalone `uppercase_each(items); uniq(items); filter_match(items,/^B/)` instead rebinds `items` to `["BETA"]`.

For `values=["alpha","beta","alpha","apple"]`, `return(array(filter_match(uniq(uppercase_each(values)), /^A/)))` returns `[["ALPHA","APPLE"]]`: the pipeline supplies one Array operand. Returning the pipeline directly gives `["ALPHA","APPLE"]`. To splice it into a constructor, use `return(array(flat(filter_match(uniq(uppercase_each(values)), /^A/))))`. The empty case also preserves the distinction: `array(filter_match(values,/^Z/))` gives `[[]]`, while `array(flat(filter_match(values,/^Z/)))` gives `[]`.

Array mutation creates an updated binding. For `items = ["old"]` and a callback that runs `push(items,"new")`, `[items, change(), items]` retains `["old"]` first and the updated `["old","new"]` last. A separately saved earlier binding also stays old. This follows the existing mutation contract; the evaluation boundary does not add recursive copying of arbitrary host objects.
### Current Perl limits

The six numeric aggregate reducers and `sorted`/`take` execute inside Perl codeblocks. See the worked [selection examples](#sorting-and-taking-inside-perl-codeblocks). Deferred `count` and `first` also execute; see [their selection contract](#counting-and-selecting-first-inside-perl-codeblocks). Registered array pipelines and terminal `length` also work; see [the examples below](#registered-array-pipelines-and-length). Deferred `.last()` remains unsupported. Deferred booleans and floating literals retain their kinds; see [literal examples](#literal-kinds-inside-perl-codeblocks). The observations establish no new cross-backend result, and complete per-operation reference coverage remains in progress.
### Registered array pipelines and length

On Perl, registered functions can sort and take array parameters, local bindings and rest arguments. Selection returns a copy; empty or non-array inputs yield `[]`. This complete parser returns `[[1,10],[1,10],2,[2,10,1]]` for input `x`:

```text
fn select_items(items) { return(items.sorted().take(2)) }
Top: /x/
 I { items = [2,10,1]; cb = {|| return(select_items(items)) }; return([select_items(items),cb(),items.sorted().take(2).length(),items]) }
```

`length(value)` / `value.length()` measures a string or array. The receiver takes no arguments and ends its chain. Invalid arity or a continuation returns `undef` before receiver or argument effects, including inside deferred bodies. A free-call result can start a new chain: `length([2,10,1]).abs()` returns `3`. This action body returns `[null,""]`:

```text
seen = ""; source = {|| seen = cat(seen,"s"); return([2,10,1]) }; cb = {|| return(source().sorted().take(2).length().abs()) }; return([cb(),seen]);
```
<a id="counting-and-selecting-first-inside-perl-codeblocks"></a>
### Counting and selecting first/last inside Perl codeblocks

`count(values)` / `values.count()` returns the array length. `first(values)` / `values.first()` returns the stored first element; `last(values)` / `values.last()` returns the stored last element. Empty or non-array values yield `0` for count and `undef` for either selection, including harray inputs. Free calls take exactly one argument; receiver calls take none. Invalid arity returns `undef` before evaluating any receiver or arguments.

All three helpers work in deferred bodies. This returns `[[2,1,10],[2,10,1]]`, preserving the source:

```text
items = [2,10,1];
cb = {|| return([items.sorted().take(2).count(),items.sorted().take(2).first(),items.sorted().take(2).last()]) };
return([cb(),items]);
```

First and last preserve numbers, strings (including `"0"` and `""`), false, null, arrays, harrays and callable records. Existing invocation copying keeps the caller's array intact; this returns `[[9,1],[[2,1],[]]]`:

```text
items = [[2,1],[]];
cb = {|values| return(values.first()) }; chosen = cb(items);
chosen[0] = 9; return([chosen,items]);
```

Receiver count/first/last terminate a fluent chain. A continuation returns `undef`. A free-call result can start a new chain, or save a receiver result and operate on that binding separately. This returns `[null,3,null,"2!",null,"1!"]`:

```text
items = [2,10,1];
cb = {|| return([items.count().abs(),count(items).abs(),items.first().cat("!"),first(items).cat("!"),items.last().cat("!"),last(items).cat("!")]) };
return(cb());
```

Invalid receiver continuations skip receiver and operand effects. This returns `[null,""]`; a valid `tap(items).count()` would evaluate tap once:

```text
seen = ""; items = [2,10,1];
tap = {|value| seen = cat(seen,"r"); return(value) };
cb = {|| return(tap(items).count().abs()) };
return([cb(),seen]);
```

Selecting a codeblock preserves its callable behavior. This returns `"picked"`:

```text
maker = {|| return("picked") }; items = [maker];
cb = {|| return(first(items)) }; chosen = cb(); return(chosen());
```

Regenerate saved Perl parser source after upgrading. Registered-function and other backend availability follow their separately documented limits.
### Sorting and taking inside Perl codeblocks

`sorted(values)` returns a lexical sorted copy; `values.sorted()` is the receiver form. For numbers `[2,10,1]`, lexical order is `[1,10,2]`. This is not numeric sorting. `take(values,count)` and `values.take(count)` return a new array containing the first `count` elements. Omitting the count selects one element. Neither operation reorders or replaces the source binding.

Here are complete action bodies for `Top: /x/` with `I { ... }`. The first returns `[4,[3,1,8]]`: the reducer consumes the first two sorted values and the input stays intact.

```text
items = [3,1,8];
cb = {|| return(items.sorted().take(2).sum()) };
return([cb(),items]);
```

The default count selects `"a"` and returns `["a"]`:

```text
cb = {|values| return(values.sorted().take()) };
return(cb(["b","a","c"]));
```

Changing the selected array leaves the argument intact. This returns `[["changed","b"],["a","b","c"]]`:

```text
items = ["a","b","c"];
cb = {|values| return(take(values,2)) };
chosen = cb(items); chosen[0] = "changed";
return([chosen,items]);
```

On Perl, an empty or non-array source produces `[]`. A supplied `take` count must match the existing integer spelling rule: decimal integers and integer strings such as `"2"` work; negative, fractional, null and nonnumeric counts select nothing. A count larger than the input returns all its elements. For a non-array source, the count expression is skipped. Otherwise source and count run once, in that order. These are Perl rules; they do not establish cross-backend count normalization.

`sorted` requires one free-call argument and zero receiver arguments. `take` requires one or two free-call arguments and at most one receiver argument. Invalid shapes return `undef` before operands run. Malformed serialized fluent argument lists raise typed `invalid_codeblock_body` errors and preserve the record and caller values. Array reducers terminate a receiver chain: `items.sorted().take(2).sum()` works; adding `.abs()` returns `undef` before the receiver or count runs. A separately returned scalar can begin another chain.
#### Scalar kinds after sorting

Sorting preserves each element's scalar kind through codeblock arguments and returned containers. Numbers stay numbers; numeric-looking strings stay strings. The selected numeric value below remains a valid array-write index. This returns `[[[1,10,2]],["zero","changed","two"],[2,10,1]]`:

```text
items = [2,10,1];
keep = {|values| return([values]) };
saved = keep(items.sorted());
index = saved[0][0];
target = ["zero","one","two"];
target[index] = "changed";
return([saved,target,items]);
```

For string inputs, the selected `"1"` remains an harray key. This returns `[[["1","10","2"]],{"1":"changed"},["2","10","1"]]`:

```text
items = ["2","10","1"];
keep = {|values| return([values]) };
saved = keep(items.sorted());
key = saved[0][0];
target = {"1":"old"};
target[key] = "changed";
return([saved,target,items]);
```

Regenerate saved Perl parser source after upgrading to use this sorting behavior.
## Per-rule default accumulator

Every generated rule handler has a local array named after the rule. In a rule named `Parent`, the conventional accumulator is `@Parent`; in a rule named `sub_gui_list`, it is `@sub_gui_list`.

The compact shorthand that uses this convention is:

```text
push(Child)
```

Inside `Parent`, that means "call `Child` and append the child result into `@Parent`."

If `Child` returns an array-like payload and only one element should be appended, use:

```text
push(Child, 1)
```

That appends `call(Child)->[1]` into the current rule accumulator.

Use this convention when the rule name is the best name for the collection. If a domain name is clearer, keep the target explicit:

```text
push(Child, children)
push(children, child)
child_text = trim(capture_slice())
if(is_nonempty(child_text)) { push(children, child_text) }
```

With either whole-result form, a child that returns `false` appends the Boolean
value. On Lua, the following spec returns `[[false],[false],false]` for input
`x`. The first two values are the implicit and explicit accumulators. `retv`
holds the most recent child result.

```text
Top::
 I { explicit = [] }
 /x/
 E {
   push(Child)
   push(Child, explicit)
   return([Top, explicit, retv])
 }

Child:
 /x/
 E { return(false) }
```

Most helpers do not guess the current rule array. They can still read or mutate it when you name it explicitly, for example `Parent`, `push(Parent, value)`, or `return(hash("children", copy(Parent)))`.
## Assignment

Use `set(target, source)` or `target = source` to replace a target value. New examples should prefer the operator form when it is clear at a glance.

Examples:

```text
name = entry_group(0);
items = [];
meta = { "kind" : "token", "line" : entry_line() };
```

Use assignment when you want to set or replace the target. Assignment remains valid as a statement, and assignment forms are also value expressions. `name = "ok"` and `=(name, "ok")` store the scalar and yield it. Direct shape assignments such as `items = [value]`, `set(items, [value])`, `=(items, [value])`, and `meta = { key : value }` bind the array or hash as the current typed value of the bare target and yield that stored value. Mutation assignments also compose as values: `items += value` mutates the named array and yields the updated array snapshot, while `meta[key] = value` mutates the typed root selected by the evaluated key and yields the updated root snapshot. On all five backends, a string selects harray and a nonnegative integer selects array. These forms compose in `return(...)`, helper arguments, expression-valued blocks, user functions, or compatible receiver chains. In ordinary Perl actions, balanced parentheses preserve assignment values: `chosen = [[1]]; saved = (chosen[0][0] = 2); chosen[0][0] = 3; return([saved,chosen])` yields `[[[2]],[[3]]]`. Nested groups and grouped helper arguments use the same mutation rules. Deferred codeblocks retain their existing raw-group restriction.

Nested value-path assignment uses the same direct bracket path on the left side:

```text
payload = { "items" : [{ "name" : "old" }] };
payload["items"][0]["name"] = "new";
payload["items"][1] = { "name" : "tail" };
```

Nested writes mutate the typed array/harray value held by the bare variable. On all five backends, every bracket is evaluated as an ordinary value expression: a string selects an harray and a nonnegative integer selects a zero-based array. An absent root is created from the first selector, and a missing intermediate is created from the next selector. Existing null or another wrong kind is never coerced. Arrays remain dense: an existing index may be replaced and index `length` may append, while a larger gap fails. Segments evaluate once left-to-right, then the RHS once; isolated structural building begins afterward. Success commits and returns a detached updated root. Invalid selectors, kind conflicts, and gaps throw typed nested-write diagnostics without a partial path commit. Reads leave missing and null paths unchanged; see the executed [read-purity examples and Perl evaluation details](value-container-flow-helper-reference.md#read-purity).

This behavior is implemented on Perl, Rust, Dart, Julia, PUC Lua, and LuaJIT. Lua carries the same typed path through native, reconstructed, generated-plan, emitted-module, and primary-CLI routes. `.19.7` admits its exact portable capability row, `.19.8` supplies exact six-runtime recurrence, and `.19.9` closes public no-drift.
### Nested-write creation, dense arrays, conflicts, and evaluation order

An absent root and all unambiguous intermediates can be created by one write:

```text
document["sections"][0]["title"] = "Intro";
```

The result is `{ "sections" : [{ "title" : "Intro" }] }`. The string segment creates an harray, the integer segment creates a dense array, and the final string creates the leaf field. A write to an existing array may replace an element or append exactly at its current length:

```text
document = ["a"];
document[1] = "b";
```

That produces `["a", "b"]`. Starting again from `["a"]`, `document[2] = "gap"` fails with `nested_write_array_gap` and leaves `document` as `["a"]`. Likewise, this fails with `nested_write_kind_conflict` and preserves the scalar at `document["item"]`:

```text
document = { "item" : "scalar" };
document["item"]["name"] = "new";
```

For `document[first_segment()][second_segment()] = rhs_value()`, the two segment expressions run exactly once in left-to-right order, then the RHS runs exactly once. Only then does the runtime snapshot the target and validate the structure on an isolated copy. Completed expression side effects remain ordinary effects if validation later fails, but no partial container path is published. A successful assignment publishes once and yields a detached updated-root value: later mutation of that result cannot alias the stored `document`.

For example, the right-hand expression below stores `["rhs"]` before the outer
write checks index `2`. The outer write raises `nested_write_array_gap`, leaving
`document` bound to `["rhs"]` in the failing action frame.

```text
document = [];
document[2] = { document = ["rhs"]; "outer" };
```

Lua's regression suite checks that result after a failed action by inspecting a retained interpreter frame.
It checks whether the binding exists separately from its value, so an absent `document` and an explicitly
null `document` are distinguishable. Public parse cases also check the diagnostic and evaluation order.

## Pushing values

Use `push(target, value)` when you want to append.

Example:

```text
child = call(Child);
push(items, child);
```

Do not use whole-array assignment when you mean append.

```text
set(items, child);
```

That replaces the whole array. It does not append to it.
## Returning payloads

Use `return(payload)` for modern structured returns.

Examples:

```text
return(hash("kind", "token", "text", entry_text()));
return(array("?node:", name, copy(children)));
return({ "kind" : "token", "text" : entry_text(), "tags" : [tag, true] });
```

`return_undef()` remains supported and lowers to an undefined return in the Perl reference backend. The retired spellings `return_a`, `return_m`, `return_ma`, `return_imatch`, `return_im`, and `return_array` are not current return helpers; the Perl helper rewriter leaves the demonstrated calls unchanged. Use the generalized `return(...)` form for new structured payloads.

When migrating an older recipe, also remove retired aggregate selectors. For example, `return(array_copy(array(Top)))` is rejected with `aggregate_selector_removed`. The selector-free constructor/copy expression `return(array(copy(Top)))` lowers to `return [[@Top]]` in the Perl reference backend. These examples describe the named forms; they are not an exhaustive inventory of return or container operations.
### Migrating the retired tagged returns

The old `return_m(L)` / `return_ma(L)` callbacks spliced capture groups into their outer array. Use `flat_array(entry_groups())` to retain that shape. `entry_groups()` alone instead creates one nested array. Here `L` denotes the old rule label; substitute the actual name and quote the fixed tag:

| Old spelling | Current value or snapshot recipe |
| --- | --- |
| `return_a(L)` | `return(array("?L:", copy(L)))` |
| `return_a(L, extra)` | `return(array("?L:", extra, copy(L)))` |
| `return_m(L)` | `return(array("?L:", flat_array(entry_groups())))` |
| `return_ma(L)` | `return(array("?L:", flat_array(entry_groups()), copy(L)))` |
| `return_imatch("tag")` / `return_im("tag")` | `return(array("tag", entry_text()))` |
| `return_array(L, "tag", payload)` | `return(array("tag", payload))` |

The old array helper's scope argument was optional. In `return_array("tag", payload)`, the first argument is the tag and must remain. Do not mechanically discard every leading argument or treat a bare current identifier as an automatically quoted string.

This complete example supplies a matched child entry, so its capture list is nonempty. With input `abc`, it returns `["?Top:","ab","c",["seed"]]`:

```text
Root::
 -> Top .push
 LX { return(first(Root)) }

Top: /(ab)(c)/
 I { set(Top, ["seed"]); return(array("?Top:", flat_array(entry_groups()), copy(Top))) }
```

Using `entry_groups()` without flattening instead returns `["?Top:",["ab","c"],["seed"]]`. `entry_text()` reads the whole incoming match (`"abc"`); `entry_group(0)` reads only its first capture (`"ab"`). With no capture groups, the flat m form contains just the tag and ma still includes the accumulator array.

`copy(L)` gives a snapshot value. The old a/ma callbacks retained a live Perl array reference that could reflect subsequent mutation. These recipes preserve the demonstrated payload at return time; they do not promise reference identity, deep copying, or arbitrary old runtime behavior. Verify those requirements in the calling application before migrating an identity-sensitive use.

Direct shape literals (`[]` and `{ key : value }`) are value expressions on the Perl reference and Rust backend. Use them when the literal shape is clearer than the helper form. Shape members still follow DSL value-expression rules: a bare element such as `tag` reads scalar working variable `tag`, and a direct hash key is any accepted value expression before the top-level `:`. A bare hash key such as `{ field : value }` reads scalar `field` as the runtime key; a computed form such as `{ cat(prefix, suffix) : value }` uses the helper result as the key. Quote fixed object field names:

```text
set(field, "kind");
set(value, "token");
return({ field : value, "seen" : true, "parts" : [value, entry_text()] });
```

That returns an object with a dynamic key from `field`, a fixed `"seen"` field, and a nested array.

Direct shape literals are ordinary RHS values for bare assignment targets on the Perl reference and Rust backend:

```text
items = [value, cat("a", "b")];     # binds an array value to items
meta = { field : value };          # binds a hash value to meta
set(items, []);                     # replaces items with an empty array value
set(meta, {});                      # replaces meta with an empty hash value
```

The retired aggregate-selector spellings are not current authoring:

```text
set(array(items), [value]);
set(hash(meta), { field : value });
```

No tracked `.spec` or executable embedded source uses those shapes. New source uses a bare binding for reads, assignment, and mutation; a bare variable may hold an array or harray value:

```text
set(payload, [value]);
return(payload);
```

> **Retirement complete:** adopted neutral contract `linkedspec-uniform-binding-v1` removes `array(IDENTIFIER)` and
> `hash(IDENTIFIER)`. All five backends reject them structurally before execution with
> `aggregate_selector_removed`; one canonical no-drift gate locks all five boundaries, zero runtime selector
> compatibility, and the admitted public surface. The
> replacement is the bare typed binding:
> `array(items)` becomes `items`, `copy(array(items))` becomes `copy(items)`, `set(array(items), [])` becomes
> `set(items, [])`, `push(array(items), value)` becomes `push(items, value)`, and
> `split(array(parts), source, delimiter)` becomes `split(parts, source, delimiter)`. `set(name, value)` yields the
> post-assignment typed value of `name`, so receiver methods can chain from it. If `value` was intended to
> construct a one-element array rather than select storage, write `[value]`. Zero/multi/quoted/computed
> `array(...)` and valid key/value `hash(...)` calls remain ordinary constructors in contract version 1. The old
> selector forms are shown here only as migration examples. Every tracked `.spec` file and executable embedded
> source is already selector-free.

The Perl, Rust, Dart, Julia, and Lua backends execute those selector-free replacements. Helper mutations create
an absent target of the required kind, return the updated typed binding, and report an incompatible target as
`binding_kind_mismatch`. The returned value is a snapshot.

```text
first = push(items, "a");          # first == ["a"]
second = push(items, "b");         # second == ["a", "b"], items == ["a", "b"]
size = items.push_back("c").count; # size == 3, items == ["a", "b", "c"]
parts = split("a,b", ",");         # pure split
split(stored_parts, "c,d", ",");  # mutable split; stored_parts == ["c", "d"]
answer = set(saved, ["b", "a"]).sorted().first;  # answer == "a"
```

In Lua, `set_key(target, "key", value)` used as a statement reports `binding_kind_mismatch` when `target`
already holds an incompatible value. The indexed form `target["key"] = value` reports
`nested_write_kind_conflict` for a wrong-kind root. With an integer root, its diagnostic identifies the target
in `binding` and gives `actual_kind = "integer"`.

Exact selector rejection intentionally followed backend enablement: all five backends execute the same bare forms, every tracked `.spec` file and executable embedded source has migrated, and all five structurally reject the removed `array(IDENTIFIER)` / `hash(IDENTIFIER)` forms. This ordering is migration safety, not an unresolved language decision.

Expression-valued blocks are also value expressions. Use them when a value needs local setup before it is returned or assigned:
```text
set(payload, { set(kind, "token"); return({ "kind" : kind }); "unused" });
return(payload);
```
The `return(expr)` inside the block is block-local: it yields the block value and skips later statements in that block. The surrounding rule still returns only because the outer action later calls `return(payload)`. When a block is used as a receiver, its yielded value enters the same compatible receiver-dot helper family: `{ [3, 1, 2] }.sorted().join_values(",")`, `{ " a-b " }.trim().split("-").count`, `{ { "b" : 2, "a" : 1 } }.sorted_keys().join_values(",")`, and `{ 3.5 }.floor().add(2)` use the existing array, string, hash, and number contracts.

Perl, Rust, Dart, Julia, and Lua currently accept trailing block arguments for helper-form `with(value) { ... }` and receiver-form `.with() { ... }`:
```text
cb = {|| return(with(7) { return(value) }) }; return(cb());
return("literal".with() { return({"n":[false]}) }.sorted_values().first().first()); # false
return(entry_group(0).with() { return(cat(value, "!")) });
return(" a-b ".trim().with() { return(value.split("-")) }.count());
```
`with(value) { ... }` evaluates the value, binds a scoped working value `value` for immediate block execution, and returns the block result. Perl callable bodies now execute helper and receiver `with` through their supported deferred vocabulary. Scoped value/presence slots restore after success or error, while other caller effects persist. Explicit final callables receive the supplied value through their own signature. Perl and Rust resolve the final callback once after the value argument or receiver evaluates and before the temporary `value` binding is installed: `value={|item|return(cat(item,"!"))}; with("ok",value)` and `"ok".with(value)` both yield `"ok!"`, and the caller callback remains available afterward. Ordinary argument effects persist even if callback validation fails; only the invocation’s scoped binding restores.

On Perl, Rust, Dart, Julia, and Lua (available PUC5.5.1/LuaJIT), ordinary immediate contextual helper and receiver results support direct brackets: `with(" a,b "){return(split(value,","))}[-1].trim().uppercase()` yields `"B"`, and `with("x",{return({"n":[false]})})["n"][0].copy()` yields `false`. The equivalent receiver form is `"x".with(){return({"n":[false]})}["n"][0]`. Selectors run after the outer scoped value restores; missing-path selectors still run, and compatible consumers follow the selected actual kind. On Perl, direct helper indexing here is for immediate contextual blocks; save an explicit/bound final callback result in a working binding before indexing it. Rust, Dart, Julia, and Lua retain their existing direct reads from explicit/bound callback results under their existing method rules. Delayed and registered callback bodies retain their existing vocabulary.

`with() { ... }` binds that scoped `value` to `undef`. Receiver `.with() { ... }` evaluates its receiver first, exposes that receiver value through the same scoped `value` binding, and yields the block result; the yielded result can be the terminal value or can feed later compatible receiver-family links. The binding is local to the block, so an outer working variable named `value` is visible again after the `with` expression finishes. Ordinary Perl, Rust, Dart, Julia and Lua (available PUC5.5.1/LuaJIT) support Hash-result continuations from helper `with` and literal/named/capture-derived receivers: `.sorted_values()` yields an Array whose selected entries keep their kinds, as the `false` example shows; `.sorted_keys().join_values(",")` joins keys in order, and `.count_keys().add(1)` resumes numeric methods. Signed selected String entries can continue with `.uppercase()`. Array/Hash-only consumers after a scalar block result yield undef and skip their operand effects. Rust, Dart, Julia and Lua distinguish distinct nested callbacks from active recursion: `with("outer") {return(with("inner") {return(value)})}` yields `"inner"` and restores the prior outer binding. In those four runtimes, passing a bound callback through helper or receiver `with` retains its name for real-cycle rejection. In Lua, an existing opaque callback expression such as `coalesce(cb,cb)` also retains real-cycle rejection, and anonymous callback bodies retain callable-specific unknown-helper diagnostics. Perl also closes helper/receiver and accepted `if(true,cb,cb)` callback cycles with the originating callback name. The block is not a closure, assignable value, returnable value, or delayed callback. It runs in the caller's current action/runtime context: captures, `retv`, cursor state, helper/function visibility, and ordinary working-variable side effects are the same as the call site. Only the working binding `value` is portable as the scoped block parameter in this MVP; mutations to other variable names persist after `with` returns. Bare `with { ... }`, explicit receiver `.with(value) { ... }`, and treating an ordinary `{ statements }` value as a general delayed callback are not current portable surfaces; explicit delayed callbacks use `{|params| ...}`.
In ordinary Perl actions, a standalone contextual `with` call evaluates its
value and block once, then discards the block result. It accepts both attached
and parenthesized contextual blocks in helper and value-receiver forms.

```spec
Top::
 I {
  value = "outer";
  seen = "";
  with("a") { seen = cat(seen, value); return("discard") };
  "b".with({ seen = cat(seen, value); return("discard") });
  return([seen, value])
 }
```

The result is `["ab","outer"]`. Each block's return stays local. The writes
to `seen` remain visible, and the original `value` binding is restored.

A standalone Perl `with` also accepts an explicit or bound callback value.
It passes the supplied value to the callback, keeps its effects, and discards
its result. A bound callback remains available after the call finishes.

```spec
Top::
 I {
  seen = "";
  value = {|item| seen = cat(seen, item); return("discard") };
  with("a", value);
  "b".with({|item| seen = cat(seen, item); return("discard") });
  third = value("c");
  return([seen, third])
 }
```

The result is `["abc","discard"]`. The standalone calls append `a` and `b`.
The last invocation uses the restored callback and stores its result in `third`.

### Scalar numeric helpers in codeblocks

Perl callable bodies support the scalar numeric helpers, their word and symbol call aliases, and numeric receiver methods. Their argument and result rules are the same as [numeric value helpers](value-container-flow-helper-reference.md#numeric-value-helpers): comparisons return numeric `1`/`0`; invalid numeric input or arity returns `undef`.

Caller bindings are read at each invocation. This counter returns `[1,2,2]`:

```text
counter = 0;
cb = {||
  counter = num_add(counter,1);
  return(counter)
};
first = cb();
second = cb();
return([first,second,counter])
```

Number-returning receiver links compose inside a callback. This returns `18`:

```text
score = -3.2;
cb = {|| return(score.abs().ceil().add(2).mul(3)) };
out = cb();
return(out)
```

Each numeric operand retains its evaluated value before a later operand can rebind its source slot. This returns `[5,9]`:

```text
value = 2;
change = {|| value = 9; return(3) };
out = num_add(value,change());
return([out,value])
```

The same rule covers scalar `num_mul`, `num_min` and `num_max`; explicit flat splices keep their existing list behavior. It does not add recursive copying. An invalid numeric call shape or comparison-terminal continuation yields `undef` before the receiver or operands run. Comparison methods end their chain even when the following method belongs to another family. Save a comparison result in a binding to use it as the receiver of a separate expression. A one-argument min/max call evaluates its input to choose the array overload; scalar input then yields `undef`.

Typed boolean literals and parameters remain nonnumeric, including inside Perl callbacks. See [literal examples](#literal-kinds-inside-perl-codeblocks). Array reducers use the separate [aggregate rules](#aggregate-numeric-helpers-in-codeblocks). Other executed unsupported calls keep their typed `unknown_helper` cause.
### Aggregate numeric helpers in codeblocks

Perl callbacks execute `num_sum`, `num_avg`, `num_median`, `num_range`, and single-array `num_min`/`num_max`. Their word aliases and terminal array methods `sum()`, `avg()`, `median()`, `range()`, `min()` and `max()` also work. Array parameters, direct reads and registered-function results are accepted sources. Evaluation reads the source once and preserves its element kinds and order.

These use the Perl aggregate checks. Every item must match the legacy decimal
spelling, and a null or nonnumeric item invalidates the whole reduction. Empty
`sum([])` is `0`. The other five empty reductions are `undef`. The aggregate
rules accept Boolean items with decimal spelling. Selecting a Boolean preserves
its kind. For example, the minimum of `[and(1,1),3]` returns Boolean true.

This returns `[[12,4,3,7,1,8],0,null,null]`:

```text
items = [3,1,8];
summary = {|values|
  return([sum(values),values.avg(),median(values),values.range(),min(values),values.max()])
};
return([summary(items),sum([]),avg([]),sum([1,"bad"])]);
```

Free reducers take one array. Min/max with two or more operands use the scalar operation; a receiver min/max with an explicit operand follows those scalar operand rules. Scalar operands run before kind rejection. The array receiver forms take no arguments and end the chain. Invalid reducer arity or a continuation after an array reducer returns `undef` before receiver/operand effects. Save the result before starting a separate expression. This invalid continuation returns `[null,""]` without running `read`:

```text
trace = "";
read = {|| trace = cat(trace,"r"); return([3,1,8]) };
cb = {|| return(read().sum().abs()) };
out = cb();
return([out,trace]);
```

Perl returns numeric values when min, max or odd median selects text that Perl
can read as a number. An integral result can serve directly as an array-write
index. This example returns `["zero","changed"]`.

```text
items = ["zero","one"];
index = min(["2","1"]);
items[index] = "changed";
return(items);
```

### Callable values in with

In Perl, a scoped value that contains a codeblock can be invoked as value(). The following expressions return "yes", ["first","second","first"], and ["inner","outer"], respectively:

```text
cb = {|| return("yes") }; return(cb.with() { return(value()) })
```

```text
first = {|| return("first") }; second = {|| return("second") }; return(with(first) { return([value(), with(second) { return(value()) }, value()]) })
```

```text
value = {|| return("outer") }; cb = {|| return("inner") }; result = with(cb) { return(value()) }; return([result, value()])
```

The receiver evaluates once. Nested blocks restore the surrounding value; the same rule holds inside registered functions and while unwinding a callable error. A callback invoked inside the block reads the current scoped value through its dynamic caller context. Mutations to other caller bindings persist. Governed helpers and registered functions keep precedence over variables with the same names.

Calling value() when the scoped value is false, null, a string, an array or a harray raises the typed value_not_callable cause. An unsupported call inside the invoked codeblock instead retains unknown_helper and the authored name. Lua and Julia ordinary unbound calls now also expose `diagnostic.code = "unknown_helper"` in SDK and reconstructed execution, with the original failing rule and `runtime_execution` stage. For example, `Top:: I { return(missing()) }` fails with that code. Calls inside codeblocks keep their `callable_codeblock_invocation` stage. Generated Lua execution retains its public `generated_execution_failed` envelope; Julia retains its `GeneratedSourceException`. Their original error text and rule attribution are unchanged, and these generated envelopes do not expose the inner SDK code. Explicit callback parameters remain supported, for example `with(cb, {|callback| return(callback()) })`.

Across all backends this shipped surface is still narrower than the complete five-backend language abstraction. LinkedSpec's four object/value kinds are scalar, array, harray (called `hash` by the current authoring helpers), and codeblock. For a callable whose signature accepts a final codeblock, the contract is that `call(args) { ... }` and `call(args, { ... })` are equivalent spellings of the same call; the same rule applies to helper functions, user functions, and receiver methods. Perl, Rust, Dart, Julia, and Lua implement that equivalence for metadata-declared `with`, typed user functions, and receiver `with`/tree-traversal surfaces. Lua implementation is current on both ABIs. Five-backend callable recurring/public admission is complete; the same Lua file runs on PUC Lua and LuaJIT, so implementation and admitted governance now agree. ADR 0031 and completed `FUTURE-PARITY-BACKLOG.11.1` select an explicit literal:

```text
cb = {|value| return(cat(value, "!")) }
result = cb("ready")
```

ADR 0032 supplies the final-parameter declaration without introducing a nested function type:

```text
fn apply(value, callback: codeblock) {
  return(callback())
}
```

Only the value kind is declared. `callback: codeblock(item)` is invalid because an explicit `{|item| ...}` value already owns and enforces its invocation signature. A contextual `{ ... }` final argument has no positional parameters, is invoked with zero arguments, and reads the callable's current dynamic context.

`{|| ...}` is the zero-parameter form and a final `...rest` follows ordinary callable-signature rules. Construction is deferred; invocation uses the caller's current nonparameter stores, temporarily binds copied parameters, keeps `return(...)` block-local, and captures no lexical environment. `{|` is distinct from harray literals and current eager `{ statements }` block expressions. `with` remains an ordinary helper. The executable neutral `linkedspec-callable-codeblock-v1` contract locks this design and its fixture. Perl, Rust, Dart, Julia, and Lua parse these literals and preserve their signature/body/source/span record through assignment, user functions, serialization, and generated source. All five execute a bound value through `cb(args)`. Arguments evaluate once from left to right before temporary copied fixed/rest parameters bind. Prior parameter values restore even when the body fails; nonparameter reads and writes use the caller's current working slots. `return(...)` exits only the codeblock, a final expression is the implicit result, compatible receiver chains may continue, and a standalone call discards only the result.

Lexical closures remain deferred. A director-requested design review, owned by
`PARSER-AUTHORING-APIS.6`, will settle capture, mutation, lifetime, parser-state
capabilities and portable carriers before any implementation is selected. Its
agenda and decision boundaries are recorded in
`docs/knowledge/terse-user-function-extension-deferrals.md`; the existing dynamic
callable behavior remains the current contract.

Perl also lowers `recognize_once(tx,call(Child))` directly in conditions and
switch selectors. Its boolean result can be bound first or used directly;
checkpoint/commit bindings and statement-only rollback retain their special
transaction rules. Nested branch terminals use the same emitter as direct
statements. These intrinsics remain separate from ordinary helper calls; see the
capture chapter for complete match/miss and cursor examples.

Perl can inspect an inline callable literal directly with predicates. For example,
`is_defined({|| print("NEVER") });` discards the predicate result, while
`if(is_defined({|| print("NEVER") })) { return(7) }` selects the branch without
running the callback. The returned-predicate and bound-variable forms retain the
same construction behavior. `is_undefined`, `is_empty`, and `is_nonempty` also
support standalone value-discard statements. These are inspections of a value;
they do not invoke its body or capture a lexical environment.

Use the documented `matches(subject, /pattern/)` helper for multiline patterns. Legacy raw Perl assignments such as `rx = /pattern/` can acquire a semicolon at a physical line break and match different text. This affects native and emitted Perl; repair is pending.
### Deferred indexed writes in Perl

Perl callable bodies accept the same bracket assignments as ordinary actions. An unbound root can be created, but an explicitly assigned `undef` and an `undef` parameter remain present null values and cannot become containers. String selectors choose hashes, including quoted numeric strings. Integer selectors choose arrays: nonnegative indexes can replace or append at the exact length; negative indexes can replace an existing position. A literal boolean or null, a floating-point selector (including `-1.0`), or an aggregate or codeblock cannot select a container and reports `nested_write_segment_invalid`. Existing wrong container kinds report `nested_write_kind_conflict`; an index beyond the exact append position reports `nested_write_array_gap`.
Perl, Rust, Dart, Julia and shared Lua native and independently emitted execution implement tail-relative reads and writes in ordinary actions and callable bodies: for size `L`, `[-n]` selects `[L-n]` when `L-n >= 0`. The frozen historical write-v1 authority stays unchanged. All six runtimes are implemented; comprehensive portable admission remains deferred.
<a id="signed-array-selectors-in-perl"></a>
<a id="signed-array-selectors-in-perl-and-rust"></a><a id="signed-array-selectors-in-perl-rust-and-dart"></a><a id="signed-array-selectors-in-perl-rust-dart-and-julia"></a>
#### Signed array selectors

For an existing array of size `L`, a supported negative integer selector resolves to `L + index`. In a nonempty array, `[-1]` is the last entry, `[-2]` the one before it when present, and `[-L]` the first. Reads outside the array return `null` without creating state. The extension is available on Perl, Rust, Dart, Julia, PUC Lua and LuaJIT; it is not yet admitted portably.

For `[10,20,30]`, the current `[-1]` library-read results are:

| Runtime/context | Current result |
| --- | --- |
| Ordinary Perl action | `30` |
| Perl callable body | `30` |
| Rust ordinary/callable read | `30` |
| Dart and Julia ordinary/callable read | `30` |
| PUC Lua and LuaJIT ordinary/callable read | `30` |

All six runtimes implement negative writes to existing positions; comprehensive cross-runtime validation remains deferred. See [Perl error reporting](../public-api/integration-perl.md#handle-runtime-outcomes-explicitly) for the primary-command failure protocol.

The ordinary example runs on all six runtimes and returns `[30,[10,20,30]]` with input `x`:

```text
{{#include ../../../../examples/negative-array-current-perl.spec}}
```

The callable example also returns `[30,[10,20,30]]`:

```text
{{#include ../../../../examples/negative-array-current-callable-perl.spec}}
```
#### Signed-selector contract and write examples

All six runtimes implement the following rule from `capability_conformance/signed_array_selector_contract.json`. The same rule governs the pending backend slices; it introduces no new assignment syntax.

| Existing array | Selector | Target read | Target write |
| --- | --- | --- | --- |
| `[10,20,30]` | `[-1]` | `30` | Replace the last entry |
| `[10,20,30]` | `[-2]` | `20` | Replace the middle entry |
| `[10,20,30]` | `[-3]` | `10` | Replace the first entry |
| `[10,20,30]` | `[-4]` | `null` | `nested_write_array_underflow` |
| `[]` | `[-1]` | `null` | `nested_write_array_underflow` |

A negative selector requires an existing array and an existing position. It cannot create an absent root, a missing child array, an append position or filler entries. A negative write aimed at missing state retains `nested_write_segment_invalid` with reason `negative_integer`. Present null or a wrong container kind retains `nested_write_kind_conflict`. Nonnegative replacement and exact-length append remain unchanged; quoted `"-1"` remains an harray key.

Negative selectors resolve against the array encountered after selector and RHS evaluation. For example, if the RHS grows `[10,20]` to `[10,20,30]`, an outer `[-1]` write selects the new last position. Each encountered nested array supplies its own length. Failure discards the isolated structural attempt while completed expression effects remain. Returned roots, committed bindings, initial trees and aggregate RHS values remain detached.

The active receiver identity guard still wins before expressions. Expression failures then precede invalid selector kinds; the structural walk reports its first kind conflict, positive gap, missing negative target or negative underflow. A negative integer is conditionally valid, so a later globally invalid boolean selector is reported before an earlier latent underflow. Underflow reports the authored negative `index`, encountered `length`, `resolved_index = length + index`, the zero-based failing segment, authored Unicode-scalar source span and detached authored-value path prefix. Unchanged v1 diagnostics retain their existing fields and wording. Unrelated read coercions and effectful read receiver ordering are outside this extension.

Perl reports the selector's Unicode-scalar range within the enclosing action.
Counting from the space after the opening brace, this direct assignment
reports `[23, 25)` in `action:Top`, covering `-4`.

```text
Top: /x/
 I { tree=[10,20,30]; tree[-4] = 99; return(tree) }
```

A write inside a callable uses the same coordinate system. This example
reports `[34, 36)` in `action:Top`, also covering `-4`.

```text
Top: /x/
 I { tree=[10,20,30]; runner={|| tree[-4] = 99; return(tree) }; return(runner()) }
```

The ordinary write example returns `[30,[10,99,30]]`:

```text
{{#include ../../../../examples/negative-array-write-perl.spec}}
```

The callable write uses each nested array's own length and returns `{"rows":[[1],[99,3]]}`:

```text
{{#include ../../../../examples/negative-array-write-callable-perl.spec}}
```

For example, writing `[-2]` into `[10]` fails with `nested_write_array_underflow`, `index = -2`, `length = 1` and `resolved_index = -1`; the binding stays `[10]`. Writing `[-1]` into an absent binding instead reports the existing invalid-segment diagnostic. A dynamic negative integer works like the literal. Perl retains its separate integer/float distinction. Rust uses finite whole `f64` values, so `-1.0` also selects the last entry; fractional negatives and strings retain Rust's existing read coercions. Dart and Julia admit actual integer negative selectors; negative floating values such as `-1.0` and numeric strings keep their previous read behavior, and floating write selectors remain invalid. Shared Lua accepts finite whole negative numbers, including `-1.0`, on PUC Lua and LuaJIT; fractional negatives stay invalid. This extension does not expand the numeric range or admit portable coercions. Rebuild saved or emitted parsers after updating the runtime.

<a id="current-callable-literal-kind-limitation"></a>
#### Literal kinds inside Perl codeblocks

Boolean literals retain typed booleans. Floating literals retain their numeric value and floating kind through assignments, returned containers and copied fixed/rest parameters. Strings and null keep their own kinds; numeric helpers reject booleans.

This parser returns `[false,true,null,-1]` for input `x`:

```text
{{#include ../../../../examples/deferred-literal-kinds-perl.spec}}
```

The assigned `-1.0` remains a float, so it cannot select an entry through the negative-integer extension. JSON number formatting may omit the decimal point.

Large fractional literals also retain the ordinary numeric value through a deferred call. This parser returns `0.5` for input `x`:

```text
{{#include ../../../../examples/deferred-literal-precision-perl.spec}}
```
#### Existing parameter and effect behavior

Nonparameter assignments update the caller's current slot. Fixed and rest parameters receive independent values, and their caller slots and presence state restore on success or failure:

```text
items = [1];
edit = {|items| items[0] = 2; return(items) };
out = edit(items);
update = {|| items[0] = 3 };
update();
return([items,out]);
```

The result is `[[3],[2]]`. The copied parameter changes only `out`; the zero-parameter callback updates the caller's `items`.

Selectors execute once from left to right, followed by the RHS once. The write snapshots the binding after those effects, builds an isolated result, and publishes only on complete success:

```text
seen = "";
key = {|| seen = cat(seen,"k"); return("items") };
value = {|| seen = cat(seen,"v"); return("new") };
document[key()][0] = value();
return([document,seen]);
```

This returns `[{"items":["new"]},"kv"]`. A segment or RHS can itself update the root; that completed update becomes the outer write's starting state. A later structural failure preserves those completed effects and commits no partial outer path. The updated root returned by an assignment, the committed binding, aggregate RHS and original aggregate remain independent. Receiver guards check the resolved slot before any selector or RHS effects, so a callback cannot write an active `map_leaves!` receiver through a deferred bracket assignment; an independent same-named parameter is allowed.

```text
document = undef;
edit = {|| document["title"] = "Intro" };
return(edit());
```

This reports `nested_write_kind_conflict` with `actual_kind: null`; it does not create a hash. Typed structural diagnostics retain the failing segment's authored Unicode-scalar span. These examples execute through native and independently emitted Perl parsers. The same rule holds when a function invokes separately supplied callbacks: the first callback's assigned null remains present for the next callback, even when the function does not name that working binding itself.

```text
fn apply(first, second) { first(); return(second()) }
Top: /x/
 I {
  first = {|| document = undef };
  second = {|| document["x"] = 2; return(document) };
  return(apply(first, second));
 }
```

This also reports `nested_write_kind_conflict`; separate invocations cannot turn a previously assigned null into an absent root. The same presence rule applies to a callback returned by a registered function: it uses the current caller’s slots when invoked. This repair does not establish other backends' deferred write behavior. Perl currently requires `with(...)` at a compiled call site: reaching `with` inside a deferred body still reports `unknown_helper:with`; its separately owned repair is pending.

The Perl deferred evaluator executes attached and marker `if`/`elseif`/`else` with once-only conditions, lazy selected bodies and local returns through nested branches. Marker groups close with `endif`; missing closure, later branches after fallback and reached orphans diagnose. A conditional statement itself yields null; a later expression may supply the implicit result. An eager expression block keeps its own return boundary. Value-form `if`/`else` selects only one payload lazily. `return()` and `return_undef()` now stop a callable with null and skip continuation; their returns propagate through selected branches and stay local to eager blocks. Attached while also executes with once-per-check conditions, local return propagation and the existing 10000-body guard. A final false check succeeds; exhaustion fails before another body and preserves preceding effects. `return(undef)` continues to work. The [architecture examples](../architecture/structured-format-program.md#current-perl-deferred-conditional-boundary) show exact working sources, results and remaining boundaries. Parameter slots restore on success and failure, and preceding nonparameter effects remain visible.

Rust classifies exact `{|` before harray/eager braces, retains the same eight-field literal and fixed/rest signature with Unicode character-coordinate spans, and carries it through compiled JSON, user functions, generated plans, emitted source, and semantic `codeblock` descriptors. Construction never creates a host closure or executes the body. Dynamic execution uses that same reconstructed runtime state; it is not a generated-source special case.

Dart has the same inert construction boundary. Its ActionIR parser carries one root source while recursively parsing nested expressions, so literal and body spans remain half-open Unicode-character coordinates even though the host indexes strings in UTF-16 code units. Runtime construction returns recursively copied plain map data; contract/dependency traversal does not enter the retained typed body. Compiled ActionIR JSON, user functions, generated-plan execution, normalized emitted `SpecFile` reconstruction, and semantic binding shapes preserve that same record without a Dart closure. Bound-variable fallback runs only after static callables. Dart reuses its existing scoped-variable snapshots for copied fixed/rest parameters while leaving all nonparameter stores live; an ordered active-name stack rejects direct and mutual recursion. One typed `value_access` ActionIR node lets a call result feed existing key/index lookup and then an ordinary receiver chain. Exact callable diagnostics expose arity, keyword count, non-callable kind, unknown name, and cycle fields. Native, reconstructed, generated-plan, and independently compiled emitted-source execution consume every neutral valid and invalid call. Dart now also retains exact final-only `parameter_kinds` through the shared shell, both staged sidecars, typed registry, semantic signature, and descriptor-v3 record. The parser records attached/parenthesized provenance first; one post-registry pass admits only metadata-declared final blocks, restores ordinary parenthesized blocks to eager values, and rejects unknown attached callees. Accepted contextual blocks become the same zero-positional `codeblock_argument` and reuse the dynamic evaluator above.

Julia has the same inert construction boundary. Exact `{|` recognition precedes harray/eager-block routing; the neutral eight-field record retains fixed/final-rest signature, typed body, exact source, and containing Unicode-character spans. Contract and removed-selector scans treat the body as a deferred leaf. Runtime state is a recursively copied plain dictionary, and normalized emitted `SpecFile` reconstruction runs through the ordinary compiler in a freshly loaded Julia module. User functions transport the record without executing it, nullable fixed signatures do not weaken the non-null variadic user-function invariant, and semantic bindings expose the exact `codeblock` signature. Julia's bound-name fallback runs only after controls, helpers, and registered user functions. It validates the plain record, evaluates positional arguments once from left to right, installs copied fixed/rest values through exception-safe scalar/array/harray snapshots, and leaves nonparameter caller stores live. The ordered active-name stack rejects direct and mutual recursion. Typed call-result access feeds existing key/index lookup and receiver chains. Native, reconstructed, generated-plan, and freshly loaded emitted-source execution share the same interpreter and exact portable failure fields. Julia also retains exact final-only definition/staged/registry/descriptor-v3 metadata. One post-registry contract pass normalizes only admitted helper, typed-user-function, receiver, and tree blocks to the same zero-positional `codeblock_argument`; parser spelling alone grants no semantics. Attached and parenthesized forms then reuse the dynamic evaluator across native, reconstructed, generated-plan, and freshly loaded emitted-source execution.

Lua now has the same construction and dynamic-invocation semantics. Exact brace-pipe forms create the neutral eight-field record with fixed/final-rest signatures, typed deferred bodies, and half-open containing Unicode-character spans. Copies retain those spans; ordinary user functions, compiled ActionIR JSON, generated-plan execution, emitted effective-`SpecFile` reconstruction, and semantic binding shapes preserve the value without running its body. Malformed forms retain all nine neutral codes, and deferred scans do not treat body calls or selectors as eager. After static callables, one executor invokes an ordinary bound codeblock with once-only left-to-right arguments, copied fixed/rest bindings, live caller nonparameters, local return/final result, and ordered recursion rejection. Typed `value_access` lets call results feed key/index lookup and receiver chains. Colon keyword calls are typed only for rejection; `name = value` stays positional. Exact arity/keyword/non-callable/unknown/cycle diagnostics agree on PUC Lua and LuaJIT. Native, canonical reconstruction, generated-plan, and fresh emitted-module execution compile and run the same record. Built-in final callbacks resolve before scoped `value`, so contextual, explicit, and bound helper/receiver/tree callbacks share that executor; nested anonymous helpers are not bound-name recursion, while a callback passed by variable retains that variable's recursion identity through helper dispatch. There is no Lua closure or second codec/executor.

For example, callback lookup occurs before `with` installs its scoped binding, even when the callback itself is stored under the name `value`:

```text
value = {|item| return(cat(item, "!")) }
result = with("ready", value)  # "ready!"

nested = with("outer") {
  return(with("inner") { return(value) })
}
# nested == "inner"; two anonymous with-blocks are not recursion

callback = {|item| return(with(item, callback)) }
callback("x")
# RuntimeInterpreterException: cycle ["callback", "callback"]
```

On Perl, Rust, Dart, Julia, and Lua, `apply("x") { return(value) }` and `apply("x", { return(value) })` normalize to the same contextual zero-positional codeblock when `apply` declares a final `callback: codeblock`. The same metadata rule governs the supported helper and receiver forms. `{|item| ...}` remains an explicit one-positional codeblock value, while `{ "item" : value }` remains an harray and is rejected if supplied to a typed codeblock slot.

```text
state = ""
append_state = {|value|
  state = cat(state, value)
  return(state)
}

append_state("a")
second = append_state("b")
# state == "ab" and second == "ab"

collector = {|prefix, ...items|
  return({ "prefix" : prefix, "items" : items })
}
count = collector("p", "a", "b")["items"].length()
# count == 2
```

A selected callable result can continue into a value receiver. The call executes
once, then the receiver operates on the selected value:

```text
trace = ""
getter = {|| trace = cat(trace, "C"); return({ "items" : ["a", "b"] }) }
size = getter()["items"].length()
# size == 2; trace == "C"

text_getter = {|| return({ "items" : "ab" }) }
upper = text_getter()["items"].uppercase()
# upper == "AB"
```

On Perl, the same indexed-result Length path returns0 for an empty array,3
for `"abc"`, and `undef` for a selected `undef`. Native execution and independently
loaded generated source preserve these values and caller effects. Array Count
continues to use its existing selected-result behavior. This repair introduces
no new callable syntax or general raw-source readiness.

Perl, Rust, Dart, Julia, and Lua report exact arity, keyword-call, bound-non-codeblock, unknown-body-helper, and active-recursion failures as typed runtime details. A governed helper/control or registered user function still wins over a same-named variable. Explicit construction, `cb(...)` invocation, and generic contextual final-block spellings are current on all five backends. Five-backend callable recurring/public admission is complete under `.11.8.4`; Lua construction/invocation/emitted identity remain owned by `.11.8.1-.3`, and lexical capture remains outside v1.

Hash receiver trailing blocks also support deterministic tree traversal. A hash tree has a hash root. Nested hash values are interior nodes; all non-hash values, including arrays, are leaves. `walk_leaves() { ... }` visits each leaf for side effects and returns the original hash tree. `map_leaves() { ... }` returns a new hash tree with each leaf replaced by the block result. `reduce_leaves(initial) { ... }` folds leaves into an accumulator and returns the final accumulator. Traversal is stable sorted-key depth-first order. The block gets scoped scalar bindings: `value` for the current leaf, `key` for the current key, `path` for an array of path segments from the root, `depth` for the number of path segments (so a root leaf has depth 1), and `acc` for `reduce_leaves` only. Those scoped bindings are restored after each callback.

```text
tree = { "a" : "A", "b" : { "y" : "B" }, "arr" : ["u", "v"] };

return(tree.map_leaves() {
  leaf_text = if(count(value), join_values("", value), else(value));
  return(cat(join_values("/", path), "=", leaf_text))
});

set(paths, []);
tree.walk_leaves() {
  paths += join_values("/", path)
};
return(copy(paths));  # ["a", "arr", "b/y"]

return(tree.reduce_leaves(0) {
  return(acc.add(1))
});
```

On a scalar receiver, traversal returns `undef` without running the callback. `walk_leaves()` and `map_leaves()` take no parenthesized arguments. `reduce_leaves(initial)` takes one initial accumulator. `walk_leaves()` and `map_leaves()` can feed hash methods such as `.count_keys()`. Compatible methods can continue from the final accumulator returned by `reduce_leaves(...)`. See the [String accumulator example](value-container-flow-helper-reference.md#string-accumulator-example).

The same receiver block methods also work on array trees. Array roots and nested arrays are traversal nodes. Scalar and hash values are leaves, and hash leaves are not traversed recursively. Traversal is depth-first by zero-based index. Callback blocks get scoped `value`, `index`, `path`, `depth`, and reduction-only `acc`.

In Lua, both root kinds use the same dispatcher. With a hash root, a nested array is passed to the
callback as one value. With an array root, a nested hash is passed as one value.

```text
items = ["a", ["b", "c"], { "h" : "H" }];

return(items.map_leaves() {
  return(cat(join_values("/", path), "=", value))
});

items.walk_leaves() {
  paths += join_values("/", path)
};

return(items.reduce_leaves(0) {
  return(acc.add(1))
});
```
### Mutating leaves on all five backends

Perl, Rust, Dart, Julia, PUC Lua, and LuaJIT support `map_leaves!` on one bare named harray or array binding:

```text
tree = { "name" : "ALPHA", "nested" : { "name" : "BETA" } };

count = tree.map_leaves!() {
  return(lowercase(value))
}.count_keys();
```

The callback result replaces the current leaf; after all callbacks succeed, `tree` is rebound once and the detached updated value feeds `.count_keys()`. Traversal uses the original shape and root kind, so replacement containers are not revisited. The block gets detached `value`, `path` (also `@path` on Perl), `depth`, and `key` or `index`.

The exclamation mark authorizes this traversal operation to replace leaves. It does not let callback code mutate the receiver binding directly. Assignment, bracket write, nested bang, mutation helpers, array-end methods, and binding-target array pipelines aimed at the active receiver fail with `receiver_mutation_reentrant`; unrelated bindings and distinct same-spelling scoped bindings remain legal. Callback failure leaves the receiver unchanged.

[Statement regex substitutions](value-container-flow-helper-reference.md#statement-style-regex-substitution)
follow the same rule for `regex_subst` and the mutating overload of `substr`,
including calls that start with a rule name. The guard checks the selected
binding before any pattern, replacement, or flag expression runs.

Perl also guards a scalar assignment in a separately invoked codeblock.
This example fails with `receiver_mutation_reentrant` before the assignment
evaluates its right-hand side. A parameter named `tree` in the codeblock
would have its own binding.

```text
tree = [1];
write_outer = {|| tree = []; return(2) };
updated = tree.map_leaves!() { return(write_outer()) };
```

Perl's deferred `push` also checks its destination before evaluating an
item or invoking a child rule. In `push(Child, items)`, the destination
is `items`.

The diagnostic points back to the codeblock definition. In the example
above, it highlights `tree` inside `write_outer`. A `push` diagnostic
highlights the whole call so you can see both operands. A codeblock
defined in another rule points to that rule's action. A codeblock defined
in a function uses `function:<name>` and counts from the start of that
function's body.

Perl's receiver write diagnostic points to the attempted write in the
containing action. This applies when the traversal stands alone, appears
on the right of `=`, or is passed to `return` or `set`. The offsets count
Unicode scalar values from the start of the action body.
In this one-line body, the attempted assignment highlights `tree` at
`[43, 47)`.

```text
tree = [1]; updated = tree.map_leaves!() { tree = 2 };
```

Wrapping the traversal in `return` changes the position of the write.
With the optional rule label, the attempted assignment highlights
`tree` at `[45, 49)`.

```text
tree = [1]; return(Top, tree.map_leaves!() { tree = 2 });
```

In the Dart, Julia, and Lua in-process parsers, a receiver diagnostic names the action
or function that defined the codeblock. On this action, the span is `[21, 25)` in `action:Top`,
at `tree` inside `cb`. The later identical literal has its own location.
Rust's runtime and generated parser error details carry the same source ID and span.

```text
tree = [1]; cb = {|| tree = []; return(2) }; decoy = {|| tree = []; return(2) }; return(tree.map_leaves!() { return(cb()) })
```

The definition travels with copies. For example, `cb = copy(call(Make))`
keeps source `action:Make` when you invoke `cb()` from `Top`.
A block defined by `fn make()` has source `function:make`, with offsets
counted from the function body.

A contextual callback keeps its place too. With
`fn stash(n, cb: codeblock) { return(cb) }` registered, this example passes the
callback through `stash` before invoking it. The diagnostic
points to the `tree` assignment inside the callback in `action:Top`.

```text
tree = [1]; cb = stash(0) { tree = []; return(2) };
return(tree.map_leaves!() { return(cb()) });
```

When you run an emitted parser, the outer `generated_execution_failed` error
identifies the generated spec in `source_identity`. Decode its `detail` string
as JSON to read the receiver diagnostic. Its `code` is
`receiver_mutation_reentrant` in these examples, and `source_span.source_id`
names the definition that contains the attempted write.

Traversal follows the receiver's original root kind and shape. For an array root, this records the callback paths `0`, `1/0`, and `2`; the nested harray at index `2` is one opaque cross-kind leaf:

```text
items = ["A", ["B"], { "opaque" : "C" }];
paths = [];

updated = items.map_leaves!() {
  paths += join_values("/", path);
  return(value)
};
```

Each callback receives detached `value` and `path`, plus `depth` and `index` for this array-root traversal (`key` is supplied instead for an harray root). Returning a new array beneath an array root, or a new harray beneath an harray root, replaces the current leaf but does not add work to this invocation.

The guard follows resolved binding identity. This example is rejected before the bracket segment or RHS can run, and `tree` remains exactly as it was before the bang call:

```text
tree.map_leaves!() {
  tree["x"] = value;
  return(value)
};
```

The same rollback applies when a callback itself fails after earlier leaf results were computed: no rebuilt leaf is committed, although ordinary effects already made to unrelated bindings remain. A same-spelling local or function parameter is a different binding identity and remains legal.

In Rust the last expression of a callback supplies its value. That
expression must follow the same write rules as earlier statements.
This example fails with `receiver_mutation_reentrant` before the
assignment can change `tree`.

```text
Top::
 I { tree = {"a":"A"}; result = tree.map_leaves!() { tree = {} }; return([tree,result]) }
 /x/ -> Done
Done:
 /[a-z]+/
```

Changing the body to `tree["x"] = value` also fails, even without a
following `return`. Both of these callbacks try to write to the active
receiver. The guard checks the target before evaluating its bracket
selector or assignment value.

```text
tree.map_leaves!() { tree["x"] = value };
```

With the same receiver, adding an explicit result after the attempted
write still gives `receiver_mutation_reentrant`.

```text
tree.map_leaves!() { tree["x"] = value; return(value) };
```

To replace a leaf with an empty object, return it from the callback with
`return({})`. On input `xhello` the complete `Top` example then returns
`[{"a":{}},{"a":{}}]`. Assigning the object to a separate binding with
`other = {}` as the final expression gives the same result in Rust.

The Rust CLI reports an invocation failure. The runtime diagnostic names
the binding and attempted operation. Assignment, append and array-end
methods point to the target binding of the executed write. For example,
this action highlights the final `tree`, at `[57, 61)` in the action
text. These half-open offsets count Unicode scalar values.

```text
tree = [1]; tree.map_leaves!() { if(false) { tree = 1 }; tree = 2 }
```

Mutating helpers report the executed call through its closing parenthesis.
Here `helper:set` points to `set(tree, 2)` at `[61, 73)`.

```text
tree = [1]; tree.map_leaves!() { if(false) { set(tree, 1) }; set(tree, 2); return(value) }
```

For `push_back`, `push_front`, `pop_back` and `pop_front`, the
receiver is the write target. Put this body in a braced action edge
to try it in Dart or Julia. With an LF line break, the diagnostic
highlights `[68, 72)`, the four letters in `tree` after the skipped
branch. The emoji earlier in the action counts as one scalar value.

```text
tree = ["🪲"];
tree.map_leaves!() { if(false) { tree.push_back(2) }; tree.push_back(2); return(value) }
```

Saving the same edge with CRLF moves the span to `[69, 73)` because the
line break takes two scalar values. Spaces and blank lines inside the
body count too. Try the same body in `I { ... }` or in a standalone
initializer block. The span still points to those four letters in
the body. Put it in `I.when(true) { ... }` and the offset starts at
`when`, including the condition and opening brace. The CRLF example
then highlights `[82, 86)`. For a write in `.otherwise { ... }`,
the offset still counts from `when`.

Rust records these locations when compiling the action. Recompile from
the `.spec` source to refresh them.

The bang call returns a detached copy of the committed root. Consequently, mutating `updated` after this call does not mutate `tree` again:

```text
updated = tree.map_leaves!() {
  return(lowercase(value))
};
updated["extra"] = "copy-only";
```

Use the detached `value` binding when you want to edit the leaf itself.
Here a nested write creates an object in the leaf array. `return(value)`
supplies the replacement, which is committed when the traversal succeeds.

```text
tree = { "leaf" : [] };
tree.map_leaves!() {
  value[0]["name"] = "A";
  return(value)
};
return(tree);
```

The committed result is `{ "leaf" : [{ "name" : "A" }] }`. Continuation begins only after that atomic commit and after guard release. In this exact boundary case, the later dense-array-gap failure does not undo the already published leaf update:

```text
tree = { "a" : "A" };
tree.map_leaves!() {
  return(cat(value, "!"))
}.with() {
  tree["extra"][2] = "X";
  return(value)
};
```

The call reports `nested_write_array_gap`, while `tree` remains `{ "a" : "A!" }`.

Only the exact `binding_name.map_leaves!() { block }` form is current. Function-form bang calls, temporary/nested receivers, `walk_leaves!`, `reduce_leaves!`, and arbitrary user-defined bang functions are not accepted. Lua preserves the typed receiver, callback, and continuation through native, reconstructed, generated-plan, emitted-module, primary-CLI, and user-function-body execution on both ABIs. `.19.7` admits the exact portable capability row, `.19.8` completes exact six-runtime recurrence, and `.19.9` closes the governed public surface without widening the syntax.
## Reading and copying collections

Use explicit helpers when you need a snapshot or derived collection:

```text
copy(items)
copy(meta)
flat_array(parts)
join_values("", tokens)
tokens.uniq().join_values("")
items.sorted().drop_front(2).first()
meta.set_key("stage", "normalized").sorted_keys().join_values(",")
meta.merge_hash(hash("kind", "fallback"))
raw.trim().lowercase().replace_substr("-", "_")
raw.trim().split("-").trim_each().filter_nonempty()
raw.trim().split("-").lowercase_each().join_values("_")
score.abs().ceil().add(2).clamp(0, 10)
count(parts).gt(0)
split_tagged_records(identifier_list, /\s*,\s*/o, "?node:", type_name)
```

This keeps the action code declarative. A reader can tell whether you are copying, flattening, joining, or shaping repeated tagged rows without unpacking raw Perl syntax.

Receiver-dot value chains are pure helper composition. Ordinary Perl/Rust/Dart/Julia/Lua joined Strings can continue too: `tokens.join_values(",").uppercase()` consumes the joined text, while `.split(":").last().uppercase()` after a colon join returns a selected String. Array receivers can flow through array helpers, hash receivers can flow through hash helpers and then array helpers through `sorted_keys()` / `sorted_values()`, string receivers can flow through scalar string helpers, and number receivers can flow through numeric helpers. `split(delim)` is the explicit string-to-array bridge: after `raw.trim().split("-")`, the chain continues with array helpers such as `trim_each()`, `filter_nonempty()`, `lowercase_each()`, `count()`, or `join_values(delim)`. Numeric comparisons such as `count(parts).gt(0)` yield values that can feed compatible consumers; see [Numeric comparisons](value-container-flow-helper-reference.md#numeric-comparisons). Expression-valued block receivers do not add a separate dispatch rule: the block evaluates first, then the selected helper family consumes the yielded value.
On PUC Lua 5.4.8 and LuaJIT, this complete join example returns `["A:B","B"]`.

```text
Top:: I {
  tokens = ["a", "b"]
  return([tokens.join_values(":").uppercase(), tokens.join_values(":").split(":").last().uppercase()])
}
```

Length and String predicates also yield values for compatible methods. On Perl, this action returns `[3,"1"]`:

```text
raw = "abc";
return([raw.length().trim(), raw.matches(/^a/).lowercase()]);
```

The first chain consumes the length result; it does not return to `raw`. The second renders the predicate result through `lowercase`. Existing helper input and result rules still apply. Incompatible collection tails retain their helper-specific policy, as described under [Hash helpers](value-container-flow-helper-reference.md#hash-helpers); there is no general rule that every invalid tail returns null.

A receiver `.with()` passes its block result to the next method: `" x ".with() {return(cat(value,"!"))}.trim()` yields `"x !"`. Putting trim before the block changes the value it receives: `" x ".trim().with() {return(cat(value,"!"))}.uppercase()` yields `"X!"`. An Array result can continue too: `" a-b ".trim().with() {return(value.split("-"))}.count()` yields `2`. The block's scoped `value` is restored afterward; these chains retain the same ordinary eager-block and compatible-result rules.

Projection and selection compose: with `meta = {"source":"fixture","kind":"token","other":"kept"}`, `last(sorted_values(pick_keys(meta,"kind","source")))` yields `"fixture"`, because `sorted_values` follows sorted key order. The source Hash keeps all three fields. Selecting from an empty projection yields null; if the last selected field stores null, the result is also null.

### Flattening bound and computed values

`flat(container)` opens one array or harray into its surrounding constructor. The argument can be a working binding, function parameter, nested read, or container-valued expression such as `copy(items)`. It is evaluated once. Arrays contribute their elements; harrays contribute key/value pairs. An empty container contributes nothing.

This complete example runs on input `x` through the Perl native and fresh emitted parser tests, with both LF and CRLF source files:

```text
{{#include ../../../../examples/flat-bound-values.spec}}
```

The result is:

```json
{"fields":{"existing":1,"added":7},"items":[0,1,2,3],"kept":[[1,2]],"empty":[0,3]}
```

`padded` splices the parameter's elements between `0` and `3`. The `kept` field has no flattening helper, so the array remains one nested value. `copy(items)` likewise remains nested unless it is explicitly wrapped in `flat`. Use `hash(flat(pairs))` with an array such as `["a",1,"b",2]` when its elements are key/value tokens; this produces `{"a":1,"b":2}`. The explicit `flat_array` and `flat_hash` forms remain available when the intended kind is clear. Harray field order is not a sequence-order promise; use ordered array values when sequence order matters.

## Hash shaping

Hash helpers make metadata shaping explicit:

```text
set(meta, hash("kind", "rule", "name", name));
set_key(meta, "line", entry_line());
set(meta, merge_hash(meta, hash("source", "spec")));
public_fields = meta.drop_keys("debug").sorted_keys().join_values(",");
```

These are especially useful when building AST nodes or diagnostics payloads.
### Removing keys in Perl

`drop_keys` returns a new harray. The source keeps its fields; missing keys and repeated keys are harmless. Free-call and receiver forms accept the same keys. One key loads quietly in generated Perl, including when the caller treats syntax warnings as fatal.

This returns the original three-field harray followed by a copy containing only `kind` and `stage`:

```text
meta = {"kind":"node","debug":1,"stage":"parse"};
cleaned = meta.drop_keys("debug");
return([meta,cleaned]);
```

Pass an explicit splice to expand an array of keys. This returns `{"kind":"node"}`:

```text
meta = {"kind":"node","debug":1,"stage":"parse"};
keys = ["debug","stage"];
return(drop_keys(meta,flat_array(keys)));
```

`flat_array([])` removes no keys; a one-element splice removes one. An ordinary array argument stays one value. Each key operand is evaluated once, and its value is captured before the next operand runs. Here both evaluated keys are `"debug"`, even though the callback changes the binding to `"stage"`. The result is `[{"kind":"node","stage":"parse"},"stage"]`:

```text
meta = {"kind":"node","debug":1,"stage":"parse"};
drop_key = "debug";
other = {|| drop_key = "stage"; return("debug") };
cleaned = drop_keys(meta,drop_key,other());
return([cleaned,drop_key]);
```
Presence tests can consume the projected Hash directly: `has_key(drop_keys(meta,"debug"),"kind")` checks `kind` after removal and leaves `meta` unchanged. Removing a missing key keeps the result contents unchanged. Unselected false and null fields retain their values: with `meta={"off":false,"nil":undef}`, `drop_keys(meta,"off")` returns `{"nil":null}` while the original still contains both fields.

## Flow helpers

LinkedSpec supports structured control-flow helpers so rules do not have to fall back to raw Perl for common branching.

Typical shape:

```text
if(is_nonempty(name));
  return(hash("kind", "named", "name", name));
else();
  return(hash("kind", "anonymous"));
endif();
```

Attached switch flow is useful when one value drives multiple cases:

```text
switch(kind) {
  case("word") { return(hash("kind", "word", "text", entry_text())) }
  case("space") { return(hash("kind", "space", "text", entry_text())) }
  default { return(hash("kind", "other", "text", entry_text())) }
}
```
Callable values can be assigned inside an attached Perl branch with the same
semantics as an ordinary assignment. Construction keeps the body inert:

```text
result = 0;
switch(1) {
  case(1) { cb = {|| return(missing()) }; result = 7 }
  default { result = 9 }
}
```

This leaves `result` equal to7; `missing()` is not called. An unselected branch
neither constructs the value nor changes its target. Scalar assignment, `set`,
array append and indexed/nested writes retain the callable's typed source record.
Attached `if` and `while` bodies use the same statement route.

Calling the value uses the invocation-time caller frame. For example:

```text
value = 2;
outer = 1;
switch(1) {
  case(1) {
    cb = {|value| value = num_add(value, 1); return(num_add(value, outer)) };
    outer = 4;
    result = cb(3)
  }
}
return([result, value, outer]);
```

The result is `[8, 2, 4]`: the callback sees the later `outer`, and its parameter
write is restored before control returns. The record captures no environment.
Normal parser construction, the file CLI and independently loaded emitted Perl
retain these rules. This focused repair does not broaden supported callback body
syntax or close the separately deferred full verification.

## Practical pattern: token node

Here is a compact token-node pattern:

```text
Top::
 -> Token .push
 LX { return(copy(Top)) }

Token: /(\w+)/
 I {
   text = entry_group(0);
   return(hash(
     "kind", "token",
     "text", text,
     "line", entry_line(),
     "col", entry_col()
   ));
 }
```

The rule:

- assigns one working scalar from `entry_group(0)`
- returns a structured hash
- includes human-readable source location data

That is the style LinkedSpec should increasingly teach: explicit parser intent, not host-language cleverness.
