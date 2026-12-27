#!/usr/bin/env bash
# DART-STARTUP-READING.2.17.3: sequential, real normal-entry carrier proof.
# Use the documented supported Lua interpreter/header pair; check RAM before running.
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$ROOT/tools/project_data_env.sh"
linkedspec_project_data_enter_run "$ROOT/tools/probe_staged_diagnostic_carriers.sh" "$@"
cd "$ROOT"
out=.linkedspec-data/staged-diagnostic-carriers
fixture=tests/fixtures/staged_diagnostic_carrier_cases.json
contract=capability_conformance/staged_ast_enrichment_contract.json
native_fixture=tests/fixtures/staged_diagnostic_byte_cases.json
mkdir -p "$out"

run_carrier() {
 local backend=$1 status
 shift
 if "$@" > "$out/$backend.jsonl" 2> "$out/$backend.log"; then
  return 0
 else
  status=$?
  printf '[staged-diagnostic-carriers] %s failed with exit %s\n' "$backend" "$status" >&2
  tail -n 40 "$out/$backend.log" | tail -c 8192 >&2 || :
  return "$status"
 fi
}

bash tools/run_python_project_data.sh tools/check_staged_diagnostic_adoption_sources.py
bash tools/probe_staged_diagnostic_bytes.sh
bash tools/run_python_project_data.sh tools/test_staged_diagnostic_bytes.py
perl -Iperl tools/probe_staged_diagnostic_carriers.pl "$fixture" "$contract" > "$out/perl.jsonl"
run_carrier rust bash tools/run_cargo_local.sh run --manifest-path rust/Cargo.toml --locked --offline \
 --jobs 1 -p linkedspec-runtime --example probe_staged_diagnostic_carriers -- \
 "$fixture" "$contract" "$native_fixture"
run_carrier dart bash tools/run_dart_project_data.sh --packages=dart/.dart_tool/package_config.json \
 tools/probe_staged_diagnostic_carriers.dart "$fixture" "$contract" "$native_fixture"
run_carrier julia bash tools/run_julia_project_data.sh --project=julia --threads=1 --startup-file=no --history-file=no \
 tools/probe_staged_diagnostic_carriers.jl "$fixture" "$contract" "$native_fixture"
for host in puc luajit; do
 run_carrier "lua-$host" bash tools/run_lua_project_data.sh "$host" tools/probe_staged_diagnostic_carriers.lua \
  "$fixture" "$contract" "$native_fixture"
done
bash tools/run_python_project_data.sh tools/check_staged_diagnostic_carriers.py "$out" > "$out/accounting.json"
bash tools/run_python_project_data.sh tools/test_staged_diagnostic_carriers.py "$out" > "$out/falsification.json"
printf '%s\n' 'PASS: 624 normal carrier observations; 336 terminal, 240 fitting and 48 ordinary failure outcomes; capture faults and actual runtime regression rejected.'
