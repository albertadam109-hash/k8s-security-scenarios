#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
for f in stages/*/*/*.sh; do
  stage="$(echo "$f" | cut -d/ -f2)"
  kind="$(echo "$f" | cut -d/ -f3)"
  action="$(basename "$f" .sh)"
  echo -e "${stage}	${kind}	${action}	${f}"
done
