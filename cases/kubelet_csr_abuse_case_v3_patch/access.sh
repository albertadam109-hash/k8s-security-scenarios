#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/env.sh"

echo "Kind cluster: ${KIND_CLUSTER_NAME}"
echo "Kube context: ${KUBE_CONTEXT}"
echo "Control-plane container: ${CP_CONTAINER_NAME}"
echo "Worker container: ${WORKER_CONTAINER_NAME}"
echo
echo "Oracle script source: lab/cp/auto-approve-with-rules.sh"
echo
echo "Run:"
echo "  ./setup.sh"
echo "  ./orchestrator_mixed.sh"
