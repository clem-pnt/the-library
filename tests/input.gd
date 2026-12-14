extends SceneTree
# Exercise the real input path through Godot, independently of bot steering.
var g
var failures = 0

func _initialize():
 run.call_deferred()

func key(k,down=true):
 var event = InputEventKey.new()
 event.physical_keycode = k
 event.keycode = k
 event.pressed = down
 Input.parse_input_event(event)
 Input.flush_buffered_events()

func press(k):
 key(k)
 key(k,false)

func require(cond,label):
 if not cond:
  failures += 1
  print("FAIL ",label," at ",g.mode," ",g.pos)
 else:print("OK ",label)

func run():
 if "--check-ui" not in OS.get_cmdline_user_args():
  quit(2)
  return
 g = load("res://hall.tscn").instantiate()
 root.add_child(g)
 await process_frame
 require(g.mode=="calibrate","first boot")
 press(KEY_ENTER)
 require(g.mode=="title","title")
 press(KEY_ENTER)
 if g.mode=="confirm":
  press(KEY_DOWN)
  press(KEY_ENTER)
 require(g.mode=="intro","new game")
 press(KEY_ENTER)
 require(g.mode=="walk","walk")
 key(KEY_W)
 for n in 177:await physics_frame
 key(KEY_W,false)
 for n in 12:await physics_frame
 require(abs(g.pos.y-3.5)<.2,"forward and decelerate")
 key(KEY_A)
 for n in 62:await physics_frame
 require(g.pos.x> -2 and g.pos.x< -1.8,"column stops player")
 key(KEY_A,false)
 key(KEY_W)
 for n in 18:await physics_frame
 key(KEY_W,false)
 key(KEY_A)
 for n in 74:await physics_frame
 key(KEY_A,false)
 for n in 12:await physics_frame
 require(g.pos.x< -4.36,"strafe through stacks")
 var e = InputEventMouseMotion.new()
 e.position = Vector2(640,360)
 e.global_position = e.position
 e.relative = Vector2(-PI*250,60)
 e.screen_relative = e.relative
 Input.parse_input_event(e)
 Input.flush_buffered_events()
 for n in 3:await physics_frame
 print("look ",g.yaw," ",g.pitch," forward ",-g.cam.basis.z," target ",g.room.points[0])
 require(g.target==0,"mouse targets green desk")
 press(KEY_E)
 require(g.mode=="read" and g.inventory==[0],"take and examine")
 press(KEY_ESCAPE)
 press(KEY_I)
 require(g.mode=="dossier","open inventory")
 press(KEY_ENTER)
 require(g.mode=="read","reread")
 press(KEY_ESCAPE)
 press(KEY_ESCAPE)
 press(KEY_F)
 require(not g.lit,"toggle lamp")
 key(KEY_CTRL)
 for n in 20:await physics_frame
 require(g.height<1.1,"crouch")
 key(KEY_CTRL,false)
 press(KEY_ESCAPE)
 require(g.mode=="pause","pause")
 press(KEY_DOWN)
 press(KEY_DOWN)
 press(KEY_ENTER)
 require(g.record.load_slot() and g.record.slot.inventory==[0],"save to disk")
 press(KEY_ESCAPE)
 for i in 3:press(KEY_DOWN)
 press(KEY_ENTER)
 require(g.mode=="walk" and g.pos.y>10 and g.inventory==[0],"load at entrance")
 print("PASS input" if failures==0 else "FAIL input")
 g.finish(0 if failures==0 else 1)
