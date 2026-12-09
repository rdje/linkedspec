use linkedspec_core::compiler::compile;
use linkedspec_core::trace::{TraceConfig, TraceLevel};
use linkedspec_core::types::CompiledSpec;
use linkedspec_core::validation::validate;
use linkedspec_runtime::engine::{Engine, ExecutionOptions};
use linkedspec_runtime::semantic_index::{
    SemanticIndex, SemanticIndexOptions, SemanticQuery, SemanticQueryOperation,
    SemanticSourceDetail,
};
use linkedspec_runtime::source_emitter::{
    GENERATED_SOURCE_CONTRACT, GeneratedPlanRow, GeneratedRuleFamily, GeneratedRuleSpec,
    emit_rust_source_v2, execute_generated_parser_v2_with_options,
    execute_generated_parser_with_trace_v2_with_options,
};
use linkedspec_runtime::spec_loader::{SpecLoadOptions, SpecRequest, load_and_compile_spec};
use linkedspec_runtime::spec_parser::parse_spec_with_user_functions;
use linkedspec_runtime::{
    RUNTIME_SEMANTIC_OBSERVATION_CONTRACT, RuntimeDiagnosticOutputEvent,
    RuntimeDiagnosticOutputSink, RuntimeSemanticObservationEvent,
    RuntimeSemanticObservationEventKind, RuntimeSemanticObservationSink,
};
use serde_json::{Value, json};
use sha2::{Digest, Sha256};
use std::cell::RefCell;
use std::convert::Infallible;
use std::fmt::Write;
use std::fs;
use std::panic::{AssertUnwindSafe, catch_unwind};
use std::path::{Path, PathBuf};
use std::process::Command;
use std::rc::Rc;
use std::sync::Arc;
use std::time::{SystemTime, UNIX_EPOCH};

const CONTRACT: &str =
    include_str!("../../../capability_conformance/semantic_introspection_contract.json");
const SOURCE: &[u8] =
    include_bytes!("../../../capability_conformance/semantic_introspection/runtime.spec");
const INPUT: &[u8] =
    include_bytes!("../../../capability_conformance/semantic_introspection/runtime.input");
const SOURCE_IDENTITY: &str = "semantic-introspection/runtime.spec";
const INPUT_IDENTITY: &str =
    "input:sha256:a63d8014dba891345b30174df2b2a57efbb65b4f9f09b98f245d1b3192277ece";
const RESPONSE_DIGEST: &str = "36897041c6f71b95b577ce7b38f42d3649c6adffc6c37c069944a90f6eb65887";
const GENERATED_RULES: &[GeneratedRuleSpec] = &[GeneratedRuleSpec {
    label: "Top",
    family: GeneratedRuleFamily::RepAcode,
}];
const GENERATED_PLAN: &[GeneratedPlanRow] = &[GeneratedPlanRow {
    label: "Top",
    family: "rep_acode",
}];

fn source() -> &'static str {
    std::str::from_utf8(SOURCE).expect("canonical runtime source is UTF-8")
}

fn input() -> &'static str {
    std::str::from_utf8(INPUT).expect("canonical runtime input is UTF-8")
}

fn compiled() -> CompiledSpec {
    let parsed = parse_spec_with_user_functions(source()).expect("parse runtime fixture");
    validate(&parsed).expect("validate runtime fixture");
    compile(&parsed).expect("compile runtime fixture")
}

fn base_index() -> SemanticIndex {
    SemanticIndex::from_utf8(
        SOURCE,
        SemanticIndexOptions::new("runtime.spec", SemanticSourceDetail::Text),
    )
    .expect("construct runtime semantic index")
}

fn observing_options() -> (
    ExecutionOptions,
    Rc<RefCell<Vec<RuntimeSemanticObservationEvent>>>,
) {
    let events = Rc::new(RefCell::new(Vec::new()));
    let captured = Rc::clone(&events);
    let sink = RuntimeSemanticObservationSink::new(move |event| {
        captured.borrow_mut().push(event);
    });
    (
        ExecutionOptions::new().with_semantic_observation_sink(sink),
        events,
    )
}

fn observed<F>(execute: F) -> (Value, Vec<RuntimeSemanticObservationEvent>)
where
    F: FnOnce(&ExecutionOptions) -> Value,
{
    let (options, events) = observing_options();
    let result = execute(&options);
    let events = events.borrow().clone();
    (result, events)
}

fn expected_events() -> Vec<RuntimeSemanticObservationEvent> {
    vec![
        RuntimeSemanticObservationEvent {
            contract_id: RUNTIME_SEMANTIC_OBSERVATION_CONTRACT.to_string(),
            event_kind: RuntimeSemanticObservationEventKind::RegexSlotSelected,
            rule_label: "Top".to_string(),
            target_rule: Some("Top".to_string()),
            regex_index: Some(0),
            position: 1,
            input_identity: None,
            status: None,
        },
        RuntimeSemanticObservationEvent {
            contract_id: RUNTIME_SEMANTIC_OBSERVATION_CONTRACT.to_string(),
            event_kind: RuntimeSemanticObservationEventKind::RegexSlotSelected,
            rule_label: "Top".to_string(),
            target_rule: Some("Top".to_string()),
            regex_index: Some(1),
            position: 2,
            input_identity: None,
            status: None,
        },
        RuntimeSemanticObservationEvent {
            contract_id: RUNTIME_SEMANTIC_OBSERVATION_CONTRACT.to_string(),
            event_kind: RuntimeSemanticObservationEventKind::RuleResult,
            rule_label: "Top".to_string(),
            target_rule: None,
            regex_index: None,
            position: 2,
            input_identity: Some(INPUT_IDENTITY.to_string()),
            status: Some("succeeded".to_string()),
        },
    ]
}

fn runtime_query_case() -> Value {
    let contract: Value = serde_json::from_str(CONTRACT).expect("semantic contract parses");
    contract["query_cases"]
        .as_array()
        .expect("query cases")
        .iter()
        .find(|case| case["id"] == "runtime_events")
        .expect("runtime query case")
        .clone()
}

fn canonical_digest<T: serde::Serialize>(value: &T) -> String {
    let canonical = serde_json::to_value(value).expect("canonical value serializes");
    let bytes = serde_json::to_vec(&canonical).expect("canonical value encodes");
    let digest = Sha256::digest(bytes);
    let mut encoded = String::with_capacity(digest.len() * 2);
    for byte in digest {
        write!(&mut encoded, "{byte:02x}").expect("writing to String cannot fail");
    }
    encoded
}

