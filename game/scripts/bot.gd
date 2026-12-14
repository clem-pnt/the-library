extends RefCounted
# Test driver. Never moves the player by assignment. Follow a walkable path with
# the game controller, use the same gaze test, read prompts and operate the UI.
var g
var frames = 0
var route = PackedVector2Array()
var captures = 0
var checks = 0
var end_id = 0
var last = -1
var last_area = -1
var meters = 0.0
const ANSWERS = ["837","381","000"]
var backtracked = false
var door_phase = 0

func check(cond,label):
 if not cond:
  if not g.ui_lock:print("FAIL ",label," frame ",frames," mode ",g.mode," position ",g.pos)
  g.finish(1)
  return false
 checks += 1
 return true

func unit():
 var r = g.record
 check(r.write_json("preferences.json",g.options) and r.load_options(),"settings roundtrip")
 check(r.write_json("dossier.json",{"zone":4}) and not r.load_slot(),"bad save rejected")
 check(r.save(0,[0],false) and r.load_slot() and r.slot.inventory==[0],"disk inventory")
 check(r.save(0,[],false),"save reset")
 g.start(0)
 g.target = 2
 g.interact()
 check(g.mode=="walk" and not g.room.opened,"puzzle requires both cards")
 g.target = 1
 g.interact()
 g.back()
 g.interact()
 check(g.inventory==[1],"no duplicate")
 g.back()
 g.inventory.clear()
 g.load_slot()
 check(g.inventory==[1] and not g.room.cards[1].visible,"restore card")
 g.target = 0
 g.interact()
 g.back()
 g.target = 2
 g.interact()
 g.code = "111"
 g.submit()
 check(g.mode=="code" and g.code=="" and not g.room.opened,"wrong answer")
 check(not g.room.free_at(Vector2(8.0,10.0)),"side door closed before the cote")
 g.ai.active = true
 g.ai.grace = 0
 g.ai.state = 0
 g.target = 2
 g.interact()
 g.code = "472"
 g.submit()
 check(g.ai.state==1 and g.ai.target.distance_to(Vector2(0,-8.9))<.01,"old answer refused, machine alerts the Blanc")
 g.menu_key(KEY_8)
 g.menu_key(KEY_3)
 g.menu_key(KEY_7)
 g.menu_key(KEY_ENTER)
 check(g.room.opened and not g.ai.active,"right answer")
 check(g.room.free_at(Vector2(8.0,10.0)) and g.halls[1].gate_open[-1],"side door open after the cote")
 check(not g.room.free_at(Vector2(8.0,10.0),.25,false),"the Blanc stays in its room")
 g.pos = Vector2(8.1,10.0)
 g.yaw = -PI/2
 for k in 12:g.walk(.016,Vector2(0,-1),false)
 check(g.zone==1 and g.pos.x<-7.5 and is_equal_approx(g.level.position.x,-g.SPAN),"walk into the next room")
 check(g.ai==g.halls[1].ai and g.ai.active,"next room has its own Blanc")
 g.yaw = PI/2
 for k in 30:g.walk(.016,Vector2(0,-1),false)
 check(g.zone==0 and g.room.opened and not g.ai.active,"walk back into a solved room")
 check(g.save_slot() and g.record.load_slot() and g.record.slot.zone==1,"backtracking keeps the furthest room")
 g.start(0)
 g.inventory = [0,1]
 g.target = 2
 g.interact()
 for k in "837":g.menu_key(k.unicode_at(0))
 g.menu_key(KEY_ENTER)
 g.load_slot()
 check(g.room.opened and not g.ai.active,"restore opened")
 var words = []
 for h in g.halls:
  for c in h.get_children():
   if c is Label3D:words.append(c.text)
   if c is MeshInstance3D and c.visible and c.mesh is QuadMesh and c.has_meta("inscription") and c.material_override.albedo_texture:words.append_array(c.get_meta("inscription"))
 for w in ["07","VERRERIE","08","FORÊTS","03","MARINE","SECTEUR 8\nPONT","SECTEUR 3\nGARE","SECTEUR 1\nQUAI","BOBINE 1\nLES AULNES\n1 VOIX  ·  RAYÉE","BOBINE 7\nL’ÉCLUSE\n2 VOIX  ·  RAYÉES"]:
  check(w in words,"clue in the world: "+w.replace("\n"," / "))
 var voices = 0
 var reels = {}
 for w in words:
  if w.begins_with("BOBINE") and not reels.has(w):
   reels[w] = true
   voices += int(w.get_slice("\n",2))
 check(voices==9 and reels.size()==8,"the eight reels hold nine voices")
 for i in 3:
  g.start(i)
  for j in 3:
   var p = g.room.points[j]
   check(g.room.route(g.pos,Vector2(p.x,p.z+1.25)).size()>0,"reachable desk")
  check(not g.room.free_at(Vector2(0,12)) and not g.room.free_at(Vector2(8,0)),"wall")
 g.start(0)
 var w = g.ai
 w.grace = 0
 w.active = true
 w.pos = Vector2(4,4)
 w.face = Vector2.DOWN
 w.tick(.016,g.room,Vector2(4,7),false,true,0)
 check(w.state==0,"occluded sight")
 w.tick(.016,g.room,Vector2(4,7),false,true,9)
 check(w.state==1,"investigate sound")
 w.pos = Vector2(0,1)
 w.face = Vector2.DOWN
 w.tick(.016,g.room,Vector2(0,5),false,true,0)
 check(w.state==2,"chase")
 w.pos = Vector2(4,4)
 w.timer = 1.91
 w.tick(.016,g.room,Vector2(4,7),false,true,0)
 check(w.state==3,"search")
 w.timer = 3.3
 w.tick(.016,g.room,Vector2(4,7),false,true,0)
 check(w.state==0,"resume patrol")
 w.pos = g.pos-Vector2(0,.5)
 w.alert = .9
 g.walk(.016,Vector2.ZERO,false)
 check(g.mode=="loading" and g.retry,"capture")
 g.start(0)
 g.show_mode("pause")
 g.menu_key(KEY_DOWN)
 g.confirm()
 check(g.mode=="dossier","pause > dossier")
 g.back()
 g.show_mode("options")
 g.adjust(1)
 check(g.options.gain>1.0,"brightness")
 g.show_mode("keys",0)
 g.confirm()
 var event = InputEventKey.new()
 event.pressed = true
 event.physical_keycode = KEY_U
 event.keycode = KEY_U
 g._input(event)
 check(g.options.keys["Avancer"]==KEY_U,"remap")
 g.options = r.defaults()
 g.show_mode("walk")
 pad(JOY_BUTTON_Y)
 check(not g.lit,"gamepad light")
 pad(JOY_BUTTON_START)
 check(g.mode=="pause","gamepad pause")
 pad(JOY_BUTTON_DPAD_DOWN)
 pad(JOY_BUTTON_A)
 check(g.mode=="dossier","gamepad dossier")
 pad(JOY_BUTTON_B)
 check(g.mode=="walk","gamepad return")
 g.start(2)
 g.inventory = [0,1,2,3]
 g.target = 0
 g.interact()
 pad(JOY_BUTTON_A)
 g.target = 1
 g.interact()
 pad(JOY_BUTTON_A)
 g.target = 2
 g.interact()
 for i in 4:pad(JOY_BUTTON_A)
 check(g.mode=="walk" and g.room.opened,"gamepad three zeros")
 g.show_mode("title")
 pad(JOY_BUTTON_DPAD_DOWN)
 pad(JOY_BUTTON_A)
 check(g.zone==2 and g.room.opened and g.mode=="walk","continue to final choice")
 if not g.ui_lock:
  print("PASS systems: ",checks," assertions")
  g.finish()

