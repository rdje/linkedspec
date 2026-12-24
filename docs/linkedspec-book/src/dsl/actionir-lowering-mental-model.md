# ActionIR Lowering Mental Model

ActionIR is the bridge between LinkedSpec action syntax and emitted runtime code.

It exists because the project does not want `.spec` files to remain tied forever to raw Perl fragments. The target is a cleaner semantic layer:

```text
.spec helper DSL -> canonical ActionIR -> emitted backend code
```

Today the emitted backend is Perl. The direction is backend-neutrality.

## Why not just keep raw Perl?

Raw Perl is powerful, but it has a cost:

- it is hard to validate structurally
- it is hard to translate to non-Perl backends
- it hides parser intent inside host-language details
- it makes examples harder for new users to generalize

Helper DSL makes common parser actions explicit.

Instead of asking readers to understand a substring expression, a mutable array push, and a return shape all at once, a rule can say:

```text
name = entry_group(0);
push(items, name);
return(hash("kind", "names", "items", copy(items)));
```

That is still compact, but it is more self-describing.

## A simple lowering example

Source-level helper DSL:

```text
name = entry_group(0);
return(hash("kind", "token", "name", name));
```

Semantic reading:

- write the first entry capture group to local scalar `name`
- return a structured payload with a fixed `kind` and the captured `name`

The exact emitted Perl is an implementation detail for most users. What matters is that these helper forms describe operations LinkedSpec can reason about.

## Current Helper Forms

Public `.spec` actions should use the current helper surface:

```text
retv = call(Child);
push(items, retv);
```

Deleted helper names are not part of the contract resolver. A backend may still report
an unknown-helper diagnostic for an unrecognized helper-looking call, but that is not a
compatibility path and it does not lower through a name-specific replacement table.

## What counts as a good helper form?

A good helper form should make these questions easy to answer:

- What value is being read?
- What value is being written?
- Which parser boundary or mark is being used?
- Does the helper mutate a boundary or only read it?
- Is the result a scalar, array, hash, boolean, or rule call?

That is why recent naming work strongly favors explicit names such as:

- `capture_rest_from(name)`
- `capture_take_until_cursor_len_from(name)`
- `dependency_regex_map`
- `dependency_refs`

Names should reduce guessing.

## How to learn the surface

Start with the core families:

- `set(...)` for writing values
- `return(...)` for returning payloads
- bare scalar reads plus `array(...)` / `hash(...)` for value construction
- `entry_*` and `match_*` readers for match data
- `capture_*` and `mark_*` helpers for parser boundary work
- `if(...)` and `switch` helpers for structured control flow

Then move into the more specialized helper families as needed.

## The lowering pipeline

The lowering *pipeline* — discover which helper contracts are present, split statements, canonicalize helpers into ActionIR events, then dispatch each to a lowering owner before emitting backend code — is a **backend-neutral** sequence. The specific owner modules named in this section (`ActionIR::Scanner`, `ScannerCore`, `StatementSplit`, `CanonicalEvents`, `RewritePipeline`, the per-family lowering owners, and `ActionIR::Contracts`) are the **Perl reference backend's** realization of those stages; another backend organizes the same scan → split → canonicalize → lower → emit flow in its own modules.

ActionIR lowering is not one monolithic pass. It flows through a pipeline of owners, each responsible for one stage:

```text
source rule paragraph text
  -> Scanner (contract discovery)
  -> StatementSplit (safe statement splitting)
  -> CanonicalEvents (normalize helpers into canonical ActionIR)
  -> RewritePipeline (glue scan/classify/lower phases)
  -> FlowExpr / ValueExpr / ControlFlow / MethodLowering / DeclareMethod / ArrayPipeline
  -> Emit (final backend code generation — Perl in the reference backend)
```

### Scanner

`ActionIR::Scanner` discovers which helper contracts are present in a rule's action text. Its ordered registry contains `StagedParseJob`, `ProgressiveSpanDispatch`, `RecognitionTransactionRules`, `PrimitiveBasicRules`, `PrimitivePipelineRules`, `FlowRules` and `LegacyRules`. The first dispatcher that returns a defined result selects the contract result, including an empty or opaque result. `ScannerCore` is the single source of truth for the scanner dependency contract — the mapping between recognized helper patterns and their lowering handlers.

The pipeline family has a separately retained nineteen-contract diagnosis. Eleven contracts
scan the original full input, while eight select original statements; nested hash assignment
and value-only expressions each have two event-construction branches. The diagnostic source
repeats literal receivers and structured plans around Unicode, CRLF, quoted helper text and
ignored comments. Its public and private scans keep the same arguments and dependency
callback inputs/results. All eleven full-input regex pipeline contracts now retain private
source origins; ten new hooks preserve the existing `set_value` channel. Match coordinates
and raw expressions are captured before parser/planner callbacks, and recording keeps the
original event and argument objects. All eight statement contracts now carry original
occurrence frames through their ten existing event constructors. The supplied splitter runs
once and returns its original array. Ignored statements still advance the frame index;
copied, changed, opaque or foreign-source arrays supply no occurrence authority.
Quoted matches are syntactic observations, not executable membership.

For repeated calls, the private channel identifies each original occurrence:

```perl
my $result = LinkedSpec::ActionIR::ScannerCore::_scan_contract_ir_events_with_provenance(
    {id => 'push'}, "push(items, '雪'); push(items, '雪');", $scanner_deps
);
# source_origins spans: [0, 16), [18, 34)
```

The same original-owner regression first fails for the ten missing hooks, then passes for
all eleven regex contracts; empty and rejected calls add no origins. Public events still
contain only `raw` and `args`. Independent before/after probes preserve full generated
source, substitution and descriptor channels, including original pipeline plan inputs.

Statement occurrences use the same private channel. Repeated equal text keeps distinct
scalar intervals, and nested scans restore the outer collector:

```perl
my $result = LinkedSpec::ActionIR::ScannerCore::_scan_contract_ir_events_with_provenance(
    {id => 'scalar_assignment_operator'}, 'value = 7; value = 7;', $scanner_deps
);
# source_origins spans: [0, 9), [11, 20)
```

Direct and nested hash assignments each keep their original constructor branch:

```perl
my $result = LinkedSpec::ActionIR::ScannerCore::_scan_contract_ir_events_with_provenance(
    {id => 'hash_index_assignment_operator'}, "tree['key'] = '雪'; tree['key'][0] = '雪';", $scanner_deps
);
# source_origins spans: [0, 17), [19, 39)
```

The eight covered statement contracts are print-foreach, split/trim/filter assignment,
scalar assignment, array append, array end mutation, hash-index assignment, key assignment
and value discard. Both value-discard branches and all four array end methods retain their
existing arguments. Later callback transformations preserve events but decline origins when
the resulting raw text no longer matches the original frame. Exceptions and caller error
state retain their existing behavior. This is private compiler provenance; public events
remain `raw`/`args`, and family signoff still requires its canonical closeout.

A fresh immutable Git recurrence now repeats all nineteen pipeline contracts from the
committed implementation, with no candidate overlays. Three controlled seeds preserve
the literal source/argument/interval oracle, actual returned-event and constructor/argument
references, all five callback effects, and the exact earlier complete compiler channels.
The normalized split and equal-valued copied-return controls also recur unchanged.
Fourteen direct suites check the composed pipeline and existing source-frame consumers.
Canonical acceptance additionally requires the exact staged local CI receipt before family
closure. This closes private pipeline provenance. The other producer proofs are retained
separately and composed below; executable membership, comments and replacement
remain separate work.

The split scanner now reports the normalized source expression from its successful planner:

```perl
split(items, input, ',')
# planner split op: source_expr => '$input'
# current scanner event: source => '$input'
# lowering still reads $input
```

A bare input binding appears as `$input`; literal inputs keep their quoted text, and
compound inputs keep their trimmed call expression. The descriptor's helper and canonical
events report the same source expression. These examples show the event field:

```perl
split(items, ' 雪,β ', ',')
# args.source => "' 雪,β '"
split(items, cat('雪', ',β'), ',')
# args.source => "cat('雪', ',β')"
```

Supplied planner callbacks that publish only the older `source_symbol` retain that value.
A defined `source_expr` takes priority when both fields exist, including the expression
`"0"`; an undefined canonical field falls back to the older field. Generated lowering,
raw expressions, target/delimiter fields and private occurrence origins stay unchanged.
The original null metadata remains retained as the before observation, with complete
compiler channels and an independent source/argument/plan oracle. This correction adds
no DSL form or native-execution guarantee.

### StatementSplit

`ActionIR::StatementSplit` splits action text into individual statements safe for independent lowering. This is important because a single action block can contain multiple helper calls (`set(...)`, `push(...)`, `return(...)`) that must be lowered separately.

The separator contract is deliberately narrow: top-level newlines split helper statements,
and a semicolon separates adjacent statements on one physical line. It is a separator, not
a line terminator, so the last statement on that line needs no trailing semicolon. Plain
spaces do not create a boundary. Nested semicolons inside expression payloads stay inside
the payload. Executable examples without inline comments therefore omit line-ending semicolons
when a newline already separates the statements.

In Rust, a newline can end a statement whose last expression is a
variable or an indexed read. This rule returns `14` on input `x`.

```spec
Top::
 I {
  seed = 7
  copied = seed
  items = array(7)
  selected = items[0]
  total = add(copied, selected)
 }
 /x/ E { return(total) }
```

You can add `# note` after `copied = seed` without changing the result.
To place that assignment and the next one on a single line, write
`copied = seed; items = array(7)`. Spaces alone cause a compile error.
When the next line continues the expression, Rust keeps the two lines
together. For example, `selected = items` followed by `[0]` still reads
the first item. The same applies to a call such as `array` followed by
`(7)` or a variable such as `text` followed by `.trim()`.

The Perl reference supports newline separation after assignments, captures, cursor
changes, and marker-control statements as well as helper calls. These sequences
lower like their equivalents separated by semicolons on one line. Newlines inside parentheses, brackets, blocks, quoted strings, regex payloads,
and comments use the scanner state appropriate to that construct.

Perl's structural validation ignores delimiters and rule edges written in a
line comment. It preserves `#` in quoted and regex payloads. A complete bare
edge can end immediately before a line comment, including after a selector,
block, or fluent continuation.

```spec
Top:: I {
 if(true) {
  value = "literal # )" # ignored )
  return(value)
 }
}
Next: /x/
```

The rule returns `"literal # )"`. On LF, CRLF and a standalone CR, the
comment inside the attached body ends before the following `return`. Perl inserts the assignment
separator before the comment and keeps generated branch-closing braces
outside the comment.

The same rule applies to a top-level assignment such as `value = "ok" # note`.
A `return(value)` on the next line returns `"ok"` in both the live Perl
parser and standalone emitted Perl.

Perl checks each closing delimiter against the innermost open construct,
even when the two are on different lines. This example fails on line 2.

```text
Top:: I {
 return(1))
```

The first `)` closes the call. The second meets the open `{`, so the
validator reports `Mismatched closing delimiter ')' in rule paragraph, expected '}'`.
Adding a brace on line 3 still leaves the extra parenthesis on line 2.
Replace it with a brace, or put the brace on its own line as shown here.

```spec
Top:: I {
 return(1) # ) inside a comment
}
 /x/
```

On input `x` this rule returns `1`. A crossed pair such as `return([1)]`
also fails. Close the list with `]` before the call's `)`. Delimiters in
a string are data, so `return("([)]")` returns the four literal characters.

Perl also preserves a complete helper call before a comment in an action or
lifecycle block. For example, both forms below return `"ok"` on input `x`.

```spec
Top:: I {
 set(name, "ok") # note
 return(name)
}
```

```spec
Top:: I {
 set(name, "ok"); # note
 return(name)
}
```

In the first form Perl supplies the separator immediately after the call.
A semicolon inside the comment has no effect. Two calls on the same line
still need a separator between them.

In the Perl reference, a lone carriage return inside the action ends the
comment. For example, put a single CR between `name="ok" # note` and
`return(name)`. The result is `"ok"` whether the assignment ends with an
explicit semicolon or relies on the line break. Generated Perl uses LF
at that comment boundary. Literal carriage returns inside strings and
regex patterns keep their original value.

You can put a comment between statements or after a complete statement.
On input `x` the following rule returns `"ok"` in Perl, Rust, Dart, Julia,
Lua 5.4 and LuaJIT. The first closing brace is inside the comment.

```spec
Top::
 /x/ -> Top {
  name="ok" # ignored }
  return(name)
 }
```

In these runtimes the break after the comment can be LF, CRLF or CR. You can also
write `name="ok"; # note`. A hash inside `"a#b"` or `/(x)#y/` stays
part of the literal. Keep the expression complete before the comment.
For example, Rust rejects `name = # missing value` followed by a return.

In Dart, Julia, Lua 5.4 and LuaJIT, deleting the last brace of the example makes the edge invalid.
The primary command reports a compilation failure. An action edge, blind
edge, bare child or attached branch needs its own closing brace outside
the comment. This also applies when the last statement is a return.

For example, Dart, Julia and both Lua variants return `1` from this initializer. Change `true` to
`false` to get `2`. Each comment ends before the branch closes.

```spec
Top:: I.when(true) { return(1) # yes
 }.otherwise { return(2) # no
 }
 /x/
```

Dart's `parseActionBlock` retains the text you pass in. For example,
`return(name) # result` gives one statement whose source is
`return(name)`. The original block still includes `# result`.
When parsing a whole spec, Dart first normalizes physical line breaks
and trims indentation outside literals. Read statement positions against
that block text.

Julia's `parse_action_block` measures positions in Unicode characters
within the supplied block. A quoted string may continue onto a line
that starts with `#`. In this Julia example the second line of the
string contains two spaces followed by `# }b`. The return value keeps
both spaces, the hash and the brace.

```spec
Top:: I {
name="a
  # }b" # end of assignment
return(name)
}
 /x/
```

Both Lua variants also preserve the multiline string above. Lua's
`parse_action_block` retains the full block and measures statement
positions in Unicode characters. In `return(name) # result` the
statement ends just after the closing parenthesis.

The Perl portability diagnostic can still classify a commented
statement as raw Perl even when the example runs on all six commands.

The lowering pipeline retains the canonical contract ID while deciding whether a newline
boundary needs host syntax. This matters for marker-style `switch`: its Perl representation is
an expression-shaped `do { ... }`, so `endswitch()` needs a generated host terminator before a
following newline-separated statement. Ordinary `if` block closure remains statement-shaped
and receives no such terminator. Neither detail changes the source-level separator rule.

### Flow source occurrences and recursive traversal

Flow scanner events describe syntactic observations. The original family has sixteen
contract dispatchers: thirteen scan regex matches, `next_stmt` splits statements,
and `case_flow` / `default_flow` each concatenate two traversals. At the original
pipeline acceptance boundary, only `if_flow` recorded private original-source origins
in this family. All fourteen direct Flow contracts now retain original occurrence
frames: thirteen regex producers and the `next_stmt` statement producer. The
recursive case/default producers now translate their original block and parsed
argument frames into the full action source. These private hooks
do not change recognition or executable membership.

Direct aliases and bare markers preserve their original spelling in event `raw`:

```text
otherwise { next }  -> else_flow raw: otherwise { next }, args: {}
endif              -> endif_flow raw: endif, args: {}
while(false) { next() } -> while_flow args.condition: false
```

Parsing `otherwise` through a normalized `else()` helper does not authorize an
`else()` source span: the source occurrence is still the authored `otherwise`.
Likewise, callbacks can parse nested syntax and replace regex match globals; a
producer must snapshot its own match coordinates before invoking them.

Direct origins retain the complete original action, scalar intervals and original
returned event/argument objects. For example:

```perl
my $result = LinkedSpec::ActionIR::ScannerCore::_scan_contract_ir_events_with_provenance(
    {id => 'elseif_flow'}, 'elseif(true); elseif(true)', $scanner_deps
);
# source_origins spans: [0, 12), [14, 26)
```

Bare markers retain their authored spelling rather than the normalized parser call:

```perl
my $result = LinkedSpec::ActionIR::ScannerCore::_scan_contract_ir_events_with_provenance(
    {id => 'else_flow'}, 'otherwise', $scanner_deps
);
# event raw: otherwise; source_origins span: [0, 9)
```

`next` uses the same private statement-frame authority as basic and pipeline
statement producers. Ignored statements still consume their occurrence frame:

```perl
my $result = LinkedSpec::ActionIR::ScannerCore::_scan_contract_ir_events_with_provenance(
    {id => 'next_stmt'}, 'note(); next; next()', $scanner_deps
);
# source_origins spans: [8, 12), [14, 20)
```

Unknown/copied/foreign callback arrays cannot lend frames. If a callback changes
one returned entry, that entry declines authority while an exact unchanged entry
retains its own frame. A later trim transformation also retains its ordinary event
without inventing a source interval. Nested scans restore the outer recorder;
ordinary scans keep the original callback count, arguments, results and event schema.

Case/default first scan marker matches, recursing into attached blocks in depth-first
order. They then append the inline-switch branch traversal, including nested branch
arguments. For example:

```text
switch(kind, case("inline", case("nested")), default(default())); case("tail")
# case_flow event order:
# case("tail"), case("inline", case("nested")), case("nested")
```

The complete inline branch raw above is `case("inline", case("nested"))`.
The later tail marker precedes the earlier inline branch in this composite stream.
Sorting events by source position would change the original contract. Repeated
`case("twin")` or `default()` arguments also require separate occurrence frames;
equal raw text cannot identify which original argument produced an event.

Recursive source provenance translates each captured block and each trimmed
parser argument back to the full original action. Leading/trailing whitespace and
empty comma slots affect source offsets even when the parser drops them from its
argument array. Private frame authority must therefore come from the actual parser
invocation and returned argument references, with transformed/copied/foreign callback
results retaining their events but receiving no invented source authority.

Captured attached blocks retain their original base; nested inline arguments use
the actual parser's retained argument frames. Both paths record the full original
action rather than the local recursive substring:

```perl
my $result = LinkedSpec::ActionIR::ScannerCore::_scan_contract_ir_events_with_provenance(
    {id => 'case_flow'}, 'case("outer") { case("inner") }', $scanner_deps
);
# event order: outer, inner
# source_origins spans: [0, 31), [16, 29)
# both source fields contain the complete original action
```

Repeated inline twins retain distinct original coordinates. Copied or foreign
parser results keep their ordinary events but cannot lend inline argument
coordinates; directly captured marker text retains its own match authority.
A transformed branch trim also keeps its event without inventing an origin.
Nested private scans restore the outer recorder, and callback counts, arguments,
results, exceptions and public event fields remain unchanged.

The scanner still observes case-like text inside quoted payloads where its
original recognizer did so. Adding an exact source origin does not turn that
observation into executable membership. Quoted-source membership is subsequent
work; the provenance oracle retains the original syntactic population.

A fresh immutable family recurrence repeats all sixteen Flow contracts using
committed producers and fixtures. It checks original event/argument objects,
full-action scalar intervals, callback/compiler channels, MethodExpr argument
frames and custom authority denials under three hash seeds. Exact staged canonical
CI is required before family acceptance closes. This closes private provenance;
quoted executable membership, other scanner families, comments and replacement
remain subsequent work.

