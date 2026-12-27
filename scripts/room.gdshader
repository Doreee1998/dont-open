shader_type canvas_item;
uniform sampler2D atlas_tex : source_color, filter_linear;
uniform float grid_size = 3.0;
uniform vec2 cell = vec2(0.0);
uniform float time_value = 0.0;
uniform float brightness = 1.0;
uniform float zoom_value = 1.0;
void fragment(){
	vec2 u=clamp((UV-0.5)/zoom_value+0.5,vec2(0.003),vec2(0.997));
	vec3 c=texture(atlas_tex,(cell+u)/grid_size).rgb;
	float v=length((UV-0.5)*vec2(1.1,0.8));
	c*=brightness*(1.0-v*v*0.45);
	COLOR=vec4(c,1.0);
}
