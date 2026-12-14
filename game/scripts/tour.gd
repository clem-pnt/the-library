extends RefCounted
# In-engine shot list. The pilot controls the camera independently of the QA walker.
var g
var time = 0.0
var scene = -1
var frames = 0
var first = 0
var zone = 0
var samples = []
var last = 0
const CUTS = [0,5,11,16,20,24,29,34,39,44,48,53,57,61,65,70]
const LINES = ["","Une vallée sous les eaux.","","","","","Neuf voix effacées.","","","","Ne faites pas de bruit.","","","","L A   P A R T   D U   S I L E N C E"]
func tick(dt):
 if "--bench" in g.args:return
 time += dt
 var idx = 0
 while idx+1<CUTS.size() and time>=CUTS[idx+1]:idx+=1
 if idx==15:
  g.finish()
  return
 var u = (time-CUTS[idx])/float(CUTS[idx+1]-CUTS[idx])
 if idx!=scene:
  scene = idx
  set_shot()
 g.hud.queue_redraw()
 if idx in [1,6,10,14]:
  g.mixer.mix(dt,0,Vector3.ZERO,false)
  return
 if idx==4:
  g.examined.rotation.y = .3+sin(u*TAU)*.6
  return
 if idx==9:
  if u>.28 and g.code=="":g.add_digit(3)
  if u>.63 and g.code=="3":g.add_digit(8)
  return
 g.walk(dt,Vector2.ZERO,false)
 match idx:
  0:pose(Vector3(-.84+u*.88,1.58,10.4-3*u),Vector3(0,2.52,-8))
  2:pose(Vector3(-.24,1.62,8-u*6),Vector3(-1+1.5*u,1.6,-7.3))
  3:pose(Vector3(-1.07-3.68*u,1.62,3.56),Vector3(-6.34,1.32,3.5))
  5:pose(Vector3(-.43,1.64,-5.7-3.02*u),Vector3(0,4.6-u*3.48,-10.65))
  7:
   var x=4.05+u*8.3
   if x>8.2:
    x-=g.SPAN
    if g.zone==0:
     g.enter(1,Vector2(x,10))
     g.ai.grace=12
   pose(Vector3(x,1.56,10),Vector3(x+4,1.57,10-1.6*u*u))
  8:pose(Vector3(1.48+u*3.03,1.51,4.4),Vector3(6.34,1.18,4.5))
  11:pose(Vector3(0,1.62,9.7-4.1*u),Vector3(-3.1+3.1*u,2.21,-.5))
  12:pose(Vector3(1.2+.65*u,1.22,5.25+.58*u),Vector3(4.1,1.23,5.65))
  13:pose(Vector3(0,1.45,3.1+u*4.7),Vector3(0,1.39,-3))
 g.distortion()
 if idx in [2,3,5,7,8,11,13]:
  g.aim()
  g.hud.visible = idx in [2,3,5,8]
  g.elapsed = 20
  if time-dt<floor(time*2)*.5:
   g.mixer.play("wool" if abs(g.pos.x)<1.55 else ("tile" if g.zone==1 else "wood"),-12,null,.91+u*.2)

func pose(p,focus):
 g.cam.position = p
 g.cam.look_at(focus)
 g.pos = Vector2(p.x,p.z)
 g.yaw = g.cam.rotation.y
 g.pitch = g.cam.rotation.x

func set_shot():
 g.hud.visible = true
 g.sub_time = 0
 g.prompt = ""
 g.mode = "walk"
 g.examined.visible = false
 g.elapsed = 20
 g.get_viewport().disable_3d = scene in [1,6,10,14]
 g.fx.material.set_shader_parameter("tear",Vector3.ZERO)
 match scene:
  0:
   g.start(0)
   g.lit = false
   g.hud.visible = false
  1,6,10,14:
   g.mode = "card"
   g.mixer.play("bell" if scene==14 else "creak",-8,null,.82)
   if scene==6:g.mixer.play("voice0")
   if scene==14:g.mixer.quiet = true
  2:
   g.lit = true
   g.mixer.play("tick")
  4:
   g.target = 0
   g.interact()
  5:
   g.ai.active = false
   g.room.entity.visible = false
  7:
   g.solve(0)
   g.pos=Vector2(4.05,10)
   g.lit=false
   g.mixer.play("creak")
   g.ai.grace = 12
   g.hud.visible = false
  8:
   g.lit=true
   g.mixer.play("creak",-9,g.room.points[1])
  9:
   g.mode = "code"
   g.code = ""
   g.mixer.play("tick")
  11:
   g.start(2)
   g.ai.grace = 10
   g.lit = false
  12:
   g.lit = true
   g.hud.visible = false
   g.mixer.play("knock")
  13:
   g.ai.pos = Vector2(0,-4.62)
   g.ai.face = Vector2.DOWN
   g.ai.grace = 0
   g.pos = Vector2(0,3.1)
   g.ai.change(g.White.CHASE,g.pos)
   g.mixer.play("erase",-10)

# Sample once per rendered frame in wall time, independently of physics catch-up.
func bench():
 frames += 1
 if frames==1:
  g.start(zone)
  g.ai.active = true
  g.room.entity.visible = true
  g.ai.grace = 100
 if frames==11:
  first = Time.get_ticks_usec()
  last = first
 if frames>11:
  var now = Time.get_ticks_usec()
  samples.append((now-last)/1000.0)
  last = now
 g.walk(1.0/60,Vector2.ZERO,false)
 var t = (frames-1)/50.0
 pose(Vector3(0,1.6,10.3-7*t),Vector3(3*sin(t*TAU),1.81,-7))
 if frames==51:
  samples.sort()
  print("BENCH ",g.data.title," ",g.get_viewport().size," | fps %.2f | median %.2f ms | p95 %.2f ms | calls "%[40000000.0/(last-first),samples[19],samples[37]],Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
  zone += 1
  samples.clear()
  frames = 0
  if zone==3:g.finish()
