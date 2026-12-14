"""One diffuse bounce onto the floor from coarse, oriented wall and stack patches.
Lights are point samples. Compute cosine-weighted point-to-patch irradiance then
project each reflecting patch onto a floor grid via the two-cosine form factor.
"""
import numpy as np, json
from PIL import Image
for i,room in enumerate(json.load(open('game/data/rooms.json'))):
 def col(hexcode):return np.array(list(bytes.fromhex(hexcode)))/255
 lamps=[(0,3.29,6.5-j*5,col(room['light'])*2.1,5.75) for j in range(4)]
 lamps += [(s*6.92,2.85,8.45-4*j,col('77cacc' if i!=2 else 'ef5942')*.82,4.45) for s in (-1,1) for j in range(5)]
 z,x=np.mgrid[-12:12:288j,-8:8:192j]
 result=np.zeros((*x.shape,3))
 def patch(u,h,v,nx,nz,area,rho):
  flux=np.zeros(3)
  for a,b,c,color,r in lamps:
   d=np.hypot(np.hypot(a-u,c-v),b-h)
   flux+=max(0,nx*(a-u)+nz*(c-v))/d*color*max(0,1-d/r)**2
  if not flux.any():return
  # The patch subtends a small solid angle. Ignore very distant contributions.
  sy=slice(max(0,int((v+7)*12)),min(288,int((v+17)*12)))
  sx=slice(max(0,int((u+3)*12)),min(192,int((u+13)*12)))
  dx=x[sy,sx]-u;dz=z[sy,sx]-v
  dist2=dx**2+dz**2+h*h
  factor=area*h*np.maximum(0,dx*nx+dz*nz)/(np.pi*dist2**2)
  result[sy,sx]+=factor[:,:,None]*flux*rho
 for s in [-1,1]:
  for h in [.6,1.6,2.6]:
   for w in np.arange(-11.5,12):patch(s*7.7,h,w,-s,0,1,col('63391d'))
   for w in room['shelves']:
    patch(s*2.7,h,w,-s,0,1,col('794822'))
    patch(s*6.15,h,w,s,0,1,col('794822'))
    for t in [-1,1]:
     for j in [-1,0,1]:patch(s*4.43+j,h,w+t*.5,0,t,1,col('655046'))
 print(i, result.max())
 Image.fromarray(np.uint8(np.clip(result*600,0,255))).save('game/art/bounce%d.png'%i)
