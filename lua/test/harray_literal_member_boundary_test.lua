local linkedspec = require("linkedspec")

local cases = {
  { "{ key: 1, mystery_probe() }", 10, 25 },
  { "{ mystery_probe(), key: 1 }", 2, 17 },
  { "{ first: 1, mystery_probe(), last: 2 }", 12, 27 },
  { "{ key: 1, 99 }", 10, 12 },
  { '{ key: 1, ["é"] }', 10, 15 },
  { '{ "é": 1, mystery_probe() }', 10, 25 },
  { "{ key: 1, { inner: 2 } }", 10, 22 },
}

local failures = {}
for _, case in ipairs(cases) do
  local source, start, finish = case[1], case[2], case[3]
  local ok, result = pcall(linkedspec.parse_action_expression, source)
  if ok then
    local resolution = linkedspec.resolve_action_expression_contracts(result)
    failures[#failures + 1] = source .. ": retained " .. #result.entries ..
      " entries, contracts ok=" .. tostring(resolution.ok)
  elseif not linkedspec.is_action_parse_error(result) then
    failures[#failures + 1] = source .. ": expected typed error, got " .. tostring(result)
  else
    local diagnostic = linkedspec.action_parse_error_to_json(result)
    local span = diagnostic.source_span
    if diagnostic.code ~= "harray_member_missing_separator" or diagnostic.stage ~= "action_parse" or
        span.start ~= start or span["end"] ~= finish or
        span.unit ~= "unicode_scalar" or span.provenance ~= "authored" then
      failures[#failures + 1] = source .. ": " .. linkedspec.json.encode(diagnostic)
    end
  end
end

local empty = linkedspec.parse_action_expression("{ }")
assert(empty.kind == "hash_literal" and #empty.entries == 0)
local nested = linkedspec.parse_action_expression('{ cat("a", ":"): [1, { inner: "é" }], last: 2 }')
assert(nested.kind == "hash_literal" and #nested.entries == 2)
assert(nested.entries[1].key.kind == "call" and nested.entries[1].key.args[2].value.value == ":")
assert(nested.entries[1].value.items[2].entries[1].value.value == "é")
assert(nested.entries[2].value.value == 2)
assert(linkedspec.resolve_action_expression_contracts(nested).ok)

local block = linkedspec.parse_action_expression('{ mystery_probe(); "a:b" }')
assert(block.kind == "block_value" and #block.block.statements == 2)
local resolution = linkedspec.resolve_action_expression_contracts(block)
assert(not resolution.ok and resolution.diagnostics[1].code == "unknown_helper")

local helper = linkedspec.parse_action_expression('hash("key", 1)')
assert(helper.kind == "call" and linkedspec.resolve_action_expression_contracts(helper).ok)
local retired = linkedspec.parse_action_expression("{ key => 1 }")
assert(retired.kind == "raw_perl" and retired.reason == "hash_literal_use_colon")

assert(#failures == 0, table.concat(failures, "\n"))
