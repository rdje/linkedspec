//! Helper modules for the LinkedSpec runtime.
//!
//! The `regex_engine` module provides the core regex dispatch mechanism:
//! - `CompiledAlternation`: compile multiple regex patterns into a combined alternation
//! - `seek_match`: find the earliest match among alternatives from current position
//! - `consume_match`: require a match at exactly the current position (\G-anchored)
//!
//! ## Design
//!
//! Patterns are combined into a single top-level alternation
//! `(?:pat1)|(?:pat2)|(?:pat3)`
//! and rgx's `MatchResult.matched_branch_number` identifies which branch matched.
//! This mirrors Perl's `LinkedRE::oredRE` which builds a single combined regex with
//! `(?{$pos=N})` embedded-code position tracking, but uses rgx's native branch
//! tracking — no embedded code needed, portable across all rgx backends.
//!
//! ### Named captures
//!
//! When a regex pattern contains named capture groups like `(?P<name>...)`, they
//! are extracted into `MatchResult.named`. Unnamed groups are not included in
//! the named map. Named capture indices align with the positional group list.
//!
//! ### Group numbering
//!
//! In the combined regex, capture groups are numbered sequentially across all
//! branches. For example, `(?:(\d+))|(?:(\w+))|(?:(\S+))` produces:
//! - Group 0: full match (always)
//! - Group 1: branch 0's capture
//! - Group 2: branch 1's capture
//! - Group 3: branch 2's capture
//!
//! `AltInfo.group_offset` stores the starting group index for each branch (1-based,
//! excluding group 0), so only the winning branch's groups are extracted.

pub mod regex_engine {
    use rgx_core::Regex;
    use std::cmp::Reverse;
    use std::collections::HashMap;

    /// Per-alternative metadata for capture group extraction from the combined regex.
    struct AltInfo {
        /// Number of capture groups in this alternative's pattern (excluding group 0).
        group_count: usize,
        /// 1-based group index where this alternative's captures begin in the combined regex.
        /// (Group 0 = full match; first alt starts at 1.)
        group_offset: usize,
        /// Named capture group names for this alternative (aligned with local group indices).
        capture_names: Vec<Option<String>>,
    }

    impl AltInfo {
        fn new(regex: &Regex, group_offset: usize) -> Self {
            let capture_names: Vec<_> = regex
                .capture_names()
                .map(|name| name.map(str::to_string))
                .collect();
            Self {
                group_count: capture_names.len().saturating_sub(1),
                group_offset,
                capture_names,
            }
        }
    }

    /// The authored prefix and braced suffix of a self-hosted comparison rule.
    /// RGX can lose the suffix or return a shorter match when the two parts
    /// include both a label class and a recursive body in one regex.
    struct BracedPattern {
        prefix: Regex,
        prefix_info: AltInfo,
        body: Regex,
        body_info: AltInfo,
        line_start_only: bool,
    }

    impl BracedPattern {
        fn compile(pattern: &str) -> Option<Self> {
            let (prefix, body, line_start_only) = if pattern.starts_with(r"fn[ \t]+") {
                let marker = pattern
                    .find(r"(?P<blkFN>\{")
                    .or_else(|| pattern.find(r"(?P<blkVFN>\{"))?;
                let (prefix, body) = pattern.split_at(marker);
                (prefix.to_owned(), body.to_owned(), false)
            } else if pattern.starts_with(r"(?m:(?:^|(?P<inline_bare>\G)") {
                let (prefix, body) = pattern.split_once(r"(?:\s*(?P<blkBEF>")?;
                let body = body.strip_suffix(r"))?[ \t]*(?=\r?$))")?;
                let body = format!(r"(?m:\s*(?P<blkBEF>{body})[ \t]*(?=\r?$))");
                (format!("{prefix})"), body, true)
            } else {
                return None;
            };

            let prefix = Regex::compile(&prefix).ok()?;
            let body = Regex::compile(&format!(r"\A(?:{body})")).ok()?;
            Some(Self {
                prefix_info: AltInfo::new(&prefix, 1),
                body_info: AltInfo::new(&body, 1),
                prefix,
                body,
                line_start_only,
            })
        }

