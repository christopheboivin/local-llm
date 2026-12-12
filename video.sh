#!/usr/bin/env bash
# Text to video with sound (LTX-2.5). The prompt is a text file (no shell quoting) or a string:
#   ./video.sh prompts/example.txt          -> videos/example-s<seed>.webm
#   ./video.sh "a cat surfing a wave"       -> videos/<date>-s<seed>.webm
# Extra sd-cli flags go after the prompt and win over config.sh, e.g. --steps 20 -W 1280 -H 720
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh
SD="$SD_DIR/sd-cli.exe"
USAGE='usage: ./video.sh prompts/NAME.txt|"prompt" [extra sd-cli flags]'

# The LLM server (~21 GB RAM) plus LTX-2.5 exceed 32 GB: Windows would page to the SSD.
if curl -s -o /dev/null --max-time 2 "http://localhost:$PORT/health"; then
  echo "The LLM server is running on http://localhost:$PORT: stop it first (Ctrl+C in its window)." >&2
  exit 1
fi
ARG=${1:?$USAGE}
shift
[ "$VIDEO_SEED" = random ] && VIDEO_SEED=$((RANDOM * 32768 + RANDOM))
if [ -f "$ARG" ]; then
  PROMPT=$(tr '\r\n' '  ' < "$ARG")   # lines joined, so the file can be wrapped freely
  NAME=$(basename "${ARG%.*}")
else
  PROMPT=$ARG
  NAME=$(date +%Y%m%d-%H%M%S)
fi
OUT="videos/$NAME-s$VIDEO_SEED.webm"
mkdir -p videos

# First run only: the text encoder is published as bf16 (26 GB); convert it to Q8_0 (~15 GB).
BF16="$VIDEO_DIR/gemma4-12b-with-proj-ltx-2.5-bf16.safetensors"
if [ ! -f "$VIDEO_DIR/$VIDEO_LLM" ]; then
  [ -f "$BF16" ] || { echo "Model files missing: run ./get-video-model.sh" >&2; exit 1; }
  echo "First run: converting the text encoder to Q8_0 (one time, a few minutes)..."
  PART="$VIDEO_DIR/${VIDEO_LLM%.gguf}.tmp.gguf"
  "$SD" -M convert -m "$BF16" --type q8_0 -o "$PART"
  mv "$PART" "$VIDEO_DIR/$VIDEO_LLM"
  echo "Done. You can delete $BF16 to free 26 GB."
fi

echo "Output: $OUT (seed $VIDEO_SEED; same take again: VIDEO_SEED=$VIDEO_SEED ./video.sh ...)"
exec "$SD" -M vid_gen \
  --diffusion-model "$VIDEO_DIR/$VIDEO_MODEL" \
  --llm "$VIDEO_DIR/$VIDEO_LLM" \
  --vae "$VIDEO_DIR/$VIDEO_VAE" \
  --audio-vae "$VIDEO_DIR/$VIDEO_AUDIO_VAE" \
  -p "$PROMPT" -n "$VIDEO_NEG" -s "$VIDEO_SEED" \
  --steps "$VIDEO_STEPS" --cfg-scale "$VIDEO_CFG" --sampling-method euler \
  -W "$VIDEO_W" -H "$VIDEO_H" --video-frames "$VIDEO_FRAMES" --fps "$VIDEO_FPS" \
  --offload-to-cpu \
  -o "$OUT" "$@"
