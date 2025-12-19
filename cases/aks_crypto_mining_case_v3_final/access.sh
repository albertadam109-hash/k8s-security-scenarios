#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/env.sh"

echo "Dashboard URL: ${DASHBOARD_URL}"
echo "To run malicious chain:"
echo "  export ATTACK_TOKEN='...'"
echo "  ./orchestrator.sh --kind malicious"
echo "To run benign chain:"
echo "  ./orchestrator.sh --kind benign"
echo "Sensitive action gate (secrets across all namespaces):"
echo "  export ALLOW_SENSITIVE=1"
echo "Real miner payload gate (only your lab):"
echo "  export ENABLE_MINER_PAYLOAD=1"