        fn match_in(
            &self,
            input: &str,
            position: usize,
            index: usize,
            consume: bool,
        ) -> Option<MatchResult> {
            let mut cursor = position;
            loop {
                let remaining = &input[cursor..];
                let prefix = if consume {
                    let prefix = self.prefix.find_first_at(remaining, 0)?;
                    (prefix.start == 0).then_some(prefix)?
                } else {
                    self.prefix.find_first(remaining)?
                };
                let start = cursor + prefix.start;
                let body_start = cursor + prefix.end;
                let body_input = &input[body_start..];
                if let Some(body) = self.body.find_first_at(body_input, 0) {
                    let end = body_start + body.end;
                    let (prefix_groups, mut captures, mut capture_spans) =
                        extract_groups(&self.prefix, remaining, &self.prefix_info, 1, cursor);
                    let (body_groups, body_captures, body_spans) =
                        extract_groups(&self.body, body_input, &self.body_info, 1, body_start);
                    captures.extend(body_captures);
                    capture_spans.extend(body_spans);
                    let mut groups = vec![input[start..end].to_owned()];
                    groups.extend(prefix_groups.into_iter().skip(1));
                    groups.extend(body_groups.into_iter().skip(1));
                    let mut named = extract_named(&self.prefix, remaining, &self.prefix_info, 1);
                    named.extend(extract_named(&self.body, body_input, &self.body_info, 1));
                    return Some(MatchResult {
                        index,
                        start,
                        end,
                        groups,
                        captures,
                        capture_spans,
                        named,
                    });
                }

                if consume {
                    return None;
                }
                // Retry a bare-member prefix at the next physical line. A new
                // slice mid-line would create a false start or header boundary.
                let rejected = &input[start..];
                cursor = start
                    + if self.line_start_only {
                        rejected.find('\n')? + 1
                    } else {
                        rejected.chars().next()?.len_utf8()
                    };
            }
        }
    }

    /// A compiled alternation of multiple regex patterns.
    ///
    /// All patterns are combined into a single top-level alternation
    /// `(?:pat1)|(?:pat2)|(?:pat3)`. rgx's `matched_branch_number` identifies
    /// which branch matched — the portable equivalent of Perl's
    /// `(?{$pos=N})` embedded-code position tracking.
    pub struct CompiledAlternation {
        /// Combined regex: `(pat1)|(pat2)|...` — None if no patterns.
        combined_regex: Option<Regex>,
        /// Individually compiled patterns used when ordered execution already
        /// owns one required structural slot.
        slot_regexes: Vec<Regex>,
        /// Per-alternative group metadata for capture extraction.
        alt_infos: Vec<AltInfo>,
        /// Full-body candidates for the affected authored comparison patterns.
        braced_patterns: Vec<(usize, BracedPattern)>,
    }

    impl CompiledAlternation {
        /// Compile a set of regex patterns into a combined alternation.
        ///
        /// Each pattern is assigned its position index (0-based), matching
        /// Perl's `LinkedRE::oredRE` index semantics. Patterns are joined
        /// as `pat1|pat2|pat3` — rgx detects the top-level alternation
        /// and populates `MatchResult.matched_branch_number`.
        ///
        /// Returns an error if any pattern fails to compile or if the
        /// combined regex fails to compile.
        pub fn compile(patterns: &[String]) -> Result<Self, String> {
            if patterns.is_empty() {
                return Ok(Self {
                    combined_regex: None,
                    slot_regexes: Vec::new(),
                    alt_infos: Vec::new(),
                    braced_patterns: Vec::new(),
                });
            }

            let normalized_patterns: Vec<String> = patterns
                .iter()
                .map(|pattern| normalize_pattern_syntax(pattern))
                .collect();

            // First pass: compile each pattern individually to count capture groups
            // and collect named capture names.
            let mut alt_infos: Vec<AltInfo> = Vec::with_capacity(patterns.len());
            let mut slot_regexes: Vec<Regex> = Vec::with_capacity(patterns.len());
            let mut braced_patterns = Vec::new();
            let mut group_offset: usize = 1; // start after group 0 (full match)

            for (i, pat) in normalized_patterns.iter().enumerate() {
                let re = Regex::compile(pat)
                    .map_err(|e| format!("regex compile error for '/{}/': {}", patterns[i], e))?;
                let info = AltInfo::new(&re, group_offset);
                group_offset += info.group_count;
                alt_infos.push(info);
                slot_regexes.push(re);
                if let Some(braced) = BracedPattern::compile(pat) {
                    braced_patterns.push((i, braced));
                }
            }

            // Build the combined regex with one non-capturing wrapper per
            // rule regex. This keeps a rule's own top-level `|` branches from
            // being reported as separate dispatch alternatives.
            let combined_pattern = normalized_patterns
                .iter()
                .map(|pattern| format!("(?:{pattern})"))
                .collect::<Vec<_>>()
                .join("|");
            let combined_regex = Regex::compile(&combined_pattern)
                .map_err(|e| format!("regex compile error for combined alternation: {}", e))?;

            Ok(Self {
                combined_regex: Some(combined_regex),
                slot_regexes,
                alt_infos,
                braced_patterns,
            })
        }

