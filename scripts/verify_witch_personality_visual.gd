extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
 root.size=Vector2i(720,440)
 for state in ["wake_fumble","composure"]:
  var nodes:Array=[]
  for i in range(3):
   var a=load("res://scripts/witch_animator_v2.gd").new();root.add_child(a);a.configure();a.nominal_height=280;a.foot=Vector2(110+i*240,350);nodes.append(a)
   var end=[.18,.72,1.50][i]
   for f in range(int(end*120)+1):a.clock=f/120.0;a.sample(state,f/120.0)
  await process_frame;RenderingServer.force_draw();root.get_texture().get_image().save_png("res://video_work/witch_"+state+"_poses.png")
  for a in nodes:a.free()
 print("PASS rendered new personality poses");quit()
