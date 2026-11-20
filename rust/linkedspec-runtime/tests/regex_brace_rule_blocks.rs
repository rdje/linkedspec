//! Regex braces survive public execution, reconstruction and generated plans.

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
        let engine = Engine::new(carrier);
        for _ in 0..2 {
            assert_eq!(
                engine
                    .execute_value("xy", &ExecutionOptions::new())
                    .unwrap(),
                expected,
                "{source:?}"
            );
        }
    }
    let plan = compiled
        .rules
        .iter()
        .map(|rule| GeneratedPlanRow {
            label: match rule.label.as_str() {
                "Top" => "Top",
                "Child" => "Child",
                other => panic!("{other}"),
            },
            family: classify_generated_rule_family(rule).contract_name(),
        })
        .collect::<Vec<_>>();
    assert_eq!(
        execute_generated_parser_v2(
            &encoded,
            &plan,
            "xy",
            "regex-brace-blocks.spec",
            GENERATED_SOURCE_CONTRACT
        )
        .unwrap(),
        expected,
        "{source:?}"
    );
}

#[test]
fn patterns_execute_across_lifecycle_standalone_edges_and_nested_blocks() {
    for (expression, expected) in [
        (r#"matches("}", /}/)"#, true),
        (r#"matches("{", /[{]/)"#, true),
        (r#"matches("}", /\}/)"#, true),
        (r#"matches("}", /(?:}){1}/)"#, true),
        (r#"matches("/", /[\/{}]/)"#, true),
        (r#"matches("x", /}/)"#, false),
        (r#"matches("}", "}")"#, true),
        (r#"matches("x", /x/)"#, true),
    ] {
        for source in [
            format!("Top:: I {{ return({expression}) }} /x/\n"),
            format!("Top::\n {{ return({expression}) }}\n /x/\n"),
            format!("Top::\n /x/ -> Child {{ return({expression}) }}\nChild: /y/\n"),
            format!("Top::AND\n => Child {{ return({expression}) }}\nChild: /xy/\n"),
            format!("Top::AND\n Child {{ return({expression}) }}\nChild: /xy/\n"),
            format!("Top::\n I {{ when(true) {{ return({expression}) }} }}\n /x/\n"),
            format!(
                "Top::\n I.when(true) {{ return({expression}) }}.otherwise {{ return(false) }}\n /x/\n"
            ),
        ] {
            assert_carriers(&source, json!(expected));
        }
    }
}

#[test]
fn multiline_literal_state_executes_with_lf_and_crlf() {
    for newline in ["\n", "\r\n"] {
        let source =
            "Top::\n I { return(matches(\"}\ntext\", /}\ntext/)) }\n /x/\n".replace('\n', newline);
        assert_carriers(&source, json!(true));
        let source = "Top::\n I { note = \"é🦀\n}Next: {\nend\"; return(note) }\n /x/\n"
            .replace('\n', newline);
        assert_carriers(
            &source,
            json!(format!("é🦀{newline}}}Next: {{{newline}end")),
        );
    }
}

#[test]
fn division_and_regex_bindings_preserve_values() {
    assert_carriers(
        "Top::\n I { a = /(8, 2); pattern = /}/; return([a, /(8, 2), matches(\"}\", pattern)]) }\n /x/\n",
        json!([4, 4, true]),
    );
    for action in ["/(8, 2)\n return(7)", "a = /(8, 2)\n return(7)"] {
        assert_carriers(&format!("Top::\n I {{ {action} }}\n /x/\n"), json!(7));
    }
}

#[test]
fn primary_cli_runs_the_shared_public_file_example() {
    let source = include_str!("../../../examples/regex-brace-blocks.spec");
    let expected = json!([true, true, true, true, false, 4, "é🦀}"]);
    assert_carriers(source, expected.clone());
    let output = Command::new(env!("CARGO_BIN_EXE_linkedspec-rust"))
        .current_dir(std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../.."))
        .args([
            "--spec-file",
            "examples/regex-brace-blocks.spec",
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
        expected
    );
}

#[test]
fn missing_real_block_closes_reject_through_the_normal_cli() {
    for marker in ["I", ""] {
        let source = format!("Top::\n {marker} {{ return(matches(\"}}\", /}}/))\n");
        let output = Command::new(env!("CARGO_BIN_EXE_linkedspec-rust"))
            .args(["--inline-spec", &source, "--input", "x"])
            .output()
            .unwrap();
        assert!(
            !output.status.success(),
            "unterminated block executed: {source:?}"
        );
    }
}

#[test]
fn compound_newline_calls_execute_on_normal_and_reconstructed_carriers() {
    let action = "a = /(8, 2)\n pattern = /}/; return([a, matches(\"}\", pattern)])";
    for source in [
        format!("Top::\n I {{ {action} }}\n /x/\n"),
        format!("Top:: {{ {action} }} /x/\n"),
        format!("Top::\n /x/ -> Child {{ {action} }}\nChild: /y/\n"),
        format!("Top::AND\n => Child {{ {action} }}\nChild: /xy/\n"),
        format!("Top::AND\n Child {{ {action} }}\nChild: /xy/\n"),
        format!("Top::\n I {{ when(true) {{ {action} }} }}\n /x/\n"),
        format!("Top::\n I.when(true) {{ {action} }}.otherwise {{ return(false) }}\n /x/\n"),
    ] {
        assert_carriers(&source, json!([4, true]));
    }
    let other = action.replace("/(8, 2)", "/(9, 3)");
    assert_carriers(
        &format!("Top::\n I {{ when(false) {{ {action} }} otherwise {{ {other} }} }}\n /x/\n"),
        json!([3, true]),
    );
}

#[test]
fn grouped_multiline_patterns_retain_regex_values_after_outer_retry() {
    for action in [
        "rx = /(8, 2) }\ntext/; return(matches(\"8, 2 }\ntext\", rx))",
        "rx = /(8, 2)\ntext}/; return(matches(\"8, 2\ntext}\", rx))",
    ] {
        assert_carriers(&format!("Top::\n I {{ {action} }}\n /x/\n"), json!(true));
    }
}

#[test]
fn eager_block_arguments_preserve_compound_values() {
    let action = "a = /(8, 2)\n pattern = /}/; return([a, matches(\"}\", pattern)])";
    assert_carriers(
        &format!("Top::\n I {{ return({{ {action} }}) }}\n /x/\n"),
        json!([4, true]),
    );
}

#[test]
fn compound_retry_handles_many_preceding_newline_calls() {
    let mut action = (0..32)
        .map(|i| format!("a{i} = /(8, 2)\n"))
        .collect::<String>();
    action.push_str("pattern = /}/; return([a0, a31, matches(\"}\", pattern)])");
    assert_carriers(
        &format!("Top::\n I {{ {action} }}\n /x/\n"),
        json!([4, 4, true]),
    );
}

#[test]
fn primary_cli_runs_compound_file_and_rejects_its_missing_close() {
    assert_carriers(
        include_str!("../../../examples/compound-slash-braces.spec"),
        json!([4, true]),
    );
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../..");
    let output = Command::new(env!("CARGO_BIN_EXE_linkedspec-rust"))
        .current_dir(root)
        .args([
            "--spec-file",
            "examples/compound-slash-braces.spec",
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
    assert_eq!(
        serde_json::from_slice::<Value>(&output.stdout).unwrap(),
        json!([4, true])
    );
    for marker in ["I", ""] {
        let source = format!(
            "Top::\n {marker} {{ a = /(8, 2)\n pattern = /}}/; return(matches(\"}}\", pattern))\n /x/\n"
        );
        let output = Command::new(env!("CARGO_BIN_EXE_linkedspec-rust"))
            .args(["--inline-spec", &source, "--input", "x"])
            .output()
            .unwrap();
        assert!(
            !output.status.success(),
            "missing outer close executed: {source:?}"
        );
    }
}
