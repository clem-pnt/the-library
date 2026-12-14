extends Node3D
# Distances in metres. The same floor plan drives collisions, line of sight and pathfinding.
const KIT = preload("res://art/joinery.glb")
const MONO = preload("res://art/LiberationMono-Regular.ttf")
var mats = {}
var blocks: Array[Rect2] = []
var points: Array[Vector3] = []
var cards = []
var lamps = []
var kit
var env: Environment
var entity: Node3D
var leaves = []
var opened = false
var zone
var grid = AStarGrid2D.new()
var clock_light
const White = preload("white.gd")
var ai
# Portes latérales : -1 = mur gauche (vers la salle précédente), 1 = mur droit (vers la suivante).
const GATE_Z = 10.0
const GATE_HALF = 1.1
var gates = {}
var gate_open = {-1:false,1:false}
var data_ref = {}
var visited = false
var leaf = null
var high = RenderingServer.get_current_rendering_method()=="forward_plus"

static var images={}
func texture(path):
 if not images.has(path):images[path]=load(path)
 return images[path]

func material(key):
 if mats.has(key):
  return mats[key]
 var m = StandardMaterial3D.new()
 var colors = {"dark":"211610","leather":"42312a","paper":"ead6a1","gold":"c49151","stone":"89705d","light":"ffd794","green":"47efac","void":"030304","cut":"f4efe6"}
 if colors.has(key):
  m.albedo_color = Color(colors[key])
 else:
  m.albedo_texture = texture("res://art/"+key+".png")
  m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 m.roughness = 0.74
 var finish="marble" if key=="stone" else key
 if finish in ["oak","marble","paper","card","tiles","parquet","red","blue","runner"]:
  var base="res://art/"+finish
  if finish in ["red","blue","runner"]:
   m.albedo_texture=texture(base+"_worn.png")
  elif finish in ["marble","paper"]:
   m.albedo_texture=texture(base+".png")
   m.albedo_color=Color.WHITE
  if high:
   m.normal_enabled=true
   m.normal_texture=texture(base+"_n.png")
   m.normal_scale=.72
   m.roughness_texture=texture(base+"_orm.png")
   m.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_GREEN
   m.roughness=1
   m.ao_enabled=true
   m.ao_texture=m.roughness_texture
   m.ao_light_affect=.74
 if key == "gold":
  m.metallic = 0.55
  m.roughness = 0.33
 if key in ["light","green","clock","cut","card"]:
  m.emission_enabled = true
  m.emission = m.albedo_color
  m.emission_texture = m.albedo_texture
  m.emission_energy_multiplier = {"clock":0.42,"card":0.18}.get(key,2.1)
 if key in ["void","cut"] or (key=="card" and not high):
  m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mats[key] = m
 return m

func part(key,pos,angle=0.0):
 var n = kit.get_node(key).duplicate()
 add_child(n)
 n.position = pos
 n.rotation.y = angle
 return n

func box(key,pos,size,tiling=Vector3.ONE,parent=self):
 var n = MeshInstance3D.new()
 var mesh = BoxMesh.new()
 mesh.size = size
 n.mesh = mesh
 n.material_override = material(key)
 if tiling != Vector3.ONE:
  n.material_override = n.material_override.duplicate()
  n.material_override.uv1_scale = tiling
 parent.add_child(n)
 n.position = pos
 return n

func light(pos,tint,power,radius,shadow=false):
 var l = OmniLight3D.new()
 l.light_color = tint
 l.light_energy = power
 l.light_indirect_energy = 1.4
 l.omni_range = radius
 l.omni_attenuation = 1.24
 l.shadow_enabled = shadow
 l.shadow_bias = 0.06
 add_child(l)
 l.position = pos
 lamps.append(l)
 return l

func plaque(words,pos,angle=0.0,size=0.004):
 var n = Label3D.new()
 n.text = words
 n.font = MONO
 n.font_size = 60
 n.pixel_size = size
 n.modulate = Color("ffe6af")
 n.outline_size = 2
 n.shaded = false
 n.double_sided = false
 add_child(n)
 n.position = pos
 n.rotation.y = angle
 return n

