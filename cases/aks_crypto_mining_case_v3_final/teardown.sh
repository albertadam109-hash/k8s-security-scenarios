#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/env.sh"
source "$(dirname "$0")/lib/util.sh"

need_cmd kubectl

echo "[INFO] Cleaning workloads"
k_mal delete deploy "${MAL_DEPLOY_NAME}" -n "${MAL_NS}" --ignore-not-found=true
k_mal delete ns "${NS_BENIGN}" --ignore-not-found=true
k_mal delete ns "${NS_PERF}" --ignore-not-found=true

echo "[INFO] Reverting Dashboard misconfig"
k delete clusterrolebinding dashboard-admin --ignore-not-found=true
k patch svc kubernetes-dashboard -n "${DASHBOARD_NS}" -p '{"spec":{"type":"ClusterIP"}}' >/dev/null 2>&1 || true

if command -v kind >/dev/null 2>&1; then
  KIND_CLUSTER_NAME="${KIND_CLUSTER_NAME:-miner-attack}"
  echo "[INFO] Deleting kind cluster: ${KIND_CLUSTER_NAME}"
  kind delete cluster --name "${KIND_CLUSTER_NAME}" >/dev/null 2>&1 || true
fi
echo "[INFO] Teardown complete."
