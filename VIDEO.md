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
3. **Generate:** write the prompt in a text file under `prompts/`, then
   ```bash
   ./video.sh prompts/example.txt
   ```
   It makes 3 takes, `videos/example-s<seed>.webm` (video + sound), one per seed. The first run also converts
   the text encoder to Q8_0 once (26 GB bf16 to ~15 GB). After that you can delete the bf16 file.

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
| `VIDEO_W` / `VIDEO_H` | 768 / 448 | multiples of 32; quick drafts. Final: 1280 / 720 (~3x slower) |
| `VIDEO_FRAMES` | 145 | must be 8n+1; frames / fps = seconds (97 = 4 s, 145 = 6 s, 241 = 10 s) |
| `VIDEO_FPS` | 24 | |
| `VIDEO_STEPS` | 40 | more = follows the prompt better, slower |
| `VIDEO_CFG` | 4.5 | how strongly the prompt steers: ~3 loose, ~5 strict |
| `VIDEO_SEED` | random | a new take each run; the seed goes in the file name |
| `VIDEO_TAKES` | 3 | videos per run, each with a new seed; a fixed `VIDEO_SEED` makes one |
| `VIDEO_NEG` | worst quality, blurry... | quality words only: an object or body part named here gets pushed out of the video |

Extra `sd-cli` flags go after the prompt and win over `config.sh` for that run:

```bash
./video.sh prompts/example.txt -W 1280 -H 720      # final quality
VIDEO_SEED=960291159 ./video.sh prompts/example.txt # same take again (seed from the file name)
VIDEO_TAKES=1 ./video.sh prompts/example.txt       # a single take
./video.sh "a cat surfing a wave"                   # quick one-liner, no file
```

## Writing prompts

One file per idea in `prompts/` (only `example.txt` is tracked by git). Lines are joined, so wrap
freely, and quotes or apostrophes need no escaping.

One flowing paragraph in the present tense, 4-8 sentences, each adding a concrete visual or sound
detail ([prompting guide][guide]). Lightricks orders it shot, scene, action, characters, camera,
audio, but with our Q4 model that lost the character (a man in a field, two women by a car): put
**who** first, as in the prompts that worked.

1. **Who**: age, hair, clothes, features. Show emotion with the body (raised brows, a laugh in the
   voice), not with words like "happy".
2. **Action**, in order from start to end, with the pauses written in ("he pauses"): the model
   adds none by itself. Few, simple, plausible moves; busy scenes give artifacts.
3. **Camera and framing**, with the shot sizes Lightricks uses: wide shot, medium shot, medium
   close-up, close-up. Say how the subject looks after the move: "pushes in from a wide shot to a
   medium shot of him from the waist up, both hands in frame". A close-up crops the hands, so a
   gesture there gets lost. Skip "cowboy shot" (plan américain): the word may bring cowboys.
4. **Look and setting**: "American TV commercial", "home video, handheld" (VHS: use `vhs.sh`);
   place, time of day, one consistent light.
5. **Audio**, last: name the three layers, voice, sound effects tied to visible things (the chair
   creaks), ambience, and which one sits on top ("his voice clear over quiet porch ambience").

**Fixing a take you like**: keep its seed (`VIDEO_SEED=... ./video.sh`) and change one thing at a
time. A few changed words keep the same scene (a hat added, amber whisky); a rewritten prompt gives
a different video, and several changes at once hide which one broke what.

**Speech**: in quotes, in the language spoken ("says in French"), written as it should be heard:
the model doesn't translate. Split a line into short phrases with one acting cue between them
(pause, glance, gesture): a whole sentence comes out recited ([dialogue guide][dialogue], LTX-2.3).
**Music** can drown the voice or turn into a song: leave it out of the prompt and add it afterwards
with ffmpeg ([audio guide][audio]).

Our own findings (not from Lightricks): a short prompt leaves the seed in charge (a 4-line prompt
gave a red cartoon on a tray); "never X" and the negative prompt pull or push the whole concept X;
"1950s rock and roll music" gave singing over the whole clip (removing that line alone fixed it); a hand that leaves the frame or holds
an object can't also do a gesture (a glass vanished when the same hand raised a thumb).
Video generation is partly luck: each run makes 3 takes (a new seed each), keep the best. Every
video stores its prompt, settings and model paths: `ffprobe -v error -show_entries format_tags videos/NAME.webm`.
Before publishing, `./clean.sh videos/NAME.webm` makes `NAME-clean.webm` without them (streams copied as is).
If an action is skipped, say it more plainly, or raise `VIDEO_CFG` a little. Lightricks' own
example guides the picture at 3.0 and the sound at 7.0; sd-cli has one `--cfg-scale` for both.
Handy: ask the LLM (`./serve.sh`, before stopping it) to turn a rough idea into a prompt in this order.

[guide]: https://docs.ltx.io/open-source-model/usage-guides/prompting-guide
[dialogue]: https://ltx.io/blog/directing-dialogue-and-acting
[audio]: https://ltx.io/blog/audio-in-ai-video-generation

## VHS look (`vhs.sh`)

LTX doesn't really know the VHS look from the prompt. Generate a clean video, then:

```bash
./vhs.sh videos/NAME-s<seed>.webm    # -> videos/NAME-s<seed>-vhs.mp4, takes seconds
```

It softens the picture with halos, smears the colors sideways, adds grain and scan lines, and
gives the sound a tape bandwidth with a little hiss. Needs ffmpeg (`winget install Gyan.FFmpeg`).
The tuning is in the filter lines of `vhs.sh`, one comment per step.

Stop the LLM server first: together they need more than 32 GB of RAM, and Windows would
then write to its pagefile on the SSD non-stop. `video.sh` refuses to start while it runs.

Out of memory? Add `--vae-tiling` (decodes the video in tiles), lower the resolution or frames.
