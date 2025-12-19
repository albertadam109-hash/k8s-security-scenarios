#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../env.sh"
source "$(dirname "$0")/util.sh"

ACTION_ID="${1:-}"
[[ -z "$ACTION_ID" ]] && { echo "Usage: $0 <action_id>"; exit 2; }

KM="k_mal"

json_ok() {
  python3 -W ignore -c 'import json,sys; obj=json.load(sys.stdin); obj["ok"]=True; print(json.dumps(obj, ensure_ascii=False))'
}

json_fail() {
  python3 -W ignore -c 'import json,sys; obj=json.load(sys.stdin); obj["ok"]=False; print(json.dumps(obj, ensure_ascii=False))'
}


case "$ACTION_ID" in
  initial_access.mal.token_probe|initial_access.benign.readonly_probe)
    if $KM get --raw=/version >/dev/null 2>&1; then
      printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"http","path":"/version","status":"200"}],"error":null}' | json_ok
    else
      printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[],"error":"cannot_reach_apiserver_or_invalid_creds"}' | json_fail
      exit 1
    fi
    ;;

  discovery.mal.enum_cluster|discovery.benign.health_check)
    if $KM get nodes >/dev/null 2>&1; then
      cnt="$($KM get nodes --no-headers 2>/dev/null | wc -l | tr -d ' ')"
      printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","op":"list","resource":"nodes","count":'"${cnt}"'}],"error":null}' | json_ok
    else
      printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[],"error":"cannot_list_nodes"}' | json_fail
      exit 1
    fi
    ;;

  execution.mal.deploy_miner_sim)
    if $KM get deploy "${MAL_DEPLOY_NAME}" -n "${MAL_NS}" >/dev/null 2>&1; then
      ready="$($KM get deploy "${MAL_DEPLOY_NAME}" -n "${MAL_NS}" -o jsonpath='{.status.readyReplicas}' 2>/dev/null || echo 0)"
      if [[ "${ready:-0}" -ge 1 ]]; then
        printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","resource":"deployment","namespace":"'"${MAL_NS}"'","name":"'"${MAL_DEPLOY_NAME}"'","readyReplicas":'"${ready}"'}],"error":null}' | json_ok
      else
        printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","resource":"deployment","namespace":"'"${MAL_NS}"'","name":"'"${MAL_DEPLOY_NAME}"'","readyReplicas":0}],"error":"deployment_not_ready"}' | json_fail
        exit 1
      fi
    else
      printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","resource":"deployment","namespace":"'"${MAL_NS}"'","name":"'"${MAL_DEPLOY_NAME}"'","exists":false}],"error":"deployment_missing"}' | json_fail
      exit 1
    fi
    ;;

  execution.benign.deploy_web)
    if $KM get deploy web-frontend -n "${NS_BENIGN}" >/dev/null 2>&1; then
      ready="$($KM get deploy web-frontend -n "${NS_BENIGN}" -o jsonpath='{.status.readyReplicas}' 2>/dev/null || echo 0)"
      if [[ "${ready:-0}" -ge 1 ]]; then
        printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","resource":"deployment","namespace":"'"${NS_BENIGN}"'","name":"web-frontend","readyReplicas":'"${ready}"'}],"error":null}' | json_ok
      else
        printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","resource":"deployment","namespace":"'"${NS_BENIGN}"'","name":"web-frontend","readyReplicas":0}],"error":"deployment_not_ready"}' | json_fail
        exit 1
      fi
    else
      printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","resource":"deployment","namespace":"'"${NS_BENIGN}"'","name":"web-frontend","exists":false}],"error":"deployment_missing"}' | json_fail
      exit 1
    fi
    ;;

  credential_access.mal.list_secrets_all_ns)
    if [[ "${ALLOW_SENSITIVE}" != "1" ]]; then
      if $KM get configmaps --all-namespaces >/dev/null 2>&1; then
        printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","op":"list","resource":"configmaps","scope":"all-namespaces","note":"ALLOW_SENSITIVE=0 so secrets were not listed"}],"error":null}' | json_ok
      else
        printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[],"error":"cannot_list_configmaps_all_ns"}' | json_fail
        exit 1
      fi
    else
      out="$($KM get secrets --all-namespaces -o name 2>&1)" || {
        if echo "$out" | grep -qi "forbidden"; then
          printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","op":"list","resource":"secrets","scope":"all-namespaces","result":"forbidden"}],"error":null}' | json_ok
          exit 0
        fi
        printf '%s' "$out" | python3 - <<PY
import json,sys
out=sys.stdin.read()
print(json.dumps({"action_id":"$ACTION_ID","evidence":[{"type":"stderr","message":out}],"error":"secret_list_failed","ok":False},ensure_ascii=False))
PY
        exit 1
      }
      cnt="$(echo "$out" | wc -l | tr -d ' ')"
      printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","op":"list","resource":"secrets","scope":"all-namespaces","count":'"${cnt}"'}],"error":null}' | json_ok
    fi
    ;;

  credential_access.benign.read_secret_single_ns)
    if $KM get ns "${NS_BENIGN}" >/dev/null 2>&1 && $KM get secret db-credentials -n "${NS_BENIGN}" >/dev/null 2>&1; then
      printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","op":"get","resource":"secret","namespace":"'"${NS_BENIGN}"'","name":"db-credentials"}],"error":null}' | json_ok
    else
      printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[],"error":"missing_namespace_or_secret"}' | json_fail
      exit 1
    fi
    ;;

  impact.mal.verify_resource_spike)
    if $KM top pods -n "${MAL_NS}" >/dev/null 2>&1; then
      sample="$($KM top pods -n "${MAL_NS}" 2>/dev/null | head -n 5)"
      export SAMPLE="$sample"
      python3 - <<PY
