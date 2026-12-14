"""Blender background mesh mill. Author in metres, Y up. One material slot per finish."""
import bpy, math, random, os
from math import sin,cos,tau,pi
bpy.ops.wm.read_factory_settings(use_empty=True)
random.seed(432)
vertices=[]; faces=[]; uvs=[]; slots=[]; names=[]
def quad(m,points,rect=(0,0,1,1)):
 i=len(vertices)
 vertices.extend((x,-z,y) for x,y,z in points)
 faces.append((i,i+1,i+2,i+3))
 a,b,c,d=rect
 uvs.extend([(a,1-d),(c,1-d),(c,1-b),(a,1-b)])
 if m not in names:names.append(m)
 slots.append(names.index(m))
def box(m,x,y,z,w,h,d,front=None,r=(0,0,1,1)):
 a,b=x-w/2,x+w/2;c,e=y-h/2,y+h/2;f,g=z-d/2,z+d/2
 quad(front or m,[(a,c,g),(b,c,g),(b,e,g),(a,e,g)],r)
 quad(front or m,[(b,c,f),(a,c,f),(a,e,f),(b,e,f)],r)
 quad(m,[(a,c,f),(a,c,g),(a,e,g),(a,e,f)])
 quad(m,[(b,c,g),(b,c,f),(b,e,f),(b,e,g)])
 quad(m,[(a,e,g),(b,e,g),(b,e,f),(a,e,f)])
 quad(m,[(a,c,f),(b,c,f),(b,c,g),(a,c,g)])
def turn(m,x,y,z,profile,n=20):
 for i in range(n):
  a,b=i*tau/n,(i+1)*tau/n
  def v(t,h,r):return x+r*cos(t),y+h,z+r*sin(t)
  for (h,r),(k,s) in zip(profile,profile[1:]):
   quad(m,[v(b,h,r),v(a,h,r),v(a,k,s),v(b,k,s)],(i/n,0,(i+1)/n,1))
def arch(m,y,z,r,w,d,start=0,end=pi,n=42):
 for i in range(n):
  a,b=start+(end-start)*i/n,start+(end-start)*(i+1)/n
  def v(t,s,l):return cos(t)*s,y+sin(t)*s,z+l*d/2
  for s,l,t,u in [(r,1,r+w,1),(r+w,-1,r,-1),(r,-1,r,1),(r+w,1,r+w,-1)]:
   quad(m,[v(a,s,l),v(a,t,u),v(b,t,u),v(b,s,l)])
def save(name):
 mesh=bpy.data.meshes.new(name)
 mesh.from_pydata(vertices,[],faces)
 for nm in names:
  mat=bpy.data.materials.get(nm) or bpy.data.materials.new(nm)
  mat.use_nodes=True
  mesh.materials.append(mat)
 for p,idx in zip(mesh.polygons,slots):p.material_index=idx
 layer=mesh.uv_layers.new()
 for value,uv in zip(uvs,layer.data):uv.uv=value
 obj=bpy.data.objects.new(name,mesh)
 bpy.context.collection.objects.link(obj)
 vertices.clear();faces.clear();slots.clear();uvs.clear();names.clear()
for version in range(4):
 box('dark',0,1.52,0,3.16,2.96,.14)
 for x in (-1.55,0,1.55):
  box('oak',x,1.5,0,.115,3,.87)
  for z in (-.446,.446):box('gold',x,1.5,z,.014,2.96,.015)
 for y,h,w,d in [(.09,.18,3.28,.97),(.22,.08,3.23,.94),(2.98,.14,3.22,.92),(3.09,.09,3.36,1),(3.165,.06,3.43,1.05),(3.04,.02,3.32,1.01)]:
  box('gold' if y==3.04 else 'oak',0,y,0,w,h,d)
 for j in range(6):
  y=.26+j*.44
  box('oak',0,y,0,3.18,.047,.89)
  for side in (-1,1):
   if version==3:
    for x in [-.775,.775]:
     box('dark',x,y+.209,.24*side,1.43,.37,.31,'spines',(0,j%5*.2,1,j%5*.2+.2))
    continue
   for x in [-1.485,.065]:
    while x%1.55<1.435:
     w=random.uniform(.038,.095);h=random.uniform(.28,.413)
     k=random.randrange(100);a=k%20*.05;b=k//20*.2
     box('leather',x+w/2,y+.024+h/2,side*random.uniform(.212,.265),w-.001,h,.33,'spines',(a+.001,b+.001,a+.049,b+.199))
     x+=w
 save('Shelf'+str(version))
# Square plinth, turned shafts, composite capitals and moulded archivolt
for x in (-2.62,2.62):
 for y,h,w,m in [(.09,.18,.84,'oak'),(.48,.65,.68,'oak'),(.86,.12,.76,'gold'),(3.96,.2,.77,'oak'),(4.09,.09,.85,'gold')]:
  box(m,x,y,0,w,h,w)
 turn('stone',x,0,0,[(.9,.35),(1,.35),(1.13,.27),(1.22,.25),(3.56,.225),(3.63,.24),(3.72,.34),(3.9,.35)],16)
 for y in (1,1.19,3.56,3.81):
  turn('gold',x,y,0,[(-.04,.257),(0,.32),(.03,.32),(.055,.25)])
