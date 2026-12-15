struct SpecParseException <: Exception
    line::Int
    message::String
end

Base.showerror(io::IO, error::SpecParseException) = print(io, "SpecParseException(line ", error.line, "): ", error.message)

mutable struct _LineCursor
    index::Int
end

struct _ParsedHeader
    header::RuleHeader
    next_index::Int
end

struct _CollectedBody
    body::Vector{BodyElement}
    next_index::Int
end

struct _ParsedElement
    element::BodyElement
    remainder::String
    advanced::Bool
end

struct _SpecActionSourceExtent
    start_line::Int
    start_column::Int
    stop_line::Int
    stop_column::Int
end

struct _SpecSourceLocations
    regex_columns::Dict{Int,Vector{Int}}
    action_extents::IdDict{BodyElement,_SpecActionSourceExtent}
end

_SpecSourceLocations() = _SpecSourceLocations(
    Dict{Int,Vector{Int}}(),
    IdDict{BodyElement,_SpecActionSourceExtent}(),
)

struct _ConsumedBlock
    code::String
    remainder::String
    source::String
end

struct _AttachedCode
    code::String
    remainder::String
end

struct _FluentParse
    calls::Vector{FluentCall}
    remainder::String
    unfinished::Bool
end

struct _ParenContent
    content::String
    close_index::Int
end

struct _BoundedMode
    base::String
    min::Int
    max::Union{Nothing,Int}
end

struct _ScanResult
    text::String
    depth::Int
    regex_end::Union{Nothing,Tuple{Int,Int}}
    quote_char::Union{Nothing,Char}
end

const _REGEX_PATTERN = r"^/([^/\\]*(?:\\.[^/\\]*)*)/"
const _NAMED_REGEX_PATTERN = r"^([^/=#]+?)[ \t]*=[ \t]*/([^/\\]*(?:\\.[^/\\]*)*)/"
const _LIFECYCLE_PATTERN = r"^(I|LS|LE|LX|E|EX|IT)\b"
const _SPLIT_PATTERN = r"^@[ \t]*(capture_slice|capture_from_here|move_pos|mark[ \t]*\([ \t]*\w+[ \t]*\))"
const _CAPTURE_GAPS_PATTERN = r"^@capture_gaps\b"
const _CONDITIONAL_PATTERN = r"^-\?[ \t]+\w+"
const _FLUENT_PATTERN = r"^\.[ \t]*\w+"
const _BOUNDED_MODE_PATTERN = r"^(AND|OR)\{(\d*)(?:,(\d*))?\}$"

function _starts_with_at(text::String, prefix::AbstractString, offset::Int)
    return 1 <= offset <= ncodeunits(text) && startswith(SubString(text, offset), prefix)
end

function _skip_horizontal_space(text::String, offset::Int)
    cursor = offset
    while cursor <= ncodeunits(text)
        unit = codeunit(text, cursor)
        if unit != 0x20 && unit != 0x09
            break
        end
        cursor += 1
    end
    return cursor
end

function _substring_before(text::String, stop::Int)
    if stop <= firstindex(text)
        return ""
    end
    return String(SubString(text, firstindex(text), prevind(text, stop)))
end

function _substring_between(text::String, start::Int, stop::Int)
    if start >= stop
        return ""
    end
    return String(SubString(text, start, prevind(text, stop)))
end

function _substring_from(text::String, start::Int)
    return start > ncodeunits(text) ? "" : String(SubString(text, start))
end

function _take_rule_label_at(input::AbstractString, offset::Int)
    text = String(input)
    if offset < firstindex(text) || offset > ncodeunits(text)
        return nothing
    end
    scan = take_rule_label_prefix(SubString(text, offset))
    if scan === nothing
        return nothing
    end
    return (; label = scan.label, end_offset = offset + ncodeunits(scan.label))
end

function _parse_rule_header_fields(input::AbstractString)
    text = String(input)
    scan = take_rule_label_prefix(text)
    if scan === nothing
        return nothing
    end

    offset = _skip_horizontal_space(text, firstindex(text) + ncodeunits(scan.label))
    is_top = false
    if _starts_with_at(text, "::", offset)
        is_top = true
        offset += 2
    elseif _starts_with_at(text, ":", offset)
        offset += 1
    else
        return nothing
    end
    if _starts_with_at(text, ":", offset)
        return nothing
    end

    offset = _skip_horizontal_space(text, offset)
    mode_start = offset
    while offset <= ncodeunits(text)
        unit = codeunit(text, offset)
        if unit == 0x20 || unit == 0x09 || unit == 0x2F
            break
        end
        offset = nextind(text, offset)
    end
    mode_raw = _substring_between(text, mode_start, offset)
    offset = _skip_horizontal_space(text, offset)
    return (;
        label = scan.label,
        is_top,
        mode_raw,
        body_raw = _substring_from(text, mode_start),
        rest_raw = _substring_from(text, offset),
    )
end

function _parse_index_at(input::AbstractString, offset::Int; allow_space::Bool)
    text = String(input)
    cursor = allow_space ? _skip_horizontal_space(text, offset) : offset
    if !_starts_with_at(text, "[", cursor)
        return nothing
    end
    cursor += 1
    digits_start = cursor
    while cursor <= ncodeunits(text)
        unit = codeunit(text, cursor)
        if unit < 0x30 || unit > 0x39
            break
        end
        cursor += 1
    end
    if cursor == digits_start || !_starts_with_at(text, "]", cursor)
        return nothing
    end
    index = tryparse(Int, _substring_between(text, digits_start, cursor))
    if index === nothing
        return nothing
    end
    return (; index, end_offset = cursor + 1)
end

function _is_ascii_digits(value::AbstractString)
    isempty(value) && return false
    return all(byte -> 0x30 <= byte <= 0x39, codeunits(value))
end