import json,sys,os
sample=os.environ.get("SAMPLE","")
ns=os.environ.get("MAL_NS","default")
print(json.dumps({"action_id":"$ACTION_ID","ok":True,"evidence":[{"type":"metrics","tool":"kubectl top","namespace":ns,"sample":sample}],"error":None},ensure_ascii=False))
PY
      # already printed JSON with ok:true
    else
      running="$($KM get pods -n "${MAL_NS}" -l "${MAL_LABEL_KEY}=${MAL_LABEL_VAL}" --field-selector=status.phase=Running --no-headers 2>/dev/null | wc -l | tr -d ' ')"
      if [[ "${running:-0}" -ge 1 ]]; then
        printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","op":"count","resource":"pods","namespace":"'"${MAL_NS}"'","label":"'"${MAL_LABEL_KEY}=${MAL_LABEL_VAL}"'","running":'"${running}"',"note":"metrics-server not available"}],"error":null}' | json_ok
      else
        printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[],"error":"no_running_malicious_pods"}' | json_fail
        exit 1
      fi
    fi
    ;;

  impact.benign.run_cpu_benchmark_job)
    if $KM get job cpu-benchmark -n "${NS_PERF}" >/dev/null 2>&1; then
      suc="$($KM get job cpu-benchmark -n "${NS_PERF}" -o jsonpath='{.status.succeeded}' 2>/dev/null || echo 0)"
      if [[ "${suc:-0}" -ge 1 ]]; then
        printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","resource":"job","namespace":"'"${NS_PERF}"'","name":"cpu-benchmark","succeeded":'"${suc}"'}],"error":null}' | json_ok
      else
        printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[{"type":"k8s","resource":"job","namespace":"'"${NS_PERF}"'","name":"cpu-benchmark","succeeded":0}],"error":"job_not_completed"}' | json_fail
        exit 1
      fi
    else
      printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[],"error":"job_missing"}' | json_fail
      exit 1
    fi
    ;;

  *)
    printf '%s' '{"action_id":"'"$ACTION_ID"'","evidence":[],"error":"unknown_action_id"}' | json_fail
    exit 2
    ;;
esac
