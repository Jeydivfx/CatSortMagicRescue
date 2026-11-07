extends Node
## One quiet vocal at a time. Stale or competing reactions are skipped.
var bank
var voice:AudioStreamPlayer
var clips:Dictionary={}
var previous:Dictionary={}
var last_kind:Dictionary={}
var last_any:=-10000
var pending:=""
var expires:=0
var cue:=""
func _ready()->void:
 voice=AudioStreamPlayer.new();voice.bus="Cat Effects";add_child(voice)
 var angry=load("res://assets/audio/human_witch/angry_user.wav")
 var sigh=load("res://assets/audio/human_witch/sigh_drkvixn91.wav")
 var breath=load("res://assets/audio/human_witch/sigh_monsterthing.wav")
 # Human recordings only: no generated vocals, pitch shifts, or synthetic fallback.
 clips={"angry":[angry,sigh,breath],"nervous":[breath,sigh],"defeat":[angry]}
func stop_all()->void:
 pending=""
 if is_instance_valid(voice):voice.stop()
func update_volume()->void:
 if is_instance_valid(voice):voice.volume_db=float(voice.get_meta("base_db",-15.0))+linear_to_db(maxf(.0001,bank.effects_gain))
func request(kind:String)->void:
 if not clips.has(kind) or not bank.enabled or not bank.suspension_reasons.is_empty():return
 var now=Time.get_ticks_msec()
 if kind!="defeat" and (now-last_any<4500 or now-int(last_kind.get(kind,-10000))<9500):return
 if not pending.is_empty() and pending=="defeat":return
 pending=kind;expires=now+1800
 try_play()
func competing()->bool:
 var game=bank.get_parent()
 if is_instance_valid(game) and game.has_method("content_rect"):
  if game.screen!="game" or game.entering or game.lost:return true
  if is_instance_valid(game.combo_fx) and game.combo_fx.active():return true
  if pending!="defeat" and game.won:return true
 for other in bank.voices:
  if not other.playing:continue
  var name=String(other.get_meta("cue_name",""))
  if name.begins_with("cat") or name.begins_with("combo_") or name.begins_with("star_fill_") or name.begins_with("witch_laugh") or name=="witch_cry":return true
 return false
func try_play()->void:
 if pending.is_empty():return
 if not bank.enabled or not bank.suspension_reasons.is_empty() or Time.get_ticks_msec()>expires:pending="";return
 if competing():return
 var kind=pending
 if voice.playing and kind!="defeat":return
 pending=""
 var count=clips[kind].size()
 var index=randi_range(0,count-1) if not previous.has(kind) else ((int(previous[kind])+randi_range(1,maxi(1,count-1)))%count)
 previous[kind]=index;last_any=Time.get_ticks_msec();last_kind[kind]=last_any
 cue="witch_%s_%d" % [kind,index]
 voice.stream=clips[kind][index];voice.set_meta("cue_name",cue)
 voice.set_meta("base_db",-12.0 if kind=="nervous" else (-12.0 if kind=="angry" else -6.0));update_volume()
 voice.play();bank.cue_played.emit(cue)
func _process(_delta:float)->void:
 var game=bank.get_parent()
 if game.has_method("content_rect") and game.screen!="game":stop_all();return
 try_play()
