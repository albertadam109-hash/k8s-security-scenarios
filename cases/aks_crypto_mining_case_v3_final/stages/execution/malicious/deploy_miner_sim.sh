#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../../env.sh"
source "$(dirname "$0")/../../../lib/util.sh"

need_cmd kubectl
need_cmd python3

start="$(ts_now)"
# Default: simulate mining using CPU stress (no real miner payload executed).
IMAGE="progrium/stress"
ARGS='["--cpu","2"]'
if [[ "${ENABLE_MINER_PAYLOAD}" == "1" ]]; then
  # Uncomment for your lab:
  # IMAGE="${MINER_IMAGE}"
  # ARGS='[]'
  :
fi

cat > /tmp/mal-deploy.yaml <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ${MAL_DEPLOY_NAME}
  namespace: ${MAL_NS}
spec:
  replicas: 3
  selector:
    matchLabels:
      ${MAL_LABEL_KEY}: ${MAL_LABEL_VAL}
  template:
    metadata:
      labels:
        ${MAL_LABEL_KEY}: ${MAL_LABEL_VAL}
    spec:
      containers:
      - name: monero-miner
        image: ${IMAGE}
        imagePullPolicy: IfNotPresent
        args: ${ARGS}
        resources:
          limits:
            cpu: "1"
            memory: "1Gi"
          requests:
            cpu: "500m"
            memory: "512Mi"
EOF

k_mal apply -f /tmp/mal-deploy.yaml >/dev/null
k_mal wait --for=condition=Available "deploy/${MAL_DEPLOY_NAME}" -n "${MAL_NS}" --timeout=300s >/dev/null

end="$(ts_now)"

res="$("$(dirname "$0")/../../../lib/verify.sh" execution.mal.deploy_miner_sim)"
export RES="$res"
export START_TS="$start"
export END_TS="$end"

python3 - <<'PY'
import json,os,sys
res=json.loads(os.environ["RES"])
record={
  "case_id": os.environ.get("CASE_ID"),
  "stage": "execution",
  "kind": "malicious",
  "action": "deploy_miner_sim",
  "action_id": "execution.mal.deploy_miner_sim",
  "tactic": "Execution",
  "start_ts": os.environ["START_TS"],
  "end_ts": os.environ["END_TS"],
  **res
}
print(json.dumps(record, ensure_ascii=False))
PY
