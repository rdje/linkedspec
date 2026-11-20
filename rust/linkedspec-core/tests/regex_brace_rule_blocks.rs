//! Literal braces must survive outer collection and independent AST validation.

use linkedspec_core::ast::{BodyElementKind, SpecFile};
use linkedspec_core::expr::{CodeBlock, Expr};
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

fn compound_action() -> &'static str {
    "a = /(8, 2)\n pattern = /}/; return([a, matches(\"}\", pattern)])"
}

#[test]
fn compound_newline_calls_keep_complete_source_across_outer_callers() {
    let action = compound_action();
    CodeBlock::parse(action).expect("independent complete-expression oracle accepts the action");
    for prefix in ["I", "", "-> Child", "=> Child", "Child"] {
        for separator in [" ", "\n "] {
            let source = format!("Top::AND{separator}{prefix} {{ {action} }}\n /x/\nChild: /xy/\n");
            let parsed = parse_spec(&source).unwrap();
            assert_eq!(code(&parsed.rules[0].body[0].kind), action, "{source:?}");
            let restored: SpecFile =
                serde_json::from_str(&serde_json::to_string(&parsed).unwrap()).unwrap();
            for carrier in [&parsed, &restored] {
                validate(carrier).unwrap();
                compile(carrier).unwrap();
            }
        }
    }
}

#[test]
fn compound_validation_is_independent_of_outer_capture() {
    let action = compound_action();
    CodeBlock::parse(action).unwrap();
    let mut parsed = parse_spec("Top::\n I { return(true) }\n /x/\n").unwrap();
    for source in ["I".to_string(), String::new(), format!("I {{ {action} }}")] {
        parsed.rules[0].body[0].source = source;
        let BodyElementKind::CodeBlock { code, .. } = &mut parsed.rules[0].body[0].kind else {
            unreachable!()
        };
        *code = action.to_string();
        validate(&parsed).unwrap();
        compile(&parsed).unwrap();
    }
}

#[test]
fn grouped_multiline_patterns_keep_regex_first_meaning() {
    for action in [
        "rx = /(8, 2) }\ntext/; return(matches(\"8, 2 }\ntext\", rx))",
        "rx = /(8, 2)\ntext}/; return(matches(\"8, 2\ntext}\", rx))",
    ] {
        let oracle = CodeBlock::parse(action).unwrap();
        assert!(matches!(&oracle.statements[0].expr,
            Expr::AssignScalar { value, .. } if matches!(value.as_ref(), Expr::RegexLiteral { .. })));
        let source = format!("Top::\n I {{ {action} }}\n /x/\n");
        let parsed = parse_spec(&source).unwrap();
        assert_eq!(code(&parsed.rules[0].body[0].kind), action);
        validate(&parsed).unwrap();
        compile(&parsed).unwrap();
    }
}

#[test]
fn nested_compound_source_has_the_same_complete_expression_boundary() {
    for action in [
        format!("when(true) {{ {} }}", compound_action()),
        format!(
            "when(false) {{ {} }} otherwise {{ {} }}",
            compound_action(),
            compound_action().replace("/(8, 2)", "/(9, 3)")
        ),
    ] {
        CodeBlock::parse(&action)
            .expect("nested complete expression must retain the compound body");
        let source = format!("Top::\n I {{ {action} }}\n /x/\n");
        let parsed = parse_spec(&source).unwrap();
        assert_eq!(code(&parsed.rules[0].body[0].kind), action);
        validate(&parsed).unwrap();
        compile(&parsed).unwrap();
    }
}

#[test]
fn malformed_prefix_braces_cannot_cancel_into_a_valid_balance() {
    let mut parsed = parse_spec("Top::\n I { return(true) }\n /x/\n").unwrap();
    parsed.rules[0].body[0].source = "I".to_string();
    for invalid in [
        "}{".to_string(),
        format!("{} {{", compound_action()),
        format!("{} }}", compound_action()),
    ] {
        assert!(CodeBlock::parse(&invalid).is_err(), "{invalid:?}");
        let BodyElementKind::CodeBlock { code, .. } = &mut parsed.rules[0].body[0].kind else {
            unreachable!()
        };
        *code = invalid.clone();
        assert!(
            validate(&parsed).is_err(),
            "invalid structural balance accepted: {invalid:?}"
        );
    }
}

#[test]
fn compound_source_preserves_crlf_unicode_and_closing_line_remainders() {
    for newline in ["\n", "\r\n"] {
        let action = format!("note = \"é🦀\";\n {}", compound_action()).replace('\n', newline);
        let source =
            format!("# é🦀{newline}Top::{newline} I {{ {action} }} E {{ return(7) }} /x/{newline}");
        let parsed = parse_spec(&source).unwrap();
        assert_eq!(code(&parsed.rules[0].body[0].kind), action);
        assert_eq!(parsed.rules[0].body[0].source, format!("I {{ {action} }}"));
        assert_eq!(parsed.rules[0].body[0].line, 3);
        assert_eq!(
            parsed.rules[0].body[1].line,
            3 + action.matches('\n').count()
        );
        validate(&parsed).unwrap();
        compile(&parsed).unwrap();
    }
}

#[test]
fn contextual_argument_projection_reuses_the_selected_boundary() {
    let body = format!(" {} ", compound_action());
    let block_source = format!("{{{body}}}");
    for prefix in ["", "note = \"é🦀\";\n"] {
        let source = format!("{prefix}return({block_source})");
        CodeBlock::parse(&source).expect("established eager block remains valid");
        let parsed = CodeBlock::parse_with_callable_candidates(&source).unwrap();
        let Expr::Call { args, .. } = &parsed.statements.last().unwrap().expr else {
            panic!("expected return")
        };
        let Expr::ContextualCodeblockCandidate(candidate) = args[0].value() else {
            panic!("expected contextual candidate")
        };
        assert_eq!(candidate.codeblock.body_source, body);
        assert_eq!(candidate.codeblock.body_ast.source, body);
        assert_eq!(candidate.codeblock.source_text, block_source);
        let start = prefix.chars().count() + "return(".len();
        assert_eq!(candidate.codeblock.source_span.start, start);
        assert_eq!(
            candidate.codeblock.source_span.end,
            start + block_source.chars().count()
        );
    }
}
