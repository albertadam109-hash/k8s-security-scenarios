#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
case_name="${1:-}"
if [[ -z "$case_name" ]]; then
  echo "Usage: $0 <case>" >&2
  echo "Available cases:" >&2
  ls -1 "$ROOT/cases" >&2
  exit 2
fi
case_dir="$ROOT/cases/$case_name"
[[ -d "$case_dir" ]] || { echo "[FAIL] Unknown case: $case_name" >&2; exit 2; }
cd "$case_dir"
./list_actions.sh
