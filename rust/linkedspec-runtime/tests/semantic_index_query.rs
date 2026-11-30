use linkedspec_runtime::semantic_index::{
    SemanticIndex, SemanticIndexOptions, SemanticQuery, SemanticQueryOperation,
    SemanticSnapshotState, SemanticSourceDetail,
};
use serde_json::{Value, json};
use sha2::{Digest, Sha256};
use std::fmt::Write;

const CONTRACT: &str =
    include_str!("../../../capability_conformance/semantic_introspection_contract.json");
const GRAPH: &[u8] =
    include_bytes!("../../../capability_conformance/semantic_introspection/graph.spec");
const CALLS: &[u8] =
    include_bytes!("../../../capability_conformance/semantic_introspection/calls_and_staging.spec");
const FAILED: &[u8] =
    include_bytes!("../../../capability_conformance/semantic_introspection/failed.spec");
const PRIVACY: &[u8] =
    include_bytes!("../../../capability_conformance/semantic_introspection/privacy.spec");

fn index(source: &[u8], logical_name: &str, ceiling: SemanticSourceDetail) -> SemanticIndex {
    SemanticIndex::from_utf8(source, SemanticIndexOptions::new(logical_name, ceiling))
        .expect("semantic fixture constructs")
}

fn index_for(snapshot: &str) -> SemanticIndex {
    match snapshot {
        "graph" => index(GRAPH, "graph.spec", SemanticSourceDetail::Text),
        "calls" => index(CALLS, "calls_and_staging.spec", SemanticSourceDetail::Text),
        "failed" => index(FAILED, "failed.spec", SemanticSourceDetail::Span),
        "privacy" => index(PRIVACY, "privacy.spec", SemanticSourceDetail::Text),
        "privacy_limited" => index(PRIVACY, "privacy.spec", SemanticSourceDetail::Identity),
        other => panic!("unexpected static snapshot {other}"),
    }
}

fn canonical_value<T: serde::Serialize>(value: &T) -> Value {
    serde_json::to_value(value).expect("value serializes")
}

fn canonical_digest<T: serde::Serialize>(value: &T) -> String {
    let bytes = serde_json::to_vec(&canonical_value(value)).expect("canonical value serializes");
    let digest = Sha256::digest(bytes);
    let mut encoded = String::with_capacity(digest.len() * 2);
    for byte in digest {
        write!(&mut encoded, "{byte:02x}").expect("writing to String cannot fail");
    }
    encoded
}

fn contract() -> Value {
    serde_json::from_str(CONTRACT).expect("semantic contract parses")
}

