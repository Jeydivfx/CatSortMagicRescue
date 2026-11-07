extends SceneTree
const Dialogue=preload("res://scripts/witch_dialogue.gd")
const L=preload("res://scripts/localization.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
 var g=load("res://main.tscn").instantiate();root.add_child(g);g.persistence_enabled=false;g.audio.set_enabled(false);g.audio.set_music_enabled(false);g.start_game(2);g.cancel_witch_entry()
 L.initialize()
 for code in L.CODES:
  g.change_language(code);g.won=false;g.lost=false;g.tutorial_until=-1;g.witch_reply="";g.clock+=10
  for source in Dialogue.LINES:
   var data=g.witch_dialogue.resolve(source,g)
   assert(not data.is_empty() and L.strings.has(data.line))
   assert(L.strings[data.line].has(code) and not str(L.strings[data.line][code]).is_empty())
   g.witch_dialogue.reset();g.message=source;g.refresh();g.witch_dialogue.tick(.3,g)
   assert(g.status.text==L.t(data.line))
   var font=g.status.get_theme_font("font");var fs=g.status.get_theme_font_size("font_size")
   assert(font.get_multiline_string_size(g.status.text,HORIZONTAL_ALIGNMENT_CENTER,g.status.size.x,fs).y<=g.status.size.y+1)
  for reply in ["You haven't beaten me yet!","Hehe! Can you outsmart my spell?","Those kittens are staying with me!","Let's see how clever you are!"]:
   g.witch_reply=reply;var data=g.witch_dialogue.resolve(reply,g);assert(L.strings.has(data.line) and L.strings[data.line].has(code))
  g.witch_reply=""
  for source in ["Need 25 coins. Complete a new level to earn more!","Tube 2  >  Tube 5","New friend: Persian"]:
   g.witch_dialogue.reset();g.message=source;g.refresh();assert(g.status.text!="" and (code=="en" or g.status.text!=source))
  if code=="fa":assert(g.witch_dialogue.resolve("Tube 2  >  Tube 5",g).line.contains("2"))
 g.change_language("en");g.witch_dialogue.reset();g.message="The spell is weaker! Keep sorting.";g.refresh();g.witch_dialogue.tick(.3,g)
 var old_age=g.witch_dialogue.age;g.refresh();assert(g.witch_dialogue.age==old_age)
 g.witch_dialogue.tick(4,g);assert(g.status.text=="" and g.status.modulate.a==0)
 g.witch_dialogue.reset();g.message="Drag 2 matching kittens together";g.refresh();assert(g.status.text=="")
 g.message="Lovely! Keep the kittens together.";g.refresh();assert(g.status.text=="")
 g.combo_fx.advance(8,{"tier":3,"bonus":2,"units":8});g.message="The spell is weaker! Keep sorting.";g.witch_dialogue.reset();g.refresh();g.witch_dialogue.tick(.1,g);assert(g.status.modulate.a==0)
 g.wizard.presentation_busy=true;g.wizard.reaction="";g.wizard.react_mistake();assert(g.wizard.reaction=="")
 g.wizard.react_to_sort();assert(g.wizard.queued_sort)
 g.wizard.react_combo();assert(g.wizard.reaction=="combo" and g.wizard.reaction_left<1)
 g.combo_fx.clear();g.wizard.presentation_busy=false;g.wizard.reaction="";g.wizard.reaction_cooldown=0;g.wizard.react_mistake();assert(g.wizard.reaction_left<=1.1)
 g.wizard.reaction="";g.wizard.reaction_cooldown=0;g.wizard.react_good_move();assert(g.wizard.reaction_left<=1.0)
 g.wizard.reaction="curse";g.wizard.reaction_age=.5;g.wizard.reaction_left=2.0;g.wizard.presentation_busy=true
 g.wizard.set_process(false);g.wizard._process(.4);assert(g.wizard.reaction_age==.5 and g.wizard.reaction_left==2.0)
 g.wizard.presentation_busy=false;g.wizard._process(.4);assert(g.wizard.reaction_age>.5 and g.wizard.reaction_left<2.0)
 g.wizard.set_process(true);root.size=Vector2i(540,900)
 for code in ["en","fa"]:
  g.change_language(code);g.start_game(2);g.cancel_witch_entry();g.message="Tube 2  >  Tube 5";g.refresh()
  await create_timer(.45).timeout
  RenderingServer.force_draw();root.get_texture().get_image().save_png("res://video_work/witch_dialogue_"+code+".png")
 g.free();await process_frame;print("PASS every witch line in 9 languages, fitted bubbles, short lifetimes, quiet drags, combo priority and quick reactions");quit()
