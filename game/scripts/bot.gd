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
const ANSWERS = ["472","381","000"]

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
 g.menu_key(KEY_4)
 g.menu_key(KEY_7)
 g.menu_key(KEY_2)
 g.menu_key(KEY_ENTER)
 check(g.room.opened and not g.ai.active,"right answer")
 g.load_slot()
 check(g.room.opened and not g.ai.active,"restore opened")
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
  "walk":navigate(dt)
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

func pad(button):
 var event = InputEventJoypadButton.new()
 event.button_index = button
 event.pressed = true
 g._input(event)
