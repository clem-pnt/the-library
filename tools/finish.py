"""Generate tileable height derivatives and calibrated ORM channels (occlusion, roughness, metal)."""
from PIL import Image,ImageDraw
from scipy.ndimage import gaussian_filter as blur
import numpy as np
from pathlib import Path
art=Path("game/art")
rng=np.random.default_rng(451)
N=512
Y,X=np.indices((N,N))
def noise(x,y):
 a=blur(rng.normal(size=(N,N)),(y,x),mode='wrap')
 return a/a.std()
def save(name,a):
 Image.fromarray(np.uint8(a.clip(0,255))).save(art/(name+'.png'))
stone=noise(37,34)+.18*noise(13,10)+.04*noise(3,3)
vein=np.exp(-np.abs(stone)*17)
save("marble",np.array([134,117,99])*(1+.14*stone-.41*vein+.065*noise(2,2))[...,None])
scratches=noise(32,.33)
grain=noise(3,.8)
save('paper',np.array([211,194,159])*(1+grain[:,:,None]*.05+.053*noise(18,18)[:,:,None]))
for key,rough in [('oak',.53),('marble',.32),('parquet',.38),('tiles',.29),('runner',.89),('red',.88),('blue',.92),('paper',.83),('card',.77)]:
 rgb=np.asarray(Image.open(art/(key+'.png')).convert('RGB').resize((N,N)))/255
 lum=rgb.mean(axis=2)
 stain=noise(9,11)
 h=noise(.72,.72)*.04
 if key in ['oak','parquet']:h+=.12*scratches+.5*grain+.72*lum
 if key=='parquet':h-=.8*(lum<.175)
 if key=='marble':h=h*.52-.31*vein
 if key=='tiles':h=h*.5-.78*((X%64<2)|(Y%64<2))+.12*lum
 if key in ['runner','red','blue']:h+=.2*np.sin(X*1.57)*np.cos(Y*1.57)+.1*grain+.62*lum
 if key in ['paper','card']:h+=grain*.06+.18*lum
 v,u=np.gradient(blur(h,.68,mode='wrap'))
 normal=np.stack([-u,v,np.ones_like(u)],2)
 save(key+'_n',127.5+127.5*normal/np.linalg.norm(normal,axis=2,keepdims=True))
 ao=np.minimum(1,.98+.4*(h-blur(h,2,mode='wrap')))
 save(key+'_orm',255*np.stack([ao,rough+.072*stain-.065*h,np.zeros_like(h)],2))
# Feathered shoe wear at the centre, dirt in the margins of the stair runners.
for key in ('runner','red','blue'):
 rgb=np.array(Image.open(art/(key+'.png'))).astype(float)
 wear=Image.fromarray(np.float32(.17*np.exp(-((X-256)/90)**2)+.052*noise(6,11)-.15*(np.abs(X-256)>218))).resize((1024,1024))
 save(key+'_worn',rgb+np.array(wear)[...,None]*[127,116,85])
