#!/usr/bin/env bash
# Start an OpenAI-compatible server + web UI at http://localhost:$PORT
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh

[ -n "$LLAMA_CACHE" ] && export LLAMA_CACHE && mkdir -p "$LLAMA_CACHE"
[ -n "$LLAMA_DIR" ] && export PATH="$LLAMA_DIR:$PATH"

if command -v llama-server >/dev/null; then
  BIN=(llama-server)
elif command -v llama >/dev/null; then
  BIN=(llama serve)    # newer builds ship one `llama` binary
else
  echo "llama.cpp not found: check LLAMA_DIR in config.sh (see README)" >&2
  exit 1
fi

case "$MODEL" in
  *.gguf) SRC=(-m "$MODEL") ;;   # local file
  *)      SRC=(-hf "$MODEL") ;;  # Hugging Face repo:quant, downloaded on first run
esac

EXTRA=()
[ -n "$REASONING_EFFORT" ] && EXTRA+=(--reasoning-effort "$REASONING_EFFORT")
[ -n "$MCP_CONFIG" ] && EXTRA+=(--mcp-servers-config "$MCP_CONFIG")

exec "${BIN[@]}" "${SRC[@]}" \
  --port "$PORT" -c "$CTX" --jinja \
  -fit off -ngl 99 --n-cpu-moe "$N_CPU_MOE" --moe-cache-mib "$MOE_CACHE_MIB" \
  $SAMPLING "${EXTRA[@]}" "$@"
