extends Control

const NightModel = preload("res://scripts/night.gd")
const ATLAS = preload("res://assets/night_atlas.webp")
const EXTRA_ATLAS = preload("res://assets/night_extra.webp")
const ROOM_SHADER = preload("res://scripts/room.gdshader")
const EYE_SHADER = preload("res://scripts/peephole.gdshader")
const W := 1280.0
const H := 720.0
const INK := Color("#e7dfcf")
const MUTED := Color("#aaa99e")
const GOLD := Color("#c9ad7e")
var night := NightModel.new()
var room := 0
var looking := false
var state := "menu"
var elapsed_view := 0.0
var view: ColorRect
var room_mat: ShaderMaterial
var eye_mat: ShaderMaterial
var shade: ColorRect
var dark_flash: ColorRect
var overlay: Control
var hud: Control
var action_panel: Control
var message_panel: Panel
var message: Label
var room_label: Label
var time_label: Label
var progress_label: Label
var alert_label: Label
var timer_label: Label
var phone_hint: Label
var nav_buttons: Array[Button] = []
var controls: Dictionary = {}
var attack_timer := 0.0
var flicker_left := 0.0
var approach_left := 0.0
var attack_vfx := true
var muted := false
var ambient: AudioStreamPlayer
var phone_audio: AudioStreamPlayer
var audio_players: Dictionary = {}
var previous_seed := -1

func _ready() -> void:
	# A fixed authored landscape viewport; stretch scales controls for different screen sizes.
	room_mat = ShaderMaterial.new()
	room_mat.shader = ROOM_SHADER
	room_mat.set_shader_parameter("atlas_tex", ATLAS)
	eye_mat = ShaderMaterial.new()
	eye_mat.shader = EYE_SHADER
	eye_mat.set_shader_parameter("atlas_tex", ATLAS)
	view = ColorRect.new()
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(view)
	shade = rect_color(self,Rect2(0,0,W,H),Color(0,0,0,0.05))
	dark_flash = rect_color(self,Rect2(0,0,W,H),Color(0,0,0,0))
	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud)
	make_hud()
	overlay = Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	setup_audio()
	show_menu()

func rect_color(parent: Node, box: Rect2, c: Color) -> ColorRect:
	var item := ColorRect.new()
	item.position=box.position
	item.size=box.size
	item.color=c
	item.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(item)
	return item

func label(parent: Node, box: Rect2, value: String, font_size: int, color: Color = INK, align_center: bool = false) -> Label:
	var item := Label.new()
	item.position=box.position
	item.size=box.size
	item.text=value
	item.add_theme_font_size_override("font_size",font_size)
	item.add_theme_color_override("font_color",color)
	item.add_theme_color_override("font_shadow_color",Color(0,0,0,0.85))
	item.add_theme_constant_override("shadow_offset_x",1)
	item.add_theme_constant_override("shadow_offset_y",2)
	item.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	item.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	item.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if align_center else HORIZONTAL_ALIGNMENT_LEFT
	item.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(item)
	return item

func style(bg: Color, border: Color, corner: int = 3) -> StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=bg
	s.border_color=border
	s.set_border_width_all(1)
	s.set_corner_radius_all(corner)
	s.content_margin_left=16
	s.content_margin_right=16
	return s

func panel(parent: Node, box: Rect2, color: Color=Color(0.025,0.026,0.023,0.86)) -> Panel:
	var p:=Panel.new()
	p.position=box.position
	p.size=box.size
	p.add_theme_stylebox_override("panel",style(color,Color(0.61,0.56,0.43,0.25)))
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(p)
	return p

