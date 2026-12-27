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
uniform float game_minutes=1380.0;
uniform int rain_view=0;
uniform int water_view=0;
uniform bool kitchen_flow=false;
uniform bool phone_ring=false;
float hand(vec2 p,float a,float l,float width){
	vec2 d=vec2(sin(a),-cos(a));
	float t=clamp(dot(p,d),0.0,l);
	return 1.0-smoothstep(width,width+0.022,length(p-d*t));
}
float box_mask(vec2 u,vec2 lo,vec2 hi){
	return step(lo.x,u.x)*step(lo.y,u.y)*step(u.x,hi.x)*step(u.y,hi.y);
}
float rnd(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void fragment(){
	vec2 breathe=vec2(sin(time_value*0.35),cos(time_value*0.27))*0.0014;
	breathe+=vec2(sin(time_value*79.0),cos(time_value*63.0))*shake;
	vec2 u=clamp((UV-0.5)/zoom_value+0.5+breathe,vec2(0.003),vec2(0.997));
	if(phone_ring){
		float m=box_mask(u,vec2(0.22,0.20),vec2(0.74,0.49));
		u.x+=m*sin(time_value*48.0)*0.0017;
	}
	vec3 c=texture(atlas_tex,(cell+u)/grid_size).rgb;
	if(living_room){
		// Keep the photographed rim and numerals. Replace only the obsolete hands.
		vec2 p=(u-vec2(0.7235,0.1895))/vec2(0.039,0.073);
		float r=length(p);
		float cover=1.0-smoothstep(0.65,0.76,r);
		vec3 dial=vec3(0.45,0.35,0.23)*(1.0-0.07*r+0.035*sin(p.x*8.0+p.y*4.0));
		dial+=(rnd(floor(u*vec2(1240.0,720.0)))-0.5)*0.025;
		c=mix(c,dial,cover);
		float ma=fract(game_minutes/60.0)*6.283185;
		float ha=fract(game_minutes/720.0)*6.283185;
		float sa=fract(game_minutes)*6.283185;
		float hands=max(hand(p,ha,0.48,0.030),hand(p,ma,0.69,0.019));
		c=mix(c,vec3(0.075,0.05,0.031),hands);
		c=mix(c,vec3(0.23,0.07,0.045),hand(p,sa,0.70,0.010)*0.85);
		c=mix(c,vec3(0.07,0.046,0.027),1.0-smoothstep(0.055,0.075,r));
	}
	float rainmask=0.0;
	if(rain_view==1) rainmask=box_mask(u,vec2(0.002,0.045),vec2(0.084,0.57));
	if(rain_view==2) rainmask=max(box_mask(u,vec2(0.47,0.14),vec2(0.58,0.45)),box_mask(u,vec2(0.61,0.14),vec2(0.67,0.45)));
	if(rain_view==3) rainmask=max(box_mask(u,vec2(0.18,0.01),vec2(0.56,0.82)),box_mask(u,vec2(0.607,0.12),vec2(0.89,0.79)));
	if(rainmask>0.0){
		vec2 q=vec2(u.x*185.0,u.y*14.0-time_value*3.0);
		float lane=rnd(vec2(floor(q.x),floor(q.y)));
		float thin=1.0-smoothstep(0.015,0.075,abs(fract(q.x)-0.5));
		float trail=smoothstep(0.35,0.54,fract(q.y))*(1.0-smoothstep(0.65,0.95,fract(q.y)));
		c+=vec3(0.18,0.205,0.22)*rainmask*thin*trail*step(0.57,lane)*(0.63+0.65*fear_level);
	}
	if(water_view>0){
		float x=water_view==77?0.509:0.512;
		float y0=water_view==77?0.211:0.248;
		float y1=water_view==77?0.81:0.94;
		float flow=(1.0-smoothstep(0.008,0.018,abs(u.x-x)))*step(y0,u.y)*step(u.y,y1);
		float ripple=sin(u.y*190.0-time_value*36.0+sin(u.x*800.0))*0.5+0.5;
		c+=flow*ripple*(water_view==79?vec3(0.11,0.016,0.013):vec3(0.14,0.14,0.13));
		vec2 d=(u-vec2(x,y1))*vec2(2.0,1.0);
		float wave=1.0-smoothstep(0.01,0.026,abs(length(d)-fract(time_value*1.8)*0.16));
		c+=wave*(1.0-smoothstep(0.02,0.17,length(d)))*vec3(0.13,0.09,0.065);
	}
	if(kitchen_flow){
		float line=(1.0-smoothstep(0.001,0.004,abs(u.x-0.854)))*step(0.439,u.y)*step(u.y,0.54);
		c+=line*(0.13+0.14*sin(u.y*360.0-time_value*42.0));
	}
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
