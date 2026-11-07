shader_type canvas_item;
render_mode unshaded;
uniform float blur_radius = 15.0;
uniform float darkness = 0.58;
void fragment(){
 vec2 d=TEXTURE_PIXEL_SIZE*blur_radius;
 vec3 c=texture(TEXTURE,UV).rgb*.20;
 c+=(texture(TEXTURE,UV+vec2(d.x,0)).rgb+texture(TEXTURE,UV-vec2(d.x,0)).rgb+texture(TEXTURE,UV+vec2(0,d.y)).rgb+texture(TEXTURE,UV-vec2(0,d.y)).rgb)*.12;
 c+=(texture(TEXTURE,UV+d).rgb+texture(TEXTURE,UV-d).rgb+texture(TEXTURE,UV+vec2(d.x,-d.y)).rgb+texture(TEXTURE,UV+vec2(-d.x,d.y)).rgb)*.08;
 float vignette=smoothstep(.24,.72,length(UV-.5));
 c=mix(c,vec3(.025,.045,.085),darkness);
 c*=1.0-vignette*.20;
 COLOR=vec4(c,1.0);
}
