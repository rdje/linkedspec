local linkedspec = require("linkedspec")
local alternation = linkedspec.compile_runtime_regex_alternation({ "a", "a" })
local registers = linkedspec.runtime_match_registers("a")

local routes = {
  { "seek_match", function(cursor) return linkedspec.seek_match(alternation, "a", cursor).byte_start end },
  { "consume_match", function(cursor) return linkedspec.consume_match(alternation, "a", cursor).byte_start end },
  { "match_runtime_regex_slot", function(cursor)
    return linkedspec.match_runtime_regex_slot(alternation, 1, "a", cursor, "consume").byte_start
  end },
  { "runtime_match_registers cursor", function(cursor)
    return linkedspec.runtime_match_registers("a", { cursor_byte = cursor }).cursor_byte
  end },
  { "with_cursor_byte", function(cursor) return registers:with_cursor_byte(cursor).cursor_byte end },
}

local failures = {}
local function expect_error(name, invoke, value, message, stage)
  local ok, result = pcall(invoke, value)
  if ok then
    failures[#failures + 1] = name .. " accepted " .. tostring(value)
  else
    assert(linkedspec.is_runtime_regex_error(result) and result.message == message and result.stage == stage, name)
  end
end

for _, route in ipairs(routes) do
  local name, invoke = route[1], route[2]
  assert(invoke() == 0 and invoke(0) == 0 and invoke(-9) == 0, name)
  for _, bad in ipairs({ true, "0", 0.5, false }) do
    expect_error(name, invoke, bad, "byte offset must be an integer", "regex_offset")
  end
end

local function construct(options) return linkedspec.runtime_match_registers("a", options) end
assert(construct().cursor_byte == 0 and construct({}).cursor_byte == 0)
for _, bad in ipairs({ true, 0, "options", false }) do
  expect_error("runtime_match_registers options", construct, bad, "register options must be a table", nil)
end
expect_error("capture-start field", function(value)
  return construct({ capture_start_byte = value })
end, false, "byte offset must be an integer", "regex_offset")

local slot = alternation:match_slot(1, "a", 0, "consume")
assert(slot.alternative_index == 1 and alternation:match("a").alternative_index == 0)
assert(alternation:seek_match("ba").byte_start == 1 and alternation:consume_match("ba") == nil)
local parent = registers:with_local_match(slot)
local child = parent:enter_child()
assert(parent.local_match == slot and child.entry_match == slot and child.local_match == nil)
assert(child.cursor_byte == 1 and registers.cursor_byte == 0)

local options = { cursor_byte = 2, capture_start_byte = linkedspec.json.null }
local cleared = linkedspec.runtime_match_registers("éa", options)
assert(cleared.cursor_byte == 2 and cleared.capture_start_byte == nil)
assert(cleared:with_cursor_byte(99).cursor_byte == 3)
assert(cleared:with_cursor_byte().capture_start_byte == nil)
assert(options.cursor_byte == 2 and options.capture_start_byte == linkedspec.json.null)
expect_error("UTF-8 cursor boundary", function(value) return cleared:with_cursor_byte(value) end,
  1, "byte offset 1 is not a UTF-8 character boundary", "regex_offset")

assert(#failures == 0, table.concat(failures, "\n"))