func tick(dt):
 frames += 1
 if "--suite" in g.args:
  unit()
  return
 if frames>18000:
  check(false,"timeout")
  return
 match g.mode:
  "calibrate","confirm","intro","read","end":
   if g.mode=="confirm":g.menu_key(KEY_DOWN)
   g.confirm()
  "title":
   print("Title -> play ",end_id)
   g.confirm()
  "walk":
   if g.room.opened and g.zone<2 or door_phase>0:through_door(dt)
   else:navigate(dt)
  "code":
   check(g.inventory.size()==2*g.zone+2,"both cards found")
   for k in ANSWERS[g.zone]:g.menu_key(k.unicode_at(0))
   g.confirm()
   check(g.room.opened,"unlock")
   print("  ",g.data.title," OK, ",g.inventory.size()," files")
  "loading":
   if g.retry and last!=-1:
    captures+=1
    print("  capture ",g.zone," at ",g.pos," approaching ",last)
   last = -1
  "reveal":
   if end_id==1:g.menu_key(KEY_DOWN)
   g.confirm()
   check(g.mode=="end" and g.ending==end_id,"choice")
  "credits":
   check(g.inventory.size()==6,"complete dossier")
   print("  CREDITS — ",g.story.ends[end_id][0])
   g.confirm()
   check(g.mode=="title","return to title")
   if end_id==1:
    print("PASS both routes | ",frames," physics ticks | ",roundi(meters)," m | ",captures," captures")
    g.finish()
   else:
    end_id += 1
    last = -1

