#!/bin/bash
# Makes the example pictures (for the README and the homepage's "Try a conversion"): each
# photo is scaled to 320 x 200, loaded into MegaconvertGS in MAME (test/run.sh, headless)
# and put through 11 conversions, saved on the disk and then turned into PNG files.
#   docs/screens/make_examples.sh macaw=photo.png harbour=other.jpg ...
# For each name it writes build/examples/<name>.png (the photo at 640 x 400) and
#   <name>-320  -640  -640-dither  -multipalette  -greys  -greys-diffusion
#   <name>-emboss  -find-edges  -solarize  -halftone  -mono-diffusion  (.png, 640 x 400)
# The Super Hi-Res results are drawn by GS Remap's sc4 (SC4, default its release build);
# the monochrome images (1 bit, 320 x 200) by this script. Needs ffmpeg and sips.
# Run ./build.sh first.
set -e
cd "$(dirname "$0")/../.."
ROOT="$PWD"
SC4="${SC4:-$HOME/Documents/GS Remap/.build/release/sc4}"
OUT="$ROOT/build/examples"; WORK="$OUT/work"
[ $# -gt 0 ] || { sed -n '2,11p' "$0"; exit 1; }
[ -x "$SC4" ] || { echo "no sc4 at $SC4 (set SC4)"; exit 1; }
mkdir -p "$WORK"

# The test commands: REMAP WITH mode palette rendering ...; mode 0 320, 1 640, 2 640
# dither, 3 multipalette; palette 2 greys; rendering 1 pattern dither, 2 error diffusion.
# FILTER 3 emboss, 6 solarize, 7 find edges (BACK undoes it). MONO method 4 halftone,
# 1 error diffusion.
cat > "$WORK/examples.test" <<'CMDS'
LOAD AS png *:SUNSET
SNAP
REMAP WITH 0 0 1 255 255 0
SAVE APF *:MCOUT:M320
REMAP WITH 1 0 1 255 255 0
SAVE APF *:MCOUT:M640
REMAP WITH 2 0 1 255 255 0
SAVE APF *:MCOUT:M640D
REMAP WITH 3 0 1 255 255 0
SAVE APF *:MCOUT:MULTI
REMAP WITH 0 2 1 255 255 0
SAVE APF *:MCOUT:GREYS
REMAP WITH 0 2 2 255 255 0
SAVE APF *:MCOUT:GREYD
FILTER 3
REMAP WITH 0 0 1 255 255 0
SAVE APF *:MCOUT:EMBOSS
BACK
FILTER 7
REMAP WITH 0 0 1 255 255 0
SAVE APF *:MCOUT:EDGES
BACK
FILTER 6
REMAP WITH 0 0 1 255 255 0
SAVE APF *:MCOUT:SOLAR
BACK
MONO 2 1 1 4
SAVE MONO *:MCOUT:HALF
MONO 2 1 1 1
SAVE MONO *:MCOUT:DIFF
CMDS

for arg in "$@"; do
    NAME="${arg%%=*}"; PHOTO="${arg#*=}"
    [ -f "$PHOTO" ] && [ "$NAME" != "$arg" ] || { echo "expected name=photo, got $arg"; exit 1; }
    echo "== $NAME"
    ffmpeg -loglevel error -y -i "$PHOTO" -vf 'scale=320:200,format=rgb24' "$WORK/$NAME-320x200.png"
    ffmpeg -loglevel error -y -i "$PHOTO" -vf 'scale=640:400,format=rgb24' "$OUT/$NAME.png"
    COMMANDS="$WORK/examples.test" UI_PICTURE="$WORK/$NAME-320x200.png" UI_TYPE=060000 \
        RUN_SECONDS=1500 ./test/run.sh > "$WORK/$NAME.run.log" 2>&1 || true
    RES="$ROOT/build/test/results"
    tr '\r' '\n' < "$RES/MC.LOG#040000" > "$WORK/$NAME.log"
    # Every command must have answered "ok".
    if [ "$(grep -c ': ok' "$WORK/$NAME.log")" -lt 25 ] || grep -v ': ok' "$WORK/$NAME.log" | grep -q .; then
        echo "MegaconvertGS did not finish every step, see $WORK/$NAME.log"; exit 1
    fi
    for pair in M320:-320 M640:-640 M640D:-640-dither MULTI:-multipalette GREYS:-greys \
                GREYD:-greys-diffusion EMBOSS:-emboss EDGES:-find-edges SOLAR:-solarize; do
        "$SC4" view "$(ls "$RES/MCOUT/${pair%%:*}#"* | head -1)" "$OUT/$NAME${pair##*:}.png" > /dev/null
    done
    for pair in HALF:-halftone DIFF:-mono-diffusion; do
        python3 -I - "$(ls "$RES/MCOUT/${pair%%:*}#"* | head -1)" "$WORK/mono.pgm" <<'PY'
import sys
d = open(sys.argv[1], "rb").read(); w, h = 320, 200; rb = w // 8
assert len(d) >= rb * h, len(d)
px = bytes(0 if d[y*rb + x//8] >> (7 - x % 8) & 1 else 255 for y in range(h) for x in range(w))
open(sys.argv[2], "wb").write(b"P5 %d %d 255\n" % (w, h) + px)
PY
        ffmpeg -loglevel error -y -i "$WORK/mono.pgm" -vf 'scale=640:400:flags=neighbor' "$OUT/$NAME${pair##*:}.png"
    done
done
echo "wrote $(ls "$OUT"/*.png | wc -l | tr -d ' ') pictures in $OUT"