function _parse_action_selector_at(input::AbstractString, offset::Int)
    text = String(input)
    if !_starts_with_at(text, "[", offset)
        return (; kind = "unindexed", authored = nothing, index = 0, end_offset = offset)
    end

    close_offset = findnext(']', text, offset + 1)
    block_offset = findnext('{', text, offset + 1)
    if close_offset !== nothing &&
            (block_offset === nothing || close_offset < block_offset)
        authored = strip(_substring_between(text, offset + 1, close_offset))
        end_offset = nextind(text, close_offset)
        if _is_ascii_digits(authored)
            index = tryparse(Int, authored)
            if index !== nothing
                return (; kind = "numeric", authored = index, index, end_offset)
            end
        end
        if is_rule_label(authored)
            return (; kind = "named", authored, index = 0, end_offset)
        end
        return (; kind = "invalid", authored, index = 0, end_offset)
    end

    end_offset = offset + 1
    while end_offset <= ncodeunits(text)
        unit = codeunit(text, end_offset)
        if unit in (0x20, 0x09, 0x7B)
            break
        end
        end_offset = nextind(text, end_offset)
    end
    authored = strip(_substring_between(text, offset + 1, end_offset))
    return (; kind = "invalid", authored, index = 0, end_offset)
end

function _has_valid_edge_remainder(input::AbstractString, offset::Int)
    text = String(input)
    if offset > ncodeunits(text)
        return true
    end
    begins_with_space = codeunit(text, offset) in (0x20, 0x09)
    trimmed_offset = _skip_horizontal_space(text, offset)
    trimmed = _substring_from(text, trimmed_offset)
    if isempty(trimmed) || startswith(trimmed, "#")
        return true
    end
    if startswith(trimmed, "{") || startswith(trimmed, ".") ||
            startswith(trimmed, "->") || startswith(trimmed, "=>")
        return true
    end
    return begins_with_space && (
        startswith(trimmed, "/") ||
        match(_LIFECYCLE_PATTERN, trimmed) !== nothing ||
        match(_CAPTURE_GAPS_PATTERN, trimmed) !== nothing ||
        match(_SPLIT_PATTERN, trimmed) !== nothing ||
        match(_CONDITIONAL_PATTERN, trimmed) !== nothing
    )
end

function _parse_action_edge_prefix(input::AbstractString)
    text = String(input)
    if !startswith(text, "->")
        return nothing
    end
    offset = _skip_horizontal_space(text, 3)
    labels = String[]
    while true
        target = _take_rule_label_at(text, offset)
        if target === nothing
            return nothing
        end
        push!(labels, target.label)
        offset = target.end_offset

        after_space = _skip_horizontal_space(text, offset)
        if !_starts_with_at(text, "|", after_space)
            break
        end
        offset = _skip_horizontal_space(text, after_space + 1)
        if _take_rule_label_at(text, offset) === nothing
            return nothing
        end
    end

    selector = _parse_action_selector_at(text, offset)
    end_offset = selector.end_offset
    if !_has_valid_edge_remainder(text, end_offset)
        return nothing
    end
    return (;
        targets = [
            EdgeTarget(
                label = label,
                index = selector.index,
                selector_kind = selector.kind,
                authored_selector = selector.authored,
            ) for label in labels
        ],
        end_offset,
    )
end

function _parse_blind_edge_prefix(input::AbstractString)
    text = String(input)
    if !startswith(text, "=>")
        return nothing
    end
    target = _take_rule_label_at(text, _skip_horizontal_space(text, 3))
    if target === nothing
        return nothing
    end
    parsed_index = _parse_index_at(text, target.end_offset; allow_space = true)
    end_offset = parsed_index === nothing ? target.end_offset : parsed_index.end_offset
    if !_has_valid_edge_remainder(text, end_offset)
        return nothing
    end
    return (;
        target = target.label,
        index = parsed_index === nothing ? nothing : parsed_index.index,
        end_offset,
    )
end

function _parse_bare_edge_prefix(input::AbstractString)
    text = String(input)
    offset = firstindex(text)
    labels = String[]
    while true
        target = _take_rule_label_at(text, offset)
        if target === nothing
            return nothing
        end
        push!(labels, target.label)
        offset = target.end_offset

        after_space = _skip_horizontal_space(text, offset)
        if !_starts_with_at(text, "|", after_space)
            break
        end
        offset = _skip_horizontal_space(text, after_space + 1)
        if _take_rule_label_at(text, offset) === nothing
            return nothing
        end
    end

    selector = _parse_action_selector_at(text, _skip_horizontal_space(text, offset))
    return (;
        targets = [
            BareEdgeTarget(
                label = label,
                index = selector.kind == "numeric" ? selector.index : nothing,
                selector_kind = selector.kind,
                authored_selector = selector.authored,
            ) for label in labels
        ],
        end_offset = selector.kind == "unindexed" ? offset : selector.end_offset,
    )
end

_starts_with_edge_token(input::AbstractString) = startswith(input, "->") || startswith(input, "=>")

function parse_spec(
    source::AbstractString;
    source_id::AbstractString = "inline",
    trace::Union{Nothing,LinkedSpecTraceEmitter} = nothing,
)
    return _parse_spec_with_trace(String(source), String(source_id), trace, nothing)
end

function _parse_spec_with_trace(
    source_text::String,
    source_id::String,
    trace::Union{Nothing,LinkedSpecTraceEmitter},
    source_locations,
)
    if trace === nothing
        return _parse_spec(source_text, source_id, source_locations)
    end

    scope = enter_trace_scope!(
        trace,
        "julia_frontend:parse_spec",
        "bytes=$(ncodeunits(source_text)) lines=$(length(split(source_text, '\n'; keepempty = true)))",
        LinkedSpecTraceLow,
    )
    exit_details = "status=error error=unknown"
    try
        spec = _parse_spec(source_text, source_id, source_locations)
        trace_decision!(
            trace,
            "julia_frontend:parse_spec:result",
            true,
            "rules=$(length(spec.rules)) functions=$(length(spec.functions))",
            LinkedSpecTraceMedium,
        )
        exit_details = "status=ok rules=$(length(spec.rules))"
        return spec
    catch error
        message = sprint(showerror, error)
        trace_decision!(
            trace,
            "julia_frontend:parse_spec:result",
            false,
            "error=$message",
            LinkedSpecTraceMedium,
        )
        exit_details = "status=error error=$message"
        rethrow()
    finally
        exit_trace_scope!(trace, scope, exit_details)
    end
end

