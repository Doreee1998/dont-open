shader_type canvas_item;
uniform sampler2D atlas_tex : source_color, filter_linear;
uniform float grid_size = 3.0;
uniform vec2 cell = vec2(0.0,1.0);
uniform float look_time = 0.0;
uniform float brightness = 1.0;
uniform float approach = 0.0;
uniform float scratches = 0.58;
uniform float incident_motion = 0.0;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
void fragment(){
	vec2 p=(UV-0.5)*vec2(1.7777778,1.0);
	p.x+=sin(look_time*0.78)*0.006;
	p.y+=sin(look_time*0.61)*0.005;
	p.x+=sin(look_time*8.0)*0.009*incident_motion;
	p.y+=cos(look_time*6.0)*0.005*incident_motion;
	float r=length(p);
	float ring=smoothstep(0.464,0.482,r);
	vec2 warp=p*(0.85+1.05*r*r)/(1.0+approach*0.6+0.065*incident_motion*sin(look_time*1.7));
	vec2 u=clamp(warp/vec2(1.7778,1.0)+0.5,vec2(0.003),vec2(0.997));
	vec2 at=(cell+u)/grid_size;
	vec3 c=texture(atlas_tex,at).rgb;
	float blur=smoothstep(0.19,0.48,r)*0.0013;
	c=(c*2.0+texture(atlas_tex,at+vec2(blur,0)).rgb+texture(atlas_tex,at-vec2(blur,0)).rgb)/4.0;
	c*=brightness*(1.0-0.70*pow(min(r/0.47,1.0),2.5));
	float line1=1.0-smoothstep(0.0009,0.0028,abs(p.x+0.38*p.y+0.13));
	float line2=1.0-smoothstep(0.0005,0.0019,abs(p.x-0.19*p.y-0.21));
	float line3=1.0-smoothstep(0.0007,0.003,abs(p.y+0.75*p.x-0.12));
	float sc=(line1*smoothstep(-0.23,0.05,p.y)*(1.0-smoothstep(0.22,0.37,p.y))+line2*0.6+line3*0.35)*scratches;
	float dirt=step(0.992,hash(floor(p*400.0)))*scratches*0.22;
	float grain=(hash(UV*1250.0+floor(look_time*13.0))-0.5)*0.045;
	c+=vec3(sc*0.24+dirt+grain);
	float edge=exp(-pow((r-0.473)*170.0,2.0))*0.032;
	c=mix(c,vec3(0.006,0.007,0.006)+edge,ring);
	COLOR=vec4(c,1.0);
}
