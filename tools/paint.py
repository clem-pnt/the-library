"""Materials at real-world scale. The atlas contains one hundred stamped bindings."""
from PIL import Image,ImageDraw,ImageFont,ImageFilter
import numpy as np, random, math
from scipy.ndimage import gaussian_filter
random.seed(104)
rng=np.random.default_rng(98)
path='game/art/'
def font(s,kind='Serif'):
 return ImageFont.truetype(path+'Liberation'+kind+'-Regular.ttf',s)
def noise(sy,sx):
 a=gaussian_filter(rng.normal(size=(1024,1024)),(sy,sx),mode='wrap')
 return a/a.std()
def finish(im,name,g=1):
 a=np.array(im.convert('RGB'),float)
 h,w=a.shape[:2]
 a*=1+rng.normal(0,.055*g,(h,w,1))
 Image.fromarray(a.clip(0,255).astype('uint8')).save(path+name+'.png')
def tex(col,f):
 return Image.fromarray(((1+f[:,:,None])*np.array(col)).clip(0,255).astype('uint8'))
y,x=np.indices((1024,1024))
wood=tex([109,64,39],noise(.6,21)*.085+noise(4,82)*.12+noise(22,80)*.14+np.sin(.41*y+noise(11,60)*2)*.05)
finish(wood,'oak')
finish(tex([98,110,101],noise(2,2)*.06+noise(30,34)*.1+noise(9,8)*.04),'lime')
bindings=Image.new('RGB',(1280,2560))
colors=['713327','5b2423','843d29','8f5b38','373733','293335','556256','405851','524044','65412c','252833','79402b','987149','62442c','7c745a']
titles='ALMANACH ORAGES MÉMOIRES DIGUES VOLUMES SORNE EAUX ATLAS MINES CRUES REGISTRE FLEUVE LETTRES ARCHIVES RIVES JARDINS GRÈVES BRUMES PONTS ÉCLUSES CARNETS'.split()
for j in range(100):
 b=Image.new('RGB',(64,512),'#'+random.choice(colors))
 d=ImageDraw.Draw(b)
 gold=random.choice(['#deb881','#ae9060','#c7b695'])
 for t in random.choice([[25,32,115,121,410,460,470],[25,88,254,412,417,480],[45,48,124,310,313,447,480]]):
  d.line((0,t+3,64,t+3),'#301e16',4)
  d.line((0,t,64,t),gold,2)
 if j%3: d.rectangle((3,155,60,296),'#322824',gold,1)
 strip=Image.new('RGBA',(138,31))
 ImageDraw.Draw(strip).text((69,15),random.choice(titles),gold,font(21),anchor='mm')
 b.paste(strip.rotate(90,expand=True),(15,156),strip.rotate(90,expand=True))
 d.text((32,68),random.choice(['IV','III','X','VII','VI','XI','II','IX']),gold,font(19),anchor='mm')
 if j%4:
  d.rectangle((4,357,59,403),'#c4b799')
  d.text((32,380),str(random.randrange(100,999)),'#47342a',font(20,'Mono'),anchor='mm')
 for k in range(100):
  u=random.choice([random.randrange(5),random.randrange(59,64),random.randrange(64)])
  v=random.randrange(512)
  d.line((u,v,u+2,v+random.randrange(2,10)),random.choice(['#bb9664','#302919']))
 v,u=np.indices((512,64))
 a=np.array(b)*((.58+.47*np.sin(u*.049)+.19*np.exp(-((u-12)/4)**2))*(.55+.45*np.minimum(1,v/65))*(.69+.31*np.minimum(1,(512-v)/38)))[:,:,None]
 bindings.paste(Image.fromarray(a.clip(0,255).astype('uint8')),((j%20)*64,j//20*512))
finish(bindings,'spines',2)
# Radial clock face with etched minute ring
im=Image.new('RGB',(1024,1024),'#e2cb94')
d=ImageDraw.Draw(im)
for r,w in [(508,29),(468,5),(432,3),(302,7),(290,2),(90,4),(22,18)]:
 d.ellipse((512-r,512-r,512+r,512+r),outline='#362821',width=w)
for i in range(60):
 a=math.tau*i/60
 def rad(r):return (512+math.sin(a)*r,512-math.cos(a)*r)
 d.line((*rad(465),*rad(430 if i%5==0 else 449)),'#191a18',5)
 if i%5==0:
  d.text(rad(369),['XII','I','II','III','IV','V','VI','VII','VIII','IX','X','XI'][i//5],'#322821',font(83),anchor='mm')
for a,l in [(-.12,409),(-.02,278)]:
 d.polygon([rad(l), (530,510),(510,604),(493,502)],'#191914')
d.text((512,680),'S O R N E','#594227',font(44),anchor='mm')
finish(im,'clock')
# Inlaid boards, tiles and wool
for name in ['parquet','tiles','runner','blue','red']:
 im=wood.copy()
 d=ImageDraw.Draw(im)
 if name=='parquet':
  for n in range(16):
   for j in [-1,0,1]:
    u=j*512+(n*184)%512; v=n*64
    p=wood.crop((random.randrange(511),0,1024,64)).resize((512,64))
    im.paste(p,(u,v))
    d.rectangle((u,v,u+511,v+63),outline='#37251d',width=3)
    d.line((u+2,v+3,u+509,v+3),'#ad7653')
 elif name=='tiles':
  for u in range(0,1024,128):
   for v in range(0,1024,128):
    d.rectangle((u,v,u+127,v+127),['#3a4947','#85867b'][(u//128+v//128)%2],'#262424',3)
    d.rectangle((u+6,v+6,u+121,v+121),outline='#a3885d',width=1)
 else:
  base={'runner':'#80302a','blue':'#245055','red':'#611624'}[name]
  d.rectangle((0,0,1023,1023),base)
  for u in (23,43,112,130,893,911,980,1000):
   d.line((u,0,u,1024),'#bd965f',5)
  for u in (77,946):
   for v in range(32,1024,64):
    d.polygon([(u-25,v),(u,v+30),(u+25,v),(u,v-30)],'#382c26','#c49765',4)
  for u in range(192,889,128):
   for v in range(64,1024,128):
    d.polygon([(u-54,v),(u,v+60),(u+54,v),(u,v-60)],outline='#9b6643',width=3)
    d.polygon([(u-12,v),(u,v+20),(u+12,v),(u,v-20)],'#b0854e')
  im=Image.fromarray((np.array(im)*(.84+.11*noise(13,9)[:,:,None])).clip(0,255).astype('uint8'))
 finish(im,name,2)
# Signed, ruled archive card and typeset folio
im=Image.new('RGB',(512,768),'#e1d1af')
d=ImageDraw.Draw(im)
d.rectangle((20,20,491,747),outline='#661e11',width=6)
d.text((256,110),'SORNE','#473522',font(74),anchor='mm')
d.text((256,192),'RETOURS   /   1994','#65231b',font(28,'Mono'),anchor='mm')
for k in range(11):
 d.line((48,260+k*40,464,260+k*40),'#726853',2)
 d.text((75,235+k*40),f'{k+1:02}   11   1964       —','#534636',font(21,'Mono'))
d.ellipse((279,509,469,694),outline='#993429',width=9)
d.text((374,600),'N° 000','#993429',font(44),anchor='mm')
finish(im,'card')
y,x=np.indices((256,256))
for k,a in [('halo',np.exp(-np.hypot(y-128,x-128)/25)),('contact',np.clip(1-(np.maximum(abs(x-128),abs(y-128))-34)/92,0,1)**2)]:
 im=Image.new('RGBA',(256,256),'white')
 im.putalpha(Image.fromarray((a*255).astype('uint8')))
 im.save(path+k+'.png')