func navigate(dt):
 var order = [1,0] if g.zone==1 else [0,1]
 var id = 2
 for j in order:
  if not g.inventory.has(g.zone*2+j):
   id = j
   break
 var p = g.room.points[id]
 var dest = Vector2(p.x,p.z)
 if last!=id or last_area!=g.zone:
  last = id
  last_area = g.zone
  var approach = dest+Vector2(0,1.31)
  if id!=2 and g.zone==2:approach = dest+Vector2(1.7 if id==0 else -1.7,.32)
  route = g.room.route(g.pos,approach)
  if not check(route.size()>1,"path to desk"):return
  if g.lit:g.toggle_light()
 var delta_pos = dest-g.pos
 g.yaw = atan2(-delta_pos.x,-delta_pos.y)
 g.pitch = -.19
 g.update_cam(0)
 g.aim()
 if g.target==id and delta_pos.length()<2.05:
  g.interact()
  return
 while route.size()>1 and g.pos.distance_to(route[0])<.21:route.remove_at(0)
 var next = route[0]
 for j in range(mini(12,route.size()-1),0,-1):
  if g.room.clear(g.pos,route[j],.35):
   next = route[j]
   for k in j:route.remove_at(0)
   break
 var old = g.pos
 g.walk(dt,g.pos.direction_to(next).rotated(g.yaw),true)
 meters += old.distance_to(g.pos)
 if not g.room.free_at(g.pos,.319):check(false,"escaped floor")

# Traverser la porte latérale droite (et, une fois, revenir en arrière pour vérifier la continuité).
func through_door(dt):
 var start_zone = g.zone
 if door_phase==0:
  route = g.room.route(g.pos,Vector2(6.9,10.0))
  if not check(route.size()>1,"path to side door"):return
  door_phase = 1
  last = -1
 if door_phase==1:
  if g.pos.distance_to(Vector2(6.9,10.0))>.3 and route.size()>0:
   walk_route(dt)
   return
  door_phase = 2
 var goal = 1 if door_phase==2 else -1
 g.yaw = -PI/2*goal
 var old_zone = g.zone
 var old = g.pos
 g.walk(dt,Vector2(0,-1),false)
 meters += minf(old.distance_to(g.pos),1)
 if g.zone!=old_zone:
  print("  door ",old_zone," -> ",g.zone," at ",g.pos)
  if door_phase==2 and not backtracked and g.zone==1:
   backtracked = true
   door_phase = 3
   return
  if door_phase==3:
   check(g.zone==0 and g.room.opened and not g.ai.active,"backtrack to solved room")
   door_phase = 2
   return
  door_phase = 0
  last = -1

func walk_route(dt):
 while route.size()>1 and g.pos.distance_to(route[0])<.21:route.remove_at(0)
 var next = route[0]
 var delta_pos = next-g.pos
 g.yaw = atan2(-delta_pos.x,-delta_pos.y)
 var old = g.pos
 g.walk(dt,Vector2(0,-1),false)
 meters += old.distance_to(g.pos)
 if not g.room.free_at(g.pos,.319):check(false,"escaped floor")

func pad(button):
 var event = InputEventJoypadButton.new()
 event.button_index = button
 event.pressed = true
 g._input(event)
