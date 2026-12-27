// DART-STARTUP-READING.2.17.3: real diagnostic-budget carrier matrix.
#[path = "../tests/support/offline_cargo.rs"]
mod offline_cargo;
#[path = "support/staged_diagnostic_carriers.rs"]
mod support;
use linkedspec_core::{compiler::compile, types::CompiledSpec, validation::validate};
use linkedspec_runtime::source_emitter::{
    GENERATED_SOURCE_CONTRACT, GeneratedPlanRow, emit_rust_source_v2,
    execute_generated_parser_v2_with_options,
};
use linkedspec_runtime::{engine::Engine, spec_parser::parse_spec_with_user_functions};
use serde_json::Value;
use std::{
    collections::BTreeMap,
    env, fs,
    path::PathBuf,
    process::Command,
    time::{SystemTime, UNIX_EPOCH},
};
use support::{CarrierError, observe};

struct Workspace(PathBuf);
impl Drop for Workspace {
    fn drop(&mut self) {
        fs::remove_dir_all(&self.0).expect("remove emitted workspace");
    }
}
fn main() {
    let args: Vec<String> = env::args().skip(1).collect();
    let fixture: Value =
        serde_json::from_slice(&fs::read(&args[0]).expect("fixture")).expect("JSON");
    let nonce = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .expect("clock")
        .as_nanos();
    let workspace = Workspace(PathBuf::from(format!(
        "rust/target/test-workspaces/diagnostic-carriers-{}-{nonce}",
        std::process::id()
    )));
    fs::create_dir_all(workspace.0.join("src")).expect("create workspace");
    fs::write(workspace.0.join("Cargo.toml"), "[package]\nname=\"diagnostic-carrier-host\"\nversion=\"0.0.0\"\nedition=\"2024\"\n[dependencies]\nlinkedspec-runtime={path=\"../../../linkedspec-runtime\"}\nserde_json=\"1\"\n[workspace]\n").expect("manifest");
    offline_cargo::seed_workspace_lock(&workspace.0).expect("seed emitted carrier Cargo.lock");
    fs::copy(
        "rust/linkedspec-runtime/examples/support/staged_diagnostic_carriers.rs",
        workspace.0.join("src/support.rs"),
    )
    .expect("copy authored adapter");
    let mut native = BTreeMap::new();
    let mut reconstructed = BTreeMap::new();
    let mut encoded = BTreeMap::new();
    for policy in ["keep_text", "diagnostic_node", "fail"] {
        let source = fixture["spec_template"]
            .as_str()
            .expect("source")
            .replace("@FAILURE_POLICY@", policy);
        let parsed = parse_spec_with_user_functions(&source).expect("parse");
        validate(&parsed).expect("validate");
        let compiled = compile(&parsed).expect("compile");
        let json = serde_json::to_string(&compiled).expect("compiled JSON");
        let restored: CompiledSpec = serde_json::from_str(&json).expect("reconstruct");
        fs::write(
            workspace.0.join(format!("src/{policy}.rs")),
            emit_rust_source_v2(
                &compiled,
                &format!("staged-diagnostic-carriers/rust-{policy}.spec"),
            )
            .expect("emit"),
        )
        .expect("source");
        native.insert(policy, Engine::new(compiled));
        reconstructed.insert(policy, Engine::new(restored));
        encoded.insert(policy, json);
    }
    fs::write(workspace.0.join("src/main.rs"),r#"
mod support; mod keep_text; mod diagnostic_node; mod fail;
fn main() {
 let args: Vec<String> = std::env::args().skip(1).collect();
 let records = support::observe(&args,&["independently_loaded_emitted"],|policy,_,input,options| {
  let result = match policy { "keep_text" => keep_text::execute_with_options(input,options), "diagnostic_node" => diagnostic_node::execute_with_options(input,options), "fail" => fail::execute_with_options(input,options), _=>unreachable!() };
  result.map_err(|error| support::CarrierError::Envelope(error.to_json().expect("generated error JSON")))
 });
 for record in records { println!("{record}"); }
}
"#).expect("main");
    const PLAN: &[GeneratedPlanRow] = &[GeneratedPlanRow {
        label: "Top",
        family: "default",
    }];
    let mut records = observe(
        &args,
        &["native", "normalized_reconstructed", "generated_plan"],
        |policy, carrier, input, options| match carrier {
            "native" => native[policy]
                .execute_value(input, options)
                .map_err(CarrierError::Message),
            "normalized_reconstructed" => reconstructed[policy]
                .execute_value(input, options)
                .map_err(CarrierError::Message),
            "generated_plan" => execute_generated_parser_v2_with_options(
                &encoded[policy],
                PLAN,
                input,
                &format!("staged-diagnostic-carriers/rust-{policy}.spec"),
                GENERATED_SOURCE_CONTRACT,
                options,
            )
            .map_err(|error| {
                CarrierError::Envelope(error.to_json().expect("generated error JSON"))
            }),
            _ => unreachable!(),
        },
    );
    let child = Command::new("cargo")
        .args([
            "run",
            "--offline",
            "--quiet",
            "--jobs",
            "1",
            "--manifest-path",
        ])
        .arg(workspace.0.join("Cargo.toml"))
        .arg("--")
        .args(&args)
        .env(
            "CARGO_TARGET_DIR",
            env::current_dir().expect("root").join("rust/target"),
        )
        .output()
        .expect("emitted host");
    assert!(
        child.status.success(),
        "emitted host failed: {}",
        String::from_utf8_lossy(&child.stderr)
    );
    records.extend(
        String::from_utf8(child.stdout)
            .expect("UTF8")
            .lines()
            .map(|line| serde_json::from_str::<Value>(line).expect("record")),
    );
    let ids: Vec<&Value> = fixture["cases"]
        .as_array()
        .expect("cases")
        .iter()
        .map(|row| &row["id"])
        .collect();
    let carriers = [
        "native",
        "normalized_reconstructed",
        "generated_plan",
        "independently_loaded_emitted",
    ];
    records.sort_by_key(|record| {
        (
            ids.iter().position(|id| **id == record["id"]).expect("id"),
            carriers
                .iter()
                .position(|carrier| record["carrier"] == *carrier)
                .expect("carrier"),
            record["run"].as_u64().expect("run"),
        )
    });
    for record in records {
        println!("{record}");
    }
}
