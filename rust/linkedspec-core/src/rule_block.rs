//! Private lexical boundaries shared by rule-block capture and balance checks.

/// Leave the line break for the caller's statement separator logic.
pub(crate) fn line_comment_end(bytes: &[u8], start: usize) -> usize {
    let mut pos = start;
    while pos < bytes.len() && !matches!(bytes[pos], b'\r' | b'\n') {
        pos += 1;
    }
    pos
}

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

#[derive(Clone, Copy, PartialEq, Eq, Hash)]
struct BraceState {
    pos: usize,
    depth: i32,
    operand: bool,
}

struct BraceScanner<'a> {
    source: &'a str,
    state: BraceState,
    minimum_depth: i32,
    alternatives: Vec<BraceState>,
    visited_choices: std::collections::HashSet<BraceState>,
}

impl<'a> BraceScanner<'a> {
    fn new(source: &'a str) -> Self {
        Self {
            source,
            state: BraceState {
                pos: 0,
                depth: 0,
                operand: true,
            },
            minimum_depth: 0,
            alternatives: Vec::new(),
            visited_choices: std::collections::HashSet::new(),
        }
    }

    fn scan(&mut self, stop_at_outer_close: bool, retain_alternatives: bool) -> Option<usize> {
        let bytes = self.source.as_bytes();
        while self.state.pos < bytes.len() {
            let pos = self.state.pos;
            match bytes[pos] {
                b'\'' | b'"' => {
                    self.state.pos =
                        skip_delimited_literal_bytes(bytes, pos, bytes[pos]).unwrap_or(bytes.len());
                    self.state.operand = false;
                    continue;
                }
                b'#' => {
                    self.state.pos = line_comment_end(bytes, pos);
                    continue;
                }
                b'/' if self.state.operand
                    && !crate::expr::slash_starts_symbol_call(self.source, pos) =>
                {
                    if let Some(end) = skip_regex_literal_bytes(bytes, pos) {
                        if retain_alternatives
                            && self.source[pos + 1..].trim_start().starts_with('(')
                        {
                            // Shape alone does not admit a call. The complete
                            // expression and its continuation decide acceptance.
                            if !self.visited_choices.insert(self.state) {
                                return None;
                            }
                            self.alternatives.push(BraceState {
                                pos: pos + 1,
                                operand: true,
                                ..self.state
                            });
                        }
                        self.state.pos = end;
                        self.state.operand = false;
                        continue;
                    }
                    self.state.operand = true;
                }
                b'{' => {
                    self.state.depth += 1;
                    self.state.operand = true;
                }
                b'}' => {
                    self.state.depth -= 1;
                    self.minimum_depth = self.minimum_depth.min(self.state.depth);
                    if stop_at_outer_close && self.state.depth == 0 {
                        self.state.pos += 1;
                        return Some(self.state.pos);
                    }
                    self.state.operand = false;
                }
                b' ' | b'\t' => {}
                byte => self.state.operand = b"\r\n([{,;:=~!+-*/%<>?&|".contains(&byte),
            }
            self.state.pos += 1;
        }
        None
    }
}

/// Enumerate lexical boundaries in regex-first order. Repeated scanner states
/// and end positions are shared; alternatives stay on the heap. Callers use their
/// own complete grammar to accept a boundary, retaining `default` on total failure.
pub(crate) struct BlockBoundarySearch<'a> {
    scanner: BraceScanner<'a>,
    pub(crate) default: Option<usize>,
    first_pending: bool,
    visited_ends: std::collections::HashSet<usize>,
}

impl<'a> BlockBoundarySearch<'a> {
    pub(crate) fn new(source: &'a str) -> Self {
        let mut scanner = BraceScanner::new(source);
        let default = scanner.scan(true, true);
        Self {
            scanner,
            default,
            first_pending: true,
            visited_ends: std::collections::HashSet::new(),
        }
    }

    pub(crate) fn has_alternatives(&self) -> bool {
        !self.scanner.visited_choices.is_empty()
    }

    pub(crate) fn next_candidate(&mut self) -> Option<usize> {
        if self.first_pending {
            self.first_pending = false;
            if let Some(end) = self.default {
                self.visited_ends.insert(end);
                return Some(end);
            }
        }
        while let Some(state) = self.scanner.alternatives.pop() {
            self.scanner.state = state;
            if let Some(end) = self.scanner.scan(true, true)
                && self.visited_ends.insert(end)
            {
                return Some(end);
            }
        }
        None
    }
}

pub(crate) fn outer_block_end(
    source: &str,
    mut accepts: impl FnMut(usize) -> bool,
) -> Option<usize> {
    let mut search = BlockBoundarySearch::new(source);
    if !search.has_alternatives() {
        return search.default;
    }
    while let Some(end) = search.next_candidate() {
        if accepts(end) {
            return Some(end);
        }
    }
    search.default
}

pub(crate) fn brace_depth_delta(source: &str) -> i32 {
    let mut scanner = BraceScanner::new(source);
    scanner.scan(false, false);
    if scanner.minimum_depth < 0 {
        scanner.minimum_depth
    } else {
        scanner.state.depth
    }
}
