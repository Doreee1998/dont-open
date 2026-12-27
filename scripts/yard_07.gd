extends Control
# Atmospheric original layers over the courtyard photograph; no new external assets.
var mode := 0 # 0 hidden; 1 kitchen window; 2 balcony
var t := 0.0
var fear := 0
var event := ""
var stage := 0
var door_amount := 0.0
var outside := false
func poly(points: Array, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points),color)
func line(a:Vector2,b:Vector2,c:Color,w:float=1.0) -> void:
	draw_line(a,b,c,w,true)
func shadow_person(pos:Vector2, height:float, running:bool=false, ghost:bool=false) -> void:
	var k:=height/85.0
	var c:=Color(0.026,0.033,0.032,0.96)
	if ghost: c=Color(0.018,0.024,0.025,0.82)
	var walk:=sin(t*12.0)*16.0*k if running else sin(t*1.2)*1.4*k
	paint_ellipse(pos+Vector2(2,6)*k,Vector2(19,4)*k,Color(0,0,0,0.25))
	draw_circle(pos+Vector2(0,-73)*k,9*k,c)
	poly([pos+Vector2(-9,-64)*k,pos+Vector2(10,-64)*k,pos+Vector2(13,-31)*k,pos+Vector2(-11,-30)*k],c)
	line(pos+Vector2(-8,-60)*k,pos+Vector2(-15,-32)*k+Vector2(walk,0),c,7*k)
	line(pos+Vector2(8,-60)*k,pos+Vector2(15,-32)*k-Vector2(walk,0),c,7*k)
	line(pos+Vector2(-5,-32)*k,pos+Vector2(-7,0)*k+Vector2(walk,0),c,9*k)
	line(pos+Vector2(6,-32)*k,pos+Vector2(7,0)*k-Vector2(walk,0),c,9*k)
func paint_ellipse(center:Vector2,radii:Vector2,c:Color) -> void:
	var ps:=PackedVector2Array()
	for i in range(30):
		var a:=TAU*float(i)/30.0
		ps.append(center+Vector2(cos(a)*radii.x,sin(a)*radii.y))
	draw_colored_polygon(ps,c)
func car(pos:Vector2,scale_value:float,body:Color,lights:bool) -> void:
	var k:=scale_value
	paint_ellipse(pos+Vector2(37,24)*k,Vector2(87,13)*k,Color(0,0,0,0.44))
	for x in [-34,80]:
		paint_ellipse(pos+Vector2(x,14)*k,Vector2(11,15)*k,Color("#0a0c0b"))
		paint_ellipse(pos+Vector2(x,14)*k,Vector2(5,7)*k,Color("#404341"))
	poly([pos+Vector2(-55,2)*k,pos+Vector2(-35,-19)*k,pos+Vector2(-13,-23)*k,pos+Vector2(4,-44)*k,pos+Vector2(57,-43)*k,pos+Vector2(85,-18)*k,pos+Vector2(101,-12)*k,pos+Vector2(105,15)*k,pos+Vector2(-55,15)*k],body)
	poly([pos+Vector2(-8,-23)*k,pos+Vector2(9,-39)*k,pos+Vector2(52,-39)*k,pos+Vector2(73,-20)*k],Color("#131d1d"))
	line(pos+Vector2(33,-38)*k,pos+Vector2(33,-22)*k,body,3*k)
	line(pos+Vector2(-52,1)*k,pos+Vector2(102,1)*k,body.lightened(0.18),2*k)
	draw_rect(Rect2(pos+Vector2(90,-7)*k,Vector2(13,7)*k),Color("#978164") if not lights else Color("#fff0bf"))
	draw_rect(Rect2(pos+Vector2(-53,-6)*k,Vector2(9,7)*k),Color("#592b2b"))
	if lights:
		poly([pos+Vector2(98,-6)*k,pos+Vector2(270,30)*k,pos+Vector2(270,67)*k,pos+Vector2(98,0)*k],Color(0.92,0.77,0.39,0.12))
		paint_ellipse(pos+Vector2(173,30)*k,Vector2(85,13)*k,Color(0.92,0.77,0.39,0.08))
