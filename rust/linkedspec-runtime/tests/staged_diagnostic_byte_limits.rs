//! ADR0143: native one-depth and recursive diagnostic hard-cap controls.
use linkedspec_runtime::{
    CompiledStagedAuthority, FrozenStagedRegistry, StagedAstEnrichmentError,
    StagedRecursiveAuthority, enrich_current_depth, enrich_recursively,
};
use serde_json::{Value, json};
use std::collections::BTreeMap;
use std::sync::Arc;
use std::sync::atomic::{AtomicUsize, Ordering};

fn fixture() -> Value {
    serde_json::from_str(include_str!(
        "../../../tests/fixtures/staged_diagnostic_byte_cases.json"
    ))
    .expect("authored byte cases")
}

fn contract() -> Value {
    serde_json::from_str(include_str!(
        "../../../capability_conformance/staged_ast_enrichment_contract.json"
    ))
    .expect("authored staged contract")
}

fn bytes(value: &Value) -> u64 {
    serde_json::to_vec(value)
        .expect("plain diagnostic JSON")
        .len() as u64
}

fn terminal() -> Value {
    json!({"code": "staged_diagnostic_limit_exceeded", "phase": "execute"})
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Api {
    OneDepth,
    Recursive,
}

#[derive(Clone, Copy)]
enum Behavior {
    Failure,
    SuccessAfterFirst,
    Cycle,
    PreflightAfterSpending,
}

fn row(maximum: u64, markers: u64, entry: Option<u64>) -> Value {
    let mut row = json!({"caller_bytes": maximum, "markers": markers,
        "failure_policy": "keep_text", "mode": "flat"});
    if let Some(entry) = entry {
        row["entry_bytes"] = json!(entry);
    }
    row
}

fn marker(fixture: &Value, row: &Value, text: &str, start: u64) -> Value {
    let mut marker = fixture["marker"].clone();
    let sidecar = &mut marker["staged_parse_job_v2"];
    sidecar["text"] = json!(text);
    sidecar["failure_policy"] = row["failure_policy"].clone();
    sidecar["provenance"]["start"] = json!(start);
    sidecar["provenance"]["end"] = json!(start + text.chars().count() as u64);
    marker
}

struct Harness {
    api: Api,
    row: Value,
    registry: FrozenStagedRegistry,
    calls: Arc<AtomicUsize>,
    entry_maximum: u64,
}

impl Harness {
    fn new(api: Api, row: Value, behavior: Behavior) -> Self {
        let fixture = fixture();
        let mut snapshot = contract()["resolution_snapshot"].clone();
        let mut entry_maximum = None;
        for entry in snapshot["entries"].as_array_mut().expect("entries") {
            if entry["resolved_spec_id"] == "registry:expr-v2" {
                if let Some(maximum) = row.get("entry_bytes") {
                    entry["ceilings"]["max_diagnostic_bytes"] = maximum.clone();
                }
                entry_maximum = entry["ceilings"]["max_diagnostic_bytes"].as_u64();
            }
        }
        let calls = Arc::new(AtomicUsize::new(0));
        let callback = {
            let calls = Arc::clone(&calls);
            let row = row.clone();
            CompiledStagedAuthority::new(move |request, _context| {
                let call = calls.fetch_add(1, Ordering::SeqCst) + 1;
                match behavior {
                    Behavior::SuccessAfterFirst if call > 1 => return Ok(json!("ok")),
                    Behavior::Cycle => {
                        let mut child = marker(&fixture, &row, "x", 0);
                        child["staged_parse_job_v2"]["failure_policy"] = json!("fail");
                        return Ok(child);
                    }
                    Behavior::PreflightAfterSpending if request["text"] != "a" => {
                        let mut child = marker(&fixture, &row, "b", 1);
                        child["staged_parse_job_v2"]["failure_policy"] = json!("fail");
                        return Ok(child);
                    }
                    _ => {}
                }
                if row["mode"] == "lineage" && request["stage_depth"] == 1 {
                    return Ok(marker(&fixture, &row, "x", 1));
                }
                Err(json!({"code": fixture["failure"]["code"], "detail":
                    fixture["failure"]["detail_character"].as_str().expect("character")
                        .repeat(fixture["failure"]["detail_length"].as_u64().expect("length") as usize)}))
            })
        };
        let compiled: BTreeMap<_, _> = snapshot["entries"]
            .as_array()
            .expect("entries")
            .iter()
            .map(|entry| {
                (
                    entry["compiled_authority"]
                        .as_str()
                        .expect("authority")
                        .to_owned(),
                    callback.clone(),
                )
            })
            .collect();
        Self {
            api,
            row,
            registry: FrozenStagedRegistry::from_value(&snapshot, compiled)
                .expect("valid registry"),
            calls,
            entry_maximum: entry_maximum.expect("expression entry"),
        }
    }

    fn marker(&self, text: &str, start: u64) -> Value {
        marker(&fixture(), &self.row, text, start)
    }

    fn input(&self) -> Value {
        let nodes: Vec<_> = (0..self.row["markers"].as_u64().expect("markers"))
            .map(|index| {
                self.marker(
                    if self.row["mode"] == "lineage" {
                        "xxx"
                    } else {
                        "x"
                    },
                    index,
                )
            })
            .collect();
        json!({"nodes": nodes})
    }

    fn run(&self, ast: &Value) -> Result<Value, StagedAstEnrichmentError> {
        let mut options = fixture()["options"].clone();
        options["caller_ceilings"]["max_diagnostic_bytes"] = self.row["caller_bytes"].clone();
        match self.api {
            Api::OneDepth => enrich_current_depth(&self.registry, ast, &options).map(|result| {
                json!({"ast": result.ast, "sidecars": result.sidecars,
                        "diagnostics": result.diagnostics, "cache": result.cache.as_record()})
            }),
            Api::Recursive => {
                let authority =
                    StagedRecursiveAuthority::new(&fixture()["recursive"], |_| false, || 0)
                        .expect("valid recursive authority");
                enrich_recursively(&self.registry, ast, &options, &authority)
                    .map(|result| result.as_record())
            }
        }
    }

    fn count(&self) -> usize {
        self.calls.load(Ordering::SeqCst)
    }
}

fn expect_terminal(h: &Harness, ast: Value, calls: usize) {
    let before = ast.clone();
    let error = h
        .run(&ast)
        .expect_err("no partial outcome when no diagnostic fits");
    assert_eq!(error.as_record(), terminal());
    assert_eq!(bytes(&error.as_record()), 61);
    assert!(bytes(&error.as_record()) <= 128);
    assert!(error.to_string().len() <= 128);
    assert_eq!(h.count(), calls);
    assert_eq!(ast, before, "caller AST remains unchanged");
}

fn expect_budget(h: &Harness, result: &Value, count: usize, code: &str) {
    let diagnostics = result["diagnostics"].as_array().expect("diagnostics");
    assert_eq!(diagnostics.len(), count);
    let mut remaining = h.row["caller_bytes"].as_u64().expect("caller grant");
    for diagnostic in diagnostics {
        assert_eq!(diagnostic["code"], code);
        let size = bytes(diagnostic);
        assert!(
            size <= h.entry_maximum.min(remaining),
            "complete record fits current allowance"
        );
        remaining -= size;
        if code == "staged_diagnostic_truncated" {
            let mut keys: Vec<_> = diagnostic
                .as_object()
                .expect("record")
                .keys()
                .map(String::as_str)
                .collect();
            keys.sort_unstable();
            assert_eq!(
                keys,
                ["code", "job_id", "maximum_bytes", "phase", "stage_chain"]
            );
        }
    }
    if h.api == Api::Recursive {
        assert_eq!(result["resources"]["remaining_diagnostic_bytes"], remaining);
    }
}

fn original(api: Api, index: usize) {
    let row = fixture()["cases"][index].clone();
    let h = Harness::new(api, row, Behavior::Failure);
    let maximum = h.row["caller_bytes"].as_u64().expect("grant");
    if maximum == 0 {
        let error = h.run(&h.input()).expect_err("zero initial grant rejects");
        assert_eq!(
            error.as_record()["code"],
            "staged_registry_snapshot_invalid"
        );
        assert_eq!(h.count(), 0);
    } else if api == Api::OneDepth && h.row["mode"] == "lineage" {
        let result = h.run(&h.input()).expect("one depth leaves child inert");
        assert_eq!(result["diagnostics"], json!([]));
        assert_eq!(result["ast"]["nodes"][0]["kind"], "STAGED_PARSE_JOB_MARKER");
        assert_eq!(h.count(), 1);
    } else if maximum >= 256 && h.row.get("entry_bytes").is_none() {
        let result = h.run(&h.input()).expect("fitting diagnostics settle");
        let count = h.row["markers"].as_u64().expect("markers") as usize;
        expect_budget(
            &h,
            &result,
            count,
            if maximum == 256 {
                "staged_diagnostic_truncated"
            } else {
                "staged_child_failed"
            },
        );
        assert_eq!(h.count(), count);
    } else {
        expect_terminal(
            &h,
            h.input(),
            if h.row["mode"] == "lineage" { 2 } else { 1 },
        );
    }
}

fn exact_fit(api: Api) {
    let h = Harness::new(api, row(189, 1, None), Behavior::Failure);
    let result = h.run(&h.input()).expect("complete fallback fits exactly");
    expect_budget(&h, &result, 1, "staged_diagnostic_truncated");
    assert_eq!(bytes(&result["diagnostics"][0]), 189);
}

fn one_short(api: Api) {
    let h = Harness::new(api, row(188, 1, None), Behavior::Failure);
    expect_terminal(&h, h.input(), 1);
}

fn success_after_zero(api: Api) {
    let h = Harness::new(api, row(189, 2, None), Behavior::SuccessAfterFirst);
    let result = h
        .run(&h.input())
        .expect("success after diagnostic exhaustion");
    expect_budget(&h, &result, 1, "staged_diagnostic_truncated");
    assert_eq!(result["ast"]["nodes"], json!(["x", "ok"]));
    assert_eq!(h.count(), 2);
}

fn failure_after_zero(api: Api) {
    let h = Harness::new(api, row(189, 2, None), Behavior::Failure);
    expect_terminal(&h, h.input(), 2);
}

fn entry_narrowing(api: Api) {
    let h = Harness::new(api, row(4096, 2, Some(256)), Behavior::Failure);
    let result = h.run(&h.input()).expect("entry-narrowed siblings fit");
    expect_budget(&h, &result, 2, "staged_diagnostic_truncated");
    assert_eq!(result["diagnostics"][0]["maximum_bytes"], 256);
    assert_eq!(result["diagnostics"][1]["maximum_bytes"], 256);
    assert_eq!(h.count(), 2);
}

fn collision(api: Api, maximum: u64) {
    let h = Harness::new(api, row(maximum, 1, None), Behavior::Failure);
    let into = "field".repeat(200);
    let mut marker = h.marker("x", 0);
    marker["staged_parse_job_v2"]["result_policy"] = json!("sibling_field");
    marker["staged_parse_job_v2"]["into"] = json!(&into);
    let mut ast = json!({"payload": marker});
    ast[into.as_str()] = json!("existing");
    if maximum == 64 {
        expect_terminal(&h, ast, 0);
    } else {
        let error = h.run(&ast).expect_err("prepared collision");
        assert_eq!(error.as_record()["code"], "staged_stitch_target_collision");
        assert!(bytes(&error.as_record()) <= maximum);
        assert_eq!(h.count(), 0);
    }
}

fn cycle(maximum: u64) {
    let h = Harness::new(Api::Recursive, row(maximum, 1, None), Behavior::Cycle);
    let mut marker = h.marker("x", 0);
    marker["staged_parse_job_v2"]["failure_policy"] = json!("fail");
    let ast = json!({"nodes": [marker]});
    if maximum == 64 {
        expect_terminal(&h, ast, 1);
    } else {
        let error = h.run(&ast).expect_err("fatal static cycle");
        assert_eq!(error.as_record()["code"], "staged_cycle");
        assert!(bytes(&error.as_record()) <= maximum);
        assert_eq!(h.count(), 1);
    }
}

macro_rules! original_case {
    ($name:ident, $api:expr, $index:expr) => {
        #[test]
        fn $name() {
            original($api, $index);
        }
    };
}
macro_rules! api_case {
    ($name:ident, $api:expr, $check:ident) => {
        #[test]
        fn $name() {
            $check($api);
        }
    };
}
original_case!(one_depth_zero, Api::OneDepth, 0);
original_case!(one_depth_one, Api::OneDepth, 1);
original_case!(one_depth_64, Api::OneDepth, 2);
original_case!(one_depth_256, Api::OneDepth, 3);
original_case!(one_depth_4096, Api::OneDepth, 4);
original_case!(one_depth_siblings_64, Api::OneDepth, 5);
original_case!(one_depth_siblings_4096, Api::OneDepth, 6);
original_case!(one_depth_entry_64, Api::OneDepth, 7);
original_case!(one_depth_node_64, Api::OneDepth, 8);
original_case!(one_depth_fail_64, Api::OneDepth, 9);
original_case!(one_depth_lineage_inert, Api::OneDepth, 10);
original_case!(recursive_zero, Api::Recursive, 0);
original_case!(recursive_one, Api::Recursive, 1);
original_case!(recursive_64, Api::Recursive, 2);
original_case!(recursive_256, Api::Recursive, 3);
original_case!(recursive_4096, Api::Recursive, 4);
original_case!(recursive_siblings_64, Api::Recursive, 5);
original_case!(recursive_siblings_4096, Api::Recursive, 6);
original_case!(recursive_entry_64, Api::Recursive, 7);
original_case!(recursive_node_64, Api::Recursive, 8);
original_case!(recursive_fail_64, Api::Recursive, 9);
original_case!(recursive_lineage_64, Api::Recursive, 10);
api_case!(one_depth_exact_fit, Api::OneDepth, exact_fit);
api_case!(recursive_exact_fit, Api::Recursive, exact_fit);
api_case!(one_depth_one_short, Api::OneDepth, one_short);
api_case!(recursive_one_short, Api::Recursive, one_short);
api_case!(
    one_depth_success_after_zero,
    Api::OneDepth,
    success_after_zero
);
api_case!(
    recursive_success_after_zero,
    Api::Recursive,
    success_after_zero
);
api_case!(
    one_depth_failure_after_zero,
    Api::OneDepth,
    failure_after_zero
);
api_case!(
    recursive_failure_after_zero,
    Api::Recursive,
    failure_after_zero
);
api_case!(one_depth_entry_narrowing, Api::OneDepth, entry_narrowing);
api_case!(recursive_entry_narrowing, Api::Recursive, entry_narrowing);
#[test]
fn one_depth_collision_64() {
    collision(Api::OneDepth, 64);
}
#[test]
fn one_depth_collision_4096() {
    collision(Api::OneDepth, 4096);
}
#[test]
fn recursive_collision_64() {
    collision(Api::Recursive, 64);
}
#[test]
fn recursive_collision_4096() {
    collision(Api::Recursive, 4096);
}
#[test]
fn recursive_cycle_64() {
    cycle(64);
}
#[test]
fn recursive_cycle_4096() {
    cycle(4096);
}
#[test]
fn recursive_preflight_after_spending() {
    let h = Harness::new(
        Api::Recursive,
        row(512, 2, None),
        Behavior::PreflightAfterSpending,
    );
    let mut child = h.marker("b", 1);
    child["staged_parse_job_v2"]["failure_policy"] = json!("fail");
    let ast = json!({"nodes": [h.marker("a", 0), child]});
    expect_terminal(&h, ast, 2);
}
