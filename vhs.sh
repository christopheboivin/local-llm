#!/usr/bin/env bash
# Give a video a 1980s VHS look and sound with ffmpeg: ./vhs.sh videos/NAME.webm -> videos/NAME-vhs.mp4
# Video models rarely get this look right from the prompt; doing it afterwards always works.
set -euo pipefail
IN=${1:?usage: ./vhs.sh videos/NAME.webm}
OUT="${IN%.*}-vhs.mp4"
command -v ffmpeg >/dev/null || { echo "ffmpeg not found: winget install Gyan.FFmpeg" >&2; exit 1; }
IFS=, read -r W H < <(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0 "$IN" | tr -d "\r")   # Windows ffprobe ends lines with CRLF

# Picture: VHS keeps ~330 lines of horizontal detail, so shrink and blow back up (soft, with halos),
# shift the colors sideways (bleeding), wash them out, add moving grain and faint scan lines.
V="scale=320:$((H / 2)):flags=area,scale=$W:$H:flags=bicubic,unsharp=5:5:0.8"
V+=",chromashift=cbh=4:crh=-3,eq=contrast=0.9:brightness=0.03:saturation=1.3:gamma_b=0.92"
V+=",noise=alls=12:allf=t+u,geq=lum='p(X,Y)*(1-0.1*mod(Y,2))':cb='p(X,Y)':cr='p(X,Y)',format=yuv420p"
# Sound: tape bandwidth (no deep bass, no crisp highs) plus a little hiss.
A="[0:a]highpass=f=120,lowpass=f=6000[a0];anoisesrc=color=pink:amplitude=0.012[n];"
A+="[a0][n]amix=inputs=2:duration=first:normalize=0[a]"

ffmpeg -v error -stats -y -i "$IN" -filter_complex "[0:v]$V[v];$A" -map "[v]" -map "[a]" \
  -c:v libx264 -crf 20 -preset slow -c:a aac -b:a 160k -movflags +faststart "$OUT"
echo "$OUT"