func button(parent: Node, box: Rect2, title: String, callback: Callable, accent: bool=false) -> Button:
	var b:=Button.new()
	b.position=box.position
	b.size=box.size
	b.text=title
	b.add_theme_font_size_override("font_size",20)
	b.add_theme_color_override("font_color",INK)
	b.add_theme_color_override("font_hover_color",Color.WHITE)
	b.add_theme_color_override("font_pressed_color",Color.WHITE)
	b.add_theme_color_override("font_disabled_color",Color("#6c6c66"))
	var base:=Color("#332823") if accent else Color("#20231f")
	b.add_theme_stylebox_override("normal",style(base,Color("#7e5a4b") if accent else Color("#61675b")))
	b.add_theme_stylebox_override("hover",style(base.lightened(0.13),GOLD))
	b.add_theme_stylebox_override("pressed",style(base.lightened(0.24),GOLD))
	b.add_theme_stylebox_override("disabled",style(Color("#161816"),Color("#30332e")))
	b.add_theme_stylebox_override("focus",style(Color(0,0,0,0),GOLD))
	b.focus_mode=Control.FOCUS_NONE
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func make_hud() -> void:
	panel(hud,Rect2(0,0,W,76),Color(0.02,0.023,0.02,0.9))
	room_label=label(hud,Rect2(28,7,380,34),"ПРИХОЖАЯ",26)
	progress_label=label(hud,Rect2(28,38,400,24),"",15,MUTED)
	time_label=label(hud,Rect2(550,5,180,60),"23:00",40,INK,true)
	alert_label=label(hud,Rect2(780,8,330,33),"",16,GOLD)
	timer_label=label(hud,Rect2(780,40,330,25),"",17,MUTED)
	controls.mute=button(hud,Rect2(1140,14,118,48),"ЗВУК",toggle_sound)
	phone_hint=label(hud,Rect2(925,89,325,47),"",18,GOLD,true)
	phone_hint.visible=false
	# Message text is separate from the optical view; no artificial hint over a face.
	message_panel=panel(hud,Rect2(146,473,988,104),Color(0.022,0.022,0.02,0.88))
	message=label(message_panel,Rect2(20,5,948,94),"",22,INK,true)
	action_panel=Control.new()
	action_panel.position=Vector2(16,586)
	action_panel.size=Vector2(1248,63)
	action_panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hud.add_child(action_panel)
	controls.inspect=button(action_panel,Rect2(376,0,496,62),"ПОСМОТРЕТЬ В ГЛАЗОК",look)
	controls.tv=button(action_panel,Rect2(376,0,496,62),"ПОСМОТРЕТЬ НОВОСТИ",watch_tv)
	controls.phone=button(action_panel,Rect2(376,0,496,62),"ВЗЯТЬ ТРУБКУ",answer)
	controls.q1=button(action_panel,Rect2(0,0,250,62),"КТО ВЫ?",func(): ask(0))
	controls.q2=button(action_panel,Rect2(263,0,250,62),"ЧТО СЛУЧИЛОСЬ?",func(): ask(1))
	controls.reject=button(action_panel,Rect2(526,0,350,62),"НЕ ОТКРЫВАТЬ",func(): decide(false))
	controls.open=button(action_panel,Rect2(889,0,359,62),"ОТКРЫТЬ ДВЕРЬ",func(): decide(true),true)
	panel(hud,Rect2(0,654,W,66),Color(0.02,0.02,0.02,0.93))
	nav_buttons.append(button(hud,Rect2(18,660,407,52),"ПРИХОЖАЯ",func(): go(0)))
	nav_buttons.append(button(hud,Rect2(437,660,406,52),"ГОСТИНАЯ",func(): go(1)))
	nav_buttons.append(button(hud,Rect2(855,660,407,52),"ТЕЛЕФОН",func(): go(2)))

func clear_overlay() -> void:
	for c in overlay.get_children():
		overlay.remove_child(c)
		c.queue_free()

