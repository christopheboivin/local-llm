#!/usr/bin/env bash
# Smoke test: ./ask.sh "Your question"   (needs jq: winget install jqlang.jq)
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh
PROMPT=${1:-"Say hello in one sentence."}
jq -n --arg p "$PROMPT" '{messages:[{role:"user",content:$p}]}' \
  | curl -sf "http://localhost:$PORT/v1/chat/completions" \
      -H "Content-Type: application/json" -d @- \
  | jq -r '.choices[0].message.content, "\n--- \(.timings.predicted_per_second // "?") tok/s"' \
  || { echo "No answer from http://localhost:$PORT. Is ./serve.sh running?" >&2; exit 1; }
