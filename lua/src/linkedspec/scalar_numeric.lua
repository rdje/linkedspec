local json = require("linkedspec.json")

local M = {}

M.CONTRACT_ID = "linkedspec-scalar-numeric-v1"

local UNARY = {
  num_abs = true,
  num_floor = true,
  num_ceil = true,
  num_round = true,
}

local VARIADIC = {
  num_add = true,
  num_mul = true,
  num_min = true,
  num_max = true,
}

local BINARY = {
  num_sub = true,
  num_div = true,
  num_mod = true,
}

local COMPARISON = {
  num_eq = true,
  num_ne = true,
  num_gt = true,
  num_ge = true,
  num_lt = true,
  num_le = true,
}

local REDUCER = {
  num_sum = true,
  num_avg = true,
  num_median = true,
  num_range = true,
  num_min = true,
  num_max = true,
}

local SUPPORTED = {}
for name in pairs(UNARY) do SUPPORTED[name] = true end
for name in pairs(VARIADIC) do SUPPORTED[name] = true end
for name in pairs(BINARY) do SUPPORTED[name] = true end
for name in pairs(COMPARISON) do SUPPORTED[name] = true end
SUPPORTED.num_clamp = true

local function is_finite(value)
  return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function is_decimal_text(value)
  if type(value) ~= "string" or value == "" then return false end
  local body = value
  if body:sub(1, 1) == "-" then
    body = body:sub(2)
    if body == "" then return false end
  end
  return body:match("^%d+$") ~= nil or
    body:match("^%d+%.%d+$") ~= nil or
    body:match("^%.%d+$") ~= nil
end

local function scalar_number(value)
  if is_finite(value) then return value end
  if not is_decimal_text(value) then return nil end
  local parsed = tonumber(value)
  if not is_finite(parsed) then return nil end
  return parsed
end

local function normalize(value)
  if not is_finite(value) then return json.null end
  if value == 0 then return 0 end
  return value
end

local function valid_arity(name, count)
  if UNARY[name] then return count == 1 end
  if VARIADIC[name] then return count >= 2 end
  if BINARY[name] or COMPARISON[name] then return count == 2 end
  if name == "num_clamp" then return count == 3 end
  return false
end

local function numeric_args(args)
  local values = {}
  for index, value in ipairs(args) do
    local parsed = scalar_number(value)
    if parsed == nil then return nil end
    values[index] = parsed
  end
  return values
end

local function is_host_integer(value)
  return math.type and math.type(value) == "integer"
end

local function all_host_integers(values)
  if not math.type then return false end
  for _, value in ipairs(values) do
    if not is_host_integer(value) then return false end
  end
  return true
end

local CHUNK_WIDTH = 4
local CHUNK_BASE = 10000
local MAX_PRODUCT_CHUNKS = math.ceil(309 / CHUNK_WIDTH)

local function add_magnitude(chunks, value)
  -- Reading digits avoids negating the minimum signed integer.
  local decimal = string.format(is_host_integer(value) and "%d" or "%.0f", value)
  local first = value < 0 and 2 or 1
  local last, index, carry = #decimal, 1, 0
  while last >= first or carry > 0 do
    local digit = 0
    if last >= first then
      digit = tonumber(decimal:sub(math.max(first, last - CHUNK_WIDTH + 1), last))
      last = last - CHUNK_WIDTH
    end
    local sum = (chunks[index] or 0) + digit + carry
    chunks[index] = sum % CHUNK_BASE
    carry = math.floor(sum / CHUNK_BASE)
    index = index + 1
  end
end

local function compare_magnitudes(left, right)
  if #left ~= #right then return #left - #right end
  for index = #left, 1, -1 do
    if left[index] ~= right[index] then return left[index] - right[index] end
  end
  return 0
end