func show_menu() -> void:
	state="menu"
	looking=false
	hud.hide()
	clear_overlay()
	set_scene(0,false)
	rect_color(overlay,Rect2(0,0,W,H),Color(0,0,0,0.4))
	rect_color(overlay,Rect2(0,0,665,H),Color(0.011,0.013,0.012,0.77))
	label(overlay,Rect2(64,51,550,30),"НОЯБРЬ 2004  /  23:00",20,GOLD)
	label(overlay,Rect2(60,100,600,185),"DON'T\nOPEN",84,INK)
	label(overlay,Rect2(65,294,540,96),"За дверью может быть человек.\nА может быть — не человек.",27,MUTED)
	button(overlay,Rect2(65,421,486,74),"НАЧАТЬ НОЧЬ",start,true)
	var vfx:=button(overlay,Rect2(65,509,486,56),"ЭФФЕКТЫ НАПАДЕНИЯ: "+("ВКЛ" if attack_vfx else "ВЫКЛ"),func(): attack_vfx=not attack_vfx; show_menu())
	vfx.add_theme_font_size_override("font_size",17)
	label(overlay,Rect2(65,585,530,70),"Alpha 0.1   •   Наушники рекомендуются\nРезкие звуки и пугающие сцены.",17,MUTED)

func start() -> void:
	var run_seed:=int(Time.get_unix_time_from_system()*1000000) ^ randi()
	if run_seed==previous_seed:
		run_seed+=1
	previous_seed=run_seed
	night.reset(run_seed)
	clear_overlay()
	state="playing"
	room=1
	looking=false
	flicker_left=0
	approach_left=0
	dark_flash.color=Color(0,0,0,0)
	hud.show()
	set_scene(room,false)
	set_message("Телевизор передаёт экстренное сообщение. До рассвета нельзя выходить из квартиры.")
	if not muted:
		ambient.play()
	refresh()

func set_message(value:String) -> void:
	message.text=value

func set_scene(cell_index: int, optical: bool) -> void:
	var extra:=cell_index>=9
	var grid_size:=2 if extra else 3
	var i:=cell_index-9 if extra else cell_index
	var cell:=Vector2(i%grid_size,i/grid_size)
	var tex:Texture2D=EXTRA_ATLAS if extra else ATLAS
	var mat:=eye_mat if optical else room_mat
	mat.set_shader_parameter("atlas_tex",tex)
	mat.set_shader_parameter("grid_size",float(grid_size))
	if optical:
		view.material=eye_mat
		eye_mat.set_shader_parameter("cell",cell)
		eye_mat.set_shader_parameter("brightness",1.12)
		eye_mat.set_shader_parameter("approach",0.0)
	else:
		view.material=room_mat
		room_mat.set_shader_parameter("cell",cell)
		room_mat.set_shader_parameter("brightness",1.12)
		room_mat.set_shader_parameter("zoom_value",1.0)

func go(next_room:int) -> void:
	if state!="playing":
		return
	var changed:=next_room!=room or looking
	room=next_room
	looking=false
	flicker_left=0
	approach_left=0
	set_scene(room,false)
	if changed:
		play_effect("step")
	match room:
		0:
			set_message("За дверью кто-то ждёт. Посмотри в глазок." if night.phase=="visitor" else "Дверь заперта. На лестничной площадке тихо.")
		1:
			set_message("По телевизору идут экстренные новости. Возможно, там есть подсказки.")
		2:
			set_message("Телефон звонит. Кто-то пытается связаться с тобой." if night.ring_active else "Старый телефон молчит.")
	refresh()

func look() -> void:
	if state!="playing" or room!=0:
		return
	looking=true
	elapsed_view=0.0
	var idx:=3
	if night.phase=="visitor":
		idx=night.current.image
		night.inspect()
		if night.rng.randf()<0.10:
			flicker_left=night.rng.randf_range(0.6,1.5)
		if night.current.kind!="empty" and night.rng.randf()<0.08:
			approach_left=1.4
		set_message(night.current.intro)
	else:
		set_message("Пустая лестничная площадка. Старое стекло искажает изображение.")
	set_scene(idx,true)
	refresh()

func ask(which:int) -> void:
	if state!="playing" or not looking:
		return
	var text:=night.ask(which)
	if not text.is_empty():
		set_message(text)
		refresh()

