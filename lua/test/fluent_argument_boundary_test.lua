local ls = require("linkedspec")

local rule = "Done: /x/\nTop::\n "
local rejected = {
  { "action fluent", rule .. "-> Done.return(7", 3, "return" },
  { "blind fluent", rule .. "=> Done.return(7", 3, "return" },
  { "bare fluent", rule .. "Done.return(7", 3, "return" },
  { "lifecycle fluent", rule .. "I.return(7", 3, "return" },
  { "body fluent", rule .. ".return(7", 3, "return" },
  { "action continuation", rule .. "-> Done\n .return(7", 4, "return" },
  { "inline header fluent", "Top:: I.return(7", 1, "return" },
  { "attached when condition", rule .. "-> Done.when(true", 3, "when" },
  { "complete prefix then incomplete call", rule .. "-> Done.return(7).return(", 3, "return" },
  { "multiline lifecycle second call", rule .. "I.return(\n 7).return(\n 8", 4, "return" },
  { "unclosed quoted argument", rule .. [=[I.return("unterminated)]=], 3, "return" },
}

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

for _, fixture in ipairs(rejected) do
  check(fixture[1], function()
    local ok, failure = pcall(ls.parse_spec, fixture[2])
    assert(not ok and ls.is_spec_parse_error(failure), "expected a typed parse error")
    assert(failure.line == fixture[3], tostring(failure))
    assert(failure.message == "unclosed arguments for fluent ." .. fixture[4], tostring(failure))
  end)
end

local accepted = {
  { "action fluent", rule .. "-> Done.return(7)", "x", "7" },
  { "blind fluent", rule .. "=> Done.return(7)", "x", "[7]" },
  { "bare fluent", rule .. "Done.return(7)", "x", "7" },
  { "action fluent continuation", rule .. "-> Done\n .return(7)", "x", "7" },
  { "closed multiline lifecycle", "Top:: I.return(\n7) /x/", "x", "7" },
  { "quoted parenthesis across lines", "Top:: I.return(\"é\n)🦀\") /x/",
    "x", [=["é\n)🦀"]=] },
  { "regex parenthesis", [=[Top:: I.return(matches(")", /[)]/)) /x/]=], "x", "true" },
  { "compact division before a rule regex", "Top:: I.return(/(8, 2)) /x/", "x", "4",
    "return(/(8, 2))" },
  { "division and regex in one compact call",
    [=[Top:: I.return([/(8, 2), matches(")", /[)]/)]) /x/]=], "x", "[4,true]" },
}

for _, fixture in ipairs(accepted) do
  check(fixture[1], function()
    local spec = ls.parse_spec(fixture[2])
    if fixture[5] then
      local body = spec.rules[1].body
      assert(body[1].kind.code == fixture[5], tostring(body[1].kind.code))
      assert(body[2].source == "/x/")
    end
    local engine = ls.runtime_engine(ls.compile_spec(spec))
    local value = ls.json.encode(ls.runtime_parse(engine, fixture[3]).value)
    assert(value == fixture[4], value)
  end)
end

check("complete body fluent shape", function()
  local spec = ls.parse_spec("Top:: /x/ .return(7)")
  local call = spec.rules[1].body[2].kind.calls[1]
  assert(call.method == "return" and call.args == "7")
end)

check("authored zero-argument call", function()
  local spec = ls.parse_spec(rule .. "-> Done.return()")
  local call = spec.rules[2].body[1].kind.fluent_chain[1]
  assert(call.method == "return" and call.args == "")
  ls.validate_spec(spec)
end)

print(("fluent argument boundaries: %d passed, %d failed"):format(passed, failed))
assert(failed == 0)
