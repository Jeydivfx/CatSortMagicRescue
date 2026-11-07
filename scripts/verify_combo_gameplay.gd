extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
 var g=load("res://main.tscn").instantiate();root.add_child(g);g.persistence_enabled=false;g.audio.set_enabled(false);g.audio.set_music_enabled(false)
 g.start_game(2);g.cancel_witch_entry();g.wallet.records.erase("2");g.wallet.star_claims.erase("2");var before=g.wallet.coins
 g.tubes=[[0,0,0],[0],[1,1,1],[1],[],[]];g.combo_progress.reset(g.tubes);g.combo_fx.presented_units=0;g.combo_fx.latest_units=0;g.update_actors();g.refresh()
 await g.transfer(1,0,1);await create_timer(.6).timeout
 assert(g.combo_progress.streak==1 and g.combo_progress.units()==10 and g.wallet.coins==before+5)
 g.undo();assert(g.combo_progress.streak==0 and g.combo_progress.units()==10)
 await g.transfer(1,0,1);await create_timer(.3).timeout;assert(g.wallet.coins==before+5)
 await g.transfer(3,2,1);await create_timer(.4).timeout
 assert(g.won and g.combo_progress.units()==20 and g.wallet.coins==before+25)
 assert(g.level_reward.stars==2 and g.level_reward.coins==25 and g.wallet.records["2"].stars==2)
 assert(g.level_reward.score>=20 and g.level_reward.score<=50)
 assert(not is_instance_valid(g.combo_fx))
 g.free();await process_frame;print("PASS real transfers update star progress, Undo resets chain without farming, 15+5/star coins, wallet/rank formula and result stars agree");quit()
