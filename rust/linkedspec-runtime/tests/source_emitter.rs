//! RUST-PARITY.8.2/.8.3.1-.8.4 — generated Rust-source compile/run proof.

use linkedspec_core::ast::{RuleMode, SpecFile};
use linkedspec_core::compiler::{compile, compile_with_trace};
use linkedspec_core::error::LinkedSpecError;
use linkedspec_core::parser::parse_spec;
use linkedspec_core::trace::{TraceConfig, TraceLevel};
use linkedspec_core::types::{CompiledSpec, ParseMode};
use linkedspec_core::validation::validate;
use linkedspec_runtime::engine::{Engine, ExecutionOptions};
use linkedspec_runtime::semantic_index::{
    SemanticIndex, SemanticIndexOptions, SemanticSnapshotState, SemanticSourceDetail,
};
use linkedspec_runtime::source_emitter::{
    GENERATED_SOURCE_CONTRACT, GeneratedPlanRow, GeneratedSourceCode, GeneratedSourceError,
    GeneratedSourceMetadata, GeneratedSourceStage, classify_generated_rule_family,
    emit_rust_source, emit_rust_source_v2, execute_generated_parser_v2,
    execute_generated_parser_with_trace_v2, validate_generated_parser_plan_v2,
};
use linkedspec_runtime::spec_loader::{
    SpecLoadOptions, SpecPipelineCode, SpecPipelineStage, SpecRequest, load_and_compile_spec,
};
use linkedspec_runtime::spec_parser::parse_spec_with_user_functions;
use serde::Deserialize;
use serde_json::{Value, json};
use std::collections::BTreeSet;
use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::time::{SystemTime, UNIX_EPOCH};

const SIMPLE_SOURCE_EMITTER_SPEC: &str = r#"Top::
 I { set(words, []) }
 /hello[ \t]+(\w+)/
 LE { push(words, match_group(0)) }
 E { return(copy(words)) }
"#;

const PIPE_ACODE_SOURCE_EMITTER_SPEC: &str = r#"Top::|
 /go/ -> Done { return(cat("or-acode:", call(Done))) }

Done:
 /go/
 E { return(entry_text()) }
"#;

const AND_SINGLE_ACODE_SOURCE_EMITTER_SPEC: &str = r#"Top::AND
 /one/ -> Done { return("and-single") }

Done:
 /one/
"#;

const AND_ACODE_SEQ_SOURCE_EMITTER_SPEC: &str = r#"Top::AND
 /a/ -> First
 /[ \t]+b/ -> Second { return("and-seq") }

First:
 /a/

Second:
 /[ \t]+b/
"#;

const AND_BCODE_SOURCE_EMITTER_SPEC: &str = r#"Top::AND
 I { set(log, []) }
 => ChildA { push(log, retv) }
 => ChildB { push(log, retv) }
 E { return(copy(log)) }

ChildA:
 /a/
 E { return("A") }

ChildB:
 /[ \t]+b/
 E { return("B") }
"#;

const AND_BCODE_IMPLICIT_RESULT_SOURCE_EMITTER_SPEC: &str = r#"Top::AND
 => ChildA
 => ChildB

ChildA:
 /a/
 E { return("A") }

ChildB:
 /[ \t]+b/
 E { return("B") }
"#;

const OR_BCODE_SOURCE_EMITTER_SPEC: &str = r#"Top::|
 => ChildA
 => ChildB
 E { return(cat("or-bcode:", retv)) }

ChildA:
 /a/
 E { return("A") }

ChildB:
 /[ \t]+b/
 E { return("B") }
"#;

const OR_BCODE_LX_SOURCE_EMITTER_SPEC: &str = r#"Top::|
 => ChildA
 => ChildB
 LX { return("or-miss") }
 E { return("unexpected") }

ChildA::
 I { return_undef() }

ChildB::
 I { return_undef() }
"#;

const REP_ACODE_SOURCE_EMITTER_SPEC: &str = r#"Top::OR{2,3}
 I { set(out, []) }
 /a/ -> A { push(out, match_text()) }
 /b/ -> B { push(out, match_text()) }
 E { return(copy(out)) }

A:
 /a/

B:
 /b/
"#;

const REP_BCODE_SOURCE_EMITTER_SPEC: &str = r#"Top::OR{2,3}
 I { set(out, []) }
 => A
 => B
 LE { push(out, retv) }
 E { return(copy(out)) }

A:&
 /a/
 LE { return("A") }

B:&
 /b/
 LE { return("B") }
"#;

const REP_AND_ACODE_SOURCE_EMITTER_SPEC: &str = r#"Top::AND{2}
 I { set(pairs, []); set(pair, []) }
 /a/ -> A { push(pair, match_text()) }
 /b/ -> B { push(pair, match_text()) }
 IT { push(pairs, copy(pair)); set(pair, []) }
 E { return(copy(pairs)) }

A:
 /a/

B:
 /b/
"#;

const REP_AND_BCODE_SOURCE_EMITTER_SPEC: &str = r#"Top::AND{2}
 I { set(groups, []); set(group, []) }
 => A { push(group, retv) }
 => B { push(group, retv) }
 IT { push(groups, copy(group)); set(group, []) }
 E { return(copy(groups)) }

A:&
 /a/
 LE { return("A") }

B:&
 /b/
 LE { return("B") }
"#;

const REP_ZERO_PROGRESS_SOURCE_EMITTER_SPEC: &str = r#"Top::OR+
 I { set(iters, []) }
 /x*/
 LE { push(iters, "i") }
 E { return(copy(iters)) }
"#;

const REP_RECURSION_GUARD_SOURCE_EMITTER_SPEC: &str = r#"Top::OR+
 /x*/ -> Top { return(cat("guard:", call(Top))) }
"#;

const EXECUTION_FAILURE_SOURCE_EMITTER_SPEC: &str = r#"Top::
 /bye/
 I { exit_now(7) }
"#;

const GENERATED_SOURCE_CORPUS_SUBSET: &[&str] = &[
    "proof_edge_array_literal",
    "proof_edge_scalar_literal",
    "autoexist_array_bare_arg",
    "terse_1_5_2_primitive_literals",
    "terse_2_2_3_attached_if_blocks",
    "terse_4_3_2_user_function_runtime",
    "tclite_command_subst",
    "portmap_bare",
];

#[derive(Debug, Deserialize)]
struct CorpusManifest {
    format: u64,
    case_count: usize,
    cases: Vec<String>,
}

struct TempProject {
    root: PathBuf,
}

impl TempProject {
    fn new(prefix: &str) -> Self {
        let nanos = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .expect("system time should be after the Unix epoch")
            .as_nanos();
        let root = std::env::temp_dir().join(format!("{prefix}-{}-{nanos}", std::process::id()));
        if root.exists() {
            fs::remove_dir_all(&root).expect("remove stale generated-source temp project");
        }
        fs::create_dir_all(root.join("src")).expect("create generated-source temp project");
        Self { root }
    }

    fn path(&self) -> &Path {
        &self.root
    }
}

impl Drop for TempProject {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.root);
    }
}

fn corpus_dir() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/corpus")
}