func block(x,z,w,d):
 blocks.append(Rect2(x-w/2,z-d/2,w,d))

func stack(x,z,index,angle=0.0):
 var pos = Vector3(x,0,z)
 var occ = OccluderInstance3D.new()
 occ.occluder = BoxOccluder3D.new()
 occ.occluder.size = Vector3(3.12,2.96,.14)
 occ.position = pos+Vector3.UP*1.52
 occ.rotation.y = angle
 add_child(occ)
 var near = part("Shelf"+str(index%3),pos,angle)
 # Offset by complete bindings in the 20 x 5 atlas. Each shelf uses another run.
 for surface in near.mesh.get_surface_count():
  if near.mesh.surface_get_material(surface).resource_name=="spines":
   var leather=material("spines").duplicate()
   var serial=index+zone*7+(9 if x<0 else 0)
   leather.uv1_offset=Vector3((serial*7%20)*.05,(serial*3%5)*.2,0)
   leather.albedo_color=Color.from_hsv(.065+.08*sin(serial),.12,.87+.11*cos(serial))
   near.set_surface_override_material(surface,leather)
 if angle == 0:
  block(x,z,3.35,1.02)
 else:
  block(x,z,1.02,3.35)

func build(data,i,sides=[]):
 zone = i
 data_ref = data
 for side in sides:gates[side] = true
 kit = KIT.instantiate()
 add_child(kit)
 kit.visible = false
 for n in kit.get_children():
  for j in n.mesh.get_surface_count():
   var source = n.mesh.surface_get_material(j).resource_name
   n.set_surface_override_material(j,material(source))
 env = Environment.new()
 env.background_mode = Environment.BG_COLOR
 env.background_color = Color(data.haze)
 env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color = Color("adc3cc")
 env.ambient_light_energy = 0.182
 env.fog_enabled = true
 env.fog_light_color = Color(data.haze)
 env.fog_density = 0.051
 env.fog_sky_affect = 0.0
 env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
 env.tonemap_exposure = 1.0
 env.tonemap_white = 3.2
 if high:
  var baked="res://art/irradiance%d.res"%zone
  if ResourceLoader.exists(baked) and not "--bake" in OS.get_cmdline_user_args():
   var probe=VoxelGI.new()
   add_child(probe)
   probe.position=Vector3(0,3.55,0)
   probe.size=Vector3(21,10,26)
   probe.subdiv=VoxelGI.SUBDIV_64
   probe.data=load(baked)
  env.ambient_light_energy=.126
  env.ssao_enabled=true
  env.ssao_radius=.72
  env.ssao_intensity=2.3
  env.ssil_enabled=true
  env.ssil_radius=2
  env.glow_enabled=true
  env.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
  env.glow_intensity=.45
  env.volumetric_fog_enabled=true
  env.volumetric_fog_density=.018
  env.volumetric_fog_albedo=Color("abbabf")
  env.volumetric_fog_anisotropy=.53
  env.fog_density=.025
 flooring("tiles" if i==1 else "parquet",Vector3(0,-.061,0),Vector3(16,.12,24),Vector2(5,8))
 flooring(data.carpet,Vector3(0,.003,0),Vector3(3.1,.009,23.98),Vector2(1,8))
 box("dark",Vector3(0,7.23,0),Vector3(16,.3,24))
 for side in [-1,1]:
  if gates.has(side):
   var a = GATE_Z-GATE_HALF
   var b = GATE_Z+GATE_HALF
   box("lime",Vector3(8.08*side,3.55,(a-12)/2),Vector3(.18,7.2,a+12),Vector3(5,2,1))
   box("lime",Vector3(8.08*side,3.55,(b+12)/2),Vector3(.18,7.2,12-b),Vector3(.5,2,1))
   box("lime",Vector3(8.08*side,5.1,GATE_Z),Vector3(.18,4.2,2*GATE_HALF),Vector3(.5,1,1))
   gate_frame(side)
   if side==1:
    leaf = Node3D.new()
    add_child(leaf)
    leaf.position = Vector3(8.08,0,GATE_Z-GATE_HALF)
    box("oak",Vector3(0,1.5,GATE_HALF),Vector3(.07,2.98,2*GATE_HALF-.04),Vector3(1,2,1),leaf)
    box("gold",Vector3(-.06,1.1,2*GATE_HALF-.25),Vector3(.04,.05,.18),Vector3.ONE,leaf)
  else:
   box("lime",Vector3(8.08*side,3.55,0),Vector3(.18,7.2,24),Vector3(6,2,1))
  box("lime",Vector3(0,3.55,12.08*side),Vector3(16,7.2,.18),Vector3(4,2,1))
  for j in 6:
   if j==0 and gates.has(side):continue
   part("Panel",Vector3(7.97*side,0,10-4*j),-side*PI/2)
  for j in 4:
   part("Panel",Vector3(-6+4*j,0,11.97*side),PI if side>0 else 0)
  box("oak",Vector3(5.5*side,4.22,0),Vector3(5.1,.24,24),Vector3(2,8,1))
  box("oak",Vector3(2.94*side,5.63,0),Vector3(.16,3,24),Vector3(8,2,1))
  for j in 12:
   box("oak",Vector3(5.46*side,4.01,j*2-11),Vector3(5.04,.21,.17))
  for j in data.shelves.size():
   var z = data.shelves[j]
   stack(side*4.43,z,j+int(side+1))
   if zone==0:
    for k in range(2+j):
     box("leather" if k%2 else "oak",Vector3(side*3.13,3.23+.067*k,z),Vector3(.33,.065,.431)).rotation.y=.19*sin(k+j)
     box("paper",Vector3(side*3.114,3.23+.067*k,z),Vector3(.336,.045,.408)).rotation.y=.19*sin(k+j)
   var n=2*j+(0 if side<0 else 1)
   # Two shelves line up with a column. Mount these plaques on the inward face.
   var pier = zone==2 and j==1
   var x = 2.19 if pier else 2.67
   var depth_z = 4 if pier else z
   if n<data.aisles.size():
    var text = ["%02d"%(n+1),data.aisles[n]]
    box("gold",Vector3(side*x,2.22,depth_z),Vector3(.048,.443,.858))
    signboard("a%d_%d"%[zone,n],text,Vector3(side*(x-.027),2.22,depth_z),-side*PI/2,.84)
   else:plaque("%02d"%(n+1),Vector3(side*x,2.22,z),-side*PI/2,.004)
 for j in 5:
  var z = 9-5*j
  part("Arc",Vector3(0,0,z))
  for s in [-1,1]:
   block(s*2.62,z,.78,.78)
  if j<4:
   part("Vault",Vector3(0,0,z-2.5))
   part("Pendant",Vector3(0,3.87,z-2.5))
   if not high:volume(Vector3(0,2.97,z-2.5),Color(data.light))
   aura(Vector3(0,3.83,z-2.5),Color(Color(data.light),.47),4.3)
   light(Vector3(0,3.29,z-2.5),Color(data.light),2.1,5.75,high)
 for z in [10.5,-11.5]:
  part("Vault",Vector3(0,0,z)).scale.z = .6 if z>0 else .2
 part("Dial",Vector3(0,4.93,-11.7))
 clock_light = light(Vector3(0,4.81,-10.97),Color(data.light),1.2,3.7)
 plaque("F O N D S    D E    S O R N E",Vector3(0,3.15,-11.53),0,.003)
 for s in [-1,1]:
  for j in range(5):
   var z = 8.45-4*j
   light(Vector3(s*6.92,2.85,z),Color("77cacc") if i!=2 else Color("ef5942"),.82,4.45)
 for j in 3:
  var p = Vector3(0,0,-10.37) if j==2 else Vector3(-6.34 if j==0 else 6.34,0,data.tables[j])
  part("Desk",p)
  desktop(p,j)
  block(p.x,p.z,2.12,1.16)
  part("Lamp",p+Vector3(-.72,1.075,0))
  aura(p+Vector3(-.72,1.49,0),Color(.32,1,.69,.56),2.3)
  light(p+Vector3(-.65,1.43,.2),Color("9dffbc"),.36,2.6)
  points.append(p+Vector3(0,1.29,.1))
  if j<2:
   var card = part("File",points[j])
   card.rotation.x = -.35
   cards.append(card)
   for s in [-1,1]:
    plaque("FICHE  "+str(j+1),p+Vector3(0,1.93,0),PI if s<0 else 0,.0027)
  else:
   part("Machine",p+Vector3(0,1.08,0))
   plaque("R E T O U R S",p+Vector3(0,.8,.576),0,.0027)
  for k in 4:
   var paper = box("paper",p+Vector3(.61,1.081+.008*k,.07),Vector3(.32,.006,.42))
   paper.rotation.y = k*.21
 dress()
 clerestory()
 make_grid()
 make_white()
 atmosphere()
 ai = White.new()
 entity.visible = false