#[test]
fn direct_loaded_reconstructed_generated_and_traced_routes_are_exact() {
    assert_eq!(input(), "ab\n");
    let compiled = compiled();
    let compiled_json = serde_json::to_string(&compiled).expect("serialize compiled fixture");
    let reconstructed: CompiledSpec =
        serde_json::from_str(&compiled_json).expect("reconstruct compiled fixture");
    let scratch = ScratchDirectory::new("loaded-route");
    let source_path = scratch.path().join("runtime.spec");
    fs::write(&source_path, SOURCE).expect("write loaded runtime fixture");
    let loaded = load_and_compile_spec(
        &SpecRequest::path(source_path.to_string_lossy().into_owned()),
        &SpecLoadOptions::new(scratch.path()),
    )
    .expect("load runtime fixture");

    let routes = vec![
        observed(|options| {
            Engine::new(compiled.clone())
                .execute_value(input(), options)
                .expect("direct observed execution")
        }),
        observed(|options| {
            loaded
                .into_engine()
                .execute_value(input(), options)
                .expect("loaded observed execution")
        }),
        observed(|options| {
            Engine::new(reconstructed)
                .execute_value(input(), options)
                .expect("reconstructed observed execution")
        }),
        observed(|options| {
            Engine::new(compiled.clone())
                .execute_generated_value_with_plan_and_options(GENERATED_RULES, input(), options)
                .expect("generated-plan observed execution")
        }),
        observed(|options| {
            Engine::new(compiled.clone())
                .execute_value_with_trace(input(), options, TraceConfig::disabled())
                .expect("direct traced observed execution")
        }),
        observed(|options| {
            Engine::new(compiled.clone())
                .execute_generated_with_plan_with_trace_roles_and_options(
                    GENERATED_RULES,
                    input(),
                    TraceConfig::disabled(),
                    SOURCE_IDENTITY,
                    options,
                )
                .expect("generated traced observed execution")
        }),
        observed(|options| {
            execute_generated_parser_v2_with_options(
                &compiled_json,
                GENERATED_PLAN,
                input(),
                SOURCE_IDENTITY,
                GENERATED_SOURCE_CONTRACT,
                options,
            )
            .expect("source-emitter direct observed execution")
        }),
        observed(|options| {
            execute_generated_parser_with_trace_v2_with_options(
                &compiled_json,
                GENERATED_PLAN,
                input(),
                TraceConfig::disabled(),
                SOURCE_IDENTITY,
                GENERATED_SOURCE_CONTRACT,
                options,
            )
            .expect("source-emitter traced observed execution")
        }),
    ];

    for (result, events) in routes {
        assert_eq!(result, json!(["A", "B"]));
        assert_eq!(events, expected_events());
    }
    assert_eq!(source(), std::str::from_utf8(SOURCE).unwrap());
}

#[test]
fn runtime_derivation_is_immutable_and_matches_the_twentieth_digest() {
    let base = base_index();
    let (_, mut events) = observed(|options| {
        Engine::new(compiled())
            .execute_value(input(), options)
            .expect("capture completed runtime observation")
    });
    let query_case = runtime_query_case();
    let request = query_case["request"].clone();
    let base_response = base.query_neutral(&request);
    assert!(!base.snapshot().has_execution);
    assert!(base_response.records.is_empty());

    let derived = base
        .with_execution_observation(&events)
        .expect("derive runtime semantic index");
    assert!(derived.snapshot().has_execution);
    let mut response = derived.query_neutral(&request);
    let typed_request: SemanticQuery =
        serde_json::from_value(request.clone()).expect("runtime request is typed");
    assert_eq!(response, derived.query(&typed_request));
    assert_eq!(
        response
            .records
            .iter()
            .map(|record| record.id.as_str())
            .collect::<Vec<_>>(),
        [
            "execution:0",
            "event:execution:0:0",
            "event:execution:0:1",
            "event:execution:0:2",
        ]
    );
    assert_eq!(
        canonical_digest(&response),
        RESPONSE_DIGEST,
        "runtime response:\n{}",
        serde_json::to_string_pretty(&response).expect("format runtime response")
    );

    events[0].position = 999;
    response.records[0].facts["status"] = json!("mutated");
    assert_eq!(
        canonical_digest(&derived.query_neutral(&request)),
        RESPONSE_DIGEST,
        "caller event/response mutation cannot alter the retained projection"
    );
    assert!(!base.snapshot().has_execution);
    assert!(base.query_neutral(&request).records.is_empty());
}

fn shape_kind_path(mut shape: &Value) -> String {
    let mut kinds = Vec::new();
    while !shape.is_null() {
        kinds.push(shape["kind"].as_str().expect("shape kind"));
        shape = &shape["element"];
    }
    kinds.join("/")
}

#[test]
fn static_rule_default_considers_every_action_branch() {
    let cases = [
        (
            "mixed choice",
            "|",
            r#""one""#,
            "7",
            "y",
            "7",
            "unknown",
            "",
        ),
        ("same choice", "|", "1", "7", "y", "7", "number", ""),
        (
            "string helper agrees",
            "|",
            r#""one""#,
            "match_text()",
            "y",
            r#""y""#,
            "string",
            "",
        ),
        (
            "string helper differs",
            "|",
            "match_text()",
            "7",
            "y",
            "7",
            "unknown",
            "",
        ),
        (
            "different nested actions",
            "|",
            r#"[["one"]]"#,
            "[[7]]",
            "y",
            "[[7]]",
            "unknown",
            "",
        ),
        (
            "same nested actions",
            "|",
            "[[1]]",
            "[[7]]",
            "y",
            "[[7]]",
            "array/array/number",
            "",
        ),
        (
            "mixed repetition",
            "OR{2}",
            r#""one""#,
            "7",
            "yy",
            "[7,7]",
            "array/unknown",
            "",
        ),
        (
            "same repetition",
            "OR{2}",
            "1",
            "7",
            "yy",
            "[7,7]",
            "array/number",
            "",
        ),
        (
            "known exit",
            "OR{2}",
            r#""one""#,
            "7",
            "yy",
            r#"["done"]"#,
            "array/string",
            r#" E { return(["done"]) }"#,
        ),
    ];
    let mut request = SemanticQuery::new(SemanticQueryOperation::Get);
    request.subjects.push("rule:Top".into());
    let mut actual_shapes = Vec::new();
    let mut expected_shapes = Vec::new();
    for (label, mode, first, second, input, value, expected_shape, exit) in cases {
        let source = format!(
            "Top::{mode}\n /x/ -> Top[0] {{ return({first}) }}\n /y/ -> Top[1] {{ return({second}) }}\n{exit}\n"
        );
        let parsed = parse_spec_with_user_functions(&source).expect("parse action shapes");
        validate(&parsed).expect("validate action shapes");
        let engine = Engine::new(compile(&parsed).expect("compile action shapes"));
        let result = engine
            .execute_value(input, &ExecutionOptions::new())
            .expect("execute action shapes");
        assert_eq!(
            result,
            serde_json::from_str::<Value>(value).expect("expected action value"),
            "{label} native result"
        );

        let index = SemanticIndex::from_utf8(
            source.as_bytes(),
            SemanticIndexOptions::new("action-shapes.spec", SemanticSourceDetail::None),
        )
        .expect("construct static action shape index");
        let response = index.query(&request);
        assert!(response.ok, "{label} static query");
        actual_shapes.push((
            label,
            shape_kind_path(&response.records[0].facts["value_shape"]),
        ));
        expected_shapes.push((label, expected_shape.to_string()));
    }
    assert_eq!(actual_shapes, expected_shapes);
}

