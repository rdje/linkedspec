use rgx_core::Regex;
use std::process::ExitCode;

fn check(name: &str, pattern: &str, input: &str, should_match: bool) -> bool {
    let regex = Regex::compile(pattern)
        .unwrap_or_else(|error| panic!("{name} pattern failed to compile: {error:?}"));
    let expected = should_match.then_some((0, input.len()));
    let actual = regex
        .find_first(input)
        .map(|result| (result.start, result.end));
    println!("{name} expected={expected:?} actual={actual:?}");
    actual == expected
}

fn main() -> ExitCode {
    let block = r"(?<block>\{(?:[^{}]++|(?&block))*\})";
    let nested_edge = "Child { if (1) { return(1) } return(2) }";
    let body = r"(?<body>\{(?:[^{}]++|(?&body))*+\})";
    let nested_function = "collect{{value}}";

    let results = [
        check(
            "edge/class-nested",
            &format!(r"\AChild[ ]*{block}\z"),
            nested_edge,
            true,
        ),
        check(
            "edge/literal-space",
            &format!(r"\AChild {block}\z"),
            nested_edge,
            true,
        ),
        check(
            "edge/whitespace",
            &format!(r"\AChild\s*{block}\z"),
            nested_edge,
            true,
        ),
        check(
            "function/class-flat",
            &format!(r"\A[A-Za-z_]\w*{body}\z"),
            "collect{value}",
            true,
        ),
        check(
            "function/class-nested",
            &format!(r"\A[A-Za-z_]\w*{body}\z"),
            nested_function,
            true,
        ),
        check(
            "function/literal-nested",
            &format!(r"\Acollect{body}\z"),
            nested_function,
            true,
        ),
        check(
            "function/word-nested",
            &format!(r"\A\w+{body}\z"),
            nested_function,
            true,
        ),
        check(
            "function/invalid-label",
            &format!(r"\A[A-Za-z_]\w*{body}\z"),
            "9collect{value}",
            false,
        ),
        check(
            "function/unclosed-body",
            &format!(r"\Acollect{body}\z"),
            "collect{{value}",
            false,
        ),
    ];

    if results.into_iter().all(|passed| passed) {
        ExitCode::SUCCESS
    } else {
        ExitCode::FAILURE
    }
}
