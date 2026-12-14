extends SceneTree
# Bake geometry once per room. Static objects are lit again by the live light set.
func _initialize():
 run.call_deferred()

func run():
 var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/rooms.json"))
 for i in 3:
  var hall=load("res://scripts/room.gd").new()
  root.add_child(hall)
  hall.build(data[i],i,[1] if i==0 else ([-1,1] if i==1 else [-1]))
  var probe=VoxelGI.new()
  hall.add_child(probe)
  probe.position=Vector3(0,3.55,0)
  probe.size=Vector3(21,10,26)
  probe.subdiv=VoxelGI.SUBDIV_64
  for mesh in hall.get_children():
   if mesh is MeshInstance3D and mesh.visibility_range_end==0:
    mesh.gi_mode=GeometryInstance3D.GI_MODE_STATIC
  probe.bake(hall,false)
  if not probe.data or probe.data.get_data_cells().is_empty():
   quit(1)
   return
  probe.data.use_two_bounces=true
  probe.data.energy=1.2
  print("Baked ",i," ",probe.data.get_data_cells().size())
  var err=ResourceSaver.save(probe.data,"res://art/irradiance%d.res"%i,ResourceSaver.FLAG_COMPRESS)
  if err!=OK:
   quit(1)
   return
  hall.free()
 quit()
