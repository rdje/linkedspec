//! Compact arguments and attached conditions share literal-aware boundaries.

use linkedspec_core::ast::BodyElementKind;
use linkedspec_core::error::LinkedSpecError;
use linkedspec_core::parser::parse_spec;

fn arguments() -> [&'static str; 8] {
    [
        r#""é🦀)(""#,
        r#"')('"#,
        r#""escaped \" )""#,
        r#"cat(")", "(")"#,
        r#"matches(")", /\)/)"#,
        r#"matches("(", /[(]/)"#,
        r#"matches("/", /[\/()]/)"#,
        r#"matches(")", /(\))/)"#,
    ]
}

#[test]
fn division_calls_do_not_swallow_the_next_fluent_method() {
    let parsed = parse_spec("Top::\n I.set(out, /(8, 2)).return(/(9, 3))\n /x/\n").unwrap();
    let BodyElementKind::CodeBlock { code, .. } = &parsed.rules[0].body[0].kind else {
        panic!("expected lifecycle calls");
    };
    assert_eq!(code, "set(out, /(8, 2)); return(/(9, 3))");
}

#[test]
fn literal_argument_bytes_survive_every_fluent_carrier() {
    for argument in arguments() {
        for marker in ["I", "LS", "LE", "E", "EX", "IT", "LX"] {
            for separator in [" ", "\n "] {
                let source = format!("Top::{separator}{marker}.return({argument})\n /x/\n");
                let parsed = parse_spec(&source).unwrap();
                let element = &parsed.rules[0].body[0];
                let BodyElementKind::CodeBlock { lifecycle, code } = &element.kind else {
                    panic!("expected lifecycle call: {source:?}");
                };
                assert_eq!(lifecycle, marker);
                assert_eq!(code, &format!("return({argument})"), "{source:?}");
                assert_eq!(element.source, marker);
                assert_eq!(element.line, if separator == " " { 1 } else { 2 });
            }
        }
        for prefix in ["-> Child", "=> Child", "Child"] {
            let source = format!("Top::\n {prefix}.return({argument})\nChild: /x/\n");
            let parsed = parse_spec(&source).unwrap();
            let element = &parsed.rules[0].body[0];
            let chain = match &element.kind {
                BodyElementKind::ActionEdge { fluent_chain, .. }
                | BodyElementKind::BlindEdge { fluent_chain, .. }
                | BodyElementKind::BareEdge { fluent_chain, .. } => fluent_chain,
                other => panic!("expected edge, got {other:?}: {source:?}"),
            };
            assert_eq!(chain.len(), 1, "{source:?}");
            assert_eq!(chain[0].args, argument, "{source:?}");
            assert_eq!(element.line, 2);
        }
    }
}

#[test]
fn multiline_arguments_retain_the_following_element_line() {
    let source = "Top::\n I.return(\n   cat(\")\", \"(\")\n )\n /x/\n";
    let parsed = parse_spec(source).unwrap();
    let BodyElementKind::CodeBlock { code, .. } = &parsed.rules[0].body[0].kind else {
        panic!("expected multiline lifecycle call");
    };
    assert_eq!(code, "return(cat(\")\", \"(\"))");
    assert_eq!(parsed.rules[0].body[1].line, 5);
}

#[test]
fn attached_conditions_keep_literals_and_the_following_remainder() {
    for prefix in ["I", "-> Child"] {
        let condition = r#"matches(")", /\)/)"#;
        let source = format!(
            "Top::\n {prefix}.when({condition}) {{ return(\"yes\") }}.otherwise {{ return(\"no\") }} /x/\nChild: /x/\n"
        );
        let parsed = parse_spec(&source).unwrap();
        let code = match &parsed.rules[0].body[0].kind {
            BodyElementKind::CodeBlock { code, .. } => code,
            BodyElementKind::ActionEdge {
                code: Some(code), ..
            } => code,
            other => panic!("expected attached condition, got {other:?}"),
        };
        assert_eq!(
            code,
            &format!("when({condition}) {{ return(\"yes\") }} otherwise {{ return(\"no\") }}")
        );
        assert!(matches!(
            parsed.rules[0].body[1].kind,
            BodyElementKind::Regex { .. }
        ));
        assert_eq!(parsed.rules[0].body[1].line, 2);
    }
}

#[test]
fn unfinished_arguments_remain_typed_parse_errors() {
    for prefix in ["I", "-> Child", "=> Child", "Child", ""] {
        for argument in [r#""unterminated)"#, r#"matches(")", /\)/)"#] {
            let source = format!("Top::\n {prefix}.return({argument}\n");
            match parse_spec(&source).expect_err("unfinished argument must reject") {
                LinkedSpecError::Parse { line, message } => {
                    assert_eq!(line, 2, "{source:?}");
                    assert_eq!(message, "unterminated fluent argument list");
                }
                other => panic!("expected typed Parse, got {other:?}"),
            }
        }
    }
}