Legacy scanner source work is partitioned by producer mechanism: call/return/push,
anonymous captures, named captures, mark controls, cursor/input reads, and
entry/match reads. The original private diagnosis covers 112 internal contracts
with repeated Unicode/CRLF fixtures. Only `return_general` already supplies source
origins at that boundary. These internal compatibility names do not establish new
public helper spellings. Each family must retain its original arguments and
compiler behavior before executable source membership can use its coordinates.

The Perl boundary scanner and lowerer now decode the same recognized quoted-or-word
atoms. A comma inside a quoted atom stays part of its label, so an unresolved
`"a,b,c"` cannot create a false `b` boundary. Their outer recognizer grammar,
raw helper occurrence and quote/backslash decoding stay unchanged; this repair
does not yet add boundary source sidecars. Nested boundary-call serialization
now preserves the original recognized lexical spelling when every decoded atom
agrees with the typed arguments, including empty quoted slots and their complete
count. This prevents assignment or return normalization of `"a\,b"` from losing
the later compatibility rewrite. Fake or inconsistent call sources, discarded
CSV slots and zero arguments retain ordinary AST reconstruction. Ordinary strings
and other calls keep their existing serializer; callback dispatch is unchanged.
This lexical check supplies no source-coordinate authority or occurrence mapping.
The [boundary reference](source-boundary-helper-reference.md) gives executable
quoted-label and unknown-escape examples. Compiler selection now excludes the
covered quoted helper occurrences. Precise residual replacement still has its
own acceptance boundary; helper-looking literal data can still be rewritten as
code on routes not covered by the compiler-membership repair.

The call/return/push family now retains its selected original scalar occurrences
through the private recorder. Seven hooks complement the existing `return_general`
hook: internal `call`, the five push variants, and the two-argument `return`.
They snapshot regex bounds before prefix exclusions or trim callbacks and return
the same event and argument objects. Repeated equal text keeps distinct origins:

```text
call(Done); call(Done)
# original scalar intervals: [0, 10), [12, 22)
```

Exclusions still belong to the original recognizer. A nested `call` in
`recognize_once` or `observe_recognition` gains no independent call origin; the
following standalone call does:

```text
recognize_once(scope, call(Hidden)); call(Done)
# the selected original occurrence is call(Done)
```

Likewise the target-push scanner still excludes its primitive literal targets:

```text
push(items, true); push(items, target)
# the target-push contract selects only push(items, target)
```

The public event fields, callback effects, substitution, descriptors and parser
source remain unchanged. These internal compatibility IDs admit no new helper
spelling.

Anonymous capture producers also retain their own original scalar occurrences.
The 26 internal contracts cover capture macros, rule-label capture, zero-argument
slice/rest/start/position reads, take aliases and structural-boundary capture.
Each producer snapshots its regex bounds before constructing arguments or decoding
boundary labels. The private recorder retains the original event and argument
objects; the public event fields and complete compiler/callback channels stay the
same. Both repeated macro occurrences keep separate frames:

```text
$CAPTURE; $CAPTURE
# original scalar intervals: [0, 8), [10, 18)
```

Aliases retain the spelling that actually appeared in the source:

```text
capture_take(); capture_take()
# capture_take_slice dispatcher; scalar intervals: [0, 14), [16, 30)
```

A quoted comma inside `capture_until_boundary("a,b", end)` remains one label;
its source origin covers the complete original call before quote decoding. The
nested lexical serializer described above still supplies no coordinate authority.
These private origins preserve the original syntactic population, including
helper-looking quoted data: executable membership has not yet been admitted.
Named captures preserve their original symbolic mark arguments and start/end order.
Their17 producers save physical match coordinates and keep the same event and
argument objects, including the bridge that restores the anonymous capture
boundary from a named mark. One-mark take forms retain their actual spelling;
`capture_take(edge)` differs from anonymous `capture_take()` by its existing
argument grammar. Two-mark readers retain the first mark as `start` and the
second as `end`:

```text
capture_from(edge); capture_from(edge)
# mark: edge; scalar intervals: [0, 18), [20, 38)
```

```text
capture_between(first, second); capture_between(first, second)
# start: first; end: second; scalar intervals: [0, 30), [32, 62)
```

These private source frames preserve the original syntactic population and public
compiler output. They add no executable quoted/comment membership authority and
change no runtime mark storage or capture semantics. Mark-control producers preserve target/source order and their original event objects.
All14 creation, copy, query and clearing producers save physical regex bounds
before argument construction. For `mark_copy(first, second)`, `first` stays the
target and `second` stays the source mark. The source mark argument remains inside
the event's arguments; the private source frame separately retains the original
action text. These fields never overwrite each other:

```text
mark_here(edge); mark_here(edge)
# mark: edge; scalar intervals: [0, 15), [17, 32)
```

```text
mark_copy(first, second); mark_copy(first, second)
# target: first; source: second; scalar intervals: [0, 24), [26, 50)
```

Position, line, column, existence and clearing calls retain the same symbolic
mark names and public compiler output. This source work changes no runtime mark
storage, missing-source clearing semantics or executable quoted/comment membership.
Cursor/input producers also retain their original physical occurrences. Each of
these15 producers saves its match bounds before constructing the event. Position,
line, column, rest, input, save/restore and rewind calls keep their original raw
spelling and empty argument object. Equal calls retain distinct scalar frames:

```text
cursor_pos(); cursor_pos()
# original scalar intervals: [0, 12), [14, 26)
```

The balanced `input_slice` recognizer keeps the complete nested expression,
including quoted commas, as its original raw event. Its scanner arguments remain
empty; the separate compiler lowerer interprets the expression as before. Source
provenance adds no argument parser or new grammar:

```text
input_slice(1, nested("a,b")); input_slice(1, nested("a,b"))
# empty scanner args; scalar intervals: [0, 29), [31, 60)
```

These private frames change no cursor movement, runtime source projections,
public event schema or executable quoted/comment membership.

Entry/match producers retain their original raw spelling and argument objects.
All32 regex producers save their own physical bounds before creating the event.
Group indices and symbolic names remain their original scanner arguments;
zero-argument readers keep empty arguments. The index is the captured source
string, while the existing compiler still applies its original group semantics:

```text
entry_group(2); entry_group(2)
# index argument: "2"; scalar intervals: [0, 14), [16, 30)
```

```text
match_named(part); match_named(part)
# name argument: part; scalar intervals: [0, 17), [19, 36)
```

Compatibility aliases keep the spelling actually present in each occurrence,
even when they project the same runtime boundary:

```text
entry_start_line(); entry_line()
# distinct spellings; scalar intervals: [0, 18), [20, 32)
```

All original Legacy producer families now retain syntactic source origins. This
changes no entry/local-match capture values, absent/empty distinctions, cursor
movement, public event schema or compiler channels. Complete-family validation
replays all112 original internal contracts through115 literal cases, including
the original recognition, primitive-target and quoted-boundary controls. Its six
families are call/return/push, anonymous capture, named capture, mark control,
cursor/input and entry/match. Independent authored scalar intervals and actual
event/argument references distinguish repeated equal text from its occurrences.
Fresh immutable inputs, three hash seeds and complete callback/compiler channels
check each family against its original behavior.

The focused compatibility fixtures can be run with:

```sh
bash tools/project_data_run.sh prove -v -Iperl \
  t/actionir_helper_source_provenance.t t/generated_source_contract.t
```

Executable quoted/comment membership and source-based replacement remain
separate work; a syntactic source origin alone does not authorize rewriting
helper-looking data as executable code.

### Dedicated annotation source provenance

The staged producer now retains a private source origin for each unchanged
original annotation. The progressive producer now retains a private source origin
for its unchanged whole statement too. All five recognition/observation scanners now retain their
selected private whole-statement origins. Their canonical statement splitter supplies
physical frames before trim or operand parsing; each scanner keeps the original
list snapshot and matches frames by occurrence. A dedicated annotation owns its
whole statement, including its original target and operands:

```text
job = parse_job(entry_text(), hash("node_kind","expression","payload_kind","text","spec","expr-v1","result_policy","replace_marker","on_error","fail"))
```

Staged source frames retain the original statement occurrence before trim or
operand parsing callbacks run. The private sidecar points at the actual returned
event and argument objects; public events and generated parser text keep their
existing shape. Repeated equal annotations retain distinct original intervals.
Copied splitter arrays, foreign source and changed raw text gain no invented
coordinates. Nested scans keep independent recorder contexts.

A derived text plan and normalized options retain their existing validation:

```text
job = parse_job(cat(entry_group(1), cat(match_text(), entry_text())), hash("node_kind","expression","payload_kind","text","spec","expr-v1","result_policy","append_child","on_error","keep_text","top","Expr","into","children","required_capabilities",array("z.cap","a.cap")))
```

The concatenation keeps its ordered entry-group, match-text and entry-text
segments; required capabilities normalize to `a.cap`, `z.cap`. An invalid option
still produces the original scanner event and its validation failure:

```text
job = parse_job(entry_text(), hash("node_kind","expression","payload_kind","text","spec","expr-v1","result_policy","replace_marker","on_error","fail","unknown","value"))
```

The source origin does not make `unknown` a supported option. Staged payload
provenance continues to describe parsed input text, separately from this authored
annotation's source position. Progressive dispatch also keeps the distinction
between a literal parser identity and a dynamic operand:

```text
child = dispatch_span("expr-v1", "Expr", span)
child = dispatch_span(parser, "Expr", span)  # rejected: parser identity must be literal
```

Progressive frames retain the original parser, top-rule and span operands, together
with the result binding. Equal repeated dispatches keep independent scalar positions:

```text
child = dispatch_span("expr-v1", "Expr", span); child = dispatch_span("expr-v1", "Expr", span)
# original scalar intervals: [0, 46), [48, 94)
```

The original event and argument references survive, including dynamic parser and
wrong-arity events that static validation rejects. For example:

```text
child = dispatch_span("expr-v1", "Expr", span, other)
# rejected: dispatch_span requires exactly three operands
```

Private source provenance does not grant parser authority or relax static policy.
Copied splitter arrays, foreign source and transformed raw text gain no invented
progressive coordinates; nested scans restore independent recorder contexts.
Host registry authority, capability restrictions and separately tracked resource
ceiling enforcement retain their existing contracts.

Recognition statement provenance preserves the token and unevaluated static
callee. A transaction selects one terminal operation:

```text
scope = recognition_checkpoint()
matched = recognize_once(scope, call(Done))
payload = recognition_commit(scope)
# Alternative terminal: recognition_rollback(scope)
```


Each checkpoint, attempt, commit, rollback and observation origin retains the
same returned event and argument objects. The selected statement includes its
original result or token slot and unevaluated callee. Repeated equal checkpoints
keep distinct scalar intervals:

```text
scope = recognition_checkpoint(); scope = recognition_checkpoint()
# original scalar intervals: [0, 32), [34, 66)
```

Recursive observation also owns its whole annotation; the nested static `call`
is not a second generic call or assignment event:

```text
value = observe_recognition(observation, call(Done)); value = observe_recognition(observation, call(Done))
# original scalar intervals: [0, 52), [54, 106)
```

Malformed operands and arity retain their original scanner fields for static
policy to reject:

```text
matched = recognize_once(scope, Done)
value = observe_recognition(observation)
value = observe_recognition(observation, call(Done), extra)
# rejected: static call operand, missing observation operand, extra observation operand
```

The bare attempt operand gains no invented callee. Missing observation operands
keep `operand_kind=missing` and `argument_count=1`; an extra operand keeps
`argument_count=3`. These syntactic events remain available to validation.
Copied, foreign or transformed recognition callback data gains no invented
coordinates. Fatal callbacks preserve their error; real nested scans restore
independent recorder contexts. Source origins do not repair token order,
restoration, boolean payload kind or other separately tracked runtime defects.

The original diagnosis checks all seven dedicated contracts: one staged annotation,
one progressive annotation, four transaction forms and recursive observation.
Independent original intervals distinguish repeated equal statements; actual
dispatcher references and complete callback/compiler channels preserve the original
behavior. Invalid annotations retain their original event arguments so validation
can reject them; attaching provenance must preserve that path.
This diagnosis changes no static policy, recognition behavior or public event fields.
The staged, progressive and recognition repairs preserve those boundaries and
complete public compiler channels. Complete dedicated-family validation replays all seven original contracts through
22 literal cases from a fresh committed input tree without overlays. It preserves
all 42 event origins, actual returned references and complete callback/compiler
channels under the original three seeds. Constructor and custom-callback checks
remain recurring fixture observations; the four Toolbox compiler examples build
parsers without adding four parser executions. Canonical CI gates this family
checkpoint; the complete producer composition is reviewed below.
Executable membership, precise replacement and separately owned runtime defects
remain subsequent work.

The existing behavior consumers can be run with:

```sh
bash tools/project_data_run.sh prove -v -Iperl \
  t/staged_ast_enrichment_perl_contract.t \
  t/progressive_span_dispatch_perl_contract.t \
  t/recognition_transaction_perl_contract.t \
  t/recursive_observation_perl_contract.t
```

### Composition across the seven scanner families

The independent composition check replays the retained literal oracles for all
174 selected contract IDs. The populations remain separate authored inputs;
these numbers are measured **per seed**, rather than adding earlier three-seed totals:

| Retained corpus | Selected contract IDs | Selected events and private origins per seed |
| --- | ---: | ---: |
| Basic | 20 | 49 |
| Pipeline | 19 | 69 |
| Flow | 16 | 49 |
| Legacy | 112 | 227 |
| Staged, progressive and recognition | 7 | 42 |
| Total | 174 | 436 |

All complete prior compiler, callback and origin channels recur unchanged under
seeds 0, 1 and 42. Physical statement frames count the authored source statements;
they are a different population from selected events. The separate method-expression
and CSV probe retains 46 argument frames per seed. These counts describe the
selected syntactic corpus, not every possible program or callback.

A second probe uses one retained contract from each actual dispatcher family.
Each representative repeats equal statement text after Unicode and CRLF. For example:

```text
note("雪😀");
my $dx;  my $dx;
# my_declare_bare: two equal statements, distinct authored scalar intervals
```

The display uses LF line endings; the probe input keeps its actual CRLF bytes.

Its 49 ordered nested pairs include both directions for every pair of families
and seven same-family pairs. The inner scan starts while the outer producer
records its first event. Both scans retain their own original source, event and
argument objects. Complete inner observations equal their unnested baselines;
the outer scan preserves its callback log, selected dispatcher and occurrence order.
Seven further routes throw inside an inner trim callback, catch the exception,
and then finish the outer scan. The outer recorder and caller error state are restored.

The composition probe covers seven representatives; it does not execute nested
scans for all 174 contracts. The original family probes supply the full selected
population independently. An empty first-defined result stops dispatch, and an
opaque result preserves its identity. Neither invents origins from earlier
unselected records. Public scanner events remain `raw` and `args`.

The independent reviewer rejected the initial exception probe because its inner
visits contaminated the outer dispatcher log. The retained corrected instrument
isolates that log without changing product code. The original rejected channels
remain part of the evidence; successful process exits alone do not establish order.

```sh
bash tools/run_python_project_data.sh \
  docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.7.2.2.0.1.6.0-review.py
```

This command reviews retained observations and their exact input identities;
it does not launch additional runtime scans. Fresh committed acceptance replays
all 174 selected contract IDs with no runtime overlays. The complete committed
input population is 4,745 regular Git files. All 436 selected events and origins
per seed, complete earlier compiler/callback channels and the representative
nested scans recur unchanged. Exact staged canonical CI gates private provenance
closeout, separately from these runtime and rendered-evidence measurements.

The committed acceptance can be reviewed with:

```sh
bash tools/run_python_project_data.sh \
  docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.7.2.2.0.1.6.1-review.py
```

Private source provenance is now independently composed, and the compiler bridge
uses it to select executable lexical membership. A syntactic source origin alone
still does not authorize replacement. Identical literal twins remain a separate
selected-occurrence replacement concern. No arbitrary callback, new helper,
static-policy relaxation or runtime-defect closure follows from this composition.

### Compiler executable source selection

The private selector now distinguishes quoted or pattern data from executable
occurrences using the original scanner's event references and scalar intervals.
It leaves the source and argument objects untouched. For example:

```text
note("set(counter,1)"); set(counter,2); set(counter,1)
# selected original occurrences: set(counter,2), then set(counter,1)
# the quoted first twin remains data
```

A quote opener remains eligible as the start of a real literal receiver:

```text
' 雪 '.trim()
# selected original occurrence: the entire literal-receiver expression
```

Host quote forms, escaped payloads and helper patterns use the existing lexical
contracts. Numeric slash calls keep their existing interpretation. Missing,
foreign or copied event origins grant no inferred source authority; malformed
matching-source intervals fail explicitly. Selection preserves producer order
and the caller's error state.

The compiler's EmitContext callback now uses this selector before Diagnostics
collects helper events. The ordinary scanner API still returns all syntactic
observations. Compiler selection uses actual producer origins and preserves the
original event and argument objects, family order, dependencies and errors.

For example, these Perl lifecycle actions preserve the quoted payload and lower
their real enclosing helpers on native and independently emitted routes:

```spec
Top:: I { return("set(counter, 2)") }
# result: "set(counter, 2)"
```

```spec
Top:: I { return(cat("set(counter, 2)","; if(true); return(inner)")) }
# result: "set(counter, 2); if(true); return(inner)"
```

```spec
Top:: I { return(matches("if(true)", /if\(true\)/)) }
# result: 1
```

Independent corrected committed recurrence verifies the bounded membership
fixtures and callable signatures.
Callable signature delimiters now retain their existing lexical ownership in
the compiler selector. A final parameter named `y`, `tr`, `s`, `q`, `qq`, `qx`,
`qr` or `m` cannot turn the closing signature pipe into a host quote opener.
The same rule applies to fixed and rest parameters; genuine quoted payloads
still keep their own delimiters and data interiors. For example:

```spec
Top:: I { cb={|x,y| return(x) }; return(cb("ok","unused")) }
# result: "ok"
```

The original typed signature, inert body and real return origins are preserved
on native and independently emitted routes. This corrects the undefined `cb`
failure caused by the private membership range scan. The earlier
statement-splitter signature repair still holds. The compiler selector also
requests that exact delimiter ownership in its helper-pattern role query.
Grouped helper patterns inside callable bodies therefore retain their data
interiors, including dot/comma punctuation that otherwise resembles a numeric
slash call. The ordinary scanner and default operand query retain their existing
policy. For example:

```spec
Top:: I { cb={|x,y| return(matches("setcounter,1,x", /(set(counter,1)).*x/)) }; return(cb("ok","unused")) }
# result: 1
```

The regex's `set(counter,1)` is data. Its primitive event is excluded from
compiler membership and the helper/canonical metadata event lists; genuine
assignments and returns retain their source authority and order. A correct
return value alone would not reveal an extra metadata event. Compiler membership
acceptance independently recurs the original membership, signature and grouped-pattern
oracles from committed inputs without overlays. Exact staged canonical proof is
also required before closure. This acceptance does not close exact selected-occurrence replacement, source
comments or compiler-marker diagnostic origin. Mixed equal literal/executable
spellings still need the replacement repair. The original membership population
covers 36 authored sources and five authority/error guards; the subsequent
signature and grouped-pattern populations cover 27 and 72 authored rows,
respectively. These scanner cases do not admit
new executable syntax or establish another backend's behavior.

