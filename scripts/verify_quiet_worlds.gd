extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
 root.size=Vector2i(540,900)
 var g=load("res://main.tscn").instantiate();root.add_child(g);g.persistence_enabled=false;g.audio.set_enabled(false);g.audio.set_music_enabled(false)
 for world in [0,3,4,5]:
  g.environment_override=world;g.start_game(92);g.cancel_witch_entry();g.environment_blend=1
  await create_timer(.3).timeout
  assert(g.backdrop.resource_path==g.EnvironmentCatalog.WORLDS[world].file and g.backdrop.get_width()>900)
  g.combo_fx.advance(10,{"tier":3,"bonus":2,"units":10});g.combo_fx.set_process(false);g.combo_fx.begin_next();g.combo_fx.age=.65;g.combo_fx.layout_effect();g.combo_fx.art.queue_redraw()
  await process_frame;RenderingServer.force_draw();root.get_texture().get_image().save_png("res://video_work/quiet_world_"+str(world)+".png")
  g.combo_fx.clear()
 g.free();print("PASS four simplified world textures loaded in real gameplay with reference-style combo");quit()
