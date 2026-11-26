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

local function restore(spec)
  local encoded = ls.json.encode(ls.spec_ast.to_json(spec))
  return ls.spec_ast.from_json("SpecFile", ls.json.decode(encoded))
end

local continued = {
  { "inline action", "Done: /x/\nTop:: -> Done\n .return(7)", "7", 2 },
  { "paragraph action", rule .. "-> Done\n .return(7)", "7", 3 },
  { "blind", rule .. "=> Done\n .return(7)", "[7]", 3 },
  { "bare across blank line", rule .. "Done\n\n .return(7)", "7", 3 },
  { "split lifecycle", "Top:: I\n .return(7) /x/", "7", 1, "/x/", 2 },
  { "edge with following directive", rule .. "-> Done\n .return(7) @capture_gaps", "7", 3,
    "@capture_gaps", 4 },
  { "continued argument", rule .. "-> Done\n .return(\n 7)", "7", 3 },
  { "continued handler", rule .. "-> Done\n .when(false) { return(8) } otherwise { return(7) }", "7", 3 },
}

for _, fixture in ipairs(continued) do
  check(fixture[1] .. " keeps its owner", function()
    local spec = ls.parse_spec(fixture[2])
    for _, candidate in ipairs({ spec, restore(spec) }) do
      local body = ls.spec_ast.top_rule(candidate).body
      assert(body[1].line == fixture[4], tostring(body[1].line))
      assert(#body == (fixture[5] and 2 or 1), "unexpected body members")
      if fixture[5] then
        assert(body[2].source == fixture[5] and body[2].line == fixture[6], "following member origin")
      end
      local engine = ls.runtime_engine(ls.compile_spec(candidate))
      local value = ls.json.encode(ls.runtime_parse(engine, "x").value)
      assert(value == fixture[3], value)
    end
  end)
end

local detached = {
  { "after regex", "Top:: /x/ .return(7)", 1, ".return" },
  { "after completed action block", rule .. "-> Done { return(6) }\n .return(7)", 4, ".return" },
  { "across comment boundary", rule .. "-> Done\n # boundary\n .return(7)", 5, ".return" },
  { "after next rule begins", rule .. "-> Done\nOther: .return(7)", 4, ".return", "Other" },
  { "unknown method", "Top:: .example().return(7) /x/", 1, ".example" },
}

for _, fixture in ipairs(detached) do
  check(fixture[1] .. " requires an owner", function()
    local spec = ls.parse_spec(fixture[2])
    local expected = "rule '" .. (fixture[5] or "Top") .. "': unattached fluent chain at line " ..
      fixture[3] .. " requires an edge or lifecycle marker: " .. fixture[4]
    for _, candidate in ipairs({ spec, restore(spec) }) do
      for _, validate in ipairs({ ls.validate_spec, ls.compile_spec }) do
        local ok, failure = pcall(validate, candidate)
        assert(not ok and ls.is_spec_validation_error(failure), "expected typed validation rejection")
        assert(failure.message == expected, tostring(failure))
      end
    end
  end)
end

print(("fluent argument boundaries: %d passed, %d failed"):format(passed, failed))
assert(failed == 0)
