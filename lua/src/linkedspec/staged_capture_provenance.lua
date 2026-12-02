-- Private weak-key storage for staged capture provenance.
--
-- Runtime match objects and their public JSON retain no capture-range field.
-- Only the staged declaration carrier can retrieve the owned numeric pairs.

local M = {}

local ranges_by_match = setmetatable({}, { __mode = "k" })
local RANGE_ERROR = "staged capture provenance range is malformed"

local function is_nonnegative_integer(value)
  return type(value) == "number" and value >= 0 and value % 1 == 0
end

function M.record(match, raw_ranges)
  if type(match) ~= "table" or type(raw_ranges) ~= "table" then
    error("staged capture provenance expects a match and range array", 0)
  end
  local owned = {}
  local count = 0
  local last = 0
  for index, value in next, raw_ranges do
    if not is_nonnegative_integer(index) or index == 0 or type(value) ~= "table" then
      error(RANGE_ERROR, 0)
    end
    local start_byte = rawget(value, "start_byte")
    local end_byte = rawget(value, "end_byte")
    if not is_nonnegative_integer(start_byte) or not is_nonnegative_integer(end_byte) or
        start_byte > end_byte then
      error(RANGE_ERROR, 0)
    end
    owned[index] = { start_byte = start_byte, end_byte = end_byte }
    count = count + 1
    if index > last then last = index end
  end
  if count ~= last then error(RANGE_ERROR, 0) end
  ranges_by_match[match] = owned
  return match
end

function M.copy(source, target)
  local ranges = ranges_by_match[source]
  if ranges == nil then error("staged capture provenance source is unknown", 0) end
  return M.record(target, ranges)
end

function M.byte_span(match, index)
  if not is_nonnegative_integer(index) then
    error("staged capture index must be a non-negative integer", 0)
  end
  local ranges = ranges_by_match[match]
  local value = ranges and ranges[index + 1] or nil
  if value == nil then return nil end
  return value.start_byte, value.end_byte
end

return M
