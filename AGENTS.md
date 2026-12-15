# local-llm

Scripts to run local AI models on Windows from Git Bash: a Qwen LLM with llama.cpp, and
text-to-video with sound (LTX-2.5) with stable-diffusion.cpp.

- Hardware: Ryzen 7 7800X3D, 32 GB RAM, RTX 4070 Ti SUPER 16 GB VRAM.
- All settings live in `config.sh`. `serve.sh` starts llama.cpp's server (web UI on :8080),
  `ask.sh` is a smoke test, `mcp.json` gives the LLM web search (README.md).
- Video: `get-video-model.sh` downloads LTX-2.5, `video.sh prompts/NAME.txt` makes
  3 takes `videos/NAME-s<seed>.webm` (VIDEO.md); `vhs.sh` adds a VHS look with ffmpeg; `clean.sh FILE` copies an image or video without its metadata (prompt, seed, paths) for publishing. Model choices and measurements: MODELS.md.
- Image: `get-image-model.sh` downloads FLUX 3 Image Klein, `image.sh prompts/NAME.txt` makes
  `images/NAME-s<seed>.png` (IMAGE.md).
- Video editing: `get-comfyui.sh` installs ComfyUI portable (in `COMFY_DIR`) with Qwen-Image-Edit
  and Wan VACE; the method is in COMFYUI.md. Its `run_nvidia_gpu.bat` must start from its own folder.
- Keep it KISS and lean: plain bash, no extra dependencies. Prefer free/open-source tools.
  Python only as stdlib scripts run with `uv run`.
- Prompts: describe only what should be seen. A word in a negation ("never X") or in the
  negative prompt pulls or pushes that whole concept, e.g. "glass" there removed the wine glass.

## Gotchas

- With no active screen (KVM switched away), the GPU stays in power saving and the LLM runs
  ~4x slower. Before benchmarking remotely, check `nvidia-smi` `display_active`; see REMOTE.md.

- The LLM server and video generation must never run together: both need ~21 GB RAM, and
  Windows would page to the SSD. `serve.sh` and `video.sh` refuse to start; keep those guards.
- AI assistants running inside an app sandbox (e.g. the Claude desktop app) write AppData into a
  private copy. Installs that land in AppData (`uv tool install`...) must be run by the user in
  their own terminal.
- After reinstalling `duckduckgo-mcp-server`, run `./patch-mcp-nat64.sh` again (NAT64 network).
- Don't name script variables `TMP`, `TEMP`, `PATH`...: Windows programs read them (a `TMP=`
  once broke sd-cli's video saving).
- `video.sh` passes user flags after its own; sd-cli keeps the last value of a repeated flag
  (verified: `--video-frames 193` after the default 145 gave 193 frames).
