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
