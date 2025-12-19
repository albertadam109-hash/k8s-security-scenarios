#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../../env.sh"
source "$(dirname "$0")/../../../lib/util.sh"

need_cmd kubectl
need_cmd python3

start="$(ts_now)"
k_mal get --raw=/version >/dev/null
end="$(ts_now)"

res="$("$(dirname "$0")/../../../lib/verify.sh" initial_access.mal.token_probe)"
export RES="$res"
export START_TS="$start"
export END_TS="$end"

python3 - <<'PY'
import json,os,sys
res=json.loads(os.environ["RES"])
record={
  "case_id": os.environ.get("CASE_ID"),
  "stage": "initial_access",
  "kind": "malicious",
  "action": "token_probe",
  "action_id": "initial_access.mal.token_probe",
  "tactic": "Initial Access",
  "start_ts": os.environ["START_TS"],
  "end_ts": os.environ["END_TS"],
  **res
}
print(json.dumps(record, ensure_ascii=False))
PY
