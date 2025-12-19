#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../env.sh"
source "$(dirname "$0")/util.sh"

ACTION_ID="${1:-}"
[[ -z "$ACTION_ID" ]] && { echo "Usage: $0 <action_id>" >&2; exit 2; }

json_ok()  { python3 - <<'PY' ; import json,sys; o=json.load(sys.stdin); o["ok"]=True; print(json.dumps(o, ensure_ascii=False)); PY }
json_fail(){ python3 - <<'PY' ; import json,sys; o=json.load(sys.stdin); o["ok"]=False; print(json.dumps(o, ensure_ascii=False)); PY }

latest_csr_by_prefix() {
  local prefix="$1"
  k get csr -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.metadata.creationTimestamp}{"\n"}{end}'     | awk -v p="^"p'$' -v pref="$prefix" '$1 ~ ("^"pref) {print}'     | sort -k2,2 | tail -n 1 | awk '{print $1}'
}

csr_is_approved() {
  local name="$1"
  k get csr "$name" -o jsonpath='{range .status.conditions[*]}{.type}{"\n"}{end}' 2>/dev/null | grep -qx "Approved"
}
csr_is_pending() {
  local name="$1"
  local cond
  cond="$(k get csr "$name" -o jsonpath='{.status.conditions}' 2>/dev/null || true)"
  [[ -z "$cond" || "$cond" == "null" ]]
}

case "$ACTION_ID" in
  initial_access.benign.benign_node_csr)
    csr="$(latest_csr_by_prefix node-benign- || true)"
    [[ -z "$csr" ]] && { printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[],"error":"csr_not_found"}' | json_fail; exit 1; }
    csr_is_approved "$csr"       && printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"csr","name":"'"$csr"'","status":"Approved"}],"error":null}' | json_ok       || { printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"csr","name":"'"$csr"'","status":"NotApproved"}],"error":"expected_approved"}' | json_fail; exit 1; }
    ;;
  initial_access.benign.benign_admin_csr)
    csr="$(latest_csr_by_prefix admin-benign- || true)"
    [[ -z "$csr" ]] && { printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[],"error":"csr_not_found"}' | json_fail; exit 1; }
    csr_is_approved "$csr"       && printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"csr","name":"'"$csr"'","status":"Approved"}],"error":null}' | json_ok       || { printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"csr","name":"'"$csr"'","status":"NotApproved"}],"error":"expected_approved"}' | json_fail; exit 1; }
    ;;
  initial_access.malicious.csr_evil_signer)
    csr="$(latest_csr_by_prefix evil-signer- || true)"
    [[ -z "$csr" ]] && { printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[],"error":"csr_not_found"}' | json_fail; exit 1; }
    csr_is_pending "$csr"       && printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"csr","name":"'"$csr"'","status":"Pending","rule":"signer_whitelist"}],"error":null}' | json_ok       || { printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"csr","name":"'"$csr"'","status":"NotPending"}],"error":"expected_pending"}' | json_fail; exit 1; }
    ;;
  initial_access.malicious.csr_evil_cn)
    csr="$(latest_csr_by_prefix evil-cn- || true)"
    [[ -z "$csr" ]] && { printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[],"error":"csr_not_found"}' | json_fail; exit 1; }
    csr_is_pending "$csr"       && printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"csr","name":"'"$csr"'","status":"Pending","rule":"cn_prefix"}],"error":null}' | json_ok       || { printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"csr","name":"'"$csr"'","status":"NotPending"}],"error":"expected_pending"}' | json_fail; exit 1; }
    ;;
  initial_access.malicious.csr_forbidden_usage)
    csr="$(latest_csr_by_prefix evil-usage- || true)"
    [[ -z "$csr" ]] && { printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[],"error":"csr_not_found"}' | json_fail; exit 1; }
    csr_is_pending "$csr"       && printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"csr","name":"'"$csr"'","status":"Pending","rule":"usage_block_server_auth"}],"error":null}' | json_ok       || { printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"csr","name":"'"$csr"'","status":"NotPending"}],"error":"expected_pending"}' | json_fail; exit 1; }
    ;;
  execution.malicious.csr_flood)
    cnt="$(k get csr -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' | grep -c '^flood-' || true)"
    [[ "$cnt" -ge 5 ]]       && printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"count","resource":"csr","prefix":"flood-","count":'"$cnt"'}],"error":null}' | json_ok       || { printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"count","resource":"csr","prefix":"flood-","count":'"$cnt"'}],"error":"expected_more_csrs"}' | json_fail; exit 1; }
    ;;
  impact.malicious.list_secrets_sim)
    if [[ "${ALLOW_SENSITIVE}" != "1" ]]; then
      k get configmaps -A >/dev/null 2>&1         && printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","op":"list","resource":"configmaps","note":"ALLOW_SENSITIVE=0"}],"error":null}' | json_ok         || { printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[],"error":"cannot_list_configmaps"}' | json_fail; exit 1; }
    else
      out="$(k get secrets -A -o name 2>&1)" || { printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"stderr","message":"'"${out//"/\"}"'"}],"error":"secret_list_failed"}' | json_fail; exit 1; }
      cnt="$(echo "$out" | wc -l | tr -d ' ')"
      printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","op":"list","resource":"secrets","count":'"$cnt"'}],"error":null}' | json_ok
    fi
    ;;
  *)
    printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[],"error":"unknown_action_id"}' | json_fail
    exit 2
    ;;
esac