        /// True if no patterns were compiled.
        pub fn is_empty(&self) -> bool {
            self.combined_regex.is_none()
        }

        /// Match in **seek mode** — find the earliest match among all alternatives
        /// starting from `pos`.
        ///
        /// Uses rgx's `matched_branch_number` to identify which alternative matched.
        /// rgx handles "earliest match across alternatives" internally.
        ///
        /// Returns `None` if no alternative matches anywhere in the input after `pos`.
        pub fn seek_match(&self, input: &str, pos: usize) -> Option<MatchResult> {
            self.select_match(input, pos, false)
        }

        /// Match in **consume mode** — must match at exactly `pos` (\G-anchored).
        ///
        /// Uses `find_first_at(remaining, 0)` to require the match starts at byte 0
        /// of the remaining input slice. rgx's `matched_branch_number` identifies
        /// which alternative matched.
        ///
        /// Returns `None` if no alternative matches at exactly `pos`.
        pub fn consume_match(&self, input: &str, pos: usize) -> Option<MatchResult> {
            self.select_match(input, pos, true)
        }

        fn select_match(&self, input: &str, pos: usize, consume: bool) -> Option<MatchResult> {
            let braced = self
                .braced_patterns
                .iter()
                .filter_map(|(index, pattern)| pattern.match_in(input, pos, *index, consume));
            self.match_combined(input, pos, consume)
                .into_iter()
                .chain(braced)
                .min_by_key(match_order)
        }

        fn match_combined(&self, input: &str, pos: usize, consume: bool) -> Option<MatchResult> {
            let combined = self.combined_regex.as_ref()?;
            let remaining = &input[pos..];
            let matched = if consume {
                let matched = combined.find_first_at(remaining, 0)?;
                (matched.start == 0).then_some(matched)?
            } else {
                combined.find_first(remaining)?
            };

            let branch = matched.matched_branch_number.unwrap_or(1);
            let alt_idx = branch.saturating_sub(1);

            let info = self.alt_infos.get(alt_idx)?;
            let (groups, captures, capture_spans) =
                extract_groups(combined, remaining, info, info.group_offset, pos);
            let named = extract_named(combined, remaining, info, info.group_offset);

            Some(MatchResult {
                index: alt_idx,
                start: pos + matched.start,
                end: pos + matched.end,
                groups,
                captures,
                capture_spans,
                named,
            })
        }

        /// Match one already-required structural slot in seek mode and report
        /// that same authored index. This avoids asking a combined alternation
        /// to rediscover identity for duplicate pattern text.
        pub fn seek_slot_match(
            &self,
            input: &str,
            pos: usize,
            slot_index: usize,
        ) -> Option<MatchResult> {
            self.match_slot(input, pos, slot_index, false)
        }

        /// Match one already-required structural slot in consume mode and
        /// report that same authored index.
        pub fn consume_slot_match(
            &self,
            input: &str,
            pos: usize,
            slot_index: usize,
        ) -> Option<MatchResult> {
            self.match_slot(input, pos, slot_index, true)
        }

        fn match_slot(
            &self,
            input: &str,
            pos: usize,
            slot_index: usize,
            consume: bool,
        ) -> Option<MatchResult> {
            let braced = self
                .braced_patterns
                .iter()
                .find(|(index, _)| *index == slot_index)
                .and_then(|(index, pattern)| pattern.match_in(input, pos, *index, consume));
            self.match_regex_slot(input, pos, slot_index, consume)
                .into_iter()
                .chain(braced)
                .min_by_key(match_order)
        }

        fn match_regex_slot(
            &self,
            input: &str,
            pos: usize,
            slot_index: usize,
            consume: bool,
        ) -> Option<MatchResult> {
            let regex = self.slot_regexes.get(slot_index)?;
            let info = self.alt_infos.get(slot_index)?;
            let remaining = &input[pos..];
            let matched = if consume {
                let matched = regex.find_first_at(remaining, 0)?;
                (matched.start == 0).then_some(matched)?
            } else {
                regex.find_first(remaining)?
            };
            let (groups, captures, capture_spans) = extract_groups(regex, remaining, info, 1, pos);
            let named = extract_named(regex, remaining, info, 1);
            Some(MatchResult {
                index: slot_index,
                start: pos + matched.start,
                end: pos + matched.end,
                groups,
                captures,
                capture_spans,
                named,
            })
        }
    }

    fn match_order(matched: &MatchResult) -> (usize, usize, Reverse<usize>) {
        // Preserve earliest start and authored order. Within the same slot,
        // a complete braced match can replace a shorter native match.
        (matched.start, matched.index, Reverse(matched.end))
    }

