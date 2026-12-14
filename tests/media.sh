#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
movie=dist/v11/La-Part-du-silence-1.1.0.mp4
ffprobe -v error -show_entries stream=codec_name,duration,width,height,nb_frames "$movie" >proofs/v11/media.txt
grep -q 'nb_frames=840' proofs/v11/media.txt
grep -q 'codec_name=aac' proofs/v11/media.txt
ffmpeg -v error -xerror -i "$movie" -f null -
ffmpeg -nostats -i "$movie" -af ebur128=peak=true -vn -f null - 2>&1 | sed -n '/Integrated loudness:/,/Peak:/p' >>proofs/v11/media.txt
ffmpeg -v error -y -i "$movie" -vf 'fps=1/4,scale=384:216,tile=3x6' -frames:v 1 proofs/v11/montage.jpg
python3 - <<'PY' >>proofs/v11/media.txt
import numpy as np,subprocess
raw=subprocess.check_output(['ffmpeg','-loglevel','error','-i','dist/v11/La-Part-du-silence-1.1.0.mp4','-ac','2','-ar','24000','-f','f32le','-'])
x=np.frombuffer(raw,'<f').reshape(-1,2)
assert len(x)>=69.99*24000
print('Audio RMS and peak in dBFS by shot')
for a,b in zip([0,5,11,16,20,24,29,34,39,44,48,53,57,61,65],[5,11,16,20,24,29,34,39,44,48,53,57,61,65,70]):
 y=x[a*24000:b*24000]
 peak=np.abs(y).max()
 assert 0<peak<1
 print('%2d–%2ds  %5.1f   %5.1f'%(a,b,10*np.log10(np.mean(y*y)),20*np.log10(peak)))
print('Stereo difference RMS %.1f dBFS'%(10*np.log10(np.mean((x[:,0]-x[:,1])**2))))
PY
cat proofs/v11/media.txt
