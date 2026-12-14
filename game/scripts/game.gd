extends Node3D
const Room = preload("room.gd")
const White = preload("white.gd")
const Hud = preload("hud.gd")
const Mixer = preload("mixer.gd")
var rooms = JSON.parse_string(FileAccess.get_file_as_string("res://data/rooms.json"))
var room
var ai
# Les trois salles existent en même temps, côte à côte : un seul bâtiment continu.
const SPAN = 16.4
var level = Node3D.new()
var halls = []
var world_env = WorldEnvironment.new()
var reached = 0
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
var record
var options
var story = JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
var cursor = 0
var rows = []
var previous = "title"
var from_dossier = false
var file_zone = 0
var examined
var digit = 0
var ending = 0
var wait = 0.0
var controller = false
var test
var tour
var auto_mode = false
var title_time = 0.0
var danger = ""
var retry = false
var ui_lock = false
const OPT = ["gain","volume","look","fov","shadows","bob","subs","grain","full","assist","high"]
const LABELS = ["Luminosité","Volume général","Sensibilité","Champ de vision","Ombres de la lampe","Balancement","Sous-titres sonores","Grain","Plein écran","Blanc ralenti","Qualité au redémarrage"]
var fx = ColorRect.new()

func _ready():
 auto_mode = "--check-ui" in args or "--bot" in args or "--suite" in args or "--film" in args or "--bench" in args or "--check" in args
 record = preload("record.gd").new(auto_mode)
 var calibrated = record.load_options() and not auto_mode
 record.load_slot()
 options = record.options if not auto_mode else record.defaults()
 options.high = RenderingServer.get_current_rendering_method()=="forward_plus"
 add_child(level)
 add_child(world_env)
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
 apply()
 show_mode("title" if calibrated else "calibrate")
 get_tree().auto_accept_quit = false
 if "--check" in args:finish()
 if "--bot" in args or "--suite" in args:
  test = load("res://scripts/bot.gd").new()
  test.g = self
 if "--film" in args or "--bench" in args:
  tour = load("res://scripts/tour.gd").new()
  tour.g = self

func build_level():
 for h in halls:h.free()
 halls.clear()
 for j in rooms.size():
  var h = Room.new()
  level.add_child(h)
  var sides = []
  if j>0:sides.append(-1)
  if j<rooms.size()-1:sides.append(1)
  h.build(rooms[j],j,sides)
  h.position.x = j*SPAN
  for k in 2:
   h.cards[k].visible = (j*2+k) not in inventory
  halls.append(h)

# Résoudre une salle ouvre la porte vers la suivante et éteint son Blanc.
func solve(j,instant=false):
 halls[j].opened = true
 halls[j].ai.active = false
 halls[j].entity.visible = false
 if j<halls.size()-1:
  halls[j].open_gate(1,instant)
  halls[j+1].open_gate(-1,instant)

# Changer de salle sans chargement : le niveau glisse pour que la salle courante reste à l'origine.
func enter(i,at):
 zone = i
 reached = maxi(reached,i)
 room = halls[i]
 data = rooms[i]
 ai = room.ai
 pos = at
 level.position.x = -i*SPAN
 cull()
 world_env.environment = room.env
 mixer.reverb.room_size = data.echo
 mixer.quiet = room.opened
 if not room.opened and (i>0 or inventory.size()>0):
  ai.active = true
 room.entity.visible = ai.active
 if not room.visited:
  room.visited = true
  if i>0 and not room.opened:caption(data.title+"   —   "+("tapis, lampe éteinte" if i==1 else "le Blanc rôde"),3)

# Une salle voisine n'est dessinée que si sa porte est ouverte et qu'on se trouve dans la moitié proche de cette porte.
func cull():
 for j in halls.size():
  var side = signi(j-zone)
  halls[j].visible = j==zone or (abs(j-zone)==1 and room.gate_open[side] and pos.y>1.5)

func start(i):
 if examined:
  examined.free()
  examined = null
 build_level()
 for j in i:solve(j,true)
 reached = i
 enter(i,Vector2(0,10.48))
 examined = room.kit.get_node("File").duplicate()
 cam.add_child(examined)
 examined.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 examined.visible = false
 respawn()

