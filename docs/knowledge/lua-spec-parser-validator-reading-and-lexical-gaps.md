---
id: lua-spec-parser-validator-reading-and-lexical-gaps
title: Lua outer parser reading locates incomplete delimiters and lost literal state
answers:
  - "does Lua reject unclosed action blind and bare edge blocks"
  - "does Lua reject unfinished fluent argument parentheses"
  - "does a standalone unattached rule-body fluent execute in Lua"
  - "how does Lua attach fluent chains across physical lines"
  - "does Lua outer block parsing preserve regex braces"
  - "why does Lua compact regex brace code fail lifecycle validation"
  - "does Lua preserve quoted slashes and whitespace in inline rule headers"
  - "why did Lua division swallow a later regex after a semicolon"
  - "why does Lua read a same-line assignment inside an action block as a named regex"
  - "does Lua preserve quoted strings across physical block lines"
  - "why does a compact Lua fluent drop spaces inside a multiline argument"
  - "do Lua parser and loaded engine options reject false"
  - "what did Lua startup reading group 22 cover"
date: 2026-11-26
status: Lua braced and compact literals, origins, regex, EOF and fluent ownership focused-verified. Supported-carrier admission remains open.
tags: [lua, parser, validator, loader, lexical, startup]
evidence: "LUA-STARTUP-READING.1.22; clean activation 65bd10925c633f1cee80ab25f03f7afa94d8daf6. Three exact ranges /1,500 fragments /44,459 bytes; eight complete windows. Root99 and standalone109 assertions pass per installed host, 416 total; 88 complete observations agree across hosts. Lua .2.24 owns six bounded lexical repair/proof children, .2.8.11/.12 parser/loaded options and .2.1 stale guidance; startup .54.3 retains shared regex recurrence. All source remains unchanged."
reverify:
  - "Run the exact managed replay below; observed malformed-source acceptance is not desired behavior."
  - "bash tools/run_lua_project_data.sh puc lua/test/root_rule_selection_core_test.lua"
  - "bash tools/run_lua_project_data.sh luajit lua/test/root_rule_selection_core_test.lua"
  - "bash tools/run_lua_project_data.sh puc lua/test/standalone_lifecycle_block_contract_test.lua"
  - "bash tools/run_lua_project_data.sh luajit lua/test/standalone_lifecycle_block_contract_test.lua"
  - "bash tools/run_python_project_data.sh tools/check_root_rule_selection_contract.py"
  - "bash tools/run_python_project_data.sh tools/check_standalone_lifecycle_block_contract.py"
  - "Use the controlled PUC5.4.8 pair in lua-staged-diagnostic-hard-caps.md and run lua/test/outer_regex_brace_collection_test.lua through tools/run_lua_project_data.sh on both ABIs."
  - "Use the same runtime pair for lua/test/lifecycle_regex_brace_validation_test.lua on both ABIs."
  - "Run lua/test/inline_header_source_test.lua through tools/run_lua_project_data.sh on both ABIs."
  - "Run lua/test/division_regex_action_boundary_test.lua through tools/run_lua_project_data.sh on both ABIs."
  - "Run lua/test/same_line_block_dispatch_test.lua through tools/run_lua_project_data.sh on both ABIs."
  - "Run lua/test/unclosed_edge_block_test.lua through tools/run_lua_project_data.sh on both ABIs."
  - "Run lua/test/fluent_argument_boundary_test.lua through tools/run_lua_project_data.sh on both ABIs."
  - "Run lua/test/multiline_block_source_test.lua through tools/run_lua_project_data.sh on both ABIs."
  - "Run lua/test/compact_multiline_literal_test.lua through tools/run_lua_project_data.sh on both ABIs."
---

## Exact reading

The ordered group digest remains
`f110fc4919916a4df56b309d98b4b2be58b619c30100ddb99bcf4887022198c3`.

| Repository path | Inclusive LF range | Bytes | Range SHA-256 |
| --- | --- | ---: | --- |
| `lua/src/linkedspec/spec_loader.lua` | 433–539 | 3727 | `277b454371da6589bfed09da973a08de32ec9d144f612b564c4f634586587088` |
| `lua/src/linkedspec/spec_parser.lua` | 1–1250 | 36541 | `a4c2f2112256fe150a2e1e6ee2f814518214ad28dd22b585390f7b3bb436e60b` |
| `lua/src/linkedspec/spec_validator.lua` | 1–143 | 4191 | `f8ce44d632e9a5cb3b091f82e77547395b7f8e0610a449f74a02e8565bd365cb` |

All eight windows were read without truncation: loader433–539; parser1–200,
201–400,401–600,601–800,801–1000,1001–1250; validator1–143.
Loader and spec parser reading finish; validator reading stops in duplicate-label
validation. Cumulative coverage is 22/51 groups, 28,651 fragments /1,124,280 bytes
and 40 complete files plus the partial validator. The targeted diagnostic read
of validator514–565 below gives no advance coverage credit to group23.

