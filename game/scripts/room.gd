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

func material(key):
 if mats.has(key):
  return mats[key]
 var m = StandardMaterial3D.new()
 var colors = {"dark":"211610","leather":"42312a","paper":"ead6a1","gold":"c49151","stone":"89705d","light":"ffd794","green":"47efac","void":"030304","cut":"f4efe6"}
 if colors.has(key):
  m.albedo_color = Color(colors[key])
 else:
  m.albedo_texture = load("res://art/"+key+".png")
  m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 m.roughness = 0.74
 if key == "gold":
  m.metallic = 0.55
  m.roughness = 0.33
 if key in ["light","green","clock","cut","card"]:
  m.emission_enabled = true
  m.emission = m.albedo_color
  m.emission_texture = m.albedo_texture
  m.emission_energy_multiplier = {"clock":0.42,"card":0.19}.get(key,2.1)
 if key in ["void","cut","card"]:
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
 var far = part("Shelf3",pos,angle)
 near.visibility_range_end = 10.0
 far.visibility_range_begin = 10.0
 if angle == 0:
  block(x,z,3.35,1.02)
 else:
  block(x,z,1.02,3.35)

func build(data,i):
 zone = i
 kit = KIT.instantiate()
 add_child(kit)
 kit.visible = false
 for n in kit.get_children():
  for j in n.mesh.get_surface_count():
   var source = n.mesh.surface_get_material(j).resource_name
   n.set_surface_override_material(j,material(source))
 var world = WorldEnvironment.new()
 env = Environment.new()
 world.environment = env
 add_child(world)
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
 flooring("tiles" if i==1 else "parquet",Vector3(0,-.061,0),Vector3(16,.12,24),Vector2(5,8))
 flooring(data.carpet,Vector3(0,.003,0),Vector3(3.1,.009,23.98),Vector2(1,8))
 box("dark",Vector3(0,7.23,0),Vector3(16,.3,24))
 for side in [-1,1]:
  box("lime",Vector3(8.08*side,3.55,0),Vector3(.18,7.2,24),Vector3(6,2,1))
  box("lime",Vector3(0,3.55,12.08*side),Vector3(16,7.2,.18),Vector3(4,2,1))
  for j in 6:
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
   box("dark",Vector3(side*2.7,2.22,z),Vector3(.045,.5,.68))
   plaque("%02d"%(2*j+(1 if side<0 else 2)),Vector3(side*2.668,2.22,z),-side*PI/2,.005)
 for j in 5:
  var z = 9-5*j
  part("Arc",Vector3(0,0,z))
  for s in [-1,1]:
   block(s*2.62,z,.78,.78)
  if j<4:
   part("Vault",Vector3(0,0,z-2.5))
   part("Pendant",Vector3(0,3.87,z-2.5))
   volume(Vector3(0,2.97,z-2.5),Color(data.light))
   aura(Vector3(0,3.83,z-2.5),Color(1,.79,.43,.65),4.8)
   light(Vector3(0,3.29,z-2.5),Color(data.light),2.1,5.75)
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
 make_grid()
 make_white()
 atmosphere()

func free_at(p,r=.32):
 if abs(p.x)>7.72-r or abs(p.y)>11.72-r:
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
 for j in 17:
  var strip = box("void",Vector3((j-8)*.031,1.29,0),Vector3(.035,2.61-abs(j-8)*.1+sin(j*3.1)*.25,.093),Vector3.ONE,entity)
  strip.rotation.z = .03*cos(j)
 box("cut",Vector3(.03,1.55,.064),Vector3(.012,1.72,.012),Vector3.ONE,entity)
 for j in 42:
  leaves.append(box("paper" if j%4 else "void",Vector3.ZERO,Vector3(.12,.19,.004),Vector3.ONE,entity))
 var l = OmniLight3D.new()
 entity.add_child(l)
 l.position = Vector3(0,1.35,.2)
 l.light_color = Color("e3eaff")
 l.light_energy = 2.4
 l.omni_range = 3.1

func drift(t):
 for j in leaves.size():
  var a = j*7.31+t*(1+j%4*.3)
  leaves[j].position = Vector3(cos(a)*(.36+j%5*.08),fposmod(j*1.17+.38*t,2.85),sin(a)*.47)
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
 dust.initial_velocity_min = .02
 dust.initial_velocity_max = .09
 add_child(dust)

func dress():
 if zone==1:
  for p in [Vector2(-1.5,5.75),Vector2(.94,.45),Vector2(-1.5,-4.7),Vector2(6.76,-5.7),Vector2(-6.8,4.4)]:
   part("Crate",Vector3(p.x,0,p.y))
   block(p.x,p.y,1.5,1.04)
   if p.x<0:part("Crate",Vector3(p.x,.913,p.y),.04)
  for s in [-1,1]:
   box("gold",Vector3(s*7.71,2.4,0),Vector3(.028,.057,23.98))
   for z in [4.6,-5.5]:
    plaque("CRUE    —    1964",Vector3(7.68*s,2.7,z),-s*PI/2,.003)
 elif zone==2:
  for s in [-1,1]:
   for z in [5.65,-1.9,-9.6]:
    var x = 4.1*s
    part("Reel",Vector3(x,0,z),-s*PI/2)
    block(x,z,.85,1.49)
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
 var floor_mesh = box(key,p,extent)
 var m = ShaderMaterial.new()
 m.shader = preload("res://art/floor.gdshader")
 m.set_shader_parameter("finish_map",material(key).albedo_texture)
 m.set_shader_parameter("bounce",load("res://art/bounce%d.png"%zone))
 m.set_shader_parameter("repeat_uv",scale_uv)
 floor_mesh.material_override = m
