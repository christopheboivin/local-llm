#!/usr/bin/env bash
# Progress of ./get-video-model.sh: ./download-status.sh
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh
TOTAL=43768634068    # the 4 files get-video-model.sh fetches, in bytes
BF16=26263858182     # text encoder bf16 (counts as done once converted to Q8_0)

done_bytes() {
  local n
  n=$(find "$VIDEO_DIR" -maxdepth 1 -type f ! -name "$VIDEO_LLM" ! -name '*.tmp.gguf' \
        -printf '%s\n' 2>/dev/null | awk '{s+=$1} END {print s+0}')
  [ -f "$VIDEO_DIR/$VIDEO_LLM" ] && [ ! -f "$VIDEO_DIR/gemma4-12b-with-proj-ltx-2.5-bf16.safetensors" ] \
    && n=$((n + BF16))
  echo "$n"
}

a=$(done_bytes); sleep 5; b=$(done_bytes)
part=$(find "$VIDEO_DIR" -maxdepth 1 -name '*.part' -printf '%f\n' 2>/dev/null | sed 's/\.part$//')
awk -v a="$a" -v b="$b" -v t="$TOTAL" -v part="$part" 'BEGIN {
  printf "LTX-2.5 download: %.1f / %.1f GB (%d%%)\n", b/1e9, t/1e9, 100*b/t
  if (b >= t) { print "complete: run ./video.sh"; exit }
  r = (b - a) / 5
  if (part != "") print "in progress: " part
  if (r > 0) { left = (t - b) / r
    printf "speed: %.1f MB/s, about %dh%02d left\n", r/1e6, left/3600, (left%3600)/60 }
  else print "not downloading: run ./get-video-model.sh to resume"
}'