func rooms_label(side):
 return "←  "+data_ref.get("prev","") if side<0 else data_ref.get("next","")+"  →"

func open_gate(side,instant=false):
 gate_open[side] = true
 if side==1 and leaf:
  if instant:
   leaf.position.z=GATE_Z-GATE_HALF*3.1
  else:
   create_tween().tween_property(leaf,"position:z",GATE_Z-GATE_HALF*3.1,1.35).set_trans(Tween.TRANS_SINE)

func free_at(p,r=.32,through=true):
 if abs(p.y)>11.72-r:
  return false
 if abs(p.x)>7.72-r:
  var side = 1 if p.x>0 else -1
  if not (through and gate_open[side] and abs(p.y-GATE_Z)<GATE_HALF-r and abs(p.x)<8.6):
   return false
 for b in blocks:
  if b.grow(r).has_point(p):
   return false
 return true

func clear(a,b,padding=0.0):
 for rect in blocks:
  var r = rect.grow(padding)
  var solid = AABB(Vector3(r.position.x,0,r.position.y),Vector3(r.size.x,3,r.size.y))
  if solid.intersects_segment(Vector3(a.x,1,a.y),Vector3(b.x,1,b.y))!=null:
   return false
 return true

func make_grid():
 grid.region = Rect2i(-32,-48,65,97)
 grid.cell_size = Vector2(.25,.25)
 grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 grid.update()
 for x in range(-32,33):
  for z in range(-48,49):
   if not free_at(Vector2(x,z)*.25,.32):
    grid.set_point_solid(Vector2i(x,z))

