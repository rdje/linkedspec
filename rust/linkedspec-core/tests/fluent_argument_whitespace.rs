//! Compact fluent calls retain arguments after horizontal whitespace.

use linkedspec_core::ast::BodyElementKind;
use linkedspec_core::compiler::compile;
use linkedspec_core::error::LinkedSpecError;
use linkedspec_core::parser::parse_spec;
use linkedspec_core::validation::validate;

#[test]
fn lifecycle_arguments_retain_code_source_and_line() {
    for gap in ["", " ", "\t", " \t "] {
        for marker in ["I", "LS", "LE", "E", "EX", "IT", "LX"] {
            for separator in [" ", "\n "] {
                let call = format!("{marker}.return{gap}(cat(\"o\", \"k\"))");
                let source = format!("Top::{separator}{call}\n /x/\n");
                let parsed = parse_spec(&source).unwrap();
                let element = &parsed.rules[0].body[0];
                let BodyElementKind::CodeBlock { lifecycle, code } = &element.kind else {
                    panic!("expected lifecycle call: {source:?}");
                };
                assert_eq!(lifecycle, marker, "{source:?}");
                assert_eq!(code, "return(cat(\"o\", \"k\"))", "{source:?}");
                assert_eq!(element.source, marker, "existing provenance: {source:?}");
                assert_eq!(element.line, if separator.contains('\n') { 2 } else { 1 });
            }
        }
    }
}

#[test]
fn nested_named_argument_text_is_preserved() {
    for gap in ["", " ", "\t", " \t "] {
        let arguments = "render(name => \"ok\", count => 2)";
        let source = format!("Top::\n -> Child .return{gap}({arguments})\nChild: /x/\n");
        let parsed = parse_spec(&source).unwrap();
        let BodyElementKind::ActionEdge { fluent_chain, .. } = &parsed.rules[0].body[0].kind else {
            panic!("expected action edge");
        };
        assert_eq!(fluent_chain.len(), 1, "{source:?}");
        assert_eq!(fluent_chain[0].method, "return");
        assert_eq!(fluent_chain[0].args, arguments, "{source:?}");
    }
}

fn failure(source: &str) -> LinkedSpecError {
    let parsed = match parse_spec(source) {
        Ok(parsed) => parsed,
        Err(error) => return error,
    };
    if let Err(error) = validate(&parsed) {
        return error;
    }
    compile(&parsed).expect_err("malformed call must reject")
}

#[test]
fn incomplete_calls_preserve_diagnostic_identity() {
    let plain = failure("Top::\n I.return(\"ok\"\n /x/\n");
    for gap in [" ", "\t", " \t "] {
        let spaced = failure(&format!("Top::\n I.return{gap}(\"ok\"\n /x/\n"));
        assert_eq!(
            std::mem::discriminant(&plain),
            std::mem::discriminant(&spaced)
        );
        match (&plain, &spaced) {
            (LinkedSpecError::Diagnostic(a), LinkedSpecError::Diagnostic(b)) => {
                assert_eq!(a.code, b.code);
                assert_eq!(a.stage, b.stage);
                assert_eq!(a.fields.get("line"), b.fields.get("line"));
            }
            (LinkedSpecError::Parse { line: a, .. }, LinkedSpecError::Parse { line: b, .. }) => {
                assert_eq!(a, b);
            }
            _ => {}
        }
    }
}

#[test]
fn a_newline_is_not_argument_whitespace() {
    let parsed = parse_spec("Top::\n I.return\n I.return(\"ok\")\n /x/\n").unwrap();
    let BodyElementKind::CodeBlock { code, .. } = &parsed.rules[0].body[0].kind else {
        panic!("expected parameterless lifecycle call");
    };
    assert_eq!(code, "return()");
    assert_eq!(parsed.rules[0].body[1].line, 3);
}
