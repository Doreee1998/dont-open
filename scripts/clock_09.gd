extends Control
var minutes:=1380.0
var face_light:=1.0
func _draw()->void:
	var center:=size*.5
	var r:=minf(size.x,size.y)*.48
	var font:=ThemeDB.fallback_font
	draw_circle(center,r+1,Color("#33251a"))
	draw_circle(center,r*.94,Color("#17140f"))
	draw_circle(center,r*.87,Color("#c5ae82")*Color(face_light,face_light,face_light,1))
	draw_arc(center,r*.84,0,TAU,64,Color("#736246"),maxf(1,r*.012),true)
	for i in range(60):
		var a:=float(i)*TAU/60.0
		var d:=Vector2(sin(a),-cos(a))
		draw_line(center+d*r*.80,center+d*r*(.71 if i%5==0 else .765),Color("#2d2419"),maxf(1.0,r*(.033 if i%5==0 else .013)),true)
	for n in range(1,13):
		var a:=n*TAU/12.0
		var d:=Vector2(sin(a),-cos(a))
		var fs:=maxi(12,int(r*.24))
		var p:=center+d*r*.57
		var value:=str(n)
		var tw:=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
		draw_string(font,p+Vector2(-tw*.5,fs*.34),value,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color("#201b14"))
	var h:=fposmod(minutes,720.0)*TAU/720.0
	var m:=fposmod(minutes,60.0)*TAU/60.0
	var sec:=fposmod(minutes,1.0)*TAU
	for hand in [[h,.43,.065],[m,.67,.043]]:
		var d:=Vector2(sin(hand[0]),-cos(hand[0]))
		draw_line(center+Vector2(1,2)-d*r*.11,center+d*r*hand[1]+Vector2(1,2),Color(0,0,0,.24),r*.08,true)
		draw_line(center-d*r*.11,center+d*r*hand[1],Color("#211b13"),maxf(2,r*hand[2]),true)
	var sd:=Vector2(sin(sec),-cos(sec))
	draw_line(center-sd*r*.13,center+sd*r*.69,Color("#823e2c"),maxf(1.2,r*.019),true)
	draw_circle(center,r*.06,Color("#302719"))
	draw_arc(center,r*.79,-2.8,-1.0,24,Color(1,.96,.80,.16),maxf(1,r*.015),true)