#[test]
fn every_successful_entry_selection_has_ordered_evidence() {
    let single = "Single:\n /x/\n";
    let marked = "Marked::\n /y/\n";
    let plain = "First:\n /x/\nSecond:\n /y/\n";
    let markers = format!("First:\n /x/\n{marked}Later::\n /z/\n");
    let function = "fn echo(value) { return(value) }\n";
    let call = "Marked::\n /y/ -> Marked { return(echo(match_text())) }\n";
    let cases = [
        (
            "single marker",
            marked.into(),
            "Marked::",
            "first_marker",
            None,
        ),
        (
            "single markerless",
            single.into(),
            "Single:",
            "first_rule",
            None,
        ),
        (
            "single explicit",
            single.into(),
            "Single:",
            "explicit_selector",
            Some("Single"),
        ),
        (
            "single unused function",
            format!("{function}{marked}"),
            "Marked::",
            "first_marker",
            None,
        ),
        (
            "single called function",
            format!("{function}{call}"),
            "Marked::",
            "first_marker",
            None,
        ),
        (
            "multiple markers",
            markers.clone(),
            "Marked::",
            "first_marker",
            None,
        ),
        (
            "multiple markerless",
            plain.into(),
            "First:",
            "first_rule",
            None,
        ),
        (
            "multiple explicit",
            markers.clone(),
            "Later::",
            "explicit_selector",
            Some("Later"),
        ),
        (
            "multiple unused function",
            format!("{function}{markers}"),
            "Marked::",
            "first_marker",
            None,
        ),
        (
            "interleaved called function",
            format!("First::\n /x/\n{function}{call}"),
            "Marked::",
            "explicit_selector",
            Some("Marked"),
        ),
    ];
    let decision_id = "decision:entry:spec:0";
    let step_ids = [
        "explanation:decision:entry:spec:0:0",
        "explanation:decision:entry:spec:0:1",
    ];
    let mut missing = Vec::new();
    for (name, source, header, basis, selector) in cases {
        let label = header.split_once(':').expect("rule header").0;
        let rule_id = format!("rule:{label}");
        for detail in [SemanticSourceDetail::Text, SemanticSourceDetail::None] {
            let context = format!("{name} ({detail:?})");
            let mut options = SemanticIndexOptions::new("entry-coverage.spec", detail);
            if let Some(selector) = selector {
                options = options.with_entry_rule(selector);
            }
            let index = SemanticIndex::from_source(&source, options).expect("index constructs");
            let mut request = SemanticQuery::new(SemanticQueryOperation::Explain);
            request.subjects = vec!["spec:0".into()];
            request.source.detail = detail;
            let answer = index.query(&request);
            assert_eq!(
                answer,
                index.query_neutral(&canonical_value(&request)),
                "{context}"
            );
            assert_eq!(
                answer.snapshot.state,
                SemanticSnapshotState::Compiled,
                "{context}"
            );
            assert!(!answer.snapshot.has_execution, "{context}");
            if !answer.ok {
                missing.push(context);
                continue;
            }
            assert_eq!(
                answer
                    .records
                    .iter()
                    .map(|record| record.id.as_str())
                    .collect::<Vec<_>>(),
                [decision_id, step_ids[0], step_ids[1]],
                "{context}"
            );
            let decision = &answer.records[0];
            let steps = &answer.records[1..];
            assert_eq!(decision.facts["outcome"], rule_id, "{context}");
            assert_eq!(
                steps[0].facts["rule_code"],
                if selector.is_some() {
                    "entry_explicit_selector"
                } else {
                    "entry_explicit_selector_absent"
                },
                "{context}"
            );
            let second_code = match basis {
                "first_marker" => "entry_first_marker",
                "first_rule" => "entry_first_rule",
                "explicit_selector" => "entry_explicit_rule",
                _ => unreachable!("unknown expected basis"),
            };
            assert_eq!(steps[1].facts["rule_code"], second_code, "{context}");
            assert_eq!(
                steps[0].facts["output_fact"],
                json!({
                    "record_id": "spec:0", "path": "/facts/entry_selection_basis", "value": basis,
                }),
                "{context}"
            );
            assert_eq!(
                steps[1].facts["output_fact"],
                json!({
                    "record_id": "spec:0", "path": "/facts/entry_rule_id", "value": rule_id,
                }),
                "{context}"
            );
            assert_eq!(answer.relations.len(), 2, "{context}");
            for ((ordinal, step), relation) in steps.iter().enumerate().zip(&answer.relations) {
                assert_eq!(step.order, ordinal, "{context}");
                assert_eq!(relation.order, ordinal, "{context}");
                assert_eq!(relation.from_id, decision_id, "{context}");
                assert_eq!(relation.to_id, step_ids[ordinal], "{context}");
                assert_eq!(relation.kind, "explained_by", "{context}");
                assert_eq!(relation.evidence_ids, [rule_id.as_str()], "{context}");
                assert_eq!(relation.source, decision.source, "{context}");
                assert_eq!(step.source, decision.source, "{context}");
                if detail == SemanticSourceDetail::None {
                    assert!(step.facts["summary"].is_null(), "{context}");
                    assert_eq!(step.redactions, ["/facts/summary"], "{context}");
                }
            }
            if detail == SemanticSourceDetail::Text {
                let evidence = decision.source.as_ref().expect("authored header evidence");
                let start = source.find(header).expect("authored header in fixture");
                let span = evidence.span.as_ref().expect("authored header span");
                assert_eq!(evidence.excerpt.as_deref(), Some(header), "{context}");
                assert_eq!(
                    (span.start_byte, span.end_byte),
                    (start, start + header.len()),
                    "{context}"
                );
            } else {
                assert!(decision.source.is_none(), "{context}");
            }
        }
    }
    assert!(missing.is_empty(), "missing entry explanation: {missing:?}");
}

