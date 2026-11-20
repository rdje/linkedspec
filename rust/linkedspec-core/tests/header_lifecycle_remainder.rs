//! Header-rest and body-line lifecycle suffixes retain the same validation boundary.

use linkedspec_core::ast::{BodyElementKind, SpecFile};
use linkedspec_core::error::LinkedSpecError;
use linkedspec_core::{parser::parse_spec, validation::validate};

#[test]
fn invalid_suffixes_retain_exact_source_and_closing_line() {
    for marker in ["I ", ""] {
        for prefix in ["Top:: ", "Top::\n "] {
            for block in ["{ return(\"ok\") }", "{\n return(\"ok\")\n }"] {
                let source = format!("{prefix}{marker}{block} @unexpected\n /x/\n");
                let parsed = parse_spec(&source).unwrap();
                let suffix_line = prefix.matches('\n').count() + block.matches('\n').count() + 1;
                let body = &parsed.rules[0].body;
                let suffix = &body[1];
                assert!(
                    matches!(&suffix.kind, BodyElementKind::Raw { text } if text == "@unexpected"),
                    "{source:?}: {:?}",
                    suffix.kind
                );
                assert_eq!(suffix.source, "@unexpected", "{source:?}");
                assert_eq!(suffix.line, suffix_line, "{source:?}");
                assert_eq!(body[0].source, format!("{marker}{block}"), "{source:?}");
                assert_eq!(body[2].line, suffix_line + 1, "{source:?}");
                let restored: SpecFile =
                    serde_json::from_str(&serde_json::to_string(&parsed).unwrap()).unwrap();
                for carrier in [&parsed, &restored] {
                    let error =
                        validate(carrier).expect_err("unsupported lifecycle suffix must reject");
                    match error {
                        LinkedSpecError::Validation(message) => assert_eq!(
                            message,
                            format!(
                                "rule 'Top' has unsupported body content at line {suffix_line}: @unexpected"
                            ),
                            "{source:?}"
                        ),
                        other => panic!("expected Validation, got {other:?}"),
                    }
                }
            }
        }
    }
}

#[test]
fn recognized_successors_comments_and_following_lines_keep_their_origins() {
    for marker in ["I ", ""] {
        for block in ["{ set(out, \"ok\") }", "{\n set(out, \"ok\")\n }"] {
            let closing_line = block.matches('\n').count() + 1;
            let source = format!(
                "Top:: {marker}{block} /x/ E {{ return(out) }} # retained comment\nNext: /y/\n"
            );
            let parsed = parse_spec(&source).unwrap();
            validate(&parsed).unwrap();
            assert_eq!(parsed.rules.len(), 2);
            assert_eq!(parsed.rules[0].body.len(), 3);
            assert_eq!(parsed.rules[0].body[1].line, closing_line);
            assert_eq!(parsed.rules[0].body[2].line, closing_line);
            assert_eq!(parsed.rules[1].header.line, closing_line + 1);
        }
    }
}

#[test]
fn unrelated_legacy_raw_carriers_are_not_reclassified() {
    for source in [
        "Top:: @legacy\n /x/\n",
        "Top::\n @legacy\n /x/\n",
        "Top:: I { set(out, 1) }\n @legacy\n /x/\n",
    ] {
        let parsed = parse_spec(source).unwrap();
        validate(&parsed).expect("unrelated Raw compatibility remains valid");
    }
}

#[test]
fn external_ast_line_bounds_do_not_overflow_suffix_validation() {
    let mut parsed = parse_spec("Top:: I {\n return(\"ok\")\n } @unexpected\n /x/\n").unwrap();
    parsed.rules[0].body[0].line = usize::MAX;
    parsed.rules[0].body[1].line = usize::MAX;
    assert!(matches!(
        validate(&parsed),
        Err(LinkedSpecError::Validation(_))
    ));
}

#[test]
fn multiline_compact_suffixes_reject_at_their_actual_closing_line() {
    for prefix in ["Top:: ", "Top::\n "] {
        let source = format!("{prefix}I.return(\n \"ok\"\n) @unexpected\n /x/\n");
        match parse_spec(&source).expect_err("compact suffix must reject before AST reconstruction")
        {
            LinkedSpecError::Parse { line, message } => {
                assert_eq!(line, prefix.matches('\n').count() + 3);
                assert_eq!(
                    message,
                    "unsupported lifecycle block remainder: @unexpected"
                );
            }
            other => panic!("expected Parse, got {other:?}"),
        }
    }
}
