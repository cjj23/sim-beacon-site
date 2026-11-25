#!/bin/bash
set -e
export PATH="/opt/homebrew/bin:$PATH"
cd "/private/tmp/claude-501/-Users-christopherjones-Documents-XCode-NOTAM-viewer/9b5c29ad-93cb-4e75-9afb-f0272d40bbd2/scratchpad/promo"
DL=~/Downloads
SIM="$DL/ScreenRecording_11-23-2026 23-29-36_1.MP4"
A="$DL/ScreenRecording_11-23-2026 23-15-16_1.MP4"      # Sim Beacon iPhone
B="$DL/ScreenRecording_11-23-2026 23-15-18_1.MP4"      # ForeFlight iPad (synced w/ A)
D="$DL/ScreenRecording_11-23-2026 23-04-22_1.MP4"      # ForeFlight no-fix
C="$DL/IMG_0048.MOV"                                    # camera establishing
NAVY=0x0B1B2A
ENC="-y -r 30 -c:v libx264 -pix_fmt yuv420p -crf 20 -an -movflags +faststart"

# ---- captions ----
cap() { # file text size cy
cat > _c.json <<EOF
{ "w":1920,"h":1080,"texts":[{"text":"$2","size":$3,"weight":"semibold","color":"#FFFFFF","cy":$4,"box":true,"boxColor":"#0B1B2A","boxAlpha":0.72,"pad":22,"radius":16}] }
EOF
swift rendertext.swift _c.json "$1" >/dev/null 2>&1
}
cap cap_problem.png  "But your EFB has no GPS — no moving map."            44 760
cap cap_solution.png "Sim Beacon reads the position, sends it over Wi-Fi." 42 980
cap cap_pay1.png     "Now your EFB moves with the sim — live."             46 1012
cap cap_pay2.png     "ForeFlight · FliteDeck Pro · Garmin Pilot"           42 1012
cap cap_noninv.png   "No cables. No changes to your simulator."            46 980
echo "captions rendered"

# ---- segments ----
echo "S1 hook"; # reuse existing seg_sim.mp4 (sim hook, fade-in) if present, else rebuild
if [ ! -f seg_sim.mp4 ]; then
ffmpeg -nostdin -loglevel error -ss 5 -t 4.5 -i "$SIM" -i cap_sim.png -filter_complex \
"[0:v]format=rgb24,drawbox=0:0:2360:72:black:t=fill,drawbox=905:44:545:170:black:t=fill,drawbox=1450:40:900:190:black:t=fill,scale=1496:1040,pad=1920:1080:212:20:color=$NAVY[v];[v][1:v]overlay=0:0,fade=t=in:st=0:d=0.5:color=$NAVY,format=yuv420p[out]" -map "[out]" $ENC seg_sim.mp4
fi

echo "S2 problem"
ffmpeg -nostdin -loglevel error -ss 2.5 -t 4 -i "$D" -i cap_problem.png -filter_complex \
"[0:v]crop=1640:2288:0:72,scale=746:1040,pad=1920:1080:587:20:color=$NAVY[v];[v][1:v]overlay=0:0,format=yuv420p[out]" -map "[out]" $ENC seg_problem.mp4

echo "S3 solution"
ffmpeg -nostdin -loglevel error -ss 6 -t 6 -i "$A" -i cap_solution.png -filter_complex \
"[0:v]crop=1170:2452:0:80,scale=496:1040,pad=1920:1080:712:20:color=$NAVY[v];[v][1:v]overlay=0:0,format=yuv420p[out]" -map "[out]" $ENC seg_solution.mp4

echo "S4 payoff"
ffmpeg -nostdin -loglevel error -ss 28 -t 11 -i "$A" -ss 26 -t 11 -i "$B" -i payoff_labels.png -i cap_pay1.png -i cap_pay2.png -filter_complex \
"color=c=$NAVY:s=1920x1080:d=11[bg];[0:v]scale=416:900[a];[1:v]scale=626:900[b];\
[bg][a]overlay=404:40[t1];[t1][b]overlay=890:40[t2];[t2][2:v]overlay=0:0[t3];\
[t3][3:v]overlay=0:0:enable='between(t,0,5.4)'[t4];\
[t4][4:v]overlay=0:0:enable='between(t,5.6,11)',format=yuv420p[out]" -map "[out]" $ENC seg_payoff.mp4

echo "S5 non-invasive"
ffmpeg -nostdin -loglevel error -ss 1 -t 6 -i "$C" -i cap_noninv.png -filter_complex \
"[0:v]colortemperature=temperature=4600,colorbalance=rm=-0.04:bm=0.05,eq=saturation=1.06:contrast=1.02,scale=1920:1080:force_original_aspect_ratio=decrease,pad=1920:1080:(ow-iw)/2:(oh-ih)/2:color=$NAVY,setsar=1[v];[v][1:v]overlay=0:0,format=yuv420p[out]" -map "[out]" $ENC seg_noninv.mp4

echo "S6 branding"
ffmpeg -nostdin -loglevel error -loop 1 -t 4 -i branding.png -filter_complex \
"[0:v]fade=t=out:st=3.5:d=0.5:color=$NAVY,format=yuv420p[out]" -map "[out]" $ENC seg_brand4.mp4

echo "concat with crossfades"
ffmpeg -nostdin -loglevel error \
 -i seg_sim.mp4 -i seg_problem.mp4 -i seg_solution.mp4 -i seg_payoff.mp4 -i seg_noninv.mp4 -i seg_brand4.mp4 \
 -filter_complex \
"[0:v][1:v]xfade=transition=fade:duration=0.4:offset=4.1[v1];\
[v1][2:v]xfade=transition=fade:duration=0.4:offset=7.7[v2];\
[v2][3:v]xfade=transition=fade:duration=0.4:offset=13.3[v3];\
[v3][4:v]xfade=transition=fade:duration=0.4:offset=23.9[v4];\
[v4][5:v]xfade=transition=fade:duration=0.4:offset=29.5,format=yuv420p[v]" \
 -map "[v]" $ENC demo_v1.mp4

echo "DONE"
ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1 demo_v1.mp4 | grep dur
ls -la demo_v1.mp4 | awk '{print "size:",$5}'