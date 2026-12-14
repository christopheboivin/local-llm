#!/usr/bin/env bash
# Copy images or videos without their metadata before publishing. sd-cli stores the prompt, seed,
# settings and model paths (D:/llm-models/...) in every file it makes.
#   ./clean.sh videos/NAME.webm images/NAME.png ...  -> videos/NAME-clean.webm, images/NAME-clean.png
# The originals keep their metadata: that's how a take is redone (VIDEO_SEED=..., IMAGE_SEED=...).
set -euo pipefail
[ $# -gt 0 ] || { echo "usage: ./clean.sh FILE..." >&2; exit 1; }
command -v ffmpeg >/dev/null || { echo "ffmpeg not found: winget install Gyan.FFmpeg" >&2; exit 1; }

for IN in "$@"; do
  OUT="${IN%.*}-clean.${IN##*.}"
  case "${IN,,}" in
    *.png|*.jpg|*.jpeg|*.webp) CODEC=() ;;   # images: re-encoded (PNG stays lossless), text chunks dropped
    *) CODEC=(-c copy) ;;                    # videos: streams copied as they are, no quality loss
  esac
  ffmpeg -v error -y -i "$IN" -map 0 -map_metadata -1 -map_metadata:s -1 "${CODEC[@]}" \
    -fflags +bitexact -flags:v +bitexact -flags:a +bitexact "$OUT"
  echo "$OUT"
done