function _parse_spec(source::String, source_id::String, source_locations)
    lines = split(source, '\n'; keepempty = true)
    rules = Rule[]
    index = _skip_blanks_and_comments(lines, 1)

    while index <= length(lines)
        parsed_header = _parse_rule_header(lines, index)
        if parsed_header !== nothing
            header = parsed_header.header
            rest = strip(header.rest)
            body_start_index = parsed_header.next_index
            inline_elements = BodyElement[]

            if !isempty(rest)
                inline_cursor = _LineCursor(header.line)
                parsed_inline = _parse_inline_body(rest, header.line, lines, inline_cursor, source_locations)
                if parsed_inline !== nothing
                    inline_elements = parsed_inline
                    if inline_cursor.index > body_start_index
                        body_start_index = inline_cursor.index
                    end
                end
            end

            collected = _collect_body(lines, body_start_index, source_locations)
            push!(rules, Rule(header = header, body = vcat(inline_elements, collected.body)))
            index = collected.next_index
            continue
        end

        if isempty(rules)
            throw(SpecParseException(index, "expected rule definition to start with a rule label (Word: or Word::), got: $(strip(lines[index]))"))
        end
        index += 1
    end

    return SpecFile(source_id = source_id, rules = rules)
end

function _skip_blanks_and_comments(lines::Vector{SubString{String}}, index::Int)
    next = index
    while next <= length(lines)
        trimmed = strip(lines[next])
        if isempty(trimmed) || startswith(trimmed, "#")
            next += 1
        else
            break
        end
    end
    return next
end

function _parse_rule_header(lines, index::Int)
    if index > length(lines)
        return nothing
    end

    trimmed = strip(lines[index])
    fields = _parse_rule_header_fields(trimmed)
    if fields === nothing
        return nothing
    end

    label = fields.label
    mode_raw = fields.mode_raw
    rest_raw = fields.rest_raw
    parsed_mode = _parse_mode_suffix_strict(mode_raw)

    if parsed_mode === nothing
        rest = fields.body_raw
        mode = default_rule_mode()
    else
        rest = rest_raw
        mode = parsed_mode
    end

    return _ParsedHeader(RuleHeader(label, fields.is_top, mode, rest, index), index + 1)
end

function _parse_mode_suffix_strict(raw::AbstractString)
    if isempty(raw)
        return default_rule_mode()
    end

    bounded = _parse_bounded(raw)
    if bounded !== nothing
        if bounded.base == "AND"
            return and_bounded_rule_mode(min = bounded.min, max = bounded.max)
        elseif bounded.base == "OR"
            return or_bounded_rule_mode(min = bounded.min, max = bounded.max)
        end
        return nothing
    end

    if raw == "AND"
        return RuleMode("And")
    elseif raw == "AND+"
        return RuleMode("AndPlus")
    elseif raw == "OR"
        return RuleMode("Or")
    elseif raw == "OR+"
        return RuleMode("OrPlus")
    elseif raw == "&"
        return RuleMode("Single")
    elseif raw == "|"
        return RuleMode("Pipe")
    elseif raw == "+"
        return RuleMode("Plus")
    elseif raw == "*"
        return RuleMode("Star")
    elseif raw == "?"
        return RuleMode("Optional")
    end
    return nothing
end

function _parse_bounded(raw::AbstractString)
    match_result = match(_BOUNDED_MODE_PATTERN, raw)
    if match_result === nothing
        return nothing
    end

    min_text = match_result.captures[2]
    max_text = match_result.captures[3]
    min_value = isempty(min_text) ? 0 : tryparse(Int, min_text)
    if min_value === nothing
        return nothing
    end

    max_value = nothing
    if max_text === nothing
        max_value = min_value
    elseif isempty(max_text)
        max_value = nothing
    else
        parsed_max = tryparse(Int, max_text)
        if parsed_max === nothing || parsed_max < min_value
            return nothing
        end
        max_value = parsed_max
    end

    return _BoundedMode(match_result.captures[1], min_value, max_value)
end

function _parse_inline_body(rest::AbstractString, line_number::Int, lines, cursor::_LineCursor, source_locations)
    elements = BodyElement[]
    remaining = strip(rest)

    while !isempty(remaining)
        trimmed = strip(remaining)
        if isempty(trimmed) || startswith(trimmed, "#")
            break
        end

        before = trimmed
        element_cursor = _LineCursor(line_number)
        parsed = _parse_single_element(
            trimmed,
            lines,
            element_cursor,
            line_number,
            source_locations;
            allow_bare_edge = isempty(elements),
        )
        if parsed === nothing
            push!(elements, BodyElement(RawBodyElementKind(trimmed), trimmed, line_number))
            break
        end
        push!(elements, parsed.element)
        stop_line = parsed.advanced ? element_cursor.index - 1 : line_number
        _record_action_extent!(source_locations, parsed, trimmed, lines, line_number, stop_line)
        if parsed.advanced
            cursor.index = element_cursor.index
            line_number = cursor.index - 1
        end
        remaining = parsed.remainder
        if strip(remaining) == before
            break
        end
    end

    return isempty(elements) ? nothing : elements
end

function _collect_body(lines, start::Int, source_locations)
    body = BodyElement[]
    cursor = _LineCursor(start)

    while cursor.index <= length(lines)
        trimmed = strip(lines[cursor.index])
        line_number = cursor.index

        if isempty(trimmed) || startswith(trimmed, "#")
            cursor.index += 1
            continue
        end

        if _parse_rule_header_fields(trimmed) !== nothing
            break
        end

        elements = _parse_body_elements(lines, cursor, source_locations)
        _collect_action_edge_fluent_continuation_lines(lines, cursor, elements, source_locations)
        if isempty(elements)
            push!(body, BodyElement(RawBodyElementKind(trimmed), trimmed, line_number))
            cursor.index += 1
        else
            append!(body, elements)
        end
    end

    return _CollectedBody(body, cursor.index)
end

