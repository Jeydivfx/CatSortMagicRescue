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
var delay:=0.0
var duration:=1.6
var landed:=false
var meowed:=false
var first:Label
var second:Label
var multiplier:Label
var reward:Label
var art:Control
var particles:Array=[]
var aura:GradientTexture2D
var crown:AtlasTexture
var plaque:StyleBoxFlat
var plaque_highlight:StyleBoxFlat
func _ready()->void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE;z_index=18
 plaque=StyleBoxFlat.new();plaque.bg_color=Color("462064");plaque.bg_color.a=.98
 plaque.border_color=Color("e6be75");plaque.set_border_width_all(2);plaque.set_corner_radius_all(40)
 plaque.shadow_color=Color(0,0,0,.4);plaque.shadow_size=12;plaque.shadow_offset=Vector2(0,7)
 plaque_highlight=StyleBoxFlat.new();plaque_highlight.bg_color=Color(.30,.12,.44,.40);plaque_highlight.set_corner_radius_all(34)
 art=Control.new();art.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(art);art.draw.connect(draw_art)
 first=caption(34,Color("ffe48e"));second=caption(34,Color("dc8df7"));multiplier=caption(76,Color("fff0c5"));reward=caption(33,Color("ffdf76"))
 var material=ShaderMaterial.new();material.shader=load("res://scripts/combo_text_shine.gdshader");first.material=material
 var gradient=Gradient.new();gradient.offsets=PackedFloat32Array([0,.4,1]);gradient.colors=PackedColorArray([Color(1,1,1,.23),Color(1,1,1,.07),Color(1,1,1,0)])
 aura=GradientTexture2D.new();aura.gradient=gradient;aura.width=96;aura.height=96;aura.fill=GradientTexture2D.FILL_RADIAL;aura.fill_from=Vector2(.5,.5);aura.fill_to=Vector2(1,.5)
 crown=AtlasTexture.new();crown.atlas=load("res://assets/branding/ranking_badges_v1.png");crown.region=Rect2(23,61,616,526)
 for i in range(35):particles.append({"angle":i*2.399963,"size":3+(i%4),"phase":float(i%7)/7})
 hide()
func caption(font_size:int,color:Color)->Label:
 var label=Label.new();L.style(label);label.mouse_filter=Control.MOUSE_FILTER_IGNORE;label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 label.add_theme_font_size_override("font_size",font_size);label.add_theme_color_override("font_color",color);label.add_theme_color_override("font_outline_color",Color("261337"));label.add_theme_constant_override("outline_size",3);label.add_theme_color_override("font_shadow_color",Color("301346"));label.add_theme_constant_override("shadow_offset_y",3)
 add_child(label);return label
func advance(units:int,event:Dictionary={},tube_complete:bool=false)->void:
 latest_units=maxi(latest_units,clampi(units,0,30))
 if int(event.get("tier",0))>0:
  var job=event.duplicate();job["units"]=units;job["delay"]=.15 if tube_complete else 0.0;jobs.append(job)
 elif current.is_empty() and jobs.is_empty():presented_units=latest_units;progress_presented.emit()
func active()->bool:return not current.is_empty() or not jobs.is_empty()
func begin_next()->void:
 current=jobs.pop_front();age=0;delay=float(current.delay);landed=false;meowed=false
 var tier=int(current.tier);tier_started.emit(tier);duration=1.6 if tier==3 else (1.8 if tier==5 else 2.1)
 first.text=L.t("AMAZING" if tier==3 else ("SUPER" if tier==5 else "PURRFECT"));second.text=L.t("COMBO!");second.hide()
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
 if delay>0:
  delay-=delta
  if delay>0:return
  game.audio.play("combo_%d" % int(current.tier))
 elif age==0:game.audio.play("combo_%d" % int(current.tier))
 age+=delta
 var tier=int(current.tier);var arrival=1.35 if tier==3 else (1.55 if tier==5 else 1.85)
 if tier==10 and age>=.85 and not meowed:meowed=true;game.audio.play("combo_meow")
 if not landed and age>=arrival:
  landed=true;presented_units=maxi(presented_units,int(current.units));progress_presented.emit();game.hud.bonus_pulse=0
 if age>=duration:
  current.clear();hide()
  if jobs.is_empty():presented_units=latest_units;progress_presented.emit()
  return
 layout_effect();art.queue_redraw()
