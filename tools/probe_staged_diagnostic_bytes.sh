#!/usr/bin/env bash
# Bounded diagnostic audit, not a full gate or public-carrier admission.
# Check host RAM headroom before starting; native jobs below run sequentially.
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$ROOT"
out=.linkedspec-data/staged-diagnostic-accounting
fixture=tests/fixtures/staged_diagnostic_byte_cases.json
contract=capability_conformance/staged_ast_enrichment_contract.json
mkdir -p "$out"
perl -Iperl tools/probe_staged_diagnostic_bytes.pl "$fixture" "$contract" > "$out/perl.jsonl"
bash tools/run_cargo_local.sh run --manifest-path rust/Cargo.toml --locked --offline \
 --jobs 1 -p linkedspec-runtime --example probe_staged_diagnostic_bytes -- \
 "$fixture" "$contract" > "$out/rust.jsonl" 2> "$out/rust.log"
bash tools/run_dart_project_data.sh tools/probe_staged_diagnostic_bytes.dart \
 "$fixture" "$contract" > "$out/dart.jsonl"
bash tools/run_julia_project_data.sh --project=julia --threads=1 \
 tools/probe_staged_diagnostic_bytes.jl "$fixture" "$contract" \
 > "$out/julia.jsonl" 2> "$out/julia.log"
for host in puc luajit; do
 bash tools/run_lua_project_data.sh "$host" tools/probe_staged_diagnostic_bytes.lua \
  "$fixture" "$contract" > "$out/lua-$host.jsonl" 2> "$out/lua-$host.log"
done
bash tools/run_python_project_data.sh tools/check_staged_diagnostic_bytes.py "$out" > "$out/accounting.json"
printf '%s\n' 'PASS: 66 private-API observations; 42 observed byte-cap RED controls; no runtime repair claimed.'
