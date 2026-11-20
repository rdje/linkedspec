//! Free cat calls preserve the reference's arity, evaluation and shadowing policy.

use linkedspec_core::{compiler::compile, types::CompiledSpec, validation::validate};
use linkedspec_runtime::engine::{Engine, ExecutionOptions};
use linkedspec_runtime::source_emitter::{
    GENERATED_SOURCE_CONTRACT, GeneratedPlanRow, execute_generated_parser_v2,
};
use linkedspec_runtime::spec_parser::parse_spec_with_user_functions;
use serde_json::{Value, json};
use std::process::Command;

const SOURCE: &str = include_str!("../../../examples/cat-arity.spec");
const PLAN: &[GeneratedPlanRow] = &[
    GeneratedPlanRow {
        label: "Top",
        family: "default",
    },
    GeneratedPlanRow {
        label: "Done",
        family: "default",
    },
];

fn expected() -> Value {
    json!([
        null,
        null,
        "ab",
        "é🦀12",
        "",
        null,
        null,
        null,
        null,
        [null, 0],
        ["ab", "LR"],
        [null, "LR"],
        null
    ])
}

#[test]
fn cat_arity_effects_and_shadowing_agree_across_carriers() {
    let parsed = parse_spec_with_user_functions(SOURCE).expect("parse public cat example");
    validate(&parsed).expect("validate public cat example");
    let compiled = compile(&parsed).expect("compile public cat example");
    let encoded = serde_json::to_string(&compiled).unwrap();
    let restored: CompiledSpec = serde_json::from_str(&encoded).unwrap();
    assert_eq!(
        serde_json::to_value(&compiled).unwrap(),
        serde_json::to_value(&restored).unwrap()
    );
    for carrier in [compiled, restored] {
        let engine = Engine::new(carrier);
        for (input, value) in [("xy", expected()), ("zz", Value::Null), ("xy", expected())] {
            assert_eq!(
                engine
                    .execute_value(input, &ExecutionOptions::new())
                    .unwrap(),
                value
            );
        }
    }
    assert_eq!(
        execute_generated_parser_v2(
            &encoded,
            PLAN,
            "xy",
            "examples/cat-arity.spec",
            GENERATED_SOURCE_CONTRACT
        )
        .unwrap(),
        expected()
    );
}

#[test]
fn current_cli_preserves_invalid_cat_nulls_without_diagnostics() {
    let output = Command::new(env!("CARGO_BIN_EXE_linkedspec-rust"))
        .args(["--inline-spec", SOURCE, "--input", "xy"])
        .output()
        .expect("run current primary CLI");
    assert!(
        output.status.success(),
        "{}",
        String::from_utf8_lossy(&output.stderr)
    );
    assert!(output.stderr.is_empty(), "{:?}", output.stderr);
    assert_eq!(
        serde_json::from_slice::<Value>(&output.stdout).unwrap(),
        expected()
    );
}

#[test]
fn user_functions_cannot_replace_the_builtin_cat_helper() {
    let source = "fn cat(value) { return(value) }\nTop:: I { return(cat(\"a\")) }\n";
    let failure = match parse_spec_with_user_functions(source) {
        Err(error) => error,
        Ok(parsed) => validate(&parsed)
            .expect_err("reserved helper name must reject")
            .to_string(),
    };
    assert!(
        failure.contains("collides with built-in helper/control name 'cat'"),
        "{failure}"
    );
    let control = source.replace("cat", "decorate");
    let parsed = parse_spec_with_user_functions(&control).unwrap();
    validate(&parsed).unwrap();
    assert_eq!(
        Engine::new(compile(&parsed).unwrap())
            .execute_value("", &ExecutionOptions::new())
            .unwrap(),
        json!("a")
    );
}
