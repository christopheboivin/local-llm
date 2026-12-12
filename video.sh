#!/usr/bin/env bash
# Text to video with sound (LTX-2.5): ./video.sh "prompt" [out.webm] [extra sd-cli flags]
# e.g. ./video.sh "a cat surfing a wave" cat.webm -W 768 -H 448 --video-frames 49
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh
SD="$SD_DIR/sd-cli.exe"

# The LLM server (~21 GB RAM) plus LTX-2.5 exceed 32 GB: Windows would page to the SSD.
if curl -s -o /dev/null --max-time 2 "http://localhost:$PORT/health"; then
  echo "The LLM server is running on http://localhost:$PORT: stop it first (Ctrl+C in its window)." >&2
  exit 1
fi
PROMPT=${1:?usage: ./video.sh "prompt" [out.webm] [extra sd-cli flags]}
shift
OUT=${1:-videos/$(date +%Y%m%d-%H%M%S).webm}
[ $# -gt 0 ] && shift
mkdir -p "$(dirname "$OUT")"

# First run only: the text encoder is published as bf16 (26 GB); convert it to Q8_0 (~13 GB).
BF16="$VIDEO_DIR/gemma4-12b-with-proj-ltx-2.5-bf16.safetensors"
if [ ! -f "$VIDEO_DIR/$VIDEO_LLM" ]; then
  [ -f "$BF16" ] || { echo "Model files missing: run ./get-video-model.sh" >&2; exit 1; }
  echo "First run: converting the text encoder to Q8_0 (one time, a few minutes)..."
  PART="$VIDEO_DIR/${VIDEO_LLM%.gguf}.tmp.gguf"
  "$SD" -M convert -m "$BF16" --type q8_0 -o "$PART"
  mv "$PART" "$VIDEO_DIR/$VIDEO_LLM"
  echo "Done. You can delete $BF16 to free 26 GB."
fi

exec "$SD" -M vid_gen \
  --diffusion-model "$VIDEO_DIR/$VIDEO_MODEL" \
  --llm "$VIDEO_DIR/$VIDEO_LLM" \
  --vae "$VIDEO_DIR/$VIDEO_VAE" \
  --audio-vae "$VIDEO_DIR/$VIDEO_AUDIO_VAE" \
  -p "$PROMPT" \
  -n "worst quality, low quality, blurry, distorted, artifacts" \
  --cfg-scale 3.0 --sampling-method euler \
  -W "$VIDEO_W" -H "$VIDEO_H" --video-frames "$VIDEO_FRAMES" --fps "$VIDEO_FPS" \
  --offload-to-cpu \
  -o "$OUT" "$@"
