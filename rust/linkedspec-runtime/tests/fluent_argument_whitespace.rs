//! Documented compact call spacing works through normal execution entrypoints.

use linkedspec_core::compiler::compile;
use linkedspec_core::types::CompiledSpec;
use linkedspec_core::validation::validate;
use linkedspec_runtime::engine::{Engine, ExecutionOptions};
use linkedspec_runtime::source_emitter::{
    GENERATED_SOURCE_CONTRACT, GeneratedPlanRow, classify_generated_rule_family,
    execute_generated_parser_v2,
};
use linkedspec_runtime::spec_parser::parse_spec_with_user_functions;
use serde_json::{Value, json};
use std::process::Command;

fn fixtures(gap: &str) -> Vec<(&'static str, String)> {
    vec![
        (
            "lifecycle",
            format!("Top::\n I.set{gap}(out, \"ok\").return{gap}(out)\n /x/\nChild: /y/\n"),
        ),
        (
            "inline_lifecycle",
            format!("Top:: I.return{gap}(\"ok\") /x/\nChild: /y/\n"),
        ),
        (
            "action",
            format!("Top::\n /x/ -> Child .return{gap}(\"ok\")\nChild: /y/\n"),
        ),
        (
            "inline_action",
            format!("Top:: /x/ -> Child .return{gap}(\"ok\")\nChild: /y/\n"),
        ),
        (
            "blind",
            format!("Top::AND\n => Child .return{gap}(\"ok\")\nChild: /xy/\n"),
        ),
        (
            "bare",
            format!("Top::AND\n Child .return{gap}(\"ok\")\nChild: /xy/\n"),
        ),
        (
            "continuation",
            format!(
                "Top::\n /x/ -> Child .set{gap}(out, \"ok\")\n .return{gap}(out)\nChild: /y/\n"
            ),
        ),
    ]
}

fn compiled(source: &str) -> CompiledSpec {
    let parsed = parse_spec_with_user_functions(source).expect("parse compact fluent source");
    validate(&parsed).expect("validate compact fluent source");
    compile(&parsed).expect("compile compact fluent source")
}

fn execute(compiled: CompiledSpec) -> Value {
    Engine::new(compiled)
        .execute_value("xy", &ExecutionOptions::new())
        .expect("execute compact fluent source")
}

#[test]
fn spaced_arguments_execute_on_native_reconstructed_and_generated_routes() {
    for gap in ["", " ", "\t", " \t "] {
        for (name, source) in fixtures(gap) {
            let compiled = compiled(&source);
            assert_eq!(execute(compiled.clone()), json!("ok"), "{name}: {source:?}");
            let encoded = serde_json::to_string(&compiled).unwrap();
            let restored: CompiledSpec = serde_json::from_str(&encoded).unwrap();
            assert_eq!(
                execute(restored),
                json!("ok"),
                "restored {name}: {source:?}"
            );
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
                    "fluent-spacing.spec",
                    GENERATED_SOURCE_CONTRACT
                )
                .expect("execute generated compact fluent source"),
                json!("ok"),
                "generated {name}: {source:?}",
            );
        }
    }
}

#[test]
fn current_cli_accepts_spaced_arguments() {
    for gap in ["", " ", "\t", " \t "] {
        for (name, source) in fixtures(gap) {
            let output = Command::new(env!("CARGO_BIN_EXE_linkedspec-rust"))
                .args(["--inline-spec", &source, "--input", "xy"])
                .output()
                .expect("invoke primary CLI");
            assert!(
                output.status.success(),
                "{name}: {source:?}: {}",
                String::from_utf8_lossy(&output.stderr)
            );
            assert!(output.stderr.is_empty(), "{name}: {:?}", output.stderr);
            assert_eq!(
                serde_json::from_slice::<Value>(&output.stdout).unwrap(),
                json!("ok"),
                "{name}: {source:?}"
            );
        }
    }
}

#[test]
fn unterminated_calls_report_parse_errors_on_every_outer_route() {
    for gap in ["", " ", "\t", " \t "] {
        for (name, mut source) in fixtures(gap) {
            let close = source.rfind(')').expect("fixture has a final call");
            source.remove(close);
            let error = parse_spec_with_user_functions(&source)
                .expect_err("unterminated fluent call must reject");
            assert!(
                error.contains("unterminated fluent argument list"),
                "{name}: {error}"
            );
            let line = match name {
                "inline_lifecycle" | "inline_action" => 1,
                "continuation" => 3,
                _ => 2,
            };
            assert!(error.contains(&format!("line {line}:")), "{name}: {error}");
            let output = Command::new(env!("CARGO_BIN_EXE_linkedspec-rust"))
                .args(["--inline-spec", &source, "--input", "xy"])
                .output()
                .expect("invoke primary CLI with malformed source");
            assert_eq!(output.status.code(), Some(1), "{name}: {source:?}");
            assert!(output.stdout.is_empty(), "{name}: {:?}", output.stdout);
            assert!(String::from_utf8_lossy(&output.stderr).contains("parser compilation failed"));
        }
    }
}
