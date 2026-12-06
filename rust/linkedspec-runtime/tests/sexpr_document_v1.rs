//! ADR0124: independently authored document values, atomic rejection and reuse.
use linkedspec_core::compiler::compile;
use linkedspec_core::validation::validate;
use linkedspec_runtime::RuntimeDiagnosticOutputExecutionError;
use linkedspec_runtime::engine::{Engine, ExecutionOptions};
use linkedspec_runtime::spec_parser::parse_spec_with_user_functions;
use serde_json::{Value, json};

const SOURCE: &str = include_str!("../../../specs/SExprDocumentV1.spec");
const CONTRACT: &str = include_str!("../../../tests/sexpr-document-v1/contract.json");
const ENTRY_PREFIX: &str = include_str!("../../../tests/sexpr-document-v1/entry-prefix.json");
const LONG_STRING_PARTS: &str =
    include_str!("../../../tests/sexpr-document-v1/long-string-parts.json");

fn render_node(node: &Value) -> String {
    if node["kind"] == "list" {
        format!(
            "({})",
            node["items"]
                .as_array()
                .unwrap()
                .iter()
                .map(render_node)
                .collect::<Vec<_>>()
                .join(" ")
        )
    } else {
        node["lexeme"].as_str().unwrap().to_owned()
    }
}

#[test]
fn authored_document_contract_roundtrips_and_reuses_one_engine_after_rejection() {
    let contract: Value = serde_json::from_str(CONTRACT).unwrap();
    let cases = contract["cases"].as_array().unwrap();
    assert_eq!(cases.len(), 37);
    let prefix: Value = serde_json::from_str(ENTRY_PREFIX).unwrap();
    let prefix_cases = prefix["cases"].as_array().unwrap();
    assert_eq!(prefix_cases.len(), 14);
    let reuse = cases
        .iter()
        .find(|case| case["id"] == "reuse_after_rejection")
        .unwrap();
    let parsed = parse_spec_with_user_functions(SOURCE).expect("parse shipped grammar");
    validate(&parsed).expect("validate shipped grammar");
    let engine = Engine::new(compile(&parsed).expect("compile shipped grammar"));
    let options = ExecutionOptions::new();

    for case in cases.iter().chain(prefix_cases) {
        let id = case["id"].as_str().unwrap();
        let result = engine.execute_value_with_diagnostic_output(
            case["input"].as_str().unwrap(),
            &options,
            None,
        );
        if case["outcome"] == "accept" {
            assert_eq!(
                result.unwrap_or_else(|error| panic!("{id}: {error}")),
                case["expected"],
                "{id}: authored tree"
            );
            let rendered = case["expected"]["forms"]
                .as_array()
                .unwrap()
                .iter()
                .map(render_node)
                .collect::<Vec<_>>()
                .join("\n");
            assert_eq!(
                engine.execute_value(&rendered, &options).unwrap(),
                case["expected"],
                "{id}: token spelling round trip"
            );
        } else {
            match result.expect_err(id) {
                RuntimeDiagnosticOutputExecutionError::Exit(exit) => {
                    assert_eq!(exit.status, 1, "{id}: rejection status")
                }
                other => panic!("{id}: expected typed rejection, got {other}"),
            }
            assert_eq!(
                engine
                    .execute_value(reuse["input"].as_str().unwrap(), &options)
                    .unwrap(),
                reuse["expected"],
                "{id}: independent input after rejection"
            );
        }
    }

    let parts: Value = serde_json::from_str(LONG_STRING_PARTS).unwrap();
    let items = parts
        .as_array()
        .unwrap()
        .iter()
        .map(|part| {
            let count = usize::try_from(part["repeat"].as_u64().unwrap()).unwrap();
            let text = part["text"].as_str().unwrap().repeat(count);
            json!({"kind": "string", "lexeme": format!("\"{text}\"")})
        })
        .collect::<Vec<_>>();
    let form = json!({"kind": "list", "items": items});
    assert_eq!(
        engine
            .execute_value(&render_node(&form), &options)
            .expect("long quoted strings parse"),
        json!({"format": "linkedspec-sexpr-v1", "forms": [form]}),
        "long quoted strings retain their complete lexemes"
    );
}