Selection and replacement have separate source obligations. For primary canonical
statements, Perl now carries the selected original location through earlier edits.
The quoted-first order preserves its literal while executing the real assignment:

```spec
Top:: I { quoted='out=matches("x", /x/)'; out=matches("x", /x/); return([quoted,out]) }
# result: the unchanged quoted String and 1, as in the reverse-order example below
```

The reverse order preserves the literal and executes the actual assignment:

```spec
Top:: I { out=matches("x", /x/); quoted='out=matches("x", /x/)'; return([quoted,out]) }
# result: ["out=matches(\"x\", /x/)", 1]
```

The typed AST and selected scanner origin distinguish the real occurrence from
its quoted twin. Primary replacement translates that original interval through
the current rewritten frame. Generated helper text contributes no original
coordinates. Focused native and fresh emitted checks cover both orders, repeated
assignments, Unicode marker text and once-only value-block evaluation. Producer-
bound mapping for executable text retained by an enclosing rewrite remains separate.

Perl retains selected original coordinates in a private rewrite invocation through
the helper and canonical event copies. Raw fallback statements and synthesized
value drops receive coordinates only from the canonical splitter's actual returned
array and unchanged entry frames. Copied arrays, foreign source and transformed
entries cannot borrow those coordinates. This channel adds no public event fields
and supplies the primary replacement map. Canonical matching also checks a known
helper origin against the actual statement frame: an outer default or endswitch
cannot borrow the origin of an earlier nested marker with the same spelling.
Opaque/custom callbacks retain their existing behavior without borrowing missing
authority from a matching frame.

An interval-only replacement candidate was rejected before landing. Its quoted-first
cases preserved the literal, but treating every enclosing replacement as consumption
also discarded nested executable helpers that the existing lowerer intentionally
leaves for later canonical residual events. For example:

```text
if(is_nonempty(trim(capture_slice()))); push(items, trim(capture_slice())); endif()
```

The outer conditional and push become Perl expressions while retaining executable
`capture_slice()` calls. Those real calls still require their later helper lowering.
The rejected candidate marked their original intervals missing and left unresolved
host calls in the generated handler. The current primary map preserves that
accepted nested capture case by retaining the existing residual continuation path.
Full residual mapping must preserve explicit
producer-bound authority for those nested continuations while denying generated or
quoted equal spellings and already consumed duplicate events. It must retain
canonical family order and callback behavior; an unrestricted generated-text search
or an overlap waiver cannot provide that distinction.

The private construction foundation now supports explicit generated, copied-source
and consumed-source pieces. A packet belongs to the actual callback, event and
source invocation that produced it; copied objects and equal scalar output cannot
transfer that authority. Ordinary callback results, argument references, scalar
context and exceptions retain their existing behavior. For example, generating
the text `capture_slice()` gives it no original source coordinates, while an
explicit copy records its selected original character interval. Duplicate copies
remain separate fragments so later translation can reject ambiguous continuations.
Full residual producer integration and translation remain subsequent work. The
standalone foundation supplies authority interfaces; the bounded primary map
described above is a separate consumer.

Regenerate standalone Perl modules from authored specs to install these compiler
fixes. Public descriptor fields and the generated format remain unchanged. The
bounded repair has focused proof; full regression and canonical admission remain
required.

Input authority and output authority have separate boundaries. The standalone
AST constructor collector now retains the callback's actual returned root and
reachable constructed nodes. Copying public source fields does not copy their
private identity; replacing an equal child or changing a descendant also declines
the retained description. Nested and exceptional captures restore the enclosing
scope. These descriptions grant no original-source coordinates by themselves.
Native parser-input frames now retain original root trims and the CSV producer's
actual argument boundaries for ordinary calls and array literals, including omitted
empty slots. They use character offsets in the actual parser input independently
of the public `base_start`. For `cat("a", "a")` parsed with `base_start => 23`:

| Node | Public AST interval | Native input interval |
| --- | --- | --- |
| Root call | `[23, 36)` | `[0, 13)` |
| First string | `[27, 30)` | `[4, 7)` |
| Second string | `[32, 35)` | `[9, 12)` |

MethodExpr input captures likewise retain the actual callback return and original
argument array within a private scope. For ` cat("a", "a") `, its argument frames
are `[5, 8)` and `[10, 13)` in that original input. Copying a capture or array cannot
select those frames. A changed value loses its own frame; changing the array shape
or method/source fields declines the capture. Returned frame descriptions are
detached. Direct captures preserve callback scalar aliases, while the earlier
frame wrappers retain their existing copied-argument behavior. Nested successes
and exceptions restore the enclosing scope. These input descriptions still require
the selected compiler event before they can authorize original-source copying.

The native frames follow actual returned CSV occurrences, so equal arguments keep
separate positions. Unsupported descendant split paths conservatively decline
frames. A private event-input layer now joins these descriptions to the actual
selected compiler event within its original source invocation. It retains the
actual parser capture, callback, returned construction or argument array, and
parent input grant. Its opaque grant selects that original occurrence; returned
coordinate descriptions are detached and cannot transfer authority.

For example, suppose the original action begins with `λ😀` followed by CRLF,
then the selected event is `cat("a", "a")`. The prefix occupies four Unicode
character positions, including both CR and LF. The private join produces:

| Selected input | Native parser interval | Original action interval |
| --- | --- | --- |
| Root call | `[0, 13)` | `[4, 17)` |
| First string | `[4, 7)` | `[8, 11)` |
| Second string | `[9, 12)` | `[13, 16)` |

Changing the public AST `base_start`, or deliberately collapsing its public
text-search offsets, does not change these original intervals. A nested capture
rebases through its actual parent grant and its own native input offsets. This
also supports retained CSV occurrences with omitted empty slots. An empty input
keeps its ordered zero-width interval after the original leading whitespace.

The grant is validated again whenever it is used. Copying an AST, capture,
argument array or grant description cannot borrow it. Another actual event cannot
borrow the capture even when it has equal text and coordinates. Changing the AST
tree invalidates its dependent grants; changing one MethodExpr argument invalidates
that occurrence while an unchanged neighbor keeps its own frame. Nested equal-source
invocations have distinct identities, and finished scopes leave no global cache.
Opaque AST callback returns keep the native collector's immediate release behavior.

Input copying and consumption remain separate operations. Copying the first string
twice records two copies of `[8, 11)`; it does not select the second equal string.
Generating `"a"` records generated text with no original interval. Transforming the
first string to `"A"` also records generated text. Consuming the first input records
only `[8, 11)`, leaving the second occurrence available. Invalid, stale or foreign
grants preserve ordinary builder text as generated and consume no original source.
Later output composition and interval translation must still adjudicate duplicated
copies and executable continuations.

Nested input grants retain the whole parent chain. For example, in
`set(counter, cat(trim("λ😀"), cat("λ😀", "λ😀")))`, an AST capture can select the
outer `cat`, a MethodExpr capture can select its inner `cat` argument, a CSV
capture can retain that whole argument, and a fresh AST capture can select each
inner string. These joins keep the two equal inner strings distinct. Repeating
the whole `set` expression produces another pair of original occurrences; a
quoted copy of the expression contributes no executable helper event.

Independent input acceptance exercises that chain through actual compiler events.
Changing an intermediate argument or CSV shape invalidates dependent grants even
after selection. An unchanged neighboring branch remains valid. A failed nested
scope restores the enclosing chain, and scope exit removes its authority.

This input composition is verified before production factory and output
integration. By itself it grants no replacement authority; the primary map above
is separate. Complete private Phase0 and residual mapped/canonical admission remain.

Private dependency calls preserve native context while isolating publication.
The standalone framework now lets a factory register its actual callback in the
current source and producer scope, returning that same reference. A fresh scope
cannot borrow registrations; finished scopes release their references. Two
factory invocations can return the same actual callback, so invocation count or a
public name cannot establish distinct identities.

Each injected call receives a separate boundary. For example, an opaque callback
can call a producer and return the equal literal `same`. The ordinary result stays
`same`, while its enclosing callback receives no nested publication. The boundary
preserves caller aliases, one invocation, successful error effects and fatal
exception identity:

| Native call context | Ordinary result | Private publication behavior |
| --- | --- | --- |
| Scalar | The actual scalar, reference or undefined result | Separate capture; only an actually registered callback can publish its own scalar-string packet |
| List | The actual returned list | Isolated call with publication disabled |
| Void | The original effects | Isolated call with publication disabled |

A known child captured explicitly retains its own packet. Returning that child's
text does not transfer the packet to its parent; later output builders must
compose the actual retained child capture. Public dependency maps and callback
fields stay unchanged. The framework is verified independently. Current factory integration is
described below; pipeline invocation scopes have their own section below, while output composition and complete private admission remain separate.

EmitContext now selects definition-owned callback references for contract defaults.
It snapshots the actual native facade references when the module loads. Replacing
`_lower_method_value_expr` under the same public name leaves the replacement
opaque; retaining the original actual reference still selects the native facade.
Copying a contract description with that public name cannot select another callback.
Selection returns the exact original callback and keeps require-only consumers
lazy: it does not load the private emission channel or Trace.

The facade's resolved default factory and owner each receive their own call
boundary. An opaque owner or factory that emits `same` and returns that equal
text cannot donate publication to the facade. Native scalar/list/void behavior,
return and exception identities, once-only effects and the actual factory map
remain unchanged. The existing bridge copies scalar arguments before dispatch,
shares referenced objects, and restores the caller's successful error state;
private isolation preserves those existing rules. Contract construction is
described below; pipeline invocation scopes have their own section below, while output composition and complete private admission remain separate.

Contracts now isolate injected callbacks through private bindings.
Their public default maps and returned callback fields keep the actual original
references. Private required, optional dropped-value and bare-type bindings
retain and invoke the actual callback with the original argument aliases and
scalar/list/void context. They stay lazy when the emission channel is absent.
Only the built-in EmitContext target can select native defaults, and each actual
reference must also match its retained native definition. A custom target cannot
register defaults merely by aliasing those native references; replacing a native
public name with another callback also leaves that replacement opaque.

For example, an opaque `input_slice(0, 1)` dependency can invoke a producer and
return the equal literal `same`. The contract still returns `same`, with the same
native effect order and scalar call, while its enclosing capture receives no
nested publication. The optional dropped-value fallback and both bare child-call
push paths follow the same rule. Private bindings release retained callbacks
when they are released. Actual lower construction registration is described below; other dependency
owners and pipeline scope activation remain later integration steps.

Built-in lower callbacks now register at their own construction sites.
Each local contract constructor registers the actual callbacks in its own literal
array and returns that same array, its hashes and its callback references. The
staged parse-job and progressive span-dispatch constructors register their own
callbacks too. Catalogue assembly keeps the existing family order.

A substituted factory can return a contract with the same name and an opaque
callback that emits and returns `opaque_literal`. Its ordinary result stays the
same; catalogue assembly does not register it. Copying the metadata cannot borrow
another constructor's authority. A retained callback already selected in the
current scope still has its own actual identity.

Constructor registration lasts only within the actual source and producer scope.
Nested equal-source and producer scopes cannot borrow it; leaving the nested
scope restores the enclosing selection. The producer scope retains its actual
callbacks while eligible and releases those references at exit. Cold construction
does not load the private emission channel or Trace. Registration selects a
callback; later output builders must still publish and explicitly compose actual
packets. Pipeline invocation scopes are described below; output composition and complete private admission remain separate.

MethodLowering defaults now select their actual native callback references.
The built-in EmitContext target returns its original dependency map and callback
fields. A separate definition-owned catalogue compares each actual callback with
the reference retained when EmitContext loaded. Replacing `_trim_action_ir_value`
under the same public name keeps the replacement in the public map and leaves it
opaque. Retaining the original callback still selects that actual native reference
in the current scope. A custom target that aliases native callbacks keeps those
references but cannot register them through the default factory.

For example, a same-name replacement can emit and return the literal `same`.
Its ordinary value survives; equal text supplies no selected emission packet.
Native-reference selection is scoped to the actual source and producer invocation,
so nested equal-source or producer scopes cannot borrow the enclosing selection.
Cold default construction loads neither the private emission channel nor Trace.
MethodLowering required trim bindings are described below. The later selected-dispatch
closeout covers all seventeen original ingress sites; FlowExpr required bindings
follow below. Static calls, pipeline scopes and explicit output composition retain
their separate owners.
Default selection alone makes no claim that a helper has published a packet.

MethodLowering now isolates trim dependencies in three small value helpers.
Direct shape inference, method-tag normalization and inline switch-case label
normalization retain the actual injected callback through a private lexical
binding. Public dependency maps keep their original callback references. The
binding forwards native scalar/list/void context, argument aliases, ordinary
values, once-only effects and error identities; it stays lazy when the private
emission channel is absent. Existing top-level argument copies stay intact.

For example, an opaque trim callback may publish the generated literal `"tag"`
and return the ordinary atom `tag`. Tag normalization still returns `"tag"`;
the enclosing callback receives no donated publication. Inline switch-case
normalization retains its existing two trim calls for that bare atom. Direct
shape inference still delegates accepted shape values to the method/value owner.
A known child's explicit capture can retain its own packet, while its enclosing
callback receives only the ordinary value. Later sections describe the other bounded
required/optional MethodLowering integrations and the seventeen-site closeout.
Complete helper admission, other owners and pipeline/output composition remain
separate steps. This private boundary changes no authored DSL form.

MethodLowering also isolates assignment and declaration inference dependencies.
The private required-callback boundaries cover assignment container inference,
value binding and the retained typed-declaration helper. Their dependency maps
still expose the actual callbacks. A parser may return a shared argument array;
normalization receives that same array and its native mutations remain visible.
Scalar inputs retain the helpers' existing local-copy behavior. Ordinary string,
reference and undefined returns, callback counts and error identities stay intact.

For example, the historical container-inference fixture supplies a retired
aggregate selector to the retained helper and observes the internal `array`
classification. This controlled fixture does not describe current authored syntax.
An injected parser or argument normalizer may publish that same text while it
runs, but the enclosing inference capture cannot inherit its packet. A known
callback receives its own identity boundary; selecting a private wrapper in its
place would incorrectly hide that identity. Value binding likewise preserves
its actual assignment-source result, including a returned reference. The retained
typed-declaration helper keeps its existing split, parse and initializer calls;
this private integration adds no authored declaration syntax. Required missing
or non-CODE dependencies retain their original diagnostics. Inline/block and
other required families, optional/direct calls and pipeline composition remain
separate steps.

Inline if and switch dependencies now use their own private capture boundaries.
The two caller bodies retain their actual parser and argument-normalizer callbacks;
inline `if` also retains the actual condition lowerer. Public dependency maps keep
those references. Required calls preserve native scalar context, callback counts,
ordinary values and error identities. Parser-returned argument arrays remain shared:
normalization sees the actual arrays and preserves their native mutation effects.
The existing scalar argument behavior also remains intact: inline `if` parses a
local branch-scalar copy, while `switch` passes its shared branch scalar.

For example, the existing value forms remain:

```text
return(if(flag, "yes", elseif(other, "other"), else("no")))
return(switch(kind, case(word, "word"), default("other")))
```

An injected branch parser or normalizer may publish text equal to the enclosing
Perl expression while it runs. The caller still returns its ordinary expression;
its parent capture receives no donated packet. Selecting a known actual callback
preserves its identity in its own boundary. Private wrappers cannot substitute for
that identity. This integration changes neither branch selection nor authored
syntax. Branch payload/case/truthiness helpers, block-value dependencies and later
pipeline composition keep their separate responsibilities.

Block component and side-effect dependencies now have separate private captures.
These two required resolvers retain the actual callbacks in their public maps.
The component owner invokes trim, primitive-literal and direct-access lowerers;
the side-effect owner invokes trim, method parsing and argument normalization.
The component's flow callback remains an eagerly validated requirement that this
body never invokes. Validation and invocation are separate contract obligations.

An undefined primitive-literal result still permits direct-access fallback, and
an undefined direct-access result can still reach method-value fallback. An
unrecognized side-effect parse can likewise fall back to component lowering.
A returned reference stays the same reference. These native outcomes remain
intact alongside scalar contexts, copied top-level inputs, callback counts and
error identities. Argument normalization keeps the actual parser-returned array
and its shared mutation effects.

For example, an injected primitive lowerer can return no literal while the next
lowerer supplies the ordinary value expression. Publishing equal text inside
that child does not donate a packet to the enclosing component. A selected known
child retains its own callback identity; its wrapper cannot replace that identity.
Required missing/non-CODE diagnostics remain in force, including the validation-only
flow callback. AST routing and secondary helper behavior are unchanged. Block-value
dependencies and later pipeline composition remain separate steps.

Local-return required callbacks now have separate private capture boundaries.
The parser and argument normalizer retain their actual public callback references.
Normalization receives the parser's shared argument array and both original count
arguments. Existing scalar copies, once-only effects, scalar context and error
identities remain intact. Undefined parses and non-return methods stop before
normalization; missing parser arguments still supply an empty array.

For example, an injected normalizer can publish `VALUE` while returning its actual
argument array. The local-return owner can produce the ordinary payload expression
`VALUE`, but its enclosing capture cannot inherit that child's packet. A selected
actual callback keeps its own identity boundary. After payload lowering, undefined
or empty output is rejected, `0` stays valid, and a leading hash-shaped expression
receives its existing unary `+` prefix. Required missing/non-CODE diagnostics remain
exact. The payload helper, block-value AST routing/fallback and later pipeline
composition keep their separate responsibilities.

Block-value required callbacks now have separate private capture boundaries.
The resolver validates trim, statement splitting, method parsing and argument
normalization. This caller directly invokes the first three; normalization is
validated here and belongs to other helper calls. Public dependency maps retain
the actual callbacks. Scalar context, native invocation counts, scalar copies,
error effects and fatal object identities stay intact. Trimming a raw statement
still receives the actual slot in the array returned by statement splitting,
so its existing mutation effects reach that array.

AST-first dispatch retains its original dependency map for parsing, then copies
the map and adds the bridge guard for AST lowering. A defined, nonempty result
returns immediately, including `0` and an actual reference result. Undefined or
empty AST output falls back to the existing brace-block path. The required
callback captures preserve this order and the guard without changing AST or
secondary-helper semantics.

For example, a statement splitter may publish `do { VALUE }` while returning
its actual statement array. When the block owner also returns the ordinary
expression `do { VALUE }`, its enclosing capture cannot inherit the splitter's
packet. A selected known child keeps its actual identity in its own capture.
This boundary also applies to repeated trim calls; it preserves their native
effects. Required missing/non-CODE diagnostics remain exact, including the
locally uninvoked normalizer.

Existing block-local returns keep their control flow. With explicit helper
results, a nonfinal return sets the generated done flag and skips later side
effects; an ordinary final return follows earlier side effects. These capture
boundaries add no block syntax or return semantics. Complete AST/helper behavior,
other required owners and later pipeline composition retain their separate
verification responsibilities.

Guarded hash-index key callbacks now have private capture boundaries.
The scalar-held hash-index assignment owner keeps its existing validation order:
a nonmatching AST node or invalid target name stops before dependency lookup.
A valid node requires the key-lowering callback before extracting key/value
source. When the source helper has no nonempty expression, the existing node
source fallback remains available. Missing/non-CODE callback diagnostics stay
exact.

