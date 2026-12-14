extends Node
var room_bus
var layers = {}
var clips = {}
var ear
var quiet = false
var speech
var reverb

func _ready():
 room_bus = AudioServer.bus_count
 AudioServer.add_bus()
 AudioServer.set_bus_name(room_bus,"Stacks")
 reverb = AudioEffectReverb.new()
 reverb.wet = .23
 AudioServer.add_bus_effect(room_bus,reverb)
 AudioServer.add_bus_effect(0,AudioEffectLimiter.new())
 for key in ["swell","pulse","wind"]:
  var n = AudioStreamPlayer3D.new() if key=="wind" else AudioStreamPlayer.new()
  add_child(n)
  var track = sample(key)
  track.loop_mode = AudioStreamWAV.LOOP_FORWARD
  track.loop_end = roundi(track.get_length()*track.mix_rate)
  n.stream = track
  n.volume_db = -60
  layers[key] = n
  n.play()
 ear = layers.wind
 ear.unit_size = 3.2
 ear.bus = "Stacks"

func sample(key):
 if not clips.has(key):
  clips[key] = load("res://sound/"+key+".wav")
 return clips[key]

func play(key,db=-6,loc=null,pitch=1.0):
 var n = AudioStreamPlayer.new() if loc==null else AudioStreamPlayer3D.new()
 add_child(n)
 if loc!=null:
  n.global_position = loc
  n.unit_size = 3.5
  n.max_db = 0
  n.bus = "Stacks"
 n.stream = sample(key)
 n.volume_db = db
 n.pitch_scale = pitch
 n.finished.connect(n.queue_free)
 n.play()
 return n

func mix(dt,alert,source,exists):
 ear.global_position = source+Vector3.UP
 for key in layers:
  var target = {"wind":-7 if exists else -75,"swell":-13-alert*6,"pulse":-41+alert*33}[key]
  if quiet:
   target = -68
  layers[key].volume_db = move_toward(layers[key].volume_db,target,dt*32)

func stop_all():
 for source in get_children():
  source.stop()