    fn normalize_pattern_syntax(pattern: &str) -> String {
        normalize_leading_inline_flag_toggle(&normalize_lower_unbounded_quantifiers(
            &normalize_named_capture_syntax(pattern),
        ))
    }

    fn normalize_leading_inline_flag_toggle(pattern: &str) -> String {
        let Some(rest) = pattern.strip_prefix("(?") else {
            return pattern.to_string();
        };

        let mut flags = String::new();
        let mut consumed = 2;
        for ch in rest.chars() {
            if matches!(ch, 'm' | 'i' | 's' | 'x') {
                flags.push(ch);
                consumed += ch.len_utf8();
            } else {
                break;
            }
        }

        if flags.is_empty() || pattern.as_bytes().get(consumed) != Some(&b')') {
            return pattern.to_string();
        }

        let body = &pattern[consumed + 1..];
        format!("(?{flags}:{body})")
    }

    fn normalize_named_capture_syntax(pattern: &str) -> String {
        let chars: Vec<char> = pattern.chars().collect();
        let mut out = String::with_capacity(pattern.len());
        let mut i = 0;
        let mut escaped = false;
        let mut in_class = false;

        while i < chars.len() {
            let ch = chars[i];
            if escaped {
                out.push(ch);
                escaped = false;
                i += 1;
                continue;
            }
            if ch == '\\' {
                out.push(ch);
                escaped = true;
                i += 1;
                continue;
            }
            if in_class {
                out.push(ch);
                if ch == ']' {
                    in_class = false;
                }
                i += 1;
                continue;
            }
            if ch == '[' {
                out.push(ch);
                in_class = true;
                i += 1;
                continue;
            }

            if ch == '('
                && chars.get(i + 1) == Some(&'?')
                && chars.get(i + 2) == Some(&'<')
                && chars
                    .get(i + 3)
                    .is_some_and(|candidate| is_capture_name_start(*candidate))
            {
                let name_start = i + 3;
                let mut name_end = name_start + 1;
                while chars
                    .get(name_end)
                    .is_some_and(|candidate| is_capture_name_continue(*candidate))
                {
                    name_end += 1;
                }
                if chars.get(name_end) == Some(&'>') {
                    out.push_str("(?P<");
                    for name_ch in &chars[name_start..name_end] {
                        out.push(*name_ch);
                    }
                    out.push('>');
                    i = name_end + 1;
                    continue;
                }
            }

            out.push(ch);
            i += 1;
        }

        out
    }

    fn normalize_lower_unbounded_quantifiers(pattern: &str) -> String {
        let chars: Vec<char> = pattern.chars().collect();
        let mut out = String::with_capacity(pattern.len());
        let mut i = 0;
        let mut escaped = false;
        let mut in_class = false;

        while i < chars.len() {
            let ch = chars[i];
            if escaped {
                out.push(ch);
                escaped = false;
                i += 1;
                continue;
            }
            if ch == '\\' {
                out.push(ch);
                escaped = true;
                i += 1;
                continue;
            }
            if in_class {
                out.push(ch);
                if ch == ']' {
                    in_class = false;
                }
                i += 1;
                continue;
            }
            if ch == '[' {
                out.push(ch);
                in_class = true;
                i += 1;
                continue;
            }

            if ch == '{' && chars.get(i + 1) == Some(&',') {
                let mut end = i + 2;
                while chars
                    .get(end)
                    .is_some_and(|candidate| candidate.is_ascii_digit())
                {
                    end += 1;
                }
                if end > i + 2 && chars.get(end) == Some(&'}') {
                    out.push_str("{0,");
                    for digit in &chars[i + 2..end] {
                        out.push(*digit);
                    }
                    out.push('}');
                    i = end + 1;
                    continue;
                }
            }

            out.push(ch);
            i += 1;
        }

        out
    }

    fn is_capture_name_start(ch: char) -> bool {
        ch == '_' || ch.is_ascii_alphabetic()
    }

    fn is_capture_name_continue(ch: char) -> bool {
        ch == '_' || ch.is_ascii_alphanumeric()
    }