function _collect_action_edge_fluent_continuation_lines(
    lines, cursor::_LineCursor, elements::Vector{BodyElement}, source_locations,
)
    if isempty(elements)
        return nothing
    end

    last_kind = elements[end].kind
    if !(last_kind isa ActionEdgeBodyElementKind)
        return nothing
    end

    while cursor.index <= length(lines)
        trimmed = strip(lines[cursor.index])
        if isempty(trimmed) || startswith(trimmed, "#") || !startswith(trimmed, ".")
            break
        end

        call_cursor = _LineCursor(cursor.index)
        parsed = _collect_fluent_chain(lines, call_cursor, trimmed)
        remainder = strip(parsed.remainder)
        if parsed.unfinished || isempty(parsed.calls) || (!isempty(remainder) && !startswith(remainder, "#"))
            break
        end

        append!(last_kind.fluent_chain, parsed.calls)
        cursor.index = max(cursor.index + 1, call_cursor.index)
        if source_locations !== nothing
            element = last(elements)
            extent = get(source_locations.action_extents, element, nothing)
            if extent !== nothing
                stop_line = cursor.index - 1
                stop_column = length(rstrip(lines[stop_line])) - length(remainder)
                source_locations.action_extents[element] = _SpecActionSourceExtent(
                    extent.start_line, extent.start_column, stop_line, stop_column,
                )
            end
        end
    end
    return nothing
end

function _parse_body_elements(lines, cursor::_LineCursor, source_locations)
    elements = BodyElement[]
    line = String(lines[cursor.index])
    line_number = cursor.index
    remaining = strip(line)
    advanced_past_current_line = false

    while true
        trimmed = strip(remaining)
        if isempty(trimmed) || startswith(trimmed, "#")
            break
        end

        element_cursor = _LineCursor(line_number)
        parsed = _parse_single_element(
            trimmed,
            lines,
            element_cursor,
            line_number,
            source_locations;
            allow_bare_edge = isempty(elements),
        )
        if parsed === nothing
            push!(elements, BodyElement(RawBodyElementKind(trimmed), trimmed, line_number))
            break
        end

        push!(elements, parsed.element)
        stop_line = parsed.advanced ? element_cursor.index - 1 : line_number
        _record_action_extent!(source_locations, parsed, trimmed, lines, line_number, stop_line)
        remaining = parsed.remainder
        if parsed.advanced
            cursor.index = element_cursor.index
            line_number = cursor.index - 1
            advanced_past_current_line = true
        end
        if isempty(strip(remaining))
            break
        end
    end

    if !isempty(elements) && !advanced_past_current_line
        cursor.index += 1
    end

    return elements
end

function _record_action_extent!(locations, parsed, trimmed, lines, start_line, stop_line)
    locations === nothing && return nothing
    element = parsed.element
    element.kind isa Union{ActionEdgeBodyElementKind,BlindEdgeBodyElementKind,BareEdgeBodyElementKind} ||
        return nothing

    start_text = rstrip(lines[start_line])
    stop_text = rstrip(lines[stop_line])
    remainder = strip(parsed.remainder)
    # Both slices come from the same parsed occurrence. Use scalar columns
    # so function-shell masking leaves locations in the original source valid.
    endswith(start_text, trimmed) && endswith(stop_text, remainder) || return nothing
    start_column = length(start_text) - length(trimmed) + length(element.source)
    stop_column = length(stop_text) - length(remainder)
    locations.action_extents[element] = _SpecActionSourceExtent(
        start_line, start_column, stop_line, stop_column,
    )
    return nothing
end

function _parsed_regex_element(kind, token, trimmed, lines, line_number, source_locations)
    if source_locations !== nothing
        line = rstrip(lines[line_number])
        if endswith(line, trimmed)
            # The function shell preserves scalar columns when masking authored text.
            push!(get!(Vector{Int}, source_locations.regex_columns, line_number), length(line) - length(trimmed))
        end
    end
    return _ParsedElement(BodyElement(kind, token, line_number), _drop_prefix(trimmed, token), false)
end

function _parsed_named_regex_element(named, trimmed, lines, line_number, source_locations)
    kind = RegexBodyElementKind(named.captures[2]; slot_id = strip(named.captures[1]))
    return _parsed_regex_element(kind, named.match, trimmed, lines, line_number, source_locations)
end