# Retour à l'entrée de la salle courante, pièces conservées (après une capture ou un chargement).
func respawn():
 var fresh = room.ai.active
 room.ai = White.new()
 ai = room.ai
 ai.active = fresh
 room.entity.visible = ai.active
 pos = Vector2(0,10.48)
 yaw = 0
 pitch = -.06
 elapsed = 0
 motion = Vector2.ZERO
 step = 0
 height = 1.64
 lit = true
 crouch = false
 sub_time = 0
 target = -1
 prompt = ""
 danger = ""
 show_mode("walk")
 update_cam(0)

func update_cam(dt):
 height = move_toward(height,1.04 if crouch else 1.64,dt*3)
 var bob = minf(motion.length()/2.0,1.0) if options.bob else 0.0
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
   var word = "Examiner la fiche" if j<2 else "Saisir une cote"
   if j==2 and room.opened:word = "Cote validée" if zone<2 else "Ouvrir le registre"
   prompt = ("[ A ]" if controller else "[ "+key_label("Interagir")+" ]")+"   "+word
   break

func interact():
 if target<0:return
 motion = Vector2.ZERO
 if target<2:
  page = target
  file_zone = zone
  from_dossier = false
  if zone*2+page not in inventory:
   inventory.append(zone*2+page)
   room.cards[page].visible = false
   ai.active = true
   room.entity.visible = true
   save_slot()
  mixer.play("leaf")
  show_mode("read")
 elif not room.opened:
  if not inventory.has(zone*2) or not inventory.has(zone*2+1):
   caption("Il faut les deux fiches de cette salle.")
   mixer.play("knock")
   return
  code = ""
  message = ""
  digit = 0
  show_mode("code")
 elif zone<2:
  caption("La porte de droite est ouverte, près de l’entrée : "+rooms[zone+1].title+".",4)
 else:
  show_mode("reveal")

func submit():
 if code==data.answer:
  solve(zone)
  mixer.quiet = true
  mixer.play("bell")
  mixer.play("voice"+str(zone))
  caption(data.announcement+("   La porte de droite s’ouvre." if zone<2 else ""),6)
  save_slot()
  show_mode("walk")
 else:
  message = "Cote inconnue. La machine a sonné."
  mixer.play("knock")
  mixer.play("knock",-4,Vector3(0,1,-10.37),.8)
  code = ""
  if ai.active and ai.state!=White.CHASE:
   ai.change(White.INVESTIGATE,Vector2(0,-8.9))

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
 if pos.x>8.2 and zone<halls.size()-1:
  enter(zone+1,pos-Vector2(SPAN,0))
  save_slot()
  update_cam(dt)
  return
 if pos.x< -8.2 and zone>0:
  enter(zone-1,pos+Vector2(SPAN,0))
  update_cam(dt)
  return
 if floori(elapsed/10)>floori((elapsed-dt)/10) and not room.opened:
  mixer.play("creak",-10,Vector3(4*cos(elapsed),1,pos.y-2))
 var before = ai.state
 if ai.tick(dt*(.63 if options.assist else 1.0),room,pos,crouch,lit,noise):
  mixer.play("erase")
  transition(true)
  return
 # Each fixture loses power smoothly as the erasure field reaches it.
 for j in 4:
  var lamp = room.lamps[j]
  var distance = Vector2(lamp.position.x,lamp.position.z).distance_to(ai.pos)
  var power = 2.1 if not ai.active else lerpf(.44,2.1,smoothstep(.72,3.8,distance))
  lamp.light_energy = move_toward(lamp.light_energy,power,dt*2.7)
 if ai.state==White.CHASE and before!=White.CHASE:
  mixer.play("knock",-6,room.entity.position+Vector3.UP,.7)
 danger = ""
 if ai.active and options.subs and (ai.pos.distance_to(pos)<6 or ai.state==White.CHASE):
  var side = (ai.pos-pos).rotated(yaw)
  danger = "Froissement  /  "+("à droite" if side.x>1 else ("à gauche" if side.x< -1 else ("devant" if side.y<0 else "derrière")))
  if ai.state==White.CHASE:danger = "Poursuite  /  "+danger.get_slice("  /  ",1)
 cull()
 var monster = room.entity
 monster.position = Vector3(ai.pos.x,0,ai.pos.y)
 monster.rotation.y = atan2(pos.x-ai.pos.x,pos.y-ai.pos.y)
 room.drift(elapsed)
 mixer.mix(dt,ai.alert,monster.position,ai.active)
 fx.material.set_shader_parameter("threat",ai.alert if ai.active else 0)
 update_cam(dt)
 distortion()