    /// Extract positional capture groups belonging to the winning alternative.
    ///
    /// `groups` keeps the internal regex-oriented layout: index 0 is the full
    /// match, then every capture slot in the winning branch. `captures` is the
    /// LinkedSpec helper surface: capture-only, compacted by participation like
    /// Perl `LinkedRE.pm`'s `grep { defined } $1..$N`.
    fn extract_groups(
        regex: &Regex,
        haystack: &str,
        info: &AltInfo,
        group_offset: usize,
        absolute_base: usize,
    ) -> (Vec<String>, Vec<String>, Vec<(usize, usize)>) {
        let mut groups = Vec::with_capacity(1 + info.group_count);
        let mut captures = Vec::with_capacity(info.group_count);
        let mut capture_spans = Vec::with_capacity(info.group_count);
        if let Some(caps) = regex.captures(haystack) {
            // Group 0: full match
            groups.push(
                caps.get(0)
                    .map(|m| m.as_str().to_string())
                    .unwrap_or_default(),
            );
            // Winning branch's groups (offset by info.group_offset)
            for local_idx in 0..info.group_count {
                let global_idx = group_offset + local_idx;
                if let Some(m) = caps.get(global_idx) {
                    captures.push(m.as_str().to_string());
                    capture_spans.push((absolute_base + m.start(), absolute_base + m.end()));
                }
                groups.push(
                    caps.get(global_idx)
                        .map(|m| m.as_str().to_string())
                        .unwrap_or_default(),
                );
            }
        }
        (groups, captures, capture_spans)
    }

    /// Extract named capture groups belonging to the winning alternative.
    fn extract_named(
        regex: &Regex,
        haystack: &str,
        info: &AltInfo,
        group_offset: usize,
    ) -> HashMap<String, String> {
        let mut named = HashMap::new();
        if let Some(caps) = regex.captures(haystack) {
            // capture_names includes group 0 at index 0 (always None).
            // Skip group 0: start iterating at index 1.
            // Global group index = group_offset + (capture_names_index - 1).
            for (cap_idx, name_opt) in info.capture_names.iter().enumerate().skip(1) {
                if let Some(name) = name_opt {
                    let global_idx = group_offset + (cap_idx - 1);
                    if let Some(m) = caps.get(global_idx) {
                        named.insert(name.clone(), m.as_str().to_string());
                    }
                }
            }
        }
        named
    }

    /// The result of a successful regex match.
    #[derive(Debug, Clone)]
    pub struct MatchResult {
        /// Which alternative matched (0-based index into the patterns array).
        pub index: usize,
        /// Absolute start position in the full input (byte offset).
        pub start: usize,
        /// Absolute end position in the full input (byte offset).
        pub end: usize,
        /// Capture groups (index 0 = full match, then each parenthesized group).
        pub groups: Vec<String>,
        /// Capture-only list exposed by LinkedSpec helpers.
        ///
        /// Index 0 is the first participating capture. Non-participating
        /// optional groups are omitted, while participating empty-string captures
        /// remain present.
        pub captures: Vec<String>,
        /// Byte ranges corresponding one-for-one with participating captures.
        pub(crate) capture_spans: Vec<(usize, usize)>,
        /// Named capture groups (e.g. `(?P<name>...)` → `"name" => "value"`).
        pub named: HashMap<String, String>,
    }

    impl MatchResult {
        /// The full matched text.
        pub fn matched_text(&self) -> &str {
            self.groups.first().map(|s| s.as_str()).unwrap_or("")
        }

        /// Get a named capture value by name.
        pub fn named_capture(&self, name: &str) -> Option<&str> {
            self.named.get(name).map(|s| s.as_str())
        }
    }

    #[cfg(test)]
    mod tests {
        use super::*;

        #[test]
        fn seek_finds_earliest_match() {
            // dog won't match; caterpillar matches at position 2 → branch 1
            let alt = CompiledAlternation::compile(&["dog".into(), "caterpillar".into()]).unwrap();
            let result = alt.seek_match("a caterpillar", 0).unwrap();
            assert_eq!(result.index, 1);
            assert_eq!(result.start, 2);
            assert_eq!(result.end, 13);
        }

        #[test]
        fn seek_tie_goes_to_lowest_index() {
            // rgx's top-level alternation: first matching branch wins on ties
            let alt = CompiledAlternation::compile(&["cat".into(), "cat".into()]).unwrap();
            let result = alt.seek_match("the cat sat", 0).unwrap();
            assert_eq!(result.index, 0);
        }

        #[test]
        fn required_slot_match_preserves_duplicate_index_and_captures() {
            let alt = CompiledAlternation::compile(&["(?P<word>a)".into(), "(?P<word>a)".into()])
                .unwrap();
            let combined = alt.consume_match("aa", 0).unwrap();
            assert_eq!(combined.index, 0, "choice ties remain first-authored");

            let required = alt.consume_slot_match("aa", 1, 1).unwrap();
            assert_eq!(required.index, 1);
            assert_eq!(required.start, 1);
            assert_eq!(required.end, 2);
            assert_eq!(required.matched_text(), "a");
            assert_eq!(required.captures, vec!["a"]);
            assert_eq!(required.named_capture("word"), Some("a"));
        }

        #[test]
        fn seek_on_empty_input() {
            let alt = CompiledAlternation::compile(&["cat".into()]).unwrap();
            assert!(alt.seek_match("", 0).is_none());
        }

