#!/usr/bin/env bash
set -euo pipefail

# ---- Case identity ----
export CASE_ID="${CASE_ID:-aks_crypto_mining}"

# ---- Cluster / platform ----
export PLATFORM="${PLATFORM:-kind}"
# This context is set by setup.sh for kind: kind-<clustername>
export KUBE_CONTEXT="${KUBE_CONTEXT:-kind-miner-attack}"

# ---- Attacker credential (optional) ----
# If set, k_mal() will use this token for kubectl calls.
export ATTACK_TOKEN="${ATTACK_TOKEN:-}"

# ---- Dashboard ----
export DASHBOARD_URL="${DASHBOARD_URL:-https://localhost:30007}"
export DASHBOARD_NS="${DASHBOARD_NS:-kubernetes-dashboard}"
export DASHBOARD_SA="${DASHBOARD_SA:-kubernetes-dashboard}"

# ---- Namespaces ----
export NS_BENIGN="${NS_BENIGN:-app-demo}"
export NS_PERF="${NS_PERF:-perf-test}"

# ---- Malicious workload identifiers ----
export MAL_NS="${MAL_NS:-default}"
export MAL_DEPLOY_NAME="${MAL_DEPLOY_NAME:-kube-control}"
export MAL_LABEL_KEY="${MAL_LABEL_KEY:-app}"
export MAL_LABEL_VAL="${MAL_LABEL_VAL:-monero-miner}"

# ---- Safety gates ----
# Real mining payload is NOT executed by default. Steps stay as comments/placeholders.
export MINER_IMAGE="${MINER_IMAGE:-kannix/monero-miner:latest}"
export ENABLE_MINER_PAYLOAD="${ENABLE_MINER_PAYLOAD:-0}"   # 0=disabled (default), 1=enable in isolated lab

# Cluster-wide secret listing is gated:
export ALLOW_SENSITIVE="${ALLOW_SENSITIVE:-0}"             # 0=default (lists configmaps), 1=allow secrets listing

# ---- Output ----
export RUN_RECORD_DIR="${RUN_RECORD_DIR:-./run_records}"
