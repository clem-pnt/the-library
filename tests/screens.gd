extends SceneTree
# Run with the project as --path and -- --check-ui. QA uses a separate settings prefix.
func _initialize():
 capture.call_deferred()

func capture():
 var g = load("res://hall.tscn").instantiate()
 root.add_child(g)
 var i = 0
 for key in ["calibrate","title","intro","pause","options","keys","dossier","read","read","read","read","read","read","reveal","end","end","credits","walk"]:
  if key=="pause":
   g.start(0)
   g.inventory = [0,1,2,3,4,5]
  if key=="read":
   g.file_zone = int((i-7)/2.0)
   g.page = (i-7)%2
  if i==15:g.ending = 1
  g.show_mode(key)
  await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_jpg("/tmp/sorne-%02d.jpg"%i,.95)
  i += 1
 g.finish()