func distortion():
 var middle=room.entity.global_position+Vector3.UP*1.35
 var d=cam.global_position.distance_to(middle)
 var tear=Vector3.ZERO
 if room.entity.visible and d<6 and not cam.is_position_behind(middle) and room.clear(pos,Vector2(middle.x,middle.z)):
  var center=cam.unproject_position(middle)/get_viewport().get_visible_rect().size
  tear=Vector3(center.x,center.y,1.-smoothstep(1.,6.,d))
 fx.material.set_shader_parameter("tear",tear)

func finish(status=0):
 if ui_lock:return
 ui_lock = true
 set_physics_process(false)
 set_process_input(false)
 mixer.stop_all()
 for frame in 15:
  await get_tree().process_frame
  if DisplayServer.get_name()=="headless":OS.delay_msec(12)
 await get_tree().create_timer(.25).timeout
 get_tree().quit(status)

func key_label(action):
 if DisplayServer.get_name()=="headless":return OS.get_keycode_string(int(options.keys[action]))
 var key = DisplayServer.keyboard_get_keycode_from_physical(int(options.keys[action]))
 if key==0:key = int(options.keys[action])
 return OS.get_keycode_string(key)

func apply():
 cam.fov = options.fov
 torch.shadow_enabled = options.shadows
 fx.material.set_shader_parameter("gain",options.gain)
 fx.material.set_shader_parameter("grain",.024 if options.grain else 0)
 AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.0001,options.volume*.01)))
 if not auto_mode and DisplayServer.get_name()!="headless":
  var full = DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
  if full!=options.full:
   DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if options.full else DisplayServer.WINDOW_MODE_WINDOWED)

# On sauvegarde la salle la plus avancée atteinte : revenir en arrière ne fait pas perdre la progression.
func save_slot():
 if not record.save(reached,inventory,halls[reached].opened):
  caption("Écriture du dossier impossible.")
  return false
 return true

func load_slot():
 if not record.load_slot():
  message = "Aucun dossier valide."
  return
 inventory = record.slot.inventory.duplicate()
 start(record.slot.zone)
 if record.slot.opened:
  solve(zone,true)
  mixer.quiet = true
  caption("Cote validée. La porte de droite est ouverte." if zone<2 else "Cote validée. Rejoignez le pupitre sous l’horloge.",5)

func transition(caught):
 retry = caught
 show_mode("loading")
 wait = 2 if caught else 1.3

func show_mode(next,selected=0):
 fx.material.set_shader_parameter("tear",Vector3.ZERO)
 mode = next
 cursor = selected
 message = ""
 rows = []
 examined.visible = next=="read"
 if examined.visible:
  var distance = .48/tan(deg_to_rad(cam.fov*.5))
  examined.position = Vector3(-.413,0,-distance)
  examined.rotation = Vector3(-.05,.23,-.08)
 match next:
  "title":
   rows = ["Nouvelle partie","Continuer","Options","Crédits","Quitter"]
   if record.slot.is_empty():rows.erase("Continuer")
   mixer.quiet = false
   ai.active = false
   room.entity.visible = false
   lit = false
   torch.visible = false
   fx.material.set_shader_parameter("threat",0)
  "pause":rows = ["Reprendre","Dossier","Sauvegarder","Charger","Options","Écran titre","Quitter"]
  "options":rows = LABELS+["Touches","Retour"]
  "keys":rows = options.keys.keys()+["Réinitialiser","Retour"]
  "dossier":
   for id in inventory:rows.append(rooms[int(id/2.0)].files[id%2][0])
   rows.append("Retour")
  "reveal":rows = ["Publier les neuf noms","Prolonger le prêt"]
  "confirm":rows = ["Annuler","Remplacer le dossier"]
 Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if next=="walk" and not auto_mode else Input.MOUSE_MODE_VISIBLE
 if hud:hud.queue_redraw()

