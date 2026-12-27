extends Control
signal finished
var t:=0.0
var completed:=false
var cue:AudioStreamPlayer
var canvas_size:=Vector2(1280,720)
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_STOP
	cue=AudioStreamPlayer.new()
	cue.bus="Music" if AudioServer.get_bus_index("Music")>=0 else "Master"
	if ResourceLoader.exists("res://assets/studio_08.ogg"):
		cue.stream=load("res://assets/studio_08.ogg")
	add_child(cue)
	if cue.stream: cue.play()
func _process(dt:float) -> void:
	t+=dt
	queue_redraw()
	if t>=5.5: finish()
func _gui_input(event:InputEvent) -> void:
	if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT):
		finish()
func finish() -> void:
	if completed: return
	completed=true
	if is_instance_valid(cue): cue.stop()
	finished.emit()
	queue_free()
func heart_points(center:Vector2,scale_value:float,rot:float) -> PackedVector2Array:
	var points:=PackedVector2Array()
	for i in range(140):
		var a:=TAU*float(i)/140
		var q:=Vector2(16*pow(sin(a),3),-(13*cos(a)-5*cos(2*a)-2*cos(3*a)-cos(4*a)))
		points.append(center+q.rotated(rot)*scale_value/16.0)
	return points
func ellipse(center:Vector2,r:Vector2,color:Color)->void:
	var points:=PackedVector2Array()
	for i in range(60):
		var a:=TAU*i/60.0
		points.append(center+Vector2(cos(a)*r.x,sin(a)*r.y))
	draw_colored_polygon(points,color)
func _draw() -> void:
	var sc:=minf(size.x/1280.0,size.y/720.0)
	draw_set_transform((size-canvas_size*sc)/2.0,0,Vector2(sc,sc))
	draw_rect(Rect2(Vector2.ZERO,canvas_size),Color("#101114"))
	var center:=Vector2(640,353)
	for i in range(11,0,-1):
		draw_circle(center,float(i)*43,Color(0.78,0.84,1,0.014))
	var hat_fade:=1.0-smoothstep(2.0,2.75,t)
	if hat_fade>0:
		ellipse(Vector2(640,535),Vector2(230,48),Color(0.01,0.01,0.02,hat_fade*0.8))
		for i in range(18):
			var k:=float(i)/17.0
			draw_rect(Rect2(478+i*18,389,20,130),Color(0.045+0.073*sin(k*PI),0.048+0.063*sin(k*PI),0.065+0.07*sin(k*PI),hat_fade))
		ellipse(Vector2(640,389),Vector2(168,38),Color(0.08,0.09,0.11,hat_fade))
		ellipse(Vector2(640,389),Vector2(147,26),Color(0.012,0.013,0.023,hat_fade))
		draw_rect(Rect2(478,482,326,24),Color(0.14,0.14,0.19,hat_fade))
		ellipse(Vector2(640,519),Vector2(230,38),Color(0.036,0.04,0.053,hat_fade))
	if t>=0.48:
		var leap:=smoothstep(0.48,1.5,t)
		var zoom:=smoothstep(1.0,2.35,t)
		var c:=Vector2(640,lerpf(388,320,leap)-sin(leap*PI)*96)
		c.y+=sin(t*2.7)*3.0*smoothstep(2.2,3.2,t)
		var r:=lerpf(36.0,263.0,zoom)
		var rot:=sin(t*3.0)*0.16*(1-zoom)+sin(t*1.8)*0.012
		if t>=3.5: rot+=sin((t-3.5)*15.0)*0.025*exp(-(t-3.5)*4.5)
		for i in range(20):
			var k:=float(i)/19
			var q:=c+Vector2(sin(i*2.4)*r*(0.83+k),cos(i*1.7)*r*(0.42+k))
			var fade:=sin(t*3.0+float(i))*0.35+0.5
			draw_circle(q,2.0+4.0*fade,Color(0.89,0.93,1,fade*(1.0-smoothstep(2.8,4.0,t))))
		draw_colored_polygon(heart_points(c+Vector2(0,10),r,rot),Color("#5a606c"))
		for j in range(24):
			var k:=float(j)/23
			draw_colored_polygon(heart_points(c+Vector2(-r*0.09,-r*0.11)*k,r*(1-k*0.28),rot),Color(lerpf(.75,1,k),lerpf(.78,1,k),lerpf(.82,1,k)))
		var f:=ThemeDB.fallback_font
		var logo_a:=smoothstep(2.25,2.9,t)
		var logosize:=122
		var w:=f.get_string_size("L+V",HORIZONTAL_ALIGNMENT_LEFT,-1,logosize).x
		draw_string(f,c+Vector2(-w/2,37),"L+V",HORIZONTAL_ALIGNMENT_LEFT,-1,logosize,Color(0.10,0.12,0.16,logo_a))
		if t>=2.95:
			var ap:=smoothstep(2.95,3.48,t)
			var a:=Vector2(1000-lerpf(-265,135,ap),c.y+115)
			var b:=a+Vector2(-305,-197)
			draw_line(a,b,Color("#a9b1c5"),9,true)
			draw_colored_polygon(PackedVector2Array([b,b+Vector2(40,-2),b+Vector2(12,38)]),Color("#d3d9e6"))
			draw_colored_polygon(PackedVector2Array([a,a+Vector2(31,-16),a+Vector2(-13,-38),a+Vector2(-22,-12)]),Color("#b5c5df"))
			# Repeat title atop arrow so lettering never becomes obscured.
			draw_string(f,c+Vector2(-w/2,37),"L+V",HORIZONTAL_ALIGNMENT_LEFT,-1,logosize,Color(0.10,0.12,0.16,logo_a))
		var studio_a:=smoothstep(3.75,4.3,t)
		var title:="S T U D I O"
		var sw:=f.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,37).x
		draw_string(f,Vector2(640-sw/2,636),title,HORIZONTAL_ALIGNMENT_LEFT,-1,37,Color(0.91,0.93,0.97,studio_a))
	draw_rect(Rect2(Vector2.ZERO,canvas_size),Color(0,0,0,smoothstep(4.95,5.5,t)))
