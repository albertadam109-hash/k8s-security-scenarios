#!/usr/bin/env bash
set -euo pipefail

ROOT="$(dirname "$0")"
cd "$ROOT"

# Print all runnable action scripts (one per line), with stage/kind/action_id
for f in stages/*/*/*.sh; do
  stage="$(echo "$f" | cut -d/ -f2)"
  kind="$(echo "$f" | cut -d/ -f3)"
  action="$(basename "$f" .sh)"
  echo "${stage}\t${kind}\t${action}\t${f}"
done
