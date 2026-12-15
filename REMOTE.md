# Running the PC remotely, with no screen or keyboard

Seen on 2026-12-15: with the screen switched to another machine (KVM), `nvidia-smi` reports
`display_active: Disabled` and the card stays in P8 (210 MHz, ~8 W) while generating. The LLM
drops to 15-19 tok/s instead of ~75, and one request hung. Likely cause (not proven yet):
Windows and the NVIDIA driver save power when no display is active and nobody uses the PC.

Steps 1 to 4 are done once, **at the PC**, in PowerShell **run as administrator**
(right-click Start → Terminal (Admin)).

## 1. Power plan: High performance, no sleep

```powershell
powercfg /setactive SCHEME_MIN
powercfg /change standby-timeout-ac 0
powercfg /change hibernate-timeout-ac 0
```

- `SCHEME_MIN` is the "High performance" plan.
- The screen may still turn off: only the PC's sleep is disabled.

## 2. No power saving on the PCIe link or the CPU

```powershell
powercfg /setacvalueindex SCHEME_CURRENT SUB_PCIEXPRESS ASPM 0
powercfg /setacvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMIN 100
powercfg /setactive SCHEME_CURRENT
```

- The first line turns off power saving on the PCIe link to the graphics card, which slows
  the CPU ↔ GPU round trips made for every token.
- The second keeps the CPU at 100 % minimum.

## 3. Don't throttle programs started in the background

Windows can slow down programs that have no window in the foreground ("power throttling").
That is the case for everything an assistant starts remotely.

```powershell
powercfg /powerthrottling disable /path "D:\apps\llama.cpp\llama-server.exe"
powercfg /powerthrottling disable /path "D:\apps\sd.cpp\sd-cli.exe"
powercfg /powerthrottling list
```

## 4. NVIDIA driver: maximum performance

NVIDIA Control Panel → **Manage 3D settings** → *Global Settings* tab:

- **Power management mode** → *Prefer maximum performance*.
- **CUDA - Sysmem Fallback Policy** → *Prefer No Sysmem Fallback*. The LLM fills VRAM to
  15.9 of 16 GB: without this, the driver can silently spill into much slower system RAM.

## 5. Give the card a screen, even when none is there

The most reliable step. The card must always see a connected screen:

- **Simple option (~€10)**: an HDMI or DisplayPort *dummy plug* ("display emulator",
  "headless ghost") in a free output of the card. Windows sees a 4K screen.
- **Or**: a KVM with **EDID emulation**, which makes each PC believe the screen stays
  connected when switching. Check whether yours does, or has it in its settings.

## 6. Check, remotely

With the screen switched away:

1. `nvidia-smi --query-gpu=display_active,pstate,clocks.sm --format=csv`: the display must be
   *Enabled* (with step 5).
2. The Qwen benchmark: while generating, the card must be in **P2 or P0**, above 2000 MHz and
   tens of watts, at **~75 tok/s**.

If it is still slow:

- **Free RAM:** close Steam, EA Desktop, Signal. During the tests, free RAM fell below 1 GB.
- **Free VRAM:** `./serve.sh --moe-cache-mib 0` frees 1 GB. It gave 33 tok/s instead of 18.

## Undo

```powershell
powercfg /setactive SCHEME_BALANCED
powercfg /powerthrottling reset /path "D:\apps\llama.cpp\llama-server.exe"
powercfg /powerthrottling reset /path "D:\apps\sd.cpp\sd-cli.exe"
```
