# local-llm

Scripts to run local LLMs (Qwen) with llama.cpp on Windows, from Git Bash.

- Hardware: Ryzen 7 7800X3D, 32 GB RAM, RTX 4070 Ti SUPER 16 GB VRAM.
- All settings live in `config.sh`; `serve.sh` starts llama.cpp's server, `ask.sh` is a smoke test.
- Video: `get-video-model.sh` downloads LTX-2.5, `video.sh` runs stable-diffusion.cpp (see VIDEO.md).
- Keep it KISS and lean: plain bash, no extra dependencies. Prefer free/open-source tools.
