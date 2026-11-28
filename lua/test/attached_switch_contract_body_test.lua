local linkedspec = require("linkedspec")
local ast = linkedspec.action_ast

local cases = {
  { 'missing_leading(); case("é") { return("ok") }', { "missing_leading" } },
  { 'case("é") { return("ok") }; missing_middle(); default { return("no") }', { "missing_middle" } },
  { 'case("é") { return("ok") }; missing_trailing()', { "missing_trailing" } },
  {
    'default { missing_first_default() } default { missing_second_default() }',
    { "missing_first_default", "missing_second_default" },
  },
}

local failures = {}
local function require_diagnostics(expression, expected)
  local result = linkedspec.resolve_action_expression_contracts(expression)
  local actual = {}
  for _, diagnostic in ipairs(result.diagnostics) do
    local invocation = diagnostic.helper_name .. "()"
    local first, last = expression.source:find(invocation, 1, true)
    assert(diagnostic.code == "unknown_helper" and diagnostic.source == invocation)
    local prefix = expression.source:sub(1, first - 1)
    local through_invocation = expression.source:sub(1, last)
    local start = #prefix:gsub("[\128-\191]", "")
    local finish = #through_invocation:gsub("[\128-\191]", "")
    assert(diagnostic.source_span.start == start and diagnostic.source_span["end"] == finish)
    actual[#actual + 1] = diagnostic.helper_name
  end
  if result.ok or table.concat(actual, ",") ~= table.concat(expected, ",") then
    failures[#failures + 1] = "expected " .. table.concat(expected, ",") ..
      ", got " .. table.concat(actual, ",")
  end
end

for _, case in ipairs(cases) do
  require_diagnostics(linkedspec.parse_action_expression('switch("é") { ' .. case[1] .. " }"), case[2])
end

local valid = linkedspec.parse_action_expression(
  'switch(copy(1)) { case(1) { return("ok") } default { return("no") } }'
)
local function require_valid_contracts(expression)
  local result = linkedspec.resolve_action_expression_contracts(expression)
  assert(result.ok and #result.diagnostics == 0)
  local names = {}
  for _, contract in ipairs(result.contracts) do names[#names + 1] = contract.canonical_name end
  assert(table.concat(names, ",") == "switch,copy,case,return,default,return")
end
require_valid_contracts(valid)

local function projected_switch(expression, body)
  return ast.expr("control_switch", expression.source, expression.source_span, {
    keyword = "switch",
    canonical_keyword = "switch",
    args = valid.args,
    cases = valid.cases,
    default = valid.default,
    body = body,
  })
end
require_valid_contracts(projected_switch(valid))

local authored = linkedspec.parse_action_expression('switch("é") { ' .. cases[1][1] .. " }")
require_diagnostics(projected_switch(authored, authored.body), cases[1][2])

assert(#failures == 0, table.concat(failures, "\n"))
