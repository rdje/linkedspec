//! Private lexical boundaries shared by rule-block capture and balance checks.

pub(crate) fn skip_delimited_literal_bytes(
    bytes: &[u8],
    start: usize,
    delimiter: u8,
) -> Option<usize> {
    let mut pos = start + 1;
    while pos < bytes.len() {
        if bytes[pos] == b'\\' {
            pos += 2;
            continue;
        }
        if bytes[pos] == delimiter {
            return Some(pos + 1);
        }
        pos += 1;
    }
    None
}

pub(crate) fn skip_regex_literal_bytes(bytes: &[u8], start: usize) -> Option<usize> {
    let mut pos = skip_delimited_literal_bytes(bytes, start, b'/')?;
    while bytes
        .get(pos)
        .is_some_and(|byte| byte.is_ascii_alphabetic())
    {
        pos += 1;
    }
    Some(pos)
}

/// Scan complete source so quotes and patterns retain state across physical lines.
/// The collector stops at its outer close; independent validation scans the full
/// supplied carrier, including any unmatched outer braces.
fn scan_braces(source: &str, stop_at_outer_close: bool) -> (i32, usize) {
    let bytes = source.as_bytes();
    let mut depth = 0_i32;
    let mut operand = true;
    let mut pos = 0;
    while pos < bytes.len() {
        match bytes[pos] {
            b'\'' | b'"' => {
                pos = skip_delimited_literal_bytes(bytes, pos, bytes[pos]).unwrap_or(bytes.len());
                operand = false;
                continue;
            }
            b'#' => {
                while pos < bytes.len() && !matches!(bytes[pos], b'\r' | b'\n') {
                    pos += 1;
                }
                continue;
            }
            b'/' if operand && !crate::expr::slash_starts_symbol_call(source, pos) => {
                if let Some(end) = skip_regex_literal_bytes(bytes, pos) {
                    let after_slash = source[pos + 1..].trim_start();
                    // A later rule regex must not terminate a numeric call.
                    // Preserve regex-first grouping when a pattern ends at an
                    // actual operand boundary, including a physical newline.
                    let terminator = bytes.get(end).copied();
                    if !after_slash.starts_with('(')
                        || terminator.is_none_or(|byte| {
                            byte.is_ascii_whitespace() || b",;)]}.#:=+-*%<>!&|?".contains(&byte)
                        })
                    {
                        pos = end;
                        operand = false;
                        continue;
                    }
                }
                operand = true;
            }
            b'{' => {
                depth += 1;
                operand = true;
            }
            b'}' => {
                depth -= 1;
                if stop_at_outer_close && depth == 0 {
                    return (depth, pos + 1);
                }
                operand = false;
            }
            b' ' | b'\t' => {}
            byte => operand = b"\r\n([{,;:=~!+-*/%<>?&|".contains(&byte),
        }
        pos += 1;
    }
    (depth, pos)
}

pub(crate) fn outer_block_end(source: &str) -> Option<usize> {
    let (depth, end) = scan_braces(source, true);
    (depth == 0).then_some(end)
}

pub(crate) fn brace_depth_delta(source: &str) -> i32 {
    scan_braces(source, false).0
}