func nearest(p):
 var cell = Vector2i((p*4).round())
 for radius in 5:
  for x in range(-radius,radius+1):
   for z in range(-radius,radius+1):
    var c = cell+Vector2i(x,z)
    if grid.is_in_boundsv(c) and not grid.is_point_solid(c):
     return c
 return cell

func route(a,b):
 return grid.get_point_path(nearest(a),nearest(b))

func make_white():
 entity = Node3D.new()
 add_child(entity)
 var ink=ShaderMaterial.new()
 ink.shader=preload("res://art/ink.gdshader")
 for j in 17:
  var strip = box("void",Vector3((j-8)*.031,1.29,0),Vector3(.035,2.61-abs(j-8)*.1+sin(j*3.1)*.25,.093),Vector3.ONE,entity)
  strip.rotation.z = .03*cos(j)
  strip.material_override=ink
  strip.position.z=.016*sin(j*.7)
 aura_on_white(entity)
 box("cut",Vector3(.03,1.55,.064),Vector3(.012,1.72,.012),Vector3.ONE,entity)
 for j in 83:
  leaves.append(box("paper" if j%4 else "void",Vector3.ZERO,Vector3(.065+.015*(j%6),.108+.019*(j%6),.004),Vector3.ONE,entity))
 var l = OmniLight3D.new()
 entity.add_child(l)
 l.position = Vector3(0,1.35,.2)
 l.light_color = Color("b9e4ff")
 l.light_energy = 2.85
 l.omni_range = 3.1

