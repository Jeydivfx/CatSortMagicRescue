shader_type canvas_item;
uniform float sweep = -100.0;
uniform float word_offset = 0.0;
varying vec2 glyph_position;
void vertex(){glyph_position=VERTEX;}
void fragment(){
 float stripe=pow(max(0.0,1.0-abs(glyph_position.x+word_offset-sweep)/34.0),2.0);
 COLOR.rgb=mix(COLOR.rgb,vec3(1.0,.98,.83),stripe*.78);
}