function _parse_single_element(
    trimmed::AbstractString,
    lines,
    cursor::_LineCursor,
    line_number::Int,
    source_locations;
    allow_bare_edge::Bool,
)
    named_regex_match = match(_NAMED_REGEX_PATTERN, trimmed)
    if named_regex_match !== nothing && is_rule_label(strip(named_regex_match.captures[1]))
        return _parsed_named_regex_element(named_regex_match, trimmed, lines, line_number, source_locations)
    end

    regex_match = match(_REGEX_PATTERN, trimmed)
    if regex_match !== nothing
        kind = RegexBodyElementKind(regex_match.captures[1])
        return _parsed_regex_element(kind, regex_match.match, trimmed, lines, line_number, source_locations)
    end

    action_prefix = _parse_action_edge_prefix(trimmed)
    if action_prefix !== nothing
        full_match = _substring_before(String(trimmed), action_prefix.end_offset)
        targets = action_prefix.targets
        rest = lstrip(_drop_prefix(trimmed, full_match))
        saved_index = cursor.index

        attached = _parse_attached_fluent_when_chain(lines, cursor, rest)
        if attached !== nothing
            return _ParsedElement(
                BodyElement(ActionEdgeBodyElementKind(targets = targets, code = attached.code), full_match, line_number),
                attached.remainder,
                cursor.index > saved_index,
            )
        end

        if startswith(rest, "{")
            block = _consume_block_from_rest(lines, cursor, rest)
            if block === nothing
                return nothing
            end
            return _ParsedElement(
                BodyElement(ActionEdgeBodyElementKind(targets = targets, code = block.code), full_match, line_number),
                block.remainder,
                cursor.index > saved_index,
            )
        end

        fluent = _collect_fluent_chain(lines, cursor, rest)
        fluent.unfinished && return _malformed_compact_element(trimmed, line_number)
        return _ParsedElement(
            BodyElement(ActionEdgeBodyElementKind(targets = targets, fluent_chain = fluent.calls), full_match, line_number),
            fluent.remainder,
            cursor.index > saved_index,
        )
    end

    blind_prefix = _parse_blind_edge_prefix(trimmed)
    if blind_prefix !== nothing
        full_match = _substring_before(String(trimmed), blind_prefix.end_offset)
        target = blind_prefix.target
        index = blind_prefix.index
        rest = lstrip(_drop_prefix(trimmed, full_match))
        saved_index = cursor.index

        if startswith(rest, "{")
            block = _consume_block_from_rest(lines, cursor, rest)
            if block === nothing
                return nothing
            end
            code = block.code
            fluent_chain = FluentCall[]
            remainder = block.remainder
        else
            fluent = _collect_fluent_chain(lines, cursor, rest)
            fluent.unfinished && return _malformed_compact_element(trimmed, line_number)
            code = nothing
            fluent_chain = fluent.calls
            remainder = fluent.remainder
        end

        return _ParsedElement(
            BodyElement(
                BlindEdgeBodyElementKind(
                    target = target,
                    index = index,
                    code = code,
                    fluent_chain = fluent_chain,
                ),
                full_match,
                line_number,
            ),
            remainder,
            cursor.index > saved_index,
        )
    end

    lifecycle_match = match(_LIFECYCLE_PATTERN, trimmed)
    if lifecycle_match !== nothing
        full_match = lifecycle_match.match
        marker = lifecycle_match.captures[1]
        rest = lstrip(_drop_prefix(trimmed, full_match))
        saved_index = cursor.index

        attached = _parse_attached_fluent_when_chain(lines, cursor, rest)
        if attached !== nothing
            return _ParsedElement(
                BodyElement(CodeBlockBodyElementKind(marker, attached.code), full_match, line_number),
                attached.remainder,
                cursor.index > saved_index,
            )
        end

        if startswith(rest, "{")
            block = _consume_block_from_rest(lines, cursor, rest; retain_wrapper = true)
            if block === nothing
                return nothing
            end
            suffix = _drop_prefix(trimmed, full_match)
            brace_index = findfirst(==('{'), suffix)
            return _ParsedElement(
                BodyElement(
                    CodeBlockBodyElementKind(marker, block.code),
                    full_match * _substring_before(String(suffix), brace_index) * block.source,
                    line_number,
                ),
                block.remainder,
                cursor.index > saved_index,
            )
        end

        if startswith(rest, ".")
            fluent = _collect_fluent_chain(lines, cursor, rest)
            fluent.unfinished && return _malformed_compact_element(trimmed, line_number)
            code = _fluent_calls_to_statement_code(fluent.calls)
            if code !== nothing
                return _ParsedElement(
                    BodyElement(CodeBlockBodyElementKind(marker, code), full_match, line_number),
                    fluent.remainder,
                    cursor.index > saved_index,
                )
            end
        end

        return _ParsedElement(BodyElement(LifecycleMarkerBodyElementKind(marker), full_match, line_number), rest, false)
    end

    capture_gaps_match = match(_CAPTURE_GAPS_PATTERN, trimmed)
    if capture_gaps_match !== nothing
        full_match = capture_gaps_match.match
        return _ParsedElement(
            BodyElement(CaptureGapsDirectiveBodyElementKind(), full_match, line_number),
            _drop_prefix(trimmed, full_match),
            false,
        )
    end

    split_match = match(_SPLIT_PATTERN, trimmed)
    if split_match !== nothing
        full_match = split_match.match
        return _ParsedElement(
            BodyElement(SplitMarkerBodyElementKind(full_match), full_match, line_number),
            _drop_prefix(trimmed, full_match),
            false,
        )
    end

    conditional_match = match(_CONDITIONAL_PATTERN, trimmed)
    if conditional_match !== nothing
        full_match = conditional_match.match
        return _ParsedElement(
            BodyElement(ConditionalBodyElementKind(strip(_drop_prefix(full_match, "-?"))), full_match, line_number),
            _drop_prefix(trimmed, full_match),
            false,
        )
    end

    fluent_match = match(_FLUENT_PATTERN, trimmed)
    if fluent_match !== nothing
        full_match = fluent_match.match
        saved_index = cursor.index
        fluent = _collect_fluent_chain(lines, cursor, trimmed)
        fluent.unfinished && return _malformed_compact_element(trimmed, line_number)
        isempty(fluent.calls) && return nothing
        return _ParsedElement(
            BodyElement(FluentChainBodyElementKind(calls = fluent.calls), full_match, line_number),
            fluent.remainder,
            cursor.index > saved_index,
        )
    end

    if startswith(trimmed, "{")
        saved_index = cursor.index
        block = _consume_block_from_rest(lines, cursor, trimmed; retain_wrapper = true)
        if block === nothing
            return nothing
        end
        return _ParsedElement(
            BodyElement(CodeBlockBodyElementKind("I", block.code), block.source, line_number),
            block.remainder,
            cursor.index > saved_index,
        )
    end

    # Recognized body members own their source before an invalid slot name can
    # claim them. A bare child's block can itself contain a regex assignment.
    if allow_bare_edge
        bare = _parse_bare_edge(trimmed, lines, cursor, line_number)
        if bare !== nothing
            return bare
        end
    end

    if named_regex_match !== nothing
        return _parsed_named_regex_element(named_regex_match, trimmed, lines, line_number, source_locations)
    end

    return nothing
end

function _parse_bare_edge(trimmed::AbstractString, lines, cursor::_LineCursor, line_number::Int)
    bare_prefix = _parse_bare_edge_prefix(trimmed)
    if bare_prefix === nothing
        return nothing
    end

    full_match = _substring_before(String(trimmed), bare_prefix.end_offset)
    targets = bare_prefix.targets
    rest = lstrip(_drop_prefix(trimmed, full_match))
    saved_index = cursor.index

    if isempty(rest) || startswith(rest, "#")
        return _ParsedElement(
            BodyElement(BareEdgeBodyElementKind(targets = targets), full_match, line_number),
            rest,
            false,
        )
    end

    if startswith(rest, "{")
        block = _consume_block_from_rest(lines, cursor, rest)
        if block === nothing
            return nothing
        end
        return _ParsedElement(
            BodyElement(
                BareEdgeBodyElementKind(targets = targets, code = block.code),
                full_match,
                line_number,
            ),
            block.remainder,
            cursor.index > saved_index,
        )
    end

    if startswith(rest, ".")
        fluent = _collect_fluent_chain(lines, cursor, rest)
        fluent.unfinished && return _malformed_compact_element(trimmed, line_number)
        remainder = strip(fluent.remainder)
        if isempty(fluent.calls) || (!isempty(remainder) && !startswith(remainder, "#"))
            return nothing
        end
        return _ParsedElement(
            BodyElement(
                BareEdgeBodyElementKind(targets = targets, fluent_chain = fluent.calls),
                full_match,
                line_number,
            ),
            fluent.remainder,
            cursor.index > saved_index,
        )
    end

    return nothing
