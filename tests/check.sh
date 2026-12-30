#!/bin/bash
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
cd "$(mktemp -d)"
echo "Results in $PWD"
a=/Applications/AniCraft.app/Contents/MacOS/anicraft-cli
e=/Applications/EffectCraft.app/Contents/MacOS/effectcraft-cli
"$a" new --width 320 --height 180 --fps 12 --out blank.anicraft
"$a" run blank.anicraft "$here/bounce.json" --save bounce.anicraft > steps.json
for fmt in gif apng webp; do "$a" "$fmt" bounce.anicraft --out "bounce.$fmt"; done
python3 - <<'PY'
from PIL import Image,ImageSequence
for f in ['bounce.gif','bounce.webp','bounce.apng']:
 i=Image.open(f)
 assert i.n_frames==12 and len({x.convert('RGB').tobytes() for x in ImageSequence.Iterator(i)})==12
PY
for i in 1 15; do "$e" render-frame --frame "$i" --max-side 320 --out "$i.png"; done
if cmp -s 1.png 15.png; then exit 1; fi
"$e" render --out short.mp4 --end 0.5 --resolution quarter --audio off
ffprobe -v error -show_entries stream=codec_name,nb_frames short.mp4
"$e" exec file.exportAep --params '{"path":"test.aep","allowLosses":true}' > export.json
"$e" exec file.importAep --params '{"path":"test.aep"}' > import.json
