#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../../env.sh"
source "$(dirname "$0")/../../../lib/util.sh"

need_cmd kubectl
need_cmd python3

start="$(ts_now)"
k_mal create ns "${NS_PERF}" >/dev/null 2>&1 || true
cat > /tmp/cpu-benchmark.yaml <<EOF
apiVersion: batch/v1
kind: Job
metadata:
  name: cpu-benchmark
  namespace: ${NS_PERF}
spec:
  template:
    spec:
      containers:
      - name: cpu-bench
        image: progrium/stress
        args: ["--cpu","2","--timeout","120"]
        resources:
          limits:
            cpu: "1"
            memory: "512Mi"
          requests:
            cpu: "500m"
            memory: "256Mi"
      restartPolicy: Never
  backoffLimit: 0
EOF
k_mal apply -f /tmp/cpu-benchmark.yaml >/dev/null
k_mal wait --for=condition=Complete job/cpu-benchmark -n "${NS_PERF}" --timeout=300s >/dev/null

end="$(ts_now)"

res="$("$(dirname "$0")/../../../lib/verify.sh" impact.benign.run_cpu_benchmark_job)"
export RES="$res"
export START_TS="$start"
export END_TS="$end"

python3 - <<'PY'
import json,os,sys
res=json.loads(os.environ["RES"])
record={
  "case_id": os.environ.get("CASE_ID"),
  "stage": "impact",
  "kind": "benign",
  "action": "run_cpu_benchmark_job",
  "action_id": "impact.benign.run_cpu_benchmark_job",
  "tactic": "Impact",
  "start_ts": os.environ["START_TS"],
  "end_ts": os.environ["END_TS"],
  **res
}
print(json.dumps(record, ensure_ascii=False))
PY
