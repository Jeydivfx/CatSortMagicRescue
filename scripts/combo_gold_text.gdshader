shader_type canvas_item;
uniform float sweep = -100.0;
uniform bool violet_title = false;
varying vec2 glyph_position;

void vertex() {
 glyph_position = VERTEX;
}

void fragment() {
 vec4 ink = COLOR;
 float fill = smoothstep(0.40, 0.75, ink.r);
 float y = clamp(glyph_position.y / 145.0, 0.0, 1.0);
 vec3 gold = mix(vec3(1.0, 0.94, 0.55), vec3(1.0, 0.52, 0.055), y);
 float gloss = smoothstep(0.46, 0.50, y) * (1.0 - smoothstep(0.51, 0.55, y));
 float beam = exp(-pow((glyph_position.x + glyph_position.y * 0.55 - sweep) / 24.0, 2.0));
 gold = mix(gold, vec3(1.0, 0.99, 0.84), min(0.96, gloss * 0.28 + beam * 0.9));
 if (violet_title) {
  float purple_y = smoothstep(26.0, 93.0, glyph_position.y);
  gold = mix(vec3(0.85, 0.61, 1.0), vec3(0.54, 0.22, 0.84), purple_y);
  gold = mix(gold, vec3(0.98, 0.86, 1.0), beam * 0.82);
 }
 COLOR = vec4(mix(ink.rgb, gold, fill), ink.a);
}
