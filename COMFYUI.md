# Editing a video with ComfyUI (e.g. give someone big muscles)

`video.sh` invents a video from text. Here we **change an existing video** instead and keep its
motion: the person moves exactly as in the original, but looks the way we want.

## How it works

```
your clip ──► 1st frame ──► Qwen-Image-Edit ("make him very muscular") ──► edited frame ─┐
    │                                                                                    ├─► Wan VACE ──► new clip ──► + original sound
    └──────► pose of each frame (skeleton, DWPose) ──────────────────────────────────────┘
```

- **Qwen-Image-Edit** retouches one picture from a plain-language instruction.
- **Wan VACE** makes a video that looks like the edited frame (the *reference image*) and moves
  like the skeletons extracted from your clip (the *control video*).
- The skeleton keeps only the pose, not the body outline: that's what lets the body change shape.
  An outline control (Canny edges, depth) would force the original slim silhouette back.

**ComfyUI** is a free, open-source app where each step is a box (*node*) and wires carry images
between them. A set of boxes is a *workflow*; you change settings in the boxes, then press **Run**.

## Setup

```bash
./get-comfyui.sh    # ComfyUI portable + 3 extensions + ~42 GB of models, resumable
```

Start it from its own folder (the `.bat` uses relative paths), then open http://127.0.0.1:8188:

```powershell
cd D:\apps\ComfyUI_windows_portable; .\run_nvidia_gpu.bat
```

Stop `serve.sh` first when generating: like LTX, these models need the RAM and the GPU.
Newly downloaded models show up after pressing **R** in ComfyUI.

## Step by step

**0. Prepare the clip** (Wan VACE makes 81 frames at 16 fps, about 5 s, at 832x480):

```bash
ffmpeg -i my-video.mp4 -t 5 -vf "fps=16,scale=832:480:force_original_aspect_ratio=increase,crop=832:480" clip.mp4
ffmpeg -i clip.mp4 -frames:v 1 first.png
```

**1. Edit the first frame.** Workflow → Browse Templates → *Qwen Image Edit 2511 - Material
Replacement* (despite its name, the plain image-edit template).
- It warns about missing models (`qwen_image_edit_2511_fp8mixed`...): close the window, download
  nothing. We use the GGUF version of the same model.
- The big **Image Edit (Qwen-Image 2511)** box is a group of boxes: open it with the icon at its
  top right. Inside, replace **Load Diffusion Model** with **Unet Loader (GGUF)** (double-click
  the canvas, type "gguf") set to `qwen-image-edit-2511-Q4_K_M.gguf`, and wire its MODEL output
  where the old box was connected. Go back with the breadcrumb at the top left.
- Set **enable_turbo_mode** to true (the 4-step LoRA: 4 steps instead of 40).
- Load `first.png` in the first **Load Image** box and delete the link to `image2` (it's for a
  second reference picture).
- Prompt, e.g. `Make the man extremely muscular, like a bodybuilder, with huge arms and chest.
  Keep his face, clothes, pose, background and lighting unchanged.`
- Run. Retry with another seed until you like it; it lands in `ComfyUI/output`.

**2. Carry it over the video.** Workflow → Browse Templates → *Wan2.1 VACE Control Video*.
- Close the missing-models window again (it wants the fp16 versions).
- In the **14B** group, replace **Load Diffusion Model** with **Unet Loader (GGUF)** set to
  `Wan2.1_14B_VACE-Q4_K_M.gguf`. Leave the **1.3B** group bypassed (purple).
- **Load CLIP** (the active one, `umt5_xxl_fp16`): pick `umt5_xxl_fp8_e4m3fn_scaled.safetensors`.
- **Load Video**: `clip.mp4`. **Load Image** (reference): your edited frame.
- The control video goes through a bypassed **Canny** box, so the raw frames would be used and
  bring the slim body back. Replace it with **DWPose Estimator** (from comfyui_controlnet_aux):
  `GetVideoComponents` images → DWPose → `control_video` of **WanVaceToVideo**. It turns each
  frame into a skeleton.
- **WanVaceToVideo**: width 832, height 480, length 81.
- Prompt: describe the edited result, e.g. `A very muscular bodybuilder man ...`.
- The CausVid speed-up LoRA is on (strength 0.3), hence steps 4 and cfg 1 in the KSampler. If
  the result is poor, bypass it (select it, Ctrl+B) and use steps 20, cfg 6 (about 5x slower).

**3. Put the original sound back** (Wan makes no sound):

```bash
ffmpeg -i ComfyUI_00001_.mp4 -i clip.mp4 -map 0:v -map 1:a -c:v copy -shortest result.mp4
```

## Learn more

- ComfyUI's own tutorials: https://docs.comfy.org (Wan VACE: `tutorials/video/wan/vace`).
- Each template has notes (yellow boxes) explaining its settings.

Only edit people who agree: changing someone's body without their consent is a deepfake.
