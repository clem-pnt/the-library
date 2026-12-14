extends SceneTree
# Seven short travelling shots or an optical test at two metres.
var g
func _initialize():
 run.call_deferred()

func pose(zone,p,focus):
 g.enter(zone,Vector2(p.x,p.z))
 g.cam.position=p
 g.cam.look_at(focus)
 g.torch.visible=false
 g.mixer.mix(.15,.16,Vector3.ZERO,false)

func label_at(zone,p,normal,id):
 var eye = p+normal*sqrt(4.0-pow(1.62-p.y,2))
 eye.y=1.62
 pose(zone,eye,p)
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_jpg("/tmp/label-%02d.jpg"%id,.97)

func run():
 g=load("res://hall.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.hud.visible=false
 for h in g.halls:h.entity.visible=false
 if "--labels" in OS.get_cmdline_user_args():
  for i in 24:
   var z=floori(i/8.0)
   var s=1 if i%2 else -1
   await label_at(z,Vector3(s*(2.163 if i in [18,19] else 2.643),2.22,4 if i in [18,19] else g.rooms[z].shelves[(i%8)>>1]),Vector3.LEFT*s,i)
  var j=24
  for p in [Vector2(-1.5,5.75),Vector2(.94,.45),Vector2(-1.5,-4.7),Vector2(6.76,-5.7),Vector2(-6.8,4.4)]:
   await label_at(1,Vector3(p.x,1.45 if p.x<0 else .54,p.y+.574),Vector3.BACK,j)
   j+=1
  for i in 2:
   await label_at(i,Vector3(6.3 if i==0 else -6.3,.54,-10.101),Vector3.BACK,j)
   j+=1
  for s in [-1,1]:
   for z in [5.65,-1.9,-9.6]:
    await label_at(2,Vector3(3.601*s,.54,z),Vector3.LEFT*s,j)
    j+=1
  g.finish()
  return
 for shot in 8:
  if shot in [2,4]:
   g.solve(0 if shot==2 else 1,true)
   g.mixer.play("creak")
  else:g.mixer.play("leaf",-12)
  for n in 6:
   var u=n/5.0
   match shot:
    0,3,5:
     var z=[0,0,0,1,0,2][shot]
     pose(z,Vector3(.34,1.55,9.85-u*3),Vector3(-.2,2.1,-9))
    1:pose(0,Vector3(3.8+u,1.52,9.5),Vector3(8,1.86,10))
    2,4:
     var x=5.1+u*6.2
     var i=0 if shot==2 else 1
     if x>8.2:
      i+=1
      x-=16.4
     pose(i,Vector3(x,1.62,10),Vector3(x+4,1.43,10))
    6:
     pose(2,Vector3(0,1.46,5.5-u),Vector3(0,1.6,2.25))
     g.room.entity.visible=true
     g.room.entity.position=Vector3(0,0,2.25)
     g.room.drift(u)
     g.distortion()
     g.fx.material.set_shader_parameter("threat",.85)
    7:
     g.room.entity.visible=false
     g.distortion()
     g.fx.material.set_shader_parameter("threat",0)
     pose(2,Vector3(1.7+.3*u,1.43,5.65),Vector3(4.1,.98,5.65))
   await process_frame
 g.finish()