The actual key callback receives a local copy of the selected key-source scalar.
Mutating that argument retains its native local effect without changing the AST
node's source field. Public dependency maps keep the actual callback reference;
scalar context, once-only effects, ordinary values and error identities remain
intact. A child may publish `VALUE` while returning its ordinary lowered key.
Even when the enclosing assignment lowerer also produces `VALUE`, its capture
cannot inherit that child's packet. Selecting a known child retains that actual
callback's own identity boundary.

Source extraction, mutation-value lowering and final binding assembly retain
their existing responsibilities. Bounded caller controls preserve source fallback,
undefined/empty rejection and zero/reference handoff without admitting complete
secondary helpers or new AST grammar. Other guarded AST owners and pipeline
composition remain separate verification steps; this adds no assignment syntax.

AST call-statement required callbacks now have private capture boundaries.
The existing statement owner retains six callback roles. Normalization and trim
are validated eagerly after the AST call/method/argument guards. The additional
requirements retain their branch order:

| Statement path | Additional required callbacks and timing |
| --- | --- |
| `return(...)` | Trim is already validated; tagged returns trim the label and may trim payload fallbacks. |
| `return_undef()` | Normalization receives the actual argument array and the existing zero-argument count contract. |
| `set(...)` | Normalization keeps its two-argument count contract; assignment lowering retains its existing separate responsibility. |
| `set_key(...)` | Hash-symbol extraction and key lowering are required only after successful three-argument normalization. |
| `push(...)` | Array-symbol extraction is required before the arity guard; primitive lowering is required after arity and scoped-target guards. |

For example, an invalid `push` arity still diagnoses a missing array extractor,
while it never requires the primitive lowerer. Rejected `set_key` normalization
never requires the hash/key callbacks. Capturing dependencies preserves these
existing outcomes and exact missing/non-CODE diagnostics.

Normalizer calls keep the actual source-helper argument array. Trim calls keep
its scalar-slot aliases; a scoped push first trims that original array and then
uses the existing copied effective-argument array. Hash/key/array/primitive calls
receive the owner's local scalar copies. Tagged-return payload helpers retain
the original array-slice aliases. These distinctions preserve native mutation,
call order, scalar context, public callback references and error identities.
Each required child gets its own capture: publishing text equal to the final
statement cannot donate a packet to the enclosing statement lowerer. Selecting
a known child preserves that actual callback's identity. Explicit secondary
helper controls verify the bounded caller paths; complete helpers, AST grammar,
optional assignment callbacks and pipeline composition retain separate owners.
This introduces no statement syntax or new helper semantics.

AST array-end symbol extraction now has a private capture boundary.
The existing `push_back`, `push_front`, `pop_back` and `pop_front` statement
owner still checks the fluent node, single method call and method name first.
Push requires one argument and pop requires none; invalid arity reaches the
existing unsupported-helper result before a missing dependency is diagnosed.
A valid arity requires the actual array-symbol extractor before reading the
receiver source, with the same missing/non-CODE diagnostic.

The extractor receives the owner's local receiver scalar copy. If a custom
extractor changes `items` to `items!`, the AST source field stays unchanged,
while later binding lookup sees `items!`. If that callback returns undefined,
the changed spelling no longer permits the bare-name fallback. An undefined
result without that mutation still falls back from `items` to the same named
target. Private capture preserves these native outcomes rather than normalizing
the callback's effects away.

Each extractor call has its own capture. An opaque callback may publish and
return text equal to the final statement without transferring its packet to
the enclosing lowerer; selecting a known child retains that actual callback's
identity. Public dependency maps, scalar context, fatal objects, host
push/unshift/pop/shift fallback text and direct receiver-guard results stay
unchanged. Controlled secondary helpers verify the bounded owner paths;
complete helper/AST grammar, other callback owners and pipeline composition
remain separately owned. The public array mutation contract still yields an
independent updated array and discards the removed element for pop operations.

The legacy array-end parser separately requires trim, method parsing and
array-symbol extraction before trimming or checking the input. It selects all
three actual callbacks eagerly, so replacing the parser or extractor entry from
trim leaves that invocation's selected callbacks intact. Each required callback
has its own private emission capture. Opaque children cannot donate publication
to an enclosing caller; known children retain their actual callback identity.
The parser's ordinary return remains a structured result containing target,
method, receiver and payload; private capture preserves those returned objects.

Trim keeps the splitter's actual substring arguments. A controlled trim that
returns incoming text and appends `!` shifts `push_back(value)` to
`.push_back(value)`, which the injected parser declines. The extractor receives
the local receiver slot: changing `items` to `items!` changes the result's
receiver, while an extracted target of `items` remains separate. Returning
undefined without mutation keeps the bare-name fallback; mutation can remove
that fallback.

The final push-payload trim receives the actual first element of the parser's
returned argument array. Returning `value` and appending `!` through that slot
leaves the result payload `value` while the returned argument array holds
`value!`. Push requires one argument, pop none; empty payloads are declined and
nonempty `0` is retained. These injection controls describe native compiler
callback boundaries. Method grammar remains delegated to the supplied parser;
they add no authored-language syntax. Public mutation behavior still returns
an independent updated array, with pop discarding the removed element.

The legacy hash-index parser and statement lowerer give each required callback
its own private emission capture. The parser requires trim before checking its
input. The lowerer requires key lowering, then trim, before input guards or AST
dispatch. Missing or non-CODE callbacks keep their existing diagnostics. A
callback publishing the same text as the final statement cannot donate that
publication to the enclosing lowerer; known callbacks keep their actual identity.

Selection follows the existing invocation boundaries. The parser keeps its
selected trim callback for input, RHS and key trimming, even if trim replaces
its entry in the public dependency map. The lowerer similarly keeps the key
callback selected before its first trim. Its later legacy parser invocation
acquires trim afresh, so that nested invocation can see a replacement. The
public map retains the actual supplied callback references.

For example, the lowerer trims `meta[key] = value` before AST dispatch. A custom
trim returning the incoming text while appending `!` to its argument changes
the lowerer's local input to `meta[key] = value!`. AST dispatch receives the
returned text, while legacy fallback reparses the changed local input. The
caller's original source scalar stays unchanged. This distinction preserves
native callback effects; private capture does not normalize them away.

The parser trims RHS before key and calls both trims before rejecting an empty
or undefined result. Nonempty `0` remains valid. RHS trim receives Perl's regex
capture argument: assigning through it raises the native read-only-value error
even though `SvREADONLY` reports zero. Key lowering instead receives the actual
key slot of the parser's returned hash. Appending `!` there changes that hash's
key while an earlier returned lowered key still supplies the statement. Payload
lowering likewise receives the parsed value slot.

AST hash assignment retains first refusal, followed by a fresh parse for nested
assignment. A nonempty AST result, including `0` or a reference, returns directly.
Only undefined or empty results reach legacy parsing. Explicit AST, payload and
assembly controls verify these owner boundaries; complete secondary helpers and
AST grammar retain their own verification. Public `meta[key] = value` still uses
the existing typed nested-write path. These captures add no assignment syntax or
public mutation semantics.

AST assignment key lowering now has a private capture boundary.
The assignment owner uses its required key callback only on the hash-index
fallback. It first checks the node and expected kind, validates the target name,
and tries the existing scalar-held assignment helper. A nonempty helper result,
including `0`, bypasses the callback. Otherwise it extracts both key and value
sources and rejects undefined or empty sources before requiring the key callback.
Scalar assignment, array append and delegated nested-access branches do not
validate this unreachable dependency. Missing/non-CODE diagnostics remain exact
when the fallback actually reaches it.

The callback receives a local key-source scalar copy. For example, changing
`key` to `key!` inside that callback leaves the AST key source unchanged; its
ordinary returned key still supplies the hash-write text. Undefined or empty
returned keys stop before payload lowering, while `0` remains valid. Public
dependency maps keep the actual callback, scalar context and fatal objects.
An opaque child publishing `VALUE` cannot donate its packet when the enclosing
guard also returns `VALUE`; selecting a known child uses its actual identity.

The existing guard first rejects an empty inner expression. An untracked target
returns the inner expression directly. A tracked target needs an original span
and receives a new target-only span: target `meta` at original start `17` produces
`{start => 17, end => 21}`, leaving the original span untouched. The guard's
undefined, empty, zero or reference result returns directly. Existing variable
source selection still prefers a nonempty function-scalar read and otherwise
falls back to the AST source. Explicit secondary-helper controls verify these
owner paths; complete helpers, AST grammar, other callback owners and later
pipeline composition retain separate admission. This adds no assignment syntax
or public mutation semantics.

Main method/value required callbacks now have separate private capture boundaries.
The resolver validates its eager callbacks before checking whether the input is
undefined or empty. This includes the locally unused scalar-container inference
binding: a missing callback still produces its existing diagnostic even when no
expression will be lowered. The initializer callback remains lazy. For example,
a synthetic array-set AST targeting `meta` needs it after the target and shape
checks, whereas an early primitive result or a mismatched aggregate shape does
not reach it.
These are compiler dependency contracts; they introduce no authored syntax.

The local AST hash-assignment adapter re-acquires the key callback after its
source and scalar-held fallback checks. Replacing that callback in the public
dependency map after eager acquisition therefore affects this AST path. The
legacy `has_key` path keeps its earlier selected callback. Each acquisition
preserves that existing selection rule and validates the actual selected CODE
reference. The public map retains the caller's callbacks.

Aliases depend on the actual adapter. Argument normalization receives the parser's
returned array, so mutating that array remains visible to its caller. Trim can
receive a parser argument slot, a split statement slot or an array-constructor
CSV slot directly. In contrast, shape-member lowering copies a CSV element
before trimming it: changing that local scalar leaves the returned CSV array
unchanged. Array/hash symbol adapters also keep their existing local receiver
copies. A declaration initializer receives a read-only container-kind literal
(`array` or `hash`) and a writable local source copy. Mutating the latter leaves
the AST source field unchanged. The final array-pipeline callback receives the
actual source-span reference.

Callback capture preserves scalar context, call order, successful error effects,
fatal exception objects, undefined/empty/zero results and these alias distinctions.
For example, primitive lowering accepts a defined empty result, while the AST
key and initializer paths reject empty results and accept `0`. A child may
publish text equal to the enclosing result without donating its packet to that
parent. Selecting a known child uses the actual callback's identity. Explicit
secondary-helper controls verify these bounded owner paths; complete helper and
AST language behavior, optional/direct callbacks, output composition and mapped
replacement retain separate admission.

Bare-source and mutation-slot required callbacks now have separate private capture boundaries.
The bare-source owner requires trim; the mutation-slot owner requires trim and
primitive-literal lowering. Both validate those callbacks before rejecting an
undefined input. Each callback receives the existing local source scalar copy,
so changing that argument leaves the caller's original source unchanged. Public
dependency maps keep the actual callbacks, and scalar context, successful error
effects and fatal exception objects retain their native behavior.

Bare-source classification still rejects reserved literals and engine locals.
For an ordinary name such as `items`, remembered array kind produces `[@items]`,
hash kind produces `{%items}`, and other or unknown kind produces `$items` in
the Perl backend. The optional kind callback receives the existing local name
slot. A retired `:items` spelling still reaches its migration diagnostic.

Mutation values try bare-source lowering before primitive lowering. A nonempty
bare result, including `0`, returns immediately; a defined primitive result,
including an empty string, also returns immediately. An unclaimed identifier
stops before flow and method fallback. A trimmed numeric string `0` continues
through those fallbacks if the controlled earlier lowerers return undefined.
Method fallback rejects empty results, accepts `0`, and otherwise keeps the
current trimmed source. A legacy flow callback's source mutation remains visible
to that fallback.

The legacy optional flow branch now isolates its actual package callback in a
separate private capture. It selects an existing CODE reference from the package
variable, preserving that reference and the public dependency map's same-named
entry. The map entry does not select this branch. For example, the public Toolbox
call `call_spec_handler_subst('Top', 'items += and(true,false)')` normally lowers
the logical expression through `RuntimeLogical`. A localized package callback
returning `FLOW_OVERRIDE` is called once, in scalar context, with the normalized
argument `and(true, false)` and supplies that mutation value.

The callback receives the actual trimmed-value slot. If it changes that slot
from `and(true,false)` to `and(true,false)!` and returns undefined, method fallback
sees the changed text; an empty or undefined method result leaves that changed
source as the final fallback. Returning `0` or a reference still succeeds. Flow
results are compared with the slot's current value: returning the original text
after changing the slot is accepted, while returning the changed text proceeds
to method fallback. These examples explain internal callback behavior, without
adding DSL syntax. Replacing the package callback during a call affects the next
call, and surrounding Perl localization still restores the prior package value.

Both opaque and known callbacks have their own capture, so equal returned text
cannot transfer a child's publication to its parent. Known eligibility uses the
actual selected callback's identity. Scalar context, argument aliases, successful
error effects and fatal exception objects survive, and loading MethodLowering
alone keeps SourceEmissions lazy. Explicit bare-source, primitive, method and
migration controls bound this proof; complete helper and language behavior retain
separate admission.

Inline required trim in `_lower_dropped_value_statement` now has its own private
capture. Undefined input returns before dependency lookup. Defined input still
requires a CODE callback with the same missing-dependency diagnostic. The native
map expression reads the callback once for its CODE check and again for selection;
the selected reference is validated and retained. Tied-map behavior and callback
replacement keep that order and actual identity.

Trim receives the existing local input scalar in scalar context. Mutating it leaves
the caller scalar unchanged; an object input keeps its actual object reference.
The returned trim slot is separate from that input slot and is shared with the
later AST and method helpers. Empty or undefined trim stops immediately. A raw or
non-hash AST stops before method lowering; an unknown helper retains its existing
diagnostic. A lowered `0` is retained, a hash expression receives its existing `+`
prefix, and receiver mutation uses its existing discard temporary. Final equality
uses the returned slot after method effects. These are internal callback contracts,
with controlled secondary helpers rather than new DSL spellings.

Opaque and known trim callbacks cannot donate publication to the parent. Known
eligibility uses the selected callback itself. The original controlled diagnosis
is retained, and the same regression changes three isolation failures to success
while preserving295 native controls. Successful error effects, actual fatal objects,
public map references and lazy loading remain native.

Three small optional kind callers now isolate their selected callback:
`_infer_assignment_source_container_kind`, `_uniform_binding_target_symbol`, and
`_codeblock_variable_call_candidate`. Inference selects the optional role before
trim; recursive inference selects again. A plain binding target returns before
kind lookup. Codeblock candidates first consult a function's own scalar-name
inventory, which is authoritative even when empty, then its codeblock parameter
kinds. Those early decisions cannot borrow callable names from a surrounding rule.

The native CODE check and subsequent selection still perform two map reads.
A tied map can supply different values for them. An actual selected CODE retains
its own identity; a symbolic name or blessed CODE keeps its native caller-local
dispatch through an opaque private capture. Resolving a name never grants known
producer status. Invalid second selections keep their native errors. Callback
replacement affects the next selection, while public map references stay intact.

Inference passes its actual read-only match argument; target and candidate helpers
pass their writable local arguments. A string-overloaded candidate-name object
keeps its actual reference, including caller-visible object mutation. Returned
objects, scalar context, once-only effects, error state, fatal objects and cold
loading remain native. Neither actual CODE callbacks nor symbolic delegation can
donate a parent publication.

### Current-container target recognition

The private target helper recognizes each wrapped target against the container
argument of that invocation. Its interpolated regex no longer uses `/o`, which
incorrectly cached the first container in a Perl process. The illustrative labels
`bag` and `record` below are literal strings passed directly to this private
helper; they are not authored DSL container types. When kind reports `scalar`,
both orders now recognize both targets:

| Fresh-process call order | First result | Second result |
|---|---|---|
| `bag(item)` with container `bag`, then `record(item)` with container `record` | `item` | `item` |
| `record(item)` with container `record`, then `bag(item)` with container `bag` | `item` | `item` |

A mismatched target, such as `bag(item)` with current container `record`, declines
before kind lookup even after an earlier bag call. An empty current container
also declines `bag(item)`. Container text remains literal: `bag.(item)` matches
container `bag.`, while `bagX(item)` does not. This preserves the existing
private literal-matching contract without adding a container whitelist. A bare
`item` returns directly without kind lookup; matching wrapped targets still require
kind `scalar` and retain callback identity, arguments, effects and fatal objects.

These examples describe internal helper calls. Public `.spec` authors use bare
typed bindings: `push(item, "x")` and `set_key(item, "key", "x")`. Removed one-name
array/hash selectors remain rejected with `aggregate_selector_removed`. Actual
Toolbox lowering and the neutral supported binding fixture, executed live and
from independently loaded emitted source, produce identical observations and
emitted bytes after either container warm-up. The repair establishes no new
authored syntax or authored-language failure.

### Main method kind callbacks

The main method-value helper has two distinct injected kind selections. Its outer
selection occurs before trim. The local kind helper first checks whether a name
is a registered scalar-valued function, then invokes that earlier selection.
Its inner AST assignment selects again when deciding the target's sigil. A trim
callback that replaces the map entry therefore affects the inner selection while
the outer selection retains its original reference.

For example, if the map initially contains callback A and trim installs callback
B, an outer array-name decision calls A; the inner array/hash assignment decision
calls B. A registered scalar-function name can bypass A in the outer helper,
while the inner assignment keeps its separate kind decision. These are private
lowering examples, not additional authored DSL forms.

Each injected invocation has its own emission boundary. An actual registered
CODE reference keeps its eligibility. A tied map can pass the CODE guard and
then return a symbolic name or blessed CODE as its selected value; those existing
native calls remain opaque and cannot acquire authority by resolving a name.
Every child, including a registered CODE child, keeps its packet separate from
the parent. Returning matching text does not transfer publication ownership.

The original local outer helper and its 22 call sites remain in place. Optional
lookup timing, undefined defaults, local argument mutations, scalar context,
coercion and fatal errors retain their measured native behavior. Requiring or
calling the helper without the private emission channel keeps that channel
unloaded. This isolates two dependency boundaries; successful execution of every
branch and complete private admission remain separate work.

### Source-slot and assignment kind callbacks

Source-slot reads and assignment target handling now give their optional kind
callback a separate emission boundary. They keep different selection timing:

| Private call | If trim replaces callback A with B | Callback used |
|---|---|---|
| Read the bare source name `items` | A remembers array; B remembers hash | A, producing `[@items]` |
| Decide a legacy wrapped assignment target | A remembers array; B remembers scalar | B, selecting the existing scalar-held target path |

The read selects before trim and before rejecting undefined input, but invokes
kind only after the name and reserved-name guards. Reserved literals such as
`undef`, `true` and `false`, and engine locals such as `IMATCH` and `CAPTURE`,
remain unclaimed. Missing or ordinary non-CODE kind entries retain the undefined
default, which makes an ordinary source name a scalar read. Array and hash kinds
still produce `[@items]` and `{%items}`.

Assignment validates all six required dependencies eagerly. It trims the target,
handles retired `:items`, and handles ordinary bare targets before considering
its optional kind selection. Its legacy wrapped-target branch selects kind only
when that branch is reached. The table describes private compiler calls; public
authors keep using bare typed bindings. Removed one-name array/hash selectors
remain rejected publicly.

