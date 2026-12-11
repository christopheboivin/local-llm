#!/usr/bin/env bash
# Start an OpenAI-compatible server + web UI at http://localhost:$PORT
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh

[ -n "$LLAMA_CACHE" ] && export LLAMA_CACHE && mkdir -p "$LLAMA_CACHE"

if command -v llama-server >/dev/null; then
  BIN=(llama-server)
elif command -v llama >/dev/null; then
  BIN=(llama serve)    # newer builds ship one `llama` binary
else
  echo "llama.cpp not found. Install it: winget install llama.cpp" >&2
  exit 1
fi

exec "${BIN[@]}" -hf "$MODEL" \
  --port "$PORT" -c "$CTX" --jinja \
  -fit off -ngl 99 --n-cpu-moe "$N_CPU_MOE" --moe-cache-mib "$MOE_CACHE_MIB" \
  $SAMPLING "$@"
