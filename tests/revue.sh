#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
stage=$1
method=${2:-gl_compatibility}
mkdir -p proofs/v11
if [[ $stage == indices* ]]; then
 godot --path game --resolution 1920x1080 --audio-driver Dummy --rendering-method "$method" -s ../tests/revue.gd -- --check-ui --labels > /tmp/$stage.log 2>&1
 python3 - "$stage" <<'PY'
from PIL import Image,ImageDraw
import sys
a=Image.new("RGB",(4*440,10*300),"#102025")
for j in range(37):
 im=Image.open('/tmp/label-%02d.jpg'%j)
 assert im.size==(1920,1080)
 a.paste(im.crop((742,392,1178,688)),(j%4*440,j//4*300))
a.save('proofs/v11/'+sys.argv[1]+'.jpg',quality=95)
PY
else
 godot --path game --rendering-method "$method" --write-movie /tmp/$stage.avi --fixed-fps 6 -s ../tests/revue.gd -- --check-ui > /tmp/$stage.log 2>&1
 ffmpeg -y -v error -i /tmp/$stage.avi -vf "select='eq(mod(n,6),2)+eq(mod(n,6),5)',scale=352:198,tile=4x4" -frames:v 1 proofs/v11/$stage.jpg
 ffmpeg -i /tmp/$stage.avi -af volumedetect -vn -f null - 2>&1 | grep -E 'max_volume|mean_volume' | cut -d']' -f2 > proofs/v11/$stage.txt
fi
if grep -E 'ERROR|SCRIPT' /tmp/$stage.log; then exit 1; fi