Both kind calls receive writable local names. A callback mutation changes the
name used by the resulting read or tracked assignment, while the caller's source
or target text stays unchanged. Actual CODE retains its identity. A tied map's
symbolic or blessed CODE selection keeps its native opaque call and cannot gain
known authority through a name. Registered CODE remains eligible, and every child
keeps its emission packet separate from its parent. Selection order, defaults,
result coercion, scalar context, error effects, fatal objects and lazy loading
retain their native behavior. Downstream assignment value and tracked-write
helpers are controlled in this bounded proof; full helper admission is separate.

### Optional AST pipeline and assignment callbacks

The AST statement owners now isolate the optional pipeline and assignment
callbacks. The pipeline owner reads its dependency once, then invokes it only
when that selected value is an actual CODE reference. A missing or non-CODE
selection continues to the existing value-component fallback. A defined,
nonempty result returns immediately, including the string `0`.

The assignment owner first validates its required normalization and trim
callbacks. Successful normalization supplies the actual effective argument
ARRAY; optional assignment selection happens afterward. The existing selection
performs a CODE check and a second dependency-map read. A tied map can therefore
return a different second value. Actual CODE retains its registered identity;
existing symbolic and blessed calls retain their native caller-local dispatch
and remain opaque. A missing or ordinary non-CODE entry selects the existing
local assignment thunk, which forwards the original dependency map and remains
opaque even when its downstream helper is registered.

These calls retain different argument aliases:

| Private callback input | Example callback effect | Preserved result |
|---|---|---|
| Pipeline node source and span slots | Append `!` to `SOURCE`; add a span field | The actual AST node and span HASH change |
| Assignment arguments from the original ARRAY | Change `item`, `VALUE` | The source argument ARRAY becomes `["item!", "VALUE!"]` |
| Assignment arguments from a separate normalized ARRAY | Change `other`, `PAYLOAD` | Only that effective ARRAY becomes `["other!", "PAYLOAD!"]` |

The pipeline callback can also replace the actual node's span slot. Callback
replacement during normalization affects the current assignment call; replacement
inside either selected callback affects the next owner call. Every child keeps
its publication separate from the parent, including a registered CODE child.
Scalar context, result coercion, error effects, fatal object identity, fallback
order and lazy loading retain their native behavior. Secondary lowering helpers
are controlled in this bounded proof; full helper admission remains separate.

### Tracking predicates and their actual consumers

Receiver mutation and nested scalar writes now isolate their selected tracking
predicates. Each helper checks the complete ASCII binding name before reading
its map once. It invokes only an actual CODE reference, preserving that selected
identity. A missing entry, a named callable or a blessed CODE value keeps its
existing false result. Callback replacement affects the next owner call.

The callback receives a writable local target slot. For example, changing its
argument from `item` to `item!` changes the helper's local copy; the caller's
binding name remains `item`. This distinction also applies when the real
receiver guard or scalar assignment helper calls the predicate.

Predicate results use Perl's native boolean test and return `1` or `0`:

| Predicate result | Tracking decision | Consumer example |
|---|---|---|
| Undefined, empty string or `0` | False | Receiver returns `INNER`; assignment returns `$item = INNER` |
| `1`, the string `false` or an ordinary reference | True | Receiver emits `assert_receiver_writable`; assignment also records binding presence |
| Object with boolean overload | Its boolean result, evaluated once | A false overload keeps the untracked expression |
| Callback or boolean conversion throws | The same fatal object propagates | No successful lowering result is substituted |

The callback remains in scalar boolean context when the owner is called in list
or void context. Successful error effects, target coercion, source spans and cold
loading keep their existing behavior. A registered actual CODE child remains
eligible for its own publication, while every child packet stays separate from
the parent's packet. The focused proof executes both real predicate helpers and
their immediate real consumers; complete helper and language admission remain
separate activities.

### Formal trim and writable substring arguments

The outer-brace parser and receiver-dot splitter now isolate each formal trim
invocation. These callbacks are unguarded callable values: actual CODE references
keep their identity, while named callables, blessed CODE wrappers and objects
with callable overload keep native dispatch through an opaque local binding.
Invalid callable values keep their native errors and original source locations.
Already-bound trim callbacks retain their nested isolation.

The first trim receives a writable helper-local expression slot; changing it
does not change the caller's input. The dot splitter's next two arguments are
writable `substr` lvalues of the same trimmed scalar. For example, appending `!`
to receiver `item` changes `item.method()` to `item!.method()`. The final trim
then receives `.method()` at the original split index. Returning the original
receiver produces `['item', '.method()']`; returning the mutated receiver
produces `['item!', '.method()']`. Changing the final call argument also changes
the same backing scalar. These are internal Perl callback contracts.

The call trim executes before the receiver result is validated, even when the
receiver trim returned undefined or empty. Brace trim skips undefined input;
dot trim skips undefined and empty input. Quotes, escapes, brace nesting and
decimal dots retain their parsing rules: `1.25.round()` splits into `1.25` and
`round()`. Callback calls stay in scalar context under list or void owner calls.
Replacing the caller's callback affects its next helper call; the current helper
keeps its local selection. Errors, fatal objects, reference identities and cold
loading are unchanged. A known actual CODE child may publish its own packet;
opaque callables cannot borrow that authority, and no child packet becomes its
parent's packet.

The focused proof executes both complete native helper bodies without stubs.
Complete helper and language admission remain separate activities.

### Selected named-helper dispatch

The block side-effect owner now gives each selected CODE helper its own private
capture boundary. It first tries AST assignment lowering, then parses the call
and rejects `return` before the dispatch loop. The loop preserves this order:

| Position | Selected helper |
|---:|---|
| 1 | Scalar assignment operator |
| 2 | Array append operator |
| 3 | Array end mutation method |
| 4 | Hash index assignment operator |
| 5 | `set_key` statement |
| 6 | `push` statement |

All six actual references are selected before the first iteration. Replacing a
helper name during a callback leaves the current list intact and affects the
next owner call. The boundary invokes the retained reference; a matching name
does not establish publication authority. A caller's temporary Perl helper
localization keeps its normal scope restoration, including after an exception.

Each callback receives the owner's writable local trimmed expression and local
dependency-reference slot. Changing `statement` to `statement!` reaches later
helpers while leaving the caller's input unchanged. Updating the dependency
hash contents is shared with the caller; assigning a different hash to the local
dependency-reference argument reaches later helpers and fallback without
replacing the caller's reference.

Undefined and empty results try the next helper. `0` is a nonempty result and
returns immediately, as do the native reference results. Calls remain scalar
under list or void owner calls. If all six helpers fall through, the existing
`set(...)` argument-normalization/assignment branch precedes component fallback.
Native coercions, errors, fatal objects and cold loading retain their behavior.
Registered actual CODE children remain eligible for their own packets, and
child packets remain separate from parent publication.

All17 sites from the October11 remaining-call inventory now have independently
verified bounded repairs: one inline required trim, seven optional kind calls,
two optional AST calls, two tracking predicates, four formal trim calls and this
selected CODE dispatch. This closes that original site population; complete
helper, static-call, FlowExpr/ControlFlow and independent private/pipeline/parent
admissions retain their own owners.

This is a compiled syntax inventory, not successful execution of every branch.
It includes nested anonymous closures and resolves their lexical bindings: the
outer local `bare_symbol_kind` helper and an inner injected callback with the
same spelling are different bindings. Generated Perl string literals containing
callback-looking text are excluded by the compiler view. Literal local helper
closures remain implementation code; any injected callback they invoke still
needs its own boundary. Static named calls and complete helper behavior retain
separate review. The already isolated hash-chain kind and package-flow calls
are excluded from this remaining population.

Generalized-return required callbacks now have separate private capture boundaries.
The payload owner rejects an undefined input before requiring trim. The statement
owner requires its parser before trying the AST fast path, even when that fast
path returns immediately; it acquires trim only for the labelled multi-argument
path. Required validation keeps its original diagnostic and selection order.
Public dependency maps still hold the actual callbacks. Local source scalar
copies, scalar context, successful error effects and fatal exception objects
retain their native behavior.

The labelled fallback passes actual parser-array slots to trim: both the label
and a payload whose lowering is empty or undefined can be mutated through those
slots. For example, trimming `Node` and `payload` may leave the parser array as
`["Node!", "payload!"]` while returned pre-mutation values produce
`return ['?Node:',  payload]`. This internal Perl example describes alias behavior,
not new DSL syntax. Labels must match the existing word-character rule; `0` is
valid. Nonempty payload results include `0`, while empty or undefined results
trigger the existing fallback or rejection.

Payload lowering keeps its AST/method, bare-read and legacy raw-helper order.
The raw compatibility rewrite still stops when stable or after 64 passes; that
limit does not admit arbitrary host expressions as typed ActionIR. Required
children cannot donate publication to the enclosing return, even if their text
is equal, and capture uses the selected actual callback's identity. Secondary
helpers remain explicit controls in this bounded proof; complete helper/AST
behavior and optional/direct callbacks retain separate admission.

Assignment required callbacks now have separate private capture boundaries.
The `set(target, source)` lowering owner validates its three symbol extractors,
assignment-source callback, initializer callback and trim callback before
selecting a target branch. Both operator owners require trim before checking
their input. These checks preserve the existing missing-callback diagnostic and
leave the public dependency map holding the actual callbacks.

For example, the existing public forms `set(counter, 1)`, `counter = 1` and
`items += 1` still lower successfully. The scalar and append operators first try
their existing AST path. Their compatibility regex fallback trims the complete
expression and then its captured right-hand side, using two distinct local
scalar slots. The value helper receives that same right-hand-side slot after
the trim result replaces any mutation made during the callback. This preserves
native Perl argument aliases, scalar context, successful error effects and fatal
exception identity.

The private legacy aggregate branches pass a readonly literal kind (`array` or
`hash`) and a writable local copy of the source to the initializer callback.
Callback mutation may change that local source; it cannot change the caller's
source or the kind literal. The symbol extractors share the local target slot
previously passed to trim. Private scalar and aggregate branches accept defined
empty results where their existing guards do so; operator and bare-binding paths
require nonempty results and continue to accept the string `0`.

These private branches do not make removed public selectors valid:
`set(array(items), 1)` still reports
`aggregate_selector_removed surface=array identifier=items replacement=items`,
and `set(hash(meta), 1)` reports the corresponding hash diagnostic. The optional
kind callback for scalar-held wrappers keeps its existing selection and local
name alias, with the separate emission boundary described above.

Opaque and known required children cannot transfer their publication to an
enclosing assignment with equal result text. Known-child capture uses the
selected actual callback's identity. Secondary AST, value, tracked-assignment,
push and migration helpers are explicit controls in this bounded verification;
complete helper and language admission remain separate.

Set-key required callbacks now have separate private capture boundaries.
The statement owner requires its parser, optional-scope argument normalizer,
hash-symbol extractor, key lowerer and trim callback before the AST fast path.
The normalizer receives the actual parser argument array and readonly literal
arity bounds `3, 3`. Its selected result supplies the target, key and value slots
that trim receives. All three trim calls occur before the nonempty guards, so a
failed first trim still preserves the native effects of the later trim calls.

Trim can mutate those actual normalized-array slots. Its returned values become
separate local target, key and value scalars. Hash extraction and the later
uniform-binding helper share the local target; key lowering receives the local
key, and mutation-value lowering receives the local value. A callback's local
target mutation therefore reaches the binding helper while leaving the earlier
normalized target slot unchanged. Public dependency maps keep actual callbacks,
and native scalar context, successful error effects and fatal objects survive.

The existing public distinction also remains visible in generated code:
`set_key(meta, "key", 1)` lowers to a binding-runtime index update, while
`return(set_key(meta, "key", 1))` emits the pure helper's copied hash value.
`set_key(hash(meta), "key", 1)` retains the removed-selector diagnostic.
These observations do not add a new assignment form or expand accepted arity.

Known and opaque required children cannot donate equal-text publication to the
enclosing statement; known capture uses the actual selected callback identity.
Secondary AST, mutation-value, uniform-target and index-assembly helpers are
explicit controls in this proof. Their complete behavior, optional/direct
callbacks and broader language admission remain separate.

Push required callbacks now have separate private capture boundaries.
The statement owner acquires its parser, array-symbol extractor, trim callback
and primitive-literal callback before the AST fast path. Required validation
keeps the existing diagnostic and the public dependency map retains actual
callbacks. Scalar context, successful error effects and fatal exception identity
remain native.

The compatibility path treats two and three arguments differently. Two arguments
reuse the parser's actual argument array. Three arguments first trim and validate
the scoped target, then copy the selected target and value into a separate
array. Later trim effects mutate those copies. The target and value are each
trimmed for ambiguity checks and again for final lowering; the three-argument
path also has its initial scoped-target trim. Extractors and primitive lowering
receive local scalar copies. The final extractor and uniform-binding helper
share the same local target.

For an internal callback that returns the incoming text and appends `!` to its
argument, a two-argument raw array `["legacy target", "value expression"]` ends
as `["legacy target!!", "value expression!!"]`. Its three-argument counterpart
ends as `["scope", "legacy target!", "value expression"]`; the later effects
belong to the separate effective array. These are Perl alias examples, not new
DSL syntax. Empty or undefined guard results keep their existing rejection or
fallback; `0` remains nonempty where that guard accepts it.

Existing child/index precedence remains visible: `push(items, 1)` calls the
child rule `items` and selects element `1` for the current accumulator.
`push(Top, items, 1)` calls `Top` and selects element `1` for `items`.
Quoted-value forms such as `push(items, "v")` and `push(Top, items, "v")`
retain their explicit value append lowering. Two bare names retain the existing
rule-handler-or-value decision. Removed aggregate selectors still diagnose.
These are generated-source observations; this private change adds no language
form or new execution admission.

Known and opaque required children cannot donate equal-text publication to the
enclosing push, and known capture uses the selected actual callback identity.
Secondary AST, value, binding, push-assembly and ambiguity helpers are explicit
controls in this proof. Their complete behavior, optional/direct callbacks and
broader language admission remain separate.

Regex-substitution and undefined-return required callbacks now have separate
private capture boundaries. Substitution eagerly requires scalar extraction,
literal-delimiter stripping and trim. Its target, pattern, replacement and
flags are local scalar copies. It strips both pattern and replacement before
checking either result for undefined; empty strings and `0` retain the existing
defined-only acceptance. Pattern and replacement use distinct local slots.

Defined flags reach trim through a writable local slot. Missing flags instead
supply a readonly empty literal. The trim result replaces the local flags value;
an undefined result falls back to empty flags. For example, an internal trim
callback that returns the incoming `g` and then mutates its argument still emits
`$SCALAR_SLOT =~ s{PATTERN}{REPLACEMENT}g`. The caller's flags stay unchanged.
This is a Perl argument-alias example, not a new regex syntax contract.

The undefined-return owner eagerly requires parser and optional-scope normalizer
before its AST fast path. Its compatibility path passes the actual parser
argument array with readonly literal bounds `0, 0`. A supplied normalizer can
mutate that array even when it then returns undefined or throws. A distinct
normalizer result retains its own identity. These controlled callbacks describe
the private seam; they do not bypass public argument validation.

