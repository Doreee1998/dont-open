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
uniform bool kitchen_sink=false;
uniform bool floor_visible=false;
uniform bool window_view=false;
uniform float fear_level=0.0;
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
	if(fear_level>0.0){
		float dim=1.0-0.40*smoothstep(0.18,0.97,fear_level);
		float wav=0.5+0.5*sin(time_value*0.66+sin(time_value*0.31));
		float flicker=1.0-0.40*smoothstep(0.25,0.87,fear_level)*smoothstep(0.88,0.99,wav);
		c*=dim*flicker;
		if(fear_level>=0.999){ c*=0.12; }
	}
	if(floor_visible && fear_level>=0.5){
		for(int j=0;j<8;j++){
			float k=float(j);
			if(k<2.0+6.0*smoothstep(0.5,0.97,fear_level)){
				float t=time_value*(0.025+0.003*k)+k*0.171;
				float x=fract(t);
				float y=0.57+0.31*fract(k*0.237)+0.020*sin(time_value*0.7+k);
				vec2 b=(UV-vec2(x,y))*vec2(1.77,1.0);
				float body=length(b/vec2(0.011,0.0055));
				float insect=1.0-smoothstep(0.8,1.2,body);
				for(int leg=0;leg<3;leg++){
					float off=float(leg-1)*0.006;
					float wiggle=sin(time_value*13.0+k+float(leg))*0.003;
					float line_d=abs(abs(b.y)-0.004-abs(b.x-off)*0.6);
					insect=max(insect,(1.0-smoothstep(0.0006,0.0015,line_d))*(1.0-smoothstep(0.004,0.007,abs(b.x-off+wiggle)))*(1.0-smoothstep(0.008,0.011,abs(b.y))));
				}
				c=mix(c,vec3(0.023,0.015,0.009),insect*0.89);
			}
		}
	}
	if(kitchen_sink){
		for(int i=0;i<7;i++){
			float j=float(i);
			vec2 fly=vec2(0.24+0.18*sin(j*2.6+time_value*(0.7+j*0.07)),0.48+0.24*cos(j*3.9+time_value*(1.3+j*0.05)));
			float d=length((UV-fly)*vec2(1.77,1.0));
			c*=1.0-0.67*(1.0-smoothstep(0.0014,0.004,d));
		}
	}
	if(fear_level>=0.999){c*=0.65;}
	c+=(rnd(floor(UV*vec2(1100.0,640.0))+floor(time_value*12.0))-0.5)*0.016;
	COLOR=vec4(max(c,vec3(0.0)),1.0);
}
