"""Generate mono impulse-like Foley, bandlimited loops and loudspeaker voice."""
import json,subprocess
import numpy as np
from scipy import signal
from scipy.io import wavfile
from pathlib import Path
out=Path('game/sound')
rng=np.random.default_rng(411)
sr=24000
def time(n):
 return np.arange(round(n*sr))/sr
def wave(t,f):return np.sin(2*np.pi*f*t)
def hiss(t,lo,hi):
 a=signal.sosfilt(signal.butter(3,[lo,hi],fs=sr,btype='bandpass',output='sos'),rng.normal(size=t.size))
 return a/a.std()
def write(name,a,level=.8):
 a=a/max(abs(a))*level
 wavfile.write(out/(name+'.wav'),sr,(32767*a).astype(np.int16))
def env(t,atk,dec):return (1-np.exp(-t/atk))*np.exp(-t/dec)
t=time(16)
write('swell',sum(wave(t,f)*(.5+.39*wave(t,(i+2)/16))/(1+.25*i) for i,f in enumerate([55,55.25,82.5,110,164.8125,220.25,329.625]))+.25*hiss(t,100,730)*np.sin(np.pi*t/16)**2,.48)
write('pulse',(wave(t,48)+.2*wave(t,98)+.46*hiss(t,81,140))*env(t%.5,.041,.15)+.37*wave(t,146.75)*wave(t,.25)+.27*wave(t,155.5)*wave(t,.125),.62)
write('wind',(hiss(t,200,1700)*.24+hiss(t,70,260)+hiss(t,3000,7100)*np.maximum(0,wave(t,2))**12*.39)*(.55+.35*wave(t,.375))+.46*wave(t,202)*wave(t,1.5),.72)
for i,(name,f,h,vol) in enumerate([('wool',77,480,.12),('wood',114,1300,.24),('tile',164,2900,.41)]):
 t=time(.49)
 write(name,(hiss(t,45,210)+wave(t,f)*.8)*env(t,.007,.071)+vol*hiss(t,443,h+60)*env(t,.023,.096)+.2*hiss(t,71,200)*env(np.maximum(0,t-.126),.009,.065))
t=time(1.7)
write('leaf',hiss(t,560,7800)*env(t,.13,.115)*(.72+.21*wave(t,24)+.12*wave(t,67))+.06*hiss(t,50,123)*env(t,.026,.28))
write('knock',hiss(t,70,700)*env(t,.004,.046)+wave(t,167)*env(t,.006,.12)+.28*wave(t,577)*env(t,.001,.12))
write('tick',hiss(t,610,5900)*env(t,.001,.018)+wave(t,802)*env(t,.003,.026),.48)
write('creak',sum(wave(t*(1+.012*wave(t,2)+t*.045),f) for f in [89,174,352,681])*env(t,.42,.31)+hiss(t,450,1020)*env(t,.1,.33))
t=time(4)
write('bell',sum(wave(t,f)*env(t,.012,1.1-i*.1) for i,f in enumerate([440,439.3,883,1117,1390,2090]))+hiss(t,120,340)*env(t,.003,.06))
write('erase',(hiss(t,75,930)+.47*hiss(t,1300,6200)+wave(t,70-7*t))*env(t,.15,.61))
for i,room in enumerate(json.load(open('game/data/rooms.json'))):
 subprocess.run(['espeak-ng','-v','fr-fr','-s','126','-p','33','-w','/tmp/sorne.wav',room['announcement']],check=True)
 rate,x=wavfile.read('/tmp/sorne.wav')
 x=signal.resample_poly(x.astype(float),sr,rate)
 t=np.arange(x.size)/sr
 x=signal.sosfilt(signal.butter(3,[270,3300],fs=sr,btype='bandpass',output='sos'),x)
 x=np.tanh(3*x/x.std()/5)+.028*hiss(t,810,2900)
 write('voice'+str(i),x+.25*np.roll(x,int(sr*.13)))
