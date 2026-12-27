//! Literal delimiters survive normal compact-call execution entrypoints.

use linkedspec_core::{compiler::compile, types::CompiledSpec, validation::validate};
use linkedspec_runtime::engine::{Engine, ExecutionOptions};
use linkedspec_runtime::source_emitter::{
    GENERATED_SOURCE_CONTRACT, GeneratedPlanRow, classify_generated_rule_family,
    execute_generated_parser_v2,
};
use linkedspec_runtime::spec_parser::parse_spec_with_user_functions;
use serde_json::{Value, json};
use std::process::Command;

fn cases() -> Vec<(&'static str, Value)> {
    vec![
        (r#"")""#, json!(")")),
        (r#""(""#, json!("(")),
        (r#"')('"#, json!(")(")),
        (
            r#"["\\", "\"", "\'", '\\', '\"', '\'']"#,
            json!(["\\", "\"", "'", "\\", "\"", "'"]),
        ),
        (
            r#"["a\r\nb", 'é\🦀\s$@', "\\\n"]"#,
            json!([r"a\r\nb", r"é\🦀\s$@", r"\\n"]),
        ),
        (r#""é🦀)\"(""#, json!(r#"é🦀)"("#)),
        (r#"cat(")", "(")"#, json!(")(")),
        (r#"matches(")", /\)/)"#, json!(true)),
        (r#"matches("(", /[(]/)"#, json!(true)),
        (r#"matches("/", /[\/()]/)"#, json!(true)),
        (r#"matches(")", /(\))/)"#, json!(true)),
    ]
}

#[test]
fn division_calls_keep_fluent_boundaries_and_values() {
    for prefix in ["I", "/x/ -> Child"] {
        let source = format!("Top::\n {prefix}.set(out, /(8, 2)).return(/(9, 3))\nChild: /y/\n");
        assert_carriers(&source, json!(3));
        let output = Command::new(env!("CARGO_BIN_EXE_linkedspec-rust"))
            .args(["--inline-spec", &source, "--input", "xy"])
            .output()
            .unwrap();
        assert!(
            output.status.success(),
            "{}",
            String::from_utf8_lossy(&output.stderr)
        );
        assert_eq!(
            serde_json::from_slice::<Value>(&output.stdout).unwrap(),
            json!(3)
        );
    }
}

fn sources(argument: &str) -> Vec<String> {
    vec![
        format!("Top::\n I {{ return({argument}) }}\n /x/\nChild: /y/\n"),
        format!("Top::\n I.return({argument})\n /x/\nChild: /y/\n"),
        format!("Top:: I.return({argument}) /x/\nChild: /y/\n"),
        format!("Top::\n /x/ -> Child .return({argument})\nChild: /y/\n"),
        format!("Top:: /x/ -> Child .return({argument})\nChild: /y/\n"),
        format!("Top::AND\n => Child .return({argument})\nChild: /xy/\n"),
        format!("Top::AND\n Child .return({argument})\nChild: /xy/\n"),
        format!("Top::\n /x/ -> Child .set(out, \"unused\")\n .return({argument})\nChild: /y/\n"),
    ]
}

fn assert_carriers(source: &str, expected: Value) {
    let parsed = parse_spec_with_user_functions(source).unwrap();
    validate(&parsed).unwrap();
    let compiled = compile(&parsed).unwrap();
    let encoded = serde_json::to_string(&compiled).unwrap();
    let restored: CompiledSpec = serde_json::from_str(&encoded).unwrap();
    assert_eq!(
        serde_json::to_value(&compiled).unwrap(),
        serde_json::to_value(&restored).unwrap()
    );
    for carrier in [compiled.clone(), restored] {
        assert_eq!(
            Engine::new(carrier)
                .execute_value("xy", &ExecutionOptions::new())
                .unwrap(),
            expected,
            "{source:?}"
        );
    }
    let plan = compiled
        .rules
        .iter()
        .map(|rule| GeneratedPlanRow {
            label: match rule.label.as_str() {
                "Top" => "Top",
                "Child" => "Child",
                other => panic!("unexpected fixture rule: {other}"),
            },
            family: classify_generated_rule_family(rule).contract_name(),
        })
        .collect::<Vec<_>>();
    assert_eq!(
        execute_generated_parser_v2(
            &encoded,
            &plan,
            "xy",
            "fluent-literals.spec",
            GENERATED_SOURCE_CONTRACT
        )
        .unwrap(),
        expected,
        "{source:?}"
    );
}

#[test]
fn literal_arguments_execute_on_native_reconstructed_and_generated_routes() {
    for (argument, expected) in cases() {
        for source in sources(argument) {
            assert_carriers(&source, expected.clone());
        }
    }
}

#[test]
fn primary_cli_preserves_quoted_and_regex_delimiters() {
    for (argument, expected) in cases() {
        for source in sources(argument) {
            let output = Command::new(env!("CARGO_BIN_EXE_linkedspec-rust"))
                .args(["--inline-spec", &source, "--input", "xy"])
                .output()
                .unwrap();
            assert!(
                output.status.success(),
                "{source:?}: {}",
                String::from_utf8_lossy(&output.stderr)
            );
            assert!(output.stderr.is_empty(), "{source:?}: {:?}", output.stderr);
            assert_eq!(
                serde_json::from_slice::<Value>(&output.stdout).unwrap(),
                expected,
                "{source:?}"
            );
        }
    }
}

#[test]
fn multiline_lifecycle_and_attached_conditions_execute() {
    assert_carriers(
        "Top::\n I.return(\n cat(\")\", \"(\")\n )\n /x/\nChild: /y/\n",
        json!(")("),
    );
    for (condition, expected) in [
        (r#"matches(")", /\)/)"#, "yes"),
        (r#"matches("x", /\)/)"#, "no"),
    ] {
        for prefix in ["I", "/x/ -> Child"] {
            let source = format!(
                "Top::\n {prefix}.when({condition}) {{ return(\"yes\") }}.otherwise {{ return(\"no\") }}\n /x/\nChild: /y/\n"
            );
            assert_carriers(&source, json!(expected));
        }
    }
}

#[test]
fn public_multiline_literal_example_executes() {
    assert_carriers(
        include_str!("../../../examples/compact-fluent-literals.spec"),
        json!([")", "(", ")(", "é🦀)(", ")(", true, true]),
    );
    let output = Command::new(env!("CARGO_BIN_EXE_linkedspec-rust"))
        .current_dir(std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../.."))
        .args([
            "--spec-file",
            "examples/compact-fluent-literals.spec",
            "--input",
            "x",
        ])
        .output()
        .unwrap();
    assert!(
        output.status.success(),
        "{}",
        String::from_utf8_lossy(&output.stderr)
    );
    assert!(output.stderr.is_empty());
    assert_eq!(
        serde_json::from_slice::<Value>(&output.stdout).unwrap(),
        json!([")", "(", ")(", "é🦀)(", ")(", true, true])
    );
}
