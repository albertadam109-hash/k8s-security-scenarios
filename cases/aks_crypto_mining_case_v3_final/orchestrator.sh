#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/env.sh"
source "$(dirname "$0")/lib/util.sh"

need_cmd python3
need_cmd kubectl

KROOT="$(dirname "$0")"
KIND_RUN="malicious"
REPEAT="1"
RANDOMIZE="0"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --kind) KIND_RUN="$2"; shift 2;;
    --repeat) REPEAT="$2"; shift 2;;
    --random) RANDOMIZE="1"; shift 1;;
    *) echo "Unknown arg: $1"; exit 2;;
  esac
done

# Stage order fixed (aligns with your ATT&CK stage table)
STAGES=(initial_access discovery execution credential_access impact)

actions_for() {
  local stage="$1"
  python3 - <<PY
import yaml,os
with open(os.path.join("${KROOT}","manifest.yaml"),"r",encoding="utf-8") as f:
  m=yaml.safe_load(f)
acts=m["stages"].get("${stage}",{}).get("${KIND_RUN}",[])
for a in acts: print(a)
PY
}

run_once() {
  echo "[INFO] Running chain kind=${KIND_RUN}"
  for stage in "${STAGES[@]}"; do
    mapfile -t actions < <(actions_for "$stage")
    if [[ "${#actions[@]}" -eq 0 ]]; then
      continue
    fi
    if [[ "${RANDOMIZE}" == "1" ]]; then
      mapfile -t actions < <(printf "%s\n" "${actions[@]}" | shuf)
    fi
    for action in "${actions[@]}"; do
      script="${KROOT}/stages/${stage}/${KIND_RUN}/${action}.sh"
      [[ -x "$script" ]] || { echo "[FAIL] Missing script: $script" >&2; exit 1; }
      "$script"
    done
  done
}

for i in $(seq 1 "${REPEAT}"); do
  run_once
done
