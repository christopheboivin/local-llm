#!/usr/bin/env bash
# Install ComfyUI (portable, NVIDIA) with the nodes and models for editing videos (~44 GB):
# Qwen-Image-Edit retouches one frame, Wan VACE carries it over the whole clip (COMFYUI.md).
# Resumable: rerun after an interruption and it continues where it stopped.
# Models download 4 at a time: one connection gets ~1.2 MB/s here, several fill the line (~2.5 MB/s).
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh
APPS=$(dirname "$COMFY_DIR")
mkdir -p "$APPS"

get() {  # get URL DIR: download into DIR under its file name, resuming a partial .part file
  local f="$2/${1##*/}"
  [ -f "$f" ] && { echo "have $f"; return; }
  echo "getting $f"
  mkdir -p "$2"
  until curl -fsSL --retry 10 --retry-all-errors -C - -o "$f.part" "$1"; do
    echo "retrying $f in 10 s" >&2; sleep 10
  done
  mv "$f.part" "$f"
}

# 1. ComfyUI itself: official portable build, with its own Python (nothing lands in AppData).
if [ ! -d "$COMFY_DIR" ]; then
  get https://github.com/Comfy-Org/ComfyUI/releases/download/v0.48.0/ComfyUI_windows_portable_nvidia.7z "$APPS"
  echo "unpacking..."
  (cd "$APPS" && /c/Windows/System32/tar.exe -xf ComfyUI_windows_portable_nvidia.7z)
  rm "$APPS/ComfyUI_windows_portable_nvidia.7z"
fi
PY="$COMFY_DIR/python_embeded/python.exe"
C="$COMFY_DIR/ComfyUI"

# 2. Extra nodes: GGUF models, pose extraction, loading and saving videos.
for repo in city96/ComfyUI-GGUF Fannovel16/comfyui_controlnet_aux Kosinkadink/ComfyUI-VideoHelperSuite; do
  d="$C/custom_nodes/${repo#*/}"
  [ -d "$d" ] || git clone --depth 1 "https://github.com/$repo" "$d"
  "$PY" -s -m pip install -q -r "$d/requirements.txt"
done

# 3. Models, image editing first so it's usable sooner. Progress: du -sh "$COMFY_DIR/ComfyUI/models"/*
HF=https://huggingface.co
QI=$HF/Comfy-Org/Qwen-Image_ComfyUI/resolve/main/split_files
W=$HF/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files
M="$C/models"
# Image edit: Qwen-Image-Edit-2511 + its 4-step speed-up.
get $HF/unsloth/Qwen-Image-Edit-2511-GGUF/resolve/main/qwen-image-edit-2511-Q4_K_M.gguf "$M/diffusion_models" &
get $QI/text_encoders/qwen_2.5_vl_7b_fp8_scaled.safetensors "$M/text_encoders" &
get $QI/vae/qwen_image_vae.safetensors "$M/vae" &
get $HF/lightx2v/Qwen-Image-Edit-2511-Lightning/resolve/main/Qwen-Image-Edit-2511-Lightning-4steps-V1.0-bf16.safetensors "$M/loras" &
wait
# Video: Wan 2.1 VACE 14B follows the original motion and the edited frame; CausVid: 4 steps instead of 20.
get $HF/QuantStack/Wan2.1_14B_VACE-GGUF/resolve/main/Wan2.1_14B_VACE-Q4_K_M.gguf "$M/diffusion_models" &
get $W/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors "$M/text_encoders" &
get $W/vae/wan_2.1_vae.safetensors "$M/vae" &
get $HF/Kijai/WanVideo_comfy/resolve/main/Wan21_CausVid_14B_T2V_lora_rank32.safetensors "$M/loras" &
wait
echo "done: start ComfyUI with $COMFY_DIR/run_nvidia_gpu.bat"