end

function _malformed_compact_element(text::AbstractString, line_number::Int)
    return _ParsedElement(BodyElement(RawBodyElementKind(text), text, line_number), "", false)
end

function _consume_block_from_rest(
    lines,
    cursor::_LineCursor,
    rest::AbstractString;
    retain_wrapper::Bool = false,
    normalize_code::Bool = false,
)
    start_brace = findfirst(==('{'), rest)
    if start_brace === nothing
        return nothing
    end

    opening_line = cursor.index
    remainder = _after_index(rest, start_brace)
    depth = 1
    content = ""
    first_scan = _scan_line_for_braces(remainder, depth, lines, cursor.index, nothing)
    depth = first_scan.depth
    regex_end = first_scan.regex_end
    quote_char = first_scan.quote_char
    source = "{" * first_scan.text

    if depth == 0
        block_content = endswith(first_scan.text, "}") ? strip(_drop_last_char(first_scan.text)) : strip(first_scan.text)
        return _ConsumedBlock(block_content, strip(_drop_prefix(remainder, first_scan.text)), source)
    end

    # The caller trimmed the opening physical line before block collection.
    # Recover its suffix so the raw body keeps CRLF and trailing spaces.
    opening_text = lines[opening_line]
    source *= _drop_prefix(opening_text, rstrip(opening_text))
    if normalize_code && !isempty(strip(first_scan.text))
        content = _block_code_line(first_scan.text, false, first_scan, cursor.index)
    end

    cursor.index += 1
    while cursor.index <= length(lines) && depth > 0
        line = String(lines[cursor.index])
        starts_in_literal = quote_char !== nothing || (regex_end !== nothing && regex_end[1] >= cursor.index)
        scanned = _scan_line_for_braces(line, depth, lines, cursor.index, regex_end, quote_char)
        depth = scanned.depth
        regex_end = scanned.regex_end
        quote_char = scanned.quote_char
        source *= "\n" * scanned.text

        if depth == 0
            if normalize_code
                without_close = _drop_last_char(scanned.text)
                if !isempty(strip(without_close))
                    if !isempty(content)
                        content *= "\n"
                    end
                    content *= _block_code_line(without_close, starts_in_literal, scanned, cursor.index)
                end
            else
                content = _drop_last_char(_after_index(source, firstindex(source)))
            end
            cursor.index += 1
            return _ConsumedBlock(strip(content), strip(_drop_prefix(line, scanned.text)), source)
        end

        if normalize_code
            if !isempty(content)
                content *= "\n"
            end
            content *= _block_code_line(line, starts_in_literal, scanned, cursor.index)
        end
        cursor.index += 1
    end

    # Only lifecycle elements retain their original wrapper for validation.
    retain_wrapper || throw(SpecParseException(opening_line, "unterminated action block"))
    return _ConsumedBlock(strip(_after_index(source, firstindex(source))), "", source)
end

function _block_code_line(text::String, starts_in_literal::Bool, scanned::_ScanResult, line_index::Int)
    ends_in_literal = scanned.quote_char !== nothing ||
        (scanned.regex_end !== nothing && scanned.regex_end[1] > line_index)
    content = starts_in_literal ? text : lstrip(text)
    return ends_in_literal ? content : rstrip(content)
end

function _attached_body_code(block::_ConsumedBlock)
    # Rebuilding a branch after trimming must not put its generated brace
    # inside the final comment. Keep literal hashes unchanged.
    code = block.code
    occursin('#', code) || return code
    state = _ActionScanState()
    for (position, ch) in enumerate(code)
        _action_consume_scan_char!(state, code, position - 1, ch)
    end
    return state.in_comment ? code * "\n" : code
end

function _parse_attached_fluent_when_chain(lines, cursor::_LineCursor, rest::AbstractString)
    after_when = _strip_required_dot_keyword(rest, "when")
    if after_when === nothing
        return nothing
    end

    remaining = lstrip(after_when)
    if !startswith(remaining, "(")
        return nothing
    end

    condition_cursor = _LineCursor(cursor.index)
    condition = _collect_fluent_chain(lines, condition_cursor, ".when" * remaining)
    if condition.unfinished || length(condition.calls) != 1
        return nothing
    end
    remaining = lstrip(condition.remainder)
    if !startswith(remaining, "{")
        return nothing
    end

    start_index = cursor.index
    if condition_cursor.index > start_index
        cursor.index = condition_cursor.index - 1
    end
    when_start_index = cursor.index
    when_body = _consume_block_from_rest(lines, cursor, remaining; normalize_code = true)
    if when_body === nothing
        cursor.index = start_index
        return nothing
    end
    code = "when($(strip(only(condition.calls).args))) { $(_attached_body_code(when_body)) }"
    remaining = when_body.remainder
    remaining_origin_index = _block_remainder_origin(when_start_index, cursor.index, remaining)

    while true
        after_otherwise = _strip_optional_dot_keyword(remaining, "otherwise")
        if after_otherwise === nothing
            break
        end

        remainder_after_otherwise = lstrip(after_otherwise)
        if !startswith(remainder_after_otherwise, "{")
            break
        end

        block_origin_index = remaining_origin_index
        current_floor_index = cursor.index
        block_cursor = _LineCursor(block_origin_index)
        otherwise_body = _consume_block_from_rest(lines, block_cursor, remainder_after_otherwise; normalize_code = true)
        if otherwise_body === nothing
            break
        end
        code *= " otherwise { $(_attached_body_code(otherwise_body)) }"
        remaining = otherwise_body.remainder
        cursor.index = block_cursor.index > current_floor_index ? block_cursor.index : current_floor_index
        remaining_origin_index = isempty(strip(remaining)) ? cursor.index : _block_remainder_origin(block_origin_index, block_cursor.index, remaining)
    end

    cursor.index = max(cursor.index, condition_cursor.index)
    return _AttachedCode(code, lstrip(remaining))