## Comprehension and canonical reconciliation

The loader lazily imports the spec-owned function parser to avoid a module cycle,
composes parse/validate/compile stages and derives engine identity from the request.
Caller engine options are copied; callers cannot override loaded spec_name/spec_path.
Pipeline JSON retains stable stage/code/request/path/detail fields.

The source parser uses Unicode rule-label recognition, simple/bounded mode parsing,
permissive raw fallback, grouped selectors and explicit/bare edge normalization.
Regex and quoted-parenthesis extraction preserve balanced compact literal arguments.
Header/body collection, attached when/otherwise, lifecycle/plain shorthand, markers
and fluent continuations compose typed body nodes. Strict source/source-id UTF-8
checks precede parsing. Empty/comment-only envelopes remain valid parser output so
validation owns no_rules_defined. The validator prefix defines typed errors,
reserved runtime symbols, lifecycle names and Unicode label checks before duplicates.

Retrieved [[lua-core-spec-parser]], [[lua-root-rule-selection-core]],
[[lua-staged-function-body-registry]], [[dart-spec-lexical-boundary-defects]],
[[julia-spec-lexical-boundary-defects]] and [[rust-body-parser-lexical-boundary-defects]]
before targeted reconciliation. Existing .2.1 gains the core parser card's historical
60/60 gate described as current; no old card or source is rewritten in this leaf.

## Incomplete outer delimiters

With Done defined first as `/x/`, these Top handler fragments reach EOF without a
closing brace yet compile and return7 on input `x`:

```text
-> Done { return(7)
=> Done { return(7)
Done { return(7)
```

`consume_block`391–443 returns accumulated code at EOF even if depth is nonzero.
The action/blind/bare adapters retain only their edge prefix as source, so the
normalized body has `return(7)` and no evidence of the missing outer close.
Lifecycle validation examines only CodeBlockBodyElementKind. The closed action
twin returns7; explicit `I {` and shorthand `{` EOF controls retain their outer
source and correctly fail unmatched-open validation. New .2.24.1 owns complete
edge block rejection without weakening those existing positive rejection controls.

`parse_fluent_chain`314–337 has another lossy fallback: failed parenthesis extraction
creates an empty-argument call and returns an empty remainder. Unfinished
`-> Done.return(7`, `=> Done.return(7` and `Done.return(7` compile to `return()`;
their observed runtime value is null with matched=true. `I.return(7` falls back to
a lifecycle marker plus body fluent and also compiles; that and a body-only
`.return(7` return null with matched=false. The balanced action twin returns7.
.2.24.2 owns all five source routes and continuation handling, preserving the
working compact quoted-opening/closing-parenthesis and whitespace controls.

## Regex braces: two independent boundaries

`I { return(matches("}", /}/)) }` becomes partial code
`return(matches("}", /` and raw `/)) }`; the grouped `/(})/` twin similarly
retains only the opening parenthesis before a raw suffix. Both fail ordinary
compilation after the outer parser has already truncated the action.
`scan_braces`368–389 handles quotes but has no regex state; .2.24.3 owns collection.

The compact `I.return(matches("}", /}/))` preserves the complete action text,
then fails with one unmatched close. `spec_validator.lua`514–536 counts braces
outside quotes without regex state, and539–561 applies that count to lifecycle
code/source. .2.24.4 owns this separate validation boundary. The diagnostic source
read does not complete the queued validator suffix. Shared startup .54.3 now
requires both Lua repairs alongside the existing backend owners and retains exact
public/carrier recurrence. No fresh other-backend result is claimed here.

`matches("x", /x/)` returns true. A plain quoted `"}"` return succeeds. Passing
`"}"` as the pattern to matches returns false, as required by the retrieved
[[lua-helper-regex-matches]] typed-regex contract and public helper catalog350–357:
`compile_helper_regex` rejects values without its private regex identity before
native compilation. This is a non-regex operand control, not a new matches defect
or evidence that quoted strings are portable replacement patterns.

## Multiline quoted text

For actual newlines inside quoted text, compact `I.return("a\nb")` and
`I.return("a\n}b")` retain the full code and return those exact strings.
Equivalent braced block collection loses quote state at the physical line boundary.
The `}b` case closes the outer block inside the string, leaving partial
`return("a` and raw `b") }`; compilation reports that tail at original line2
although it came from line3. The brace-free multiline twin retains an extra outer
`}` in its code, compiles as raw_perl ActionIR and fails at execution.

