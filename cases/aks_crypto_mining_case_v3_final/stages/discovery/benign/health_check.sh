#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../../env.sh"
source "$(dirname "$0")/../../../lib/util.sh"

need_cmd kubectl
need_cmd python3

start="$(ts_now)"
k get nodes >/dev/null
k get pods -n kube-system >/dev/null
end="$(ts_now)"

res="$("$(dirname "$0")/../../../lib/verify.sh" discovery.benign.health_check)"
export RES="$res"
export START_TS="$start"
export END_TS="$end"

python3 - <<'PY'
import json,os,sys
res=json.loads(os.environ["RES"])
record={
  "case_id": os.environ.get("CASE_ID"),
  "stage": "discovery",
  "kind": "benign",
  "action": "health_check",
  "action_id": "discovery.benign.health_check",
  "tactic": "Discovery",
  "start_ts": os.environ["START_TS"],
  "end_ts": os.environ["END_TS"],
  **res
}
print(json.dumps(record, ensure_ascii=False))
PY
