local ls = require("linkedspec")

local passed, failed = 0, 0
local function check(name, body)
  local ok, failure = pcall(body)
  if ok then
    passed = passed + 1
  else
    failed = failed + 1
    io.stderr:write(name, ": ", tostring(failure), "\n")
  end
end

local function parse(source)
  return ls.parse_spec(source)
end

local function run(spec, input)
  return ls.runtime_parse(ls.runtime_engine(ls.compile_spec(spec)), input).value
end

for _, newline in ipairs({ "\n", "\r", "\r\n" }) do
  local label = newline == "\n" and "LF" or newline == "\r" and "CR" or "CRLF"
  check("regex after comment " .. label, function()
    local block = ls.parse_action_block("# note" .. newline .. "/(x)#y/ # note")
    assert(#block.statements == 1 and block.statements[1].source == "/(x)#y/")
    assert(block.statements[1].expr.kind == "regex")
  end)

  check("comment statement spans " .. label, function()
    for _, gap in ipairs({ "", " ", "; " }) do
      local first = 'name="é#🦀"'
      local prefix = "# intro" .. newline .. first .. gap .. "# } ; 🦀" .. newline
      local source = prefix .. "return(name) # eof"
      local block = ls.parse_action_block(source)
      assert(block.source == source and #block.statements == 2)
      local assignment, result = block.statements[1], block.statements[2]
      assert(assignment.source == first and result.source == "return(name)")
      assert(result.expr.name == "return")
      -- One é and two supplementary characters account for seven extra bytes.
      assert(result.source_span.start == #prefix - 7)
      assert(result.source_span["end"] == #prefix - 7 + #"return(name)")
    end
  end)

  check("commented edge through carriers " .. label, function()
    local source = 'Top::\n /x/ -> Top {\n  name="ok" # ignored }' .. newline .. '  return(name)\n }\n'
    local spec = parse(source)
    local document = ls.json.decode(ls.json.encode(ls.spec_ast.to_json(spec)))
    local restored = ls.spec_ast.from_json("SpecFile", document)
    assert(run(spec, "x") == "ok" and run(restored, "x") == "ok")
    local compiled = ls.compile_spec(restored)
    local plan = ls.build_generated_rule_plan(compiled)
    assert(ls.execute_generated_parser_v2(compiled, plan, "x", "comment.spec") == "ok")
    local loader = loadstring or load
    local generated = assert(loader(ls.emit_lua_source_v2(compiled, "comment.spec")))()
    assert(generated.execute("x") == "ok")
  end)
end

check("standalone comment and statement", function()
  assert(#ls.parse_action_block("# only").statements == 0)
  local statement = ls.parse_action_statement("  return(name) # result")
  assert(statement.source == "return(name)" and statement.source_span.start == 2)
end)

for _, case in ipairs({
  { "nested", 'if(true) { # } ) ; " /\n name="ok" # {\n return(name)\n}', "ok" },
  { "literal", 'name="a\n  # }b" # }\nreturn(name)', "a\n  # }b" },
  { "division", "name=/(14,2) # note\nrx=/x/\nreturn(name)", 7 },
  { "regex", 'rx=/(x)#y/ # }\nreturn(matches("x#y", /(x)#y/))', true },
}) do
  check("comments " .. case[1], function()
    assert(run(parse("Top:: I {\n" .. case[2] .. "\n}\n /x/"), "x") == case[3])
  end)
end

check("attached comments keep their line break", function()
  for _, condition in ipairs({ true, false }) do
    local source = "Top:: I.when(" .. tostring(condition) ..
      ") { return(1) # yes\n }.otherwise { return(2) # no\n }\n /x/"
    assert(run(parse(source), "x") == (condition and 1 or 2))
  end
end)

check("commented brace cannot close the action", function()
  local ok, failure = pcall(parse, "Top::\n /x/ -> Top { return(7) # }\n")
  assert(not ok and ls.is_spec_parse_error(failure))
  assert(failure.line == 2 and failure.message == "unclosed action edge block")
  local spec = parse("Top::\n I { return(7) # }\n")
  local valid, message = pcall(ls.compile_spec, spec)
  assert(not valid and tostring(message):find("unbalanced braces", 1, true))
end)

local close_brace = [=[return(matches("}", /}/))]=]
for _, fixture in ipairs({
  { "closing brace", close_brace },
  { "opening brace", [=[return(matches("{", /[{]/))]=] },
  { "grouped class", [=[return(matches("}", /([})])/))]=] },
  { "grouped suffix", [=[return(matches("x}", /(x)}/))]=] },
  { "escaped slash", [=[return(matches("}/", /\}\//))]=] },
  { "flags", [=[return(matches("X}", /x}/i))]=] },
  { "ordinary regex", [=[return(matches("x", /x/))]=] },
  { "quoted braces", [=[return("é{ / }")]=] },
  { "division", "return(/(8, 2))" },
}) do
  check(fixture[1], function()
    local block = "I { " .. fixture[2] .. " }"
    local spec = parse("Top::\n " .. block .. " /x/ # comment\nNext: /y/")
    local body = spec.rules[1].body
    assert(#body == 2, "expected a block and its following regex")
    assert(body[1].source == block and body[1].kind.code == fixture[2], "changed exact block text")
    assert(body[1].line == 2 and body[2].source == "/x/", "wrong block origin or following regex")
    assert(spec.rules[2].header.label == "Next" and spec.rules[2].header.line == 3)
  end)
end

check("standalone block", function()
  local block = "{ " .. close_brace .. " }"
  local body = parse("Top:: " .. block .. " /x/").rules[1].body
  assert(#body == 2 and body[1].source == block and body[1].kind.lifecycle == "I")
  assert(body[1].kind.code == close_brace and body[2].source == "/x/")
end)

check("a block on the final closing line still executes", function()
  local source = "Top::\n I {\n  set(out, 7)\n } /x/ E { return(out) }"
  local spec = parse(source)
  local body = spec.rules[1].body
  assert(#body == 3 and body[3].kind.code == "return(out)")
  assert(run(spec, "x") == 7)
end)

for _, fixture in ipairs({
  { "action edge", "Top::\n /x/ -> Child", "Child: /y/", 2, "-> Child" },
  { "blind edge", "Top::AND\n => Child", "Child: /xy/", 1, "=> Child" },
  { "bare edge", "Top::AND\n Child", "Child: /xy/", 1, "Child" },
}) do
  check(fixture[1], function()
    local source = fixture[2] .. " { " .. close_brace .. " }\n" .. fixture[3]
    local spec = parse(source)
    local edge = spec.rules[1].body[fixture[4]]
    assert(edge.source == fixture[5] and edge.line == 2 and edge.kind.code == close_brace)
    assert(run(spec, "xy") == true, "valid edge must execute the complete pattern")
  end)
end

check("attached when and otherwise blocks", function()
  local source = "Top::\n /x/ -> Child .when(true) { " .. close_brace ..
    " }.otherwise { return(false) }\nChild: /y/"
  local spec = parse(source)
  assert(spec.rules[1].body[2].kind.code == "when(true) { " .. close_brace .. " } otherwise { return(false) }")
  assert(run(spec, "xy") == true)
end)

check("division before a regex on the next action line", function()
  local code = "a = /(8, 2)\n" .. [=[return([a, matches("}", /}/)])]=]
  local spec = parse("Top:: /x/ -> Child {\n " .. code .. "\n }\nChild: /y/")
  assert(spec.rules[1].body[2].kind.code == code)
  assert(ls.json.encode(run(spec, "xy")) == "[4,true]")
end)

check("multiline pattern preserves physical whitespace", function()
  local code = "return(matches(\" \", /[é \t\r\n   }]/))"
  local block = "I {\r\n " .. code .. "\r\n }"
  local spec = parse("Top::\r\n " .. block .. " /x/\r\nNext: /y/")
  local body = spec.rules[1].body
  local retained_source = "I {\n " .. code .. "\r\n }"
  assert(body[1].source == retained_source and body[1].kind.code == code, "lost regex whitespace or CRLF")
  assert(body[2].source == "/x/" and spec.rules[2].header.line == 6)
end)

check("regex on the opening block line preserves trailing whitespace", function()
  local code = "return(matches(\" \", /[é \t\r\n   }]/))"
  local block = "I { " .. code .. " }"
  local spec = parse("Top::\n " .. block .. " /x/")
  local body = spec.rules[1].body
  assert(body[1].source == block and body[1].kind.code == code)
  assert(body[2].source == "/x/")
end)

check("line shaped like a header inside a complete regex", function()
  local code = "return(matches(\"}\", /}\nAlias: |}/))"
  local spec = parse("Top::\n I { " .. code .. " }\nNext: /x/")
  assert(spec.rules[1].body[1].kind.code == code and #spec.rules == 2)
  assert(spec.rules[2].header.label == "Next" and spec.rules[2].header.line == 4)
end)

local function assert_rejection(spec, message)
  local ok, failure = pcall(ls.validate_spec, spec)
  assert(not ok and tostring(failure) == "SpecValidationException: " .. message, tostring(failure))
end

check("unterminated regex cannot take the following rule's slash", function()
  for _, next_rule in ipairs({ "Next: /}/", "Next: brace = /}/" }) do
    local spec = parse("Top::\n " .. [=[I { return(matches("}", /[})) }]=] .. "\n" .. next_rule)
    assert(spec.rules[2].header.label == "Next" and spec.rules[2].header.line == 3)
    assert_rejection(spec, "rule 'Top': unrecognized body syntax at line 2: )) }")
  end
end)

for _, fixture in ipairs({
  { "explicit", "Top::\n I", 2 },
  { "standalone", "Top::\n ", 2 },
  { "action", "Child: /y/\nTop::\n /x/ -> Child", 3, "action edge" },
  { "blind", "Child: /y/\nTop::AND\n => Child", 3, "blind edge" },
  { "bare", "Child: /y/\nTop::AND\n Child", 3, "bare edge" },
}) do
  check("missing structural close after a regex in " .. fixture[1], function()
    local source = fixture[2] .. " { " .. close_brace
    if fixture[4] then
      local ok, failure = pcall(parse, source)
      assert(not ok and ls.is_spec_parse_error(failure), tostring(failure))
      assert(failure.line == fixture[3] and failure.message == "unclosed " .. fixture[4] .. " block",
        tostring(failure))
    else
      assert_rejection(parse(source),
        "rule 'Top': unrecognized body syntax at line " .. fixture[3] .. ": /))")
    end
  end)
end

io.write(string.format("outer regex braces: %d passed, %d failed\n", passed, failed))
assert(failed == 0, "outer regex brace collection regressions")
