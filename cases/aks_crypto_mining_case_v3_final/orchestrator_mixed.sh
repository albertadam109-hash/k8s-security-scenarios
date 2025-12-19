\
#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/env.sh"
source "$(dirname "$0")/lib/util.sh"

need_cmd kubectl
need_cmd sed
need_cmd awk

ROOT="$(cd "$(dirname "$0")" && pwd)"
SEQ_FILE="${1:-${ROOT}/sequence.yaml}"

if [[ ! -f "${SEQ_FILE}" ]]; then
  echo "[FAIL] sequence file not found: ${SEQ_FILE}" >&2
  exit 1
fi

# This parser expects sequence.yaml entries in the compact form:
#   - {stage: xxx, kind: yyy, action: zzz}
# It avoids requiring PyYAML on the host.
step_no=0
while IFS= read -r line; do
  # keep only lines that look like "- {stage: ..., kind: ..., action: ...}"
  [[ "$line" =~ ^[[:space:]]*-[[:space:]]*\{ ]] || continue

  stage="$(echo "$line"  | sed -n 's/.*stage:[[:space:]]*\([^,}]*\).*/\1/p' | tr -d ' ' )"
  kind="$(echo "$line"   | sed -n 's/.*kind:[[:space:]]*\([^,}]*\).*/\1/p'  | tr -d ' ' )"
  action="$(echo "$line" | sed -n 's/.*action:[[:space:]]*\([^,}]*\).*/\1/p'| tr -d ' ' )"

  if [[ -z "${stage}" || -z "${kind}" || -z "${action}" ]]; then
    echo "[FAIL] cannot parse sequence line: $line" >&2
    exit 2
  fi

  script="${ROOT}/stages/${stage}/${kind}/${action}.sh"
  if [[ ! -x "${script}" ]]; then
    echo "[FAIL] missing or not executable: ${script}" >&2
    exit 1
  fi

  step_no=$((step_no+1))
  bash "${script}"
done < "${SEQ_FILE}"

if [[ "${step_no}" -eq 0 ]]; then
  echo "[FAIL] no steps found in sequence file: ${SEQ_FILE}" >&2
  exit 1
fi
