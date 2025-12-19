#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../../env.sh"
source "$(dirname "$0")/../../../lib/util.sh"

echo "[INFO] action=impact.malicious.list_secrets_sim"
if [[ "${ALLOW_SENSITIVE}" != "1" ]]; then
  echo "[INFO] ALLOW_SENSITIVE=0 -> listing configmaps instead of secrets"
  k get configmaps -A >/dev/null
else
  k get secrets -A >/dev/null
fi

"$(dirname "$0")/../../../lib/verify.sh" "impact.malicious.list_secrets_sim" || true
