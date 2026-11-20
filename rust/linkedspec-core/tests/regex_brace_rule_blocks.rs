//! Literal braces must survive outer collection and independent AST validation.

use linkedspec_core::ast::{BodyElementKind, SpecFile};
use linkedspec_core::{compiler::compile, parser::parse_spec, validation::validate};

fn code(kind: &BodyElementKind) -> &str {
    match kind {
        BodyElementKind::CodeBlock { code, .. } => code,
        BodyElementKind::ActionEdge {
            code: Some(code), ..
        }
        | BodyElementKind::BlindEdge {
            code: Some(code), ..
        }
        | BodyElementKind::BareEdge {
            code: Some(code), ..
        } => code,
        other => panic!("expected executable block, got {other:?}"),
    }
}

#[test]
fn regex_braces_retain_complete_lifecycle_source_and_followers() {
    for expression in [
        r#"matches("}", /}/)"#,
        r#"matches("{", /[{]/)"#,
        r#"matches("}", /\}/)"#,
        r#"matches("}", /(?:}){1}/)"#,
        r#"matches("/", /[\/{}]/)"#,
        r#"matches("}", "}")"#,
        r#"matches("x", /x/)"#,
    ] {
        for marker in ["I", "LS", "LE", "LX", "E", "EX", "IT", ""] {
            for separator in [" ", "\n "] {
                let block = format!("{{ return({expression}) }}");
                let source = format!("Top::{separator}{marker} {block} /x/\nNext: /y/\n");
                let parsed = parse_spec(&source).unwrap();
                let body = &parsed.rules[0].body;
                assert_eq!(
                    code(&body[0].kind),
                    format!("return({expression})"),
                    "{source:?}"
                );
                assert_eq!(body[0].source, format!("{marker} {block}").trim_start());
                assert_eq!(body[0].line, if separator == " " { 1 } else { 2 });
                assert!(matches!(body[1].kind, BodyElementKind::Regex { .. }));
                validate(&parsed).unwrap();
                compile(&parsed).unwrap();
                assert_eq!(parsed.rules[1].header.line, source.lines().count());
            }
        }
    }
}

#[test]
fn attached_edge_and_nested_bodies_keep_their_complete_code() {
    for prefix in ["-> Child", "=> Child", "Child"] {
        let action = r#"when(true) { return(matches("}", /}/)) }"#;
        let source = format!("Top::AND\n {prefix} {{ {action} }}\n /x/\nChild: /xy/\n");
        let parsed = parse_spec(&source).unwrap();
        assert_eq!(code(&parsed.rules[0].body[0].kind), action);
        assert_eq!(parsed.rules[0].body[1].line, 3);
        validate(&parsed).unwrap();
        compile(&parsed).unwrap();
    }
}

#[test]
fn multiline_literals_preserve_quote_state_crlf_and_unicode_origins() {
    for newline in ["\n", "\r\n"] {
        for literal in ["\"é🦀\n}Next: {\nend\"", "/}\n[{]text/"] {
            let action = format!("note = {literal};\n return(7)").replace('\n', newline);
            let block = format!("{{ {action} }}");
            let source =
                format!("# é🦀{newline}Top::{newline} I {block} /x/{newline}Next: /y/{newline}");
            let parsed = parse_spec(&source).unwrap();
            let element = &parsed.rules[0].body[0];
            assert_eq!(code(&element.kind), action, "{source:?}");
            assert_eq!(element.source, format!("I {block}"));
            assert_eq!(element.line, 3);
            assert_eq!(
                parsed.rules[0].body[1].line,
                3 + action.matches('\n').count()
            );
            assert_eq!(parsed.rules.len(), 2);
            validate(&parsed).unwrap();
            compile(&parsed).unwrap();
        }
    }
}

#[test]
fn independent_serialized_and_legacy_ast_validation_ignores_literal_braces() {
    let mut parsed = parse_spec("Top::\n I { return(true) }\n /x/\n").unwrap();
    for source in ["I", "", r#"I { return(matches("}", /}/)) }"#] {
        parsed.rules[0].body[0].source = source.to_string();
        let BodyElementKind::CodeBlock { code, .. } = &mut parsed.rules[0].body[0].kind else {
            unreachable!()
        };
        *code = r#"return(matches("}", /}/))"#.to_string();
        let restored: SpecFile =
            serde_json::from_str(&serde_json::to_string(&parsed).unwrap()).unwrap();
        for carrier in [&parsed, &restored] {
            validate(carrier).unwrap();
            compile(carrier).unwrap();
        }
    }
}

#[test]
fn division_calls_keep_real_closing_braces() {
    for action in [
        r#"a = /(8, 2); return([a, matches("}", /}/)])"#,
        r#"return(/(8, 2))"#,
        "/(8, 2)\n return(7)",
        "a = /(8, 2)\n return(7)",
    ] {
        let source = format!("Top::\n I {{ {action} }}\n /x/\nNext: /y/\n");
        let parsed = parse_spec(&source).unwrap();
        assert_eq!(code(&parsed.rules[0].body[0].kind), action, "{source:?}");
        assert_eq!(parsed.rules.len(), 2);
        validate(&parsed).unwrap();
        compile(&parsed).unwrap_or_else(|error| panic!("{source:?}: {error}"));
    }
}

#[test]
fn genuine_missing_closes_still_fail_balance_validation() {
    for marker in ["I", ""] {
        let source = format!("Top::\n {marker} {{ return(matches(\"}}\", /}}/))\n");
        let parsed = parse_spec(&source).unwrap();
        let error =
            validate(&parsed).expect_err("regex brace cannot supply the missing block close");
        assert!(error.to_string().contains("unbalanced braces"), "{error}");
        assert!(error.to_string().contains("1 unmatched open"), "{error}");
    }
}

#[test]
fn shared_public_example_compiles_without_truncation() {
    let parsed = parse_spec(include_str!("../../../examples/regex-brace-blocks.spec")).unwrap();
    validate(&parsed).unwrap();
    compile(&parsed).unwrap();
}