#[test]
fn missing_entry_has_no_explanation() {
    let index = SemanticIndex::from_source(
        "Single:\n /x/\n",
        SemanticIndexOptions::new("missing-entry.spec", SemanticSourceDetail::Text)
            .with_entry_rule("Missing"),
    )
    .expect("failed language outcome retains a semantic index");
    let mut request = SemanticQuery::new(SemanticQueryOperation::Explain);
    request.subjects = vec!["spec:0".into()];
    let answer = index.query(&request);
    assert_eq!(
        answer.snapshot.state,
        SemanticSnapshotState::FailedCompilation
    );
    assert!(!answer.snapshot.has_execution);
    assert!(!answer.ok);
    assert!(answer.records.is_empty());
    assert!(answer.relations.is_empty());
    assert_eq!(answer.diagnostics[0].fields["reason"], "not_explainable");
}

#[test]
fn all_nineteen_static_queries_match_exact_neutral_responses() {
    let contract = contract();
    let cases = contract["query_cases"].as_array().expect("query cases");
    let static_cases = cases
        .iter()
        .filter(|case| case["id"] != "runtime_events")
        .collect::<Vec<_>>();
    assert_eq!(static_cases.len(), 19);

    for case in static_cases {
        let case_id = case["id"].as_str().expect("case id");
        let snapshot = case["snapshot"].as_str().expect("snapshot id");
        let request_value = case["request"].clone();
        let request_before = request_value.clone();
        let request: SemanticQuery =
            serde_json::from_value(request_value.clone()).expect("canonical request is typed");
        let index = index_for(snapshot);
        let native = index.query(&request);
        let neutral = index.query_neutral(&request_value);

        assert_eq!(request_value, request_before, "{case_id} input isolation");
        assert_eq!(native, neutral, "{case_id} native/neutral identity");
        assert_eq!(
            native.ok,
            case["expected"]["ok"].as_bool().expect("expected ok"),
            "{case_id} status"
        );
        assert_eq!(
            native
                .records
                .iter()
                .map(|record| record.id.as_str())
                .collect::<Vec<_>>(),
            case["expected"]["record_ids"]
                .as_array()
                .expect("record ids")
                .iter()
                .map(|id| id.as_str().expect("record id"))
                .collect::<Vec<_>>(),
            "{case_id} record ids"
        );
        assert_eq!(
            native
                .relations
                .iter()
                .map(|relation| relation.id.as_str())
                .collect::<Vec<_>>(),
            case["expected"]["relation_ids"]
                .as_array()
                .expect("relation ids")
                .iter()
                .map(|id| id.as_str().expect("relation id"))
                .collect::<Vec<_>>(),
            "{case_id} relation ids"
        );
        assert_eq!(
            native
                .diagnostics
                .iter()
                .map(|diagnostic| diagnostic.code.as_str())
                .collect::<Vec<_>>(),
            case["expected"]["diagnostic_codes"]
                .as_array()
                .expect("diagnostic codes")
                .iter()
                .map(|code| code.as_str().expect("diagnostic code"))
                .collect::<Vec<_>>(),
            "{case_id} diagnostics"
        );
        assert_eq!(
            native.page.complete,
            case["expected"]["complete"]
                .as_bool()
                .expect("expected complete"),
            "{case_id} completion"
        );
        assert_eq!(
            canonical_digest(&native),
            case["expected"]["response_sha256"]
                .as_str()
                .expect("response digest"),
            "{case_id} full response digest"
        );
    }
}

#[test]
fn capabilities_is_exact_isolated_and_projection_only() {
    let contract = contract();
    let case = contract["query_cases"]
        .as_array()
        .expect("query cases")
        .iter()
        .find(|case| case["id"] == "capabilities")
        .expect("capabilities case");
    let request: SemanticQuery =
        serde_json::from_value(case["request"].clone()).expect("typed capabilities request");
    let index = index_for("graph");
    let mut first = index.capabilities();
    assert_eq!(first, index.query(&request));
    assert_eq!(
        canonical_digest(&first),
        case["expected"]["response_sha256"]
            .as_str()
            .expect("response digest")
    );

    first.records[0].facts["record_kinds"][0] = json!("host_private_kind");
    first.snapshot.source_detail_ceiling = SemanticSourceDetail::None;
    assert_eq!(
        canonical_digest(&index.capabilities()),
        case["expected"]["response_sha256"]
            .as_str()
            .expect("response digest"),
        "caller mutation cannot alter retained projection"
    );
    assert!(index.compiled_authority_present());
    assert!(!index.snapshot().has_execution);
}

