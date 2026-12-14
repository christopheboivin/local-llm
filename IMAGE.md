# Image generation (FLUX 3 Image Klein)

Text-to-image with the same stable-diffusion.cpp as `video.sh`. Use it for stills, or to make a
first frame to animate later.

1. **Download** (once, ~10.8 GB into `IMAGE_DIR`, resumable, no login):
   ```bash
   ./get-image-model.sh
   ```
2. **Generate**: write the prompt in a text file under `prompts/`, then
   ```bash
   ./image.sh prompts/NAME.txt                    # 4 images, images/NAME-s<seed>.png
   IMAGE_SEED=123456 ./image.sh prompts/NAME.txt  # that one image again
   IMAGE_TAKES=1 ./image.sh "a cat surfing a wave"
   ./image.sh prompts/NAME.txt -W 1024 -H 1024    # extra sd-cli flags win over config.sh
   ```
   Stop `serve.sh` first, as for videos.

## Why FLUX 3 Image Klein

- The best Flux with downloadable weights (Black Forest Labs, Oct 2026). BFL's own tests put it
  ahead of FLUX.2 [klein] 9B; no independent benchmark yet. The full FLUX 3 is API-only.
- Small enough for 16 GB: a 5.6B model, about 11 GB of files at Q8_0.
- **FLUX Kommunity licence**: free for personal use, and for businesses under $5M a year.
  Apache 2.0 alternative: FLUX.2 [klein] 4B, smaller and weaker.
- Supported by stable-diffusion.cpp
  ([docs](https://github.com/leejet/stable-diffusion.cpp/blob/master/docs/models/flux3.md)):
  16 steps, `--cfg-scale 1.0`, euler.
- BFL says short prompts give generic images and runs a 9B "prompt upsampler" before the model;
  sd-cli has none, so write a full description yourself (or ask the LLM to expand it).

## Files (in `IMAGE_DIR`, `D:\llm-models\flux3-image-klein`)

| File | Size | Role |
|---|---|---|
| `flux3-image-klein-Q8_0.gguf` ([leejet](https://huggingface.co/leejet/flux-3-image-klein-GGUF)) | 6.2 GB | the image model |
| `Qwen3VL-4B-Instruct-Q8_0.gguf` ([Qwen](https://huggingface.co/Qwen/Qwen3-VL-4B-Instruct-GGUF)) | 4.3 GB | text encoder |
| `flux2-vae.safetensors` ([Comfy-Org](https://huggingface.co/Comfy-Org/Flux-2-Klein-4B)) | 0.3 GB | image decoder (the FLUX.2 VAE, which FLUX 3 uses) |

## Settings (`config.sh`)

| Variable | Default | |
|---|---|---|
| `IMAGE_W` / `IMAGE_H` | 1344 / 768 | multiples of 64, about 1 megapixel, 16:9 like the videos |
| `IMAGE_STEPS` / `IMAGE_CFG` | 16 / 1.0 | the distilled model's values |
| `IMAGE_SEED` | random | the seed goes in the file name |
| `IMAGE_TAKES` | 4 | images per run, each with a new seed |

Prompts: describe what should be seen, subject first, as for videos (VIDEO.md). There is no
negative prompt at CFG 1.

Every image stores its prompt, seed and model paths (read them with
`/d/apps/sd.cpp/sd-cli.exe -M metadata --image images/NAME.png`). Before publishing,
`./clean.sh images/NAME.png` makes `NAME-clean.png` without them, same pixels.
