extends RefCounted
# Test and recording runs never read or overwrite a visitor's records.
var prefix = "user://"
var options = defaults()
var slot = {}

func defaults():
 return JSON.parse_string(FileAccess.get_file_as_string("res://data/settings.json"))

func _init(test):
 if test: prefix += "qa_"

func read_json(file):
 if not FileAccess.file_exists(prefix+file):return {}
 var obj = JSON.parse_string(FileAccess.get_file_as_string(prefix+file))
 return obj if obj is Dictionary else {}

func write_json(file,value):
 var stream = FileAccess.open(prefix+file+".tmp",FileAccess.WRITE)
 if not stream:return false
 stream.store_string(JSON.stringify(value))
 stream.flush()
 var ok = stream.get_error()==OK
 stream.close()
 return ok and DirAccess.rename_absolute(prefix+file+".tmp",prefix+file)==OK

func load_options():
 var cfg = read_json("preferences.json")
 for key in options:
  if key not in cfg:return false
  if key=="keys":
   if not cfg.keys is Dictionary:return false
   for action in options.keys:
    if not cfg.keys.has(action) or not cfg.keys[action] is float:return false
  elif typeof(options[key])!=typeof(cfg[key]):return false
 options = cfg
 return true

func load_slot():
 var saved = read_json("dossier.json")
 if not saved.get("zone") is float or saved.zone not in [0.0,1.0,2.0]:return false
 if not saved.get("inventory") is Array or not saved.get("opened") is bool:return false
 var seen = []
 for n in saved.inventory:
  if not n is float or n!=floor(n) or n<0 or n>2*saved.zone+1 or int(n) in seen:return false
  seen.append(int(n))
 for n in int(saved.zone)*2+(2 if saved.opened else 0):
  if not seen.has(n):return false
 slot = {"zone":int(saved.zone),"inventory":seen,"opened":saved.opened}
 return true

func save(i,items,opened):
 slot = {"zone":i,"inventory":items.duplicate(),"opened":opened}
 return write_json("dossier.json",slot)