arch('oak',4.13,0,2.34,.55,.49)
for z in (-.26,.26):
 for r in (2.37,2.46,2.79):arch('gold',4.13,z,r,.038,.06)
box('gold',0,6.72,0,.27,.68,.61)
save('Arc')
arch('lime',4.13,0,2.91,.05,5)
save('Vault')
# Recessed panelling between wall pilasters
box('oak',0,1.83,0,3.98,3.66,.08)
for x in (-1.5,-.5,.5,1.5):
 for y,h in [(.68,.77),(2.26,1.89)]:
  box('dark',x,y,.043,.87,h,.04)
  box('oak',x,y,.069,.79,h-.09,.02)
 for dx in [-.45,.45]:box('gold',x+dx,1.8,.07,.012,3.39,.025)
for y,h in [(.1,.2),(1.18,.08),(3.43,.21),(3.61,.12)]:
 box('oak',0,y,.102,4,h,.15)
box('gold',0,3.55,.105,4,.02,.16)
save('Panel')
arch('gold',0,0,1.25,.06,.085,0,tau,80)
arch('oak',0,-.05,1.31,.099,.12,0,tau,80)
# circular clock face with radial UVs
for i in range(72):
 a=i*tau/72;b=(i+1)*tau/72
 quad('clock',[(0,0,0),(1.26*cos(a),1.26*sin(a),0),(1.26*cos(b),1.26*sin(b),0),(0,0,0)])
 uvs[-4:]=[(.5,.5),(.5+.5*cos(a),.5+.5*sin(a)),(.5+.5*cos(b),.5+.5*sin(b)),(.5,.5)]
save('Dial')
for x in (-.86,.86):
 for z in (-.4,.4):
  turn('oak',x,0,z,[(0,.085),(.1,.081),(.19,.048),(.6,.063),(.67,.1),(.8,.09),(.99,.1)],10)
box('oak',0,.82,0,1.93,.34,1)
for x in [-.46,.46]:
 for side in [-1,1]:
  box('dark',x,.81,.506*side,.87,.237,.035)
  box('gold',x,.82,.54*side,.18,.052,.054)
box('oak',0,1.013,0,2.12,.1,1.16)
box('leather',0,1.066,0,1.93,.012,1.01)
box('gold',0,.965,0,2.09,.018,1.15)
save('Desk')
turn('gold',0,0,0,[(0,.155),(.02,.155),(.04,.1),(.062,.04),(.35,.016),(.38,.09),(.42,.07)])
turn('green',0,0,0,[(.37,.001),(.37,.21),(.39,.21),(.48,.18),(.53,.105),(.54,.002)])
turn('gold',0,0,0,[(.36,.21),(.38,.218),(.39,.215),(.39,.203)])
save('Lamp')
turn('gold',0,0,0,[(-.47,.012),(-.39,.076),(-.3,.07),(-.25,.25),(-.21,.38),(-.16,.38),(-.16,.31),(.26,.26),(.27,.415),(.33,.41),(.42,.213),(.53,.155),(.68,.03),(3,.022)])
turn('light',0,0,0,[(-.21,.31),(-.1,.37),(.15,.37),(.28,.332)])
for i in range(8):
 turn('gold',.373*sin(i*pi/4),0,.373*cos(i*pi/4),[(-.21,.012),(.29,.012)],6)
save('Pendant')
box('paper',0,0,0,.343,.464,.036,'card')
box('gold',0,.221,0,.068,.043,.046)
save('File')
box('oak',0,.128,0,.67,.243,.39)
box('gold',0,.235,0,.7,.044,.407)
for i in range(3):
 box('dark',(i-1)*.177,.16,.205,.135,.144,.035)
 box('paper',(i-1)*.177,.16,.227,.098,.116,.018)
for i in range(9):turn('gold',(i-4)*.068,.26,.067,[(0,.015),(.039,.015),(.042,.027),(.061,.027),(.061,.001)],9)
save('Machine')
# Shipping crates with corner strapping and a paper docket
box('oak',0,.44,0,1.42,.88,.94)
for x in (-.58,.58):
 box('dark',x,.45,0,.07,.91,.974)
 for y in (.1,.8):
  box('gold',x,y,0,.105,.093,.996)
for y in (.05,.83):
 box('oak',0,y,0,1.45,.094,1.0)
box('paper',.15,.42,0,.46,.32,.96,'card')
save('Crate')
# Twin reel archive recorder
box('dark',0,.86,0,1.42,1.72,.7)
for x in [-.67,.67]:box('oak',x,.86,0,.11,1.74,.81)
for y in [.18,.51,.84]:
 box('stone',0,y,.371,1.21,.29,.034)
 for j in range(7):
  box('dark',(j-3)*.153,y,.41,.098,.16,.047)
  box('light' if j==3 else 'gold',(j-3)*.153,y+.034,.45,.059,.042,.026)
for x in [-.31,.31]:
 for m,r,w,d in [('gold',.263,.028,.049),('leather',.07,.19,.018),('gold',.055,.038,.057)]:
  start=len(vertices)
  arch(m,1.36,.41,r,w,d,0,tau,28)
  for j in range(start,len(vertices)):
   a,b,c=vertices[j];vertices[j]=(a+x,b,c)
save('Reel')
bpy.ops.export_scene.gltf(filepath=os.path.abspath('game/art/joinery.glb'),export_format='GLB',export_yup=True,export_cameras=False,export_lights=False)
