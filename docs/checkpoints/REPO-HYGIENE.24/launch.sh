#!/usr/bin/env bash
set -euo pipefail
cd -- "$LINKEDSPEC_REPO_ROOT"
relative_run=${LINKEDSPEC_RUN_DIR#"$LINKEDSPEC_REPO_ROOT"/}
[[ "$relative_run" != "$LINKEDSPEC_RUN_DIR" ]] || exit 65
printf '%s\n' "$relative_run" > "$2"
exec bash tools/run_python_project_data.sh tools/test_document_history_rollover.py --report "$1"