        #[test]
        fn seek_on_no_match_returns_none() {
            let alt = CompiledAlternation::compile(&["cat".into()]).unwrap();
            assert!(alt.seek_match("dog bird fish", 0).is_none());
        }

        #[test]
        fn seek_on_empty_alternatives() {
            let alt = CompiledAlternation::compile(&[]).unwrap();
            assert!(alt.is_empty());
            assert!(alt.seek_match("anything", 0).is_none());
        }

        #[test]
        fn seek_respects_start_position() {
            let alt = CompiledAlternation::compile(&["cat".into()]).unwrap();
            let result = alt.seek_match("cat cat", 4).unwrap();
            assert_eq!(result.start, 4);
        }

        #[test]
        fn seek_prefers_earliest_position_across_alternatives() {
            let alt = CompiledAlternation::compile(&["dog".into(), "cat".into()]).unwrap();
            let result = alt.seek_match("cat and dog", 0).unwrap();
            assert_eq!(result.index, 1);
            assert_eq!(result.start, 0);
        }

        #[test]
        fn braced_matches_keep_slot_order_and_absolute_capture_spans() {
            let grammar = include_str!("../../../specs/spec.spec");
            let pattern = grammar
                .lines()
                .find_map(|line| line.strip_prefix("function_definition: /"))
                .unwrap()
                .strip_suffix('/')
                .unwrap();
            let alt = CompiledAlternation::compile(&["fn".into(), pattern.into()]).unwrap();
            let before = "é ";
            let declaration = "fn fixed(value) { return([/(8, 2), matches(value, /word}/)]) }";
            let input = format!("{before}{declaration}\nNext: /x/");
            let start = before.len();
            let body_start = declaration.find('{').unwrap();
            let body = &declaration[body_start..];

            assert_eq!(alt.seek_match(&input, 0).unwrap().index, 0);
            assert_eq!(alt.consume_match(&input, start).unwrap().index, 0);
            assert!(alt.consume_slot_match(&input, 0, 1).is_none());
            for matched in [
                alt.seek_slot_match(&input, 0, 1).unwrap(),
                alt.consume_slot_match(&input, start, 1).unwrap(),
            ] {
                assert_eq!(
                    (matched.index, matched.start, matched.end),
                    (1, start, start + declaration.len())
                );
                assert_eq!(matched.groups[0], declaration);
                assert_eq!(matched.captures, ["fixed", "value", body]);
                assert_eq!(matched.named["blkFN"], body);
                assert_eq!(
                    matched.capture_spans,
                    [
                        (start + 3, start + 8),
                        (start + 9, start + 14),
                        (start + body_start, matched.end)
                    ]
                );
            }
        }

        #[test]
        fn consume_on_empty_alternatives() {
            let alt = CompiledAlternation::compile(&[]).unwrap();
            assert!(alt.consume_match("anything", 0).is_none());
        }

        #[test]
        fn consume_requires_position_match() {
            let alt = CompiledAlternation::compile(&["cat".into()]).unwrap();
            let result = alt.consume_match("cat", 0).unwrap();
            assert_eq!(result.start, 0);
            assert_eq!(result.end, 3);
        }

        #[test]
        fn consume_respects_second_alternative() {
            let alt = CompiledAlternation::compile(&["dog".into(), "cat".into()]).unwrap();
            let result = alt.consume_match("cat", 0).unwrap();
            assert_eq!(result.index, 1);
        }

        #[test]
        fn consume_first_alternative_wins() {
            let alt = CompiledAlternation::compile(&["cat".into(), "cat".into()]).unwrap();
            let result = alt.consume_match("cat", 0).unwrap();
            assert_eq!(result.index, 0);
        }

        #[test]
        fn capture_groups_positional() {
            let alt = CompiledAlternation::compile(&[r"(\d+)-(\w+)".into()]).unwrap();
            let result = alt.seek_match("abc-42-hello-99", 4).unwrap();
            assert_eq!(result.groups.len(), 3);
            assert_eq!(result.groups[0], "42-hello");
            assert_eq!(result.groups[1], "42");
            assert_eq!(result.groups[2], "hello");
            assert_eq!(result.captures, vec!["42", "hello"]);
        }

        #[test]
        fn capture_groups_multiple() {
            let alt = CompiledAlternation::compile(&[r"(\d+)".into(), r"(\w+)".into()]).unwrap();
            let result = alt.seek_match("hello", 0).unwrap();
            assert_eq!(result.index, 1);
            assert_eq!(result.groups[0], "hello");
            assert_eq!(result.groups[1], "hello");
            assert_eq!(result.captures, vec!["hello"]);
        }