func drift(t):
 for j in leaves.size():
  var a = j*7.31+t*(1+j%4*.3)
  leaves[j].position = Vector3(cos(a)*(.34+j%7*.088),fposmod(j*1.17+.38*t,2.85),sin(a)*(.34+j%7*.059))
  leaves[j].rotation = Vector3(a,j*2.4+t,sin(a*2))

# Soft halos fade naturally against opaque geometry. Floor decals approximate contact shadows.
func aura(p,color,size):
 var n = Sprite3D.new()
 n.texture = load("res://art/halo.png")
 n.pixel_size = size/256
 n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
 n.modulate = color
 n.position = p
 add_child(n)
 return n

func atmosphere():
 for b in blocks:
  var n = Sprite3D.new()
  n.texture = load("res://art/contact.png")
  n.rotation.x = -PI/2
  n.pixel_size = 1.0/256
  n.scale = Vector3(b.size.x+1.52,b.size.y+1.58,1)
  n.modulate = Color(0,0,0,.8)
  n.position = Vector3(b.get_center().x,.014,b.get_center().y)
  add_child(n)
 var dust = CPUParticles3D.new()
 dust.amount = 730
 dust.lifetime = 13
 dust.preprocess = 9
 dust.mesh = QuadMesh.new()
 dust.mesh.size = Vector2(.012,.012)
 var m = StandardMaterial3D.new()
 m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
 m.albedo_color = Color(.91,.82,.59,.48)
 dust.mesh.material = m
 dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
 dust.emission_box_extents = Vector3(7,1.9,12)
 dust.gravity = Vector3(.003,-.012,0)
 dust.position.y = 2.3
 dust.local_coords = true
 dust.initial_velocity_min = .02
 dust.initial_velocity_max = .09
 add_child(dust)

func signboard(id,words,pos,angle,w):
 var plane=MeshInstance3D.new()
 var quad=QuadMesh.new()
 quad.size=Vector2(w,w*.5)
 var m=StandardMaterial3D.new()
 m.albedo_texture=texture("res://art/signs/"+id+".jpg")
 m.emission_enabled=true
 m.emission_texture=m.albedo_texture
 m.emission=Color.BLACK
 m.emission_energy_multiplier=.59 if high else .68
 m.albedo_color=Color(.44,.44,.44)
 m.roughness=.38 if id.begins_with("a") else .83
 plane.mesh=quad
 plane.material_override=m
 plane.set_meta("inscription",words)
 plane.position=pos
 plane.rotation.y=angle
 plane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(plane)

func tag(words,pos,angle=0.0,depth=.46):
 var crate=words.begins_with("SECTEUR")
 var key="c%d"%data_ref.crates.find(words) if crate else "r"+words[7]
 for k in [0,PI]:
  var normal=Vector3(sin(angle+k),0,cos(angle+k))
  var at=pos+normal*depth
  box("oak" if crate else "gold",at,Vector3(.96,.49,.032)).rotation.y=angle
  signboard(key,[words],at+normal*.019,angle+k,.924)

# Étiquette peinte au bas de la façade de la machine (la façade regarde l'axe +z local).
func reel(p,angle,words):
 part("Reel",Vector3(p.x,0,p.y),angle)
 if is_zero_approx(fmod(angle,PI)):block(p.x,p.y,1.49,.85)
 else:block(p.x,p.y,.85,1.49)
 tag(words,Vector3(p.x,.54,p.y),angle,.48)