#[test]
fn source_privacy_is_structural_and_monotonic() {
    let contract = contract();
    let cases = contract["query_cases"].as_array().expect("query cases");
    let request = |id: &str| {
        cases
            .iter()
            .find(|case| case["id"] == id)
            .expect("query case")["request"]
            .clone()
    };
    let privacy = index_for("privacy");
    let none = privacy.query_neutral(&request("privacy_none"));
    assert!(none.records[0].source.is_none());
    assert!(none.records[0].facts["pattern"].is_null());
    assert_eq!(none.records[0].redactions, ["/facts/pattern"]);

    let text = privacy.query_neutral(&request("privacy_text_and_digest"));
    assert_eq!(text.records[0].facts["pattern"], "é");
    let source = text.records[0].source.as_ref().expect("text source");
    assert_eq!(source.excerpt.as_deref(), Some("/é/"));
    assert!(
        source
            .content_digest
            .as_deref()
            .is_some_and(|digest| digest.starts_with("sha256:") && digest.len() == 71)
    );

    let limited = index_for("privacy_limited").query_neutral(&request("source_ceiling_forbidden"));
    assert!(!limited.ok);
    assert_eq!(
        limited.diagnostics[0].fields,
        json!({"requested": "span", "ceiling": "identity"})
    );
}

