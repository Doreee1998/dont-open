shader_type canvas_item;
uniform bool powered = true;
uniform int channel = 0;
uniform float clock_time = 0.0;
uniform sampler2D broadcast_tex : source_color, filter_linear;
uniform sampler2D news_tex : source_color, filter_linear;
uniform int news_frame = 0;
uniform float power_mix = 1.0;
uniform float tune = 0.0;
uniform float fear_level = 0.0;
uniform float reduced_effects = 0.0;
uniform bool bulletin = false;
uniform bool archive_active = false;
uniform sampler2D archive_tex : source_color, filter_linear;
float rnd(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float disk(vec2 p,vec2 c,vec2 r){return 1.0-smoothstep(0.94,1.04,length((p-c)/r));}
float blocks(vec2 p, vec2 a, vec2 b){return step(a.x,p.x)*step(a.y,p.y)*step(p.x,b.x)*step(p.y,b.y);}
vec3 cartoon(vec2 q,float t){
	// Original limited-animation short: a small round postman and his lantern.
	vec3 c=mix(vec3(.67,.66,.48),vec3(.32,.44,.46),q.y);
	float hill=.66+.07*sin(q.x*8.0);
	c=mix(c,vec3(.22,.35,.23),step(hill,q.y));
	c=mix(c,vec3(.78,.65,.43),disk(q,vec2(.15,.16),vec2(.075,.1)));
	c=mix(c,vec3(.75,.75,.63),disk(q,vec2(.66+.10*sin(t*.18),.20),vec2(.19,.043)));
	for(int j=0;j<3;j++){
		float x=.17+float(j)*.34;
		c=mix(c,vec3(.18,.24,.16),blocks(q,vec2(x,.48),vec2(x+.022,.73)));
		c=mix(c,vec3(.25,.38,.25),disk(q,vec2(x,.45),vec2(.07,.12)));
	}
	float x=.12+.76*fract(t*.075);
	float bob=.009*sin(t*11.0);
	vec2 p=q-vec2(x,.66+bob);
	float body= disk(p,vec2(0,-.06),vec2(.067,.092));
	float head= disk(p,vec2(0,-.17),vec2(.053,.074));
	float cap=blocks(p,vec2(-.06,-.22),vec2(.06,-.19));
	float legs=blocks(p,vec2(-.043+sin(t*10.0)*.014,.0),vec2(-.022+sin(t*10.0)*.014,.055))+blocks(p,vec2(.019-sin(t*10.0)*.014,.0),vec2(.041-sin(t*10.0)*.014,.055));
	if(fear_level<.60 || fract(t*.1)<.38){
		c=mix(c,vec3(.25,.24,.19),clamp(legs,0.0,1.0));
		c=mix(c,vec3(.51,.27,.18),body);
		c=mix(c,vec3(.82,.69,.47),head);
		c=mix(c,vec3(.24,.32,.42),cap);
		c=mix(c,vec3(.10,.10,.09),disk(p,vec2(.023,-.177),vec2(.008,.014)));
	}
	float lx=.10+.018*sin(t*4.0);
	c=mix(c,vec3(.92,.74,.31),disk(p,vec2(lx,-.045),vec2(.043,.059))*.72);
	c=mix(c,vec3(.26,.21,.12),blocks(p,vec2(lx-.022,-.080),vec2(lx+.022,-.075)));
	c=mix(c,vec3(.88,.79,.39),blocks(p,vec2(lx-.017,-.072),vec2(lx+.017,-.016)));
	return c;
}
vec3 weather(vec2 q,float t){
	vec3 c=vec3(.14,.27,.32);
	float grid=.035*step(.92,fract(q.x*10.0))+.035*step(.94,fract(q.y*7.0)); c+=grid;
	float land=disk(q,vec2(.44,.5),vec2(.33,.30))*disk(q,vec2(.56,.45),vec2(.34,.39));
	c=mix(c,vec3(.37,.41,.29),land);
	for(int i=0;i<3;i++){
		vec2 p=vec2(.23+float(i)*.24,.32+float(i%2)*.23);
		c=mix(c,vec3(.76,.77,.65),disk(q,p,vec2(.065,.043)));
		c=mix(c,vec3(.72,.75,.65),disk(q,p+vec2(.034,-.018),vec2(.052,.04)));
		for(int j=0;j<3;j++){vec2 r=p+vec2(float(j-1)*.03,.06+fract(t*.4)*.035);c=mix(c,vec3(.61,.70,.75),blocks(q,r,r+vec2(.006,.035)));}
	}
	return c;
}
void fragment(){
	vec2 p=UV*2.0-1.0;
	float edge=pow(abs(p.x),6.0)+pow(abs(p.y),6.0);
	float frame=1.0-smoothstep(0.83,1.25,edge);
	float scan=0.84+0.13*sin(UV.y*640.0);
	float noise=rnd(floor(UV*vec2(280.0,190.0))+floor(clock_time*23.0));
	vec3 c=vec3(0.013,0.016,0.015)+vec3(0.015)*max(0.0,1.0-length(p));
	if(power_mix>0.001){
		if(channel==2){ c=vec3(noise*0.35+0.12); }
		else{
			vec2 cell=channel==0?vec2(1.0,0.0):(channel==1?vec2(0.0,1.0):vec2(1.0,1.0));
			vec2 q=(UV-0.5)*(1.0+0.04*dot(p,p))+0.5;
			float hitch=step(0.992,rnd(vec2(floor(clock_time*6.0),1.0)));
			q.x+=sin(q.y*36.0+clock_time*15.0)*0.014*hitch;
			q=clamp((q-0.5)/(1.02+0.025*sin(clock_time*0.35))+0.5,vec2(0.004),vec2(0.996));
			if(archive_active && !bulletin){
				c=texture(archive_tex,q).rgb;
			}else if(channel==4){
				c=cartoon(q,clock_time);
			}else if(channel==6){
				c=weather(q,clock_time);
			}else if(channel==5){
				vec2 archival_cell=vec2(0.0,1.0);
				c=texture(news_tex,(archival_cell+q)*.5).rgb;
				float grey=dot(c,vec3(.30,.59,.11)); c=mix(c,vec3(grey)*vec3(1.06,1.0,.84),.85);
			}else if(channel==0){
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
		c=c*mix(scan,.96,reduced_effects)+(noise-0.5)*mix(.048,.012,reduced_effects);
		c=mix(c,vec3(noise*.30+.08),tune*.80);
		if(fear_level>.74 && !bulletin && channel!=2 && fract(clock_time*.11)>.95){
			float ghost=disk(UV,vec2(.51,.43),vec2(.09,.20));
			c=mix(c,vec3(.035),ghost*.64*(1.0-reduced_effects*.6));
		}
		c*=power_mix;
		if(power_mix<.30){c*=1.0-smoothstep(.014+power_mix*.9,.025+power_mix*.9,abs(UV.y-.50));}
	}
	COLOR=vec4(max(c,vec3(0.0))*frame,1.0);
}
