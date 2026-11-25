#!/bin/bash
set -e
export PATH="/opt/homebrew/bin:$PATH"
cd "/private/tmp/claude-501/-Users-christopherjones-Documents-XCode-NOTAM-viewer/9b5c29ad-93cb-4e75-9afb-f0272d40bbd2/scratchpad/promo"
DL=~/Downloads
SIM="$DL/ScreenRecording_11-23-2026 23-29-36_1.MP4"
A="$DL/ScreenRecording_11-23-2026 23-15-16_1.MP4"   # Sim Beacon (iPhone)
B="$DL/ScreenRecording_11-23-2026 23-15-18_1.MP4"   # ForeFlight (iPad)
NAVY=0x0B1B2A
ENC="-y -r 30 -c:v libx264 -pix_fmt yuv420p -crf 20 -an -movflags +faststart"

echo "== seg 1: sim hook =="
ffmpeg -nostdin -loglevel error -ss 5 -t 4.5 -i "$SIM" -i cap_sim.png -filter_complex \
"[0:v]format=rgb24,drawbox=0:0:2360:72:black:t=fill,drawbox=905:44:545:170:black:t=fill,drawbox=1450:40:900:190:black:t=fill,scale=1496:1040,pad=1920:1080:212:20:color=$NAVY[v];[v][1:v]overlay=0:0,fade=t=in:st=0:d=0.5:color=$NAVY,format=yuv420p[out]" \
-map "[out]" $ENC seg_sim.mp4

echo "== seg 2: payoff =="
ffmpeg -nostdin -loglevel error -ss 28 -t 8 -i "$A" -ss 26 -t 8 -i "$B" -i payoff_labels.png -i cap_payoff.png -filter_complex \
"color=c=$NAVY:s=1920x1080:d=8[bg];\
[0:v]scale=416:900[a];[1:v]scale=626:900[b];\
[bg][a]overlay=404:40[t1];[t1][b]overlay=890:40[t2];\
[t2][2:v]overlay=0:0[t3];[t3][3:v]overlay=0:0,format=yuv420p[out]" \
-map "[out]" $ENC seg_payoff.mp4

echo "== seg 3: branding =="
ffmpeg -nostdin -loglevel error -loop 1 -t 3 -i branding.png -filter_complex \
"[0:v]fade=t=out:st=2.5:d=0.5:color=$NAVY,format=yuv420p[out]" -map "[out]" $ENC seg_brand.mp4

echo "== concat with crossfades =="
ffmpeg -nostdin -loglevel error -i seg_sim.mp4 -i seg_payoff.mp4 -i seg_brand.mp4 -filter_complex \
"[0:v][1:v]xfade=transition=fade:duration=0.4:offset=4.1[a];\
[a][2:v]xfade=transition=fade:duration=0.4:offset=11.7,format=yuv420p[v]" \
-map "[v]" $ENC hero_loop_v1.mp4

echo "== done =="
ffprobe -v error -show_entries format=duration -show_entries stream=width,height,r_frame_rate -of default=noprint_wrappers=1 hero_loop_v1.mp4 | grep -vE codec
ls -la hero_loop_v1.mp4 | awk '{print "size:",$5}'