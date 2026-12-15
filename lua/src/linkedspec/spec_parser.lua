local ast = require("linkedspec.spec_ast")
local action_parser = require("linkedspec.action_parser")
local json = require("linkedspec.json")
local regex_source_ranges = require("linkedspec.regex_source_ranges")
local trace = require("linkedspec.trace")
local trace_support = require("linkedspec.trace_support")
local unicode_rule_label = require("linkedspec.unicode_rule_label")

local take_rule_label_prefix = unicode_rule_label.take_rule_label_prefix

local M = {}

local PARSE_ERROR_MT = {
  __tostring = function(value)
    return "SpecParseException(line " .. value.line .. "): " .. value.message
  end,
}

local function parse_fail(line, message)
  error(M.new_parse_error(line, message), 0)
end

function M.is_parse_error(value)
  return getmetatable(value) == PARSE_ERROR_MT
end

function M.new_parse_error(line, message)
  return setmetatable({ line = line, message = message }, PARSE_ERROR_MT)
end

local function trim(value)
  return (value:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function ltrim(value)
  return (value:gsub("^%s+", ""))
end

local function restore_line_tail(text, authored_line)
  local tail = authored_line:match("%s+$") or ""
  if tail ~= "" and text:sub(-#tail) ~= tail then
    return text .. tail
  end
  return text
end

local function trim_line_indentation(text)
  return (text:gsub("[ \t\r\v\f]*\n[ \t\r\v\f]*", "\n"))
end

local function split_lines(source)
  local lines = {}
  local start = 1
  while true do
    local ending = source:find("\n", start, true)
    if not ending then
      lines[#lines + 1] = source:sub(start)
      return lines
    end
    lines[#lines + 1] = source:sub(start, ending - 1)
    start = ending + 1
  end
end

local function is_word_byte(byte)
  return byte ~= nil and (
    (byte >= 0x30 and byte <= 0x39) or
    (byte >= 0x41 and byte <= 0x5A) or
    (byte >= 0x61 and byte <= 0x7A) or
    byte == 0x5F
  )
end

local function skip_spaces(text, position)
  while position <= #text do
    local byte = text:byte(position)
    if byte ~= 0x20 and byte ~= 0x09 and byte ~= 0x0A and byte ~= 0x0D then
      break
    end
    position = position + 1
  end
  return position
end

local function skip_horizontal_spaces(text, position)
  while position <= #text do
    local byte = text:byte(position)
    if byte ~= 0x20 and byte ~= 0x09 then break end
    position = position + 1
  end
  return position
end

local function read_word(text, position)
  local start = position
  while is_word_byte(text:byte(position)) do
    position = position + 1
  end
  if position == start then
    return nil, start
  end
  return text:sub(start, position - 1), position
end

local function read_rule_label(text, position)
  return take_rule_label_prefix(text, position)
end

local function parse_bounded_mode(raw)
  local base
  local inside
  if raw:sub(1, 4) == "AND{" and raw:sub(-1) == "}" then
    base = "AND"
    inside = raw:sub(5, -2)
  elseif raw:sub(1, 3) == "OR{" and raw:sub(-1) == "}" then
    base = "OR"
    inside = raw:sub(4, -2)
  else
    return nil
  end

  local min_text
  local max_text
  local comma = inside:find(",", 1, true)
  if comma then
    if inside:find(",", comma + 1, true) then
      return nil
    end
    min_text = inside:sub(1, comma - 1)
    max_text = inside:sub(comma + 1)
  else
    min_text = inside
    max_text = false
  end
  if not min_text:match("^%d*$") or (max_text ~= false and not max_text:match("^%d*$")) then
    return nil
  end
  local minimum = min_text == "" and 0 or tonumber(min_text)
  local maximum
  if max_text == false then
    maximum = minimum
  elseif max_text == "" then
    maximum = nil
  else
    maximum = tonumber(max_text)
    if maximum < minimum then
      return nil
    end
  end
  return base, minimum, maximum
end

local function parse_mode(raw)
  if raw == "" then
    return ast.default_rule_mode()
  end
  local base, minimum, maximum = parse_bounded_mode(raw)
  if base == "AND" then
    return ast.and_bounded_rule_mode({ min = minimum, max = maximum })
  elseif base == "OR" then
    return ast.or_bounded_rule_mode({ min = minimum, max = maximum })
  end
  local names = {
    AND = "And",
    ["AND+"] = "AndPlus",
    OR = "Or",
    ["OR+"] = "OrPlus",
    ["&"] = "Single",
    ["|"] = "Pipe",
    ["+"] = "Plus",
    ["*"] = "Star",
    ["?"] = "Optional",
  }
  local name = names[raw]
  return name and ast.rule_mode(name) or nil
end

local function skip_blanks_and_comments(lines, index)
  while index <= #lines do
    local text = trim(lines[index])
    if text == "" or text:sub(1, 1) == "#" then
      index = index + 1
    else
      break
    end
  end
  return index
end

local function parse_header_fields(text)
  local label, position = read_rule_label(text, 1)
  if not label then return nil end
  position = skip_horizontal_spaces(text, position)

  local is_top
  if text:sub(position, position + 1) == "::" then
    is_top = true
    position = position + 2
  elseif text:sub(position, position) == ":" then
    is_top = false
    position = position + 1
  else
    return nil
  end
  if text:sub(position, position) == ":" then return nil end

  position = skip_horizontal_spaces(text, position)
  local mode_start = position
  while position <= #text do
    local byte = text:byte(position)
    if byte == 0x20 or byte == 0x09 or byte == 0x2F then break end
    position = position + 1
  end
  local mode_raw = text:sub(mode_start, position - 1)
  position = skip_horizontal_spaces(text, position)
  return {
    label = label,
    is_top = is_top,
    mode_raw = mode_raw,
    rest_raw = text:sub(position),
    body_raw = text:sub(mode_start),
  }
end

local function parse_header(lines, index)
  if index > #lines then return nil end
  local fields = parse_header_fields(trim(lines[index]))
  if not fields then return nil end
  local label = fields.label
  local mode_raw = fields.mode_raw
  local rest_raw = fields.rest_raw
  local mode = parse_mode(mode_raw)
  local rest
  if mode == nil then
    mode = ast.default_rule_mode()
    rest = fields.body_raw
  else
    rest = rest_raw
  end
  return {
    header = ast.rule_header({
      label = label,
      is_top = fields.is_top,
      mode = mode,
      rest = rest,
      line = index,
    }),
    next_index = index + 1,
  }
end

local function looks_like_header(text)
  return parse_header_fields(trim(text)) ~= nil
end

local function scan_quoted(text, position, quote)
  while position <= #text do
    local byte = text:byte(position)
    if byte == 0x5C then
      position = position + 2
    elseif byte == quote then
      return position + 1
    else
      position = position + 1
    end
  end
  return nil
end

local function scan_regex_payload(text, position)
  while position <= #text do
    local byte = text:byte(position)
    if byte == 0x5C then
      position = position + 2
    elseif byte == 0x2F then
      position = position + 1
      while position <= #text do
        local flag = text:byte(position)
        if not ((flag >= 0x41 and flag <= 0x5A) or (flag >= 0x61 and flag <= 0x7A)) then
          break
        end
        position = position + 1
      end
      return position
    else
      position = position + 1
    end
  end
  return nil
end

local function scan_regex(text, position)
  return scan_regex_payload(text, position + 1)
end

-- The validator uses the same closed operand test for whole action text.
function M.closed_action_regex_end(text, position)
  if action_parser.looks_regex_start(text, position) then
    return scan_regex(text, position)
  end
  return nil
end

local function extract_parentheses(text, open_position, normalize_lines)
  if text:sub(open_position, open_position) ~= "(" then
    return nil
  end
  local depth = 1
  local position = open_position + 1
  local parts = normalize_lines and {}
  local fragment_start = position
  while position <= #text do
    local byte = text:byte(position)
    local regex = byte == 0x2F and action_parser.looks_regex_start(text, position)
    if regex or byte == 0x22 or byte == 0x27 then
      local literal_start = position
      if regex then
        position = scan_regex(text, position)
      else
        position = scan_quoted(text, position + 1, byte)
      end
      if not position then
        return nil
      end
      if parts then
        parts[#parts + 1] = trim_line_indentation(text:sub(fragment_start, literal_start - 1))
        parts[#parts + 1] = text:sub(literal_start, position - 1)
        fragment_start = position
      end
    elseif byte == 0x28 then
      depth = depth + 1
      position = position + 1
    elseif byte == 0x29 then
      depth = depth - 1
      if depth == 0 then
        local content = text:sub(fragment_start, position - 1)
        if parts then
          parts[#parts + 1] = trim_line_indentation(content)
          content = table.concat(parts)
        end
        return {
          content = content,
          close_position = position,
        }
      end
      position = position + 1
    else
      position = position + 1
    end
  end
  return nil
end

local function parse_fluent_chain(text, line_number, normalize_lines)
  local calls = {}
  local position = skip_spaces(text, 1)
  while text:sub(position, position) == "." do
    local call_start = position
    position = skip_spaces(text, position + 1)
    local method
    method, position = read_word(text, position)
    if not method then
      break
    end
    position = skip_spaces(text, position)
    local args = ""
    if text:sub(position, position) == "(" then
      local parentheses = extract_parentheses(text, position, normalize_lines)
      if not parentheses then
        local _, preceding_lines = text:sub(1, call_start - 1):gsub("\n", "")
        parse_fail(line_number + preceding_lines, "unclosed arguments for fluent ." .. method)
      end
      args = parentheses.content
      position = skip_spaces(text, parentheses.close_position + 1)
    end
    calls[#calls + 1] = ast.fluent_call({ method = method, args = args })
  end
  return { calls = calls, remainder = ltrim(text:sub(position)) }
end

local function fluent_parentheses_complete(text)
  local position = skip_spaces(text, 1)
  if text:sub(position, position) ~= "." then
    return true
  end
  while position <= #text do
    if text:sub(position, position) ~= "." then
      return true
    end
    position = skip_spaces(text, position + 1)
    local method
    method, position = read_word(text, position)
    if not method then
      return true
    end
    position = skip_spaces(text, position)
    if text:sub(position, position) == "(" then
      local parentheses = extract_parentheses(text, position)
      if not parentheses then
        return false
      end
      position = skip_spaces(text, parentheses.close_position + 1)
    end
  end
  return true
end

local function starts_following_rule(text)
  local header = parse_header_fields(trim(text))
  if not header then return false end
  local rest = header.rest_raw
  if rest == "" then return true end
  local slash = rest:find("/", 1, true)
  return slash ~= nil and (slash == 1 or rest:sub(1, slash - 1):match("^=%s*$") ~= nil)
    and scan_regex(rest, slash) ~= nil
end

local function closed_block_regex_end(text, position, lines, index)
  local following = scan_regex(text, position)
  if following then return index, following end

  local previous = text
  for next_index = index + 1, #lines do
    local line = lines[next_index]
    -- A possibly closed block cannot borrow a following rule's opening slash.
    if previous:match("}%s*$") and starts_following_rule(line) then return nil end
    following = scan_regex_payload(line, 1)
    if following then return next_index, following end
    previous = line
  end
  return nil
end

local function scan_braces(text, depth, lines, index, previous)
  local position = 1
  local continued_regex = previous and previous.regex_end
  local continued_quote = previous and previous.quote
  if continued_regex then
    if continued_regex.line > index then
      return { text = text, depth = depth, regex_end = continued_regex }
    end
    position = continued_regex.position
  elseif continued_quote then
    position = scan_quoted(text, position, continued_quote)
    if not position then
      return { text = text, depth = depth, quote = continued_quote }
    end
  end

  while position <= #text do
    local byte = text:byte(position)
    if byte == 0x22 or byte == 0x27 then
      position = scan_quoted(text, position + 1, byte)
      if not position then
        return { text = text, depth = depth, quote = byte }
      end
    elseif byte == 0x2F and lines and action_parser.looks_regex_start(text, position) then
      local end_line, following = closed_block_regex_end(text, position, lines, index)
      if end_line and end_line > index then
        return { text = text, depth = depth, regex_end = { line = end_line, position = following } }
      end
      position = following or (position + 1)
    elseif byte == 0x23 then
      -- Lines split at LF can still contain an authored CR separator.
      local ending = text:find("[\r\n]", position + 1)
      if not ending or not text:find("%S", ending) then
        return { text = text, depth = depth, ends_in_comment = true }
      end
      position = ending + 1
    elseif byte == 0x7B then
      depth = depth + 1
      position = position + 1
    elseif byte == 0x7D then
      depth = depth - 1
      position = position + 1
      if depth == 0 then
        return { text = text:sub(1, position - 1), depth = 0 }
      end
    else
      position = position + 1
    end
  end
  return { text = text, depth = depth }
end

local function read_block(lines, open_line, after_open, scan_regex_operands)
  local content, source = {}, {}
  local depth = 1
  local scanned
  local ends_in_comment = false
  -- A same-line remainder can still be present after a multiline block has
  -- advanced the caller's cursor past the last physical line.
  local last_line = math.max(open_line, #lines)
  for index = open_line, last_line do
    local text = index == open_line and after_open or lines[index]
    local starts_in_literal = scanned and (scanned.regex_end or scanned.quote)
    scanned = scan_braces(text, depth, scan_regex_operands and lines or nil, index, scanned)
    depth = scanned.depth
    local ends_in_literal = scanned.regex_end or scanned.quote
    if index == open_line and ends_in_literal then
      -- The caller trims its first line. Inside a continued literal, those
      -- trailing bytes are part of the operand and must come back.
      scanned.text = restore_line_tail(scanned.text, lines[index])
    end
    source[#source + 1] = scanned.text

    local code = depth == 0 and scanned.text:sub(1, -2) or scanned.text
    if not starts_in_literal then code = ltrim(code) end
    if not ends_in_literal then code = code:gsub("%s+$", "") end
    if code ~= "" then ends_in_comment = scanned.ends_in_comment end
    if code ~= "" or (#content > 0 and depth > 0) then
      content[#content + 1] = code
    end

    if depth == 0 then
      local next_index = index > open_line and index + 1 or index
      return {
        code = trim(table.concat(content, "\n")),
        ends_in_comment = ends_in_comment,
        remainder = trim(text:sub(#scanned.text + 1)),
        source = "{" .. table.concat(source, "\n"),
      }, next_index, true
    end
  end
  return {
    code = trim(table.concat(content, "\n")),
    remainder = "",
    source = "{" .. table.concat(source, "\n"),
  }, last_line + 1, false
end

local function consume_block(lines, cursor, rest, block_kind)
  local start_brace = rest:find("{", 1, true)
  if not start_brace then return nil end

  local after_open = rest:sub(start_brace + 1)
  local block, next_index, closed = read_block(lines, cursor.index, after_open, true)
  if not closed then
    if block_kind then
      parse_fail(cursor.index, "unclosed " .. block_kind .. " block")
    end
    -- Explicit and standalone lifecycle validation still uses authored source.
    block, next_index = read_block(lines, cursor.index, after_open, false)
  end
  cursor.index = next_index
  return block
end

local function strip_keyword(text, keyword, require_dot)
  local position = skip_spaces(text, 1)
  if require_dot then
    if text:sub(position, position) ~= "." then
      return nil
    end
    position = skip_spaces(text, position + 1)
  elseif text:sub(position, position) == "." then
    position = skip_spaces(text, position + 1)
  end
  if text:sub(position, position + #keyword - 1) ~= keyword then
    return nil
  end
  local after = position + #keyword
  if is_word_byte(text:byte(after)) then
    return nil
  end
  return text:sub(after)
end

local function block_remainder_origin(start_index, end_index, remainder)
  if trim(remainder) ~= "" and end_index > start_index then
    return end_index - 1
  end
  return end_index
end

local function next_fluent_line(lines, start_index)
  for index = start_index, #lines do
    local text = ltrim(lines[index])
    if text ~= "" then
      if text:sub(1, 1) == "." then return index, text end
      return nil
    end
  end
end

local function parse_attached_when(lines, member_cursor, rest)
  local when_start = member_cursor.index
  if rest == "" then
    when_start, rest = next_fluent_line(lines, when_start + 1)
    if not when_start then return nil end
  end
  local after_when = strip_keyword(rest, "when", true)
  if not after_when then
    return nil
  end
  local position = skip_spaces(after_when, 1)
  if after_when:sub(position, position) ~= "(" then
    return nil
  end
  local condition = extract_parentheses(after_when, position)
  if not condition then
    return nil
  end
  local remaining = ltrim(after_when:sub(condition.close_position + 1))
  if remaining:sub(1, 1) ~= "{" then
    return nil
  end

  local cursor = { index = when_start }
  local when_body = consume_block(lines, cursor, remaining, "when handler")
  if not when_body then
    return nil
  end
  -- The normalized body has lost its trailing whitespace. Restore a line
  -- break before the synthesized close when the final line is a comment.
  local function wrap(body)
    return "{ " .. body.code .. (body.ends_in_comment and "\n}" or " }")
  end
  local code = "when(" .. trim(condition.content) .. ") " .. wrap(when_body)
  remaining = when_body.remainder
  local origin = block_remainder_origin(when_start, cursor.index, remaining)

  while true do
    local after_otherwise = strip_keyword(remaining, "otherwise", false)
    if not after_otherwise then
      break
    end
    after_otherwise = ltrim(after_otherwise)
    if after_otherwise:sub(1, 1) ~= "{" then
      break
    end
    local floor_index = cursor.index
    local block_cursor = { index = origin }
    local otherwise_body = consume_block(lines, block_cursor, after_otherwise, "otherwise handler")
    if not otherwise_body then
      break
    end
    code = code .. " otherwise " .. wrap(otherwise_body)
    remaining = otherwise_body.remainder
    cursor.index = math.max(floor_index, block_cursor.index)
    if trim(remaining) == "" then
      origin = cursor.index
    else
      origin = block_remainder_origin(origin, block_cursor.index, remaining)
    end
  end
  if when_start > member_cursor.index then
    cursor.index = math.max(cursor.index, when_start + 1)
  end
  member_cursor.index = cursor.index
  return { code = code, remainder = ltrim(remaining) }
end

local function parse_regex_element(text, line_number, source_line)
  local regex_position = 1
  local slot_id = nil
  if text:sub(1, 1) ~= "/" then
    local equals_position = text:find("=", 1, true)
    if not equals_position then return nil end
    slot_id = trim(text:sub(1, equals_position - 1))
    if slot_id == "" or slot_id:find("#", 1, true) then return nil end
    regex_position = skip_horizontal_spaces(text, equals_position + 1)
    if text:sub(regex_position, regex_position) ~= "/" then return nil end
  end
  local close_position = scan_regex(text, regex_position)
  if not close_position then
    return nil
  end
  local slash_position = close_position - 1
  while slash_position > regex_position and text:sub(slash_position, slash_position):match("[A-Za-z]") do
    slash_position = slash_position - 1
  end
  if slash_position <= regex_position or text:sub(slash_position, slash_position) ~= "/" then
    return nil
  end
  local full_match = text:sub(1, slash_position)
  local element = ast.body_element({
    kind = ast.regex_body_kind({
      pattern = text:sub(regex_position + 1, slash_position - 1),
      slot_id = slot_id,
    }),
    source = full_match,
    line = line_number,
  })
  if source_line ~= nil then
    local trimmed_line = source_line:gsub("%s+$", "")
    local start = #trimmed_line - #text
    if start >= 0 and trimmed_line:sub(start + 1) == text then
      regex_source_ranges[element] = { start = start, stop = start + slash_position }
    end
  end
  return {
    element = element,
    remainder = text:sub(slash_position + 1),
    advanced = false,
  }
end

local function starts_lifecycle_remainder(text)
  local markers = { "LS", "LE", "LX", "EX", "IT", "I", "E" }
  for _, marker in ipairs(markers) do
    if text:sub(1, #marker) == marker and not is_word_byte(text:byte(#marker + 1)) then
      return true
    end
  end
  return false
end

local function starts_split_remainder(text)
  return text:match("^@[ \t]*capture_gaps") ~= nil or
    text:match("^@[ \t]*capture_slice") ~= nil or
    text:match("^@[ \t]*capture_from_here") ~= nil or
    text:match("^@[ \t]*move_pos") ~= nil or
    text:match("^@[ \t]*mark[ \t]*%([ \t]*[A-Za-z_][A-Za-z0-9_]*[ \t]*%)") ~= nil
end

local function parse_selector(text, label_end, unindexed_value)
  local position = skip_spaces(text, label_end)
  if text:sub(position, position) ~= "[" then
    return {
      index = unindexed_value,
      selector_kind = "unindexed",
      authored_selector = nil,
      position = label_end,
    }
  end

  local closing = text:find("]", position + 1, true)
  if closing then
    local selector = trim(text:sub(position + 1, closing - 1))
    if selector:match("^%d+$") then
      return {
        index = tonumber(selector),
        selector_kind = "numeric",
        authored_selector = tonumber(selector),
        position = closing + 1,
      }
    end
    return {
      index = unindexed_value,
      selector_kind = selector == "" and "invalid" or "named",
      authored_selector = selector,
      position = closing + 1,
    }
  end

  local selector_end = position + 1
  while selector_end <= #text do
    local byte = text:byte(selector_end)
    if byte == 0x20 or byte == 0x09 or byte == 0x7B or byte == 0x2E then break end
    selector_end = selector_end + 1
  end
  return {
    index = unindexed_value,
    selector_kind = "invalid",
    authored_selector = trim(text:sub(position + 1, selector_end - 1)),
    position = selector_end,
  }
end

local function starts_conditional_remainder(text)
  return text:match("^%-%?[ \t]+[%w_]+") ~= nil
end

local function has_valid_edge_remainder(text, position)
  if position > #text then return true end
  local begins_with_space = text:byte(position) == 0x20 or text:byte(position) == 0x09
  local remainder = text:sub(skip_horizontal_spaces(text, position))
  if remainder == "" or remainder:sub(1, 1) == "#" then return true end
  if remainder:sub(1, 1) == "{" or remainder:sub(1, 1) == "." or
      remainder:sub(1, 2) == "->" or remainder:sub(1, 2) == "=>" then
    return true
  end
  return begins_with_space and (
    remainder:sub(1, 1) == "/" or
    starts_lifecycle_remainder(remainder) or
    starts_split_remainder(remainder) or
    starts_conditional_remainder(remainder)
  )
end

local function parse_action_prefix(text)
  if text:sub(1, 2) ~= "->" then
    return nil
  end
  local position = skip_spaces(text, 3)
  local labels = {}
  local label
  label, position = read_rule_label(text, position)
  if not label then
    return nil
  end
  labels[#labels + 1] = label
  while true do
    local before_pipe = position
    position = skip_spaces(text, position)
    if text:sub(position, position) ~= "|" then
      position = before_pipe
      break
    end
    position = skip_spaces(text, position + 1)
    label, position = read_rule_label(text, position)
    if not label then
      return nil
    end
    labels[#labels + 1] = label
  end
  local selector = parse_selector(text, position, 0)
  position = selector.position
  if not has_valid_edge_remainder(text, position) then return nil end
  local targets = {}
  for index, target_label in ipairs(labels) do
    targets[index] = ast.edge_target({
      label = target_label,
      index = selector.index,
      selector_kind = selector.selector_kind,
      authored_selector = selector.authored_selector,
    })
  end
  return {
    targets = targets,
    full_match = trim(text:sub(1, position - 1)),
    rest = ltrim(text:sub(position)),
  }
end

local function parse_bare_prefix(text)
  local position = 1
  local labels = {}
  local label
  label, position = read_rule_label(text, position)
  if not label then return nil end
  labels[#labels + 1] = label
  while true do
    local before_pipe = position
    position = skip_spaces(text, position)
    if text:sub(position, position) ~= "|" then
      position = before_pipe
      break
    end
    position = skip_spaces(text, position + 1)
    label, position = read_rule_label(text, position)
    if not label then return nil end
    labels[#labels + 1] = label
  end

  local selector = parse_selector(text, position, nil)
  position = selector.position

  local targets = {}
  for index, target_label in ipairs(labels) do
    targets[index] = ast.bare_edge_target({
      label = target_label,
      index = selector.index,
      selector_kind = selector.selector_kind,
      authored_selector = selector.authored_selector,
    })
  end
  return {
    targets = targets,
    full_match = trim(text:sub(1, position - 1)),
    rest = ltrim(text:sub(position)),
  }
end

local function parse_lifecycle_prefix(text)
  local markers = { "LS", "LE", "LX", "EX", "IT", "I", "E" }
  for _, marker in ipairs(markers) do
    if text:sub(1, #marker) == marker and not is_word_byte(text:byte(#marker + 1)) then
      return marker, text:sub(1, #marker), ltrim(text:sub(#marker + 1))
    end
  end
  return nil
end

local function read_fluent_lines(lines, start_index, text)
  local index = start_index
  local complete = fluent_parentheses_complete(text)
  if not complete and index < #lines then
    text = restore_line_tail(text, lines[start_index])
  end
  while not complete and index < #lines do
    index = index + 1
    text = text .. "\n" .. lines[index]
    complete = fluent_parentheses_complete(text)
  end
  return parse_fluent_chain(text, start_index, index > start_index), index
end

local function end_of_member(text)
  return text == "" or text:sub(1, 1) == "#"
end

local function parse_member_fluents(lines, cursor, rest, whole_line)
  local calls = {}
  local last_index = cursor.index
  local remainder = rest
  local index, text = last_index, rest
  while index do
    if text:sub(1, 1) == "." then
      local parsed, end_index = read_fluent_lines(lines, index, text)
      -- Bare edges allow continuations only when the method chain completes the line.
      if index > cursor.index and (#parsed.calls == 0 or
          (whole_line and not end_of_member(parsed.remainder))) then
        break
      end
      for _, call in ipairs(parsed.calls) do
        calls[#calls + 1] = call
      end
      last_index, remainder = end_index, parsed.remainder
    end
    if not end_of_member(remainder) then break end
    index, text = next_fluent_line(lines, last_index + 1)
  end
  if last_index > cursor.index then cursor.index = last_index + 1 end
  return { calls = calls, remainder = remainder }
end

local function lifecycle_fluent_code(lines, cursor, rest)
  local parsed = parse_member_fluents(lines, cursor, rest)
  if #parsed.calls == 0 then
    return nil
  end
  local statements = {}
  for index, call in ipairs(parsed.calls) do
    if trim(call.method) == "" then
      return nil
    end
    statements[index] = trim(call.method) .. "(" .. trim(call.args) .. ")"
  end
  return {
    code = table.concat(statements, "; "),
    remainder = parsed.remainder,
  }
end

local function parse_single_element(text, lines, cursor, line_number, allow_bare_edge)
  local regex = parse_regex_element(text, line_number, lines[line_number])
  if regex then
    local slot_id = regex.element.kind.slot_id
    -- An assignment inside a block can resemble a named slot. Let the
    -- member parser recognize the block before accepting that candidate.
    if not slot_id or not slot_id:find("{", 1, true) then
      return regex
    end
  end

  local action = parse_action_prefix(text)
  if action then
    local saved_index = cursor.index
    local attached = parse_attached_when(lines, cursor, action.rest)
    if attached then
      return {
        element = ast.body_element({
          kind = ast.action_edge_body_kind({ targets = action.targets, code = attached.code }),
          source = action.full_match,
          line = line_number,
        }),
        remainder = attached.remainder,
        advanced = cursor.index > saved_index,
      }
    end
    if action.rest:sub(1, 1) == "{" then
      local block = consume_block(lines, cursor, action.rest, "action edge")
      if not block then
        return nil
      end
      return {
        element = ast.body_element({
          kind = ast.action_edge_body_kind({ targets = action.targets, code = block.code }),
          source = action.full_match,
          line = line_number,
        }),
        remainder = block.remainder,
        advanced = cursor.index > saved_index,
      }
    end
    local fluent = parse_member_fluents(lines, cursor, action.rest)
    return {
      element = ast.body_element({
        kind = ast.action_edge_body_kind({ targets = action.targets, fluent_chain = fluent.calls }),
        source = action.full_match,
        line = line_number,
      }),
      remainder = fluent.remainder,
      advanced = cursor.index > saved_index,
    }
  end

  if text:sub(1, 2) == "=>" then
    local position = skip_spaces(text, 3)
    local target
    target, position = read_rule_label(text, position)
    if target then
      local label_end = position
      position = skip_spaces(text, position)
      local target_index = nil
      if text:sub(position, position) == "[" then
        local closing = text:find("]", position + 1, true)
        if not closing then return nil end
        local digits = text:sub(position + 1, closing - 1)
        if not digits:match("^%d+$") then return nil end
        target_index = tonumber(digits)
        position = closing + 1
      else
        position = label_end
      end
      if not has_valid_edge_remainder(text, position) then return nil end
      local full_match = trim(text:sub(1, position - 1))
      local rest = ltrim(text:sub(position))
      local saved_index = cursor.index
      local code
      local fluent_chain = {}
      local remainder
      if rest:sub(1, 1) == "{" then
        local block = consume_block(lines, cursor, rest, "blind edge")
        if not block then
          return nil
        end
        code = block.code
        remainder = block.remainder
      else
        local fluent = parse_member_fluents(lines, cursor, rest)
        fluent_chain = fluent.calls
        remainder = fluent.remainder
      end
      return {
        element = ast.body_element({
          kind = ast.blind_edge_body_kind({
            target = target,
            index = target_index,
            code = code,
            fluent_chain = fluent_chain,
          }),
          source = full_match,
          line = line_number,
        }),
        remainder = remainder,
        advanced = cursor.index > saved_index,
      }
    end
  end

  local marker, full_match, lifecycle_rest = parse_lifecycle_prefix(text)
  if marker then
    local saved_index = cursor.index
    local attached = parse_attached_when(lines, cursor, lifecycle_rest)
    if attached then
      return {
        element = ast.body_element({
          kind = ast.code_block_body_kind({ lifecycle = marker, code = attached.code }),
          source = full_match,
          line = line_number,
        }),
        remainder = attached.remainder,
        advanced = cursor.index > saved_index,
      }
    end
    if lifecycle_rest:sub(1, 1) == "{" then
      local block = consume_block(lines, cursor, lifecycle_rest)
      if not block then
        return nil
      end
      local suffix = text:sub(#full_match + 1)
      local brace_position = assert(suffix:find("{", 1, true))
      return {
        element = ast.body_element({
          kind = ast.code_block_body_kind({ lifecycle = marker, code = block.code }),
          source = full_match .. suffix:sub(1, brace_position - 1) .. block.source,
          line = line_number,
        }),
        remainder = block.remainder,
        advanced = cursor.index > saved_index,
      }
    end
    local fluent = lifecycle_fluent_code(lines, cursor, lifecycle_rest)
    if fluent then
      return {
        element = ast.body_element({
          kind = ast.code_block_body_kind({ lifecycle = marker, code = fluent.code }),
          source = full_match,
          line = line_number,
        }),
        remainder = fluent.remainder,
        advanced = cursor.index > saved_index,
      }
    end
    return {
      element = ast.body_element({
        kind = ast.lifecycle_marker_body_kind({ marker = marker }),
        source = full_match,
        line = line_number,
      }),
      remainder = lifecycle_rest,
      advanced = false,
    }
  end

  local capture_end = text:match("^@[ \t]*capture_gaps()")
  if capture_end and not is_word_byte(text:byte(capture_end)) then
    local capture_full = text:sub(1, capture_end - 1)
    return {
      element = ast.body_element({
        kind = ast.capture_gaps_directive_body_kind({ directive = capture_full }),
        source = capture_full,
        line = line_number,
      }),
      remainder = text:sub(capture_end),
      advanced = false,
    }
  end

  local split_marker = text:match("^@[ \t]*(capture_slice)") or
    text:match("^@[ \t]*(capture_from_here)") or
    text:match("^@[ \t]*(move_pos)")
  local split_full
  if split_marker then
    split_full = text:match("^@[ \t]*" .. split_marker)
  else
    split_full = text:match(
      "^@[ \t]*mark[ \t]*%([ \t]*[A-Za-z_][A-Za-z0-9_]*[ \t]*%)"
    )
  end
  if split_full then
    return {
      element = ast.body_element({
        kind = ast.split_marker_body_kind({ marker = split_full }),
        source = split_full,
        line = line_number,
      }),
      remainder = text:sub(#split_full + 1),
      advanced = false,
    }
  end
  local conditional = text:match("^%-%?[ \t]+([%w_]+)")
  if conditional then
    local conditional_full = text:match("^%-%?[ \t]+[%w_]+")
    return {
      element = ast.body_element({
        kind = ast.conditional_body_kind({ word = conditional }),
        source = conditional_full,
        line = line_number,
      }),
      remainder = text:sub(#conditional_full + 1),
      advanced = false,
    }
  end

  if text:match("^%.[ \t]*[%w_]+") then
    local fluent = parse_fluent_chain(text, line_number)
    return {
      element = ast.body_element({
        kind = ast.fluent_chain_body_kind({ calls = fluent.calls }),
        source = text:match("^%.[ \t]*[%w_]+"),
        line = line_number,
      }),
      remainder = fluent.remainder,
      advanced = false,
    }
  end

  if text:sub(1, 1) == "{" then
    local saved_index = cursor.index
    local block = consume_block(lines, cursor, text)
    if not block then
      return nil
    end
    return {
      element = ast.body_element({
        kind = ast.code_block_body_kind({ lifecycle = "I", code = block.code }),
        source = block.source,
        line = line_number,
      }),
      remainder = block.remainder,
      advanced = cursor.index > saved_index,
    }
  end
  if allow_bare_edge then
    local bare = parse_bare_prefix(text)
    if bare then
      local saved_index = cursor.index
      if bare.rest:sub(1, 1) == "{" then
        local block = consume_block(lines, cursor, bare.rest, "bare edge")
        if not block then return nil end
        return {
          element = ast.body_element({
            kind = ast.bare_edge_body_kind({ targets = bare.targets, code = block.code }),
            source = bare.full_match,
            line = line_number,
          }),
          remainder = block.remainder,
          advanced = cursor.index > saved_index,
        }
      elseif end_of_member(bare.rest) or bare.rest:sub(1, 1) == "." then
        local fluent = parse_member_fluents(lines, cursor, bare.rest, true)
        if not end_of_member(bare.rest) and (#fluent.calls == 0 or not end_of_member(fluent.remainder)) then
          return nil
        end
        return {
          element = ast.body_element({
            kind = ast.bare_edge_body_kind({
              targets = bare.targets,
              fluent_chain = fluent.calls,
            }),
            source = bare.full_match,
            line = line_number,
          }),
          remainder = fluent.remainder,
          advanced = cursor.index > saved_index,
        }
      end
    end
  end
  return regex
end

local function parse_body_elements(lines, cursor, initial_text)
  local elements = {}
  local line_number = cursor.index
  local next_index = line_number + 1
  local remaining = initial_text or lines[line_number]
  local member_cursor = { index = line_number }
  while true do
    local text = trim(remaining)
    if text == "" or text:sub(1, 1) == "#" then
      break
    end
    member_cursor.index = line_number
    local parsed = parse_single_element(text, lines, member_cursor, line_number, #elements == 0)
    if not parsed then
      elements[#elements + 1] = ast.body_element({
        kind = ast.raw_body_kind({ text = text }),
        source = text,
        line = line_number,
      })
      break
    end
    elements[#elements + 1] = parsed.element
    remaining = parsed.remainder
    if parsed.advanced then
      next_index = math.max(next_index, member_cursor.index)
      line_number = block_remainder_origin(line_number, member_cursor.index, remaining)
    end
    if not parsed.advanced and trim(remaining) == text then
      break
    end
  end
  if #elements > 0 then
    cursor.index = next_index
  end
  return elements
end

local function collect_body(lines, start_index)
  local body = {}
  local cursor = { index = start_index }
  while cursor.index <= #lines do
    local text = trim(lines[cursor.index])
    local line_number = cursor.index
    if text == "" or text:sub(1, 1) == "#" then
      cursor.index = cursor.index + 1
    elseif looks_like_header(text) then
      break
    else
      local elements = parse_body_elements(lines, cursor)
      if #elements == 0 then
        body[#body + 1] = ast.body_element({
          kind = ast.raw_body_kind({ text = text }),
          source = text,
          line = line_number,
        })
        cursor.index = cursor.index + 1
      else
        for _, element in ipairs(elements) do
          body[#body + 1] = element
        end
      end
    end
  end
  return { body = body, next_index = cursor.index }
end

function M.parse_spec(source, options)
  if type(source) ~= "string" then
    parse_fail(1, "source must be a string")
  end
  if options == nil then options = {} end
  if type(options) ~= "table" then parse_fail(1, "parse options must be a table") end
  local source_id = options.source_id == nil and "inline" or options.source_id
  if type(source_id) ~= "string" or source_id == "" then
    parse_fail(1, "source_id must be a nonempty string")
  elseif not json.validate_utf8(source_id) then
    parse_fail(1, "source_id must be valid UTF-8")
  end
  if options.trace ~= nil and not trace.is_trace_emitter(options.trace) then
    parse_fail(1, "trace must be a LinkedSpecTraceEmitter")
  end
  return trace_support.run(
    options.trace,
    "lua_frontend:parse_spec",
    "source_bytes=" .. #source,
    function()
      local valid_utf8, invalid_position = json.validate_utf8(source)
      if not valid_utf8 then
        parse_fail(1, "source is not valid UTF-8 at byte " .. invalid_position)
      end
      local lines = split_lines(source)
      local rules = {}
      local index = skip_blanks_and_comments(lines, 1)
      while index <= #lines do
        local parsed_header = parse_header(lines, index)
        if parsed_header then
          local header = parsed_header.header
          local body_start = parsed_header.next_index
          local inline_elements = {}
          if trim(header.rest) ~= "" then
            local inline_cursor = { index = header.line }
            inline_elements = parse_body_elements(lines, inline_cursor, header.rest)
            if inline_cursor.index > body_start then
              body_start = inline_cursor.index
            end
          end
          local collected = collect_body(lines, body_start)
          local body = {}
          for _, element in ipairs(inline_elements) do
            body[#body + 1] = element
          end
          for _, element in ipairs(collected.body) do
            body[#body + 1] = element
          end
          rules[#rules + 1] = ast.rule({ header = header, body = body })
          index = collected.next_index
        else
          if #rules == 0 then
            parse_fail(
              index,
              "expected rule definition to start with a rule label (Word: or Word::), got: " .. trim(lines[index])
            )
          end
          index = index + 1
        end
      end
      trace_support.decision(
        options.trace,
        "lua_frontend:parse_spec:rules",
        true,
        "rule_count=" .. #rules
      )
      return ast.spec_file({ source_id = source_id, rules = rules })
    end,
    function(spec) return "ok rule_count=" .. #spec.rules end
  )
end

return M
