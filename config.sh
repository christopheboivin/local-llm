# Edit these, then run ./serve.sh

# Hugging Face repo:quant. Q4_K_M = 37 GB file, of which ~14 GB is the
# n-gram table that llama.cpp reads lazily from disk (keep it on an SSD).
MODEL="bartowski/Qwen4-35B-A3B-GGUF:Q4_K_M"

# Where downloaded models are cached. Put this on the 1.8 TB SSD.
# Git Bash path, e.g. /d/llm-models for D:\llm-models. Empty = llama.cpp default.
LLAMA_CACHE="/d/llm-models"

PORT=8080
CTX=32768            # context length (tokens); lower it to save VRAM

# 16 GB VRAM tuning for the MoE model:
N_CPU_MOE=20         # expert layers kept in system RAM; lower = faster, more VRAM
MOE_CACHE_MIB=2048   # VRAM cache for hot experts; raise while VRAM allows

# Qwen recommended sampling
SAMPLING="--temp 1.0 --top-p 0.95 --top-k 20 --min-p 0"
