// DART-STARTUP-READING.2.17.3: observations shared by native and freshly compiled emitted host.
use linkedspec_runtime::engine::ExecutionOptions;
use linkedspec_runtime::{CompiledStagedAuthority, StagedAstEnrichmentSeed, StagedRuntimeContext};
use serde_json::{Value, json};
use std::{
    collections::BTreeMap,
    fs,
    sync::{Arc, Mutex},
};

pub enum CarrierError {
    Message(String),
    Envelope(Value),
}

pub fn observe<F>(args: &[String], carriers: &[&str], execute: F) -> Vec<Value>
where
    F: Fn(&str, &str, &str, &ExecutionOptions) -> Result<Value, CarrierError>,
{
    let fixture: Value = serde_json::from_slice(&fs::read(&args[0]).expect("carrier fixture"))
        .expect("fixture JSON");
    let contract: Value =
        serde_json::from_slice(&fs::read(&args[1]).expect("contract")).expect("contract JSON");
    let native: Value =
        serde_json::from_slice(&fs::read(&args[2]).expect("native fixture")).expect("native JSON");
    let mut records = Vec::new();
    for row in fixture["cases"].as_array().expect("cases") {
        for carrier in carriers {
            let mut snapshot = contract["resolution_snapshot"].clone();
            snapshot["aliases"].as_array_mut().expect("aliases").push(json!({"declaring_spec_id":fixture["declaring_spec_id"],"authored_id":fixture["parser_selector"],"resolved_spec_id":"registry:expr-v2"}));
            for entry in snapshot["entries"].as_array_mut().expect("entries") {
                if row.get("entry_bytes").is_some()
                    && entry["resolved_spec_id"] == "registry:expr-v2"
                {
                    entry["ceilings"]["max_diagnostic_bytes"] = row["entry_bytes"].clone();
                }
            }
            let requests = Arc::new(Mutex::new(Vec::<Value>::new()));
            let callback = {
                let fixture = fixture.clone();
                let row = row.clone();
                let native = native.clone();
                let requests = Arc::clone(&requests);
                CompiledStagedAuthority::new(
                    move |request: &Value, _context: &mut StagedRuntimeContext| {
                        requests.lock().expect("requests").push(json!({"depth":request["stage_depth"],"path":request["parent_ast_path"],"effective_bytes":request["effective"]["max_diagnostic_bytes"],"text":request["text"]}));
                        let right = request["parent_ast_path"] == json!([1]);
                        if row["behavior"] == "right_success" && right {
                            return Ok(json!("ok"));
                        }
                        if row["behavior"] == "right_marker" && right && request["stage_depth"] == 1
                        {
                            let mut marker = native["marker"].clone();
                            let sidecar = &mut marker["staged_parse_job_v2"];
                            sidecar["parser_spec_id"] = fixture["parser_selector"].clone();
                            sidecar["text"] = json!("x");
                            sidecar["result_policy"] = json!("replace_marker");
                            sidecar["failure_policy"] = row["failure_policy"].clone();
                            sidecar["provenance"] = request["source_provenance"].clone();
                            let start = sidecar["provenance"]["start"].as_u64().expect("start");
                            sidecar["provenance"]["start"] = json!(start + 1);
                            sidecar["provenance"]["end"] = json!(start + 2);
                            return Ok(marker);
                        }
                        Err(
                            json!({"code":fixture["failure"]["code"],"detail":fixture["failure"]["detail"].as_str().expect("detail").repeat(fixture["failure"]["repeat"].as_u64().expect("repeat") as usize)}),
                        )
                    },
                )
            };
            let bindings: BTreeMap<String, CompiledStagedAuthority> = snapshot["entries"]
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
            let mut options = native["options"].clone();
            options["declaring_spec_id"] = fixture["declaring_spec_id"].clone();
            options["caller_ceilings"]["max_diagnostic_bytes"] = row["caller_bytes"].clone();
            options["caller_ceilings"]["max_steps"] = json!(200);
            options["caller_ceilings"]["max_result_nodes"] = json!(128);
            let seed = StagedAstEnrichmentSeed::new(
                snapshot,
                bindings,
                options,
                json!({"cancellation_token":"carrier","deadline":100,"remaining_steps":100,"required_steps":1,"max_depth":4,"max_calls":10}),
                |_| false,
                || 0,
            );
            let options = ExecutionOptions::new().with_staged_ast_enrichment(seed);
            for run in 1..=fixture["runs"].as_u64().expect("runs") {
                let before = requests.lock().expect("requests").len();
                let input = fixture["input"].as_str().expect("input").to_owned();
                let mut record =
                    json!({"backend":"rust","carrier":carrier,"id":row["id"],"run":run});
                match execute(
                    row["failure_policy"].as_str().expect("policy"),
                    carrier,
                    &input,
                    &options,
                ) {
                    Ok(value) => record["result"] = value,
                    Err(CarrierError::Message(message)) => record["error_text"] = json!(message),
                    Err(CarrierError::Envelope(envelope)) => record["error_envelope"] = envelope,
                }
                let observed = requests.lock().expect("requests");
                record["callbacks"] = json!(observed.len() - before);
                record["requests"] = json!(observed[before..]);
                record["input_unchanged"] =
                    json!(input == fixture["input"].as_str().expect("input"));
                records.push(record);
            }
        }
    }
    records
}
