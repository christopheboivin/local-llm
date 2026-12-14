#!/usr/bin/env bash
# Download FLUX 3 Image Klein for ./image.sh into $IMAGE_DIR (~10.8 GB, no login).
# Resumable: rerun after an interruption and it continues where it stopped.
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh
mkdir -p "$IMAGE_DIR"
cd "$IMAGE_DIR"

get() {  # get URL: download to its file name, resuming a partial .part file
  local f=${1##*/}
  [ -f "$f" ] && { echo "have $f"; return; }
  echo "getting $f"
  until curl -fL --retry 10 --retry-all-errors -C - -o "$f.part" "$1"; do
    echo "retrying $f in 10 s" >&2; sleep 10
  done
  mv "$f.part" "$f"
}

# The official repo is gated; the stable-diffusion.cpp author's GGUF is open.
get "https://huggingface.co/leejet/flux-3-image-klein-GGUF/resolve/main/$IMAGE_MODEL"
get "https://huggingface.co/Qwen/Qwen3-VL-4B-Instruct-GGUF/resolve/main/$IMAGE_LLM"
get "https://huggingface.co/Comfy-Org/Flux-2-Klein-4B/resolve/main/split_files/vae/$IMAGE_VAE"
echo "done: $IMAGE_DIR"