fn load_corpus_manifest(dir: &Path) -> CorpusManifest {
    let path = dir.join("manifest.json");
    let text = fs::read_to_string(&path)
        .unwrap_or_else(|e| panic!("cannot read corpus manifest {}: {e}", path.display()));
    let manifest: CorpusManifest = serde_json::from_str(&text)
        .unwrap_or_else(|e| panic!("malformed corpus manifest {}: {e}", path.display()));

    assert_eq!(
        manifest.format,
        1,
        "unsupported corpus manifest format {} in {}",
        manifest.format,
        path.display()
    );
    assert_eq!(
        manifest.case_count,
        manifest.cases.len(),
        "corpus manifest case_count={} does not match cases.len()={}",
        manifest.case_count,
        manifest.cases.len()
    );
    assert!(
        manifest.case_count > 0,
        "corpus manifest must name at least one fixture"
    );

    let case_set: BTreeSet<&str> = manifest.cases.iter().map(String::as_str).collect();
    assert_eq!(
        case_set.len(),
        manifest.cases.len(),
        "corpus manifest contains duplicate case names"
    );
    manifest
}

fn run_generated_crate(prefix: &str, lib_rs: String) {
    let project = TempProject::new(prefix);
    let runtime_manifest = Path::new(env!("CARGO_MANIFEST_DIR"));
    fs::write(
        project.path().join("Cargo.toml"),
        format!(
            r#"[package]
name = "{prefix}"
version = "0.0.0"
edition = "2024"

[dependencies]
linkedspec-runtime = {{ path = "{}" }}
serde_json = "1"
"#,
            runtime_manifest.display()
        ),
    )
    .expect("write generated smoke Cargo.toml");

    fs::write(project.path().join("src/lib.rs"), lib_rs).expect("write generated smoke lib.rs");

    let output = Command::new("cargo")
        .arg("test")
        .arg("--offline")
        .arg("--quiet")
        .env("CARGO_TARGET_DIR", project.path().join("target"))
        .current_dir(project.path())
        .output()
        .expect("run generated smoke cargo test");

    assert!(
        output.status.success(),
        "generated smoke cargo test failed\nstatus: {}\nstdout:\n{}\nstderr:\n{}",
        output.status,
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
}

fn rust_module_name_for_case(case_name: &str) -> String {
    format!("corpus_{case_name}")
}

#[test]
fn emitted_compound_slash_example_preserves_full_continuations() {
    let source = include_str!("../../../examples/compound-slash-braces.spec");
    let parsed = parse_spec_with_user_functions(source).expect("parse compound-slash example");
    validate(&parsed).expect("validate compound-slash example");
    let compiled = compile(&parsed).expect("compile compound-slash example");
    let generated = emit_rust_source_v2(&compiled, "examples/compound-slash-braces.spec")
        .expect("emit compound-slash example");
    let eager_source = "Top::\n I { return({ a = /(9, 3)\n pattern = /}/; return([a, matches(\"}\", pattern)]) }) }\n /x/\n";
    let eager_parsed = parse_spec_with_user_functions(eager_source).expect("parse eager argument");
    validate(&eager_parsed).expect("validate eager argument");
    let eager = emit_rust_source_v2(
        &compile(&eager_parsed).unwrap(),
        "compound-slash-eager-argument",
    )
    .expect("emit eager argument");
    let checks = r#"
#[cfg(test)]
mod compound_slash_example {
    #[test]
    fn complete_continuations_survive_emission() {
        let expected = serde_json::json!([4, true]);
        assert_eq!(crate::execute("x").unwrap(), expected);
        assert_eq!(crate::execute("x").unwrap(), expected);
        let eager_expected = serde_json::json!([3, true]);
        assert_eq!(crate::eager::execute("x").unwrap(), eager_expected);
        assert_eq!(crate::eager::execute("x").unwrap(), eager_expected);
    }
}
"#;
    run_generated_crate(
        "linkedspec_compound_slash",
        format!("{generated}\nmod eager {{\n{eager}\n}}\n{checks}"),
    );
}

#[test]
fn emitted_regex_brace_example_preserves_complete_source() {
    let source = include_str!("../../../examples/regex-brace-blocks.spec");
    let parsed = parse_spec_with_user_functions(source).expect("parse regex-brace example");
    validate(&parsed).expect("validate regex-brace example");
    let compiled = compile(&parsed).expect("compile regex-brace example");
    let generated = emit_rust_source_v2(&compiled, "examples/regex-brace-blocks.spec")
        .expect("emit regex-brace example");
    let checks = r#"
#[cfg(test)]
mod regex_brace_example {
    #[test]
    fn complete_patterns_survive_emission() {
        let expected = serde_json::json!([true, true, true, true, false, 4, "é🦀}"]);
        assert_eq!(crate::execute("x").unwrap(), expected);
        assert_eq!(crate::execute("x").unwrap(), expected);
    }
}
"#;
    run_generated_crate("linkedspec_regex_braces", format!("{generated}\n{checks}"));
}

#[test]
fn emitted_compact_fluent_literal_example_preserves_boundaries() {
    let source = include_str!("../../../examples/compact-fluent-literals.spec");
    let parsed = parse_spec_with_user_functions(source).expect("parse compact literal example");
    validate(&parsed).expect("validate compact literal example");
    let compiled = compile(&parsed).expect("compile compact literal example");
    let generated = emit_rust_source_v2(&compiled, "examples/compact-fluent-literals.spec")
        .expect("emit compact literal example");
    let checks = r#"
#[cfg(test)]
mod literal_example {
    #[test]
    fn compact_literal_boundaries_survive_emission() {
        let expected = serde_json::json!([")", "(", ")(", "é🦀)(", ")(", true, true]);
        assert_eq!(crate::execute("x").unwrap(), expected);
        assert_eq!(crate::execute("x").unwrap(), expected);
    }
}
"#;
    run_generated_crate(
        "linkedspec_fluent_literals",
        format!("{generated}\n{checks}"),
    );
}

#[test]
fn emitted_quoted_action_strings_apply_dsl_escapes() {
    let source = r#"Top::
 I { return(["\\", "\"", "\'", '\\', '\"', '\'', "a\r\nb", "é🦀\s$@"]) }
"#;
    let parsed = parse_spec_with_user_functions(source).expect("parse quoted escape fixture");
    validate(&parsed).expect("validate quoted escape fixture");
    let compiled = compile(&parsed).expect("compile quoted escape fixture");
    let generated = emit_rust_source_v2(&compiled, "quoted-escape-pairs.spec")
        .expect("emit quoted escape fixture");
    let checks = r#"
#[cfg(test)]
mod quoted_escapes {
    #[test]
    fn recognized_pairs_decode_and_unknown_pairs_survive() {
        let expected = serde_json::json!(["\\", "\"", "'", "\\", "\"", "'", r"a\r\nb", r"é🦀\s$@"]);
        assert_eq!(crate::execute("").unwrap(), expected);
    }
}
"#;
    run_generated_crate(
        "linkedspec_quoted_escapes",
        format!("{generated}\n{checks}"),
    );
}

#[test]
fn emitted_cat_arity_example_preserves_values_and_effects() {
    let source = include_str!("../../../examples/cat-arity.spec");
    let parsed = parse_spec_with_user_functions(source).expect("parse cat arity example");
    validate(&parsed).expect("validate cat arity example");
    let compiled = compile(&parsed).expect("compile cat arity example");
    let generated =
        emit_rust_source_v2(&compiled, "examples/cat-arity.spec").expect("emit cat arity example");
    let checks = r#"
#[cfg(test)]
mod cat_example {
    #[test]
    fn cat_arity_values_and_effects_survive_emission() {
        let expected = serde_json::json!([
            null, null, "ab", "é🦀12", "", null, null, null, null,
            [null, 0], ["ab", "LR"], [null, "LR"], null
        ]);
        assert_eq!(crate::execute("xy").unwrap(), expected);
        assert_eq!(crate::execute("zz").unwrap(), serde_json::Value::Null);
        assert_eq!(crate::execute("xy").unwrap(), expected);
    }
}
"#;
    run_generated_crate("linkedspec_cat_arity", format!("{generated}\n{checks}"));
}

#[test]
fn array_slice_bounds_survive_rust_carriers() {
    let source = include_str!("../../../examples/array-slice-bounds.spec");
    let parsed = parse_spec_with_user_functions(source).expect("parse array slice example");
    validate(&parsed).expect("validate array slice example");
    let compiled = compile(&parsed).expect("compile array slice example");
    let serialized = serde_json::to_string(&compiled).expect("serialize array slice example");
    let restored: CompiledSpec = serde_json::from_str(&serialized).expect("restore compiled spec");
    let expected = json!([
        [2, 3],
        [2, 3],
        [[], [], [], []],
        [[1, 2, 3], [1, 2, 3], [], []],
        [1, 2, 3]
    ]);
    for candidate in [compiled.clone(), restored] {
        assert_eq!(
            Engine::new(candidate)
                .execute_value("xhello", &ExecutionOptions::new())
                .expect("execute array slice example"),
            expected
        );
    }
    let plan = [
        GeneratedPlanRow {
            label: "Top",
            family: "default",
        },
        GeneratedPlanRow {
            label: "Done",
            family: "default",
        },
    ];
    let identity = "examples/array-slice-bounds.spec";
    assert_eq!(
        execute_generated_parser_v2(
            &serialized,
            &plan,
            "xhello",
            identity,
            GENERATED_SOURCE_CONTRACT
        )
        .expect("execute generated array slice plan"),
        expected
    );

    let emitted = emit_rust_source_v2(&compiled, identity).expect("emit array slice example");
    let expected_json = expected.to_string();
    run_generated_crate(
        "linkedspec_array_slice_bounds",
        format!(
            r#"
{emitted}
#[test]
fn standalone_array_slice_bounds() {{
    let expected: serde_json::Value = serde_json::from_str({expected_json:?}).unwrap();
    assert_eq!(crate::execute("xhello").unwrap(), expected);
}}
"#
        ),
    );
}

#[test]
fn emitted_compact_hash_key_book_example_preserves_evaluated_keys() {
    let source = include_str!("../../../examples/compact-hash-keys.spec");
    let parsed = parse_spec_with_user_functions(source).expect("parse compact-key book example");
    validate(&parsed).expect("validate compact-key book example");
    let compiled = compile(&parsed).expect("compile compact-key book example");
    let expected = json!({"stage": 7, "fixed": "stage", "é🦀": {"stage_nested": 7}});
    let engine = Engine::new(compiled.clone());
    for (input, value) in [("x", expected.clone()), ("y", Value::Null), ("x", expected)] {
        assert_eq!(
            engine
                .execute_value(input, &ExecutionOptions::new())
                .unwrap(),
            value
        );
    }
    let generated = emit_rust_source_v2(&compiled, "examples/compact-hash-keys.spec")
        .expect("emit compact-key book example");
    run_generated_crate(
        "linkedspec_compact_hash_keys",
        format!(
            r#"
{generated}
#[cfg(test)]
mod book_example {{
    #[test]
    fn compact_keys_match_reject_and_match_again() {{
        let expected = serde_json::json!({{"stage": 7, "fixed": "stage", "é🦀": {{"stage_nested": 7}}}});
        assert_eq!(crate::execute("x").unwrap(), expected);
        assert_eq!(crate::execute("y").unwrap(), serde_json::Value::Null);
        assert_eq!(crate::execute("x").unwrap(), expected);
    }}
}}
"#
        ),
    );
}

#[test]
fn emitted_indexed_read_book_example_preserves_current_bindings() {
    let source = include_str!("../../../examples/indexed-value-reads.spec");
    let parsed = parse_spec_with_user_functions(source).expect("parse indexed-read book example");
    validate(&parsed).expect("validate indexed-read book example");
    let compiled = compile(&parsed).expect("compile indexed-read book example");
    let expected = json!({"first":"first", "selected":"second", "snapshot":["saved"], "current":"rebound", "missing":null, "rebound":7});
    let engine = Engine::new(compiled.clone());
    for (input, value) in [("x", expected.clone()), ("y", Value::Null), ("x", expected)] {
        assert_eq!(
            engine
                .execute_value(input, &ExecutionOptions::new())
                .unwrap(),
            value
        );
    }
    let generated = emit_rust_source_v2(&compiled, "examples/indexed-value-reads.spec")
        .expect("emit indexed-read book example");
    run_generated_crate(
        "linkedspec_indexed_value_reads",
        format!(
            r#"
{generated}
#[cfg(test)]
mod book_example {{
    #[test]
    fn indexed_reads_match_reject_and_match_again() {{
        let expected = serde_json::json!({{"first":"first", "selected":"second", "snapshot":["saved"], "current":"rebound", "missing":null, "rebound":7}});
        assert_eq!(crate::execute("x").unwrap(), expected);
        assert_eq!(crate::execute("y").unwrap(), serde_json::Value::Null);
        assert_eq!(crate::execute("x").unwrap(), expected);
    }}
}}
"#
        ),
    );
}

#[test]
fn emitted_public_entry_preserves_leading_trivia_positions_and_source() {
    let source = "Top:: I { return(array(cursor_pos(), input_slice(0, 3))) }\n";
    let parsed = parse_spec_with_user_functions(source).unwrap();
    validate(&parsed).unwrap();
    let compiled = compile(&parsed).unwrap();
    let generated = emit_rust_source_v2(&compiled, "leading-input.spec").unwrap();
    run_generated_crate(
        "linkedspec_leading_input_trivia",
        format!(
            r##"
{generated}
#[cfg(test)]
mod public_entry {{
    #[test]
    fn absolute_positions_keep_the_original_source() {{
        for (input, position, prefix) in [
            ("\nword", 1, "\nwo"),
            (" \t# 雪🦀\n\nword", 8, " \t#"),
            ("#雪", 2, "#雪"),
            ("  word", 0, "  w"),
            ("\r\nword", 0, "\r\nw"),
            ("word\n# later", 0, "wor"),
        ] {{
            assert_eq!(crate::execute(input).unwrap(), serde_json::json!([position, prefix]));
        }}
    }}
}}
"##
        ),
    );
}

#[test]
fn generated_source_v2_metadata_and_structured_errors_are_exact() {
    let parsed = parse_spec(SIMPLE_SOURCE_EMITTER_SPEC).expect("parse v2 metadata spec");
    validate(&parsed).expect("validate v2 metadata spec");
    let compiled = compile(&parsed).expect("compile v2 metadata spec");
    let identity = "generated-source/rüst-'identity.spec";

    let generated = emit_rust_source_v2(&compiled, identity).expect("emit v2 Rust source");
    assert_eq!(
        generated,
        emit_rust_source_v2(&compiled, identity).expect("repeat deterministic v2 emission")
    );
    assert_ne!(
        generated,
        emit_rust_source_v2(&compiled, "generated-source/other.spec")
            .expect("emit alternate identity")
    );
    assert_eq!(
        emit_rust_source(&compiled).expect("emit compatibility source"),
        emit_rust_source_v2(&compiled, "<inline>").expect("emit inline v2 source"),
        "compatibility emitter must delegate to the typed v2 path"
    );
    assert!(generated.contains("linkedspec-generated-source-v2"));
    assert!(generated.contains("LINKEDSPEC_GENERATED_SOURCE_CONTRACT"));
    assert!(generated.contains("LINKEDSPEC_GENERATED_SOURCE_IDENTITY"));
    assert!(generated.contains("generated-source/rüst-'identity.spec"));
    assert!(generated.contains("pub fn metadata()"));
    assert!(generated.contains("pub fn plan()"));
    assert!(generated.contains("pub fn validate_plan(actual:"));
    assert!(generated.contains("pub fn execute(input:"));
    assert!(generated.contains("pub fn execute_with_diagnostic_output("));
    assert!(generated.contains("pub fn execute_with_trace(input:"));
    assert!(generated.contains("pub fn execute_with_trace_and_diagnostic_output("));
    assert!(generated.contains("pub fn execute_with_options("));
    assert!(generated.contains("pub fn execute_with_options_and_diagnostic_output("));
    assert!(generated.contains("pub fn execute_with_trace_and_options("));
    assert!(generated.contains("pub fn execute_with_trace_and_options_and_diagnostic_output("));
    assert!(generated.contains("pub fn parse(input:"));
    assert!(generated.contains("pub fn parse_with_diagnostic_output("));
    assert!(generated.contains("pub fn parse_with_trace_and_diagnostic_output("));
    assert!(generated.contains("pub fn parse_with_options("));
    assert!(generated.contains("pub fn parse_with_options_and_diagnostic_output("));
    assert!(generated.contains("pub fn parse_with_trace_and_options("));
    assert!(generated.contains("pub fn parse_with_trace_and_options_and_diagnostic_output("));
    assert!(!generated.contains("\"parse_mode\""));
    assert!(!generated.contains("\"cursor_policy\""));
    assert!(!generated.contains("GENERATED_RULES"));

    let metadata = GeneratedSourceMetadata::new(identity);
    assert_eq!(
        serde_json::to_value(&metadata).expect("serialize generated metadata"),
        json!({
            "contract_id": "linkedspec-generated-source-v2",
            "format_version": 2,
            "source_identity": identity,
        })
    );

    let emission_error =
        emit_rust_source_v2(&compiled, "").expect_err("empty generated source identity must fail");
    assert_eq!(emission_error.error_type, "generated_source_error");
    assert_eq!(emission_error.stage, GeneratedSourceStage::EmitSource);
    assert_eq!(
        emission_error.code,
        GeneratedSourceCode::GeneratedSourceEmitFailed
    );
    assert_eq!(emission_error.source_identity, "");
    assert_eq!(
        emission_error.to_json().expect("serialize emission error"),
        json!({
            "type": "generated_source_error",
            "stage": "emit_source",
            "code": "generated_source_emit_failed",
            "summary": "Generated Rust source identity must not be empty",
            "source_identity": "",
            "detail": "source_identity is required",
        })
    );

    let compile_error = GeneratedSourceError::compile_failed(identity, "rustc failed");
    assert_eq!(
        compile_error.stage,
        GeneratedSourceStage::CompileOrLoadGeneratedSource
    );
    assert_eq!(
        compile_error.code,
        GeneratedSourceCode::GeneratedSourceCompileFailed
    );
    assert_eq!(compile_error.source_identity, identity);

    let invalid_json_error =
        execute_generated_parser_v2("not json", &[], "", identity, GENERATED_SOURCE_CONTRACT)
            .expect_err("invalid embedded compiled spec must fail as generated load");
    assert_eq!(
        invalid_json_error.stage,
        GeneratedSourceStage::CompileOrLoadGeneratedSource
    );
    assert_eq!(
        invalid_json_error.code,
        GeneratedSourceCode::GeneratedSourceCompileFailed
    );

    let compiled_json = serde_json::to_string(&compiled).expect("serialize compiled v2 fixture");
    let plan_error = execute_generated_parser_v2(
        &compiled_json,
        &[],
        "hello one",
        identity,
        GENERATED_SOURCE_CONTRACT,
    )
    .expect_err("missing generated plan rows must fail before execution");
    assert_eq!(
        plan_error.stage,
        GeneratedSourceStage::ValidateGeneratedPlan
    );
    assert_eq!(
        plan_error.code,
        GeneratedSourceCode::GeneratedPlanRowCountMismatch
    );
    assert_eq!(plan_error.source_identity, identity);

    let parsed_failure =
        parse_spec(EXECUTION_FAILURE_SOURCE_EMITTER_SPEC).expect("parse execution failure spec");
    validate(&parsed_failure).expect("validate execution failure spec");
    let compiled_failure = compile(&parsed_failure).expect("compile execution failure spec");
    let compiled_failure_json =
        serde_json::to_string(&compiled_failure).expect("serialize execution failure spec");
    let failure_plan = [GeneratedPlanRow {
        label: "Top",
        family: "default",
    }];
    let execution_error = execute_generated_parser_v2(
        &compiled_failure_json,
        &failure_plan,
        "bye",
        identity,
        GENERATED_SOURCE_CONTRACT,
    )
    .expect_err("exit_now must become a typed generated execution failure");
    assert_eq!(
        execution_error.stage,
        GeneratedSourceStage::ExecuteGenerated
    );
    assert_eq!(
        execution_error.code,
        GeneratedSourceCode::GeneratedExecutionFailed
    );
    assert_eq!(execution_error.rule_label.as_deref(), Some("Top"));
    assert_eq!(execution_error.handler_family.as_deref(), Some("default"));
    assert_eq!(execution_error.detail.as_deref(), Some("exit_now(7)"));
}

#[test]
fn emitted_source_option_roles_compile_and_select_an_ordinary_rule() {
    let source = r#"Earlier:
 /x/
 E { return("earlier") }

Marked::
 /x/
 E { return("marked") }
"#;
    let parsed = parse_spec(source).expect("parse emitted root-selection fixture");
    validate(&parsed).expect("validate emitted root-selection fixture");
    let compiled = compile(&parsed).expect("compile emitted root-selection fixture");
    let mut generated = emit_rust_source_v2(&compiled, "generated-source/root-selection.spec")
        .expect("emit root-selection source");
    generated.push_str(
        r#"
#[cfg(test)]
mod root_selection_options {
    use super::*;
    use linkedspec_runtime::engine::ExecutionOptions;
    use linkedspec_runtime::source_emitter::{GeneratedSourceCode, GeneratedSourceStage};

    #[test]
    fn all_option_roles_select_per_invocation() {
        let options = ExecutionOptions::new().with_entry_rule("Earlier");
        let direct = serde_json::json!("earlier");
        let compatibility = serde_json::json!(["earlier"]);

        assert_eq!(execute_with_options("x", &options).unwrap(), direct);
        assert_eq!(
            execute_with_options_and_diagnostic_output("x", &options, None).unwrap(),
            direct
        );
        assert_eq!(
            execute_with_trace_and_options("x", TraceConfig::disabled(), &options).unwrap(),
            direct
        );
        assert_eq!(
            execute_with_trace_and_options_and_diagnostic_output(
                "x",
                TraceConfig::disabled(),
                &options,
                None,
            )
            .unwrap(),
            direct
        );

        assert_eq!(parse_with_options("x", &options).unwrap(), compatibility);
        assert_eq!(
            parse_with_options_and_diagnostic_output("x", &options, None).unwrap(),
            compatibility
        );
        assert_eq!(
            parse_with_trace_and_options("x", TraceConfig::disabled(), &options).unwrap(),
            compatibility
        );
        assert_eq!(
            parse_with_trace_and_options_and_diagnostic_output(
                "x",
                TraceConfig::disabled(),
                &options,
                None,
            )
            .unwrap(),
            compatibility
        );

        let missing = ExecutionOptions::new().with_entry_rule("Missing");
        let error = execute_with_options("x", &missing).unwrap_err();
        assert_eq!(error.stage, GeneratedSourceStage::SelectEntryRule);
        assert_eq!(error.code, GeneratedSourceCode::EntryRuleNotFound);
        assert_eq!(error.entry_rule.as_deref(), Some("Missing"));
    }
}
"#,
    );
    run_generated_crate("linkedspec-generated-root-selection", generated);
}

#[test]
fn generated_source_v2_neutral_plan_and_trace_roles_are_exact() {
    let fixture_dir = Path::new(env!("CARGO_MANIFEST_DIR")).join(
        "../../capability_conformance/generated_source/fixtures/default_action_result_trace_identity",
    );
    let source = fs::read_to_string(fixture_dir.join("input.spec"))
        .expect("read neutral generated-source fixture spec");
    let input = fs::read_to_string(fixture_dir.join("input.txt"))
        .expect("read neutral generated-source fixture input");
    let expected: Value = serde_json::from_str(
        &fs::read_to_string(fixture_dir.join("expected.json"))
            .expect("read neutral generated-source expected JSON"),
    )
    .expect("parse neutral generated-source expected JSON");
    let parsed = parse_spec(&source).expect("parse neutral generated-source fixture");
    validate(&parsed).expect("validate neutral generated-source fixture");
    let compiled = compile(&parsed).expect("compile neutral generated-source fixture");
    let compiled_json =
        serde_json::to_string(&compiled).expect("serialize neutral generated-source fixture");
    let identity = "generated-source/default-action-result.spec";
    let plan = [
        GeneratedPlanRow {
            label: "Top",
            family: "default",
        },
        GeneratedPlanRow {
            label: "Done",
            family: "default",
        },
    ];

    validate_generated_parser_plan_v2(&compiled_json, &plan, identity, GENERATED_SOURCE_CONTRACT)
        .expect("exact neutral plan must validate");
    assert_eq!(
        execute_generated_parser_v2(
            &compiled_json,
            &plan,
            &input,
            identity,
            GENERATED_SOURCE_CONTRACT,
        )
        .expect("neutral generated fixture must execute"),
        expected
    );

    let rejection = |actual: &[GeneratedPlanRow], expected_code: GeneratedSourceCode| {
        let error = validate_generated_parser_plan_v2(
            &compiled_json,
            actual,
            identity,
            GENERATED_SOURCE_CONTRACT,
        )
        .expect_err("mutated generated plan must be rejected");
        assert_eq!(error.error_type, "generated_source_error");
        assert_eq!(error.stage, GeneratedSourceStage::ValidateGeneratedPlan);
        assert_eq!(error.code, expected_code);
        assert_eq!(error.source_identity, identity);
    };
    rejection(&[], GeneratedSourceCode::GeneratedPlanRowCountMismatch);
    let wrong_label = [
        GeneratedPlanRow {
            label: "Wrong",
            family: "default",
        },
        plan[1],
    ];
    rejection(
        &wrong_label,
        GeneratedSourceCode::GeneratedPlanLabelMismatch,
    );
    let wrong_family = [
        GeneratedPlanRow {
            label: "Top",
            family: "or_acode",
        },
        plan[1],
    ];
    rejection(
        &wrong_family,
        GeneratedSourceCode::GeneratedPlanFamilyMismatch,
    );
    let unknown_family = [
        GeneratedPlanRow {
            label: "Top",
            family: "unknown",
        },
        plan[1],
    ];
    rejection(
        &unknown_family,
        GeneratedSourceCode::GeneratedPlanUnknownFamily,
    );

    let trace_project = TempProject::new("linkedspec-generated-neutral-trace");
    let trace_path = trace_project.path().join("generated.trace");
    let trace_config = TraceConfig::enabled(TraceLevel::DEBUG)
        .with_trace_file(trace_path.clone())
        .with_reset_file(true);
    assert_eq!(
        execute_generated_parser_with_trace_v2(
            &compiled_json,
            &plan,
            &input,
            trace_config,
            identity,
            GENERATED_SOURCE_CONTRACT,
        )
        .expect("neutral traced generated fixture must execute"),
        expected
    );
    let trace = fs::read_to_string(&trace_path).expect("read neutral generated trace");
    for role in [
        "generated_rule_enter",
        "generated_family_decision",
        "generated_rule_exit",
    ] {
        assert!(
            trace.contains(role),
            "missing portable role {role}:\n{trace}"
        );
    }
    assert!(trace.contains(identity));
    assert!(trace.contains("family=default"));
    assert!(trace.contains("rust_runtime:generated_plan:family_dispatch"));
}

#[test]
fn emitted_rust_source_compiles_and_runs_family_plan_matrix() {
    struct Case {
        module: &'static str,
        spec: &'static str,
        input: &'static str,
        expected: serde_json::Value,
        expected_family: &'static str,
        expected_mode: RuleMode,
    }

    let cases = vec![
        Case {
            module: "default_case",
            spec: SIMPLE_SOURCE_EMITTER_SPEC,
            input: "hello one hello two",
            expected: json!([["one", "two"]]),
            expected_family: "default",
            expected_mode: RuleMode::Default,
        },
        Case {
            module: "or_acode_case",
            spec: PIPE_ACODE_SOURCE_EMITTER_SPEC,
            input: "go",
            expected: json!(["or-acode:go"]),
            expected_family: "or_acode",
            expected_mode: RuleMode::Pipe,
        },
        Case {
            module: "and_single_acode_case",
            spec: AND_SINGLE_ACODE_SOURCE_EMITTER_SPEC,
            input: "one",
            expected: json!(["and-single"]),
            expected_family: "and_single_acode",
            expected_mode: RuleMode::And,
        },
        Case {
            module: "and_acode_seq_case",
            spec: AND_ACODE_SEQ_SOURCE_EMITTER_SPEC,
            input: "a b",
            expected: json!(["and-seq"]),
            expected_family: "and_acode_seq",
            expected_mode: RuleMode::And,
        },
        Case {
            module: "and_bcode_case",
            spec: AND_BCODE_SOURCE_EMITTER_SPEC,
            input: "a b",
            expected: json!([["A", "B"]]),
            expected_family: "and_bcode",
            expected_mode: RuleMode::And,
        },
        Case {
            module: "and_bcode_implicit_result_case",
            spec: AND_BCODE_IMPLICIT_RESULT_SOURCE_EMITTER_SPEC,
            input: "a b",
            expected: json!([["A", "B"]]),
            expected_family: "and_bcode",
            expected_mode: RuleMode::And,
        },
        Case {
            module: "or_bcode_case",
            spec: OR_BCODE_SOURCE_EMITTER_SPEC,
            input: "a b",
            expected: json!(["or-bcode:A"]),
            expected_family: "or_bcode",
            expected_mode: RuleMode::Pipe,
        },
        Case {
            module: "or_bcode_miss_case",
            spec: OR_BCODE_LX_SOURCE_EMITTER_SPEC,
            input: "c",
            expected: json!(["or-miss"]),
            expected_family: "or_bcode",
            expected_mode: RuleMode::Pipe,
        },
        Case {
            module: "rep_acode_case",
            spec: REP_ACODE_SOURCE_EMITTER_SPEC,
            input: "abab",
            expected: json!([["a", "b", "a"]]),
            expected_family: "rep_acode",
            expected_mode: RuleMode::OrBounded {
                min: 2,
                max: Some(3),
            },
        },
        Case {
            module: "rep_bcode_case",
            spec: REP_BCODE_SOURCE_EMITTER_SPEC,
            input: "abab",
            expected: json!([["A", "B", "A"]]),
            expected_family: "rep_bcode",
            expected_mode: RuleMode::OrBounded {
                min: 2,
                max: Some(3),
            },
        },
        Case {
            module: "rep_and_acode_case",
            spec: REP_AND_ACODE_SOURCE_EMITTER_SPEC,
            input: "abab",
            expected: json!([[["a", "b"], ["a", "b"]]]),
            expected_family: "rep_and_acode",
            expected_mode: RuleMode::AndBounded {
                min: 2,
                max: Some(2),
            },
        },
        Case {
            module: "rep_and_bcode_case",
            spec: REP_AND_BCODE_SOURCE_EMITTER_SPEC,
            input: "abab",
            expected: json!([[["A", "B"], ["A", "B"]]]),
            expected_family: "rep_and_bcode",
            expected_mode: RuleMode::AndBounded {
                min: 2,
                max: Some(2),
            },
        },
        Case {
            module: "rep_zero_progress_case",
            spec: REP_ZERO_PROGRESS_SOURCE_EMITTER_SPEC,
            input: "abc",
            expected: json!([["i"]]),
            expected_family: "rep_acode",
            expected_mode: RuleMode::OrPlus,
        },
        Case {
            module: "rep_recursion_guard_case",
            spec: REP_RECURSION_GUARD_SOURCE_EMITTER_SPEC,
            input: "abc",
            expected: json!([null]),
            expected_family: "rep_acode",
            expected_mode: RuleMode::OrPlus,
        },
    ];

    let expected_non_rep_families = BTreeSet::from([
        "default",
        "or_acode",
        "and_single_acode",
        "and_acode_seq",
        "and_bcode",
        "or_bcode",
    ]);
    let mut covered_non_rep_families = BTreeSet::new();
    let expected_rep_families =
        BTreeSet::from(["rep_acode", "rep_bcode", "rep_and_acode", "rep_and_bcode"]);
    let mut covered_rep_families = BTreeSet::new();
    let cursor_contract: Value = serde_json::from_str(include_str!(
        "../../../capability_conformance/rule_local_cursor_contract.json"
    ))
    .expect("neutral rule-local cursor contract must be valid JSON");
    let contract_families = |field: &str| -> BTreeSet<&str> {
        cursor_contract["generated_source_v2"][field]
            .as_array()
            .unwrap_or_else(|| panic!("generated_source_v2.{field} must be an array"))
            .iter()
            .map(|family| {
                family
                    .as_str()
                    .unwrap_or_else(|| panic!("generated_source_v2.{field} must contain strings"))
            })
            .collect()
    };
    let expected_seek_families = contract_families("seek_families");
    let expected_consume_families = contract_families("consume_families");
    assert!(expected_seek_families.is_disjoint(&expected_consume_families));
    let expected_contract_families = expected_seek_families
        .union(&expected_consume_families)
        .copied()
        .collect::<BTreeSet<_>>();
    let mut covered_contract_families = BTreeSet::new();
    let mut generated_modules = String::new();
    let mut generated_tests = String::from("#[cfg(test)]\nmod generated_source_tests {\n");

    for case in &cases {
        let parsed = parse_spec(case.spec).expect("parse source-emitter smoke spec");
        validate(&parsed).expect("validate source-emitter smoke spec");
        let compiled = compile(&parsed).expect("compile source-emitter smoke spec");

        let interpreted = Engine::new(compiled.clone())
            .execute(case.input)
            .expect("interpreted smoke parser should execute");
        assert_eq!(interpreted, case.expected);
        let direct_expected = if case.module == "rep_recursion_guard_case" {
            // Explicit repetition preserves the accepted null action return as
            // one collection element; this recursion-guard fixture already
            // populated the compatibility accumulator with that same element.
            case.expected.clone()
        } else {
            case.expected
                .as_array()
                .and_then(|values| values.first())
                .expect("legacy source-emitter expectation has one top-level result")
                .clone()
        };
        assert_eq!(
            Engine::new(compiled.clone())
                .execute_value(case.input, &ExecutionOptions::new())
                .expect("direct interpreted smoke parser should execute"),
            direct_expected
        );

        let top = compiled
            .top_rule()
            .expect("compiled smoke spec has a top rule");
        assert_eq!(top.mode, case.expected_mode);

        let generated = emit_rust_source(&compiled).expect("emit generated Rust source");
        let generated_family = classify_generated_rule_family(top);
        let family_name = generated_family.contract_name();
        covered_contract_families.insert(family_name);
        if expected_non_rep_families.contains(case.expected_family) {
            covered_non_rep_families.insert(case.expected_family);
        }
        if expected_rep_families.contains(case.expected_family) {
            covered_rep_families.insert(case.expected_family);
        }
        assert!(generated.contains("LINKEDSPEC_GENERATED_SOURCE_FORMAT"));
        assert!(generated.contains("COMPILED_SPEC_JSON"));
        assert!(generated.contains("GENERATED_PLAN"));
        assert!(!generated.contains("GENERATED_RULES"));
        assert!(!generated.contains("\"parse_mode\""));
        assert!(!generated.contains("\"cursor_policy\""));
        assert!(!generated.contains("Engine::new"));
        assert_eq!(family_name, case.expected_family);
        let expected_policy = if expected_seek_families.contains(family_name) {
            ParseMode::Seek
        } else if expected_consume_families.contains(family_name) {
            ParseMode::Consume
        } else {
            panic!("family {family_name} is absent from the neutral v2 policy map")
        };
        assert_eq!(
            generated_family.cursor_policy(),
            expected_policy,
            "family {family_name} must derive its cursor policy from the neutral v2 map"
        );
        assert!(generated.contains(&format!("family: {:?}", case.expected_family)));

        generated_modules.push_str("pub mod ");
        generated_modules.push_str(case.module);
        generated_modules.push_str(" {\n");
        generated_modules.push_str(&generated);
        generated_modules.push_str("}\n\n");

        let input_literal = serde_json::to_string(case.input).expect("encode generated test input");
        let direct_expected_literal =
            serde_json::to_string(&direct_expected).expect("encode generated direct expectation");
        let compatibility_expected_literal = serde_json::to_string(&case.expected)
            .expect("encode generated compatibility expectation");
        generated_tests.push_str("    #[test]\n    fn ");
        generated_tests.push_str(case.module);
        generated_tests.push_str("_runs() {\n        let actual = crate::");
        generated_tests.push_str(case.module);
        generated_tests.push_str("::execute(");
        generated_tests.push_str(&input_literal);
        generated_tests.push_str(").expect(\"generated parser should run\");\n        let expected: serde_json::Value = serde_json::from_str(");
        generated_tests.push_str(
            &serde_json::to_string(&direct_expected_literal)
                .expect("encode direct expected JSON literal"),
        );
        generated_tests.push_str(").expect(\"expected JSON should parse\");\n        assert_eq!(actual, expected);\n        let plan = crate::");
        generated_tests.push_str(case.module);
        generated_tests.push_str("::plan();\n        crate::");
        generated_tests.push_str(case.module);
        generated_tests.push_str("::validate_plan(plan).expect(\"embedded neutral plan should validate\");\n        let compatibility = crate::");
        generated_tests.push_str(case.module);
        generated_tests.push_str("::parse(");
        generated_tests.push_str(&input_literal);
        generated_tests.push_str(").expect(\"compatibility parser should run\");\n        let compatibility_expected: serde_json::Value = serde_json::from_str(");
        generated_tests.push_str(
            &serde_json::to_string(&compatibility_expected_literal)
                .expect("encode compatibility expected JSON literal"),
        );
        generated_tests.push_str(").expect(\"compatibility expected JSON should parse\");\n        assert_eq!(compatibility, compatibility_expected);\n    }\n");
    }
    assert_eq!(
        covered_non_rep_families, expected_non_rep_families,
        "source-emitter matrix must retain every non-REP generated family while adding REP coverage"
    );
    assert_eq!(
        covered_rep_families, expected_rep_families,
        "source-emitter matrix must cover every REP generated family before corpus integration"
    );
    assert_eq!(
        covered_contract_families, expected_contract_families,
        "source-emitter matrix must expose exactly the ten neutral generated families"
    );
    generated_tests.push_str("}\n");

    run_generated_crate(
        "linkedspec_generated_smoke",
        format!("{generated_modules}\n{generated_tests}"),
    );
}

#[test]
fn generated_source_v2_rejects_v1_before_plan_reconstruction() {
    let parsed = parse_spec(REP_AND_BCODE_SOURCE_EMITTER_SPEC)
        .expect("parse contract-version rejection spec");
    validate(&parsed).expect("validate contract-version rejection spec");
    let compiled = compile(&parsed).expect("compile contract-version rejection spec");
    let compiled_spec_json =
        serde_json::to_string(&compiled).expect("serialize contract-version rejection spec");
    let plan = [
        GeneratedPlanRow {
            label: "Top",
            family: "rep_and_bcode",
        },
        GeneratedPlanRow {
            label: "A",
            family: "and_single_acode",
        },
        GeneratedPlanRow {
            label: "B",
            family: "and_single_acode",
        },
    ];

    let error = validate_generated_parser_plan_v2(
        &compiled_spec_json,
        &plan,
        "generated-source/legacy-v1.spec",
        "linkedspec-generated-source-v1",
    )
    .expect_err("v1 artifact must be rejected by the v2 reconstruction boundary");
    assert_eq!(error.stage, GeneratedSourceStage::ValidateGeneratedPlan);
    assert_eq!(
        error.code,
        GeneratedSourceCode::GeneratedSourceContractVersionMismatch
    );
    assert_eq!(
        error.expected_contract(),
        Some("linkedspec-generated-source-v2")
    );
    assert_eq!(
        error.actual_contract(),
        Some("linkedspec-generated-source-v1")
    );
    assert!(
        error
            .detail
            .as_deref()
            .is_some_and(|detail| detail.contains("regenerate") && detail.contains(".spec"))
    );
    assert_eq!(
        error.to_json().expect("serialize v1 contract rejection"),
        json!({
            "type": "generated_source_error",
            "stage": "validate_generated_plan",
            "code": "generated_source_contract_version_mismatch",
            "summary": "Generated source contract does not match the active validator",
            "source_identity": "generated-source/legacy-v1.spec",
            "detail": "regenerate the generated artifact from its .spec source",
            "expected_contract": "linkedspec-generated-source-v2",
            "actual_contract": "linkedspec-generated-source-v1",
        })
    );
}

#[test]
fn generated_rust_source_matches_manifest_backed_corpus_subset() {
    let dir = corpus_dir();
    assert!(
        dir.is_dir(),
        "corpus directory missing: {} (run `perl tools/gen_oracle_corpus.pl`)",
        dir.display()
    );

    let manifest = load_corpus_manifest(&dir);
    let manifest_cases: BTreeSet<&str> = manifest.cases.iter().map(String::as_str).collect();
    for case_name in GENERATED_SOURCE_CORPUS_SUBSET {
        assert!(
            manifest_cases.contains(case_name),
            "generated-source corpus subset case {case_name:?} is not listed in manifest.json"
        );
    }

    let mut generated_modules = String::new();
    let mut generated_tests = String::from("#[cfg(test)]\nmod generated_corpus_tests {\n");

    for case_name in GENERATED_SOURCE_CORPUS_SUBSET {
        let case_dir = dir.join(case_name);
        let read = |file: &str| -> String {
            fs::read_to_string(case_dir.join(file)).unwrap_or_else(|e| {
                panic!(
                    "cannot read generated-source corpus subset file {}/{}: {e}",
                    case_dir.display(),
                    file
                )
            })
        };
        let source = read("input.spec");
        let input = read("input.txt");
        let expected_reference: Value =
            serde_json::from_str(&read("expected.json")).unwrap_or_else(|e| {
                panic!(
                    "malformed expected.json for generated-source corpus subset case {case_name}: {e}"
                )
            });
        let expected_engine_output = json!([expected_reference]);

        let parsed = parse_spec_with_user_functions(&source).unwrap_or_else(|e| {
            panic!("parse failed for generated-source corpus subset case {case_name}: {e}")
        });
        validate(&parsed).unwrap_or_else(|e| {
            panic!("validate failed for generated-source corpus subset case {case_name}: {e}")
        });
        let compiled = compile(&parsed).unwrap_or_else(|e| {
            panic!("compile failed for generated-source corpus subset case {case_name}: {e}")
        });

        let interpreted = Engine::new(compiled.clone())
            .execute(&input)
            .unwrap_or_else(|e| {
                panic!(
                    "interpreted execution failed for generated-source corpus subset case {case_name}: {e}"
                )
            });
        assert_eq!(
            interpreted, expected_engine_output,
            "generated-source corpus subset case {case_name} must first satisfy the interpreter oracle"
        );
        assert_eq!(
            Engine::new(compiled.clone())
                .execute_value(&input, &ExecutionOptions::new())
                .unwrap_or_else(|e| {
                    panic!(
                        "direct interpreted execution failed for generated-source corpus subset case {case_name}: {e}"
                    )
                }),
            expected_reference,
            "generated-source corpus subset case {case_name} must satisfy the direct interpreter oracle"
        );

        let generated = emit_rust_source(&compiled).unwrap_or_else(|e| {
            panic!("emit failed for generated-source corpus subset case {case_name}: {e}")
        });
        assert!(generated.contains("GENERATED_PLAN"));
        assert!(!generated.contains("GENERATED_RULES"));

        let module = rust_module_name_for_case(case_name);
        generated_modules.push_str("pub mod ");
        generated_modules.push_str(&module);
        generated_modules.push_str(" {\n");
        generated_modules.push_str(&generated);
        generated_modules.push_str("}\n\n");

        let input_literal =
            serde_json::to_string(&input).expect("encode generated corpus test input");
        let direct_expected_literal = serde_json::to_string(&expected_reference)
            .expect("encode generated corpus direct expectation");
        let compatibility_expected_literal = serde_json::to_string(&expected_engine_output)
            .expect("encode generated corpus compatibility expectation");
        generated_tests.push_str("    #[test]\n    fn ");
        generated_tests.push_str(&module);
        generated_tests.push_str("_matches_oracle() {\n        let actual = crate::");
        generated_tests.push_str(&module);
        generated_tests.push_str("::execute(");
        generated_tests.push_str(&input_literal);
        generated_tests.push_str(").expect(\"generated corpus parser should run\");\n        let expected: serde_json::Value = serde_json::from_str(");
        generated_tests.push_str(
            &serde_json::to_string(&direct_expected_literal)
                .expect("encode direct expected JSON literal"),
        );
        generated_tests.push_str(").expect(\"expected JSON should parse\");\n        assert_eq!(actual, expected);\n        let plan = crate::");
        generated_tests.push_str(&module);
        generated_tests.push_str("::plan();\n        crate::");
        generated_tests.push_str(&module);
        generated_tests.push_str("::validate_plan(plan).expect(\"embedded neutral corpus plan should validate\");\n        let compatibility = crate::");
        generated_tests.push_str(&module);
        generated_tests.push_str("::parse(");
        generated_tests.push_str(&input_literal);
        generated_tests.push_str(").expect(\"compatibility corpus parser should run\");\n        let compatibility_expected: serde_json::Value = serde_json::from_str(");
        generated_tests.push_str(
            &serde_json::to_string(&compatibility_expected_literal)
                .expect("encode compatibility expected JSON literal"),
        );
        generated_tests.push_str(").expect(\"compatibility expected JSON should parse\");\n        assert_eq!(compatibility, compatibility_expected);\n    }\n");
    }

    generated_tests.push_str("}\n");
    run_generated_crate(
        "linkedspec_generated_corpus_subset",
        format!("{generated_modules}\n{generated_tests}"),
    );
}

// SESSION-STARTUP-READING.45.2: exercise public source carriers before emission.
// Emitters consume CompiledSpec; they do not accept or reparse raw rule code.
fn malformed_rule_code_cases() -> Vec<(String, &'static str, &'static str)> {
    let mut cases = vec![
        (
            "Top::\n /x/\n I { return(@invalid) }\n".into(),
            "I -block",
            "unexpected character '@'",
        ),
        (
            "Top::\n /x/\n E { return(@invalid) }\n".into(),
            "E -block",
            "unexpected character '@'",
        ),
        (
            "Top::\n /x/\n LX { return(@invalid) }\n".into(),
            "LX -block",
            "unexpected character '@'",
        ),
        (
            format!("Top::\n /x/\n E {{ return(@{}) }}\n", "é".repeat(20)),
            "E -block",
            "unexpected character '@' at position 7 near: '@ééééééééééééééééééé'",
        ),
        (
            "Top::\n /x/\n LX { if(cursor_pos() != input_end_pos()); exit_now(1); endif() }\n"
                .into(),
            "LX -block",
            "expected ')' after args in attached control 'if'",
        ),
    ];
    for (header, edge, kind) in [
        ("Top::", "/x/ -> Child", "action"),
        ("Top::", "=> Child", "blind-call"),
        ("Top::", "Child", "action"),
        ("Top::AND", "Child", "blind-call"),
    ] {
        cases.push((
            format!("{header}\n {edge} {{ return(@invalid) }}\n\nChild:\n /x/\n"),
            kind,
            "unexpected character '@'",
        ));
    }
    cases
}

fn assert_rule_code_diagnostic(message: &str, kind: &str, detail: &str) {
    assert!(
        message.contains(&format!("rule 'Top': failed to parse {kind} code:")),
        "{message}"
    );
    assert!(message.contains(detail), "{message}");
}

#[test]
fn rule_code_source_and_reconstructed_ast_reject_before_emission() {
    for (source, kind, detail) in malformed_rule_code_cases() {
        let parsed = parse_spec_with_user_functions(&source).expect("parse outer source");
        let reconstructed: SpecFile =
            serde_json::from_str(&serde_json::to_string(&parsed).unwrap()).unwrap();
        for ast in [&parsed, &reconstructed] {
            validate(ast).expect("rule structure reaches code compilation");
            for result in [
                compile(ast),
                compile_with_trace(ast, TraceConfig::disabled()),
            ] {
                match result {
                    Err(LinkedSpecError::Compile(message)) => {
                        assert_rule_code_diagnostic(&message, kind, detail);
                    }
                    other => {
                        panic!("malformed source must not produce an emission input: {other:?}")
                    }
                }
            }
        }
    }
}

#[test]
fn rule_code_file_loaders_preserve_compilation_failure() {
    let project = TempProject::new("linkedspec-rule-code-loader");
    let options = SpecLoadOptions::new(project.path()).with_search_root(project.path());
    for (index, (source, kind, detail)) in malformed_rule_code_cases().iter().enumerate() {
        let name = format!("Invalid{index}");
        let filename = format!("{name}.spec");
        fs::write(project.path().join(&filename), source).unwrap();
        for request in [SpecRequest::path(&filename), SpecRequest::named(&name)] {
            let error =
                load_and_compile_spec(&request, &options).expect_err("reject malformed code");
            assert_eq!(error.stage, SpecPipelineStage::CompileSpec);
            assert_eq!(error.code, SpecPipelineCode::SpecCompileFailed);
            assert_eq!(error.requested, request.requested());
            assert_eq!(error.summary, "Spec compilation failed");
            assert!(error.resolved_path.as_deref().unwrap().ends_with(&filename));
            assert_rule_code_diagnostic(error.detail.as_deref().unwrap(), kind, detail);
        }
    }
    fs::write(project.path().join("Valid.spec"), VALID_RULE_CODE_ROUTES).unwrap();
    for request in [SpecRequest::path("Valid.spec"), SpecRequest::named("Valid")] {
        let loaded = load_and_compile_spec(&request, &options).expect("load valid twin");
        assert_eq!(
            loaded
                .into_engine()
                .execute_value("x", &ExecutionOptions::new())
                .unwrap(),
            json!(42)
        );
    }
}

#[test]
fn rule_code_semantic_snapshots_have_no_compiled_authority_or_plan() {
    for (source, kind, detail) in malformed_rule_code_cases() {
        let index = SemanticIndex::from_source(
            &source,
            SemanticIndexOptions::new("rule-code.spec", SemanticSourceDetail::Text),
        )
        .expect("construct failed snapshot");
        assert_eq!(
            index.snapshot().state,
            SemanticSnapshotState::FailedCompilation
        );
        assert!(!index.snapshot().has_execution);
        assert!(index.parsed_authority_present());
        assert!(index.validated_authority_present());
        assert!(!index.compiled_authority_present());
        assert_eq!(index.generated_plan().unwrap(), None);
        let diagnostic = index
            .compilation_diagnostic()
            .expect("retained compile failure");
        assert_eq!(diagnostic.code, "semantic_index_compilation_failed");
        assert_eq!(diagnostic.stage, "compile_source");
        assert_rule_code_diagnostic(&diagnostic.message, kind, detail);
    }
}

const VALID_RULE_CODE_ROUTES: &str =
    "Top::\n I { value = 41 }\n /x/\n E { return(add(value, 1)) }\n";

#[test]
fn rule_code_valid_compiled_roundtrip_and_emitted_module_execute() {
    let parsed = parse_spec_with_user_functions(VALID_RULE_CODE_ROUTES).unwrap();
    let compiled = compile(&parsed).unwrap();
    let compiled_json = serde_json::to_string(&compiled).unwrap();
    let reconstructed: CompiledSpec = serde_json::from_str(&compiled_json).unwrap();
    assert_eq!(
        Engine::new(reconstructed.clone())
            .execute_value("x", &ExecutionOptions::new())
            .unwrap(),
        json!(42)
    );
    let plan = [GeneratedPlanRow {
        label: "Top",
        family: "default",
    }];
    assert_eq!(
        execute_generated_parser_v2(
            &compiled_json,
            &plan,
            "x",
            "rule-code.spec",
            GENERATED_SOURCE_CONTRACT,
        )
        .unwrap(),
        json!(42)
    );
    let mut generated = emit_rust_source_v2(&reconstructed, "rule-code.spec").unwrap();
    generated.push_str(r#"
#[cfg(test)]
mod rule_code_execution {
    use super::*;
    #[test]
    fn valid_blocks_survive_generated_compilation_and_execution() {
        assert_eq!(execute("x").unwrap(), serde_json::json!(42));
        assert_eq!(execute_with_trace("x", TraceConfig::disabled()).unwrap(), serde_json::json!(42));
        assert_eq!(parse("x").unwrap(), serde_json::json!([42]));
    }
}
"#);
    run_generated_crate("linkedspec-generated-rule-code", generated);
}
