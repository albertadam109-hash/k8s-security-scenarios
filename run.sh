#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"

case_name="${1:-}"
[[ -z "$case_name" ]] && {
  echo "Usage: $0 <case> [-- <args passed to case/orchestrator.sh>]" >&2
  echo "Available cases:" >&2
  ls -1 "$ROOT/cases" >&2
  exit 2
}
shift || true

case_dir="$ROOT/cases/$case_name"
[[ -d "$case_dir" ]] || { echo "[FAIL] Unknown case: $case_name" >&2; exit 2; }

# If user includes a literal --, drop it.
if [[ "${1:-}" == "--" ]]; then shift; fi

cd "$case_dir"
exec ./orchestrator.sh "$@"