end

function _block_remainder_origin(start_index::Int, end_index::Int, remainder::AbstractString)
    if !isempty(strip(remainder)) && end_index > start_index
        return end_index - 1
    end
    return end_index
end

function _strip_required_dot_keyword(text::AbstractString, keyword::AbstractString)
    trimmed = lstrip(text)
    if !startswith(trimmed, ".")
        return nothing
    end
    return _strip_keyword(lstrip(_drop_prefix(trimmed, ".")), keyword)
end

function _strip_optional_dot_keyword(text::AbstractString, keyword::AbstractString)
    trimmed = lstrip(text)
    candidate = startswith(trimmed, ".") ? lstrip(_drop_prefix(trimmed, ".")) : trimmed
    return _strip_keyword(candidate, keyword)
end

function _strip_keyword(text::AbstractString, keyword::AbstractString)
    trimmed = lstrip(text)
    if !startswith(trimmed, keyword)
        return nothing
    end
    after = _drop_prefix(trimmed, keyword)
    if !isempty(after)
        code = Int(first(after))
        if _is_ascii_alnum(code) || first(after) == '_'
            return nothing
        end
    end
    return after
end

function _collect_fluent_chain(lines, cursor::_LineCursor, rest::AbstractString)
    source = String(rest)
    first = _parse_fluent_chain_with_remainder(source)
    first.unfinished || return first

    # Probe later lines without advancing the rule cursor. A failed probe
    # leaves the opening call and any following rule available to the parser.
    opening_line = lines[cursor.index]
    source *= _drop_prefix(opening_line, rstrip(opening_line))
    crossed_rule_header = false
    for line_index in (cursor.index + 1):length(lines)
        line = lines[line_index]
        crossed_rule_header |= _parse_rule_header_fields(strip(line)) !== nothing
        source *= "\n" * line
        candidate = _parse_fluent_chain_with_remainder(source)
        if !candidate.unfinished
            # A quote left just after an apparent close can belong to the
            # following rule's quoted argument, whose last ) was borrowed.
            if crossed_rule_header && !isempty(candidate.remainder) &&
                candidate.remainder[1] in ('"', '\'')
                return first
            end
            cursor.index = line_index + 1
            return candidate
        end
    end
    return first
end

function _fluent_calls_to_statement_code(calls::Vector{FluentCall})
    if isempty(calls) || any(call -> isempty(strip(call.method)), calls)
        return nothing
    end
    return join(["$(strip(call.method))($(strip(call.args)))" for call in calls], "; ")
end

function _scan_line_for_braces(text::AbstractString, initial_depth::Int, lines, line_index::Int, regex_end, quote_char = nothing)
    depth = initial_depth
    escaped = false
    in_comment = false
    chars = occursin('/', text) ? collect(text) : Char[]

    for (position, index) in enumerate(eachindex(text))
        if regex_end !== nothing && (line_index, position) < regex_end
            continue
        end
        char = text[index]
        if in_comment
            # The outer reader splits on LF. A lone CR is still in this line.
            in_comment = char != '\r'
            continue
        end
        if quote_char !== nothing
            if escaped
                escaped = false
                continue
            end
            if char == '\\'
                escaped = true
                continue
            end
            if char == quote_char
                quote_char = nothing
            end
            continue
        end

        if char == '"' || char == '\''
            quote_char = char
        elseif char == '/' && _action_regex_operand_context(chars, position - 1)
            regex_end = _block_regex_end(chars, position, lines, line_index)
        elseif char == '#'
            in_comment = true
        elseif char == '{'
            depth += 1
        elseif char == '}'
            depth -= 1
            if depth == 0
                return _ScanResult(String(text[firstindex(text):index]), depth, regex_end, nothing)
            end
        end
    end

    return _ScanResult(String(text), depth, regex_end, quote_char)
end

function _after_action_line_comment(chars::Vector{Char}, position::Int)
    while position <= length(chars) && chars[position] ∉ ('\r', '\n')
        position += 1
    end
    return position
end

function _block_regex_end(chars::Vector{Char}, position::Int, lines, line_index::Int)
    following = _skip_regex_literal(chars, position)
    if following !== nothing
        return _action_regex_covers(chars, position, following) ? (line_index, following) : nothing
    end

    if _has_char_at(chars, position + 1, '(')
        close = _action_find_matching_delimiter(String(chars), position, '(', ')')
        if close !== nothing
            suffix = _skip_char_whitespace(chars, close + 2)
            if suffix > length(chars) || chars[suffix] in (',', ';', ')', ']', '}')
                return nothing
            end
        end
    end

    # Extend only a candidate whose closing slash was absent from its first
    # line. The newline consumes an escape at the end of the previous line.
    candidate = chars[position:end]
    previous_line = String(chars)
    for next_line in (line_index + 1):length(lines)
        line = lines[next_line]
        if endswith(rstrip(previous_line), "}")
            # Do not borrow the opening slash of a following rule to finish
            # an unterminated operand in a block with a possible close.
            header = _parse_rule_header_fields(strip(line))
            if header !== nothing
                rest = header.rest_raw
                if isempty(rest) || occursin(_REGEX_PATTERN, rest) || occursin(_NAMED_REGEX_PATTERN, rest)
                    return nothing
                end
            end
        end
        push!(candidate, '\n')
        prefix_length = length(candidate)
        append!(candidate, line)
        following = _skip_regex_literal(candidate, prefix_length)
        if following !== nothing
            return _action_regex_covers(candidate, 1, following) ? (next_line, following - prefix_length) : nothing
        end
        previous_line = line
    end
    return nothing
end