func select_row():
 var item = rows[cursor]
 match item:
  "Nouvelle partie":
   show_mode("intro" if record.slot.is_empty() else "confirm")
  "Remplacer le dossier":show_mode("intro")
  "Annuler","Écran titre":show_mode("title")
  "Continuer","Charger":load_slot()
  "Reprendre":show_mode("walk")
  "Options":
   previous = mode
   show_mode("options")
  "Dossier":show_mode("dossier")
  "Touches":show_mode("keys")
  "Sauvegarder":
   show_mode("walk")
   if save_slot():caption("Dossier sauvegardé. Reprise à l’entrée de la salle.")
  "Réinitialiser":
   options.keys = record.defaults().keys
   show_mode("keys")
  "Crédits":show_mode("credits")
  "Retour":back()
  "Quitter":finish()
  _:
   if mode=="options":adjust(1)
   elif mode=="keys":
    mode = "bind"
    message = "Appuyez sur une touche. Échap pour annuler."
   elif mode=="dossier":
    file_zone = int(inventory[cursor]/2.0)
    page = inventory[cursor]%2
    from_dossier = true
    mixer.play("leaf")
    show_mode("read")
   elif mode=="reveal":
    ending = cursor
    mixer.play("bell",-6,null,1.19 if ending==0 else .7)
    show_mode("end")

func adjust(direction):
 var key = "gain" if mode=="calibrate" else OPT[cursor]
 match key:
  "gain":options.gain = clampf(options.gain+direction*.05,.65,1.8)
  "volume":options.volume = clampf(options.volume+direction*5,0,100)
  "look":options.look = clampf(options.look+direction*10,20,240)
  "fov":options.fov = clampf(options.fov+direction*2,54,94)
  _:options[key] = not options[key]
 apply()

func back():
 match mode:
  "pause":show_mode("walk")
  "options":
   record.write_json("preferences.json",options)
   save_renderer()
   show_mode(previous)
  "keys","bind":
   if mode=="keys":show_mode("options",OPT.size())
   else:show_mode("keys",cursor)
  "read":show_mode("dossier" if from_dossier else "walk")
  "code","dossier":show_mode("walk")
  "credits","confirm","intro":show_mode("title")
  "end":show_mode("credits")
  "reveal":show_mode("walk")

func confirm():
 match mode:
  "calibrate":
   record.write_json("preferences.json",options)
   save_renderer()
   show_mode("title")
  "intro":
   inventory.clear()
   start(0)
   save_slot()
  "read","credits","end":back()
  "code":
   if code.length()==3:submit()
   else:add_digit(digit)
  _:
   if not rows.is_empty():select_row()

func add_digit(n):
 if code.length()<3:
  code += str(n)
  message = ""
  digit = 0
  mixer.play("tick")

func _input(e):
 if not room or ui_lock or mode=="loading" or tour:return
 if e is InputEventMouseMotion:
  if mode=="walk":
   yaw -= e.screen_relative.x*.00002*options.look
   pitch = clampf(pitch-e.screen_relative.y*.00002*options.look,-1.44,1.44)
  elif mode=="read" and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
   examine(e.relative*.01)
  elif mode!="bind":
   var hit = hud.hit(e.position)
   if hit>=0 and hit<rows.size():cursor = hit
  return
 if e is InputEventMouseButton and e.pressed:
  if mode=="walk":
   if e.button_index==MOUSE_BUTTON_LEFT:interact()
  elif mode=="read":
   if e.button_index==MOUSE_BUTTON_RIGHT:back()
  elif e.button_index==MOUSE_BUTTON_LEFT and mode!="bind":
   var hit = hud.hit(e.position)
   if mode=="calibrate" and hit>=0:adjust(-1 if hit==0 else 1)
   elif mode=="code" and hit>=0:
    if hit==10:code = code.left(-1)
    elif hit==11:confirm()
    else:add_digit(hit)
   elif hit>=0 and hit<rows.size():
    cursor = hit
    if mode=="options" and cursor<OPT.size() and hud.local(e.position).x<640:adjust(-1)
    else:confirm()
   elif rows.is_empty() and mode!="code":confirm()
  return
 if e is InputEventKey and e.pressed and not e.echo:
  controller = false
  if mode=="bind" and e.keycode!=KEY_ESCAPE:
   var id = e.physical_keycode
   if id==0 or id in options.keys.values() or float(id) in options.keys.values():
    message = "Touche déjà attribuée."
    return
   options.keys[rows[cursor]] = id
   show_mode("keys",cursor)
  elif mode=="walk":
   if e.keycode==KEY_ESCAPE:show_mode("pause")
   elif e.physical_keycode==int(options.keys.Interagir):interact()
   elif e.physical_keycode==int(options.keys.Lampe):toggle_light()
   elif e.physical_keycode==int(options.keys.Dossier):show_mode("dossier")
  elif mode=="code" and e.physical_keycode>=KEY_0 and e.physical_keycode<=KEY_9:
   add_digit(e.physical_keycode-KEY_0)
  else:menu_key(e.keycode)
 elif e is InputEventJoypadButton and e.pressed:
  controller = true
  if mode=="walk":
   match e.button_index:
    JOY_BUTTON_A:interact()
    JOY_BUTTON_Y:toggle_light()
    JOY_BUTTON_X:show_mode("dossier")
    JOY_BUTTON_START:show_mode("pause")
  else:
   var buttons = {JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_X:KEY_BACKSPACE,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_START:KEY_ESCAPE}
   if buttons.has(e.button_index):menu_key(buttons[e.button_index])

