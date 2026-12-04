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

local ast, json = linkedspec.spec_ast, linkedspec.json
local source_identity = "lua-harray-member-boundary.spec"
local load_chunk = loadstring or load

local function parse_spec(expression)
  local source = "Top::\n /x/\n E { return(" .. expression .. ") }\n"
  return linkedspec.parse_spec(source, { source_id = source_identity })
end

local function reconstruct(spec)
  return ast.from_json("SpecFile", json.decode(json.encode(ast.to_json(spec))))
end

local malformed_spec = parse_spec('{ "é": 1, mystery_probe() }')
for _, route in ipairs({
  { "compile", malformed_spec },
  { "compile without validation", malformed_spec, { validate_source = false } },
  { "reconstructed compile", reconstruct(malformed_spec) },
}) do
  local ok, failure = pcall(linkedspec.compile_spec, route[2], route[3])
  assert(not ok and linkedspec.is_action_parse_error(failure), route[1])
  local diagnostic = linkedspec.action_parse_error_to_json(failure)
  local span = diagnostic.source_span
  assert(diagnostic.code == "harray_member_missing_separator" and diagnostic.stage == "action_parse", route[1])
  assert(span.start == 17 and span["end"] == 32 and span.unit == "unicode_scalar", route[1])
  assert(span.provenance == "authored", route[1])
end

local emitted_source
for _, row in ipairs({
  { '{ "key": 1, "nested": { "name": "é", "items": [1, "a:b"] } }',
    '{"key":1,"nested":{"items":[1,"a:b"],"name":"é"}}' },
  { '{ }', '{}' },
  { 'hash("key", 1)', '{"key":1}' },
}) do
  local original = parse_spec(row[1])
  for _, candidate in ipairs({ original, reconstruct(original) }) do
    local compiled = linkedspec.compile_spec(candidate)
    local engine = linkedspec.runtime_engine(compiled)
    assert(json.encode(linkedspec.runtime_parse(engine, "x").value) == row[2], row[1])
    emitted_source = linkedspec.emit_lua_source_v2(compiled, source_identity)
    local generated = assert(load_chunk(emitted_source))()
    assert(json.encode(generated.execute("x")) == row[2], row[1])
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
assert(diagnostic.detail == "ActionParseException: harray member must contain a ':' between its key and value")
