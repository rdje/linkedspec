//! Unsupported header lifecycle tails reject before normal execution or emission.

use linkedspec_core::{compiler::compile, types::CompiledSpec, validation::validate};
use linkedspec_runtime::engine::{Engine, ExecutionOptions};
use linkedspec_runtime::source_emitter::{
    GENERATED_SOURCE_CONTRACT, GeneratedPlanRow, classify_generated_rule_family,
    execute_generated_parser_v2,
};
use linkedspec_runtime::spec_parser::parse_spec_with_user_functions;
use serde_json::{Value, json};
use std::process::Command;

fn assert_carriers(source: &str, expected: Value) {
    let parsed = parse_spec_with_user_functions(source).unwrap();
    validate(&parsed).unwrap();
    let compiled = compile(&parsed).unwrap();
    let encoded = serde_json::to_string(&compiled).unwrap();
    let restored: CompiledSpec = serde_json::from_str(&encoded).unwrap();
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
                "Done" => "Done",
                other => panic!("unexpected rule {other}"),
            },
            family: classify_generated_rule_family(rule).contract_name(),
        })
        .collect::<Vec<_>>();
    assert_eq!(
        execute_generated_parser_v2(
            &encoded,
            &plan,
            "xy",
            "header-lifecycle-items.spec",
            GENERATED_SOURCE_CONTRACT
        )
        .unwrap(),
        expected
    );
}

#[test]
fn normal_cli_rejects_explicit_and_shorthand_header_suffixes() {
    for marker in ["I ", ""] {
        for prefix in ["Top:: ", "Top::\n "] {
            for block in ["{ return(\"ok\") }", "{\n return(\"ok\")\n }"] {
                let source = format!("{prefix}{marker}{block} @unexpected\n /x/\n");
                let parsed = parse_spec_with_user_functions(&source).unwrap();
                assert!(validate(&parsed).is_err(), "{source:?}");
                let output = Command::new(env!("CARGO_BIN_EXE_linkedspec-rust"))
                    .args(["--inline-spec", &source, "--input", "x"])
                    .output()
                    .unwrap();
                assert!(!output.status.success(), "{source:?}: {:?}", output.stdout);
                assert!(
                    output.stdout.is_empty(),
                    "invalid source must not execute: {source:?}"
                );
                assert!(
                    String::from_utf8_lossy(&output.stderr).contains("parser compilation failed")
                );
            }
        }
    }
}

#[test]
fn valid_header_successors_execute_on_native_restored_and_generated_routes() {
    for marker in ["I ", ""] {
        for block in ["{ set(out, \"ok\") }", "{\n set(out, \"ok\")\n }"] {
            let source =
                format!("Top:: {marker}{block} /x/ E {{ return(out) }} # comment\nDone: /y/\n");
            assert_carriers(&source, json!("ok"));
        }
    }
}

#[test]
fn public_multiline_header_example_executes_through_file_cli_and_carriers() {
    let source = include_str!("../../../examples/header-lifecycle-items.spec");
    assert_carriers(source, json!("header-tail"));
    let path = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../../examples/header-lifecycle-items.spec");
    let output = Command::new(env!("CARGO_BIN_EXE_linkedspec-rust"))
        .arg("--spec-file")
        .arg(path)
        .args(["--input", "xy"])
        .output()
        .unwrap();
    assert!(output.status.success(), "{:?}", output.stderr);
    assert!(output.stderr.is_empty());
    assert_eq!(
        serde_json::from_slice::<Value>(&output.stdout).unwrap(),
        json!("header-tail")
    );
}

#[test]
fn multiline_compact_suffixes_fail_before_compilation_or_emission() {
    for prefix in ["Top:: ", "Top::\n "] {
        let source = format!("{prefix}I.return(\n \"ok\"\n) @unexpected\n /x/\n");
        let error = parse_spec_with_user_functions(&source)
            .expect_err("no AST for an invalid compact tail");
        assert!(
            error.contains("unsupported lifecycle block remainder: @unexpected"),
            "{error}"
        );
        assert!(
            error.contains(&format!("line {}", prefix.matches('\n').count() + 3)),
            "{error}"
        );
        let output = Command::new(env!("CARGO_BIN_EXE_linkedspec-rust"))
            .args(["--inline-spec", &source, "--input", "x"])
            .output()
            .unwrap();
        assert!(
            !output.status.success(),
            "invalid compact source executed: {source:?}"
        );
        assert!(output.stdout.is_empty());
    }
}
