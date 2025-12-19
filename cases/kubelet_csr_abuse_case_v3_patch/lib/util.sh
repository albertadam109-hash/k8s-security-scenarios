#!/usr/bin/env bash
set -euo pipefail

need_cmd() { command -v "$1" >/dev/null 2>&1 || { echo "[FAIL] missing dependency: $1" >&2; return 1; }; }

k() { kubectl --context "${KUBE_CONTEXT}" "$@"; }

node_exec() {
  local container="$1"; shift
  docker exec -i "${container}" bash -lc "$*"
}
