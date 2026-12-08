#!/usr/bin/env bash
set -euo pipefail

report_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo_root=$(git -C "$report_dir" rev-parse --show-toplevel)
cd -- "$repo_root"

run_parent=.linkedspec-data/vendor-issues
mkdir -p -- "$run_parent"
run_dir=$(mktemp -d "$run_parent/rgx-missing-pgen-json-parser.XXXXXX")
printf 'Cargo logs: %s\n' "$run_dir"

cargo_args=(
  test -j1 --locked --offline --manifest-path rust/Cargo.toml
  -p linkedspec-runtime
  --test semantic_index_runtime_observation
  --test semantic_introspection_rust_admission
  --no-run
)
for pass in 1 2; do
  log="$run_dir/warm-$pass.log"
  if ! CARGO_LOG=cargo::core::compiler::fingerprint=info CARGO_TERM_COLOR=never \
      bash tools/run_cargo_local.sh "${cargo_args[@]}" > "$log" 2>&1; then
    printf 'Cargo pass %s failed. See %s\n' "$pass" "$log" >&2
    exit 2
  fi
  printf 'Cargo pass %s succeeded. See %s\n' "$pass" "$log"
done

second_log="$run_dir/warm-2.log"
if ! awk '/^[[:space:]]+Compiling pgen / {compiled=1} END {exit !compiled}' "$second_log"; then
  printf 'The second build reused PGEN.\n'
  exit 0
fi
if awk 'index($0,"MissingFile") && index($0,"generated/json_parser.rs") {missing=1} END {exit !missing}' "$second_log"; then
  printf 'Reproduced: the second build compiled PGEN after reporting the missing generated JSON parser.\n'
  exit 1
fi
printf 'The second build compiled PGEN with a different fingerprint diagnostic.\n' >&2
exit 2