local function subtract_magnitude(larger, smaller)
  local borrow = 0
  for index, digit in ipairs(larger) do
    local difference = digit - (smaller[index] or 0) - borrow
    borrow = difference < 0 and 1 or 0
    larger[index] = difference + borrow * CHUNK_BASE
  end
  while larger[#larger] == 0 do larger[#larger] = nil end
end

local function exact_sum(values, subtract_last)
  local positive, negative = {}, {}
  for index, value in ipairs(values) do
    local is_negative = value < 0
    if subtract_last and index == #values then is_negative = not is_negative end
    add_magnitude(is_negative and negative or positive, value)
  end
  local is_negative = compare_magnitudes(positive, negative) < 0
  local larger, smaller = positive, negative
  if is_negative then larger, smaller = negative, positive end
  subtract_magnitude(larger, smaller)
  return larger, is_negative
end

local function integer_text(chunks, is_negative)
  local sign = is_negative and "-" or ""
  local last = #chunks
  while last > 0 and chunks[last] == 0 do last = last - 1 end
  if last == 0 then return sign .. "0" end
  local decimal = { sign, string.format("%d", chunks[last]) }
  for index = last - 1, 1, -1 do
    decimal[#decimal + 1] = string.format("%04d", chunks[index])
  end
  return table.concat(decimal)
end

local function sum_values(values)
  local total = 0
  for _, value in ipairs(values) do
    if is_host_integer(total) and is_host_integer(value) and
        ((value > 0 and total > math.maxinteger - value) or
         (value < 0 and total < math.mininteger - value)) then
      if all_host_integers(values) then return tonumber(integer_text(exact_sum(values))) end
      total = total + 0.0
    end
    total = total + value
  end
  return total
end

local function subtract_values(left, right)
  if is_host_integer(left) and is_host_integer(right) and
      ((right > 0 and left < math.mininteger + right) or
       (right < 0 and left > math.maxinteger + right)) then
    return tonumber(integer_text(exact_sum({ left, right }, true)))
  end
  return left - right
end

local function multiply_magnitudes(left, right)
  local product = {}
  for right_index, right_chunk in ipairs(right) do
    local carry = 0
    for left_index, left_chunk in ipairs(left) do
      local index = left_index + right_index - 1
      local total = (product[index] or 0) + left_chunk * right_chunk + carry
      product[index] = total % CHUNK_BASE
      carry = math.floor(total / CHUNK_BASE)
    end
    if carry > 0 then product[#left + right_index] = carry end
  end
  return product
end

local function exact_product(values)
  local magnitude = { 1 }
  local is_negative = false
  for _, value in ipairs(values) do
    if value < 0 then is_negative = not is_negative end
    local factor = {}
    add_magnitude(factor, value)
    magnitude = multiply_magnitudes(magnitude, factor)
    -- Later nonzero integer factors cannot shrink a product beyond binary64.
    if #magnitude > MAX_PRODUCT_CHUNKS then return math.huge end
  end
  return tonumber(integer_text(magnitude, is_negative))
end

local function multiply_values(values)
  for _, value in ipairs(values) do
    if value == 0 then return 0 end
  end

  local product = 1
  for _, value in ipairs(values) do
    -- The half-range margin makes the floating check conservative near the limit.
    if is_host_integer(product) and is_host_integer(value) and
        math.abs(product * (value + 0.0)) >= math.maxinteger / 2 then
      product = exact_product({ product, value })
      if not is_host_integer(product) and all_host_integers(values) then
        return exact_product(values)
      end
    else
      product = product * value
    end
  end
  return product
end

local function divide_magnitudes(left, right)
  local dividend, divisor = {}, {}
  add_magnitude(dividend, left)
  add_magnitude(divisor, right)
  local quotient, remainder = {}, {}
  for index = #dividend, 1, -1 do
    if #remainder > 0 or dividend[index] ~= 0 then
      table.insert(remainder, 1, dividend[index])
    end
    local digit = 0
    if compare_magnitudes(remainder, divisor) >= 0 then
      local low, high = 1, CHUNK_BASE - 1
      while low < high do
        local middle = math.floor((low + high + 1) / 2)
        local trial = multiply_magnitudes(divisor, { middle })
        if compare_magnitudes(remainder, trial) < 0 then
          high = middle - 1
        else
          low = middle
        end
      end
      digit = low
      subtract_magnitude(remainder, multiply_magnitudes(divisor, { digit }))
    end
    quotient[index] = digit
  end
  return quotient, remainder, divisor
end

local function loses_bits_in_float(left, right)
  return left + 0.0 ~= left or right + 0.0 ~= right
end

local function divide_values(left, right)
  if loses_bits_in_float(left, right) and left == math.floor(left) and right == math.floor(right) then
    local quotient, remainder = divide_magnitudes(left, right)
    if #remainder == 0 then
      return tonumber(integer_text(quotient, (left < 0) ~= (right < 0)))
    end
  end
  return left / right
end

local function remainder_values(left, right)
  if math.tointeger then
    local left_integer, right_integer = math.tointeger(left), math.tointeger(right)
    if left_integer and right_integer then return left_integer % right_integer end
  end

  if loses_bits_in_float(left, right) then
    local _, remainder, divisor = divide_magnitudes(left, right)
    if #remainder > 0 and (left < 0) ~= (right < 0) then
      subtract_magnitude(divisor, remainder)
      remainder = divisor
    end
    return tonumber(integer_text(remainder, right < 0))
  end

  local remainder = math.fmod(left, right)
  if remainder ~= 0 and (remainder < 0) ~= (right < 0) then remainder = remainder + right end
  return remainder
end

local function divide_chunk(remainder, chunk, divisor)
  local dividend = remainder * CHUNK_BASE + chunk
  local next_remainder = math.fmod(dividend, divisor)
  return (dividend - next_remainder) / divisor, next_remainder
end

local function mean(values)
  local count = #values
  if count == 1 then return values[1] end
  if all_host_integers(values) then
    local chunks, is_negative = exact_sum(values)
    local remainder = 0.0
    for index = #chunks, 1, -1 do
      chunks[index], remainder = divide_chunk(remainder, chunks[index], count)
    end
    local whole = integer_text(chunks, is_negative)
    if remainder == 0 then return tonumber(whole) end

    -- Convert the rational mean once. Forty-eight fractional digits distinguish
    -- binary64 rounding boundaries for a divisor bounded by a Lua array length.
    local decimal = { whole, "." }
    for _ = 1, 12 do
      local chunk
      chunk, remainder = divide_chunk(remainder, 0, count)
      decimal[#decimal + 1] = string.format("%04d", chunk)
      if remainder == 0 then break end
    end
    return tonumber(table.concat(decimal))
  end

  local total = sum_values(values)
  if is_finite(total) then return total / count end
  -- Bounded terms keep an overflowing floating sum from hiding a finite mean.
  local scale = 0
  for _, value in ipairs(values) do scale = math.max(scale, math.abs(value + 0.0)) end
  total = 0.0
  for _, value in ipairs(values) do total = total + value / scale end
  return (total / count) * scale
end

function M.supports(name)
  return SUPPORTED[name] == true
end

function M.is_comparison(name)
  return COMPARISON[name] == true
end

function M.supports_reducer(name)
  return REDUCER[name] == true
end

function M.evaluate_reducer(name, args)
  if not M.supports_reducer(name) then
    error("unsupported numeric reducer '" .. tostring(name) .. "'", 2)
  end
  if type(args) ~= "table" or #args ~= 1 or json.kind(args[1]) ~= "array" then return json.null end
  local values = numeric_args(args[1])
  if values == nil then return json.null end
  if #values == 0 then return name == "num_sum" and 0 or json.null end

  if name == "num_sum" then return normalize(sum_values(values)) end
  if name == "num_avg" then return normalize(mean(values)) end

  table.sort(values)
  if name == "num_median" then
    local middle = math.floor(#values / 2) + 1
    if #values % 2 == 1 then return normalize(values[middle]) end
    return normalize(mean({ values[middle - 1], values[middle] }))
  end
  if name == "num_range" then return normalize(subtract_values(values[#values], values[1])) end
  if name == "num_min" then return normalize(values[1]) end
  return normalize(values[#values])
end

function M.evaluate(name, args)
  if not M.supports(name) then
    error("unsupported scalar numeric helper '" .. tostring(name) .. "'", 2)
  end
  if type(args) ~= "table" or not valid_arity(name, #args) then return json.null end
  local values = numeric_args(args)
  if values == nil then return json.null end

  local result
  if name == "num_add" then
    result = sum_values(values)
  elseif name == "num_mul" then
    result = multiply_values(values)
  elseif name == "num_sub" then
    result = subtract_values(values[1], values[2])
  elseif name == "num_div" then
    if values[2] == 0 then return json.null end
    result = divide_values(values[1], values[2])
  elseif name == "num_mod" then
    if values[2] == 0 or values[1] ~= math.floor(values[1]) or values[2] ~= math.floor(values[2]) then
      return json.null
    end
    result = remainder_values(values[1], values[2])
  elseif name == "num_abs" then
    local value = values[1]
    -- The magnitude of the minimum integer fits a Lua float.
    if value == math.mininteger then value = value + 0.0 end
    result = math.abs(value)
  elseif name == "num_floor" then
    result = math.floor(values[1])
  elseif name == "num_ceil" then
    result = math.ceil(values[1])
  elseif name == "num_round" then
    local whole, fraction = math.modf(values[1])
    result = whole
    if fraction >= 0.5 then
      result = whole + 1
    elseif fraction <= -0.5 then
      result = whole - 1
    end
  elseif name == "num_min" then
    result = values[1]
    for index = 2, #values do result = math.min(result, values[index]) end
  elseif name == "num_max" then
    result = values[1]
    for index = 2, #values do result = math.max(result, values[index]) end
  elseif name == "num_clamp" then
    if values[2] > values[3] then return json.null end
    result = math.min(math.max(values[1], values[2]), values[3])
  else
    local comparison =
      (name == "num_eq" and values[1] == values[2]) or
      (name == "num_ne" and values[1] ~= values[2]) or
      (name == "num_gt" and values[1] > values[2]) or
      (name == "num_ge" and values[1] >= values[2]) or
      (name == "num_lt" and values[1] < values[2]) or
      (name == "num_le" and values[1] <= values[2])
    result = comparison and 1 or 0
  end
  return normalize(result)
end

return M
