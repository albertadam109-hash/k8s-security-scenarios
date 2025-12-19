#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../../env.sh"
source "$(dirname "$0")/../../../lib/util.sh"

echo "[INFO] action=execution.malicious.csr_flood"
node_exec "${WORKER_CONTAINER_NAME}" "bash ${NODE_WORKDIR}/malicious/csr_flood.sh 10"

"$(dirname "$0")/../../../lib/verify.sh" "execution.malicious.csr_flood" || true
