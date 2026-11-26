local ls = require("linkedspec")

local function collect_operands(node, operands)
  if type(node) ~= "table" then return end
  assert(node.kind ~= "raw_perl", "raw expression: " .. tostring(node.source))
  if (node.kind == "call" and node.name == "/") or node.kind == "regex" then
    operands[#operands + 1] = node.source
  end
  for _, field in pairs(node) do collect_operands(field, operands) end
end

local fixtures = {
  { "semicolons before an assigned regex",
    [=[a = /(8, 2); b = /}/; return([a, matches("}", b)])]=],
    3, { "/(8, 2)", "/}/" }, "[4,true]" },
  { "semicolon before a nested regex",
    [=[a = /(8, 2); return([a, matches("}", /}/)])]=],
    2, { "/(8, 2)", "/}/" }, "[4,true]" },
  { "newline twin",
    [=[a = /(8, 2)
return([a, matches("}", /}/)])]=],
    2, { "/(8, 2)", "/}/" } },
  { "parenthesized regex operand after division",
    [=[a = /(8, 2); return([a, matches("x", /(x)/)])]=],
    2, { "/(8, 2)", "/(x)/" }, "[4,true]" },
  { "comma payload and regex flags",
    [=[a = /(8, 2); return([a, matches(",ABC", /,abc/i)])]=],
    2, { "/(8, 2)", "/,abc/i" }, "[4,true]" },
  { "nested argument following division",
    [=[return([/(8, 2), matches("}", /}/)])]=],
    1, { "/(8, 2)", "/}/" }, "[4,true]" },
  { "adjacent argument following division",
    [=[return([/(8, 2),/}/])]=],
    1, { "/(8, 2)", "/}/" } },
  { "adjacent regex after a grouped regex",
    [=[return([/(x),/,/}/])]=],
    1, { "/(x),/", "/}/" } },
  { "adjacent punctuation regex after a grouped regex",
    [=[return([/(x),/,/,/i])]=],
    1, { "/(x),/", "/,/i" } },
  { "two later operands after division",
    [=[a = /(8, 2); b = /,/; c = /}/; return([a, matches(",", b), matches("}", c)])]=],
    4, { "/(8, 2)", "/,/", "/}/" }, "[4,true,true]" },
  { "nested numeric division",
    "return([/(/(16, 2), 2), /(8, 2)])",
    1, { "/(/(16, 2), 2)", "/(16, 2)", "/(8, 2)" }, "[4,4]" },
  { "comma inside a grouped pattern",
    [=[return(matches("X,ABC", /(x),abc/i))]=],
    1, { "/(x),abc/i" }, "true" },
  { "semicolon inside a grouped pattern",
    [=[return(matches("8,2;x", /(8,2);x/))]=],
    1, { "/(8,2);x/" }, "true" },
  { "semicolon suffix before another regex statement",
    [=[a = matches("x;", /(x);/); b = matches("}", /}/); return([a,b])]=],
    3, { "/(x);/", "/}/" }, "[true,true]" },
  { "punctuation suffix between independent statements",
    [=[a = /(x);/; b = /;/; return([matches("x;", a), matches(";", b)])]=],
    3, { "/(x);/", "/;/" }, "[true,true]" },
  { "punctuation slash inside a quote",
    [=[a = /(8, 2); return("}/")]=],
    2, { "/(8, 2)" }, [=["}/"]=] },
  { "ordinary regex after division",
    [=[a = /(8, 2); return(matches("x", /x/))]=],
    2, { "/(8, 2)", "/x/" }, "true" },
  { "bare regex statement after division",
    "a = /(8, 2); /}/; return(a)",
    3, { "/(8, 2)", "/}/" } },
  { "carriage return between statements",
    "a = /(8, 2)\r" .. [=[return([a, matches("}", /}/)])]=],
    2, { "/(8, 2)", "/}/" } },
}

local passed, failed = 0, 0
for _, fixture in ipairs(fixtures) do
  local name, source, count, expected, value = fixture[1], fixture[2], fixture[3], fixture[4], fixture[5]
  local ok, failure = pcall(function()
    local block = ls.parse_action_block(source)
    assert(block.source == source)
    assert(#block.statements == count, "statement count: " .. #block.statements)
    local actual = {}
    collect_operands(block, actual)
    table.sort(actual)
    table.sort(expected)
    assert(#actual == #expected, table.concat(actual, ", "))
    for index, operand in ipairs(expected) do
      assert(actual[index] == operand, table.concat(actual, ", "))
    end
    if value then
      local spec_source = "Top:: /x/ -> Child {\n " .. source .. "\n }\nChild: /y/"
      local spec = ls.parse_spec(spec_source)
      assert(spec.rules[1].body[2].kind.code == source)
      local engine = ls.runtime_engine(ls.compile_spec(spec))
      local actual_value = ls.json.encode(ls.runtime_parse(engine, "xy").value)
      assert(actual_value == value, actual_value)
    end
  end)
  if ok then
    passed = passed + 1
  else
    failed = failed + 1
    io.stderr:write(name, ": ", tostring(failure), "\n")
  end
end
print(("division and regex action boundaries: %d passed, %d failed"):format(passed, failed))
assert(failed == 0)