func layout_effect()->void:
 var safe:Rect2=game.content_rect();var tier=int(current.tier)
 var factor=minf(safe.size.x*.62/360.0,safe.size.y/1050.0)
 var t=age/duration
 var zoom=lerpf(.92,1,smoothstep(0,.32,age)) if not game.reduced_motion else 1.0
 scale=Vector2.ONE*factor*zoom
 position=Vector2(safe.get_center().x,safe.position.y+safe.size.y*.43)-Vector2(270,146)*scale
 modulate.a=smoothstep(0,.20,age)*(1-smoothstep(.84,1,t))
 var font_size=34
 while first.get_theme_font("font").get_string_size(first.text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>294 and font_size>18:font_size-=1
 first.add_theme_font_size_override("font_size",font_size)
 first.position=Vector2(114,48);first.size=Vector2(312,48)
 first.material.set_shader_parameter("sweep",lerpf(-65,390,clampf((age-.32)/.65,0,1)))
 multiplier.position=Vector2(114,98);multiplier.size=Vector2(312,86);multiplier.modulate.a=smoothstep(.12,.32,age)
 reward.position=Vector2(180,193);reward.size=Vector2(180,48)
 var start=.85 if tier==3 else (1.05 if tier==5 else 1.35)
 reward.modulate.a=smoothstep(.28,.48,age)
 var flight=clampf((age-start)/.50,0,1)
 if flight>0 and not game.reduced_motion:
  var target=get_global_transform().affine_inverse()*(game.hud.get_global_transform()*Vector2(363,32))
  var origin=Vector2(270,217);var control=origin.lerp(target,.5)+Vector2(210,30)
  var point=(1-flight)*(1-flight)*origin+2*(1-flight)*flight*control+flight*flight*target
  reward.position=point-Vector2(90,24);reward.scale=Vector2.ONE*lerpf(1,.35,flight)
 else:reward.scale=Vector2.ONE
 reward.modulate.a*=1-smoothstep(.75,1,flight)
 art.position=Vector2.ZERO
func star(point:Vector2,radius:float,color:Color)->void:
 var points=PackedVector2Array()
 for i in range(8):points.append(point+Vector2.from_angle(-PI/2+i*TAU/8)*radius*(1 if i%2==0 else .25))
 art.draw_colored_polygon(points,color)
func draw_art()->void:
 if current.is_empty():return
 var tier=int(current.tier);var t=clampf(age/duration,0,1)
 art.draw_texture_rect(aura,Rect2(48,-16,444,324),false,Color(.8,.42,1,.9))
 art.draw_style_box(plaque,Rect2(90,24,360,244))
 # Layered translucent bands dissolve the plum highlight into the base.
 for band in range(48):
  var y=32.0+band*2.5
  var glow=Color("713995");glow.a=.68*(1-smoothstep(0,1,float(band)/47))
  art.draw_line(Vector2(114,y),Vector2(426,y),glow,2.6,true)
 art.draw_line(Vector2(166,188),Vector2(374,188),Color(.9,.72,.4,.4),1.5,true)
 for x in [111,429]:star(Vector2(x,145),7,Color("edc77d"))
 if tier==10:art.draw_texture_rect(crown,Rect2(246,-14,48,41),false,Color(1,1,1,smoothstep(.15,.4,age)))
 var count=6 if game.reduced_motion else (10 if tier<10 else 16)
 for i in range(count):
  var particle=particles[i]
  var point=Vector2(270,146)+Vector2.from_angle(particle.angle)*Vector2(194,139)*(1+.045*sin(age*2+particle.phase*TAU))
  var alpha=sin(clampf(t,0,1)*PI)*(.45+.3*sin(age*3+particle.phase*TAU))
  star(point,particle.size,Color(1,.83,.45,alpha))
