#!/usr/bin/env bash
# GENERATED-ARTIFACTS: inspect the index, never just ignore rules or file sizes.
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$ROOT"
exec env PYTHONDONTWRITEBYTECODE=1 python3 tools/check_generated_artifacts.py