func watch_tv() -> void:
	if state!="playing" or room!=1:
		return
	night.clue_tv=true
	play_effect("static")
	set_message("ЭКСТРЕННЫЕ НОВОСТИ: подозреваемые повторяют знакомые фразы, не моргают и путаются в личных воспоминаниях.")
	refresh()

func answer() -> void:
	if state!="playing" or room!=2:
		return
	set_message(night.answer_phone())
	phone_audio.stop()
	refresh()

func decide(allow:bool) -> void:
	if state!="playing" or not looking:
		return
	var result:=night.decide(allow)
	if result=="death":
		begin_attack()
		return
	if result.is_empty():
		return
	play_effect("door")
	looking=false
	set_scene(0,false)
	match result:
		"saved":
			set_message("Человек вошёл и укрылся в квартире. Дверь снова заперта.")
		"closed":
			set_message("Ты оставил дверь запертой. Шаги за ней постепенно стихли.")
		"empty":
			set_message("На лестнице никого. Ты снова запираешь дверь.")
	refresh()

func begin_attack() -> void:
	state="attack"
	looking=false
	hud.hide()
	phone_audio.stop()
	ambient.stop()
	set_scene(12,false)
	attack_timer=0.0
	if attack_vfx:
		play_effect("attack")
	else:
		show_end()

func show_end() -> void:
	state="end"
	looking=false
	hud.hide()
	ambient.stop()
	phone_audio.stop()
	clear_overlay()
	dark_flash.color=Color(0,0,0,0)
	set_scene(0,false)
	rect_color(overlay,Rect2(0,0,W,H),Color(0.005,0.006,0.005,0.90))
	var heading:="ТЫ НЕ ДОЖИЛ ДО УТРА"
	var detail:="Дверь открылась. Не человек."
	if night.ending!="death":
		heading="РАССВЕТ"
		match night.ending:
			"truth": detail="Ты спас людей и собрал обе улики. Теперь знаешь: существа копируют голоса, но не воспоминания."
			"rescue": detail="Ты спас людей и пережил ночь. Тайна ещё не раскрыта."
			"survive": detail="Ты выжил, но слишком многим не смог помочь."
			"alone": detail="Ты никого не впустил. Рассвет пришёл, но за дверью больше не слышно живых."
	label(overlay,Rect2(75,74,1130,45),"DON'T OPEN  /  ALPHA 0.1",20,MUTED,true)
	label(overlay,Rect2(65,135,1150,100),heading,56,Color("#cc8d85") if night.ending=="death" else GOLD,true)
	label(overlay,Rect2(180,252,920,108),detail,27,INK,true)
	label(overlay,Rect2(180,365,920,55),"Спасено: %d   •   Улики: %d / 2" % [night.rescued,int(night.clue_tv)+int(night.clue_call)],24,MUTED,true)
	button(overlay,Rect2(380,452,520,72),"НОВАЯ НОЧЬ",start,true)
	button(overlay,Rect2(380,536,520,60),"В ГЛАВНОЕ МЕНЮ",show_menu)
	label(overlay,Rect2(240,616,800,35),"Следующее прохождение создаст новую последовательность событий.",17,MUTED,true)

