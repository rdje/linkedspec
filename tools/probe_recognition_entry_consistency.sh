#!/usr/bin/env bash
# Authored counterexample, not an admission gate. Expected bytes characterize
# current Perl; discrepancies remain owned by DART-STARTUP-READING.2.4.3.2.1.
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
REPO_ROOT=$(cd -- "$SCRIPT_DIR/.." && pwd -P)
source "$REPO_ROOT/tools/project_data_env.sh"
linkedspec_project_data_enter_run "$REPO_ROOT/tools/probe_recognition_entry_consistency.sh" "$@"
cd "$REPO_ROOT"

export CARGO_BUILD_JOBS=${CARGO_BUILD_JOBS:-1}
export RUST_TEST_THREADS=${RUST_TEST_THREADS:-1}
export JULIA_NUM_THREADS=${JULIA_NUM_THREADS:-1}
CARGO_CMD=${LINKEDSPEC_CARGO_CMD:-cargo}
"$CARGO_CMD" build --manifest-path rust/Cargo.toml -p linkedspec-runtime --bin linkedspec-rust
target_dir=${CARGO_TARGET_DIR:-$REPO_ROOT/rust/target}
[[ "$target_dir" == /* ]] || target_dir="$REPO_ROOT/$target_dir"

failures=0
run_backend() {
 local name=$1
 shift
 printf '[recognition-entry-probe] %s; Perl characterization, not a portable oracle\n' "$name"
 if PERL5LIB= perl tools/run_cli_conformance.pl \
   --manifest tests/recognition_effect_integration/manifest.json \
   --display-command "$name" -- "$@"; then
  printf '[recognition-entry-probe] %s agrees\n' "$name"
 else
  failures=$((failures + 1))
  printf '[recognition-entry-probe] %s differs\n' "$name"
 fi
}

run_backend Perl perl -I'{{REPO_ROOT}}/perl' '{{REPO_ROOT}}/bin/linkedspec'
run_backend Rust "$target_dir/debug/linkedspec-rust"
run_backend Dart bash '{{REPO_ROOT}}/tools/run_dart_project_data.sh' \
 --packages='{{REPO_ROOT}}/dart/.dart_tool/package_config.json' '{{REPO_ROOT}}/dart/bin/linkedspec_dart.dart'
run_backend Julia bash '{{REPO_ROOT}}/tools/run_julia_project_data.sh' \
 --project='{{REPO_ROOT}}/julia' --startup-file=no --history-file=no '{{REPO_ROOT}}/julia/bin/linkedspec_julia.jl'
run_backend PUC-Lua bash '{{REPO_ROOT}}/tools/run_lua_project_data.sh' puc '{{REPO_ROOT}}/lua/bin/linkedspec-lua'
run_backend LuaJIT bash '{{REPO_ROOT}}/tools/run_lua_project_data.sh' luajit '{{REPO_ROOT}}/lua/bin/linkedspec-lua'
printf '[recognition-entry-probe] %s runtime route(s) differ from Perl characterization\n' "$failures"
[[ "$failures" == 0 ]]
