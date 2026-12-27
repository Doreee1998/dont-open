shader_type canvas_item;
uniform bool powered = true;
uniform int channel = 0;
uniform float clock_time = 0.0;
uniform sampler2D broadcast_tex : source_color, filter_linear;
uniform sampler2D news_tex : source_color, filter_linear;
uniform int news_frame = 0;
float rnd(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void fragment(){
	vec2 p=UV*2.0-1.0;
	float edge=pow(abs(p.x),6.0)+pow(abs(p.y),6.0);
	float frame=1.0-smoothstep(0.83,1.25,edge);
	float scan=0.84+0.13*sin(UV.y*640.0);
	float noise=rnd(floor(UV*vec2(280.0,190.0))+floor(clock_time*23.0));
	vec3 c=vec3(0.013,0.016,0.015)+vec3(0.015)*max(0.0,1.0-length(p));
	if(powered){
		if(channel==2){ c=vec3(noise*0.54+0.12); }
		else{
			vec2 cell=channel==0?vec2(1.0,0.0):(channel==1?vec2(0.0,1.0):vec2(1.0,1.0));
			vec2 q=(UV-0.5)*(1.0+0.04*dot(p,p))+0.5;
			float hitch=step(0.992,rnd(vec2(floor(clock_time*6.0),1.0)));
			q.x+=sin(q.y*36.0+clock_time*15.0)*0.014*hitch;
			q=clamp((q-0.5)/(1.02+0.025*sin(clock_time*0.35))+0.5,vec2(0.004),vec2(0.996));
			if(channel==0){
				vec2 news_cell=vec2(float(news_frame%2),floor(float(news_frame)/2.0));
				c=texture(news_tex,(news_cell+q)*0.5).rgb;
			}else{
				c=texture(broadcast_tex,(cell+q)*0.5).rgb;
			}
			if(channel==1){
				float grey=dot(c,vec3(0.30,0.59,0.11));
				c=mix(c,vec3(grey)*vec3(1.1,0.99,0.84),0.75);
			}
			if(channel==3){c*=vec3(0.88,1.0,0.91);}
			c*=0.92+0.08*sin(clock_time*5.4);
			c*=1.0-smoothstep(0.73,1.0,UV.y)*0.68;
		}
		c=c*scan+(noise-0.5)*0.048;
	}
	COLOR=vec4(max(c,vec3(0.0))*frame,1.0);
}
