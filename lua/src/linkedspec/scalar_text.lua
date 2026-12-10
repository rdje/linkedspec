local M = {}

local function adjacent_digits(digits, direction)
  local carry_digit = direction > 0 and "9" or "0"
  local index = #digits
  while index > 0 and digits:sub(index, index) == carry_digit do
    index = index - 1
  end
  if index == 0 then return "1" .. string.rep("0", #digits) end
  local next_digit = string.char(digits:byte(index) + direction)
  local suffix_digit = direction > 0 and "0" or "9"
  return digits:sub(1, index - 1) .. next_digit .. string.rep(suffix_digit, #digits - index)
end

local function expand_decimal(digits, exponent)
  if exponent >= 0 then return digits .. string.rep("0", exponent) end
  local point = #digits + exponent
  local text
  if point <= 0 then
    text = "0." .. string.rep("0", -point) .. digits
  else
    text = digits:sub(1, point) .. "." .. digits:sub(point + 1)
  end
  text = text:gsub("0+$", ""):gsub("%.$", "")
  return text
end

function M.plain_decimal_number(value)
  if value ~= value or value == math.huge or value == -math.huge then return nil end
  if value == 0 then return "0" end
  if math.type and math.type(value) == "integer" then return tostring(value) end
  local sign = value < 0 and "-" or ""
  local magnitude = math.abs(value)
  local digits, exponent

  -- The binary64 interval can be asymmetric. When the nearest decimal
  -- misses, try its neighbor at the same precision before adding a digit.
  for precision = 1, 17 do
    local scientific = string.format("%." .. (precision - 1) .. "e", magnitude)
    local significand, suffix = scientific:match("^(.+)e([+-]%d+)$")
    digits = significand:gsub("%D", "")
    exponent = tonumber(suffix) - precision + 1
    local parsed = tonumber(digits .. "e" .. exponent)
    if parsed == magnitude then break end

    local direction = parsed < magnitude and 1 or -1
    local neighbor, neighbor_exponent
    if direction < 0 and digits:match("^10*$") then
      neighbor = string.rep("9", precision)
      neighbor_exponent = exponent - 1
    else
      neighbor = adjacent_digits(digits, direction)
      neighbor_exponent = exponent
    end
    if tonumber(neighbor .. "e" .. neighbor_exponent) == magnitude then
      digits, exponent = neighbor, neighbor_exponent
      break
    end
  end
  return sign .. expand_decimal(digits, exponent)
end

return M
