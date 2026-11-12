extends RefCounted
const L=preload("res://scripts/localization.gd")
const LINES={
 "witch_composure":"Everything is going to plan... mostly.",
 "witch_combo_ten":"Who taught you that?!",
 "Tap a tube, then its destination":"Only matching kittens can share my tubes.",
 "Sort every kitten to break the witch's spell":"These noisy kittens are staying with me!",
 "A gentle round. Plan your next rescue.":"A quiet round? Don't get too comfortable.",
 "Bring four matching kittens together. Their chorus breaks the spell!":"Four matching kittens break my spell... don't get ideas!",
 "Hear that? Their chorus cracked the spell!":"That chorus... it's breaking my spell!",
 "The spell is weaker! Keep sorting.":"No! Another crack in my spell!",
 "Purrfect! All kittens are home.":"No! My spell... my kittens!",
 "The spell is broken! Run, kittens!":"No! My spell... my kittens!",
 "Out of moves. Try again or rewind.":"See? I told you my spell worked!",
 "This tube is full.":"You can't squeeze another kitten in there!",
 "Drop on an empty or matching tube":"Only matching kittens can share my tubes.",
 "Match the top cat, or choose an empty tube":"Only matching kittens can share my tubes.",
 "One small step back.":"Hey! I liked that mistake!",
 "Video reward: an extra tube!":"An extra tube? That's cheating!",
 "Follow the highlighted tubes first.":"Fine. Watch those glowing tubes.",
 "Finding a little help…":"Fine. Only because I won't stay here all night!",
 "Try Undo or Reset to find a fresh path.":"Stuck? Rewind or face my spell again!",
 "Video unavailable. Please try again later.":"The video failed. Try again, if you dare!",
 "Video unavailable. Your game is unchanged.":"The video failed. Try again, if you dare!",
 "Video closed before the reward.":"You closed the video! No extra trick for you.",
 "The witch is aiming! Move this tube to stop her.":"I'm aiming at this tube. Dare to move it?",
 "Two moves break the seal.":"My seal lasts two moves. Use another tube!",
 "You stopped her spell!":"You interrupted my spell? How dare you!",
 "The spell faded. Keep sorting!":"My seal faded... this isn't over!",
 "The witch has another trick!":"Time for my little switching trick!",
 "The witch swapped two kittens!  +3 moves":"Switched! I'll give you three moves to recover."
}
var source_seen:=""
var current:=""
var priority:=0
var remaining:=0.0
var age:=0.0
var recent:Dictionary={}
var next_small_line:=0.0
var rendered_locale:=""
func reset()->void:
 source_seen="";current="";priority=0;remaining=0;age=0;recent.clear();next_small_line=0;rendered_locale=""
func resolve(source:String,g)->Dictionary:
 if source=="Coming soon!":return {"line":source,"priority":4,"duration":2.0}
 if source=="Lovely! Keep the kittens together." or source.begins_with("Drag "):return {}
 var line=String(LINES.get(source,""));var p=1
 if source=="The spell is weaker! Keep sorting.":line=["No! Another crack in my spell!","Not another one! Leave my spell alone!","Stop that! Those kittens are mine!","At least meow quietly on your way out!"][(g.moves+g.level_index)%4]
 if source.begins_with("New friend:"):line="Another noisy kitten to keep in line!"
 if source.begins_with("Need "):
  line="You need %d coins for that little trick." % int(source.get_slice(" ",1));p=3
 if source.begins_with("Tube "):
  var regex=RegEx.new();regex.compile("[0-9]+")
  var values=regex.search_all(source)
  if values.size()==2:line="Fine! Tube %d to tube %d. Happy now?" % [int(values[0].get_string()),int(values[1].get_string())];p=3
 if source==g.witch_reply and not source.is_empty():line=source;p=1
 if source.contains("matching") or source.contains("tube is full") or source.begins_with("Drop on"):p=2
 if source in ["Two moves break the seal.","The witch is aiming! Move this tube to stop her.","Follow the highlighted tubes first.","Finding a little help…"]:p=3
 if source.contains("Video") or source.begins_with("The witch swapped"):p=3
 if g.won:line="No! My spell... my kittens!";p=4
 elif g.lost:line="See? I told you my spell worked!";p=4
 elif g.clock<g.tutorial_until:line="That chorus... it's breaking my spell!";p=2
 if line.is_empty():return {}
 return {"line":line,"priority":p,"duration":3.8 if p==3 or line.length()>58 else 2.8}
func offer(source:String,g)->void:
 if source==source_seen:return
 source_seen=source
 var data=resolve(source,g)
 if data.is_empty():return
 var line=String(data.line);var p=int(data.priority)
 if is_instance_valid(g.combo_fx) and g.combo_fx.active() and p<3:return
 if remaining>0 and p<priority:return
 if g.clock-float(recent.get(line,-100))<7:return
 if p==1 and g.clock<next_small_line:return
 current=line;priority=p;remaining=float(data.duration);age=0;recent[line]=g.clock
 if p==1:next_small_line=g.clock+5
func apply(g)->void:
 var text=L.t(current) if remaining>0 else ""
 if text==g.status.text and rendered_locale==L.locale:return
 rendered_locale=L.locale;L.style(g.status);g.status.text=text
 var font=g.status.get_theme_font("font");var font_size=18
 while font_size>14 and font.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_CENTER,g.status.size.x,font_size).y>g.status.size.y:font_size-=1
 g.status.add_theme_font_size_override("font_size",font_size)
func tick(delta:float,g)->void:
 var combo=is_instance_valid(g.combo_fx) and g.combo_fx.active()
 var blocked=g.entering or combo or not g.audio.suspension_reasons.is_empty()
 if combo and priority<=1:remaining=0
 if not blocked:
  remaining=maxf(0,remaining-delta);age+=delta
 apply(g)
 var alpha=0.0 if blocked or remaining<=0 else smoothstep(0,.20,age)*smoothstep(0,.35,remaining)
 g.game_ui.get_node("WitchSpeech").modulate.a=alpha;g.status.modulate.a=alpha
