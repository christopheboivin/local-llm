# Which model, and how to download it

Your hardware: RTX 4070 Ti SUPER (**16 GB VRAM**) + **32 GB RAM**, models on D: (~690 GB free).
Sizes below come from the Hugging Face file listings (checked 2026-12-11).

## Pick: Qwen4-35B-A3B, Q4_K_M (already set in `config.sh`)

```bash
MODEL="bartowski/Qwen4-35B-A3B-GGUF:Q4_K_M"   # 37.3 GB file
```

Why this one:

- **Newest Qwen** (Qwen4 series, Apache-2.0) with thinking mode and MTP for speculative decoding.
- **It's a mixture-of-experts (MoE) model:** only ~3B of its 35B parameters work on each token. The always-used
  parts (attention, shared expert) go on the GPU. Part of the 256 experts is kept in system RAM
  (`N_CPU_MOE`), and the CPU handles those cheaply. That's how a 37 GB file runs on a 16 GB card.
- **About 14 GB of the file is the n-gram embedding table:** 20B extra parameters, only looked up, never
  multiplied. llama.cpp maps the file and reads just the rows it needs, so most of it stays on the SSD.
  What has to live in memory is roughly 23 GB, split across 16 GB VRAM + 32 GB RAM.
- Q4_K_M is the uploader's recommended quality/size balance (90.4% same top token as full precision).

Caveat: this GGUF is **text only** (no image input).

## Alternatives

| Model (`MODEL=`) | File | Fits how | When to pick it |
|---|---|---|---|
| `bartowski/Qwen4-35B-A3B-GGUF:IQ4_XS` | 32.2 GB | GPU + RAM | Q4_K_M leaves too little RAM free; almost the same quality (89.8%) |
| `bartowski/Qwen4-35B-A3B-GGUF:Q3_K_M` | 29.7 GB | GPU + RAM | Last resort: quality drops clearly (85.9%) |
| `unsloth/Qwen3.8-27B-GGUF:UD-Q3_K_XL` | 13.1 GB | **all in VRAM** | Dense 27B model, previous generation. No RAM offload, so steady speed; ~2.5 GB left for context |
| `unsloth/Qwen3.8-27B-GGUF:UD-IQ4_XS` | 14.4 GB | all in VRAM, tight | Better quality than Q3; lower `CTX` (e.g. 8192) |

Not usable here: `Qwen3.8-Flash-Next` (66 GB even at 1-bit), and anything at Q5 or above for
Qwen4-35B-A3B (43 GB+: too much to page in from disk).

For a dense model (Qwen3.8-27B), set `N_CPU_MOE=0` in `config.sh`: it has no experts.

## How to download

The files are tens of GB, and they go to `LLAMA_CACHE` (`D:\llm-models`).

### Option A: let `serve.sh` do it (simplest)

```bash
./serve.sh
```

On first run, llama.cpp downloads `MODEL` from Hugging Face and starts serving when it's done.
Later runs reuse the cached copy (add `--offline` to skip the update check).

### Option B: download first with the `hf` CLI (resumable, shows progress)

> On this PC (2026-12-11), `hf` 2.7.0 hung at 0 bytes with no open connection (Xet transfer).
> Option A worked. The connection gives about 2.5 MB/s, so 37 GB takes roughly 4 hours either way.

No install needed, uv fetches it:

```bash
uvx --from huggingface_hub hf download bartowski/Qwen4-35B-A3B-GGUF \
  --include "Qwen4-35B-A3B-Q4_K_M.gguf" --local-dir /d/llm-models
```

Then point `config.sh` at the file:

```bash
MODEL="/d/llm-models/Qwen4-35B-A3B-Q4_K_M.gguf"
```

Rerun the same command if it gets interrupted: it picks up where it stopped. To see every
quant of a repo: https://huggingface.co/bartowski/Qwen4-35B-A3B-GGUF/tree/main

## After the first start

1. The startup log should show `CUDA0: NVIDIA GeForce RTX 4070 Ti SUPER`.
2. Run `./ask.sh` and note the tok/s.
3. Watch VRAM and RAM in Task Manager, then tune `N_CPU_MOE` / `MOE_CACHE_MIB` using the table in README.md.
4. Measured on this PC (2026-12-12): ~75 tok/s warm, VRAM 15.9 of 16.4 GB, ~22 GB RAM.
   MTP speculative decoding made it slower (see README.md), so it stays off.
5. Measured headless (2026-12-15, screen switched away by KVM, same config): 15-19 tok/s over
   3 benchmark runs, GPU in P8 at 210 MHz while generating, free RAM below 1 GB.
   `--moe-cache-mib 0` gave 33 tok/s once, then a request hung. Fix: REMOTE.md.
