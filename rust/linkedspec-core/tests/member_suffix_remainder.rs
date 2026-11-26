//! Ordinary rule members must leave unsupported same-line suffixes visible.

use linkedspec_core::ast::BodyElementKind;
use linkedspec_core::error::LinkedSpecError;
use linkedspec_core::parser::parse_spec;
use linkedspec_core::validation::validate;

fn assert_unsupported_suffix(source: &str, expected_line: usize, suffix: &str) {
    match parse_spec(source).expect_err("unsupported suffix must fail at source parse") {
        LinkedSpecError::Parse { line, message } => {
            assert_eq!(line, expected_line, "{source:?}");
            assert_eq!(
                message,
                format!("unsupported rule body remainder: {suffix}"),
                "{source:?}"
            );
        }
        other => panic!("expected a parse error for {source:?}, got {other:?}"),
    }
}

#[test]
fn rejects_unrecognized_suffixes_after_ordinary_members() {
    for member in [
        "/x/",
        "slot = /x/",
        "/x/ -> Child { return(7) }",
        "=> Child .return(7)",
        "E { return(7) }",
        "@mark(anchor)",
        "-? flag",
    ] {
        for (prefix, line) in [("Top:: ", 1), ("Top::\n  ", 2)] {
            let source = format!("{prefix}{member} @β\tunexpected\nChild: /y/\n");
            assert_unsupported_suffix(&source, line, "@β\tunexpected");
        }
    }
}

#[test]
fn rejects_closing_line_suffix_after_multiline_members() {
    for member in ["/x/ -> Child", "=> Child", "E"] {
        for (prefix, line) in [("Top:: ", 3), ("Top::\r\n  ", 4)] {
            let source = format!(
                "{prefix}{member} {{\r\n return(\"café\")\r\n }} @unexpected\r\nChild: /y/\r\n"
            );
            assert_unsupported_suffix(&source, line, "@unexpected");
        }
    }
}

#[test]
fn rejects_standalone_and_continued_fluent_suffixes() {
    for (source, line, suffix) in [
        ("Top:: /x/ .sink() @unexpected", 1, "@unexpected"),
        ("Top::\n .sink(\"a)\").@unexpected\n /x/", 2, ".@unexpected"),
        ("Top:: /x/ -> Child .return(7).\nChild: /y/", 1, "."),
        (
            "Top::\n /x/ -> Child .return(7)\n .set(out, 1) @unexpected\nChild: /y/",
            3,
            "@unexpected",
        ),
    ] {
        assert_unsupported_suffix(source, line, suffix);
    }
}

#[test]
fn recognized_members_comments_and_following_rules_keep_their_origins() {
    let source = "Top:: .sink() /x/ /y/ E { return(7) } # @comment\nChild: /z/\n";
    let spec = parse_spec(source).expect("parse complete member sequence");
    validate(&spec).expect("validate complete member sequence");
    assert_eq!(spec.rules.len(), 2);
    let body = &spec.rules[0].body;
    assert!(matches!(body[0].kind, BodyElementKind::FluentChain { .. }));
    assert_eq!(
        body.iter()
            .map(|element| (element.source.as_str(), element.line))
            .collect::<Vec<_>>(),
        [(".sink", 1), ("/x/", 1), ("/y/", 1), ("E { return(7) }", 1)]
    );
    assert_eq!(spec.rules[1].header.line, 2);
}
