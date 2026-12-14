extends RefCounted

enum {PATROL, INVESTIGATE, CHASE, SEARCH}
const PATH = [Vector2(0,-7.5),Vector2(-6.7,-1.5),Vector2(-.8,8),Vector2(6.7,3.5),Vector2(0,-2)]
var state = PATROL
var pos = PATH[0]
var face = Vector2.DOWN
var target = PATH[1]
var index = 1
var timer = 0.0
var grace = 4.0
var path = PackedVector2Array()
var plan_time = 0.0
var alert = 0.0
var active = false

func change(mode,where):
 state = mode
 target = where
 plan_time = 0
 timer = 0

func tick(dt,room,player,crouch,lit,noise):
 if not active:
  return false
 grace = maxf(0,grace-dt)
 timer += dt
 plan_time -= dt
 var diff = player-pos
 var dist = diff.length()
 var sight = (9.5 if lit else 6.3)*(.5 if crouch else 1.0)
 var sees = (dist<1.6 or (dist<sight and face.dot(diff.normalized())>-.02)) and room.clear(pos,player)
 if grace<=0 and sees:
  if state!=CHASE:
   change(CHASE,player)
  target = player
  timer = 0
 elif noise>dist and grace<=0 and state!=CHASE:
  change(INVESTIGATE,player)
 elif state==CHASE and timer>1.8:
  change(SEARCH,target)
 if state == SEARCH:
  face = face.rotated(dt*2.15)
  if timer>3.1:
   change(PATROL,PATH[index])
 else:
  if plan_time<=0:
   path = room.route(pos,target)
   plan_time = .36
  var next = target
  if not room.free_at(next,.25,false):next = Vector2(room.nearest(next))*.25
  if not room.clear(pos,target,.301):
   while path.size()>0 and pos.distance_to(path[0])<.17:
    path.remove_at(0)
   if path.size():
    next = path[0]
    for k in range(mini(12,path.size()-1),0,-1):
     if room.clear(pos,path[k],.31):
      next = path[k]
      break
  var speed = [1.18,1.96,2.88,0][state]
  face = pos.direction_to(next)
  var step = pos.move_toward(next,dt*speed)
  if room.free_at(step,.25,false):
   pos = step
  if pos.distance_to(target)<.39 or (not room.free_at(target,.25,false) and pos.distance_to(Vector2(room.nearest(target))*.25)<.29) or (timer>15 and state!=CHASE):
   if state==PATROL:
    index = (index+1)%PATH.size()
    change(PATROL,PATH[index])
   elif state==INVESTIGATE:
    change(SEARCH,pos)
 alert = move_toward(alert,1 if state==CHASE else clampf(1.0-dist/8,0,.7),dt*1.35)
 return grace<=0 and dist<.86 and sees and alert>.42
