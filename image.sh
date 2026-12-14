#!/usr/bin/env bash
# Text to image (FLUX 3 Image Klein). The prompt is a text file (no shell quoting) or a string:
#   ./image.sh prompts/NAME.txt           -> images/NAME-s<seed>.png, IMAGE_TAKES times
#   ./image.sh "a cat surfing a wave"     -> images/<date>-s<seed>.png
# Extra sd-cli flags go after the prompt and win over config.sh, e.g. -W 1024 -H 1024
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh
SD="$SD_DIR/sd-cli.exe"
USAGE='usage: ./image.sh prompts/NAME.txt|"prompt" [extra sd-cli flags]'

# The LLM server (~21 GB RAM) plus the image model (~11 GB) exceed 32 GB: Windows would page.
if curl -s -o /dev/null --max-time 2 "http://localhost:$PORT/health"; then
  echo "The LLM server is running on http://localhost:$PORT: stop it first (Ctrl+C in its window)." >&2
  exit 1
fi
ARG=${1:?$USAGE}
shift
[ -f "$IMAGE_DIR/$IMAGE_MODEL" ] || { echo "Model files missing: run ./get-image-model.sh" >&2; exit 1; }
[ "$IMAGE_SEED" = random ] || IMAGE_TAKES=1   # a fixed seed redoes that one image
if [ -f "$ARG" ]; then
  PROMPT=$(tr '\r\n' '  ' < "$ARG")   # lines joined, so the file can be wrapped freely
  NAME=$(basename "${ARG%.*}")
else
  PROMPT=$ARG
  NAME=$(date +%Y%m%d-%H%M%S)
fi
mkdir -p images

for i in $(seq "$IMAGE_TAKES"); do
  SEED=$IMAGE_SEED
  [ "$SEED" = random ] && SEED=$((RANDOM * 32768 + RANDOM))
  OUT="images/$NAME-s$SEED.png"
  echo "Image $i/$IMAGE_TAKES: $OUT (same image again: IMAGE_SEED=$SEED ./image.sh ...)"
  "$SD" \
    --diffusion-model "$IMAGE_DIR/$IMAGE_MODEL" \
    --llm "$IMAGE_DIR/$IMAGE_LLM" \
    --vae "$IMAGE_DIR/$IMAGE_VAE" \
    -p "$PROMPT" -s "$SEED" \
    --steps "$IMAGE_STEPS" --cfg-scale "$IMAGE_CFG" --sampling-method euler \
    -W "$IMAGE_W" -H "$IMAGE_H" \
    --offload-to-cpu \
    -o "$OUT" "$@"
done
