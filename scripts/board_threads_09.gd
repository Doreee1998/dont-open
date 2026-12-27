extends Control
var anchors:Dictionary={}
var links:Dictionary={}
func _draw()->void:
	for key in links:
		var a:Dictionary=links[key]
		if not anchors.has(a.a) or not anchors.has(a.b): continue
		var p:Vector2=anchors[a.a]
		var q:Vector2=anchors[a.b]
		var mid:Vector2=(p+q)*.5+Vector2(0,14)
		var pts:=PackedVector2Array([p,mid,q])
		draw_polyline(pts,Color(0,0,0,.36),5.5,true)
		draw_polyline(pts,Color("#a62225") if a.confirmed else Color("#bf816b"),3.0,true)
