shader_type canvas_item;
uniform sampler2D atlas_tex : source_color, filter_linear;
uniform float grid_size = 3.0;
uniform vec2 cell = vec2(0.0);
uniform float time_value = 0.0;
uniform float brightness = 1.0;
uniform float zoom_value = 1.0;
uniform float shake = 0.0;
uniform bool living_room=false;
uniform bool tv_lit=true;
float rnd(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void fragment(){
	vec2 breathe=vec2(sin(time_value*0.35),cos(time_value*0.27))*0.0014;
	breathe+=vec2(sin(time_value*79.0),cos(time_value*63.0))*shake;
	vec2 u=clamp((UV-0.5)/zoom_value+0.5+breathe,vec2(0.003),vec2(0.997));
	vec3 c=texture(atlas_tex,(cell+u)/grid_size).rgb;
	float v=length((UV-0.5)*vec2(1.1,0.8));
	c*=brightness*(1.0-v*v*0.32);
	if(living_room){
		// Modulate the room with a subtle CRT luminance, without moving the camera.
		c*=tv_lit?1.0+sin(time_value*2.0)*0.016:0.82;
	}
	c+=(rnd(floor(UV*vec2(1100.0,640.0))+floor(time_value*12.0))-0.5)*0.016;
	COLOR=vec4(max(c,vec3(0.0)),1.0);
}
