shader_type canvas_item;
uniform bool powered = true;
uniform int channel = 0;
uniform float clock_time = 0.0;
float rnd(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void fragment(){
	vec2 p=UV*2.0-1.0;
	float edge=pow(abs(p.x),6.0)+pow(abs(p.y),6.0);
	float frame=1.0-smoothstep(0.83,1.25,edge);
	float roll=sin(p.y*18.0-clock_time*2.0);
	float scan=0.82+0.16*sin(UV.y*640.0);
	float noise=rnd(floor(UV*vec2(280.0,190.0))+floor(clock_time*23.0));
	vec3 c=vec3(0.013,0.016,0.015)+vec3(0.015)*max(0.0,1.0-length(p));
	if(powered){
		if(channel==2){ c=vec3(noise*0.54+0.12); }
		else if(channel==1){
			c=vec3(0.04,0.055,0.06)+vec3(0.19,0.15,0.095)*(0.5+0.5*sin(UV.x*8.0+clock_time*0.3));
			c+=vec3((1.0-smoothstep(0.0,0.015,abs(roll+0.45)))*0.12);
		}else{
			c=channel==3?vec3(0.19,0.035,0.027):vec3(0.035,0.11,0.17);
			c+=vec3(0.10)*smoothstep(0.2,0.8,UV.y)*0.6;
		}
		c=c*scan+(noise-0.5)*0.048;
	}
	COLOR=vec4(max(c,vec3(0.0))*frame,1.0);
}