#[test]
fn neutral_validation_covers_all_twenty_six_portable_boundaries() {
    let contract = contract();
    let base = contract["query_cases"]
        .as_array()
        .expect("query cases")
        .iter()
        .find(|case| case["id"] == "graph_list_rules")
        .expect("base case")["request"]
        .clone();
    let mut cases: Vec<(&str, Value, &str, Option<&str>)> = vec![(
        "request_not_object",
        json!([]),
        "semantic_query_invalid",
        Some("request_not_object"),
    )];
    let mut add = |label, request, code, reason| cases.push((label, request, code, reason));

    let mut request = base.clone();
    request["contract"] = json!("linkedspec-semantic-query-v0");
    add(
        "unsupported_contract",
        request,
        "semantic_query_contract_unsupported",
        None,
    );
    let mut request = base.clone();
    request.as_object_mut().expect("object").remove("direction");
    add(
        "request_fields",
        request,
        "semantic_query_invalid",
        Some("request_fields"),
    );
    let mut request = base.clone();
    request["page"]
        .as_object_mut()
        .expect("page")
        .remove("limit");
    add(
        "page_fields",
        request,
        "semantic_query_invalid",
        Some("page_fields"),
    );
    let mut request = base.clone();
    request["budget"]
        .as_object_mut()
        .expect("budget")
        .remove("max_depth");
    add(
        "budget_fields",
        request,
        "semantic_query_invalid",
        Some("budget_fields"),
    );
    let mut request = base.clone();
    request["source"]
        .as_object_mut()
        .expect("source")
        .remove("detail");
    add(
        "source_fields",
        request,
        "semantic_query_invalid",
        Some("source_fields"),
    );
    let mut request = base.clone();
    request["operation"] = json!("search");
    add(
        "operation",
        request,
        "semantic_query_invalid",
        Some("operation"),
    );
    let mut request = base.clone();
    request["subjects"] = json!("rule:Top");
    add(
        "subjects_type",
        request,
        "semantic_query_invalid",
        Some("subjects_type"),
    );
    let mut request = base.clone();
    request["operation"] = json!("get");
    request["subjects"] = json!(["rule:Top", "rule:Top"]);
    request["record_kinds"] = json!([]);
    add(
        "subjects_duplicate",
        request,
        "semantic_query_invalid",
        Some("subjects_duplicate"),
    );
    let mut request = base.clone();
    request["record_kinds"] = json!(["host_ast"]);
    add(
        "record_kind",
        request,
        "semantic_query_invalid",
        Some("record_kind"),
    );
    let mut relation = base.clone();
    relation["operation"] = json!("relations");
    relation["subjects"] = json!(["rule:Top"]);
    relation["record_kinds"] = json!([]);
    relation["relation_kinds"] = json!(["host_edge"]);
    add(
        "relation_kind",
        relation.clone(),
        "semantic_query_invalid",
        Some("relation_kind"),
    );
    let mut request = base.clone();
    request["record_kinds"] = json!(["regex_slot", "rule"]);
    add(
        "record_kind_order",
        request,
        "semantic_query_invalid",
        Some("record_kind_order"),
    );
    relation["relation_kinds"] = json!(["contains", "declares"]);
    add(
        "relation_kind_order",
        relation,
        "semantic_query_invalid",
        Some("relation_kind_order"),
    );
    let mut request = base.clone();
    request["direction"] = json!("sideways");
    add(
        "direction",
        request,
        "semantic_query_invalid",
        Some("direction"),
    );
    let mut request = base.clone();
    request["page"]["after_id"] = json!(7);
    add(
        "after_id",
        request,
        "semantic_query_invalid",
        Some("after_id"),
    );
    let mut request = base.clone();
    request["page"]["limit"] = json!(0);
    add(
        "page_limit",
        request,
        "semantic_query_invalid",
        Some("page_limit"),
    );
    for (field, value) in [("max_records", 0), ("max_relations", 0), ("max_depth", 9)] {
        let mut request = base.clone();
        request["budget"][field] = json!(value);
        add(field, request, "semantic_query_invalid", Some(field));
    }
    let mut request = base.clone();
    request["source"]["detail"] = json!("full");
    add(
        "source_policy",
        request,
        "semantic_query_invalid",
        Some("source_policy"),
    );
    let mut request = base.clone();
    request["source"]["include_content_digest"] = json!(0);
    add(
        "numeric_boolean",
        request,
        "semantic_query_invalid",
        Some("source_policy"),
    );
    let mut request = base.clone();
    request["source"]["include_content_digest"] = json!(true);
    add(
        "digest_requires_text",
        request,
        "semantic_query_invalid",
        Some("digest_requires_text"),
    );
    let mut request = base.clone();
    request["subjects"] = json!(["rule:Top"]);
    add(
        "operation_combination",
        request,
        "semantic_query_invalid",
        Some("operation_combination"),
    );
    let mut request = base.clone();
    request["operation"] = json!("get");
    request["subjects"] = json!(["rule:Unknown"]);
    request["record_kinds"] = json!([]);
    add(
        "unknown_subject",
        request,
        "semantic_query_invalid",
        Some("unknown_subject"),
    );
    let mut request = base.clone();
    request["page"]["after_id"] = json!("rule:Unknown");
    add(
        "after_id_not_in_primary_stream",
        request,
        "semantic_query_invalid",
        Some("after_id_not_in_primary_stream"),
    );
    let mut request = base;
    request["operation"] = json!("explain");
    request["subjects"] = json!(["rule:Child"]);
    request["record_kinds"] = json!([]);
    add(
        "not_explainable",
        request,
        "semantic_query_invalid",
        Some("not_explainable"),
    );

    assert_eq!(cases.len(), 26);
    let index = index_for("graph");
    for (label, request, code, reason) in cases {
        let before = request.clone();
        let response = index.query_neutral(&request);
        assert_eq!(request, before, "{label} input isolation");
        assert!(!response.ok, "{label} is rejected");
        assert_eq!(response.diagnostics[0].code, code, "{label} code");
        if let Some(reason) = reason {
            assert_eq!(
                response.diagnostics[0].fields["reason"], reason,
                "{label} reason"
            );
        }
        assert!(response.records.is_empty(), "{label} records");
        assert!(response.relations.is_empty(), "{label} relations");
    }
}

#[test]
fn repeated_interleaved_queries_are_deterministic_and_host_clean() {
    let contract = contract();
    let cases = contract["query_cases"].as_array().expect("query cases");
    let explain = &cases
        .iter()
        .find(|case| case["id"] == "graph_explain_entry")
        .expect("explain case")["request"];
    let list = &cases
        .iter()
        .find(|case| case["id"] == "graph_list_rules")
        .expect("list case")["request"];
    let index = index_for("graph");
    let first = index.query_neutral(explain);
    let middle = index.query_neutral(list);
    let second = index.query_neutral(explain);
    assert_eq!(first, second);
    assert_ne!(first, middle);

    let encoded = serde_json::to_string(&canonical_value(&first)).expect("response JSON");
    for forbidden in [
        "/tmp/",
        "/Users/",
        "CompiledSpec",
        "ActionIR",
        "Regex(",
        "0x",
        "generated source",
    ] {
        assert!(!encoded.contains(forbidden), "host leak: {forbidden}");
    }
    assert!(!index.snapshot().has_execution);
}
