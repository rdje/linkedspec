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

local ast, json = linkedspec.spec_ast, linkedspec.json
local source_identity = "lua-quoted-boundary.spec"
local load_chunk = loadstring or load

local function parse_spec(expression)
  local source = "Top::\n /x/\n E { return(" .. expression .. ") }\n"
  return linkedspec.parse_spec(source, { source_id = source_identity })
end

local function reconstruct(spec)
  return ast.from_json("SpecFile", json.decode(json.encode(ast.to_json(spec))))
end

local malformed_spec = parse_spec([=[cat("é" "b")]=])
for _, route in ipairs({
  { "compile", malformed_spec },
  { "compile without validation", malformed_spec, { validate_source = false } },
  { "reconstructed compile", reconstruct(malformed_spec) },
}) do
  local ok, failure = pcall(linkedspec.compile_spec, route[2], route[3])
  assert(not ok and linkedspec.is_action_parse_error(failure), route[1])
  local diagnostic = linkedspec.action_parse_error_to_json(failure)
  local span = diagnostic.source_span
  assert(diagnostic.code == "trailing_string_literal_source" and diagnostic.stage == "action_parse", route[1])
  assert(span.start == 15 and span["end"] == 18 and span.unit == "unicode_scalar", route[1])
  assert(span.provenance == "authored", route[1])
end

local emitted_source
for _, expression in ipairs({ [=[cat("é", "b\"🐈")]=], [=[cat('é', 'b"🐈')]=] }) do
  local original = parse_spec(expression)
  for _, candidate in ipairs({ original, reconstruct(original) }) do
    local compiled = linkedspec.compile_spec(candidate)
    local engine = linkedspec.runtime_engine(compiled)
    assert(linkedspec.runtime_parse(engine, "x").value == 'éb"🐈', expression)
    emitted_source = linkedspec.emit_lua_source_v2(compiled, source_identity)
    local generated = assert(load_chunk(emitted_source))()
    assert(generated.execute("x") == 'éb"🐈', expression)
  end
end

local malformed_payload = json.encode(ast.to_json(malformed_spec)):gsub(".", function(byte)
  return string.format("%02x", byte:byte())
end)
local altered_source, replacement_count = emitted_source:gsub(
  'local _EFFECTIVE_SPEC_JSON_HEX = "[0-9a-f]+"',
  'local _EFFECTIVE_SPEC_JSON_HEX = "' .. malformed_payload .. '"'
)
assert(replacement_count == 1, "replace exactly the effective SpecFile payload")
local ok, failure = pcall(assert(load_chunk(altered_source)))
assert(not ok and linkedspec.is_generated_source_error(failure))
local diagnostic = linkedspec.generated_source_error_to_json(failure)
assert(diagnostic.code == "generated_source_compile_failed")
assert(diagnostic.stage == "compile_or_load_generated_source" and diagnostic.source_identity == source_identity)
assert(diagnostic.detail == "ActionParseException: unexpected source after the closing quote of a string literal")
