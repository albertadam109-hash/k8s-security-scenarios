#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/env.sh"
need_cmd kind
echo "[INFO] Deleting kind cluster: ${KIND_CLUSTER_NAME}"
kind delete cluster --name "${KIND_CLUSTER_NAME}" >/dev/null 2>&1 || true
echo "[INFO] Teardown complete."