`scan_braces` starts each physical line with no retained quote state; consume_block
calls it independently per line. On the continuation line, a real closing string
quote is treated as a new opening quote, or an earlier `}` is treated as structural.
.2.24.5 owns quote/escape state across lines, exact string content and remainder
line attribution. .2.24.6 composes independent source/AST/diagnostic/carrier proof
for all five lexical repair leaves. Compact twins establish current multiline
string support; this does not propose new syntax or modify string semantics.

## Parser and loaded-engine option defaults

The historical `parse_spec` and loaded-engine function/method forms accepted false options after
`or {}` at spec_parser1182 and spec_loader489/507. Omitted/empty options pass,
true/zero/text retain typed parse or loader errors. Parsed rule count remains1 and
loaded execution remains7 for successful controls. The exact loaded fixture is
repository-local and contains one zero-regex Top -> Done returning7 plus Done `/x/`.
Existing .2.8 gains implementation .2.8.11 and independent route proof .2.8.12,
preserving derived identity and valid option fields.

`.2.8.11` now defaults only nil at the parser and both loaded-engine owners.
The native pipeline group in `lua/test/run.lua` reproduces three false
acceptances before the repair on PUC Lua 5.4.8 and LuaJIT. It then checks the
typed parser error and exact loader message. The same group retains source
IDs, named and exact-path engine identities, caller options and successful
loaded function execution. The adjacent typed pipeline and shared-emitter
groups pass unchanged. Independent caller verification remains `.2.8.12`-owned.

## Proof scope and exact replay

Unchanged root99 and standalone109 assertions pass per installed PUC5.5.1 and
LuaJIT host, 416 total. The 88 complete new observations comprise26 parser cases
and18 option cases per host; decoded payloads agree completely. They are separate
from declared suite assertion counts. New boundary observations exercise direct
native compilation/runtime and loaded option aliases, not fresh malformed-source
reconstructed/generated/emitted/CLI/MCP routes. No reference, full CI, dependency
build or supported-PUC5.4 admission is newly claimed. Earlier PUC observation
failures and all repair prerequisites remain unchanged.
Neutral root passes7 complete /0 pending /54 mutations; standalone passes9 placements,
4 duplicate forms,6 ownership cases,3 malformed twins,6 runtime routes and14 mutations.
Those ledgers remain governance, not fresh six-runtime execution.

The initial23 source cases were retained; three compact-multiline/quoted-text controls
were added after the braced multiline outcomes required isolation. Both complete
26-case payloads were rerun and verified. No source or permanent consumer changed.

