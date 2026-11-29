local linkedspec = require("linkedspec")

local malformed = {
  { [=["a" "b"]=], "trailing_string_literal_source", 4, 7 },
  { [=['a' 'b']=], "trailing_string_literal_source", 4, 7 },
  { [=[  "é" "b"  ]=], "trailing_string_literal_source", 6, 9 },
  { [=["a".. "b"]=], "trailing_string_literal_source", 3, 9 },
  { [=[cat("a" "b")]=], "trailing_string_literal_source", 8, 11 },
  { [=[['a' 'b']]=], "trailing_string_literal_source", 5, 8 },
  { [=[value = "a" "b"]=], "trailing_string_literal_source", 12, 15 },
  { [=["abc\"]=], "unterminated_string_literal", 0, 6 },
  { [=[cat("abc\")]=], "unterminated_string_literal", 4, 11 },
  { [=[['abc\']]=], "unterminated_string_literal", 1, 8 },
  { [=[value = "abc\"]=], "unterminated_string_literal", 8, 14 },
}

local failures = {}
for _, case in ipairs(malformed) do
  local source, code, start, finish = case[1], case[2], case[3], case[4]
  local ok, result = pcall(linkedspec.parse_action_expression, source)
  if ok then
    local contracts = linkedspec.resolve_action_expression_contracts(result)
    failures[#failures + 1] = source .. ": parsed " .. result.kind .. ", contracts ok=" .. tostring(contracts.ok)
  elseif not linkedspec.is_action_parse_error(result) then
    failures[#failures + 1] = source .. ": expected typed error, got " .. tostring(result)
  else
    local diagnostic = linkedspec.action_parse_error_to_json(result)
    local span = diagnostic.source_span
    if diagnostic.code ~= code or diagnostic.stage ~= "action_parse" or
        span.start ~= start or span["end"] ~= finish or
        span.unit ~= "unicode_scalar" or span.provenance ~= "authored" then
      failures[#failures + 1] = source .. ": " .. linkedspec.json.encode(diagnostic)
    end
  end
end

local valid = {
  { [=[""]=], "" },
  { [=['']=], "" },
  { [=["a\"b"]=], 'a"b' },
  { [=['a\'b']=], "a'b" },
  { [=["a\\"]=], "a\\" },
  { [=['"|\s']=], '"|\\s' },
  { [=["'|\s"]=], "'|\\s" },
  { [=[  "é🐈"  ]=], "é🐈" },
  { '"first\nsecond"', "first\nsecond" },
}
for _, case in ipairs(valid) do
  local expression = linkedspec.parse_action_expression(case[1])
  assert(expression.kind == "string" and expression.value == case[2], case[1])
  assert(linkedspec.resolve_action_expression_contracts(expression).ok, case[1])
end

local unicode = linkedspec.parse_action_expression([=[  "é🐈"  ]=])
assert(unicode.source_span.start == 2 and unicode.source_span["end"] == 6)
local chain = linkedspec.parse_action_expression([=["a\"b".uppercase()]=])
assert(chain.kind == "fluent_chain" and chain.receiver.value == 'a"b')
assert(chain.calls[1].method == "uppercase")
for _, source in ipairs({ [=["x".𐐀Rule()]=], [=["x".?]=] }) do
  local unsupported = linkedspec.parse_action_expression(source)
  assert(unsupported.kind == "raw_perl" and unsupported.reason == "unsupported_expression", source)
end
local pattern = linkedspec.parse_action_expression([=[cat(/["']/i, "")]=])
assert(pattern.kind == "call" and pattern.args[1].value.pattern == [=[["']]=])

assert(#failures == 0, table.concat(failures, "\n"))
