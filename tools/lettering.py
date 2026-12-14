"""Paint authentic labels directly from the puzzle records."""
from pathlib import Path
import json,random
from PIL import Image,ImageFont,ImageDraw
import numpy as np
rng=random.Random(67)
data=json.load(open('game/data/rooms.json'))
out=Path('game/art/signs')
out.mkdir(exist_ok=True)
def write(label,kind,name):
 w,h=1024,512
 ink='#efd8a4'
 im=Image.new('RGB',(w,h),dict(enamel='#133735',ink='#d3b88a',paint='#522c1b')[kind])
 d=ImageDraw.Draw(im)
 lines=label.split('\n')
 def line(text,y,size,font,c):
  while True:
   face=ImageFont.truetype(font,size)
   if face.getlength(text)<930:break
   size-=2
  d.text((512,y),text,c,face,anchor='mm')
 serif='game/art/LiberationSerif-Regular.ttf'
 mono='game/art/LiberationMono-Regular.ttf'
 if kind=='enamel':
  for k in [12,26]:d.rounded_rectangle((k,k,w-k,h-k),24,outline=ink,width=5)
  for x in [57,967]:
   for y in [57,455]:
    d.ellipse((x-13,y-13,x+13,y+13),'#bd9050')
    d.line((x-8,y+7,x+8,y-7),'#23170f',4)
  line(lines[0],153,236,serif,ink)
  d.line((275,284,749,284),ink,4)
  line(lines[1],379,136,serif,'#fff5d5')
 elif kind=='paint':
  d.rectangle((15,18,1009,491),outline=ink,width=12)
  line(lines[0],137,168,mono,ink)
  line(lines[1],350,200,mono,ink)
  for y in [141,352]:d.line((32,y,987,y),'#542916',7)
  for _ in range(3300):
   x=rng.randrange(1024);y=rng.randrange(512)
   d.line((x,y,x+rng.randrange(1,8),y),'#482615',rng.choice([1,2,3]))
 else:
  d.rectangle((18,18,1006,494),outline='#a15b37',width=4)
  for j,l in enumerate(lines):
   d.line((40,158+j*151,984,158+j*151),'#a27d65',3)
   line(l,84+j*151,148,'tools/fonts/Caveat.ttf','#2d1f24' if j!=2 else '#731e16')
 y,x=np.indices((512,1024))
 edge=np.minimum.reduce([x,y,1024-x,512-y])
 a=np.array(im)*((1-.33*np.exp(-edge/22)+np.random.default_rng(16).normal(0,.044,x.shape))[:,:,None])
 Image.fromarray(a.clip(0,255).astype('uint8')).save(out/(name+'.jpg'),quality=92)
for i,r in enumerate(data):
 for j,l in enumerate(r['aisles']):write('%02d\n%s'%(j+1,l),'enamel',f'a{i}_{j}')
 for j,l in enumerate(r.get('crates',[])):write(l,'paint',f'c{j}')
 for l in r.get('reels',[]) + ([r['reel'][3]] if 'reel' in r else []):write(l,'ink','r'+l[7])