```bash
bash tools/project_data_run.sh python3 - <<'LUA_SPEC_PARSER_READING_22'
from pathlib import Path
root=Path('.linkedspec-data/scratch/lua122')
root.mkdir(parents=True,exist_ok=True)
(root/'parser-boundaries.lua').write_text('local ls=require("linkedspec");local json=ls.json;local rows=json.array()\nlocal cases={\n {"multiline_compact",\'Top::\\n I.return("a\\nb")\\n\'},\n {"multiline_compact_brace",\'Top::\\n I.return("a\\n}b")\\n\'},\n {"quoted_text",\'Top::\\n I { return("}") }\\n\'},\n {"compact_open",\'Top::\\n I.return("(")\\n\'},\n {"compact_close",\'Top::\\n I.return(")")\\n\'},\n {"compact_space",\'Top::\\n I.return ("ok")\\n\'},\n {"regex_brace",\'Top::\\n I { return(matches("}", /}/)) }\\n\'},\n {"regex_grouped",\'Top::\\n I { return(matches("}", /(})/)) }\\n\'},\n {"regex_compact",\'Top::\\n I.return(matches("}", /}/))\\n\'},\n {"regex_plain",\'Top::\\n I { return(matches("x", /x/)) }\\n\'},\n {"quoted_brace",\'Top::\\n I { return(matches("}", "}")) }\\n\'},\n {"lifecycle_closed",\'Top::\\n I { return("ok") }\\n\'},\n {"lifecycle_eof",\'Top::\\n I { return("ok")\\n\'},\n {"shorthand_eof",\'Top::\\n { return("ok")\\n\'},\n {"action_closed",\'Done:\\n /x/\\nTop::\\n -> Done { return(7) }\\n\'},\n {"action_eof",\'Done:\\n /x/\\nTop::\\n -> Done { return(7)\\n\'},\n {"blind_eof",\'Done:\\n /x/\\nTop::\\n => Done { return(7)\\n\'},\n {"bare_eof",\'Done:\\n /x/\\nTop::\\n Done { return(7)\\n\'},\n {"action_fluent_closed",\'Done:\\n /x/\\nTop::\\n -> Done.return(7)\\n\'},\n {"action_fluent_eof",\'Done:\\n /x/\\nTop::\\n -> Done.return(7\\n\'},\n {"blind_fluent_eof",\'Done:\\n /x/\\nTop::\\n => Done.return(7\\n\'},\n {"bare_fluent_eof",\'Done:\\n /x/\\nTop::\\n Done.return(7\\n\'},\n {"lifecycle_fluent_eof",\'Top::\\n I.return(7\\n\'},\n {"body_fluent_eof",\'Top::\\n .return(7\\n\'},\n {"multiline_quote",\'Top::\\n I { return("a\\n}b") }\\n\'},\n {"multiline_quote_control",\'Top::\\n I { return("a\\nb") }\\n\'},\n}\nfor _,case in ipairs(cases) do\n local row=json.harray({case=case[1],source=case[2]});local ok,spec=pcall(ls.parse_spec,case[2]);row.parsed=ok\n if ok then\n  row.ast=ls.spec_ast.to_json(spec);local compiled_ok,compiled=pcall(ls.compile_spec,spec);row.compiled=compiled_ok\n  if compiled_ok then local ran,result=pcall(function()return ls.runtime_parse(ls.runtime_engine(compiled),"x")end);row.ran=ran\n   if ran then row.value=result.value;row.matched=result.matched else row.runtime_error=tostring(result)end\n  else row.compile_error=tostring(compiled) end\n else row.parse_error=tostring(spec)end\n rows[#rows+1]=row\nend\nio.write(json.encode(rows),"\\n")\n')
(root/'option-boundaries.lua').write_text('local ls=require("linkedspec");local json=ls.json;local rows=json.array()\nlocal loaded=ls.load_and_compile_spec(ls.path_spec_request("loaded.spec"),ls.spec_load_options({cwd=".linkedspec-data/scratch/lua122"}))\nlocal operations={\n {"parse",function(o)return #ls.parse_spec("Top::\\n I { return(7) }\\n",o).rules end},\n {"loaded_function",function(o)return ls.runtime_parse(ls.create_loaded_spec_engine(loaded,o),"x").value end},\n {"loaded_method",function(o)return ls.runtime_parse(loaded:create_engine(o),"x").value end},\n}\nfor _,op in ipairs(operations)do for _,case in ipairs({{"absent"},{"empty",{}},{"false",false},{"true",true},{"zero",0},{"text","wrong"}})do\n local ok,value=pcall(op[2],case[2]);rows[#rows+1]=json.harray({operation=op[1],case=case[1],ok=ok,value=ok and value or json.null,error=ok and json.null or tostring(value)})\nend end\nio.write(json.encode(rows),"\\n")\n')
(root/'loaded.spec').write_text('Top::\n -> Done { return(7) }\nDone:\n /x/\n')
(root/'verify-parser.py').write_text('from pathlib import Path\nimport json\nroot=Path(\'.linkedspec-data/scratch/lua122\')\nrows={h:json.loads((root/(\'parser-\'+h+\'.json\')).read_text()) for h in [\'puc\',\'luajit\']}\noptions={h:json.loads((root/(\'options-\'+h+\'.json\')).read_text()) for h in [\'puc\',\'luajit\']}\nassert rows[\'puc\']==rows[\'luajit\'] and options[\'puc\']==options[\'luajit\']\nvalues={\'multiline_compact\':\'a\\nb\',\'multiline_compact_brace\':\'a\\n}b\',\'quoted_text\':\'}\',\'compact_open\':\'(\',\'compact_close\':\')\',\'compact_space\':\'ok\',\'regex_plain\':True,\'quoted_brace\':False,\'lifecycle_closed\':\'ok\',\'action_closed\':7,\'action_eof\':7,\'blind_eof\':7,\'bare_eof\':7,\'action_fluent_closed\':7,\'action_fluent_eof\':None,\'blind_fluent_eof\':None,\'bare_fluent_eof\':None,\'lifecycle_fluent_eof\':None,\'body_fluent_eof\':None}\nerrors={\'regex_brace\':"SpecValidationException: rule \'Top\': unrecognized body syntax at line 2: /)) }",\'regex_grouped\':"SpecValidationException: rule \'Top\': unrecognized body syntax at line 2: )/)) }",\'regex_compact\':"SpecValidationException: rule \'Top\' has unbalanced braces: 1 unmatched close",\'lifecycle_eof\':"SpecValidationException: rule \'Top\' has unbalanced braces: 1 unmatched open",\'shorthand_eof\':"SpecValidationException: rule \'Top\' has unbalanced braces: 1 unmatched open",\'multiline_quote\':"SpecValidationException: rule \'Top\': unrecognized body syntax at line 2: b\\") }"}\nfor host,data in rows.items():\n assert len(data)==26 and len({r[\'case\'] for r in data})==26\n by={r[\'case\']:r for r in data};assert set(by)==set(values)|set(errors)|{\'multiline_quote_control\'}\n for name,r in by.items():\n  assert r[\'parsed\'] is True and r[\'ast\'][\'source_id\']==\'inline\' and r[\'ast\'][\'functions\']==[]\n  top=[rule for rule in r[\'ast\'][\'rules\'] if rule[\'header\'][\'label\']==\'Top\'];assert len(top)==1 and top[0][\'header\'][\'is_top\'] is True\n  body=top[0][\'body\'];kinds=[e[\'kind\'] for e in body]\n  if name in errors:\n   assert r[\'compiled\'] is False and r[\'compile_error\']==errors[name] and \'ran\' not in r and \'value\' not in r\n  else:\n   assert r[\'compiled\'] is True\n   if name==\'multiline_quote_control\':\n    assert r[\'ran\'] is False and r[\'runtime_error\']=="RuntimeInterpreterException: unsupported runtime ActionIR kind \'raw_perl\'"\n    assert kinds[0][\'code\']==\'return("a\\nb") }\'\n   else:\n    assert r[\'ran\'] is True and r[\'value\']==values[name] and r[\'matched\']==(name not in [\'lifecycle_fluent_eof\',\'body_fluent_eof\'])\n  if name in [\'action_eof\',\'blind_eof\',\'bare_eof\']:\n   assert len(body)==1 and kinds[0][\'code\']==\'return(7)\' and \'{\' not in body[0][\'source\']\n  if name in [\'action_fluent_eof\',\'blind_fluent_eof\',\'bare_fluent_eof\',\'lifecycle_fluent_eof\',\'body_fluent_eof\']:\n   calls=kinds[-1].get(\'fluent_chain\',kinds[-1].get(\'calls\'));assert calls==[{\'args\':\'\',\'method\':\'return\'}]\n  if name in [\'regex_brace\',\'regex_grouped\']:\n   assert kinds[0][\'code\']==(\'return(matches("}", /\' if name==\'regex_brace\' else \'return(matches("}", /(\')\n   assert kinds[1]=={\'kind\':\'raw\',\'text\':\'/)) }\' if name==\'regex_brace\' else \')/)) }\'}\n  if name==\'regex_compact\':assert kinds[0][\'code\']==\'return(matches("}", /}/))\' and len(body)==1\n  if name==\'multiline_quote\':assert kinds[0][\'code\']==\'return("a\' and kinds[1]=={\'kind\':\'raw\',\'text\':\'b") }\'} and body[1][\'line\']==2\n for r in options[host]:\n  valid=r[\'case\'] in [\'absent\',\'empty\',\'false\'];assert r[\'ok\']==valid\n  if valid:assert r[\'value\']==(1 if r[\'operation\']==\'parse\' else 7) and r[\'error\'] is None\n  else:assert r[\'value\'] is None and r[\'error\']==(\'SpecParseException(line 1): parse options must be a table\' if r[\'operation\']==\'parse\' else \'SpecLoaderError: loaded spec engine options must be a table\')\n assert len(options[host])==18\nprint(\'PASS 88 complete two-host observations: 52 parser/compiler/runtime cases and 36 parser/loaded-engine option cases; exact lexical failures and valid controls retained.\')\n')
LUA_SPEC_PARSER_READING_22
bash tools/run_lua_project_data.sh puc .linkedspec-data/scratch/lua122/parser-boundaries.lua > .linkedspec-data/scratch/lua122/parser-puc.json
bash tools/run_lua_project_data.sh luajit .linkedspec-data/scratch/lua122/parser-boundaries.lua > .linkedspec-data/scratch/lua122/parser-luajit.json
bash tools/run_lua_project_data.sh puc .linkedspec-data/scratch/lua122/option-boundaries.lua > .linkedspec-data/scratch/lua122/options-puc.json
bash tools/run_lua_project_data.sh luajit .linkedspec-data/scratch/lua122/option-boundaries.lua > .linkedspec-data/scratch/lua122/options-luajit.json
bash tools/project_data_run.sh python3 .linkedspec-data/scratch/lua122/verify-parser.py
```