#[test]
fn observed_result_shapes_consider_compatible_returns() {
    let repeated_action = "Top::OR{2}\n /x/ -> Top[0] { return(7) }\n";
    let repeat_with_exit = format!("{repeated_action} E {{ return([\"done\"]) }}\n");
    let single_action = "Top::|\n /x/ -> Top[0] { return(7) }\n";
    let single_with_exit = format!("{single_action} E {{ return([\"done\"]) }}\n");
    let shared_slot =
        "Top::|\n -> Child[0] { return(\"one\") }\n -> Child[0] { return(7) }\nChild:OR /a/\n";
    let agreeing_slot = shared_slot.replace(r#""one""#, "1");
    let cases = [
        (
            "action preempts E",
            include_str!("../../../capability_conformance/semantic_introspection/graph.spec"),
            "a",
            json!("first"),
            &["string"][..],
            "unknown",
        ),
        (
            "agreeing action and E",
            "Top::AND\n /a/ -> Top[0] { return(\"one\") }\n E { return(\"done\") }\n",
            "a",
            json!("one"),
            &["string"],
            "string",
        ),
        (
            "I preempts E",
            "Top::|\n I { return(true) }\n /x/ -> Top[0] { return(7) }\n E { return([\"done\"]) }\n",
            "x",
            json!(true),
            &[],
            "unknown",
        ),
        (
            "LE preempts E",
            "Top::OR{2}\n /x/ -> Top[0] { return(7) }\n LE { return(true) }\n E { return([\"done\"]) }\n",
            "xx",
            json!(true),
            &["number"],
            "unknown",
        ),
        (
            "repeat below minimum",
            repeated_action,
            "x",
            Value::Null,
            &["number"],
            "unknown",
        ),
        (
            "repeat below minimum with E",
            &repeat_with_exit,
            "x",
            Value::Null,
            &["number"],
            "unknown",
        ),
        (
            "complete repeat",
            repeated_action,
            "xx",
            json!([7, 7]),
            &["number", "number"],
            "array/number",
        ),
        (
            "complete repeat with E",
            &repeat_with_exit,
            "xx",
            json!(["done"]),
            &["number", "number"],
            "array/string",
        ),
        (
            "choice miss",
            single_action,
            "z",
            Value::Null,
            &[],
            "unknown",
        ),
        (
            "choice miss with E",
            &single_with_exit,
            "z",
            json!(["done"]),
            &[],
            "array/string",
        ),
        (
            "disagreeing shared slot",
            shared_slot,
            "a",
            json!("one"),
            &["unknown"],
            "unknown",
        ),
        (
            "agreeing shared slot",
            &agreeing_slot,
            "a",
            json!(1),
            &["number"],
            "number",
        ),
        (
            "blind action preempts E",
            "Top::AND\n => Child { return(7) }\n E { return([\"done\"]) }\nChild:\n I { return(\"sub\") }\n",
            "x",
            json!(7),
            &[],
            "unknown",
        ),
    ];
    let request = runtime_query_case()["request"].clone();
    let mut actual_shapes = Vec::new();
    let mut expected_shapes = Vec::new();
    for (label, source, input, value, slot_shapes, final_shape) in cases {
        let parsed = parse_spec_with_user_functions(source).expect("parse observed shapes");
        validate(&parsed).expect("validate observed shapes");
        let engine = Engine::new(compile(&parsed).expect("compile observed shapes"));
        let (actual, events) = observed(|options| {
            engine
                .execute_value(input, options)
                .expect("execute observed shapes")
        });
        assert_eq!(actual, value, "{label} native result");
        let base = SemanticIndex::from_utf8(
            source.as_bytes(),
            SemanticIndexOptions::new("observed-shapes.spec", SemanticSourceDetail::Text),
        )
        .expect("construct static index");
        let response = base
            .with_execution_observation(&events)
            .expect("derive observed index")
            .query_neutral(&request);
        assert!(response.ok, "{label} observed query");
        assert_eq!(
            response.records.len(),
            slot_shapes.len() + 2,
            "{label} records"
        );

        let shapes = response.records.iter().map(|record| {
            let key = if record.kind == "execution" {
                "result_shape"
            } else {
                "value_shape"
            };
            shape_kind_path(&record.facts[key])
        });
        let expected = [final_shape]
            .into_iter()
            .chain(slot_shapes.iter().copied())
            .chain([final_shape])
            .map(str::to_owned);
        actual_shapes.push((label, shapes.collect::<Vec<_>>()));
        expected_shapes.push((label, expected.collect::<Vec<_>>()));
    }
    assert_eq!(actual_shapes, expected_shapes);
}

#[test]
fn filtered_matchers_preserve_static_and_observed_compiled_positions() {
    let mut slot_query = SemanticQuery::new(SemanticQueryOperation::List);
    slot_query.record_kinds.push("regex_slot".into());
    slot_query.source.detail = SemanticSourceDetail::Text;
    let mut edge_query = SemanticQuery::new(SemanticQueryOperation::Relations);
    edge_query.subjects.push("edge:rule:Top:0".into());
    edge_query.budget.max_depth = 1;
    let mut event_query = SemanticQuery::new(SemanticQueryOperation::Get);
    event_query.subjects.push("event:execution:0:0".into());
    event_query.source.detail = SemanticSourceDetail::Text;
    let mut evidence_query = edge_query.clone();
    evidence_query.subjects = vec!["execution:0".into()];

    for (compiled_index, input, published_slot) in [
        (0, "x", None),
        (1, "y", Some("regex:rule:Child:0")),
        (2, "z", Some("regex:rule:Child:1")),
    ] {
        let source = format!(
            "Top::|\n -> Child[{compiled_index}] {{ return(7) }}\n\
             Child:OR\n /x/ -> Other[0] {{ return(5) }}\n /y/\n /z/\nOther:OR /a/\n"
        );
        let parsed = parse_spec_with_user_functions(&source).expect("parse filtered matcher case");
        validate(&parsed).expect("validate filtered matcher case");
        let compiled = compile(&parsed).expect("compile filtered matcher case");
        assert_eq!(
            compiled.find("Child").unwrap().regex_patterns,
            ["x", "y", "z"]
        );
        let engine = Engine::new(compiled);
        let (result, mut events) = observed(|options| {
            engine
                .execute_value(input, options)
                .expect("execute indexed edge")
        });
        assert_eq!(result, json!(7));
        assert_eq!(events.len(), 2);
        assert_eq!(events[0].target_rule.as_deref(), Some("Child"));
        assert_eq!(events[0].regex_index, Some(compiled_index));

        let index = SemanticIndex::from_utf8(
            source.as_bytes(),
            SemanticIndexOptions::new("filtered-matcher.spec", SemanticSourceDetail::Text),
        )
        .expect("a filtered matcher must not prevent static index construction");
        let slots = index.query(&slot_query);
        assert!(slots.ok);
        let child_slots = slots
            .records
            .iter()
            .filter(|row| row.owner_id.as_deref() == Some("rule:Child"));
        let child_slots = child_slots
            .map(|row| (row.id.as_str(), row.order, row.facts["pattern"].as_str()))
            .collect::<Vec<_>>();
        assert_eq!(
            child_slots,
            [
                ("regex:rule:Child:0", 0, Some("y")),
                ("regex:rule:Child:1", 1, Some("z")),
            ]
        );

        let relations = index.query(&edge_query);
        assert!(relations.ok);
        assert!(
            relations
                .relations
                .iter()
                .any(|row| { row.kind == "dispatches_to" && row.to_id == "rule:Child" })
        );
        let selections = relations
            .relations
            .iter()
            .filter(|row| row.kind == "selects_regex");
        assert_eq!(
            selections.map(|row| row.to_id.as_str()).collect::<Vec<_>>(),
            published_slot.into_iter().collect::<Vec<_>>()
        );

        if let Some(slot_id) = published_slot {
            let observed = index
                .with_execution_observation(&events)
                .expect("derive retained slot");
            let response = observed.query(&event_query);
            assert!(response.ok);
            let event = &response.records[0];
            assert_eq!(event.facts["value_shape"]["kind"], "number");
            let excerpt = event
                .source
                .as_ref()
                .and_then(|source| source.excerpt.as_deref());
            assert_eq!(excerpt, Some(format!("/{input}/").as_str()));
            let evidence = observed.query(&evidence_query);
            assert!(evidence.ok);
            assert!(
                evidence
                    .relations
                    .iter()
                    .any(|row| row.kind == "observed_as"
                        && row.to_id == "event:execution:0:0"
                        && row.evidence_ids == [slot_id])
            );

            events[0].regex_index = Some(compiled_index - 1);
        }
        let error = index
            .with_execution_observation(&events)
            .expect_err("reject hidden or wrong compiled matcher");
        assert_eq!(error.code, "semantic_index_invalid_observation");
    }
}

#[test]
fn direct_edge_observations_require_the_exact_compiled_matcher() {
    let mut edge_query = SemanticQuery::new(SemanticQueryOperation::Relations);
    edge_query.subjects = vec!["edge:rule:Top:0".into()];
    edge_query.budget.max_depth = 1;
    let mut edge_record_query = SemanticQuery::new(SemanticQueryOperation::Get);
    edge_record_query.subjects.clone_from(&edge_query.subjects);
    let mut events_query = SemanticQuery::new(SemanticQueryOperation::List);
    events_query.record_kinds = vec!["event".into()];
    events_query.source.detail = SemanticSourceDetail::Text;

    for (edges, input, result, slot_shape) in [
        (" /x/ -> Child { return(7) }", "x", json!(7), Some("number")),
        (" -> Child { return(7) }", "x", json!(7), Some("number")),
        (" -> Child { return(7) }", "y", Value::Null, None),
        (
            " -> Child { return(\"first\") }\n -> Child[0] { return(7) }",
            "x",
            json!("first"),
            Some("unknown"),
        ),
    ] {
        let source = format!("Top::|\n{edges}\nChild:OR\n /x/\n /y/\nOther:OR /a/\n");
        let parsed = parse_spec_with_user_functions(&source).expect("parse direct edge");
        validate(&parsed).expect("validate direct edge");
        let engine = Engine::new(compile(&parsed).expect("compile direct edge"));
        let (actual, events) = observed(|options| {
            engine
                .execute_value(input, options)
                .expect("execute direct edge")
        });
        assert_eq!(actual, result);
        assert_eq!(events.len(), if slot_shape.is_some() { 2 } else { 1 });

        let base = SemanticIndex::from_utf8(
            source.as_bytes(),
            SemanticIndexOptions::new("direct-observation.spec", SemanticSourceDetail::Text),
        )
        .expect("construct direct edge index");
        let edge = base.query(&edge_query);
        assert!(edge.ok);
        assert_eq!(edge.relations.len(), 1);
        assert_eq!(edge.relations[0].kind, "dispatches_to");
        assert_eq!(edge.relations[0].to_id, "rule:Child");
        let edge_record = base.query(&edge_record_query);
        assert!(edge_record.ok);
        assert_eq!(edge_record.records[0].facts["source_form"], "direct");

        if let Some(slot_shape) = slot_shape {
            assert_eq!(events[0].rule_label, "Top");
            assert_eq!(events[0].target_rule.as_deref(), Some("Child"));
            assert_eq!(events[0].regex_index, Some(0));
            let observed = base
                .with_execution_observation(&events)
                .expect("derive direct observation");
            let response = observed.query(&events_query);
            assert!(response.ok);
            assert_eq!(response.records[0].facts["value_shape"]["kind"], slot_shape);
            let selected = response.records[0].source.as_ref().expect("target source");
            assert_eq!(selected.excerpt.as_deref(), Some("/x/"));

            for (owner, target, index) in [
                ("Top", "Child", 1),
                ("Top", "Other", 0),
                ("Other", "Child", 0),
            ] {
                let mut wrong = events.clone();
                wrong[0].rule_label = owner.into();
                wrong[0].target_rule = Some(target.into());
                wrong[0].regex_index = Some(index);
                let error = base
                    .with_execution_observation(&wrong)
                    .expect_err("reject unrelated slot selection");
                assert_eq!(error.code, "semantic_index_invalid_observation");
            }
        } else {
            let derived = base
                .with_execution_observation(&events)
                .expect("derive completed miss");
            let response = derived.query(&events_query);
            assert!(response.ok);
            assert_eq!(response.records.len(), 1);
            assert_eq!(response.records[0].facts["event_kind"], "rule_result");
        }
    }
}

#[test]
fn structural_observations_follow_native_slots_and_ordered_completion() {
    let ordered = "Top::AND\n /a/\n /b/\n E { return(\"done\") }\n";
    let repeated = ordered.replace("Top::AND", "Top::AND{2}");
    let choice = ordered.replace("Top::AND", "Top::|");
    let sparse_action = "Top::AND\n /a/\n /b/\n -> Top[1] { return(7) }\n";
    let indexed_entry = "Top::|\n -> Child[1] { return(call(Child)) }\nChild:OR\n /a/\n /b/\n -> Child[0] { return(\"edge\") }\n E { return(\"exit\") }\n";
    let mut request = SemanticQuery::new(SemanticQueryOperation::List);
    request.record_kinds = vec!["execution".into(), "event".into()];
    request.source.detail = SemanticSourceDetail::Text;
    let a = ("/a/", "unknown");
    let b = ("/b/", "unknown");
    let mut actual = Vec::new();
    let mut expected = Vec::new();
    for (source, input, value, slots, final_shape) in [
        (ordered, "ab", json!("done"), &[a, b][..], "string"),
        (ordered, "a", Value::Null, &[a], "unknown"),
        (ordered, "z", Value::Null, &[], "unknown"),
        (
            repeated.as_str(),
            "abab",
            json!("done"),
            &[a, b, a, b],
            "string",
        ),
        (&repeated, "aba", Value::Null, &[a, b, a], "unknown"),
        (&choice, "b", json!("done"), &[b], "string"),
        (&choice, "z", json!("done"), &[], "string"),
        (
            sparse_action,
            "ab",
            json!(7),
            &[a, ("/b/", "number")],
            "number",
        ),
        (indexed_entry, "bb", json!("exit"), &[b, b], "unknown"),
    ] {
        let parsed = parse_spec_with_user_functions(source).expect("parse structural slots");
        validate(&parsed).expect("validate structural slots");
        let engine = Engine::new(compile(&parsed).expect("compile structural slots"));
        let (result, events) = observed(|options| {
            engine
                .execute_value(input, options)
                .expect("execute structural slots")
        });
        assert_eq!(result, value, "native result on {input:?} in {source}");
        assert_eq!(events.len(), slots.len() + 1);
        let base = SemanticIndex::from_utf8(
            source.as_bytes(),
            SemanticIndexOptions::new("structural-observation.spec", SemanticSourceDetail::Text),
        )
        .expect("construct structural index");
        let derived = base.with_execution_observation(&events);
        actual.push(
            derived
                .map(|index| {
                    let response = index.query(&request);
                    assert!(response.ok);
                    assert_eq!(response.records.len(), slots.len() + 2);
                    let records = &response.records;
                    let shapes = records[1..records.len() - 1]
                        .iter()
                        .map(|record| {
                            (
                                record.source.as_ref().unwrap().excerpt.clone().unwrap(),
                                shape_kind_path(&record.facts["value_shape"]),
                            )
                        })
                        .collect::<Vec<_>>();
                    let execution_shape = shape_kind_path(&records[0].facts["result_shape"]);
                    let result_shape =
                        shape_kind_path(&records.last().unwrap().facts["value_shape"]);
                    (shapes, execution_shape, result_shape)
                })
                .map_err(|error| error.message),
        );
        let slot_shapes = slots
            .iter()
            .map(|(source, shape)| (source.to_string(), shape.to_string()))
            .collect();
        expected.push(Ok((
            slot_shapes,
            final_shape.to_string(),
            final_shape.to_string(),
        )));
    }
    assert_eq!(actual, expected);

    let inactive = "Top::|\n /a/\n /b/\n -> Top[0] { return(7) }\n";
    let parsed = parse_spec_with_user_functions(inactive).expect("parse inactive declaration");
    validate(&parsed).expect("validate inactive declaration");
    let engine = Engine::new(compile(&parsed).expect("compile inactive declaration"));
    let (result, mut events) = observed(|options| {
        engine
            .execute_value("a", options)
            .expect("execute active choice")
    });
    assert_eq!(result, json!(7));
    events[0].regex_index = Some(1);
    let index = SemanticIndex::from_utf8(
        inactive.as_bytes(),
        SemanticIndexOptions::new("inactive-observation.spec", SemanticSourceDetail::Text),
    )
    .expect("construct inactive declaration index");
    let error = index
        .with_execution_observation(&events)
        .expect_err("reject inactive structural declaration");
    assert_eq!(error.code, "semantic_index_invalid_observation");
}

#[test]
fn grouped_regex_declarations_keep_distinct_source_ranges() {
    let mut slot_query = SemanticQuery::new(SemanticQueryOperation::List);
    slot_query.record_kinds = vec!["regex_slot".into()];
    slot_query.source.detail = SemanticSourceDetail::Text;
    let mut event_query = SemanticQuery::new(SemanticQueryOperation::Get);
    event_query.subjects = vec!["event:execution:0:0".into()];
    event_query.source.detail = SemanticSourceDetail::Text;

    let mut actual = Vec::new();
    let mut expected = Vec::new();
    for (child, input, compiled_slot, excerpts, newline) in [
        ("Child:OR /a/ /b/", "b", 1, ["/a/", "/b/"], "\n"),
        ("Child:OR\n /x/ /x/", "x", 1, ["/x/", "/x/"], "\n"),
        (
            "Child:OR /é/ second = /β/",
            "β",
            1,
            ["/é/", "second = /β/"],
            "\r\n",
        ),
        (
            "Child:OR /a/ I { set(decoy, \"/b/\") } /b/",
            "b",
            1,
            ["/a/", "/b/"],
            "\n",
        ),
        (
            "Child:OR /a/ /x/ -> Other[0] { return(5) } /b/",
            "b",
            2,
            ["/a/", "/b/"],
            "\n",
        ),
        (
            "fn ignored(value) { return(\"雪\") }\n\nChild:OR\n I {\n  set(decoy, \"/b/\")\n } /a//b/",
            "b",
            1,
            ["/a/", "/b/"],
            "\n",
        ),
    ] {
        let source =
            format!("Top::|\n -> Child[{compiled_slot}] {{ return(7) }}\n{child}\nOther:OR /q/\n")
                .replace('\n', newline);
        let parsed = parse_spec_with_user_functions(&source).expect("parse grouped declarations");
        validate(&parsed).expect("validate grouped declarations");
        let engine = Engine::new(compile(&parsed).expect("compile grouped declarations"));
        let (value, events) = observed(|options| {
            engine
                .execute_value(input, options)
                .expect("execute grouped selector")
        });
        assert_eq!(value, json!(7), "{child}");
        assert_eq!(events[0].regex_index, Some(compiled_slot));
        let base = SemanticIndex::from_utf8(
            source.as_bytes(),
            SemanticIndexOptions::new("grouped-matcher.spec", SemanticSourceDetail::Text),
        )
        .expect("construct grouped regex index");
        let slots = base.query(&slot_query);
        assert!(slots.ok);
        let ranges = slots
            .records
            .iter()
            .filter(|row| row.owner_id.as_deref() == Some("rule:Child"))
            .map(|row| {
                let source = row.source.as_ref().expect("grouped source");
                (
                    row.id.clone(),
                    source.excerpt.clone().unwrap(),
                    source.span.clone().unwrap(),
                )
            })
            .collect::<Vec<_>>();
        let derived = base
            .with_execution_observation(&events)
            .map(|index| {
                let response = index.query(&event_query);
                assert!(response.ok);
                response.records[0].source.clone().unwrap().span.unwrap()
            })
            .map_err(|error| error.code);
        actual.push((ranges, derived));

        let starts = [
            source.find(excerpts[0]).unwrap(),
            source.rfind(excerpts[1]).unwrap(),
        ];
        let expected_spans = [0, 1].map(|index| {
            let start = starts[index];
            let end = start + excerpts[index].len();
            base.source_span_for_bytes(start, end)
                .expect("exact authored token range")
        });
        expected.push((
            [0, 1]
                .map(|index| {
                    (
                        format!("regex:rule:Child:{index}"),
                        excerpts[index].to_string(),
                        expected_spans[index].clone(),
                    )
                })
                .to_vec(),
            Ok(expected_spans[1].clone()),
        ));
    }
    assert_eq!(actual, expected);
}

#[test]
fn named_selectors_use_typed_resolved_slots_in_static_and_observed_queries() {
    let mut edge_query = SemanticQuery::new(SemanticQueryOperation::Get);
    edge_query.source.detail = SemanticSourceDetail::Text;
    let mut relation_query = SemanticQuery::new(SemanticQueryOperation::Relations);
    relation_query.relation_kinds = vec!["selects_regex".into()];
    relation_query.budget.max_depth = 1;
    let mut event_query = SemanticQuery::new(SemanticQueryOperation::Get);
    event_query.subjects = vec!["event:execution:0:0".into()];
    event_query.source.detail = SemanticSourceDetail::Text;

    let mut actual = Vec::new();
    let mut expected = Vec::new();
    for (source, target, resolved, edge_order, excerpt) in [
        (
            "Top::|\n -> Child[second] { return(7) }\nChild:OR\n /x/\n second = /y/\n",
            "Child",
            1,
            0,
            "second = /y/",
        ),
        (
            "Top::|\n -> Child[second] { return(7) }\nChild:OR\n second = /y/\n /x/\n",
            "Child",
            0,
            0,
            "second = /y/",
        ),
        (
            "Top::|\n -> Child[0] { return(7) }\nChild:OR\n second = /y/\n /x/\n",
            "Child",
            0,
            0,
            "second = /y/",
        ),
        (
            "Top::|\n -> Child[second] { return(7) }\nChild:OR /x/ second=/y/\n",
            "Child",
            1,
            0,
            "second=/y/",
        ),
        (
            "Top::|\n -> ChildLong | Child[second] { return(7) }\nChildLong:OR /a/ second=/b/\nChild:OR /x/ second=/y/\n",
            "Child",
            1,
            1,
            "second=/y/",
        ),
        (
            "Top::|\n second=/y/ -> Top[second] { return(7) }\n",
            "Top",
            0,
            0,
            "second=/y/ -> Top[second] { return(7) }",
        ),
    ] {
        let parsed = parse_spec_with_user_functions(source).expect("parse named selectors");
        validate(&parsed).expect("validate named selectors");
        let compiled = compile(&parsed).expect("compile named selectors");
        assert_eq!(
            compiled.find("Top").unwrap().acode_dispatch[edge_order].child_regex_idx,
            resolved
        );
        let engine = Engine::new(compiled);
        let (value, events) = observed(|options| {
            engine
                .execute_value("y", options)
                .expect("execute named selector")
        });
        assert_eq!(value, json!(7));
        assert_eq!(events[0].target_rule.as_deref(), Some(target));
        assert_eq!(events[0].regex_index, Some(resolved));

        let base = SemanticIndex::from_utf8(
            source.as_bytes(),
            SemanticIndexOptions::new("named-selector.spec", SemanticSourceDetail::Text),
        )
        .expect("construct named selector index");
        edge_query.subjects = vec![format!("edge:rule:Top:{edge_order}")];
        relation_query.subjects.clone_from(&edge_query.subjects);
        let edge = base.query(&edge_query);
        assert!(edge.ok);
        let edge_record = &edge.records[0];
        let edge_excerpt = edge_record
            .source
            .as_ref()
            .unwrap()
            .excerpt
            .as_deref()
            .unwrap();
        assert!(edge_excerpt.contains(if source.contains("[0]") {
            "[0]"
        } else {
            "[second]"
        }));
        let relations = base.query(&relation_query);
        assert!(relations.ok);
        let derived = base
            .with_execution_observation(&events)
            .map(|index| {
                let response = index.query(&event_query);
                assert!(response.ok);
                response.records[0]
                    .source
                    .as_ref()
                    .unwrap()
                    .excerpt
                    .clone()
                    .unwrap()
            })
            .map_err(|error| error.code);
        actual.push((
            edge_record.facts["source_form"].clone(),
            relations
                .relations
                .into_iter()
                .map(|relation| relation.to_id)
                .collect::<Vec<_>>(),
            derived,
        ));
        expected.push((
            json!("indexed"),
            vec![format!("regex:rule:{target}:{resolved}")],
            Ok(excerpt.to_string()),
        ));
    }
    assert_eq!(actual, expected);
}

#[test]
fn failed_execution_never_claims_a_completed_rule_result() {
    let (options, events) = observing_options();
    let options = options.with_entry_rule("Missing");
    Engine::new(compiled())
        .execute_value(input(), &options)
        .expect_err("unknown entry selection must fail");
    let events = events.borrow();
    assert!(events.is_empty());
    assert!(
        events
            .iter()
            .all(|event| event.event_kind != RuntimeSemanticObservationEventKind::RuleResult)
    );

    let failing_source = "Top::\n /a/\n LE { exit_now(17) }\n";
    let parsed = parse_spec_with_user_functions(failing_source).expect("parse failing fixture");
    validate(&parsed).expect("validate failing fixture");
    let (options, events) = observing_options();
    Engine::new(compile(&parsed).expect("compile failing fixture"))
        .execute_value("a", &options)
        .expect_err("post-match lifecycle failure must fail the invocation");
    let events = events.borrow();
    assert_eq!(events.len(), 1, "the accepted slot remains observable");
    assert_eq!(
        events[0].event_kind,
        RuntimeSemanticObservationEventKind::RegexSlotSelected
    );
    assert!(
        events
            .iter()
            .all(|event| event.event_kind != RuntimeSemanticObservationEventKind::RuleResult),
        "a post-match failure cannot claim completed execution"
    );
}

#[test]
fn malformed_observations_fail_with_the_stable_typed_error() {
    let base = base_index();
    let valid = expected_events();
    let mut bad_contract = valid.clone();
    bad_contract[0].contract_id = "future-contract".to_string();
    let mut foreign_slot = valid.clone();
    foreign_slot[0].target_rule = Some("Missing".to_string());
    let mut non_entry_result = valid.clone();
    non_entry_result[2].rule_label = "Missing".to_string();
    let mut premature_result = valid.clone();
    premature_result.swap(1, 2);

    for observation in [
        Vec::new(),
        valid[..2].to_vec(),
        bad_contract,
        foreign_slot,
        non_entry_result,
        premature_result,
    ] {
        let error = base
            .with_execution_observation(&observation)
            .expect_err("malformed observation must fail");
        assert_eq!(error.stage, "execution_observation");
        assert_eq!(error.code, "semantic_index_invalid_observation");
    }

    let derived = base
        .with_execution_observation(&valid)
        .expect("valid observation derives once");
    let error = derived
        .with_execution_observation(&valid)
        .expect_err("already-derived snapshot cannot derive again");
    assert_eq!(error.code, "semantic_index_invalid_observation");
}

#[derive(Debug, PartialEq, Eq)]
struct ObserverFailure(&'static str);

#[test]
fn observer_panics_preserve_exact_identity_at_slot_and_result_delivery() {
    for generated in [false, true] {
        for failure_kind in [
            RuntimeSemanticObservationEventKind::RegexSlotSelected,
            RuntimeSemanticObservationEventKind::RuleResult,
        ] {
            let failure = Arc::new(ObserverFailure(match (generated, failure_kind) {
                (false, RuntimeSemanticObservationEventKind::RegexSlotSelected) => "direct-slot",
                (false, RuntimeSemanticObservationEventKind::RuleResult) => "direct-result",
                (true, RuntimeSemanticObservationEventKind::RegexSlotSelected) => "generated-slot",
                (true, RuntimeSemanticObservationEventKind::RuleResult) => "generated-result",
            }));
            let raised = Arc::clone(&failure);
            let sink = RuntimeSemanticObservationSink::new(move |event| {
                if event.event_kind == failure_kind {
                    std::panic::panic_any(Arc::clone(&raised));
                }
            });
            let options = ExecutionOptions::new().with_semantic_observation_sink(sink);
            let engine = Engine::new(compiled());
            let caught = catch_unwind(AssertUnwindSafe(|| {
                if generated {
                    engine.execute_generated_value_with_plan_and_options(
                        GENERATED_RULES,
                        input(),
                        &options,
                    )
                } else {
                    engine.execute_value(input(), &options)
                }
            }))
            .expect_err("observer panic must unwind synchronously");
            let caught = caught
                .downcast::<Arc<ObserverFailure>>()
                .expect("observer panic payload type is preserved");
            assert!(Arc::ptr_eq(&caught, &failure));
        }
    }
}

#[test]
fn trace_diagnostics_unicode_positions_and_quiet_execution_are_independent() {
    let engine = Engine::new(compiled());
    let quiet = engine
        .execute_value(input(), &ExecutionOptions::new())
        .expect("quiet direct execution");
    let quiet_trace = unique_temp_path("quiet-trace", "log");
    let observed_trace = unique_temp_path("observed-trace", "log");
    let traced_quiet = engine
        .execute_value_with_trace(
            input(),
            &ExecutionOptions::new(),
            trace_config(&quiet_trace),
        )
        .expect("quiet traced execution");
    let (traced_observed, events) = observed(|options| {
        engine
            .execute_value_with_trace(input(), options, trace_config(&observed_trace))
            .expect("observed traced execution")
    });
    assert_eq!(quiet, traced_quiet);
    assert_eq!(quiet, traced_observed);
    assert_eq!(events, expected_events());
    assert_eq!(
        normalize_trace(&fs::read_to_string(&quiet_trace).expect("read quiet trace")),
        normalize_trace(&fs::read_to_string(&observed_trace).expect("read observed trace"))
    );
    fs::remove_file(&quiet_trace).expect("remove quiet trace");
    fs::remove_file(&observed_trace).expect("remove observed trace");

    let diagnostic_contract: Value = serde_json::from_str(include_str!(
        "../../../capability_conformance/diagnostic_output_contract.json"
    ))
    .expect("diagnostic contract parses");
    let diagnostic_source = diagnostic_contract["programs"]
        .as_array()
        .expect("diagnostic programs")
        .iter()
        .find(|program| program["id"] == "ordered_unicode")
        .expect("ordered Unicode diagnostic program")["spec_source"]
        .as_str()
        .expect("diagnostic source");
    let diagnostic_engine = Engine::new({
        let parsed =
            parse_spec_with_user_functions(diagnostic_source).expect("parse diagnostic fixture");
        validate(&parsed).expect("validate diagnostic fixture");
        compile(&parsed).expect("compile diagnostic fixture")
    });
    let (quiet_sink, quiet_diagnostics) = diagnostic_sink();
    let quiet_diagnostic_result = diagnostic_engine
        .execute_value_with_diagnostic_output("x", &ExecutionOptions::new(), Some(&quiet_sink))
        .expect("quiet semantic diagnostic execution");
    let (observed_sink, observed_diagnostics) = diagnostic_sink();
    let (options, semantic_events) = observing_options();
    let observed_diagnostic_result = diagnostic_engine
        .execute_value_with_diagnostic_output("x", &options, Some(&observed_sink))
        .expect("observed semantic diagnostic execution");
    assert_eq!(observed_diagnostic_result, quiet_diagnostic_result);
    assert_eq!(*observed_diagnostics.borrow(), *quiet_diagnostics.borrow());
    assert!(!semantic_events.borrow().is_empty());

    let unicode_source = "Top::\n /é/\n E { return(\"ok\") }\n";
    let parsed = parse_spec_with_user_functions(unicode_source).expect("parse Unicode fixture");
    validate(&parsed).expect("validate Unicode fixture");
    let (unicode_result, unicode_events) = observed(|options| {
        Engine::new(compile(&parsed).expect("compile Unicode fixture"))
            .execute_value("é", options)
            .expect("execute Unicode fixture")
    });
    assert_eq!(unicode_result, json!("ok"));
    assert_eq!(unicode_events[0].position, 1);
    assert_eq!(unicode_events[1].position, 1);
    assert_eq!(
        unicode_events[1].input_identity.as_deref(),
        Some("input:sha256:4a99557e4033c3539de2eb65472017cad5f9557f7a0625a09f1c3f6e2ba69c4c")
    );
}

#[test]
fn emitted_generated_module_compiles_and_delivers_options_to_both_routes() {
    let mut generated =
        emit_rust_source_v2(&compiled(), SOURCE_IDENTITY).expect("emit runtime fixture source");
    generated.push_str(
        r#"
#[cfg(test)]
mod semantic_observation_options {
    use super::*;
    use linkedspec_runtime::{
        RuntimeSemanticObservationEventKind, RuntimeSemanticObservationSink,
    };
    use std::cell::RefCell;
    use std::rc::Rc;

    fn observed<F>(execute: F)
    where
        F: FnOnce(&ExecutionOptions) -> serde_json::Value,
    {
        let events = Rc::new(RefCell::new(Vec::new()));
        let captured = Rc::clone(&events);
        let options = ExecutionOptions::new().with_semantic_observation_sink(
            RuntimeSemanticObservationSink::new(move |event| {
                captured.borrow_mut().push(event);
            }),
        );
        assert_eq!(execute(&options), serde_json::json!(["A", "B"]));
        let events = events.borrow();
        assert_eq!(events.len(), 3);
        assert_eq!(events[0].event_kind, RuntimeSemanticObservationEventKind::RegexSlotSelected);
        assert_eq!(events[0].position, 1);
        assert_eq!(events[1].position, 2);
        assert_eq!(events[2].event_kind, RuntimeSemanticObservationEventKind::RuleResult);
        assert_eq!(events[2].position, 2);
    }

    #[test]
    fn direct_and_traced_generated_entrypoints_deliver_typed_events() {
        observed(|options| execute_with_options("ab\n", options).unwrap());
        observed(|options| {
            execute_with_trace_and_options("ab\n", TraceConfig::disabled(), options).unwrap()
        });
    }
}
"#,
    );
    run_generated_crate("linkedspec-semantic-observation-generated", generated);
}

fn diagnostic_sink() -> (
    RuntimeDiagnosticOutputSink,
    Rc<RefCell<Vec<RuntimeDiagnosticOutputEvent>>>,
) {
    let events = Rc::new(RefCell::new(Vec::new()));
    let captured = Rc::clone(&events);
    let sink = RuntimeDiagnosticOutputSink::new(move |event| {
        captured.borrow_mut().push(event);
        Ok::<(), Infallible>(())
    });
    (sink, events)
}

fn trace_config(path: &Path) -> TraceConfig {
    TraceConfig::enabled(TraceLevel::DEBUG)
        .with_trace_file(path)
        .with_reset_file(true)
}

fn normalize_trace(trace: &str) -> String {
    trace
        .lines()
        .map(|line| line.split_once(']').map_or(line, |(_, rest)| rest))
        .collect::<Vec<_>>()
        .join("\n")
}

fn unique_temp_path(label: &str, extension: &str) -> PathBuf {
    let nanos = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .expect("system time after Unix epoch")
        .as_nanos();
    std::env::temp_dir().join(format!(
        "linkedspec-{label}-{}-{nanos}.{extension}",
        std::process::id()
    ))
}

struct ScratchDirectory {
    path: PathBuf,
}

impl ScratchDirectory {
    fn new(label: &str) -> Self {
        let path = unique_temp_path(label, "dir");
        fs::create_dir_all(&path).expect("create scratch directory");
        Self { path }
    }

    fn path(&self) -> &Path {
        &self.path
    }
}

impl Drop for ScratchDirectory {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.path);
    }
}

fn run_generated_crate(package: &str, source: String) {
    let project = ScratchDirectory::new(package);
    fs::create_dir_all(project.path().join("src")).expect("create generated crate source dir");
    let runtime_manifest = Path::new(env!("CARGO_MANIFEST_DIR"));
    fs::write(
        project.path().join("Cargo.toml"),
        format!(
            r#"[package]
name = "{package}"
version = "0.0.0"
edition = "2024"

[dependencies]
linkedspec-runtime = {{ path = "{}" }}
serde_json = "1"
"#,
            runtime_manifest.display()
        ),
    )
    .expect("write generated smoke manifest");
    fs::write(project.path().join("src/lib.rs"), source).expect("write generated smoke source");
    let output = Command::new("cargo")
        .arg("test")
        .arg("--offline")
        .arg("--quiet")
        .env("CARGO_TARGET_DIR", project.path().join("target"))
        .current_dir(project.path())
        .output()
        .expect("run generated smoke test");
    assert!(
        output.status.success(),
        "generated smoke failed\nstatus: {}\nstdout:\n{}\nstderr:\n{}",
        output.status,
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
}
