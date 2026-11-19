#!/usr/bin/env bash
set -euo pipefail
cd -- "$LINKEDSPEC_REPO_ROOT"
relative_run=${LINKEDSPEC_RUN_DIR#"$LINKEDSPEC_REPO_ROOT"/}
[[ "$relative_run" != "$LINKEDSPEC_RUN_DIR" ]] || exit 65
printf '%s\n' "$relative_run" > "$1"
shift
exec bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py "$@"
