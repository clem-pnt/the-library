extends SceneTree
# Launch via tests/quality.sh only. It isolates the real preference files.
func _initialize():
 run.call_deferred()

func run():
 if OS.get_environment("SORNE_QA_HOME")=="" or OS.get_environment("SORNE_QA_HOME")!=OS.get_environment("XDG_DATA_HOME"):
  quit(1)
  return
 var expected=OS.get_cmdline_user_args()[0]
 var actual=RenderingServer.get_current_rendering_method()
 if actual!=expected:
  push_error("Expected %s, got %s"%[expected,actual])
  quit(1)
  return
 var g=load("res://hall.tscn").instantiate()
 root.add_child(g)
 await process_frame
 if g.mode=="calibrate":g.confirm()
 if "--toggle" in OS.get_cmdline_user_args():
  g.previous="title"
  g.show_mode("options",g.OPT.find("high"))
  g.adjust(1)
  g.back()
 print("PASS renderer after launch: ",actual)
 g.finish()
