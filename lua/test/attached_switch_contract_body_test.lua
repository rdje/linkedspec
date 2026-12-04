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

local spec_ast, json = linkedspec.spec_ast, linkedspec.json
local source_id = "attached-switch-diagnostics.spec"
local load_chunk = loadstring or load

local function malformed_runtime_control(compiled, expected)
  local ok, failure = pcall(linkedspec.runtime_parse, linkedspec.runtime_engine(compiled), "x")
  assert(not ok and linkedspec.is_runtime_interpreter_error(failure))
  assert(failure.code == "malformed_statement_control" and failure.reason == expected.reason)
  assert(failure.control_keyword == expected.keyword and failure.action_kind == expected.kind)

  local diagnostic = failure.diagnostic
  assert(linkedspec.is_runtime_diagnostic(diagnostic))
  assert(diagnostic.stage == expected.stage and diagnostic.handler_source_label == expected.handler)
  assert(diagnostic.rule_label == "Top" and diagnostic.detail == failure.message)
  assert(diagnostic.code == "malformed_statement_control", "structured runtime diagnostic drops the code")
  assert(diagnostic.reason == expected.reason)
  assert(diagnostic.control_keyword == expected.keyword and diagnostic.action_kind == expected.kind)
  return failure
end

for _, row in ipairs({
  { 'case("é") { return(1) }; missing_trailing()', "call", "call", "expected attached case/default branch" },
  { 'default { return(1) } default { return(2) }', "default", "control_default", "duplicate default" },
  { 'default { return(1) } case("é") { return(2) }', "case", "control_case", "case follows default" },
  { 'case("é"); default { return(1) }', "case", "control_case", "cannot mix attached and marker branches" },
}) do
  local source = 'Top::\n /x/ E { switch(exit_now(40)) { ' .. row[1] .. ' } }\n'
  local spec = linkedspec.parse_spec(source, { source_id = source_id })
  local restored = spec_ast.from_json("SpecFile", json.decode(json.encode(spec_ast.to_json(spec))))
  for _, candidate in ipairs({ spec, restored }) do
    local compiled = linkedspec.compile_spec(candidate)
    local failure = malformed_runtime_control(compiled, {
      keyword = row[2],
      kind = row[3],
      reason = row[4],
      stage = "runtime_execution",
      handler = "lua_runtime:rule:Top",
    })
    local generated = assert(load_chunk(linkedspec.emit_lua_source_v2(compiled, source_id)))()
    local ok, emitted_failure = pcall(generated.execute, "x")
    assert(not ok and linkedspec.is_generated_source_error(emitted_failure))
    local diagnostic = linkedspec.generated_source_error_to_json(emitted_failure)
    assert(diagnostic.code == "generated_execution_failed" and diagnostic.stage == "execute_generated")
    assert(diagnostic.source_identity == source_id and diagnostic.rule_label == "Top")
    assert(diagnostic.handler_family == "default" and diagnostic.detail == tostring(failure))
  end
end

local function_source = [[
fn choose() { switch(exit_now(40)) { default { return(1) } default { return(2) } } }
Top::
 /x/ E { return(choose()) }
]]
local function_spec = linkedspec.parse_spec_with_staged_user_function_definitions(function_source)
malformed_runtime_control(linkedspec.compile_spec(function_spec), {
  keyword = "default",
  kind = "control_default",
  reason = "duplicate default",
  stage = "user_function_body",
  handler = "lua_runtime:function:choose",
})

local marker_spec = linkedspec.parse_spec([[
Top::
 /x/ E {
   switch(exit_now(40))
   default()
     return(1)
   default()
     return(2)
   endswitch()
 }
]])
malformed_runtime_control(linkedspec.compile_spec(marker_spec), {
  keyword = "default",
  kind = "control_default",
  reason = "duplicate default",
  stage = "runtime_execution",
  handler = "lua_runtime:rule:Top",
})

local reachable = linkedspec.parse_spec('Top::\n /x/ E { switch(exit_now(40)) { case("é") { return(1) } } }\n')
local compiled = linkedspec.compile_spec(reachable)
local ok, failure = pcall(linkedspec.runtime_parse, linkedspec.runtime_engine(compiled), "x")
assert(not ok and linkedspec.is_runtime_exit_now(failure) and failure.status == 40)
local generated = assert(load_chunk(linkedspec.emit_lua_source_v2(compiled, source_id)))()
local generated_ok, generated_failure = pcall(generated.execute, "x")
assert(not generated_ok and linkedspec.is_runtime_exit_now(generated_failure) and generated_failure.status == 40)
