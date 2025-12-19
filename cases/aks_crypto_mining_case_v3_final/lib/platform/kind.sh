#!/usr/bin/env bash
set -euo pipefail

platform_precheck() {
  command -v kind >/dev/null 2>&1 || { echo "[FAIL] kind not installed" >&2; return 1; }
  command -v kubectl >/dev/null 2>&1 || { echo "[FAIL] kubectl not installed" >&2; return 1; }
}