        #[test]
        fn internal_top_level_alternation_stays_inside_own_pattern() {
            let alt = CompiledAlternation::compile(&[
                r"([[:alpha:]]\w*)|(?i)(0x[0-9a-f]+)".into(),
                r"\{".into(),
            ])
            .unwrap();
            let result = alt.seek_match("0x1f", 0).unwrap();
            assert_eq!(result.index, 0);
            assert_eq!(result.groups[0], "0x1f");
            assert_eq!(result.groups[1], "");
            assert_eq!(result.groups[2], "0x1f");
            assert_eq!(result.captures, vec!["0x1f"]);
        }

        #[test]
        fn capture_groups_optional_not_matched() {
            let alt = CompiledAlternation::compile(&[r"(\d+)?[a-z]+".into()]).unwrap();
            let result = alt.seek_match("abc", 0).unwrap();
            assert_eq!(result.groups.len(), 2);
            assert_eq!(result.groups[0], "abc");
            assert_eq!(result.groups[1], "");
            assert!(result.captures.is_empty());
        }

        #[test]
        fn capture_groups_empty_match_remains_participating() {
            let alt = CompiledAlternation::compile(&[r"()abc".into()]).unwrap();
            let result = alt.seek_match("abc", 0).unwrap();
            assert_eq!(result.groups.len(), 2);
            assert_eq!(result.groups[0], "abc");
            assert_eq!(result.groups[1], "");
            assert_eq!(result.captures, vec![""]);
        }

        #[test]
        fn named_captures_extracted() {
            let alt = CompiledAlternation::compile(&[r"(?P<year>\d{4})-(?P<month>\d{2})".into()])
                .unwrap();
            let result = alt.seek_match("date: 2024-03-15", 6).unwrap();
            assert_eq!(result.named.get("year").unwrap(), "2024");
            assert_eq!(result.named.get("month").unwrap(), "03");
        }

        #[test]
        fn pcre_style_named_captures_are_extracted() {
            let alt =
                CompiledAlternation::compile(&[r"(?<year>\d{4})-(?<month>\d{2})".into()]).unwrap();
            let result = alt.seek_match("date: 2024-03-15", 6).unwrap();
            assert_eq!(result.named.get("year").unwrap(), "2024");
            assert_eq!(result.named.get("month").unwrap(), "03");
        }

        #[test]
        fn leading_inline_flag_toggles_are_scoped_per_alternative() {
            let alt = CompiledAlternation::compile(&[
                r"(?m)^fn[ \t]+(?<name>[A-Za-z_]\w*)\s*\(".into(),
                r"(?ms)^[ \t]*[A-Za-z_]\w*[ \t]*(?:::|:).*?(?=^[ \t]*(?:fn\b|[A-Za-z_]\w*[ \t]*(?:::|:))|\z)".into(),
            ])
            .unwrap();

            let input = "\n\nTop::\n /x/\n\nfn choose(value) {";
            let paragraph = alt.seek_match(input, 0).expect("rule paragraph match");
            assert_eq!(paragraph.index, 1);
            assert_eq!(paragraph.start, 2);

            let function = alt
                .seek_match(input, paragraph.end)
                .expect("later function match");
            assert_eq!(function.index, 0);
            assert_eq!(function.named.get("name").unwrap(), "choose");
        }

        #[test]
        fn leading_inline_flag_toggle_preserves_word_boundary() {
            let alt = CompiledAlternation::compile(&[r"(?m)^[ \t]*fn\b[^\n]*".into()]).unwrap();
            let result = alt
                .seek_match("fn bad(value\nTop::\n /x/\n", 0)
                .expect("malformed function header match");
            assert_eq!(result.start, 0);
            assert_eq!(result.matched_text(), "fn bad(value");
        }

        #[test]
        fn leading_inline_flag_toggle_preserves_branch_index() {
            let alt = CompiledAlternation::compile(&[
                r"(?m)^[ \t]*fn[ \t]+(?<name>[A-Za-z_]\w*)\s*\(\s*(?<params>[A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)?\s*\)\s*\{".into(),
                r"(?m)^[ \t]*fn\b[^\n]*".into(),
                r"(?ms)^[ \t]*[A-Za-z_]\w*[ \t]*(?:::|:).*?(?=^[ \t]*(?:fn\b|[A-Za-z_]\w*[ \t]*(?:::|:))|\z)".into(),
            ])
            .unwrap();
            let result = alt
                .seek_match("fn bad(value\nTop::\n /x/\n", 0)
                .expect("malformed function header match");
            assert_eq!(result.index, 1);
            assert_eq!(result.matched_text(), "fn bad(value");
        }