function _action_regex_covers(chars::Vector{Char}, position::Int, following::Int)
    _has_char_at(chars, position + 1, '(') || return true
    # Division also starts with /(. A completed call followed by action
    # punctuation must leave that punctuation visible to the brace scan.
    delimiter = following - 1
    while _is_ascii_alpha(Int(chars[delimiter]))
        delimiter -= 1
    end
    close = _regex_group_close(chars, position + 1, delimiter)
    close === nothing && return false
    after_group = close + 1
    after_group == delimiter && return true
    suffix = _skip_char_whitespace(chars, after_group)
    any(ch -> ch in ('\r', '\n'), @view chars[after_group:(suffix - 1)]) && return false
    suffix == delimiter && return true
    if chars[suffix] == '#' && _after_action_line_comment(chars, suffix) < delimiter
        # A division call with a trailing comment can borrow the opening
        # slash of a later /x/ operand. A real multiline /(x)#y ... / still
        # owns its hash when the closing slash and flags end the expression.
        next = following
        while next <= length(chars) && chars[next] in (' ', '\t')
            next += 1
        end
        if next <= length(chars) && chars[next] ∉ ('\r', '\n', ',', ';', ')', ']', '}', '.', '#')
            return false
        end
    end
    literal_close = chars[suffix] in ('}', ']') && suffix + 1 == delimiter
    return literal_close || chars[suffix] ∉ (',', ';', ')', ']', '}')
end

function _regex_group_close(chars::Vector{Char}, position::Int, delimiter::Int)
    depth = 0
    while position < delimiter
        char = chars[position]
        if char == '\\'
            position += 2
            continue
        elseif char == '['
            after_class = _regex_class_end(chars, position, delimiter)
            after_class === nothing && return nothing
            position = after_class
            continue
        elseif char == '('
            depth += 1
        elseif char == ')'
            depth -= 1
            depth == 0 && return position
        end
        position += 1
    end
    return nothing
end

function _regex_class_end(chars::Vector{Char}, opening::Int, delimiter::Int)
    position = opening + 1
    _has_char_at(chars, position, '^') && (position += 1)
    # A leading bracket is a class member.
    _has_char_at(chars, position, ']') && (position += 1)
    while position < delimiter
        char = chars[position]
        if char == '\\'
            position += 2
            continue
        elseif char == ']'
            return position + 1
        elseif char == '[' && _has_char_at(chars, position + 1, ':')
            after_name = _skip_delimited_literal(chars, position + 1, ':')
            if after_name !== nothing && after_name < delimiter && chars[after_name] == ']'
                position = after_name + 1
                continue
            end
        end
        position += 1
    end
    return nothing
end

function _parse_fluent_chain_with_remainder(text::AbstractString)
    calls = FluentCall[]
    remaining = strip(text)

    while startswith(remaining, ".")
        call_start = remaining
        remaining = _drop_prefix(remaining, ".")
        method, remaining = _take_method_name(remaining)
        if isempty(method) || !_has_fluent_method_boundary(remaining)
            return _FluentParse(calls, call_start, false)
        end
        remaining = lstrip(remaining)

        if startswith(remaining, "(")
            paren = _extract_paren_content_with_end(remaining)
            if paren !== nothing
                remaining = lstrip(_after_index(remaining, paren.close_index))
                push!(calls, FluentCall(method, paren.content))
            else
                return _FluentParse(calls, call_start, true)
            end
        else
            push!(calls, FluentCall(method, ""))
        end
    end

    return _FluentParse(calls, remaining, false)
end

function _has_fluent_method_boundary(text::AbstractString)
    isempty(text) && return true
    next = first(text)
    return isspace(next) || next in ('(', '.', '#', '/', '{', '@') ||
           _starts_with_edge_token(text) || startswith(text, "-?")
end

function _take_method_name(text::AbstractString)
    for index in eachindex(text)
        char = text[index]
        code = Int(char)
        if !_is_ascii_alnum(code) && char != '_'
            before = index == firstindex(text) ? "" : String(text[firstindex(text):prevind(text, index)])
            return before, String(text[index:end])
        end
    end
    return String(text), ""
end

function _extract_paren_content_with_end(text::AbstractString)
    if !startswith(text, "(")
        return nothing
    end

    source = String(text)
    close = _action_find_matching_delimiter(source, 0, '(', ')')
    close === nothing && return nothing
    # Action delimiters use zero-based scalar offsets, while source slicing
    # uses Julia string indices.
    opening = firstindex(source)
    closing = nextind(source, opening, close)
    content = _substring_between(source, nextind(source, opening), closing)
    return _ParenContent(content, closing)
end

function _skip_char_whitespace(chars::Vector{Char}, start::Int)
    position = start
    while position <= length(chars) && chars[position] in (' ', '\t', '\n', '\r')
        position += 1
    end
    return position
end

function _skip_delimited_literal(chars::Vector{Char}, start::Int, delimiter::Char)
    position = start + 1
    while position <= length(chars)
        if chars[position] == '\\'
            position += 2
            continue
        end
        if chars[position] == delimiter
            return position + 1
        end
        position += 1
    end
    return nothing
end

function _skip_regex_literal(chars::Vector{Char}, start::Int)
    position = start + 1
    while position <= length(chars)
        if chars[position] == '\\'
            position += 2
            continue
        end
        if chars[position] == '/'
            position += 1
            while position <= length(chars) && _is_ascii_alpha(Int(chars[position]))
                position += 1
            end
            return position
        end
        position += 1
    end
    return nothing
end

_has_char_at(chars::Vector{Char}, position::Int, expected::Char) = position <= length(chars) && chars[position] == expected

function _drop_prefix(text::AbstractString, prefix::AbstractString)
    if isempty(prefix)
        return String(text)
    end
    offset = ncodeunits(prefix) + 1
    return offset > ncodeunits(text) ? "" : String(SubString(String(text), offset))
end

function _drop_last_char(text::AbstractString)
    if isempty(text)
        return ""
    end
    if firstindex(text) == lastindex(text)
        return ""
    end
    return String(text[firstindex(text):prevind(text, lastindex(text))])
end

function _after_index(text::AbstractString, index::Int)
    next_index = nextind(text, index)
    return next_index > lastindex(text) ? "" : String(text[next_index:end])
end

_is_ascii_alnum(code::Int) = _is_ascii_alpha(code) || ('0' <= Char(code) <= '9')
_is_ascii_alpha(code::Int) = ('A' <= Char(code) <= 'Z') || ('a' <= Char(code) <= 'z')