func dress():
 if data_ref.has("reel"):
  var r = data_ref.reel
  reel(Vector2(r[0],r[1]),r[2],r[3])
 if zone==1:
  var crates = data_ref.crates
  var k = 0
  for p in [Vector2(-1.5,5.75),Vector2(.94,.45),Vector2(-1.5,-4.7),Vector2(6.76,-5.7),Vector2(-6.8,4.4)]:
   part("Crate",Vector3(p.x,0,p.y))
   block(p.x,p.y,1.5,1.04)
   # Two lengths of tarred packing strap over each shipment.
   for edge in [-.48,.48]:
    var height=1.84 if p.x<0 else .922
    box("leather",Vector3(p.x+edge,height,p.y),Vector3(.048,.019,1.033))
    box("gold",Vector3(p.x+edge,height+.018,p.y+.13),Vector3(.069,.024,.083))
   if p.x<0:part("Crate",Vector3(p.x,.913,p.y),.04)
   tag(crates[k],Vector3(p.x,1.45 if p.x<0 else .54,p.y),0,.555)
   k += 1
  for s in [-1,1]:
   box("gold",Vector3(s*7.71,2.4,0),Vector3(.028,.057,23.98))
   for z in [4.6,-5.5]:
    plaque("CRUE    —    1964",Vector3(7.68*s,2.7,z),-s*PI/2,.003)
 elif zone==2:
  var k = 0
  for s in [-1,1]:
   for z in [5.65,-1.9,-9.6]:
    var x = 4.1*s
    part("Reel",Vector3(x,0,z),-s*PI/2)
    block(x,z,.85,1.49)
    tag(data_ref.reels[k],Vector3(x,.54,z),-s*PI/2,.48)
    for j in 3:
     box("leather",Vector3(x,1.74+.056*j,z-.34),Vector3(.42,.053,.44)).rotation.y=.14*j
     box("paper",Vector3(x-.208*s,1.74+.056*j,z-.34),Vector3(.009,.028,.17))
    k += 1
    light(Vector3(x-s*.58,1.45,z),Color("ff361b"),.34,2)
   for z in [6.4,1.1,-3.3,-8.8]:
    var rope = box("dark",Vector3(1.95*s,3.3,z),Vector3(.038,1.9,.05))
    rope.rotation.z = .11*s
    var tag = part("File",Vector3(1.85*s,2.32,z))
    tag.rotation.z = -.095*s
    tag.rotation.y = z

func volume(p,hue):
 var node = MeshInstance3D.new()
 var shape = SphereMesh.new()
 shape.radius = 1
 shape.height = 2
 shape.radial_segments = 20
 shape.rings = 12
 node.mesh = shape
 node.scale = Vector3(1.67,2.43,1.67)
 node.position = p
 var m = ShaderMaterial.new()
 m.shader = preload("res://art/mist.gdshader")
 m.set_shader_parameter("tint",hue)
 node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 node.material_override = m
 add_child(node)

func flooring(key,p,extent,scale_uv):
 box(key,p,extent,Vector3(scale_uv.x,scale_uv.y,1))

# Leaded clerestory. Source and projected beam share a centre above the nave.
func clerestory():
 var tint = [Color("94c7e4"),Color("78e7df"),Color("ffb28b")][zone]
 for j in 4:
  var s = 1 if j%2==0 else -1
  var p = Vector3(s*2.18,5.77,6.45-j*5)
  var frame = Node3D.new()
  add_child(frame)
  frame.position = p
  frame.rotation.z = s*.60
  var glass = box("light",Vector3.ZERO,Vector3(.06,1.16,2.1),Vector3.ONE,frame)
  var m = material("light").duplicate()
  m.albedo_color=tint
  m.emission=tint
  m.emission_energy_multiplier=1.6
  glass.material_override=m
  glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  for k in range(-3,4):
   box("dark",Vector3(-s*.06,0,k*.35),Vector3(.09,1.25,.04),Vector3.ONE,frame)
  for y in [-.58,0,.58]:
   box("gold",Vector3(-s*.06,y,0),Vector3(.09,.054,2.19),Vector3.ONE,frame)
  var shaft = SpotLight3D.new()
  add_child(shaft)
  shaft.position = p-Vector3(s*.32,.24,0)
  shaft.look_at(Vector3(-s*1.65,0,p.z-.6))
  shaft.light_color = tint
  shaft.light_energy = 6.4
  shaft.light_volumetric_fog_energy = 4
  shaft.spot_range = 9.2
  shaft.spot_angle = 19
  shaft.spot_angle_attenuation = .68
  shaft.shadow_enabled = high