        #[test]
        fn perl_style_lower_unbounded_quantifier_matches_zero_minimum() {
            let alt = CompiledAlternation::compile(&[r"(?m)^\s*([[:alpha:]_]\w*)\s*:{,2}=".into()])
                .unwrap();
            let result = alt.seek_match("Expr := Term\n", 0).unwrap();
            assert_eq!(result.matched_text(), "Expr :=");
            assert_eq!(result.captures, vec!["Expr"]);
        }

        #[test]
        fn named_captures_multiple() {
            let alt = CompiledAlternation::compile(&[r"(?P<first>\w+)\s+(?P<second>\w+)".into()])
                .unwrap();
            let result = alt.seek_match("hello world", 0).unwrap();
            assert_eq!(result.named.get("first").unwrap(), "hello");
            assert_eq!(result.named.get("second").unwrap(), "world");
        }

        #[test]
        fn named_captures_mixed_with_positional() {
            let alt = CompiledAlternation::compile(&[r"(?P<name>\w+)\s+(\d+)".into()]).unwrap();
            let result = alt.seek_match("alice 42", 0).unwrap();
            assert_eq!(result.named.get("name").unwrap(), "alice");
            assert_eq!(result.groups.len(), 3);
            assert_eq!(result.groups[2], "42");
        }

        #[test]
        fn named_captures_in_consume_mode() {
            let alt = CompiledAlternation::compile(&[r"(?P<word>\w+)".into()]).unwrap();
            let result = alt.consume_match("hello world", 0).unwrap();
            assert_eq!(result.named.get("word").unwrap(), "hello");
        }

        #[test]
        fn named_captures_with_no_named_groups() {
            let alt = CompiledAlternation::compile(&[r"(\d+)".into()]).unwrap();
            let result = alt.seek_match("abc 123", 4).unwrap();
            assert!(result.named.is_empty());
        }

        #[test]
        fn named_capture_absent_returns_none() {
            let alt = CompiledAlternation::compile(&[r"(?P<num>\d+)".into()]).unwrap();
            let result = alt.seek_match("abc 123", 4).unwrap();
            assert_eq!(result.named_capture("num"), Some("123"));
            assert_eq!(result.named_capture("nope"), None);
        }

        #[test]
        fn named_capture_optional_not_matched() {
            let alt = CompiledAlternation::compile(&[r"(?P<num>\d+)?[a-z]+".into()]).unwrap();
            let result = alt.seek_match("abc", 0).unwrap();
            assert_eq!(result.named.get("num"), None);
        }

        #[test]
        fn matched_text_returns_full_match() {
            let alt = CompiledAlternation::compile(&["hello".into()]).unwrap();
            let result = alt.seek_match("hello world", 0).unwrap();
            assert_eq!(result.matched_text(), "hello");
        }

        #[test]
        fn multiple_patterns_with_different_capture_layouts() {
            // Combined regex: (?P<num>\d+)|(?P<word>\w+)|(?P<both>\w+\d+)
            // On "abc123": branch 0 (\d+) fails at pos 0. Branch 1 (\w+) matches
            // "abc123" at pos 0. rgx's ordered alternation picks branch 1.
            // Branch 2 (\w+\d+) would also match but branch 1 wins (leftmost-first).
            let alt = CompiledAlternation::compile(&[
                r"(?P<num>\d+)".into(),
                r"(?P<word>\w+)".into(),
                r"(?P<both>\w+\d+)".into(),
            ])
            .unwrap();
            let result = alt.seek_match("abc123", 0).unwrap();
            assert_eq!(result.index, 1);
            assert_eq!(result.named.get("word").unwrap(), "abc123");
            assert_eq!(result.named.get("num"), None);
            assert_eq!(result.named.get("both"), None);
        }

        #[test]
        fn two_patterns_first_has_four_positional_groups() {
            // Simulates rule_paragraph scenario: pat1 has 4 groups, pat2 has 0
            let alt = CompiledAlternation::compile(&[
                r"(\w+)[ \t]*(::|:)[ \t]*(\S*)[ \t]*(.*)".into(),
                r"(?<!\\)/(?:\\.|[^/\\])*?(?<!\\)/".into(),
            ])
            .unwrap();
            // "DemoParser::" should match pat1 (branch 0) with 4 groups
            let result = alt
                .seek_match("DemoParser::\n /pattern/ -> Child", 0)
                .unwrap();
            assert_eq!(result.index, 0, "should match first pattern");
            assert_eq!(result.groups.len(), 5, "full match + 4 groups");
            assert_eq!(result.groups[0], "DemoParser::");
            assert_eq!(result.groups[1], "DemoParser");
            assert_eq!(result.groups[2], "::");
        }
    }
}
