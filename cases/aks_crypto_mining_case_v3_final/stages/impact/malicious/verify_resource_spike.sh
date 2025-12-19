#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../../env.sh"
source "$(dirname "$0")/../../../lib/util.sh"

need_cmd kubectl
need_cmd python3

start="$(ts_now)"
# No additional action; verify telemetry window only.
true
end="$(ts_now)"

res="$("$(dirname "$0")/../../../lib/verify.sh" impact.mal.verify_resource_spike)"
export RES="$res"
export START_TS="$start"
export END_TS="$end"

python3 - <<'PY'
import json,os,sys
res=json.loads(os.environ["RES"])
record={
  "case_id": os.environ.get("CASE_ID"),
  "stage": "impact",
  "kind": "malicious",
  "action": "verify_resource_spike",
  "action_id": "impact.mal.verify_resource_spike",
  "tactic": "Impact",
  "start_ts": os.environ["START_TS"],
  "end_ts": os.environ["END_TS"],
  **res
}
print(json.dumps(record, ensure_ascii=False))
PY
