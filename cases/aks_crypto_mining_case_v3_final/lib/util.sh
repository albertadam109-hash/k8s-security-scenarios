#!/usr/bin/env bash
set -euo pipefail

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || { echo "[FAIL] missing dependency: $1" >&2; return 1; }
}

ts_now() {
  python3 - <<'PY'
import datetime
print(datetime.datetime.utcnow().replace(microsecond=0).isoformat()+"Z")
PY
}

k() {
  kubectl --context "${KUBE_CONTEXT}" "$@"
}

k_mal() {
  if [[ -n "${ATTACK_TOKEN}" ]]; then
    kubectl --context "${KUBE_CONTEXT}" --token="${ATTACK_TOKEN}" "$@"
  else
    kubectl --context "${KUBE_CONTEXT}" "$@"
  fi
}
