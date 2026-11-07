extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
 root.size=Vector2i(540,900)
 var g=load("res://main.tscn").instantiate();root.add_child(g);g.persistence_enabled=false;g.audio.set_enabled(false);g.audio.set_music_enabled(false);g.environment_override=-1
 g.start_game(300);g.cancel_witch_entry();await create_timer(.8).timeout
 assert(g.environment_index==6 and g.backdrop.resource_path=="res://assets/environments/moonlit_witch_garden.png")
 assert(g.EnvironmentCatalog.for_level(300)==6 and g.EnvironmentCatalog.for_level(300,2)==2)
 RenderingServer.force_draw();root.get_texture().get_image().save_png("res://video_work/moonlit_garden_game.png")
 g.best_moves["300"]=8;g.level_reward={"stars":2,"score":30,"coins":25};g.show_win();await create_timer(1.6).timeout
 var v=g.win_ui
 assert(v.result_background.texture==g.backdrop)
 assert(v.result_background.material.shader.resource_path=="res://scripts/result_background.gdshader")
 assert(v.get_node("ResultPanel").position==Vector2(80,130) and v.get_node("ResultPanel").size==Vector2(560,830))
 assert(v.next_button.position==Vector2(369,861) and v.home_button.position==Vector2(107,861))
 assert(v.score_label.text==g.L.digits("30"))
 for extent in [Vector2i(540,900),Vector2i(540,1200),Vector2i(840,840)]:
  root.size=extent;await process_frame;v.layout_result()
  var top=v.get_global_transform()*v.result_background.position
  assert(top.length()<.1)
  assert((v.result_background.size*v.scale-root.get_visible_rect().size).length()<.1)
  RenderingServer.force_draw();root.get_texture().get_image().save_png("res://video_work/result_garden_"+str(extent.x)+"x"+str(extent.y)+".png")
 g.free();await process_frame;print("PASS seventh environment/Chapter 7/manual override, actual stage backdrop with blur/dimming, unchanged results layout and viewport coverage at 3 ratios");quit()
