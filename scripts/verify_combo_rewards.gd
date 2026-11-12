extends SceneTree
const Combo=preload("res://scripts/combo_progress.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
 var c=Combo.new();var state:Array=[]
 for i in range(10):state.append([i]);state.append([i])
 c.reset(state);var seen:Array=[]
 for i in range(10):
  var before=state.duplicate(true);state[i*2+1].append(state[i*2].pop_back())
  var e=c.on_move(before,state,i*2,i*2+1);assert(e.kind=="good")
  if e.tier>0:seen.append([e.tier,e.bonus])
  assert(c.units()<=30 and c.bonus_units<=10)
 assert(seen==[[4,2],[7,3],[10,5]] and c.streak==10 and c.units()==19 and c.stars()==1)
 c.undo(state);assert(c.streak==0 and c.claimed.size()==3 and c.bonus_units==10)
 c.reset([[0,0,0],[0],[]]);c.finish(1,3);assert(c.stars()==3 and c.bonus_units==0)
 c.reset([[0,0,0],[0],[]]);c.finish(4,3);assert(c.stars()==2)
 c.reset([[0,0,0],[0],[]]);c.finish(5,3);assert(c.stars()==1)
 c.reset([[0,0,0],[0],[]]);c.bonus_units=10;c.finish(4,3);assert(c.stars()==3)
 var small:Array=[[0],[0],[1],[]];c.reset(small)
 var before=small.duplicate(true);small[1].append(small[0].pop_back());c.on_move(before,small,0,1);assert(c.streak==1)
 before=small.duplicate(true);small[3].append(small[2].pop_back());assert(c.on_move(before,small,2,3).kind=="neutral" and c.streak==1)
 before=small.duplicate(true);small[2].append(small[3].pop_back());assert(c.on_move(before,small,3,2).kind=="bad" and c.streak==0)
 before=small.duplicate(true);small[0].append(small[1].pop_back());assert(c.on_move(before,small,1,0).kind=="bad")
 var g=load("res://main.tscn").instantiate();root.add_child(g);g.persistence_enabled=false;g.audio.set_enabled(true);g.audio.set_music_enabled(false);root.size=Vector2i(540,900)
 g.start_game(2);g.cancel_witch_entry();g.set_process(false)
 var money=g.wallet.coins;var score=g.wallet.total_score
 var cues:Array=[];g.audio.cue_played.connect(func(name):cues.append(name))
 for code in ["en","fa"]:
  g.change_language(code)
  for tier in [4,7,10]:
   var fx=g.combo_fx;fx.clear();fx.advance(0);fx.advance(8,{"tier":tier,"bonus":{4:2,7:3,10:5}[tier],"units":8},true)
   assert(fx.mouse_filter==Control.MOUSE_FILTER_IGNORE)
   await create_timer(.42).timeout
   assert(fx.particles.size()==35 and fx.active() and is_equal_approx(fx.duration, .8))
   RenderingServer.force_draw();root.get_texture().get_image().save_png("res://video_work/combo_"+str(tier)+"_"+code+".png")
   await create_timer(1.4).timeout;assert(not fx.active())
   assert(fx.presented_units==8)
 assert(g.wallet.coins==money and g.wallet.total_score==score)
 assert(cues.count("combo_3")==2 and cues.count("combo_5")==2 and cues.count("combo_10")==2)
 assert(cues.count("combo_meow")==2)
 g.combo_fx.clear();g.combo_fx.advance(30,{"tier":10,"bonus":5,"units":30});await create_timer(.25).timeout
 assert(g.combo_fx.presented_units<30)
 g.show_menu();assert(not g.combo_fx.visible and not g.combo_fx.active())
 g.free();await process_frame;print("PASS combo tiers, neutral/reverse/Undo, bounded star units, pooled nonblocking EN/FA effects, no direct coin/rank change, sounds and cleanup");quit()
