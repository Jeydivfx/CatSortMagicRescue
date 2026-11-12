extends SceneTree
const P=preload("res://scripts/witch_pose_v2.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
 var g=load("res://main.tscn").instantiate();root.add_child(g);g.persistence_enabled=false;g.audio.set_enabled(false);g.audio.set_music_enabled(false)
 g.start_game(2);g.cancel_witch_entry();g.set_process(false)
 var w=g.wizard;w.reset();w.set_process(false);w.allow_idle=false
 w.idle_sleeping=true;w.sleeping=true;w.react_to_sort();assert(w.reaction=="sort" and not w.idle_sleeping)
 w.react_to_sort();assert(w.queued_sort and w.sort_reaction_count==1)
 for i in range(180):w._process(1.0/60)
 assert(w.reaction=="sort_grumble" and w.sort_reaction_count==2)
 var impacts=[0];w.staff_impact.connect(func():impacts[0]+=1)
 for i in range(100):w._process(1.0/60)
 assert(impacts[0]==0 and w.reaction=="")
 w.presentation_busy=true;w.react_to_sort();assert(w.queued_sort)
 w.presentation_busy=false;w._process(.01);assert(w.reaction=="sort")
 for i in range(88):
  var pose=P.sample("sort_grumble",i/60.0);assert(pose.body_y==0 and pose.staff_drop==0)
 g.combo_fx.advance(10,{"tier":3,"bonus":2,"units":10});g.combo_fx.set_process(false);g.combo_fx.begin_next();g.combo_fx.age=.5;g.combo_fx.layout_effect();g.combo_fx.modulate.a=1;g.combo_fx.art.queue_redraw()
 assert(g.combo_fx.first.get_theme_constant("outline_size")>=12)
 await process_frame;await process_frame
 if not DisplayServer.get_name()=="headless":root.get_texture().get_image().save_png("res://video_work/combo_plaque_review.png")
 g.free();print("PASS alternating sort reactions, sleeping wake, deferred sort, no grumble projectile, fixed pose and readable plaque");quit()
