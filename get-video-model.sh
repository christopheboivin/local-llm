#!/usr/bin/env bash
# Download LTX-2.5 for ./video.sh into $VIDEO_DIR (~44 GB).
# Resumable: rerun after an interruption and it continues where it stopped.
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh
mkdir -p "$VIDEO_DIR"
cd "$VIDEO_DIR"

get() {  # get URL: download to its file name, resuming a partial .part file
  local f=${1##*/}
  [ -f "$f" ] && { echo "have $f"; return; }
  echo "getting $f"
  until curl -fL --retry 10 --retry-all-errors -C - -o "$f.part" "$1"; do
    echo "retrying $f in 10 s" >&2; sleep 10
  done
  mv "$f.part" "$f"
}

# Lightricks/LTX-2.5 is gated; unsloth mirrors the same files openly.
U=https://huggingface.co/unsloth/LTX-2.5-GGUF/resolve/main
get "$U/vae/$VIDEO_VAE"
get "$U/vae/$VIDEO_AUDIO_VAE"
get "https://huggingface.co/vantagewithai/LTX-2.5-GGUF/resolve/main/dev/$VIDEO_MODEL"
# Text encoder exists only as bf16 (26 GB); ./video.sh converts it to Q8_0 once.
[ -f "$VIDEO_LLM" ] || get "$U/text_encoders/gemma4-12b-with-proj-ltx-2.5-bf16.safetensors"
echo "done: $VIDEO_DIR"
