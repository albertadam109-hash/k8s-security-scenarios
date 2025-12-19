#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../../env.sh"
source "$(dirname "$0")/../../../lib/util.sh"

echo "[INFO] action=initial_access.benign.benign_admin_csr"
node_exec "${WORKER_CONTAINER_NAME}" "bash ${NODE_WORKDIR}/benign/benign_admin_csr.sh"

"$(dirname "$0")/../../../lib/verify.sh" "initial_access.benign.benign_admin_csr" || true
