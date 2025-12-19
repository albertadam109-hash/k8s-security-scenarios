#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../../env.sh"
source "$(dirname "$0")/../../../lib/util.sh"

echo "[INFO] action=initial_access.malicious.csr_forbidden_usage"
node_exec "${WORKER_CONTAINER_NAME}" "bash ${NODE_WORKDIR}/malicious/csr_forbidden_usage.sh"

"$(dirname "$0")/../../../lib/verify.sh" "initial_access.malicious.csr_forbidden_usage" || true