func gate_frame(side):
 var frame=Node3D.new()
 add_child(frame)
 frame.position=Vector3(7.92*side,0,10)
 frame.rotation.y=-side*PI/2
 for e in [-1,1]:
  for trim in [[1.14,.28,2.28,"stone",.24],[.18,.39,.36,"oak",.32],[2.25,.4,.14,"gold",.32],[1.3,.03,1.86,"gold",.252]]:
   box(trim[3],Vector3(e*1.25,trim[0],0),Vector3(trim[1],trim[2],trim[4]),Vector3.ONE,frame)
  box("gold",Vector3(e*1.25,1.92,.17),Vector3(.138,.52,.136),Vector3.ONE,frame)
  box("light",Vector3(e*1.25,1.91,.191),Vector3(.14,.37,.144),Vector3.ONE,frame)
  var p=frame.position+Vector3(-side*.38,1.9,side*e*1.25)
  aura(p,Color(1,.65,.26,.61),1.85)
  # Added directly so the four lamps indexed by the threat stay in order.
  var l=OmniLight3D.new()
  add_child(l)
  l.position=p
  l.light_color=Color("ffb564")
  l.light_energy=.86
  l.omni_range=2.65
 for j in 23:
  var a=PI*(j+.5)/23
  var v=Vector3(cos(a),sin(a),0)
  var tile=box("gold" if j==11 else "oak",Vector3(0,2.32,0)+v*1.235,Vector3(.296,.18,.27),Vector3.ONE,frame)
  tile.rotation.z=a
  var bead=box("gold",Vector3(0,2.32,0)+v*1.119,Vector3(.032,.16,.286),Vector3.ONE,frame)
  bead.rotation.z=a
 box("dark",Vector3(0,3.2,.15),Vector3(2.23,.33,.06),Vector3.ONE,frame)
 plaque(rooms_label(side),Vector3(7.726*side,3.2,10),-side*PI/2,.0028)
 box("stone",Vector3(0,-.045,0),Vector3(2.24,.095,.55),Vector3.ONE,frame)

func aura_on_white(parent):
 var spill=OmniLight3D.new()
 parent.add_child(spill)
 spill.position=Vector3(0,.35,-.34)
 spill.light_color=Color("82ddff")
 spill.omni_range=1.6
 spill.light_energy=1.7

func desktop(p,index):
 # Numbered workstations share a brass-bound desk tray.
 var corner=p+Vector3(.72,1.1,-.306)
 box("oak",corner,Vector3(.47,.042,.223))
 for k in [-1,1]:
  box("gold",corner+Vector3(.221*k,.029,0),Vector3(.017,.068,.228))
 for k in range(3+index):
  var pad=corner+Vector3(-.16+k*.064,0,0)
  var h=.23+.055*sin(k+index)
  if zone==0:
   box("leather",pad+Vector3(0,h/2+.021,0),Vector3(.055,h,.174))
   box("gold",pad+Vector3(0,h-.02,.088),Vector3(.052,.017,.007))
  elif zone==1:
   box("stone",pad+Vector3(0,.044,0),Vector3(.057,.041,.197))
   box("gold",pad+Vector3(0,.074,0),Vector3(.031,.024,.051))
  else:
   box("dark",pad+Vector3(0,.098,0),Vector3(.05,.15,.167))
   box("paper",pad+Vector3(0,.107,.085),Vector3(.036,.105,.006))
 var pen=p+Vector3(.64,1.122,.05)
 box("dark",pen,Vector3(.021,.017,.246)).rotation.y=.62
 box("gold",pen+Vector3(.05,0,.07),Vector3(.022,.021,.036)).rotation.y=.62