The preservation audit retains 1,397 prior source/card/decision/history files and
2,518 of 2,524 prior task nodes exactly; only six explicitly owned reading/repair
records change. Exactly nine pending repair nodes are added. All 78 prior known
limitation headings remain, with three new headings; the parked authoring tree,
prior chronology and all 99 Lua source files stay byte-identical. All four embedded
payloads equal the executed files, and exact range hashes plus the independent
99-file/51-group coverage replay pass at 22 read groups.

Knowledge regeneration reports 1,108 facts /8,880 keys. Memory remains 60 lines;
change/engineering hot logs are 368/298 lines (25,779/22,348 bytes), without required
rollover. Memory, both histories, whitespace and rendered book checks pass.
The existing search-index warning is 10,094,701 bytes and stays startup .41.9-owned.
Normal doctrine hooks govern this focused landing; no canonical CI or push is claimed.

## Lua outer regex collection (LUA-STARTUP-READING.2.24.3.1)

The outer parser shares the action scanner's slash operand decision and skips
only closed regex ranges. A continued regex retains its closing line and byte
offset. Physical whitespace inside the operand stays in the captured code,
including trailing bytes on the first line. Indentation outside literals retains
the existing normalization. A possibly closed block cannot take the first slash
of a following rule to finish an unfinished pattern.
A block on the final closing line remains executable even when the previous
multiline block advances the file cursor beyond that line.

