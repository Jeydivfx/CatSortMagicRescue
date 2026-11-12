extends Control
const L=preload("res://scripts/localization.gd")
signal tier_started(tier:int)
signal progress_presented
var game
var presented_units:=0
var latest_units:=0
var jobs:Array=[]
var current:Dictionary={}
var age:=0.0
const DURATION := 0.8
const STAR_ARRIVAL := 0.64
var duration := DURATION
var landed:=false
var meowed:=false
var first:Label
var multiplier:Label
var reward:Label
var art:Control
var particles:Array=[]
var aura:GradientTexture2D
var rounded_font:FontVariation
var text_glows:Array=[]
func _ready()->void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE;z_index=18
 rounded_font=FontVariation.new();rounded_font.base_font=load("res://assets/fonts/Fredoka.ttf");rounded_font.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):700.0}
 art=Control.new();art.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(art);art.draw.connect(draw_art)
 for layer in range(3):
  var pair:Array=[]
  for part in range(2):
   var glow=caption(68,Color(1,1,1,0));glow.add_theme_color_override("font_shadow_color",Color(0,0,0,0))
   var edge=Color(1,.76,.32,[.09,.14,.20][layer])
   if part==0:
    edge=[Color(.66,.29,1,.12),Color(.73,.39,1,.22),Color("dba4ff")][layer]
   glow.add_theme_color_override("font_outline_color",edge)
   glow.add_theme_constant_override("outline_size",([42,28,18] if part==0 else [44,32,23])[layer]);pair.append(glow)
  text_glows.append(pair)
 first=caption(76,Color("ffd45b"));multiplier=caption(138,Color("ffd258"));reward=caption(29,Color("ffdf76"))
 var material=ShaderMaterial.new();material.shader=load("res://scripts/combo_gold_text.gdshader");material.set_shader_parameter("violet_title",true);first.material=material
 var gold=ShaderMaterial.new();gold.shader=load("res://scripts/combo_gold_text.gdshader");multiplier.material=gold
 first.add_theme_constant_override("outline_size",14);multiplier.add_theme_constant_override("outline_size",16)
 for label in [first,multiplier]:
  label.add_theme_color_override("font_outline_color",Color("291337"));label.add_theme_constant_override("shadow_offset_y",7);label.add_theme_constant_override("shadow_outline_size",5)
 var gradient=Gradient.new();gradient.offsets=PackedFloat32Array([0,.4,1]);gradient.colors=PackedColorArray([Color(1,1,1,.23),Color(1,1,1,.07),Color(1,1,1,0)])
 aura=GradientTexture2D.new();aura.gradient=gradient;aura.width=96;aura.height=96;aura.fill=GradientTexture2D.FILL_RADIAL;aura.fill_from=Vector2(.5,.5);aura.fill_to=Vector2(1,.5)
 for i in range(35):particles.append({"angle":i*2.399963,"size":3+(i%4),"phase":float(i%7)/7})
 hide()
func caption(font_size:int,color:Color)->Label:
 var label=Label.new();L.style(label);label.mouse_filter=Control.MOUSE_FILTER_IGNORE;label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 label.add_theme_font_size_override("font_size",font_size);label.add_theme_color_override("font_color",color);label.add_theme_color_override("font_outline_color",Color("261337"));label.add_theme_constant_override("outline_size",3);label.add_theme_color_override("font_shadow_color",Color("301346"));label.add_theme_constant_override("shadow_offset_y",3)
 add_child(label);return label
func advance(units:int,event:Dictionary={},_tube_complete:bool=false)->void:
 latest_units=clampi(units,0,30)
 if int(event.get("tier",0))>0:
  var job=event.duplicate();job["units"]=units;jobs.append(job)
 elif current.is_empty() and jobs.is_empty():presented_units=latest_units;progress_presented.emit()
func active()->bool:return not current.is_empty() or not jobs.is_empty()
func begin_next()->void:
 current=jobs.pop_front();age=0;landed=false;meowed=false
 for label in [first,multiplier,reward]:
  L.style(label)
  if L.locale not in ["fa","ar"]:label.add_theme_font_override("font",rounded_font)
 var tier=int(current.tier)
 current["cue"]="combo_3" if tier<=4 else ("combo_5" if tier<=7 else "combo_10")
 tier_started.emit(tier)
 first.text=L.t("AMAZING" if tier<=4 else ("SUPER" if tier<=7 else "PURRFECT"));first.text+="!"
 multiplier.text=L.digits("×%d" % tier);reward.text=L.digits("+%d ★" % int(current.bonus));reward.visible=int(current.bonus)>0
 show();modulate.a=0
