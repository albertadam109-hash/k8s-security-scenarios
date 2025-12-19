#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../../env.sh"
source "$(dirname "$0")/../../../lib/util.sh"

need_cmd kubectl
need_cmd python3

start="$(ts_now)"
k_mal create ns "${NS_BENIGN}" >/dev/null 2>&1 || true
k_mal create secret generic db-credentials -n "${NS_BENIGN}" \
  --from-literal=username=dbuser \
  --from-literal=password=dbpassword123 \
  >/dev/null 2>&1 || true
k_mal get secret db-credentials -n "${NS_BENIGN}" >/dev/null

end="$(ts_now)"

res="$("$(dirname "$0")/../../../lib/verify.sh" credential_access.benign.read_secret_single_ns)"
export RES="$res"
export START_TS="$start"
export END_TS="$end"

python3 - <<'PY'
import json,os,sys
res=json.loads(os.environ["RES"])
record={
  "case_id": os.environ.get("CASE_ID"),
  "stage": "credential_access",
  "kind": "benign",
  "action": "read_secret_single_ns",
  "action_id": "credential_access.benign.read_secret_single_ns",
  "tactic": "Credential Access",
  "start_ts": os.environ["START_TS"],
  "end_ts": os.environ["END_TS"],
  **res
}
print(json.dumps(record, ensure_ascii=False))
PY
