extends Node3D
const Room = preload("room.gd")
const White = preload("white.gd")
const Hud = preload("hud.gd")
const Mixer = preload("mixer.gd")
var rooms = JSON.parse_string(FileAccess.get_file_as_string("res://data/rooms.json"))
var room
var ai
var hud
var mixer
var cam = Camera3D.new()
var torch = SpotLight3D.new()
var zone = 0
var data
var mode = "walk"
var elapsed = 0.0
var pos = Vector2(0,10.48)
var motion = Vector2.ZERO
var yaw = 0.0
var pitch = -.06
var crouch = false
var lit = true
var step = 0.0
var height = 1.64
var target = -1
var prompt = ""
var sub = ""
var sub_time = 0.0
var page = 0
var inventory = []
var code = ""
var message = ""
var args = OS.get_cmdline_user_args()
var shot = 0.0
var fx = ColorRect.new()

func _ready():
 add_child(cam)
 cam.fov = 70
 cam.near = .055
 cam.far = 36
 cam.add_child(torch)
 torch.position = Vector3(.14,-.12,0)
 torch.light_color = Color("ffedcb")
 torch.spot_range = 13
 torch.spot_angle = 30
 torch.spot_angle_attenuation = 2.2
 torch.light_energy = 1.69
 torch.shadow_enabled = true
 torch.shadow_bias = .035
 mixer = Mixer.new()
 add_child(mixer)
 add_child(fx)
 fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
 fx.material = ShaderMaterial.new()
 fx.material.shader = preload("res://art/grade.gdshader")
 hud = Hud.new()
 add_child(hud)
 hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 hud.g = self
 start(0)
 if "--check" in args:finish()
 Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func start(i):
 if room:
  room.free()
 zone = i
 data = rooms[i]
 room = Room.new()
 add_child(room)
 room.build(data,i)
 mixer.reverb.room_size = data.echo
 mixer.quiet = false
 ai = White.new()
 ai.active = i>0 or inventory.size()>0
 room.entity.visible = ai.active
 pos = Vector2(0,10.48)
 yaw = 0
 pitch = -.06
 elapsed = 0
 motion = Vector2.ZERO
 for j in 2:
  room.cards[j].visible = (i*2+j) not in inventory
 mode = "walk"
 update_cam(0)

func update_cam(dt):
 height = move_toward(height,1.04 if crouch else 1.64,dt*3)
 var bob = minf(motion.length()/2.0,1.0)
 cam.position = Vector3(pos.x,height+sin(step*TAU)*.024*bob,pos.y)
 cam.rotation = Vector3(pitch,yaw,cos(step*PI)*.01*bob)
 torch.visible = lit
 torch.rotation.y = sin(step*PI)*.025*bob

func caption(value,seconds=3.0):
 sub = value
 sub_time = seconds

func aim():
 target = -1
 prompt = ""
 for j in 3:
  var delta_pos = room.points[j]-cam.position
  if delta_pos.length()<2.55 and delta_pos.normalized().dot(-cam.basis.z)>.76:
   target = j
   prompt = "[ E ]   "+("Examiner la fiche" if j<2 else "Saisir une cote")
   break

func interact():
 if target<0:return
 if target<2:
  page = target
  if zone*2+page not in inventory:
   inventory.append(zone*2+page)
   room.cards[page].visible = false
   ai.active = true
   room.entity.visible = true
  mixer.play("leaf")
  mode = "read"
 elif not room.opened:
  if not inventory.has(zone*2) or not inventory.has(zone*2+1):
   caption("Il faut les deux fiches de cette salle.")
   mixer.play("knock")
   return
  code = ""
  message = ""
  mode = "code"

func submit():
 if code==data.answer:
  room.opened = true
  room.entity.visible = false
  ai.active = false
  mixer.quiet = true
  mixer.play("bell")
  mixer.play("voice"+str(zone))
  caption(data.announcement,6)
  mode = "walk"
 else:
  message = "Cote inconnue"
  mixer.play("knock")
  code = ""

func _input(e):
 if e is InputEventMouseMotion and mode=="walk":
  yaw -= e.relative.x*.002
  pitch = clampf(pitch-e.relative.y*.002,-1.44,1.44)
 if e is InputEventKey and e.pressed and not e.echo:
  var k = e.keycode
  if mode=="walk":
   if k==KEY_F:
    lit = not lit
    mixer.play("tick")
   if k==KEY_E:interact()
   if k==KEY_ESCAPE:get_tree().quit()
  elif k==KEY_ESCAPE or mode=="read":
   mode = "walk"
  elif mode=="code":
   if k==KEY_ENTER:submit()
   elif k==KEY_BACKSPACE:code=code.left(-1)
   elif k>=KEY_0 and k<=KEY_9 and code.length()<3:code+=char(k)

func _physics_process(dt):
 if not room:return
 if mode=="walk":
  var v = Vector2(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W)))
  crouch = Input.is_key_pressed(KEY_CTRL)
  walk(dt,v,Input.is_key_pressed(KEY_SHIFT))
  aim()
 if "--slice" in args:
  shot += dt
  if shot<3:
   pos = Vector2(0,10-shot*2)
   pitch = .07
  elif shot<6:
   pos = Vector2(-1-(shot-3)*1.32,3.5)
   yaw = PI/2
   pitch = -.14
  elif shot<8:
   pos = Vector2(-6.34,5.1)
   yaw = 0
   pitch = -.25
   if shot>7 and inventory.is_empty():aim(); interact()
  else:
   mode = "walk"
   pos = Vector2(0,4)
   pitch = .04
   yaw = 0
   if shot>10:
    inventory = [0,1]
    pos = Vector2(0,-8.8)
    pitch = -.2
    if not room.opened:
     code = "472"
     submit()
   if shot>14:finish()
  update_cam(dt)
 hud.queue_redraw()

func walk(dt,v,run):
 elapsed += dt
 sub_time -= dt
 var speed = 1.19 if crouch else (4.38 if run else 2.36)
 motion = motion.move_toward(v.limit_length().rotated(-yaw)*speed,dt*15.0)
 var prev = pos
 if room.free_at(pos+Vector2(motion.x*dt,0)):pos.x+=motion.x*dt
 if room.free_at(pos+Vector2(0,motion.y*dt)):pos.y+=motion.y*dt
 var old = floori(step)
 step += pos.distance_to(prev)/(.74 if crouch else 1.16)
 var noise = 0
 if floori(step)>old:
  var rug = abs(pos.x)<1.55
  mixer.play("wool" if rug else ("tile" if zone==1 else "wood"),-20 if crouch else (-7 if run else -12),null,randf_range(.89,1.09))
  noise = (1.2 if crouch else (13.0 if run else 5.2))*(.48 if rug else 1.0)
 if floori(elapsed/10)>floori((elapsed-dt)/10) and not room.opened:
  mixer.play("creak",-10,Vector3(4*cos(elapsed),1,pos.y-2))
 if ai.tick(dt,room,pos,crouch,lit,noise):
  mixer.play("erase")
  start(zone)
 var monster = room.entity
 monster.position = Vector3(ai.pos.x,0,ai.pos.y)
 monster.rotation.y = atan2(pos.x-ai.pos.x,pos.y-ai.pos.y)
 room.drift(elapsed)
 mixer.mix(dt,ai.alert,monster.position,ai.active)
 fx.material.set_shader_parameter("threat",ai.alert if ai.active else 0)
 update_cam(dt)

func finish(status=0):
 set_physics_process(false)
 set_process_input(false)
 mixer.stop_all()
 await get_tree().create_timer(.25).timeout
 get_tree().quit(status)