func refresh() -> void:
	if state!="playing":
		return
	room_label.text=("ГЛАЗОК" if looking else ["ПРИХОЖАЯ","ГОСТИНАЯ","СПАЛЬНЯ"][room])
	progress_label.text="Спасено: %d    Улики: %d/2" % [night.rescued,int(night.clue_tv)+int(night.clue_call)]
	time_label.text=night.clock()
	alert_label.text="ЗА ДВЕРЬЮ КТО-ТО ЕСТЬ" if night.phase=="visitor" else "КВАРТИРА ЗАПЕРТА"
	if night.phase=="visitor":
		alert_label.text="СТУК У ДВЕРИ"
		timer_label.text="Посетитель ждёт: %02d сек." % int(ceil(night.countdown))
	else:
		timer_label.text="До рассвета ещё есть время"
	phone_hint.visible=night.ring_active
	phone_hint.text="ТЕЛЕФОН ЗВОНИТ  %02d" % maxi(0,int(ceil(night.ring_left)))
	nav_buttons[0].text="НАЗАД В ПРИХОЖУЮ" if looking else "ПРИХОЖАЯ"
	nav_buttons[0].disabled=room==0 and not looking
	nav_buttons[1].disabled=room==1
	nav_buttons[2].disabled=room==2
	nav_buttons[2].text="ТЕЛЕФОН ЗВОНИТ !" if night.ring_active else "ТЕЛЕФОН"
	controls.inspect.visible=room==0 and not looking
	controls.tv.visible=room==1
	controls.phone.visible=room==2
	for key in ["q1","q2","reject","open"]:
		controls[key].visible=looking and night.phase=="visitor"
	controls.q1.disabled=night.asked[0]
	controls.q2.disabled=night.asked[1]
	controls.mute.text="БЕЗ ЗВУКА" if muted else "ЗВУК"

func toggle_sound() -> void:
	muted=not muted
	if muted:
		ambient.stop()
		phone_audio.stop()
		for p in audio_players.values():
			p.stop()
	else:
		if state=="playing":
			ambient.play()
			if night.ring_active:
				phone_audio.play()
	refresh()

func setup_audio() -> void:
	ambient=AudioStreamPlayer.new()
	ambient.stream=preload("res://assets/ambient.ogg")
	ambient.volume_db=-17
	add_child(ambient)
	ambient.finished.connect(func(): if state=="playing" and not muted: ambient.play())
	phone_audio=AudioStreamPlayer.new()
	phone_audio.stream=preload("res://assets/phone.ogg")
	phone_audio.volume_db=-7
	add_child(phone_audio)
	phone_audio.finished.connect(func(): if night.ring_active and state=="playing" and not muted: phone_audio.play())
	for key in ["knock","attack","step","door","static"]:
		var player:=AudioStreamPlayer.new()
		player.stream=load("res://assets/%s.ogg" % key)
		player.volume_db=-9 if key!="attack" else -7
		add_child(player)
		audio_players[key]=player

func play_effect(effect:String) -> void:
	if not muted and audio_players.has(effect):
		audio_players[effect].play()

func _process(delta:float) -> void:
	if state=="attack":
		attack_timer+=delta
		var zoom_value:=1.0+minf(attack_timer*4.1,2.9)
		room_mat.set_shader_parameter("zoom_value",zoom_value)
		room_mat.set_shader_parameter("brightness",maxf(0.25,1.45-attack_timer*0.75))
		dark_flash.color=Color(0.31,0.015,0.01,clampf(attack_timer*0.42,0.0,0.8))
		if attack_timer>=1.15:
			show_end()
		return
	if state!="playing":
		return
	var events:=night.advance(delta,looking)
	for event in events:
		match event:
			"knock":
				play_effect("knock")
				# If checking an empty landing when a new event starts, update it immediately.
				if looking and night.phase=="visitor":
					look()
				elif room==0:
					set_message("Раздался стук. Кто-то ждёт снаружи.")
			"ring":
				if not muted:
					phone_audio.play()
			"ring_end":
				phone_audio.stop()
			"timeout":
				if looking:
					looking=false
					set_scene(0,false)
				set_message("Посетитель ушёл. Ты не успел принять решение.")
			"finish":
				show_end()
				return
	if looking:
		elapsed_view+=delta
		eye_mat.set_shader_parameter("look_time",elapsed_view)
		if flicker_left>0:
			flicker_left-=delta
			eye_mat.set_shader_parameter("brightness",0.40+0.72*absf(sin(elapsed_view*21.0)))
		else:
			eye_mat.set_shader_parameter("brightness",1.12)
		if approach_left>0:
			approach_left-=delta
			eye_mat.set_shader_parameter("approach",sin(clampf(approach_left/1.4,0,1)*PI)*0.55)
		else:
			eye_mat.set_shader_parameter("approach",0.0)
	refresh()
