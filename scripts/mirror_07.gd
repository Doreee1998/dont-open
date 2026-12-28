extends Control
# Irregular hand-drawn Cyrillic, the dark strokes clear the fog instead of glowing red.
const FONT = {
	"А":[[0,1,.5,0,1,1],[.23,.58,.76,.58]],"Б":[[.9,0,0,0,0,1,.72,1,1,.84,.93,.60,.0,.55]],"В":[[0,1,0,0,.63,0,.91,.13,.7,.43,0,.47,.68,.47,.98,.69,.84,.95,0,1]],
	"Г":[[0,1,0,0,1,0]],"Д":[[.15,.86,.28,0,.76,0,.84,.86],[0,1,0,.86,1,.86,1,1]],"Е":[[1,0,0,0,0,1,1,1],[0,.47,.8,.47]],
	"Ж":[[.5,0,.5,1],[0,0,.5,.47,0,1],[1,0,.5,.47,1,1]],"З":[[0,.1,.35,0,.8,.07,.93,.34,.4,.5,.88,.60,.94,.86,.58,1,0,.91]],
	"И":[[0,0,0,1,1,0,1,1]],"Й":[[0,.2,0,1,1,.2,1,1],[.28,0,.5,.12,.73,0]],"К":[[0,0,0,1],[1,0,0,.5,1,1]],"Л":[[0,1,.38,0,.74,0,1,1]],
	"М":[[0,1,0,0,.5,.62,1,0,1,1]],"Н":[[0,0,0,1],[1,0,1,1],[0,.48,1,.48]],"О":[[.5,0,.13,.09,0,.5,.16,.94,.53,1,.88,.86,1,.5,.83,.10,.5,0]],
	"П":[[0,1,0,0,1,0,1,1]],"Р":[[0,1,0,0,.7,0,1,.25,.7,.52,0,.52]],"С":[[1,.12,.65,0,.23,.1,0,.5,.13,.86,.6,1,1,.86]],
	"Т":[[0,0,1,0],[.52,0,.52,1]],"У":[[0,0,.58,.56],[1,0,.55,.7,.22,1]],"Ф":[[.5,0,.5,1],[.5,.18,.1,.28,0,.55,.21,.79,.8,.79,1,.5,.81,.25,.5,.18]],
	"Х":[[0,0,1,1],[1,0,0,1]],"Ц":[[0,0,0,.89,.83,.89,.83,0],[.83,.89,1,.89,1,1]],"Ч":[[0,0,0,.33,.19,.55,1,.55],[1,0,1,1]],
	"Ш":[[0,0,0,1,.5,1,.5,0],[.5,1,1,1,1,0]],"Щ":[[0,0,0,.86,.5,.86,.5,0],[.5,.86,.9,.86,.9,0],[.9,.86,1,.86,1,1]],
	"Ы":[[0,0,0,1,.52,1,.7,.78,.50,.5,0,.5],[1,0,1,1]],"Ь":[[0,0,0,1,.74,1,1,.75,.74,.5,0,.5]],"Э":[[0,.14,.42,0,.84,.2,1,.53,.84,.85,.42,1,0,.83],[.28,.5,1,.5]],
	"Ю":[[0,0,0,1],[0,.5,.42,.5],[.75,0,.43,.13,.4,.5,.49,.89,.75,1,1,.79,1,.21,.75,0]],"Я":[[1,1,1,0,.3,0,0,.22,.25,.5,1,.5],[.54,.5,0,1]],"?":[[.05,.18,.35,0,.8,.08,1,.31,.5,.55,.5,.71],[.5,.94,.5,1]]
}