func clear()->void:
 if not active() and not visible:return
 jobs.clear();current.clear();hide();presented_units=latest_units;progress_presented.emit()
 for cue in ["combo_3","combo_5","combo_10","combo_meow"]:game.audio.stop_cue(cue)
func _process(delta:float)->void:
 if not is_instance_valid(game):return
 if game.screen=="pause":hide();return
 if not game.audio.suspension_reasons.is_empty():return
 if game.screen!="game" or game.lost:clear();return
 if current.is_empty():
  if jobs.is_empty():return
  begin_next()
 if not visible:show()
 if age==0:
  game.audio.play(current.cue)
 age+=delta
 if int(current.tier)==10 and age>=.42 and not meowed:
  meowed=true
  game.audio.play("combo_meow")
 if not landed and age>=STAR_ARRIVAL:
  landed=true;presented_units=maxi(presented_units,int(current.units));progress_presented.emit();game.hud.bonus_pulse=0
 if age>=duration:
  current.clear();hide()
  if jobs.is_empty():presented_units=latest_units;progress_presented.emit()
  return
 layout_effect();art.queue_redraw()
func layout_effect()->void:
 var safe:Rect2=game.content_rect()
 # The speech lane sits below the board and ends above the footer.
 var lane=Rect2(206, game.wizard_home_y()+3, safe.end.x-228, game.footer_y()-game.wizard_home_y()-13)
 var factor=minf(lane.size.x/540.0,lane.size.y/292.0)
 var zoom=1.0 if game.reduced_motion else lerpf(.90,1.0,smoothstep(0,.15,age))
 scale=Vector2.ONE*factor*zoom
 position=lane.get_center()-Vector2(270,146)*scale
 modulate.a=smoothstep(0,.10,age)*(1-smoothstep(.58,DURATION,age))
 var font_size=76
 while first.get_theme_font("font").get_string_size(first.text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>440 and font_size>22:
  font_size-=1
 first.add_theme_font_size_override("font_size",font_size)
 var title_pop=smoothstep(.02,.14,age)
 var number_pop=smoothstep(.10,.24,age)
 var rebound=sin(PI*smoothstep(.13,.34,age)) if not game.reduced_motion else 0.0
 first.position=Vector2(40,24+14*(1-title_pop));first.size=Vector2(460,103)
 first.pivot_offset=Vector2(230,51);first.rotation=lerpf(-.14,-.055,title_pop)
 first.scale=Vector2.ONE*(lerpf(.78,1,title_pop)+.08*rebound) if not game.reduced_motion else Vector2.ONE
 first.modulate.a=title_pop
 multiplier.position=Vector2(75,99+10*(1-number_pop));multiplier.size=Vector2(390,133)
 multiplier.pivot_offset=Vector2(195,66)
 multiplier.scale=Vector2.ONE*(lerpf(.62,1,number_pop)+.13*rebound) if not game.reduced_motion else Vector2.ONE
 multiplier.modulate.a=number_pop
 first.material.set_shader_parameter("sweep",lerpf(-100,600,smoothstep(.12,.53,age)))
 multiplier.material.set_shader_parameter("sweep",lerpf(-100,550,smoothstep(.20,.60,age)))
 reward.position=Vector2(180,223);reward.size=Vector2(180,38)
 reward.modulate.a=smoothstep(.12,.26,age)
 # Fixed, layered halos follow the glyphs without bloom or a flashing pulse.
 for pair in text_glows:
  for index in range(2):
   var source=first if index==0 else multiplier
   var glow:Label=pair[index]
   glow.text=source.text;glow.position=source.position;glow.size=source.size
   glow.pivot_offset=source.pivot_offset;glow.rotation=source.rotation;glow.scale=source.scale;glow.modulate=source.modulate
   glow.add_theme_font_override("font",source.get_theme_font("font"))
   glow.add_theme_font_size_override("font_size",source.get_theme_font_size("font_size"))
   glow.text_direction=source.text_direction
 art.position=Vector2.ZERO
func star(point:Vector2,radius:float,color:Color,rotation_offset:float)->void:
 var points=PackedVector2Array()
 for i in range(8):points.append(point+Vector2.from_angle(-PI/2+i*TAU/8+rotation_offset)*radius*(1 if i%2==0 else .25))
 art.draw_colored_polygon(points,color)
func gold_line(points:PackedVector2Array, strength:float)->void:
 art.draw_polyline(points,Color(1,.53,.08,.20*strength),15,true)
 art.draw_polyline(points,Color(1,.66,.15,.42*strength),7,true)
 art.draw_polyline(points,Color(1,.89,.48,strength),2.5,true)

func paw_mark(center:Vector2, radius:float, strength:float)->void:
 art.draw_texture_rect(aura,Rect2(center-Vector2.ONE*radius*2,Vector2.ONE*radius*4),false,Color(1,.54,.10,strength))
 var color=Color(1,.77,.25,strength)
 art.draw_circle(center+Vector2(0,radius*.20),radius*.55,color,true,-1,true)
 for toe in [Vector2(-.62,-.30),Vector2(-.23,-.72),Vector2(.24,-.72),Vector2(.63,-.30)]:
  art.draw_circle(center+toe*radius,radius*.23,Color(1,.87,.43,strength),true,-1,true)

func flash(point:Vector2, radius:float, strength:float, rotation_offset:float=0.0)->void:
 art.draw_texture_rect(aura,Rect2(point-Vector2.ONE*radius*2.5,Vector2.ONE*radius*5),false,Color(1,.62,.14,strength))
 star(point,radius,Color(1,.72,.22,.85*strength),rotation_offset)
 star(point,radius*.58,Color(1,.97,.78,strength),rotation_offset)

func draw_art()->void:
 if current.is_empty():return
 var energy=smoothstep(0,.12,age)*(1-smoothstep(.53,DURATION,age))
 var burst=smoothstep(.10,.26,age)
 art.draw_texture_rect(aura,Rect2(0,-9,540,286),false,Color(1,.48,.08,energy))
 if not game.reduced_motion:
  # A spark arrives from the witch and sweeps around the number.
  var approach=PackedVector2Array()
  var lead=smoothstep(0,.22,age)
  for i in range(20):
   var t=lead*float(i)/19.0
   approach.append(Vector2(-12,224).bezier_interpolate(Vector2(23,216),Vector2(53,172),Vector2(86,210),t))
  gold_line(approach,energy*(1-smoothstep(.34,.60,age)))
  var orbit=PackedVector2Array()
  var spin=smoothstep(.08,.49,age)
  for i in range(49):
   var angle=PI-TAU*.86*spin*float(i)/48.0
   orbit.append(Vector2(271,188)+Vector2(cos(angle)*186,sin(angle)*45).rotated(-.12))
  gold_line(orbit,energy*.92)
  flash(orbit[-1],11+7*burst,energy,spin*PI)
  # The short trails shoot out, taper, and turn into pinpricks.
  for i in range(19):
   var particle=particles[i]
   var travel=smoothstep(.10+particle.phase*.11,.53,age)
   var direction=Vector2.from_angle(particle.angle)
   var point=Vector2(270,133)+direction*Vector2(lerpf(118,244,travel),lerpf(46,119,travel))
   var twinkle=.40+.60*pow(absf(sin(age*22+particle.phase*TAU)),3)
   var strength=energy*travel*twinkle
   if i%3==0:
    var tail=point-direction*(12+34*(1-travel))
    gold_line(PackedVector2Array([tail,point]),strength*.72)
   var pop=smoothstep(0,.28,travel)*(1-smoothstep(.68,1,travel)*.68)
   var radius=(6+particle.size)*lerpf(.2,1.6,pop)
   flash(point,radius,strength,travel*PI*(1 if i%2==0 else -1))
  var paw_alpha=smoothstep(.12,.24,age)*energy
  paw_mark(Vector2(49,166-24*burst),14+4*burst,paw_alpha)
  paw_mark(Vector2(491,184-23*burst),13+4*burst,paw_alpha)
 else:
  flash(Vector2(52,147),11,energy)
  flash(Vector2(490,156),11,energy)
