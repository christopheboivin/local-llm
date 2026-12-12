# Video generation (LTX-2.5 with sound)

Text-to-video with an audio track, on the same PC (16 GB VRAM, 32 GB RAM), with
[stable-diffusion.cpp](https://github.com/leejet/stable-diffusion.cpp): llama.cpp's sibling
for image/video models. Native binary, CUDA, no Python.

## Setup

1. **Install stable-diffusion.cpp** (done: build master-1231-d813f43): from
   https://github.com/leejet/stable-diffusion.cpp/releases unzip both
   `sd-master-XXXX-bin-win-cuda12-x64.zip` and `cudart-sd-bin-win-cu12-x64.zip` into
   `D:\apps\sd.cpp` (`SD_DIR` in `config.sh`).
2. **Download the model** (~44 GB, resumable, rerun to continue):
   ```bash
   ./get-video-model.sh
   ```
   Check progress, speed and time left from another terminal:
   ```bash
   ./download-status.sh
   ```
3. **Generate:**
   ```bash
   ./video.sh "A wide aerial shot of a red vintage convertible on a coastal cliff road at sunset, waves crashing below"
   ```
   The result goes to `videos/<date>.webm` (video + sound). The first run also converts the text
   encoder to Q8_0 once (26 GB bf16 to ~13 GB). After that you can delete the bf16 file.

## Why LTX-2.5

- Newest of the video models stable-diffusion.cpp supports (Lightricks, Aug 2026). Generates
  **sound together with the picture**, at 720p and 24 fps.
- 22B transformer, Q4_K_M (15.7 GB). It doesn't fit next to everything else in 16 GB VRAM, so
  `--offload-to-cpu` keeps weights in RAM and moves each part to the GPU when it's needed.
  stable-diffusion.cpp says this saves VRAM without slowing generation down.
- Lighter alternative if it's too slow or runs out of memory: Wan2.2 TI2V 5B (~13 GB in all,
  fits entirely in VRAM, no sound).

## Files (in `VIDEO_DIR`, `D:\llm-models\ltx-2.5`)

| File | Size | Role |
|---|---|---|
| `ltx-2.5-22b-dev-transformer-Q4_K_M.gguf` ([vantagewithai](https://huggingface.co/vantagewithai/LTX-2.5-GGUF)) | 15.7 GB | the video model |
| `gemma4-12b-with-proj-ltx-2.5-bf16.safetensors`, converted to `...-Q8_0.gguf` | 26.3 to ~13 GB | text encoder (LTX's own Gemma 4; stock Gemma 4 won't work) |
| `ltx-2.5-video-vae-conv-bf16.safetensors` | 1.5 GB | video decoder (the `conv` one; the default VAE isn't supported) |
| `ltx-2.5-audio-vae-bf16.safetensors` | 0.4 GB | audio decoder |

The official repo [Lightricks/LTX-2.5](https://huggingface.co/Lightricks/LTX-2.5) asks you to log in and accept
its license. The script downloads the same files from the open
[unsloth/LTX-2.5-GGUF](https://huggingface.co/unsloth/LTX-2.5-GGUF) mirror. The **LTX-2 license
still applies**: read it on the Lightricks page before using the videos.

## Settings (`config.sh`)

| Variable | Default | Notes |
|---|---|---|
| `VIDEO_W` / `VIDEO_H` | 1280 / 720 | multiples of 32; lower = faster, less memory |
| `VIDEO_FRAMES` | 121 | must be 8n+1; 121 = 5 s at 24 fps |
| `VIDEO_FPS` | 24 | |

Extra `sd-cli` flags go after the output name, e.g. a quick low-res test:

```bash
./video.sh "a cat surfing a wave" cat.webm -W 768 -H 448 --video-frames 49
```

Stop the LLM server first: together they need more than 32 GB of RAM, and Windows would
then write to its pagefile on the SSD non-stop. `video.sh` refuses to start while it runs.

Out of memory? Add `--vae-tiling` (decodes the video in tiles), lower the resolution or frames.
