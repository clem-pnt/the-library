extends SceneTree
# Captures de revue : indices dans le décor et portes latérales.
func _initialize():
 capture.call_deferred()

func shot(g,name,zone,p,yaw,pitch,opened=false):
 g.inventory = [0,1,2,3,4,5]
 g.start(zone)
 if opened:g.solve(zone,true)
 g.ai.active = false
 g.room.entity.visible = false
 g.pos = p
 g.yaw = yaw
 g.pitch = pitch
 g.show_mode("walk")
 g.update_cam(0)
 for k in 6:
  await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_jpg("/tmp/rev-"+name+".jpg",.92)

func capture():
 var g = load("res://hall.tscn").instantiate()
 root.add_child(g)
 await process_frame
 await shot(g,"1_plaques",0,Vector2(0,-6.3),-PI/2+.25,-.08)
 await shot(g,"2_porte_fermee",0,Vector2(3.0,9.2),-PI/2+.15,0.0)
 await shot(g,"3_porte_ouverte",0,Vector2(3.0,9.2),-PI/2+.15,0.0,true)
 await shot(g,"4_caisses",1,Vector2(-0.2,9.0),0.12,-.2)
 await shot(g,"5_bobines",2,Vector2(1.2,0.2),PI/2-.5,-.1)
 await shot(g,"6_bobine_prets",0,Vector2(6.3,-8.2),0,-.45)
 await shot(g,"7_bobine_reserve",2,Vector2(2.0,5.65),-PI/2,-.5)
 await shot(g,"8_caisses_proche",1,Vector2(-1.5,7.6),0,-.3)
 g.finish()
