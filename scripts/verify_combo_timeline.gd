extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
 var g=load("res://main.tscn").instantiate();root.add_child(g);g.persistence_enabled=false;g.audio.set_enabled(true);g.audio.set_music_enabled(false)
 g.start_game(2);g.cancel_witch_entry();g.hud.reset_progress(0,3)
 var fx=g.combo_fx;var events:Array=[];g.audio.cue_played.connect(func(name):events.append(name))
 fx.advance(10,{"tier":3,"bonus":2,"units":10},true)
 fx.advance(20,{"tier":5,"bonus":3,"units":20})
 fx.advance(30,{"tier":10,"bonus":5,"units":30})
 assert(fx.latest_units==30 and fx.presented_units==0)
 await create_timer(.4).timeout
 assert(events.count("combo_3")==1 and events.count("star_fill_1")==0)
 g.show_menu("pause");await process_frame;var age=fx.age
 await create_timer(.3).timeout;assert(not fx.visible and absf(fx.age-age)<.001)
 g.resume_game()
 await create_timer(5.3).timeout
 assert(not fx.active() and fx.presented_units==30)
 for tier in [3,5,10]:assert(events.count("combo_%d" % tier)==1)
 for star in [1,2,3]:assert(events.count("star_fill_%d" % star)==1)
 assert(events.find("star_fill_1")>events.find("combo_3"))
 assert(events.find("star_fill_2")>events.find("combo_5"))
 assert(events.find("star_fill_3")>events.find("combo_10"))
 assert(events.count("combo_meow")==1)
 var before=events.size();g.audio.set_enabled(false);g.reduced_motion=true
 fx.advance(30,{"tier":10,"bonus":0,"units":30});await create_timer(.6).timeout
 assert(not fx.reward.visible and fx.art.position==Vector2.ZERO)
 for extent in [Vector2i(360,640),Vector2i(540,1200),Vector2i(840,840)]:
  root.size=extent;await process_frame;fx.layout_effect()
  var safe=g.content_rect();var middle=fx.position+Vector2(270,110)*fx.scale
  assert(safe.has_point(middle) and fx.scale.x>0)
 await create_timer(1.6).timeout;assert(events.size()==before and fx.particles.size()==35)
 g.free();await process_frame;print("PASS queued tier/star ordering, no duplicate cues, Pause/resume, reduced motion, zero bonus, mute and responsive centers");quit()
