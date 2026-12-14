# Edit these, then run ./serve.sh

# llama.cpp CUDA build (official win-cuda-13.5-x64 zip + cudart zip, unpacked here).
# Empty = use llama-server from PATH.
LLAMA_DIR="/d/apps/llama.cpp"

# Hugging Face repo:quant, or a local .gguf path. Which one to pick: MODELS.md.
# Q4_K_M = 37 GB file, of which ~14 GB is the n-gram table that llama.cpp
# reads lazily from disk (keep it on an SSD).
MODEL="bartowski/Qwen4-35B-A3B-GGUF:Q4_K_M"

# Where downloaded models are cached. Put this on the 1.8 TB SSD.
# Git Bash path, e.g. /d/llm-models for D:\llm-models. Empty = llama.cpp default.
LLAMA_CACHE="/d/llm-models"

PORT=8080
CTX=32768            # context length (tokens); lower it to save VRAM

# 16 GB VRAM tuning for the MoE model:
N_CPU_MOE=20         # expert layers kept in system RAM; lower = faster, more VRAM
MOE_CACHE_MIB=2048   # VRAM cache for hot experts; raise while VRAM allows

# Thinking before answering: minimal, low, medium, high (Qwen4's default) or xhigh.
# low ≈ 2x faster replies on everyday questions; pick per chat in the web UI if needed.
REASONING_EFFORT=low

# Tools from MCP servers (mcp.json: DuckDuckGo web search + page reading via uvx).
# Empty = no tools.
MCP_CONFIG="mcp.json"

# --- Video: stable-diffusion.cpp + LTX-2.5 (see VIDEO.md) ---
SD_DIR="/d/apps/sd.cpp"            # official win-cuda12 zip + cudart zip, unpacked here
VIDEO_DIR="/d/llm-models/ltx-2.5"  # filled by ./get-video-model.sh (~44 GB)
VIDEO_MODEL="ltx-2.5-22b-dev-transformer-Q4_K_M.gguf"
VIDEO_LLM="gemma4-12b-with-proj-ltx-2.5-Q8_0.gguf"   # made from the bf16 file on first ./video.sh
VIDEO_VAE="ltx-2.5-video-vae-conv-bf16.safetensors"
VIDEO_AUDIO_VAE="ltx-2.5-audio-vae-bf16.safetensors"
VIDEO_W=768 VIDEO_H=448    # multiples of 32; quick drafts. Final: 1280x720 (~3x slower)
VIDEO_FRAMES=145           # 8n+1; frames / fps = seconds: 97 = 4 s, 145 = 6 s, 241 = 10 s
VIDEO_FPS=24
VIDEO_STEPS=40             # more = follows the prompt better, slower (sd-cli's own default: 20)
VIDEO_CFG=4.5              # how strongly the prompt steers: ~3 loose, ~5 strict (colors may burn)
VIDEO_SEED=${VIDEO_SEED:-random}   # random = a new take each run; the seed goes in the file name
VIDEO_TAKES=${VIDEO_TAKES:-3}      # videos per run, each with a new seed (keep the best)
# Things to avoid in every video: quality words only. Naming objects or body parts here (face, hands...)
# pushes the model away from them. Lo-fi looks (VHS) are added afterwards with vhs.sh.
VIDEO_NEG="worst quality, low quality, blurry, jittery, distorted, artifacts"

# --- Image: stable-diffusion.cpp + FLUX 3 Image Klein, FLUX Kommunity licence (see IMAGE.md) ---
IMAGE_DIR="/d/llm-models/flux3-image-klein"  # filled by ./get-image-model.sh (~10.8 GB)
IMAGE_MODEL="flux3-image-klein-Q8_0.gguf"
IMAGE_LLM="Qwen3VL-4B-Instruct-Q8_0.gguf"   # text encoder (Qwen3-VL 4B)
IMAGE_VAE="flux2-vae.safetensors"       # the FLUX.2 VAE, which FLUX 3 uses too
IMAGE_W=1344 IMAGE_H=768   # multiples of 64, about 1 megapixel, 16:9 like the videos
IMAGE_STEPS=16             # distilled model: 16 steps, CFG 1, euler (sd.cpp docs)
IMAGE_CFG=1.0
IMAGE_SEED=${IMAGE_SEED:-random}   # random = a new image each time; the seed goes in the file name
IMAGE_TAKES=${IMAGE_TAKES:-4}      # images per run, each with a new seed (keep the best)

# Qwen recommended sampling
SAMPLING="--temp 1.0 --top-p 0.95 --top-k 20 --min-p 0"

# --- Video editing: ComfyUI + Qwen-Image-Edit + Wan VACE (see COMFYUI.md) ---
COMFY_DIR="/d/apps/ComfyUI_windows_portable"   # official portable build, unpacked by ./get-comfyui.sh
