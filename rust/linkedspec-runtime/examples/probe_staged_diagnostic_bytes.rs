// DART-STARTUP-READING.2.17.1.1: private admitted-API accounting probe.
use linkedspec_runtime::{
    CompiledStagedAuthority, FrozenStagedRegistry, StagedRecursiveAuthority, StagedRuntimeContext,
    enrich_recursively,
};
use serde_json::{Value, json};
use std::{
    collections::BTreeMap,
    env, fs,
    sync::{Arc, Mutex},
};

fn marker(fixture: &Value, row: &Value, text: &str, start: u64) -> Value {
    let mut value = fixture["marker"].clone();
    let sidecar = &mut value["staged_parse_job_v2"];
    sidecar["text"] = json!(text);
    sidecar["failure_policy"] = row["failure_policy"].clone();
    sidecar["provenance"]["start"] = json!(start);
    sidecar["provenance"]["end"] = json!(start + text.chars().count() as u64);
    value
}

fn main() {
    let args: Vec<String> = env::args().collect();
    let fixture: Value =
        serde_json::from_slice(&fs::read(&args[1]).expect("fixture")).expect("fixture JSON");
    let contract: Value =
        serde_json::from_slice(&fs::read(&args[2]).expect("contract")).expect("contract JSON");
    for row in fixture["cases"].as_array().expect("cases") {
        let mut snapshot = contract["resolution_snapshot"].clone();
        for entry in snapshot["entries"].as_array_mut().expect("entries") {
            if row.get("entry_bytes").is_some() && entry["resolved_spec_id"] == "registry:expr-v2" {
                entry["ceilings"]["max_diagnostic_bytes"] = row["entry_bytes"].clone();
            }
        }
        let observations = Arc::new(Mutex::new(Vec::<Value>::new()));
        let callback = {
            let fixture = fixture.clone();
            let row = row.clone();
            let observations = Arc::clone(&observations);
            CompiledStagedAuthority::new(
                move |request: &Value, _context: &mut StagedRuntimeContext| {
                    observations.lock().expect("requests").push(json!({
                    "depth": request["stage_depth"], "text": request["text"], "stage_chain": request["stage_chain"],
                }));
                    if row["mode"] == "lineage" && request["stage_depth"] == 1 {
                        return Ok(marker(&fixture, &row, "x", 1));
                    }
                    Err(json!({"code": fixture["failure"]["code"], "detail":
                    fixture["failure"]["detail_character"].as_str().expect("character")
                        .repeat(fixture["failure"]["detail_length"].as_u64().expect("length") as usize)}))
                },
            )
        };
        let mut record = json!({"backend": "rust", "id": row["id"]});
        let result = (|| {
            let compiled: BTreeMap<String, CompiledStagedAuthority> = snapshot["entries"]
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
            let registry = FrozenStagedRegistry::from_value(&snapshot, compiled)?;
            let mut options = fixture["options"].clone();
            options["caller_ceilings"]["max_diagnostic_bytes"] = row["caller_bytes"].clone();
            let authority = StagedRecursiveAuthority::new(&fixture["recursive"], |_| false, || 0)?;
            let nodes: Vec<Value> = (0..row["markers"].as_u64().expect("markers"))
                .map(|index| {
                    marker(
                        &fixture,
                        row,
                        if row["mode"] == "lineage" { "xxx" } else { "x" },
                        index,
                    )
                })
                .collect();
            enrich_recursively(&registry, &json!({"nodes": nodes}), &options, &authority)
        })();
        match result {
            Ok(value) => record["result"] = value.as_record(),
            Err(error) => record["error"] = error.as_record(),
        }
        let requests = observations.lock().expect("requests");
        record["callbacks"] = json!(requests.len());
        record["requests"] = json!(*requests);
        println!("{record}");
    }
}
