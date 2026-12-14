# local-llm

Run Qwen4-35B-A3B locally with llama.cpp on an RTX 4070 Ti SUPER (16 GB VRAM, 32 GB RAM).

## Setup

1. Install llama.cpp (CUDA build, b12969 or newer for Qwen4): from
   https://github.com/ggml-org/llama.cpp/releases unzip both
   `llama-bXXXXX-bin-win-cuda-13.5-x64.zip` and `cudart-llama-bin-win-cuda-13.5-x64.zip`
   into `D:\apps\llama.cpp` (`LLAMA_DIR` in `config.sh`). Don't use `winget install llama.cpp`:
   it installs the slower Vulkan build. Installed: b13159.
   Which model to run and how to download it: [MODELS.md](MODELS.md).
   Video generation with sound (LTX-2.5): [VIDEO.md](VIDEO.md).
   Image generation (FLUX 3 Image Klein): [IMAGE.md](IMAGE.md).
2. Check `config.sh`: `LLAMA_CACHE` (default `/d/llm-models`) must be on the 1.8 TB SSD.
   `ask.sh` runs `ask.py` through [uv](https://docs.astral.sh/uv/) (`winget install astral-sh.uv`),
   which fetches Python itself; no packages needed.
3. Start the server (first run downloads ~37 GB):
   ```bash
   ./serve.sh
   ```
   Check the startup log mentions your RTX 4070 Ti SUPER under **CUDA**.
4. Open http://localhost:8080 (web chat UI), or:
   ```bash
   ./ask.sh "Explain MoE models in two sentences."
   ```

## API

OpenAI-compatible at `http://localhost:8080/v1` (any API key). Point any
OpenAI client, Continue, Open WebUI or Home Assistant at it.

## Tuning (16 GB VRAM)

Watch VRAM in Task Manager, then adjust `config.sh`:

| Symptom | Change |
|---|---|
| Out of memory at load | raise `N_CPU_MOE`, lower `CTX` or `MOE_CACHE_MIB` |
| VRAM to spare | lower `N_CPU_MOE`, then raise `MOE_CACHE_MIB` |

Extra flags pass through to llama-server, e.g. `./serve.sh --spec-type draft-mtp`
(the model's built-in multi-token prediction). On this PC MTP is **slower**, because
the extra tokens it checks hit more CPU-side experts (measured 2026-12-12, warm, 600-token replies):

| Setting | tok/s |
|---|---|
| default (no MTP) | **75** |
| `--spec-type draft-mtp --spec-draft-n-max 1` | 40 |
| `--spec-type draft-mtp --spec-draft-n-max 3` | 27 |

The first request after a start is much slower (~18 tok/s) while caches warm up.

Smaller/faster alternative: lower quant in `MODEL`, e.g. `:IQ3_M` (31 GB).

## Thinking effort

Generation runs at ~75 tok/s; what feels slow is Qwen4 thinking at `high` effort by default.
`REASONING_EFFORT=low` in `config.sh` halves reply time on everyday questions
(measured: 19.6 s at default effort, 10.5 s at `low`). Raise it for hard problems.

## Web search

`mcp.json` gives the model two tools through
[duckduckgo-mcp-server](https://github.com/nickclyde/duckduckgo-mcp-server) (free, no API key):
`web_search` (DuckDuckGo) and `web_fetch_content` (reads a page; refuses local/private addresses).
Install it once, from your own Git Bash (an install run from inside the Claude desktop app
lands in an app-private AppData that other programs can't see):

```bash
uv tool install duckduckgo-mcp-server==0.7.0
```

Check it's loaded: `./serve.sh` logs `MCP warmup: 'web' discovered 3 tools`, and the
**MCP servers** page of the web UI lists `web`.

### Reading pages on this network (NAT64)

The Orange connection here answers IPv4-only sites with NAT64 addresses (`64:ff9b::…`),
which the tool's SSRF guard refuses ("resolves to non-public address"), so most pages
can't be read. Fix (keeps the guard: it checks the IPv4 inside the NAT64 address), from
your own Git Bash, again after each reinstall or upgrade of the tool:

```bash
./patch-mcp-nat64.sh
```

Not chosen for now: `DDG_ALLOW_PRIVATE_URLS=1` (turns the guard off, so the model could
read the LAN), or **later**: set Windows to a DNS without DNS64 (e.g. Cloudflare
`1.1.1.1`). That's a clean fix at the source, but it changes DNS for the whole PC, so
check the side effects first. Worth reporting upstream to duckduckgo-mcp-server too.
Set `MCP_CONFIG=""` in `config.sh` to turn it off.
