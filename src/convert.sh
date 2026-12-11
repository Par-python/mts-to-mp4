#!/bin/bash
# Converts one .mts file to .mp4 next to it. Prints the output path on success.
# Fast path: copy the video stream as-is (no quality loss), re-encode audio to AAC.
# Fallback: full re-encode with the Mac's hardware H.264 encoder.

set -u
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

in="$1"
dir="$(dirname "$in")"
base="$(basename "$in")"
name="${base%.*}"

out="$dir/$name.mp4"
n=1
while [ -e "$out" ]; do
  out="$dir/$name ($n).mp4"
  n=$((n + 1))
done

common=(-hide_banner -loglevel error -nostdin -fflags +genpts -i "$in"
        -map 0:v:0 -map 0:a? -map_metadata 0)

vcodec="$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of csv=p=0 "$in" 2>/dev/null | head -1)"
tag=()
[ "$vcodec" = "hevc" ] && tag=(-tag:v hvc1)   # so QuickTime plays HEVC

# ${tag[@]+...} keeps macOS's bash 3.2 happy when the array is empty
if ffmpeg "${common[@]}" -c:v copy ${tag[@]+"${tag[@]}"} -c:a aac -b:a 192k -movflags +faststart "$out" 2>/tmp/mts2mp4.log; then
  :
else
  rm -f "$out"
  ffmpeg "${common[@]}" -vf yadif -c:v h264_videotoolbox -b:v 12M -c:a aac -b:a 192k -movflags +faststart "$out" 2>>/tmp/mts2mp4.log || {
    rm -f "$out"
    echo "FAILED: $(tail -3 /tmp/mts2mp4.log)" >&2
    exit 1
  }
fi

touch -r "$in" "$out"   # keep the original recording date
echo "$out"