Existing public generated forms remain: `regex_subst(text, /A/, "X", g)` and
`substr(text, /A/, "X", g)` emit `$text =~ s{A}{X}g`. Both `return_undef()` and
`return_undef(Top)` emit `return undef`. Ordinary ActionIR scanning and callback
AST lowering recognize the same literal substitution statement. For a tracked
receiver name, callback lowering passes the actual scalar slot and authored
target span to the existing receiver guard before substitution. The
[helper reference](value-container-flow-helper-reference.md#statement-style-regex-substitution)
shows the statement and callback forms and explains how Perl reports unresolved
substitution uses in a descriptor.

Known and opaque required children cannot donate equal-text publication to either
enclosing owner; known capture uses the actual selected callback identity. The
undefined-return AST helper is an explicit control in this bounded proof. Public
dependency maps, native scalar context, successful error effects and fatal
exception identity stay unchanged. Complete helper/AST/language, optional/direct
callbacks and broader private admission remain separate.

Legacy hash receiver normalization selects its optional kind callback locally.
It retains the caller's actual `bare_symbol_kind` callback before trimming the
expression. A missing or non-CODE callback supplies an undefined kind. For
example, a known hash receiver `meta.copy()` normalizes to `copy(meta)`; a known
array receiver leaves hash normalization without a result. A hash-specific next
method can still establish the hash family when the receiver kind is unknown.
Changing the caller's dependency map during trim does not replace the callback
already selected for this invocation.

The kind callback receives the original Perl match-variable argument. Its clear
`Internals::SvREADONLY` flag does not mean that writes are permitted: assigning
through that alias still raises Perl's read-only-value error. Copying the argument
into a lexical scalar would change that behavior. The compiler preserves the
actual alias, scalar context, once-only effects and fatal-object identity.
The callback has its own private capture, so an opaque child cannot donate
equal-text publication to the enclosing normalizer. A known child retains its
actual callback identity, while the public dependency map retains the caller's
original reference.

Required array receiver callbacks retain their native argument boundaries.
The normalizer acquires trim and method parsing before trimming or checking the
input. A missing or non-CODE callback keeps the existing required-dependency
diagnostic. Replacing the parser entry from a trim callback does not change the
parser already selected for that invocation. Public dependency maps retain
their actual references.

Trim receives local scalar copies and the splitter's actual substring arguments.
These are different alias boundaries despite their clear readonly flags. For
example, a controlled trim callback that returns its incoming text and appends
`!` through its argument changes the splitter's receiver substring. The later
call text becomes `.sorted()` instead of `sorted()`, and normalization declines.
The caller's original `items.sorted()` string stays unchanged. Copying every
callback argument would suppress that native effect. The parser receives its
local call-expression slot; its ordinary mutation remains local.

Each required callback has a separate private emission capture. Opaque children
cannot donate equal-text publication to the enclosing normalizer; known children
retain their actual callback identity. Ordinary values, scalar context, effects,
successful error state, fatal objects, source/arity/family guards and require-only
lazy loading stay native. Optional/direct dependencies and complete helper,
AST, language and private-pipeline admission remain separate work.

Required number and string receiver callbacks retain the same eager selection
and separate child capture. Both normalizers require trim and method parsing
before their input guards. Their splitter keeps actual substring aliases, and
replacing the parser in the public map during trim cannot replace the selected
callback. Number chains such as `score.abs().add(2)` still compose numeric
helpers; string chains such as `raw.trim().lowercase()` still compose string
helpers. This private capture change preserves existing method families,
arity checks and terminal continuation behavior.

The string normalizer writes `__source_expr` on the actual parser-returned call
hash. For example, a controlled parser that recognizes `trim()` and then appends
`!` through its argument returns the same call object, annotated with `trim()!`.
Copying callback arguments would lose that annotation effect. If a controlled
parser returns one shared call object for `raw.trim().lowercase()`, both retained
references see its final `lowercase()` annotation. These injection examples
describe compiler callback contracts; they introduce no new DSL methods.
Number callbacks likewise retain their actual returned references. Both owners
preserve ordinary values, contexts, errors, fatal-object identity, public maps
and require-only lazy loading while isolating opaque publication.

Required hash receiver callbacks retain eager trim/parser selection and separate
child capture. Both required roles are validated before any trim or input guard;
replacing the parser in the dependency map during trim leaves the selected
callback intact. Missing/non-CODE dependencies retain the existing diagnostic.
Ordinary values, scalar contexts, error state, fatal objects and public callback
references remain native, and require-only calls keep SourceEmissions lazy.

Hash trim callbacks receive actual splitter substring arguments. A controlled
trim that returns its incoming text and appends `!` through the argument makes
the later `sorted_keys()` call text become `.sorted_keys()`, which is declined;
the caller's `meta.sorted_keys()` remains unchanged. Parser-returned hash objects
retain their actual references without a source annotation. For example, an
injected parser returning one shared `pick_keys(a)` object for both calls in
`meta.pick_keys(a).drop_keys(b)` produces `pick_keys(pick_keys(meta, a), a)`.
These are callback-injection contracts, not new language features.

Existing hash/array transitions remain intact: `meta.sorted_keys().join_values("-")`
normalizes to `join_values("-", sorted_keys(meta))`, and
`meta.sorted_values().sum()` normalizes to `sum(sorted_values(meta))`.
Copy selection still uses the established explicit receiver, remembered kind
and next-family guards; terminal continuations and wrong arities are declined.
The required callback capture prevents opaque child publication from reaching
the enclosing normalizer and retains known-child authority by actual identity.
Optional/direct dependencies and broader private/canonical admission remain
separately owned.


### Required FlowExpr callbacks

The private FlowExpr dependency boundary now covers the required callbacks used
by array-value inference, hash-value inference, emptiness lowering, defined-target
lowering and composite flow-expression lowering. Each helper still validates all
of its required dependencies before checking the input. Missing or non-CODE
callbacks raise the original diagnostic at its original source line. Selection
order and the actual selected references stay unchanged; replacing a dependency
map entry during a callback does not replace a reference already selected by that
helper invocation. The caller's map still contains its actual callback references.

Each selected callback runs in its own private capture using that actual CODE
reference. An opaque callback cannot borrow its enclosing callback's eligibility
or donate a nested equal-text publication to it. A registered child can retain
its own matching packet. The helper returns the ordinary value; output assembly
must explicitly compose child packets. For example, the native probe uses a
parent that returns the literal `outer` and a selected child that publishes
`outer`. Equal text does not give the parent that child's publication, even when
both callbacks have been registered in the current scope.

The binding forwards original arguments. Trim receives the helper's local scalar
copy, so an injected trim mutation does not modify the caller's input scalar.
Parser-returned argument arrays are shared references. In the private probe,
a parser recognizes `copy_leaf` as a copy call with the argument array `[inner]`.
An injected normalizer appends `extra` to that same array; the caller's retained
array and call object both see `[inner, extra]`. These are compiler callback
injection examples, not additional authored DSL forms.

Native callback contexts, values and effects are preserved. The actual required
callback sites use scalar context even when their enclosing helper is invoked
in list or void context. Successful error effects, undefined results, ordinary
fallbacks and fatal exception objects keep their original behavior. A require-only
consumer still loads neither SourceEmissions nor Trace through these bindings.
The optional kind boundary is described below. Definition-owned registration of
FlowExpr's native defaults is described below. These bounded dependency changes
establish no complete helper, pipeline, public language, other-backend, private
Phase0 or parent admission.

### Optional FlowExpr kind lookup

Emptiness lowering selects its optional `bare_symbol_kind` before trimming the
input. Its original selection has two map reads:

```perl
my $kind = (ref($deps) eq 'HASH' && ref($deps->{bare_symbol_kind}) eq 'CODE')
    ? $deps->{bare_symbol_kind}
    : sub { return undef };
```

This is an internal compiler injection example. A normal map selects its actual
CODE reference. A missing or non-CODE first value selects the undefined-kind
fallback. With a tied map, the value checked by the first read can differ from
the value selected by the second. The private boundary preserves both reads,
their order and that second selection. A trim callback that replaces the map
entry does not replace the callback already selected for this invocation.

Both wrapped-container branches consult kind only after their original name
guard matches. The callback receives that existing match argument in scalar
context, even when the enclosing helper is called in list or void context.
Writing the argument still raises the native read-only-value error; the caller's
input scalar stays unchanged. Undefined, empty and non-scalar kinds retain their
existing container fallback. An overloaded kind result keeps its native coercion
and shared object effects. Successful `$@` effects and fatal exception objects
also retain their original behavior.

An actual unblessed CODE second selection enters its own capture by that exact
reference. Qualified and unqualified symbolic names, blessed CODE references and
objects callable through `&{}` keep their native dispatch but remain opaque.
Resolving a name does not confer registration. Invalid second selections retain
their native error and original source location. The native delegation is kept
on the opening condition's source line because Perl reports those errors from
that statement; a continuation-line wrapper would change the diagnostic.

For example, a selected child may publish `outer` while the enclosing callback
also returns `outer`. The parent receives no child packet merely because the
text agrees. A registered actual CODE child returning that same publication can
retain its own packet, which later output assembly must compose explicitly.
Require-only use still leaves the emission and Trace channels unloaded. Default
registration is described below; ControlFlow, pipeline composition and independent
admissions retain their separate owners.

### FlowExpr native defaults

`FlowExpr::default_deps_for_package` returns the exact map built by OwnerDispatch,
with these nine callback keys and their actual public references:

| Key | Compiler responsibility |
| --- | --- |
| `trim_action_ir_value` | Trim an action value before classification or lowering. |
| `extract_array_symbol_name` | Recognize the existing array symbol form. |
| `extract_hash_symbol_name` | Recognize the existing hash symbol form. |
| `extract_scalar_symbol_name` | Recognize the existing scalar symbol form. |
| `lower_method_value_expr` | Delegate method value lowering. |
| `lower_primitive_literal_expr` | Delegate primitive literal lowering. |
| `lower_direct_nested_access_value_expr` | Delegate direct nested access lowering. |
| `parse_method_function_expr` | Parse the existing method-call representation. |
| `normalize_method_args_with_optional_scope` | Normalize method arguments and optional scope. |

These are internal compiler dependencies. The optional `bare_symbol_kind` hook is
not part of this default map. The keys introduce no authored DSL methods.

When the target is the built-in `LinkedSpec::RuleIR::EmitContext`, each returned
callback can register only if it matches one of FlowExpr's nine definition-owned
CODE references retained when EmitContext loads. Shared membership in a method or
contract catalogue is insufficient. Replacing a public symbol keeps the actual
replacement in the map and leaves it opaque, even if it copies the native name.
The retained original native reference remains selectable. A custom target that
aliases all nine native callbacks preserves those references but receives no
registration through this factory.

For example, scalar and list calls both retain their actual returned map:

```perl
my $deps = LinkedSpec::ActionIR::FlowExpr::default_deps_for_package(
    'LinkedSpec::RuleIR::EmitContext');
my @maps = LinkedSpec::ActionIR::FlowExpr::default_deps_for_package(
    'LinkedSpec::RuleIR::EmitContext');
```

The underlying factory receives the original scalar or list context. A void call
performs the native build in void context and has no returned map to select.
Ordinary values, successful `$@` effects, missing-target errors and fatal exception
objects retain their native behavior. Existing FlowExpr diagnostic line numbers
are preserved by keeping the original function body length unchanged.

Registration belongs to the actual current source and producer scope. A nested
scope with equal source text cannot borrow its enclosing registry. Successful or
fatal scope exit restores the actual outer selection, and completed invocation
registries release. Module-owned native facade references remain retained. The
registry stores identities as a set: hash iteration may change registration event
order, while each returned native callback registers once. Calls outside an
eligible scope create no global authority. Cold factory use loads neither
SourceEmissions nor Trace.

Selection identifies a callback; it does not demonstrate that a helper published
an emission packet. Later output assembly must still retain and compose actual
child captures. ControlFlow and pipeline invocation scopes are described below; independent complete private,
parent and canonical admissions remain separately owned.

Whitespace-only expressions have an ordered zero-width interval after leading
whitespace. For example, `parse_action_expr(q{  }, {base_start => 7})` returns an
empty raw node with `{start => 9, end => 9}`; the native parser-input frame is
`[2, 2)`. An empty or undefined input at the same base gives `[7, 7)`.
The statement parser uses the same rule. Leading and trailing trim cannot consume
the same characters twice. Nonempty input retains its original trimmed interval,
and whitespace inside a quoted literal remains part of the literal. This corrects
the earlier reversed public interval while keeping parser-relative descriptions
separate from compiler-event authority.

Unresolved-helper text scans can still count the preserved helper spelling in a
literal. A correct returned value therefore does not establish ActionIR readiness.
For example, the repaired `set(counter, 2)` literal retains an unresolved-helper
count until the separate diagnostic-origin repair distinguishes data from blockers.

Numeric slash calls keep the action splitter's existing newline boundary. The
selector applies the existing call discriminator to the original source through
that boundary, so a following host quote cannot supply a phantom pattern end:

```text
out = /(14,2)
rx = q/;/; return(out)
# existing isolated Perl compatibility lowering returns 7
```

The same compatibility control retains `qr/}/`, `q|/;|` and `s/a;b/c;d/` after
LF or CRLF. Recognized helper pattern roles still take precedence. This preserves
the existing Perl compatibility route; it does not admit host quotes as portable
DSL syntax or change assignment/regex precedence.

```sh
bash tools/project_data_run.sh prove -v -Iperl \
  t/actionir_executable_source_membership.t \
  t/actionir_compiler_source_membership.t
```

### ControlFlow value and marker dependencies

ControlFlow now isolates the required dependency calls in these three foundation
helpers. This covers seven selected callback roles across three validators:

| Internal helper | Required callbacks, in validation order |
| --- | --- |
| `_lower_control_flow_value_expr` | `lower_flow_composite_expr`, `lower_method_value_expr`, `trim_action_ir_value` |
| `_lower_switch_case_value_expr` | `trim_action_ir_value`, `lower_flow_composite_expr`, `normalize_method_tag_expr` |
| `_normalize_bare_zero_arg_flow_marker_expr` | `trim_action_ir_value` |

All required references are selected and validated before the undefined-input
guard. Missing or non-CODE callbacks retain their original error and source line.
The private binding retains each selected actual reference without changing the
caller's dependency map. A trim callback can replace the map's composite lowerer;
the current invocation still calls the reference it selected before trimming.
Argument aliases also stay native: trim receives the helper's local scalar copy,
so mutating it affects subsequent local lowering without changing the caller's
input scalar. Each callback runs once at its original call site.

The native control value helper tries method value lowering when the trimmed
input starts with a brace, then falls back to composite lowering if that result
is undefined or empty. It passes its original local expression to the composite
lowerer, including any mutation performed through trim. An empty expression still
reaches composite lowering. The switch helper instead declines an empty trimmed
value, recognizes a regex literal before composite lowering, and treats a bare
case label as a literal tag after successful composite lowering. The boolean
labels `true` and `false` retain their composite result. Marker normalization
keeps `otherwise` as `else()` and adds parentheses to the existing zero-argument
markers; other nonempty text passes through.

The context of the actual callback site matters. Trim, composite lowering and
method value lowering are scalar calls under scalar, list or void helper calls.
The switch tag normalizer runs in list context inside the native hash constructor:

```perl
return {mode => 'eq', expr => $normalize_method_tag_expr->($trimmed)};
```

That list context is preserved. Its private boundary disables publication for the
call, even if the callback is registered. Scalar callbacks use their actual CODE
identity in separate captures and can retain only their own registration. An
opaque dependency cannot borrow its parent or donate a nested equal-text packet
to it. A known matching scalar child can keep its own packet; callers still need
explicit packet composition. Ordinary results, successful `$@` effects, fatal
exception objects, map replacements and lazy loading remain native. Cold use
loads neither SourceEmissions nor Trace through these bindings.

These are compiler injection contracts, not new authored DSL methods. Branch
plumbing, statement families, output helpers, optional kind calls, direct calls
and exact mixed-provider default selection are covered by their own sections below.
The existing AST condition/body bridge and branch semantics remain intact.
Complete pipeline, private Phase0, parent and canonical admissions remain open.

### ControlFlow branch expansion dependencies

Branch expansion selects and validates `trim_action_ir_value`, then
`split_action_ir_statements`, before checking the input. Both callbacks now have
separate private invocation boundaries. They retain their actual references in
the public dependency map and run in scalar context under scalar, list or void
helper calls. Replacing the splitter during trimming leaves the already selected
splitter in use for this invocation.

The expansion rules keep their existing shapes:

| Input or splitter result | Expansion result |
| --- | --- |
| Undefined input, or undefined/empty trim result | Undefined |
| `plain` | A new one-element array containing `plain` |
| `{ first; second }` with a normal splitter | The actual splitter array, without a copy |
| `{}` with an empty splitter array | That same empty array |
| Non-array or blessed-array splitter result | Undefined |
| `{ first } extra` | One plain-text element; the whole input is not a block |

Whitespace handling belongs to the trim callback. The standard trim removes it;
an injected identity trim keeps spaces as one plain-text element. Expansion itself
checks the callback's result for definedness and length.

Trim receives the helper's local scalar copy. The splitter receives the original
named match argument `$+{body}`. On the recorded Perl5.34.1, that argument reports
a clear `Internals::SvREADONLY` flag but rejects assignment. Copying its text into
a lexical scalar changes its write behavior. The regression therefore checks the
actual write rejection as well as arguments, flags, values and reference identity.
The retained independent lexical/literal/match/copied-match oracle explains why
a flag-only check would miss this change.

An opaque dependency cannot borrow enclosing eligibility or donate a nested
equal-text packet to the parent. A registered scalar child can keep its own
matching packet; composition remains a caller's explicit responsibility. The
bindings preserve successful error effects, fatal objects, once-only calls and
cold loading. Attached method parsing, single-statement lowering and later
ControlFlow families remain separate owners; this slice does not admit the full
pipeline or private Phase0.

### ControlFlow attached parser dependencies

The optional attached-block parser selects `trim_action_ir_value`, then
`parse_method_function_expr`, before any input guard or AST reconstruction. The
required validator now binds both actual references privately. The caller's map
keeps those references, and a replacement made during trimming does not replace
the parser already selected for the current invocation.

The parser first reconstructs supported typed control nodes from their condition
and body fields. Nested calls preserve a valid authored `source_method`, including
current helpers such as `cat`. Original `source` text does not override those typed
fields. This preserves the existing AST bridge; reconstruction does not register
callbacks or grant source-emission authority.

The callback sequence depends on whether the first parse succeeds:

| Path | Native callback sequence |
| --- | --- |
| A direct method call | Marker trim, then parser on the complete normalized expression |
| An attached block after the complete parse declines | Marker trim, complete parser attempt, head substring trim, head marker trim, then parser on the normalized head |
| Undefined input or empty trim result | Required validation still happens; the later parser call is skipped |

The two marker trims already have their own private boundaries. This change adds
boundaries to the directly selected parser calls and the head trim. All these
callbacks retain scalar context under scalar, list or void helper calls.

For example, `if(true) { say("x") }` reaches the complete parser attempt before the
fallback scanner separates `if(true)` from `{ say("x") }`. The result retains the
actual call object and its argument array, together with the attached body string.
An empty attached block remains an attached block. The scanner keeps its native
handling of parentheses, brackets, quotes, escapes and a leading slash quote;
malformed or trailing body text still declines on the same paths.

The head trim receives the original `substr` argument. In the retained Perl5.34.1
probe, its reference type is `LVALUE`, its readonly flag is clear, and it accepts writes.
Writes through it change the same trimmed scalar held by the earlier parser call.
Copying the argument into a new scalar loses that relationship even when its text
and readonly flag match. The regression retains argument references and checks
this shared mutation, as well as the callback values and result references.

A truthy parser result is forwarded unchanged in the internal `call` field.
This helper does not add a hash-type check: injected scalar, array, blessed and
CODE results keep their original behavior. False results continue the native scan;
later lowering consumers apply their existing call-shape guards.

Opaque dependencies retain only their own invocation eligibility and cannot donate
a nested equal-text packet to the enclosing callback. A registered matching scalar
child can keep its own packet. Validation locations, once-only effects, successful
error effects, fatal objects and cold loading remain native. Single-statement
lowering, later statement families, direct dispatch/rule calls and mixed-provider
default selection have their own bounded proofs below. Full pipeline/private/parent
admission also requires explicit output composition.

### ControlFlow single-statement trim boundary

Single-statement branch lowering selects and validates `trim_action_ir_value`
before its undefined-input guard. Trace entry still precedes validation. The
selected actual callback now has its own private scalar frame; its public map
entry keeps the original reference. A tied map cannot replace that already
selected callback with a later lookup.

The trim argument is a writable local scalar. A callback that changes `bare` to
`bare!` changes the lowered path while the caller's original scalar stays `bare`.
Undefined input skips trimming after validation; an undefined or empty trim result
finishes before closures, direct control or rewrite rules. A defined `0` remains
nonempty and continues through lowering.

The existing traversal order stays intact:

1. Trim the statement.
2. Preserve an attached `elseif`/`else` continuation, or flush trailing implicit
   `if` closures into a prefix.
3. Try direct control-flow lowering, including the typed AST bridge.
4. Try rewrite rules in their original order; otherwise retain the trimmed value.

For example, two pending implicit closures followed by `bare` produce the internal
statement text `} } bare`; an explicit outer closure remains on the stack. A
successful rewrite uses the same prefix, such as `} accepted`. These are lowering
results, not additional DSL syntax.

Each rewrite rule receives its own candidate context. Stack-entry hashes and
counters are copied, while the rule array and nested references remain shared.
Rejected counter and stack-entry updates do not enter the next candidate; mutations
through shared nested references remain visible. Only a defined, nonempty result
that differs from the input commits the candidate. A rule result of `0` qualifies;
undefined, empty and unchanged results continue to the next rule. This candidate
copy does not roll back external effects.

Callback errors, fatal objects, once-only effects and cold loading remain native.
An opaque trim cannot donate an equal-text packet to its enclosing producer; an
actually registered matching trim can retain its own packet. Direct dispatch and
rule application calls remain separately owned, as do later ControlFlow families,
default selection and full pipeline/private admission.

### ControlFlow if/while dependency boundaries

If and while lowering now gives each selected required callback its own private
frame. The public dependency map keeps its original references. Selection and
CODE validation remain eager, including calls with undefined input; subsequent
map replacement does not replace a callback already selected for the operation.

| Lowering owner | Required callbacks with private frames |
| --- | --- |
| `if` | Method parser and scope argument normalizer |
| `elseif`, `else`, `endif` | Scope argument normalizer |
| Inline `if` branch | Scope argument normalizer |
| `while` | Scope argument normalizer |

These callbacks run in scalar context even when the lowering owner is called in
list or void context. Actual callback identity determines its own registration.
A parser returns its original hash and a normalizer returns its original array;
these ordinary reference values cannot retain a scalar emission packet. An
eligible callback therefore need not produce a packet. An opaque nested call
cannot donate an equal-text publication to its enclosing producer.

Argument aliases and existing state transitions remain significant:

- Inline `if` normalizes the original parsed argument array. Its local second
  parser call receives an alias to an element of that array. The inline-action
  bypass instead makes a shallow argument-array copy.
- Rebinding or changing a normalizer argument retains the original alias effects;
  copying the returned array would change reference identity and later mutations.
- `else` records that its branch has been seen before lowering an attached action.
  If that action declines, the existing `else_seen` state stays set.
- An accepted empty `while` body still allocates its guard. In the controlled
  dependency probe, a starting counter of7 advances to8; nested loops allocate
  inner8 and outer9. A splitter that returns a whitespace statement instead of
  an empty array takes the existing decline path and does not advance the counter.

For example, the internal truth condition for a constant true branch is:

```perl
do { require LinkedSpec::RuntimeLogical; LinkedSpec::RuntimeLogical::truthy(1) }
```

That generated Perl is a lowering result. The controlled probe's injected parser,
normalizer and splitter establish reference, alias and state contracts; they do
not replace the public DSL examples or claim complete facade execution. Typed
AST input still uses its structured method fields. Successful error effects,
once-only calls, original fatal objects and cold loading remain native. Switch,
output, direct/rule calls and mixed-provider defaults have separate proofs below;
full pipeline admission remains open.

### ControlFlow switch dependency boundaries

The required argument normalizers in `switch`, `case`, `default`, `endcase`,
`endswitch` and inline switch branches now run in their own private frames.
They retain the actual callback and array references, scalar context, argument
aliases, validation order, errors and native switch state. A reference-valued
normalizer result does not itself retain a scalar emission packet.

For example, `switch("a", case("a", print("matched")), default(print("other")))`
uses the existing inline-branch shortcut: the outer argument array is shallow-copied
without calling the outer normalizer. Each selected inline branch still normalizes
its own arguments. Marker-form `switch("a")` normalizes before allocating a switch
counter and pushing its state.

The existing state transitions also remain intact. `endcase()` closes an open
case; `endswitch()` removes exactly the innermost switch and closes its case when
needed. A default branch records `default_seen` before lowering an attached action.
If that action declines, the flag remains set. These are preserved lowering
contracts, not newly introduced DSL behavior. Controlled dependency observations
verify these boundaries; output helpers, direct/rule calls and defaults have their
own sections below. The pipeline scope has its own section below.

### ControlFlow output dependency boundaries

Output lowering gives each required injected callback its own private frame:

| Lowering owner | Required callbacks with private frames |
| --- | --- |
| `say`, `print`, `exit_now` | Method parser |
| `print_each` | Method parser, trim and array-symbol extractor |

These callbacks stay scalar under scalar, list and void lowering callers. The
parser returns its actual hash; that reference value cannot retain a scalar
emission packet. An actually registered trim or extractor can retain its own
matching scalar packet. An enclosing producer cannot inherit either publication
by returning equal text.

`print_each` passes its parsed first argument directly to trim as an array-element
alias. Extraction receives the resulting local scalar and the actual dependency
map. The current three-argument lowering form and legacy two-argument form retain
their native rule labels, callback references, validation, effects and errors.
The optional kind boundary below preserves its separate selection rules.

This compiler integration preserves output behavior. `say` and `print` still
snapshot values before typed event delivery; `print_each` still snapshots its
array and decorations once. Arity checks, quiet execution without a sink, sink
failure identity and typed `exit_now` remain governed by the diagnostic-output
contract. The dedicated Perl suite exercises live, independently emitted and
primary-command routes alongside the controlled callback probe. Direct/rule calls
and default registration have their own sections below; full pipeline admission remains open.

### ControlFlow optional kind boundary

`print_each` selects the optional `bare_symbol_kind` hook after trimming and
extracting its target. It retains the original two dependency-map reads: the
first accepts an unblessed CODE reference, and the second supplies the value
that native Perl will invoke. A missing or rejected first value selects the
existing undefined-returning fallback. The public map and selected references
are unchanged.

The selected hook runs only when extraction returns a defined, nonempty symbol
and the trimmed target is a bare identifier. For example, `print_each(items, "-")`
can ask for the kind of `items`; `print_each([1, 2], "-")` bypasses this hook.
The hook stays scalar even when the enclosing lowering call uses list or void
context. Its argument is the native regex match alias: an attempted write fails,
including on the observed Perl where its readonly flag is clear.

An actual CODE second selection uses its own private identity and capture.
Symbolic names, blessed CODE values and overloaded callables use an opaque
native-call thunk. That thunk preserves native dispatch, fatal exception identity
and the original error location; it cannot borrow registration from an underlying
callback. Neither route can donate a nested publication to the enclosing producer.
An actually registered CODE callback returning its published matching scalar can
retain only its own packet. Returning `scalar` still selects ordinary scalar-value
lowering; other or undefined kind results retain the existing array-target path.
The mixed-provider default rules are described below; complete pipeline admission remains open.

### ControlFlow selected callback boundaries

ControlFlow also isolates its selected direct lowerer and each rewrite rule's
`apply` callback while keeping their native selection and call behavior:

| Site | Invocation context | Selection |
| --- | --- | --- |
| Direct control lowerer | The enclosing scalar, list or void context | The actual CODE reference selected from the local dispatch table |
| Rewrite rule `apply` | Scalar under every enclosing context | One field fetch after constructing that rule's candidate context |

Scalar calls use their actual callback identity. A registered callback can retain
its own matching packet; list and void direct calls run with publication disabled.
Other rule selections retain native symbolic, blessed or overloaded dispatch
through an opaque thunk at the original call line. Caller maps, callback fields,
argument aliases, errors and once-only effects retain their native behavior.
The mixed-provider defaults below select actual definitions separately from these call boundaries.
Complete pipeline admission remains open.

Rejected rule mutation reaches the same trimmed scalar seen by the next rule.
Candidates keep the existing shallow-copy behavior: rejected scalar counters
stay private, while nested references remain shared. Accepted nonempty changed
results, including `0`, commit their candidate.

A controlled tied-field probe makes the selection order visible. It starts with
a root counter of 3, adds 100 when `apply` is fetched, and adds 10 to the candidate
inside the callback:

| Step | Root counter | Candidate counter |
| --- | --- | --- |
| Initial | 3 | — |
| Candidate cloned | 3 | 3 |
| Apply fetched | 103 | 3 |
| Callback completes | 103 | 13 |
| Candidate accepted | 13 | 13 |

Fetching before cloning changes the observed candidate and committed values; the
focused source control rejects that order. Publication isolation preserves these
existing mutations and acceptance rules.

Packet checks also account for the existing ambiguity rule: a scalar frame needs
exactly one publication to retain a packet. Two equal publications already leave
that frame without a packet. Actual callback identities, invocation contexts and
single-publication controls establish isolation alongside the packet checks.

### ControlFlow mixed-provider defaults

The default factory returns the same callback map that OwnerDispatch builds. It
has two native providers with different target rules:

| Provider | Default keys | Selection |
| --- | --- | --- |
| `LinkedSpec::RuleIR::EmitContext` | `trim_action_ir_value`, `split_action_ir_statements`, `normalize_method_tag_expr`, `lower_flow_composite_expr`, `parse_method_function_expr`, `normalize_method_args_with_optional_scope`, `lower_method_value_expr` | Plain built-in package name and actual retained definition |
| `LinkedSpec::ActionIR::ValueExpr` | `extract_array_symbol_name` | Fixed provider and actual retained definition |

For example, the built-in factory selects all eight native references in the
current source/producer scope. A custom target supplies its own seven facade
callbacks; aliases of native facade definitions add no new facade registration
under that custom target. Its extractor still comes from the fixed ValueExpr provider, so
that actual native reference remains selectable. The public map and every
returned reference stay unchanged.

```perl
my $native = LinkedSpec::ActionIR::ControlFlow::default_deps_for_package(
 'LinkedSpec::RuleIR::EmitContext',
);
my $custom = LinkedSpec::ActionIR::ControlFlow::default_deps_for_package(
 'MyEmitter',
);
# Both maps keep the native fixed ValueExpr extractor.
# Each target supplies the other seven callback references.
```

An actual native reference already registered earlier in the same source/producer
scope keeps its authority when a custom target returns it. A custom target does
not revoke existing registration; it does not create new facade registration.
Fresh-scope selection and retained authority are separate observations.

Package objects keep their native callback lookup, return values, errors and
overload effects. Private selection checks the reference type before comparing a
built-in package name. It adds no equality call or string conversion to an object,
even if the object inherits native callbacks or reports the built-in name. The
fixed ValueExpr provider remains independent. MethodLowering retains its existing
scalar construction under every owner context; FlowExpr and ControlFlow retain
native scalar/list/void forwarding.

| Factory | Added equality calls | Added string calls | Object facade selections |
| --- | --- | --- | --- |
| ControlFlow | 0 | 0 | 0 |
| FlowExpr | 0 | 0 | 0 |
| MethodLowering | 0 | 0 | 0 |

The table compares actual factories with the published native builder using each
owner's actual dependency specification and construction context. Separate
equality and string-fallback probes distinguish added calls; fresh source/producer
scopes distinguish a fixed-provider grant from forged facade authority.

Each provider retains only its own exact definitions. Replacing a public symbol
under the same name does not authorize the replacement; retaining the original
reference remains sufficient for that provider's selector. Other FlowExpr,
method and contract definitions do not join this population.

The factory keeps scalar, list and void context when building dependencies.
Scalar context selects its actual returned map; list context selects each actual
returned map. A void invocation performs the native build and selects no map.
A disjoint two-map control distinguishes selecting both list results from only
the last result. Callback fields are never wrapped or rebound.

Selection loads neither the private emission channel nor Trace. It grants no
authority outside the current source/producer scope, cannot leak into nested
scopes, restores the enclosing registry after fatal exits, and releases completed
registries. Registration alone does not emit or compose a packet. Fixture
registration and pipeline invocation scopes have their own sections; full private acceptance remains separate.

### Original method argument boundaries

The current method-expression parser returns the original trimmed expression
and an array of trimmed, nonempty arguments. It keeps the exact object returned
by its CSV splitter. Empty slots disappear from that array:

```text
 call( same, ,same )
# source: call( same, ,same )
# args: [same, same]
# authored scalar argument intervals in the original input: [7, 11), [13, 17)
```

Those intervals describe the original input. The private parser bridge now
publishes an aligned argument-frame sidecar without changing the ordinary result. Matching equal argument strings after parsing
cannot distinguish their occurrences. Coordinates must be captured at the actual
CSV piece boundaries, then translated through leading expression whitespace and
the opening parenthesis. A returned argument index is not the original CSV slot
index when empty slots were dropped.

Regex helper context also matters:

```text
matches("x,雪", /(x),雪/imu)
# args: ["x,雪", /(x),雪/imu]
filter_match(/(x),雪/imu)  # receiver parser context
# args: [/(x),雪/imu]
```

The structural helper-pattern view preserves character offsets and original
CR/LF; returned values come from the original source. Receiver calls pass their
context to CSV splitting. The private bridge preserves all ordinary callback results and references,
including copied, changed, foreign-source and opaque results. It requires the
actual canonical returned parser hash and argument array plus the original source
before lending coordinates. Copied or foreign-source results receive no frames;
a changed entry receives undef while an unchanged neighbor retains its occurrence.
Nested calls and exceptions retain their existing behavior. Recursive Flow consumers now use these parser frames while keeping marker-first
traversal followed by inline branches. Source provenance remains syntactic
observation; executable membership is a separate contract.

The CSV bridge returns its original array under `arguments`; the parser bridge
returns its original hash under `call`. Both keep metadata in `source_frames`:

```perl
my $result = LinkedSpec::ActionIR::MethodExpr::_parse_method_with_source_frames(
    $default_parse, ' call( same, ,same )'
);
# call.args: [same, same]
# source_frames spans: [7, 11), [13, 17)
```

CSV frames are relative to its original payload; parser frames are relative to
its full original expression. Empty slots affect the source coordinates but do
not add returned arguments or frames. Unknown/opaque results stay unchanged,
nested private calls restore the enclosing recorder, and original callback
exceptions and caller error state are preserved. Ordinary parser and CSV calls
publish no new fields or callbacks.

### CanonicalEvents

`ActionIR::CanonicalEvents` records recognized current helper calls as ActionIR event records. Each event carries a contract ID, resolved arguments, and metadata needed by the later lowering stages. Deleted helper names are not canonicalized into replacement events. Raw-Perl compatibility passthroughs may still be classified for migration reporting, but their descriptor-facing diagnostic labels stay neutral instead of reusing retired helper names.

### RewritePipeline

`ActionIR::RewritePipeline` glues the scan, classify, and lower phases together. It orchestrates the flow: scan for contracts, split statements, produce canonical events, and dispatch to the appropriate lowering owner for each event.

#### Invocation scopes and canonical apply

Each rewrite now opens fresh private producer and input registries inside its
existing original-source invocation, before it builds contracts. The nesting is:

```text
original-source invocation
  producer registry
    input registry
      contracts -> helper events -> canonical events -> apply -> diagnostics
```

The actual source token identifies this invocation. Two invocations with equal
text have different authority. Nested success or failure restores the enclosing
registries and any existing outer builder; completed inner registries release.

| Pipeline seam | Native call context | Private boundary |
| --- | --- | --- |
| Contract factory | Scalar | Actual factory callback; returned lower references stay unchanged |
| Helper collection | Scalar | Its own actual callback capture |
| Canonical-event construction | Scalar | Its own actual callback capture |
| Canonical apply | Scalar | Actual selected CODE; other native callables remain opaque |
| Unresolved-helper scan | Scalar | Its own actual callback capture |

The caller still receives its existing list or scalar result, or only the normal
effects in void context. Callback arguments, aliases, actual event/context/rule
references, ordering, successful error effects and fatal objects keep their
native behavior. Apply is fetched once after the current event is installed;
native symbolic, blessed and overloaded callables retain their dispatch and
diagnostic site. An opaque temporary callback releases before the next phase.

Authority follows construction in the current registry. For example, a native
contract factory can register the exact callback it returns. A supplied rule
with the same ID and an equal-output callback still runs, but that description
does not register its callback. Keeping a reference from another invocation
cannot borrow the new invocation's authority. Likewise, an opaque child can
emit and return `same` without donating a packet to a known outer callback.

This wiring does not build mapped output. Native lowerers continue returning
ordinary strings; later output builders must explicitly retain and compose
actual child captures. The bounded primary replacement above uses original
intervals; producer-bound residual mapping and independent parent/canonical
admission remain separately owned. Complete private Phase 0 is still pending.

At `debug` trace level, the Perl reference pipeline reports these stages with
`actionir:<owner>:<phase>:<label>:<decision>` decisions. That trace can show scanner helper-event discovery,
canonical queue matches or RAW_PERL fallbacks, unresolved helper diagnostics, rewrite-rule construction, compact
flow/value/array/declaration/control-flow lowering choices, source-span or contract skips, normal statement
rewrites, unmatched helper events, implicit attached-if closure insertion, and `MethodLowering` helper-family,
assignment/mutation, receiver-chain, AST-vs-string fallback, and unsupported-helper decisions.

The planned Perl reference compile/ActionIR owner trace coverage is closed through MethodLowering; the remaining
trace work is cross-variant parity rather than another known opaque ActionIR owner.

### Lowering owners

Each contract family has a dedicated lowering owner:

- `FlowExpr` — flow-expression helpers (method chains, fluent continuations)
- `ValueExpr` — value construction (bare scalar reads, `array(...)`, `hash(...)`)
- `ControlFlow` — structured control flow (`if/elseif/else/endif`, `switch/case/default/endswitch`)
- `MethodLowering` — method-like helper lowering to Perl code
- `DeclareMethod` — current `set(...)` assignment lowering and backend declaration initializer helpers
- `ArrayPipeline` — array pipeline operations (filter, map, sort, etc.)

### Contracts catalog

`ActionIR::Contracts` is the contract catalog. It defines supported helper surfaces: their names, ActionIR node types, diagnostic identities, and unresolved patterns (the templates matched before lowering resolves them). The main contract families are:

| Family | Purpose |
| --- | --- |
| capture_and_cursor | Boundary capture, mark, cursor-reader, and explicit cursor-control helpers |
| call_and_dispatch | Rule dispatch and call helpers |
| return | Return value construction |
| passthrough_ir | Backend-owned pass-through surfaces |
| emit_and_declare | Declaration and emit helpers |
| array_pipeline | Array pipeline operations |
| flow_control | Structured control flow |
| assignment_and_regex | Assignment and regex-slot helpers |

Understanding the pipeline matters because it explains why a helper call in a `.spec` rule is not just a string substitution — it passes through discovery, normalization, classification, and lowering before becoming emitted backend code.

## Deeper reference

The repo-root ActionIR guides are the exhaustive working references while this book grows toward absorbing that surface:

- `USER_GUIDE_ActionIR_Contracts.md` — full contract catalog (158 contracts across 8 families)
- `USER_GUIDE_ActionIR_MethodLowering.md` — method lowering pipeline
- `USER_GUIDE_ActionIR_EmittedPerlReference.md` — emitted Perl for every supported helper
- `USER_GUIDE_RuleModesAndSplit.md` — rule modes and split-boundary details

These guides go deeper than the book chapters and include exact emitted-Perl shapes for compatibility and migration work.

## Canonical event order and execution

A descriptor event list is compiler telemetry, not a trace of actions executed at runtime.
Top-level statements keep their authored order and existing exclusive ownership. Remaining
helper occurrences now follow the helper scan input, including equal-text occurrences
interleaved across raw keys. Consumed occurrences and alternatives removed by an exclusive
statement are not replayed. The internal queue bookkeeping adds no public event fields.

Helper scans are grouped by contract precedence, with occurrences retained within each
contract. This is stable scan provenance, not global lexical source order. For example,
`return("a")`, `return("b")`, then `return("a")` are three occurrences. Sorting distinct raw
keys or grouping all equal text together would lose that interleaving.

Equal spelling also cannot establish which source occurrence produced an event.
The following current Perl probe has two genuine return calls. The inner text is
a string value and is consumed as part of the outer scanner match:

```spec
Top:: I { return('return("x")'); return("x") }
```

Pairing each event with its earliest equal source text would attach the second
real return to the inner string and incorrectly discard it. Simply skipping
quoted positions has a different failure:

```spec
Top:: I { text="set(counter,1)"; set(counter,2); set(counter,1); return(counter) }
```

The current set scanner reports the quoted `set(counter,1)` and both real calls.
A raw-key mapper that skips the string can assign the first false event to the
later real twin, keeping `set(counter,1)` before `set(counter,2)` and losing the
last event. The independent source oracle requires the real calls in `2`, then
`1` order. Both candidate mappings were executed against captured public helper
arrays and failed their occurrence oracles; they are not compiler repairs.

The pending quote repair therefore needs source occurrence provenance from
the scanner, followed by executable-source selection and exact replacement.
Original argument and literal bytes must remain available to typed parsing and
lowering. The preserved diagnostic fixture currently fails eleven of thirteen
groups; the genuine unsupported/raw and opaque-return guards pass. This is a
complete failing baseline, not acceptance of the repaired compiler.

The first provenance step now records original scalar source positions privately
for the Perl `return_general`, `set_value`, and `if_flow` scanners. It keeps the
original event object and arguments; the position records remain separate from
public descriptor events. For the standalone action strings inside the two examples
above, without their surrounding framing spaces, return matches start at `0, 23`
and set matches at `6, 23, 39`. The quoted set at `6` is deliberately still recorded
as a syntactic match at this stage. Provenance identifies where a scanner matched;
the subsequent membership repair decides whether that source is executable.

The private collector follows the selected event array by object identity, retains
empty and opaque dispatcher returns, isolates nested invocations, and checks that
each recorded scalar span retrieves its exact original raw source. Ordinary public
scans retain their existing fields and order. Remaining producer families and recursive
frames, quoted-source selection, exact replacement, and final recurring acceptance
are separate steps. This private channel does not repair the quoted-value or readiness
defects described below.

Nine basic regex contracts also retain their full-input scalar match positions in
that private channel: the two call assignments, indexed and unindexed built-in
child pushes, `return call(...)`, and `entry_slot()`, `gap_span()`, `gap_text()`,
`gap_kind()`. This includes the existing syntactic matches inside strings; none
of those matches has yet been classified as executable. Public raw text, arguments,
lowering and event order remain unchanged. The eleven basic statement scans now use their own original splitter frames.

The statement splitter preserves comments and quoted punctuation in its returned
text. Its default trim callback removes whitespace at the edges. For example,
this action string produces a quoted assignment and two separate declarations;
the equal declaration text inside the string is not a declaration statement:

```perl
text="my $x"; my $x; my $x;
```

A top-level line break can end a statement after a comment. This input produces
`my #inside` and `$x`, neither recognized by the bare declaration contract:

```perl
my #inside
 $x;
```

Inside parentheses the same line break remains part of one statement:

```perl
return (7 #inside
);
```

These are splitter/compiler inspection examples, not execution recommendations.
Twenty-two authored inputs, including repeated examples for all eleven basic
statement contracts, were inspected under three hash seeds. Each returned
statement matches an independently authored contiguous scalar interval in the
original input, including Unicode whitespace and CRLF. That bounded observation
supports producer-side statement spans; it does not establish every possible
host-language input or transformation by a custom dependency callback. These
statement producers had zero private origins at the diagnostic boundary. Their implemented
hooks retain the existing five callbacks and capture occurrence identity at the splitter,
without searching the source for equal raw strings. Comment classification, executable
membership and residual replacement remain subsequent work.

The private splitter now publishes an aligned `source_frames` sidecar for its
exact returned array. It captures original boundaries during splitting and checks
each trimmed value against that original scalar interval. The callback still runs
once with its original arguments, and the returned array stays the same object.
A copied or opaque callback return receives no borrowed frames. A changed array
entry or custom interior transformation keeps its result and receives no invented
frame; a source supplied as a reference also receives no scalar frame. Nested
private calls restore the enclosing collector, and callback errors propagate.

For compiler diagnostics, with `$default_split` obtained from the ordinary
Scanner dependency bundle:

```perl
my $result = LinkedSpec::ActionIR::StatementSplit::Core::_split_with_source_frames(
    $default_split, 'my $x; my $x;'
);
# source_frames spans: [0, 5), [7, 12)
```

The preserved 28-group fixture fails 25 groups before this private capture and
passes all 28 afterward. Sixty-six source/seed before-and-after compiler records
remain identical, while 177 statement frames match the independent original
scalar intervals. Initial runs and their actual fixture/source boundaries remain
recoverable. This is a private compiler probe.

All eleven basic statement event producers now connect those aligned frames to the
original event objects when private provenance recording is active. Each producer
captures the occurrence index before filtering a statement, so ignored comments and
quoted assignments do not shift later positions. It retains the original raw text,
argument objects, recognition expressions, event order and callback effects. Ordinary
scans call the existing splitter directly; they add no public source fields.

The covered contracts are:

| Contract | Existing statement family |
| --- | --- |
| `return_bare` | Bare return and payload |
| `exit_bare` | Bare exit and payload |
| `linecount_prefix_newline_matches` | Newline matches in a prefix substring |
| `print_capture_substr` | Print the current captured substring |
| `my_declare_bare` | Bare scalar, array or hash declaration |
| `assign_match_my` | Assign a capture/match scalar |
| `destructure_imatch_list_my` | Destructure the match list |
| `regex_subst_assignment` | Regex substitution assignment |
| `next_bare` | Named loop continuation |
| `ref_field_assign` | Assignment from a referenced field path |
| `position_tracking` | Existing cursor/position bookkeeping forms |

For the same declaration string, with `$scanner_deps` obtained from the ordinary
Scanner dependency bundle:

```perl
my $result = LinkedSpec::ActionIR::ScannerCore::_scan_contract_ir_events_with_provenance(
    {id => 'my_declare_bare'}, 'my $x; my $x;', $scanner_deps
);
# source_origins spans: [0, 5), [7, 12)
```

Each origin contains the complete original source, scalar interval and the exact event
object in the returned event array. Copied/opaque split arrays and changed entries gain
no borrowed origins. If a later trim callback changes the raw text, the existing event
is preserved and its origin is omitted. Nested scans isolate their collectors and restore
the outer frames. A custom callback that splits a different source also keeps its event,
but that other string cannot authorize coordinates in the requested action. The private
bridge snapshots the requested source before the callback and declines foreign frames.
The original foreign-source probe reproduces one incorrect origin before this guard and
none afterward; those actual channels and source identities remain separate from the
initial 28-group captures. The permanent producer fixture preserves 21 failing groups before the
hooks and passes all 29 afterward, including callback count/argument/error guards.
Across the 22 authored inputs and three seeds, all 111 emitted origins match independent
original occurrence intervals; all 177 statement frames and 66 full public compiler
records remain unchanged. This bounded proof does not classify executable membership,
repair comment semantics or admit arbitrary host syntax. The statement-family acceptance repeats all eleven contracts from one immutable
source boundary. It independently checks original frame/event occurrences, exact event
identity, unchanged complete compiler records, foreign-source rejection and all four
source-provenance fixtures. Complete TAP plans and both output channels are retained;
missing inputs, incomplete plans and nested failures are distinguishing rejection
controls. Canonical CI gates this family closeout on the exact staged candidate. The
mixed twenty-contract proof now uses one shared action input. Its literal construction
includes a quoted row of all nine regex forms, every regex and statement form in
forward order, an ignored comment, then all twenty forms in reverse order. Unicode,
CRLF and Unicode whitespace remain in the original source. For each of three hash
seeds, the nine regex scans retain three syntactic matches each; the eleven statement
scans retain two original statements each. That is 49 event origins and 43 splitter
frames per input, with no origin inferred by searching equal raw text.

The independent oracle checks exact original arguments as well as spans. It distinguishes
an indexed child push from an unindexed push, call-return from bare return, declaration
from assignment, and each zero-argument gap helper. Public and private scans retain the
same values and dependency callback sequence. Every private origin refers to its original
event object and original argument object; the sidecar adds no public event fields.
Eight unchanged source/scanner/AST/order consumers pass 144 complete test groups,
including the existing callback, nested collector, opaque result, foreign-source and
caller-error guards. Actual full output channels and immutable source inputs are retained;
twenty distinguishing controls reject missing or altered occurrences, arguments, references,
callbacks, inputs and incomplete or failed results. The initial missing-test-path harness
failure stays recorded as incomplete evidence. A fresh immutable Git recurrence repeats all twenty contracts from the committed
mixed-proof boundary with no overlays. It independently validates the complete source
population and preserves the exact prior Toolbox channels under all three seeds, alongside
all eight original test plans, occurrence/argument/reference checks and foreign-source
guards. The exact staged canonical CI receipt gates BasicRules family closeout before
landing. Other scanner families still require their own producer frames and independent
composition before executable membership and source replacement can be repaired. This composition does not classify executable text,
repair comment semantics or activate source replacement.


These are compiler inspection examples, not recommended parsing actions. Each
contains one quoted syntactic occurrence followed by two equal real occurrences:

```spec
Top:: I { note="雪;my $x = call(Done)";
  my $x = call(Done);	my $x = call(Done) }
Done: /x/ I.return("child")
```

```spec
Top:: I { note="雪;gap_text( )";
  gap_text( );	gap_text( ) }
Done: /x/ I.return("child")
```

The captured action inputs use CRLF after the quoted assignment; the book displays
LF. That display normalization does not alter the retained compiler input or its
Unicode scalar position oracle. Private provenance also keeps the original event
object, rather than reconstructing it by matching equal raw text.

The earlier hash-key residual drain and its raw permutations remain historical evidence.
These exact sources return `ok` and `a` respectively, both natively and from independently
loaded emitted source in the measured before/after source-and-seed comparisons:

```spec
Top:: I { cb={|x,y| nested={|s,q| return(s) }; return(nested(x,y)) }; return(cb("ok","unused")) }
```

```spec
Top:: I { cb={|| if(false) { return("a") }; if(false) { return("b") }; return("a") }; return(cb()) }
```

For the second source, the top-level assignment and outer return precede the residual
`RETURN a`, `RETURN b`, `RETURN a`, then the two attached `IF` events. This ordering records
scanner precedence; it does not say those returns or branches were executed.

The current nine-source matrix preserves full ordered records across three controlled
seeds. Exact substitutions, parser dumps, emitted source, ASTs, metadata populations/counts
and native/fresh values match the before-owner observations. Fifteen current lowering traces
retain the measured source-cursor misses, ambiguous raw skips and single unmatched rewrites.
Those bounded controls do not establish arbitrary-overlap equivalence. Raw compatibility
results and process-specific host warning locations do not establish portable semantics.

Readiness still has separate known defects. This source returns its exact quoted value,
yet reports an extra `IF` event and three unresolved helpers:

```spec
Top:: I { return("return(inner); if(true)") }
```

Its typed argument is a string. The helper-looking contents must remain data; quoted-payload
repair is independently owned. The nested raw-expression reporting repair is explained below.
Stable event order alone does not repair those classifications. A working value cannot establish
portable readiness, and a false blocker must not be removed by hiding genuine raw source.

Literal contents must retain their data meaning during helper discovery, canonical-event
construction, lowering and unresolved-helper reporting. Recognizing the outer `return` does
not make the text inside its quoted argument executable. Diagnosis, a bounded repair and
independent closeout are tracked separately, including the earlier quoted primitive-rewrite
observations. Accepted quote syntax and genuine unsupported operands elsewhere in the action
retain their existing contracts while that work proceeds.

The historical quote diagnosis exposed this value defect:

```spec
Top:: I { return("set(counter, 2)") }
```

The intended result is the literal `set(counter, 2)`. Before compiler membership
selection, the primitive scan created a false `ASSIGN`, and residual lowering
changed the literal contents to `$counter = 2`. Compiler selection now excludes
that data occurrence and preserves the intended value. A mixed action must retain genuine executable assignments while
leaving an identical spelling inside data untouched.

For the quoted `if(true)` example above, the prior lowering trace reached a phantom
replacement, detected an unbalanced flow stack and returned the original action
text. That fallback explained the healthy literal value. Compiler selection now
excludes the false helper occurrence. The original nested `cat` and `matches`
controls also execute correctly on native and fresh emitted Perl; their earlier
fallback left unlowered host calls and failed both routes. Exact mixed-occurrence
replacement remains independently owned.

Unsupported-helper diagnostics also need source ownership:

```spec
Top:: I { return("LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER:substr") }
```

```spec
Top:: I { return(substr("abc")) }
```

The first action returns ordinary authored string data. The second uses an
unsupported helper arity and must remain blocked; its current lowering returns
`undef` through a compiler-owned diagnostic marker. Both currently contribute one
unresolved `substr` because diagnostics search marker text without origin information.
Ignoring every quoted string would erase the second action's genuine blocker.
These examples describe the measured Perl reference behavior and pending repair;
they do not admit unsupported syntax or establish another backend's behavior.

The historical diagnosis keeps unmodified arrays and streams under the `.0.6.0` checkpoint
prefix. The `.0.6.1` successor retains an exact before-owner module, source-identical
before/after public captures, independent occurrence-order oracles, complete TAP and current
traces. Its read-only reviewer rejects corrupted source/order/population/consumer evidence;
it never overwrites captures. The permanent regression is also invoked by Phase 0. Compiler
landing requires canonical acceptance of the exact staged candidate. Three fixed seeds are
named observations, not a probability estimate or another backend's admission.

## Reading portability diagnostics

Perl readiness reporting includes unsupported expressions nested inside recognized
helper statements. Arithmetic and comparison use call form.
These two exact measured sources illustrate the difference:

```spec
Top:: I { i=2; i=i+1; return(i) }
```

```spec
Top:: I { i=2; i=num_add(i,1); return(i) }
```

The first contains an unsupported raw `i+1` AST child. It retains host Perl
behavior and returns1 on both measured routes; the fresh emitted route also
reports bareword/numeric warnings. It now reports ready0/raw1/fallback0 and
exposes `i+1` as a raw dependency and portability blocker. The earlier
ready1/raw0/fallback0 observation remains historical diagnostic evidence.
The second uses the admitted helper and returns3 with no raw child.
Use canonical calls; infix source is not portable authoring.

The same reporting defect reaches deferred bodies:

```spec
Top:: I { cb={|i| i=i+1; return(i) }; return(cb(2)) }
```

Metadata now reports ready0/raw1/fallback0; actual invocation still fails with
`unsupported_codeblock_actionir` for `raw_perl`. Native context and fresh
generated-source errors expose that failure through their own public channels;
native handler evaluation also emits its normal failure trace. A ready flag
does not erase an observed unsupported body.

Data must also be distinguished from executable source. This measured ordinary
action returns ok, but the current AST classifies the comment as raw and reports
a false portability blocker:

```spec
Top:: I { # i=i+1; i < 1
 return("ok") }
```

Source-comment classification has a separate repair owner. This ordinary LF
case establishes no deferred/function comment support. The earlier quoted
string example likewise remains data despite phantom helper telemetry.

The historical diagnosis retains16 full sources/48 native-and-fresh pairs under
three named seeds and16 lowering traces. Its seven hidden raw dependencies are
now visible in rule-action diagnostics. Conditions may appear twice in serialized
ASTs because condition and argument fields share a node; that is one source
occurrence. Equal text at different spans or in different action units remains
separate. For example, this source has two raw expression occurrences, while
the displayed raw text contains `i+1` once:

```spec
Top:: I { i=2; i=i+1; i=i+1; return(i) }
```

`canonical_action_ir_fallback_count` keeps its top-level event meaning.
`raw_perl_dependency_count` adds uncovered nonempty `unsupported_expression`
occurrences to that existing fallback count. A raw-containing statement already
represented by a `RAW_PERL` event covers its child raw nodes; they are not counted
again. Raw display and blocker lists contain unique text rather than occurrence
counts. Existing canonical events and helper diagnostics keep their meanings.

`raw_perl_expression_dependencies` exposes each added occurrence as `source`,
`reason`, `source_span` with `start`/`end`, and `source_unit`.
`raw_perl_expression_source_units` records `kind`, `index`, and the diagnostic
unit's exact `source`; blind actions also record `target`. The span indexes that
recorded action-unit text, not the absolute `.spec` file. Normalized fluent units
may be derived text. Unit kinds distinguish lifecycle slots, action edges,
blind edges and AND-local actions; repeated units retain separate indices.
Both arrays are empty when there are no added expression dependencies.

Nested eager braces, attached calls and attached controls propagate their body
start into child ASTs. Success nodes and typed parse errors use Unicode-scalar
coordinates in the containing action unit, including leading spaces and CRLF.
Correcting those coordinates can change serialized AST payloads in substitutions,
parser dumps and emitted Perl; the executable source around those payloads,
node structure, values and runtime behavior retain their existing contracts.

Semantic rule markers also create compiler-owned lifecycle code:

```spec
Top::
 -> MoveTop

MoveTop: /foo/ /bar/ @mark(body_start)
```

This measured named mark keeps ready1/raw0. RuleIR records the exact generated
LE slot and source; only that matching chunk is excluded from added expression
scanning. An authored identical chunk in a later slot, or changed source in the
recorded slot, remains visible. Position markers `@move_pos`, `@capture_slice`
and `@capture_from_here` keep their existing raw1/fallback1/ready0 diagnostic;
generated ownership does not remove prior canonical fallback events. Their
canonical portability classification has a separate reconciliation task before
readiness closeout; runtime equivalence alone does not establish that contract.


Readiness reports unsupported source present in an action; it is not an execution
trace. These measured keyword calls remain unsupported:

```spec
fn id(value) { return(value) }
Top:: I { cb={|| return(id(value:"x")) }; return(cb()) }

```

```spec
fn pair(first,second) { return([first,second]) }
Top:: I { effects=[]; cb={|| return(pair({ push(effects,"bad"); return("x") },second:"y")) }; return(cb()) }

```

Their raw expression dependencies are `value:"x"` and `second:"y"`, respectively.
Both report ready0/raw1/fallback0. Native and fresh emitted execution retain the
typed `user_function_keyword_arguments_unsupported` error, with
`arguments_evaluated`0. The second control leaves `effects` empty: rejection
occurs before either operand executes. No keyword syntax is admitted by this
reporting change. Its source spans are18–27 and69–79 in the recorded I-action
units; those units include their original leading/trailing spaces.

A blind action's rewrite input includes a compiler-generated call assignment.
Only that caller separates its exact bridge from the diagnostic body. For this
measured source, the added dependency is `i+1`, indexed in ` return(i+1) `:

```spec
Top:: I { i=2 } => Done { return(i+1) }

Done:: I { return("child") }
```

Canonical blind calls remain raw-free. Authored text with the same spelling as the generated bridge
is retained in its diagnostic unit; the existing `assign_call` contract owns that supported wrapper.
A genuine adjacent `i+1` still blocks readiness and retains its authored offset. A mismatched blind
target retains the complete source unit rather than applying the generated-prefix separation.

Supported legacy contracts also matter: a raw whole-expression AST can describe
a statement already owned by an exact canonical helper contract. This measured
wrapper source retains ready1/raw0/fallback0:

```spec
Top::&
 /a/ -> Top { my $retv = call(Leaf); $retv = call(Leaf); push @Top, call(Leaf) }

Leaf:
 /a/ -> Leaf { return(1) }
```

Canonical ownership requires the exact statement and a sanctioned legacy contract;
it never blankets arbitrary descendants of an outer `return(...)`. Bare `return`
and `exit` payloads are inspected independently. This measured method return keeps
its canonical RETURN/CALL events, but its host map/reference operands report
ready0/raw2/fallback0:

```spec
Top::&
 /a/ -> Top .return ((map {lc} @IMATCH_LIST), \@Top, call(Leaf))

Leaf:
 /a/ -> Leaf { return(1) }
```

Existing ordinary assignment-expression lowering also supports grouped mutation
receivers. This measured source retains ready1/raw0 and its existing values:

```spec
Top::
 /x/ -> Done { set(value, "ok"); set(key, "stage"); return(array(items += value, copy(items), meta[key] = value, copy(meta), (items += "x").count(), (meta["last"] = value).count_keys())) }

Done::
 /[a-z]+/
```

The collector inspects the typed inner assignment and still exposes unsupported
inner values. It leaves grouped assignments inside deferred codeblocks raw: that
executor consumes the original AST and has no corresponding admission. This
reporting classification adds no syntax or runtime behavior.

The repair covers original rule-action and deferred-body ASTs. It does not scan
the function registry or claim a transitive function dependency count. Measured
referenced raw function bodies retain unresolved-helper guards; an unused raw
function does not newly block the rule. Comments and quoted helper-looking data
retain their separate repair owners. Shipped-spec descriptor census is source
compilation evidence, not full execution or syntax admission. Source-reference
compilation must use the exact decoded file text; passing a filename to `Get`
does not establish that file's readiness.

The diagnostic and repair checkpoints preserve original sources, full streams,
before-owner modules and independent fresh observations. The reporting change
leaves ASTs, lowering, emitted source and runtime behavior unchanged. Fixed seeds
are named observations, not a probability estimate. Canonical signoff is required
for landing; dispatcher/full composition and other-backend admission remain open.
