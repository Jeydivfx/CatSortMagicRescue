extends SceneTree
const L=preload("res://scripts/localization.gd")
const P=preload("res://scripts/witch_pose_v2.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
 var g=load("res://main.tscn").instantiate();root.add_child(g);g.persistence_enabled=false;g.audio.set_enabled(false);g.audio.set_music_enabled(false);g.start_game(2);g.cancel_witch_entry()
 var witch=g.wizard;witch.set_process(false);witch.reaction="";witch.near_win=false
 var occurrences=[0];witch.composure_started.connect(func():occurrences[0]+=1)
 witch.set_near_win(true);witch._process(.01);assert(witch.reaction=="composure" and occurrences[0]==1)
 for i in range(150):witch._process(1.0/60)
 witch.set_near_win(false);witch.set_near_win(true);witch._process(.1);assert(occurrences[0]==1)
 witch.reset();witch.idle_sleeping=true;witch.sleeping=true;witch.note_move()
 assert(witch.reaction=="wake" and not witch.idle_sleeping and not witch.sleeping)
 g.witch_tap_until=-10;g.provoke_witch();assert(g.message=="I wasn't asleep! I was casting with my eyes closed!")
 assert(witch.reaction=="wake" and witch.spells.is_empty())
 var tilt=0.0
 for i in range(198):
  var pose=P.sample("wake_fumble",i/120.0);tilt=maxf(tilt,absf(pose.hat_tilt));assert(pose.body_y==0)
 assert(tilt>.10 and absf(P.sample("wake_fumble",1.65).hat_tilt)<.001)
 for code in L.CODES:
  g.change_language(code);g.won=false;g.lost=false;g.tutorial_until=-1
  for line in ["Everything is going to plan... mostly.","I wasn't asleep! I was casting with my eyes closed!","Hey! I liked that mistake!","Fine. Only because I won't stay here all night!","Who taught you that?!","At least meow quietly on your way out!","See? I told you my spell worked!"]:
   assert(L.strings.has(line) and L.strings[line].has(code))
   g.witch_dialogue.reset();g.witch_dialogue.current=line;g.witch_dialogue.remaining=3;g.witch_dialogue.apply(g)
   assert(g.status.text==L.t(line))
   var font=g.status.get_theme_font("font");assert(font.get_multiline_string_size(g.status.text,HORIZONTAL_ALIGNMENT_CENTER,g.status.size.x,g.status.get_theme_font_size("font_size")).y<=g.status.size.y+1)
 g.change_language("en");g.start_game(2);g.cancel_witch_entry();g.set_process(false)
 g.combo_fx.advance(8,{"tier":10,"bonus":5,"units":8});await create_timer(.25).timeout
 assert(g.pending_witch_joke=="witch_combo_ten")
 g.combo_fx.clear();g._process(.01);assert(g.pending_witch_joke=="" and g.message=="witch_combo_ten")
 g.free();await process_frame;print("PASS once-per-round composure, waking through input path, hat reset/no root bounce, 9-language quips and deferred x10 joke; no new misfire magic");quit()
