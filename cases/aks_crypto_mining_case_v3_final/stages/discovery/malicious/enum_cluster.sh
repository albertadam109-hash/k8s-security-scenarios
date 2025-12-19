#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../../env.sh"
source "$(dirname "$0")/../../../lib/util.sh"

need_cmd kubectl
need_cmd python3

start="$(ts_now)"
k_mal get nodes -o wide >/dev/null
k_mal get pods -A -o wide >/dev/null
k_mal get svc -A -o wide >/dev/null
end="$(ts_now)"

res="$("$(dirname "$0")/../../../lib/verify.sh" discovery.mal.enum_cluster)"
export RES="$res"
export START_TS="$start"
export END_TS="$end"

python3 - <<'PY'
import json,os,sys
res=json.loads(os.environ["RES"])
record={
  "case_id": os.environ.get("CASE_ID"),
  "stage": "discovery",
  "kind": "malicious",
  "action": "enum_cluster",
  "action_id": "discovery.mal.enum_cluster",
  "tactic": "Discovery",
  "start_ts": os.environ["START_TS"],
  "end_ts": os.environ["END_TS"],
  **res
}
print(json.dumps(record, ensure_ascii=False))
PY