If the regex-aware scan cannot find a structural block close, the existing
capture supplies the malformed-source record. This preserves the previously
rejected EOF cases while separate edge and lifecycle EOF repairs are pending.
At the outer-capture preimage the legacy validator counted regex braces. On
PUC5.4.8, a programmatic initial block with source `I { return(matches("}", /}/))`
falsely validated after its final structural close was removed. The direct
source parser reported the leftover `/))`.

The 25 outer cases pass on LuaJIT and the verified repository-local PUC5.4.8
interpreter/headers. The exact `7e6d0a859` parser and action modules yield 15
failures and 10 healthy cases on each host. Standalone109, whole-token166 and
root99 pass on both. The test is reachable from `lua/test/run.lua`. The mdBook
renders and its exact action example returns `true` on both primary CLI probes.
Default toolchain selection and whole Lua conformance remain `.2.2`-owned.

The inline header and action scanner have independent source boundaries. Their
focused repairs are recorded below under `.2.24.7` and `.2.24.8`.

## Lifecycle validation (LUA-STARTUP-READING.2.24.4.1)

The validator skips complete regex operands with the parser's literal scan and
existing action context. It still selects authored source for outer braces and
action code for compact lifecycle blocks. Each block has its own brace count.
A close before an opener remains unmatched. Separate malformed blocks cannot
cancel each other's errors. The parsed EOF carrier stays stable while edge EOF
repair `.2.24.1` remains open.

The preimage fails 16 of 21 cases on both hosts. It rejects valid brace operands
in all seven compact lifecycle kinds and falsely accepts assembled missing and
extra structural braces. It also accepts a reversed pair and canceling errors
across two different lifecycle blocks. The repaired validator passes all 21,
including JSON restoration and trace-enabled calls. Both hosts pass outer25
and the 374 directly related assertions. The four exact book examples execute
on the controlled PUC5.4.8 interpreter and headers and on LuaJIT. Independent
carrier `.2.24.6`, default toolchain `.2.2` and shared `.54.3` admission remain.

## Inline header source (LUA-STARTUP-READING.2.24.7)

`parse_header_fields` scans the candidate rule mode until horizontal whitespace
or the first slash. When `parse_mode` rejected that candidate, `parse_header`
joined the two slices with a new space. For a slash in an action, that could
insert a byte or collapse authored spaces inside a literal. The fallback now
uses the original substring starting at the first byte after header indentation.
Recognized modes keep their existing token and remainder handling.

On both PUC Lua 5.4.8 and LuaJIT, the clean preimage has six failing and eight
passing cases. The inline `matches` example returns `false` on the preimage.
Its separate-body twin returns `true`. All 14 cases now pass on each host,
including header and action source plus relevant values on native and restored
SpecFile inputs. Validator21, outer25 and direct374 pass per host, and the exact
book example returns `true` through the primary CLI on both. The book renders.
Exact closed Lua .1.25 verification reconstructs from its declaration/trace card.
The shared lexical admission remains open.

## Division and later regex operands (LUA-STARTUP-READING.2.24.8)

`regex_closer_follows_group` previously interpreted the first unescaped slash
after a balanced group as its closing delimiter if the following byte was valid
action punctuation. The opener in `a = /(8, 2); return([a, matches("}", /}/)])`
therefore swallowed the statement separator. The newline twin parsed and ran.
The same problem affected adjacent arguments and carriage returns.

The action scanner now checks whether the putative closer is itself an operand
start with a complete delimiter and valid continuation. Consecutive candidate
slashes are resolved from the first unambiguous boundary so an existing grouped
pattern can precede several other patterns. The lookahead ends at a physical
line break, and action context recognizes a semicolon as an operand boundary.
The outer collector and validator use the same scanner decision.

The exact activation source fails eight of 19 cases on PUC Lua 5.4.8 and LuaJIT.
Both hosts now pass all 19, including exact parsed operands, edge code and
runtime values, plus the header, validator, outer, direct and numeric controls.
The book builds and its exact edge example returns `[4,true]` through both CLIs.
Exact closed Lua .1.26 verification reconstructs from its Unicode card.