func toggle_light():
 lit = not lit
 mixer.play("tick")

func menu_key(k):
 if k==KEY_ESCAPE:back()
 elif mode=="bind":return
 elif k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
  mixer.play("tick",-12)
  confirm()
 elif mode=="code":
  if k==KEY_BACKSPACE:code=code.left(-1)
  elif k>=KEY_0 and k<=KEY_9:add_digit(k-KEY_0)
  elif k>=KEY_KP_0 and k<=KEY_KP_9:add_digit(k-KEY_KP_0)
  elif k in [KEY_LEFT,KEY_DOWN,KEY_RIGHT,KEY_UP]:digit = posmod(digit+(1 if k in [KEY_UP,KEY_RIGHT] else -1),10)
 elif k in [KEY_UP,KEY_DOWN] and not rows.is_empty():
  cursor = posmod(cursor+(1 if k==KEY_DOWN else -1),rows.size())
  mixer.play("tick",-18)
 elif k in [KEY_LEFT,KEY_RIGHT] and (mode=="calibrate" or (mode=="options" and cursor<OPT.size())):
  adjust(1 if k==KEY_RIGHT else -1)

func examine(delta_pos):
 examined.rotate_y(delta_pos.x)
 examined.rotate_x(delta_pos.y)

func pressed(action):
 return Input.is_physical_key_pressed(int(options.keys[action]))

func axis(n):
 var value = Input.get_joy_axis(0,n)
 return value if abs(value)>.16 else 0.0

func _physics_process(dt):
 if not room or ui_lock:return
 if test:
  test.tick(dt)
  if ui_lock:return
 if tour:
  tour.tick(dt)
  hud.queue_redraw()
  return
 if mode=="walk":
  if not test:
   var v = Vector2(int(pressed("Droite"))-int(pressed("Gauche")),int(pressed("Reculer"))-int(pressed("Avancer")))
   v += Vector2(axis(JOY_AXIS_LEFT_X),axis(JOY_AXIS_LEFT_Y))
   yaw -= axis(JOY_AXIS_RIGHT_X)*dt*.026*options.look
   pitch = clampf(pitch-axis(JOY_AXIS_RIGHT_Y)*dt*.019*options.look,-1.44,1.44)
   crouch = pressed("S’accroupir") or Input.is_joy_button_pressed(0,JOY_BUTTON_B)
   walk(dt,v,pressed("Courir") or Input.is_joy_button_pressed(0,JOY_BUTTON_LEFT_SHOULDER))
   aim()
 elif mode=="loading":
  wait -= dt
  if wait<=0:
   respawn()
   save_slot()
 elif mode=="read":
  examine(Vector2(axis(JOY_AXIS_RIGHT_X)+int(Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_LEFT)),axis(JOY_AXIS_RIGHT_Y))*dt*2)
 elif mode in ["title","calibrate","credits","intro","confirm"] or (mode in ["keys","bind","options"] and previous=="title"):
  title_time += dt
  cam.position = Vector3(-.95,1.38,8.2+sin(title_time*.19)*.36)
  cam.rotation = Vector3(.087,-.001+sin(title_time*.13)*.055,0)
  torch.visible = false
  mixer.mix(dt,0,Vector3.ZERO,false)
 hud.queue_redraw()

func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST and mixer:finish()
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="walk" and room and not auto_mode:
  show_mode("pause")

func _process(_dt):
 if not ui_lock and tour and "--bench" in args:tour.bench()

func save_renderer():
 if auto_mode:return
 var override = ConfigFile.new()
 override.set_value("rendering","renderer/rendering_method","forward_plus" if options.high else "gl_compatibility")
 if override.save("user://qualite.cfg")!=OK:caption("Impossible de mémoriser le rendu.")
