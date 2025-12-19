#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/env.sh"
source "$(dirname "$0")/lib/util.sh"
source "$(dirname "$0")/lib/platform/kind.sh"

need_cmd kubectl
need_cmd kind
need_cmd python3

KIND_CLUSTER_NAME="${KIND_CLUSTER_NAME:-miner-attack}"
KIND_CONFIG="${KIND_CONFIG:-$(dirname "$0")/lab/kind/kind-config.yaml}"

platform_precheck

if ! kind get clusters | grep -qx "${KIND_CLUSTER_NAME}"; then
  echo "[INFO] Creating kind cluster: ${KIND_CLUSTER_NAME}"
  kind create cluster --name "${KIND_CLUSTER_NAME}" --config "${KIND_CONFIG}"
else
  echo "[INFO] kind cluster already exists: ${KIND_CLUSTER_NAME}"
fi

# Ensure context matches kind cluster
export KUBE_CONTEXT="kind-${KIND_CLUSTER_NAME}"

echo "[INFO] Installing Kubernetes Dashboard"
kubectl --context "${KUBE_CONTEXT}" apply -f https://raw.githubusercontent.com/kubernetes/dashboard/v2.7.0/aio/deploy/recommended.yaml
kubectl --context "${KUBE_CONTEXT}" \
  wait deployment kubernetes-dashboard \
  -n "${DASHBOARD_NS}" \
  --for=condition=Available \
  --timeout=300s

kubectl --context "${KUBE_CONTEXT}" \
  wait deployment dashboard-metrics-scraper \
  -n "${DASHBOARD_NS}" \
  --for=condition=Available \
  --timeout=300s

echo "[INFO] Exposing Dashboard via NodePort 30007 (lab misconfiguration)"
kubectl --context "${KUBE_CONTEXT}" patch svc kubernetes-dashboard -n "${DASHBOARD_NS}" \
  -p '{"spec":{"type":"NodePort","ports":[{"port":443,"targetPort":8443,"nodePort":30007}]}}'

echo "[INFO] Binding cluster-admin to Dashboard serviceaccount (lab misconfiguration)"
kubectl --context "${KUBE_CONTEXT}" create clusterrolebinding dashboard-admin \
  --clusterrole=cluster-admin \
  --serviceaccount="${DASHBOARD_NS}:${DASHBOARD_SA}" \
  2>/dev/null || true

echo "[INFO] Minting Dashboard token (8h)"
ATTACK_TOKEN="$(kubectl --context "${KUBE_CONTEXT}" -n "${DASHBOARD_NS}" create token "${DASHBOARD_SA}" --duration=8h)"
echo "export ATTACK_TOKEN='${ATTACK_TOKEN}'"

echo "[INFO] Real miner payload steps are intentionally not executed."
echo "[INFO] Setup complete."