## Named-slot dispatch (LUA-STARTUP-READING.2.24.9)

`Top:: I { a = /(8, 2); return(a) } /x/` is parsed as a named regex with
slot `I { a` on both hosts. Moving the assignment to the following physical
line runs and returns `4`. In `parse_single_element`, the named regex matcher
runs before block dispatch. Its `parse_regex_element` branch takes any
nonempty prefix before `=` as the slot label and then sees the assignment's
slash as the pattern opener. Action edges with the same source also lose their
block.

A regex candidate whose proposed name contains a block opener now yields
to normal block dispatch. If no member parser claims it, the candidate
still reaches the typed invalid-slot validation. Ordinary and Unicode names,
including names that resemble lifecycle markers, retain their original dispatch.

On PUC Lua 5.4.8 and LuaJIT, the exact preimage fails six of 17 cases. Both
hosts now pass all 17, including source and value through SpecFile restoration.
The direct dependents, 392 gap and 112 slot-identity assertions pass per host.
The exact book example returns `4` through both CLIs, and the book renders.
Exact closed Lua .1.27 verification reconstructs from its Unicode card.
Edge EOF and broader lexical admission have separate `.2.24.1` and `.2.24.6` owners.

## Edge and attached handler EOF (LUA-STARTUP-READING.2.24.1.1)

The collector now requires a structural close before returning action, blind,
bare and attached `when` or `otherwise` blocks. The edge path previously lost
the opening delimiter while retaining executable code. The attached handler
path generated a closing brace even when its authored block was unfinished.
Both cases now raise the typed parse error for the original opening line.
The regex-aware scan respects literal closing braces. The existing authored
validation path still handles explicit and standalone lifecycle EOF.

The exact preimage has 13 failures and nine healthy controls on both hosts.
All 22 cases now pass on PUC Lua 5.4.8 and LuaJIT, with direct dependents.
The exact book example raises the expected parse error, fails the primary CLI
with exit status 1, and returns `true` once its structural brace is supplied.
The book renders. Closed `.1.28` reading verification reconstructs from its
Unicode card. Full default toolchain and carrier admission remain open.

## Fluent argument boundaries (LUA-STARTUP-READING.2.24.2.1)

An incomplete fluent now raises a parse error at the line where its call starts.
The old failure branch replaced the argument with an empty string and reported
an empty remainder. Action, blind, bare, lifecycle, body, attached condition
and later action-continuation calls use the same diagnostic. Lifecycle parsing
still tries its physical continuation lines before reporting the error.

Fluent parenthesis extraction also uses the shared action regex decision.
The old unconditional slash scan treated division as the start of a regex
and could borrow a later rule or argument slash. Both `I.return(/(8, 2)) /x/`
and the nested division/regex example now produce the expected values.
Authored empty calls and quoted or regex parentheses keep their syntax.

The exact preimage fails 13 of 22 cases on both hosts. The repaired parser
passes all 22 on PUC Lua 5.4.8 and LuaJIT, including direct dependents. The
book's compact division returns `4`, and its malformed twin has the exact API
diagnostic and primary CLI exit 1. The book renders. Closed `.1.29` and `.1.30`
verification reconstructs from their original Knowledge cards.

## Unattached body fluent intake (LUA-STARTUP-READING.2.24.10)

Before the repair, `Top:: /x/ .return(7)` retained a
`FluentChainBodyElementKind` with argument `7` in the parsed and compiled
body. `compile_rule` recorded that body node without an action payload.
On both Lua hosts, the input `x` matched with a null value, as with the call
omitted. The lifecycle twin
`Top:: I.return(7) /x/` returns `7`. The Perl CLI returns its default `0` for the
unattached source. The public grammar documents attached edge and lifecycle
fluent placements.

The old paragraph collector handled only action edges and could append
methods to an edge whose explicit block code already took precedence.
Header edges, blind and bare edges, split lifecycle markers and method
lines with following members went through the detached body adapter.
That adapter preserves the AST method but the compiler emits no action.

`.2.24.10` collects the chain while reading the owning unbraced member.
The same reader handles inline headers, physical continuation lines,
multiline arguments and the origin of following members. Action and
lifecycle `.when` handlers can start on a continuation line. Closed
blocks and intervening comment lines terminate ownership. Perl confirms
the whitespace join and following-member grammar on action and bare
examples. Lua blind execution follows its own existing same-line result.

Any remaining detached `FluentChainBodyElementKind` fails normal source
validation at its own line. The parsed and JSON-restored nodes remain
inspectable. The first raw syntax error still wins over a detached prefix,
preserving whole-token rejection. Explicit `validate_source=false` still
bypasses validation.

