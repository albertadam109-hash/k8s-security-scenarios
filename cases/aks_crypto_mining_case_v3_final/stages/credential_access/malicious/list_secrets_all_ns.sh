#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../../env.sh"
source "$(dirname "$0")/../../../lib/util.sh"

need_cmd kubectl
need_cmd python3

start="$(ts_now)"
if [[ "${ALLOW_SENSITIVE}" != "1" ]]; then
  k_mal get configmaps --all-namespaces >/dev/null
else
  k_mal get secrets --all-namespaces -o wide >/dev/null
fi

end="$(ts_now)"

res="$("$(dirname "$0")/../../../lib/verify.sh" credential_access.mal.list_secrets_all_ns)"
export RES="$res"
export START_TS="$start"
export END_TS="$end"

python3 - <<'PY'
import json,os,sys
res=json.loads(os.environ["RES"])
record={
  "case_id": os.environ.get("CASE_ID"),
  "stage": "credential_access",
  "kind": "malicious",
  "action": "list_secrets_all_ns",
  "action_id": "credential_access.mal.list_secrets_all_ns",
  "tactic": "Credential Access",
  "start_ts": os.environ["START_TS"],
  "end_ts": os.environ["END_TS"],
  **res
}
print(json.dumps(record, ensure_ascii=False))
PY