func _draw() -> void:
	if mode==0: return
	if mode==1:
		if stage==2:
			match event:
				"фары":
					for i in range(2):
						var p:=Vector2(615+i*29,458)
						for r in range(4,42,5): draw_circle(p,r,Color(0.96,0.78,0.38,0.018))
						draw_circle(p,7,Color(1,0.88,0.59,0.84))
				"двойник":
					shadow_person(Vector2(415+sin(t*0.7)*18,503),84)
					shadow_person(Vector2(825-sin(t*0.7)*18,506),84)
				"наблюдатель": shadow_person(Vector2(760,510),150,false,true)
				"тьма": draw_rect(Rect2(228,32,480,519),Color(0,0,0,0.55)); draw_rect(Rect2(782,85,339,466),Color(0,0,0,0.55))
		return
	# Reduce lit windows in the far building. Near objects sit behind balcony railing.
	draw_rect(Rect2(0,0,1280,720),Color(0.022,0.04,0.045,0.16+float(fear)/700))
	# Rows of garages, weathered sheet metal, under the distant facade.
	for i in range(5):
		var x:=799.0+i*89.0
		var y:=342.0+i*7.0
		poly([Vector2(x,y),Vector2(x+79,y+5),Vector2(x+91,y-12),Vector2(x+10,y-18)],Color("#343c36"))
		draw_rect(Rect2(x,y,79,68),Color("#252e2c").lightened(float(i%2)*0.035))
		for j in range(6): line(Vector2(x+j*13,y+4),Vector2(x+j*13,y+65),Color("#1c2624"),1.0)
		line(Vector2(x+40,y+5),Vector2(x+40,y+66),Color("#131918"),2)
		draw_rect(Rect2(x+35,y+39,9,3),Color("#655d45"))
	# Wet garden and low iron fencing.
	poly([Vector2(0,425),Vector2(308,393),Vector2(375,437),Vector2(0,490)],Color(0.035,0.078,0.064,0.93))
	for i in range(28):
		var x:=float(i)*13
		var y:=459.0-x*0.12
		line(Vector2(x,y-33),Vector2(x,y+6),Color("#283c33"),2.5)
		line(Vector2(x,y-18),Vector2(x+13,y-19.5),Color("#465343"),1.5)
	# Parked vehicles, perspective silhouettes and reflections.
	car(Vector2(145,490),1.0,Color("#32413d"),event=="фары")
	car(Vector2(863,450),0.70,Color("#48473d"),false)
	car(Vector2(1000,515),1.1,Color("#313132"),false)
	# Playground, rusty A-frame and independent swinging chains.
	var swing:=sin(t*(1.8 if event=="качели" else 1.15))*(27.0 if event=="качели" else 7.0)
	if event=="тишина": swing=0.0
	var a:=Vector2(464,325); var b:=Vector2(690,334)
	for p in [Vector2(413,464),Vector2(519,458)]: line(a,p,Color("#222d2b"),8); line(a,p,Color("#43534a"),2.2)
	for p in [Vector2(645,470),Vector2(745,463)]: line(b,p,Color("#25332e"),8); line(b,p,Color("#46544a"),2.1)
	line(a,b,Color("#25332e"),9)
	line(a,b,Color("#4e5c4f"),2)
	for j in range(2):
		var h:=Vector2(505+j*99,329+j*4)
		var dy:=absf(swing)*0.16
		var seat:=h+Vector2(swing*(1.0 if j==0 else -0.7),101-dy)
		for k in [-13,13]:
			line(h+Vector2(k,0),seat+Vector2(k,0),Color("#747468"),2)
		poly([seat+Vector2(-21,-3),seat+Vector2(21,-3),seat+Vector2(25,6),seat+Vector2(-19,6)],Color("#3b3428"))
	# Subtle wet silhouettes; the high-fear event is an impossible floating shadow, not graphic.
	match event:
		"двойник":
			shadow_person(Vector2(862,423),76)
			shadow_person(Vector2(900,423),76)
		"погоня":
			var x:=fposmod(t*85.0,850.0)+250.0
			shadow_person(Vector2(x,440),66,true)
			shadow_person(Vector2(x-80,440),105,true,true)
		"тень над качелями":
			shadow_person(Vector2(596,405+sin(t*0.8)*3.0),104,false,true)
	# Rain in front of objects.
	for i in range(94):
		var x:=fposmod(i*97.19+t*18.0,1280.0)
		var y:=fposmod(i*53.91+t*(235.0+float(i%5)*29),720.0)
		line(Vector2(x,y),Vector2(x-5,y+23+float(i%7)),Color(0.64,0.72,0.69,0.047+float(i%6)*0.013),1)
	# Balcony parapet. In interior view, a hinged glazed door moves in perspective.
	draw_rect(Rect2(0,579,1280,141),Color("#26271f"))
	for i in range(19):
		var x:=float(i)*73
		draw_rect(Rect2(x,505,7,115),Color("#252b27"))
		draw_rect(Rect2(x+1,507,2,110),Color("#4b5045"))
	draw_rect(Rect2(0,493,1280,14),Color("#373b32"))
	line(Vector2(0,495),Vector2(1280,495),Color("#63675a"),2)
	if not outside:
		for x in [0.0,1180.0]:
			draw_rect(Rect2(x,0,100,720),Color("#493b2c"))
			for q in range(12): line(Vector2(x+q*7,0),Vector2(x+q*7+2,720),Color(0.14,0.12,0.08,0.13),2)
		draw_rect(Rect2(92,0,1096,26),Color("#4c4133"))
		var w:=lerpf(680,148,door_amount)
		var slant:=door_amount*69
		var x0:=98.0
		var x1:=x0+w
		var frame:=Color("#53493a")
		poly([Vector2(x0,7),Vector2(x1,7+slant),Vector2(x1,707-slant),Vector2(x0,714)],Color(0.28,0.32,0.30,0.06))
		line(Vector2(x0,9),Vector2(x1,9+slant),frame,24)
		line(Vector2(x1,9+slant),Vector2(x1,707-slant),frame,22)
		line(Vector2(x0,9),Vector2(x0,714),frame,23)
		line(Vector2(x0,350),Vector2(x1,350+slant*0.05),frame,13)
		poly([Vector2(x0,540),Vector2(x1,540-slant*0.35),Vector2(x1,707-slant),Vector2(x0,714)],frame)
		line(Vector2(x1-19,430),Vector2(x1-51,430),Color("#a09b79"),7)