The exact preimage fails 12 of 35 authored cases per host. Current PUC5.4.8
and LuaJIT pass all 35 with native and JSON-restored trees, plus the revised
whole-token and Unicode checks and the directly dependent parser suites.
Both book examples return `7` on both CLIs. The detached example exits
1 with the CLI's existing generic compilation message. The book renders.

## Multiline braced literals (LUA-STARTUP-READING.2.24.5.1)

The brace scanner now carries the open quote and resumes after its actual
close. Opening-line trailing space, physical line endings and indentation
inside the literal survive capture. Whitespace outside continued literals
keeps the existing normalization. The regex continuation uses the same
line-preservation conditions.

Header and paragraph bodies now share one member loop. The loop tracks the
line of the current member and the next unread physical line independently.
A closing-line sibling can open another block, even with the same spelling
as the preceding opener. Raw suffix diagnostics and accepted siblings use
the closing line. The opening line remains on the block itself.

The exact preimage fails 14 of 16 cases on both hosts. All 16 pass after the
repair with direct checks, gap392 and slot112 per host. Source and values survive JSON
restoration. The exact book example returns `"alpha\n  }beta"` through both
CLIs and retains the following regex on line 2. The book renders. Closed
`.1.31` and `.1.32` verification reconstructs from their original cards.

## Compact multiline literals (LUA-STARTUP-READING.2.24.5.2)

In the preimage on both hosts, `I.return("a\n }b") /x/` loses the space on
line 2. `lifecycle_fluent_code` trims continuation lines before lexing the
argument. An incomplete pattern also exposes its internal parentheses to
the fluent delimiter scan.

The collector now appends authored continuation lines and restores the
opening-line tail. It waits for the closing slash of a recognized regex.
The final argument scan copies complete literals verbatim and normalizes
ordinary whitespace around physical line breaks. It can finish a later
multiline call after a bare method. This preserves normal division and
indentation, including when a partial slash initially looks ambiguous.

The exact preimage fails 14 of 16 cases on both hosts. All 16 now pass on
PUC Lua 5.4.8 and LuaJIT with the direct lexical and 374 direct assertions.
Native and JSON-restored source and values match. The exact compact and
braced book example values agree, and the following regex is on line 2.
The book renders. Closed `.1.33` verification reconstructs from its MCP card.
Unattached fluent admission remains `.2.24.10`-owned.

## Exact closed LUA-STARTUP-READING.1.22 detail

These fields preserve the accepted historical reading and intake.

```text
  Comprehension: Loaded parse/validate/compile composition and copied derived identity; Unicode headers/modes, literal scanners, grouped selectors, body/inline collection, lifecycle shorthand/attached controls and fluent fallback; typed validator errors, runtime reservations and label checks. Supplemental diagnostic validator514–565 reading grants no advance group23 credit.
  Findings: .2.24 decomposes EOF, fluent, regex collection, regex validation and multiline quote repair plus independent proof; .2.8.11/.12 own parser/loaded options. Shared .54.3 and stale guidance .2.1 retain exact extensions. Valid compact literal/space controls and typed matches rejection remain intact.
  Verification: Lua .1.22 completes loader and spec parser reading and reads the validator prefix in eight complete windows: 1,500 fragments /44,459 bytes; cumulative 22/51, 28,651 fragments /1,124,280 bytes. All 99 Lua sources remain baseline-identical; 40 files are fully read. Root99 and standalone109 assertions pass per installed host, 416 total. The 88 complete observations locate unfinished edge blocks, argument-erasing fluents, distinct outer/validator regex handling and multiline quote-state loss under .2.24 with six bounded repair/proof children. Parser/loaded-engine false options extend .2.8.11/.12; .2.1 retains stale guidance and shared .54.3 now includes Lua regex recurrence. Neutral root7/0/54 and standalone14 mutations pass as governance. All twenty-four Lua repair roots and earlier failures remain open. Next .1.23 reads the validator suffix and staged AST enrichment prefix; named arguments and startup/ADR0118 prerequisites remain unchanged. Exact preservation, memory, Knowledge, both histories, rendered book and normal hooks govern this reading/evidence commit.
```

# Exact closed .1.22 physical reading field

```text
  Physical reading: All eight windows consumed without truncation: loader433–539; parser1–200,201–400,401–600,601–800,801–1000,1001–1250; validator1–143. The three ranges total 1,500 fragments /44,459 bytes. Exact scope, comprehension and replay live in docs/knowledge/lua-spec-parser-validator-reading-and-lexical-gaps.md.
```

# Exact closed .2.8.11 acceptance field

```text
  Acceptance: Use absent-only option normalization in parse_spec and both loaded engine wrappers; preserve source_id validation, trace identity, loaded-derived spec_name/spec_path and caller option copies. Retain valid omitted/empty and field values, typed parse/loader errors and successful parser behavior.
```