const LATIN_ALIAS={"A":"А","B":"В","C":"С","E":"Е","H":"Н","K":"К","M":"М","O":"О","P":"Р","T":"Т","X":"Х","Y":"У"}
const LATIN={
	"D":[[0,1,0,0,.56,0,.91,.22,1,.51,.88,.80,.53,1,0,1]],
	"F":[[0,1,0,0,1,0],[0,.47,.8,.47]],
	"G":[[1,.18,.65,0,.22,.1,0,.5,.18,.88,.64,1,1,.78,1,.52,.56,.52]],
	"I":[[0,0,1,0],[.5,0,.5,1],[0,1,1,1]],
	"J":[[0,0,1,0],[.75,0,.75,.78,.52,1,.15,.91,0,.69]],
	"L":[[0,0,0,1,1,1]],
	"N":[[0,1,0,0,1,1,1,0]],
	"Q":[[.5,0,.13,.09,0,.5,.16,.94,.53,1,.88,.86,1,.5,.83,.1,.5,0],[.58,.65,1,1]],
	"R":[[0,1,0,0,.68,0,1,.25,.7,.5,0,.5],[.51,.5,1,1]],
	"S":[[1,.1,.63,0,.2,.1,0,.37,.25,.49,.78,.55,1,.76,.75,.96,.27,1,0,.87]],
	"U":[[0,0,0,.7,.14,.92,.5,1,.87,.91,1,.7,1,0]],
	"V":[[0,0,.48,1,1,0]],
	"W":[[0,0,.22,1,.5,.38,.76,1,1,0]],
	"Z":[[0,0,1,0,0,1,1,1]],
	"'":[[.55,0,.42,.21]],"’":[[.55,0,.42,.21]]
}

var phrase:=""
var ratio:=0.0
var wipe_texture:ImageTexture
func rebuild(value:String)->void:
	if value==phrase and wipe_texture!=null: return
	phrase=value
	var im:=Image.create(640,360,false,Image.FORMAT_RGBA8)
	im.fill(Color(0,0,0,1))
	if not value.is_empty():
		var words:=value.split(" ")
		var rows:PackedStringArray=[""]
		for word in words:
			if rows[-1].length()+word.length()>15 and not rows[-1].is_empty(): rows.append(word)
			else: rows[-1]+=(" " if not rows[-1].is_empty() else "")+word
		var total:=maxi(1,value.replace(" ","").length())
		var at:=0
		for row in range(rows.size()):
			var line:String=rows[row]
			var w:=minf(27,370.0/(float(line.length())*1.30))
			var h:=w*1.40
			var x:=320.0-(w*1.30*line.length())*.5
			var y:=99.0+float(row)*(h+13)
			for i in range(line.length()):
				var key:=line.substr(i,1)
				var strokes:Array=FONT.get(LATIN_ALIAS.get(key,key),LATIN.get(key,[]))
				if not strokes.is_empty():
					var progress:=float(at)/total
					for raw in strokes:
						var last:=Vector2.ZERO
						for j in range(0,raw.size(),2):
							var point:=Vector2(x+float(raw[j])*w+sin(j*2.3+i)*1.1,y+float(raw[j+1])*h+sin(i*1.6)*2.7)
							if j>0: stamp_line(im,last,point,progress,1.85+sin(i*2.17+j)*.45)
							last=point
					at+=1
				x+=w*1.30
	wipe_texture=ImageTexture.create_from_image(im)
func stamp_line(im:Image,a:Vector2,b:Vector2,progress:float,radius:float)->void:
	var steps:=maxi(1,int(a.distance_to(b)*2.6))
	for n in range(steps+1):
		var t:=float(n)/steps
		var c:=a.lerp(b,t)
		c+=Vector2(sin(n*2.4)*.36,cos(n*1.7)*.33)
		for y in range(int(c.y)-4,int(c.y)+5):
			for x in range(int(c.x)-4,int(c.x)+5):
				if x<0 or x>=640 or y<0 or y>=360: continue
				var d:=Vector2(x,y).distance_to(c)
				var v:=1.0-smoothstep(radius*.58,radius+1.15,d)
				if v>im.get_pixel(x,y).g:
					im.set_pixel(x,y,Color(progress,v,0,1))
