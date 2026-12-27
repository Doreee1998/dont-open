extends Control

const NightModel = preload("res://scripts/night.gd")
const ATLAS = preload("res://assets/night_atlas.webp")
const EXTRA_ATLAS = preload("res://assets/night_extra.webp")
const CRT_SHADER = preload("res://scripts/crt.gdshader")
const ROOM_SHADER = preload("res://scripts/room.gdshader")
const EYE_SHADER = preload("res://scripts/peephole.gdshader")
const Story=preload("res://scripts/story_08.gd")
const Preferences=preload("res://scripts/preferences_08.gd")
const Locale=preload("res://scripts/locale_08.gd")
const Intro=preload("res://scenes/studio_intro.tscn")
const CaseBoard=preload("res://scripts/investigation_09.gd")
const ClockFace=preload("res://scripts/clock_09.gd")
const ThreadArt=preload("res://scripts/board_threads_09.gd")
const CORK=preload("res://assets/board_09.webp")
var case_board:=CaseBoard.new()
var board_mode:=0
var board_page:=0
var board_selected:Array[String]=[]
var board_notice:=""
var board_prop:TextureRect
var wall_clock:Control
var board_return:="playing"

var prefs:=Preferences.new()
var music_player:AudioStreamPlayer
var speech_player:AudioStreamPlayer
var music_target:=-60.0
var music_mode:=""
var intro_scene:Control
var sub_speaker:Label
var fear_reason_label:Label
var subtitle_hold:=0.0
var event_context:=false
var fear_seen:=0
var decision_lock:=0.0
var fear_notice_left:=0.0
var autosave_due:=20.0
var power_mix:=1.0
var tune_left:=0.0
var settings_from:="menu"
var settings_tab:=0
var result_recorded:=false
var journal_return:="playing"
var voice_map:Dictionary={}
var archive_video:VideoStreamPlayer
var archive_channel:=-1
var broadcast_next:Button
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
var visitors_a: Texture2D
var visitors_b: Texture2D
var event_atlas: Texture2D
var visitors_c: Texture2D
var attack_atlas: Texture2D
var broadcast_atlas: Texture2D
var kitchen_atlas: Texture2D
var visitors_d: Texture2D
var news_atlas: Texture2D
var bath_atlas: Texture2D
var window_atlas: Texture2D
var fear_atlas: Texture2D
var water_atlas: Texture2D
var phone_atlas: Texture2D
const YardArt=preload("res://scripts/yard_07.gd")
const MirrorArt=preload("res://scripts/mirror_07.gd")
var mirror_writing: Control
var yard_art: Control
var broadcast_time:=0.0
var broadcast_page:=0
var broadcast_lines:Array[String]=[]
var broadcast_text:Label
var broadcast_title:Label
var anomaly_label: Label
var phone_panel: Panel
var phone_panel_title: Label
var phone_digits_label: Label
var phone_digits := ""
var phone_panel_mode := ""
var keypad_buttons: Array[Button] = []
var water_audio: AudioStreamPlayer
var bath_focus := -1
var current_scene_index := 0
var panic_timer := 0.0
var panic_frame := -1
var story_history: Dictionary = {}
var fear_fill: ColorRect
var fear_label: Label
var drip_audio: AudioStreamPlayer
var rustle_due := 10.0
var kitchen_focus := -1
var flies_audio: AudioStreamPlayer
var clock_audio: AudioStreamPlayer
var creak_due := 20.0
var knock_duck := 0.0
var attack_frame := -1
var tv_body: Control
var tv_audio: AudioStreamPlayer
var tv_mat: ShaderMaterial
var tv_screen: ColorRect
var tv_caption: Label
var tv_status: Label
var tv_focus := false
var tv_audio_channel := -1
var room_fade := 0.0
var visual_time := 0.0
var recent_people: Array = []
var last_tv_channel := -1
var music_available := false
var sfx_enabled := true

func _ready() -> void:
	prefs.load_all()
	case_board.load_all()
	Locale.install()
	setup_buses()
	visitors_a=load("res://assets/visitors_a.webp") if ResourceLoader.exists("res://assets/visitors_a.webp") else ATLAS
	visitors_b=load("res://assets/visitors_b.webp") if ResourceLoader.exists("res://assets/visitors_b.webp") else ATLAS
	event_atlas=load("res://assets/events_02.webp") if ResourceLoader.exists("res://assets/events_02.webp") else EXTRA_ATLAS
	visitors_c=load("res://assets/visitors_c.webp") if ResourceLoader.exists("res://assets/visitors_c.webp") else visitors_a
	attack_atlas=load("res://assets/attack_03.webp") if ResourceLoader.exists("res://assets/attack_03.webp") else EXTRA_ATLAS
	broadcast_atlas=load("res://assets/broadcast_03.webp") if ResourceLoader.exists("res://assets/broadcast_03.webp") else EXTRA_ATLAS
	kitchen_atlas=load("res://assets/kitchen_04.webp") if ResourceLoader.exists("res://assets/kitchen_04.webp") else EXTRA_ATLAS
	visitors_d=load("res://assets/visitors_d.webp") if ResourceLoader.exists("res://assets/visitors_d.webp") else visitors_c
	news_atlas=load("res://assets/news_04.webp") if ResourceLoader.exists("res://assets/news_04.webp") else broadcast_atlas
	bath_atlas=load("res://assets/bath_05.webp") if ResourceLoader.exists("res://assets/bath_05.webp") else kitchen_atlas
	window_atlas=load("res://assets/window_05.webp") if ResourceLoader.exists("res://assets/window_05.webp") else kitchen_atlas
	fear_atlas=load("res://assets/fear_05.webp") if ResourceLoader.exists("res://assets/fear_05.webp") else attack_atlas
	water_atlas=load("res://assets/water_06.webp") if ResourceLoader.exists("res://assets/water_06.webp") else kitchen_atlas
	phone_atlas=load("res://assets/phone_06.webp") if ResourceLoader.exists("res://assets/phone_06.webp") else bath_atlas
	var history:=ConfigFile.new()
	if history.load("user://night_history.cfg")==OK:
		recent_people=history.get_value("play","people",[])
		story_history=history.get_value("play","stories",{})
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
	tv_mat=ShaderMaterial.new()
	tv_mat.shader=CRT_SHADER
	tv_mat.set_shader_parameter("broadcast_tex",broadcast_atlas)
	tv_mat.set_shader_parameter("news_tex",news_atlas)
	tv_screen=rect_color(self,Rect2(362,94,550,431),Color.WHITE)
	tv_screen.material=tv_mat
	tv_screen.hide()
	archive_video=VideoStreamPlayer.new()
	archive_video.mouse_filter=Control.MOUSE_FILTER_IGNORE
	archive_video.volume_db=-16
	archive_video.bus="Ambient"
	archive_video.loop=true
	archive_video.hide()
	add_child(archive_video)
	tv_caption=label(self,Rect2(390,454,500,47),"",19,Color("#e9e6d6"),true)
	tv_caption.hide()
	yard_art=YardArt.new()
	yard_art.size=Vector2(W,H)
	yard_art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(yard_art)
	yard_art.hide()
	mirror_writing=MirrorArt.new()
	mirror_writing.size=Vector2(W,H)
	mirror_writing.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(mirror_writing)
	mirror_writing.hide()
	mirror_writing.rebuild("")
	room_mat.set_shader_parameter("wipe_mask",mirror_writing.wipe_texture)
	board_prop=TextureRect.new()
	board_prop.texture=CORK
	board_prop.position=Vector2(840,211)
	board_prop.size=Vector2(164,100)
	board_prop.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	board_prop.stretch_mode=TextureRect.STRETCH_SCALE
	board_prop.modulate=Color(.81,.76,.65,1)
	board_prop.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(board_prop)
	board_prop.hide()
	wall_clock=ClockFace.new()
	wall_clock.position=Vector2(865,75)
	wall_clock.size=Vector2(120,122)
	wall_clock.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(wall_clock)
	wall_clock.hide()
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
	apply_preferences()
	if DisplayServer.get_name()=="headless":
		show_menu()
	else:
		state="intro"
		hud.hide()
		intro_scene=Intro.instantiate()
		add_child(intro_scene)
		intro_scene.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		intro_scene.finished.connect(show_menu)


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
	s.content_margin_left=8
	s.content_margin_right=8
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
	progress_label=label(hud,Rect2(28,38,305,24),"",15,MUTED)
	fear_label=label(hud,Rect2(345,7,190,26),"СТРАХ 0%",16,GOLD)
	rect_color(hud,Rect2(345,38,182,19),Color("#292820"))
	fear_fill=rect_color(hud,Rect2(345,38,0,19),Color("#ba774f"))
	time_label=label(hud,Rect2(550,5,180,60),"23:00",40,INK,true)
	alert_label=label(hud,Rect2(780,8,330,33),"",16,GOLD)
	timer_label=label(hud,Rect2(780,40,330,25),"",17,MUTED)
	controls.mute=button(hud,Rect2(1140,14,118,48),tr("menu.pause"),show_pause)
	controls.journal=button(hud,Rect2(610,87,174,45),"УЛИКИ",show_journal)
	fear_reason_label=label(hud,Rect2(335,76,270,42),"",15,GOLD,true)
	fear_reason_label.hide()
	phone_hint=label(hud,Rect2(925,89,325,47),"",18,GOLD,true)
	phone_hint.visible=false
	anomaly_label=label(hud,Rect2(28,144,580,52),"",19,GOLD)
	anomaly_label.hide()
	tv_status=label(hud,Rect2(28,88,470,46),"",18,GOLD)
	tv_status.hide()
	# Message text is separate from the optical view; no artificial hint over a face.
	message_panel=panel(hud,Rect2(146,473,988,104),Color(0.022,0.022,0.02,0.88))
	sub_speaker=label(message_panel,Rect2(20,3,948,24),"",16,GOLD,true)
	message=label(message_panel,Rect2(18,24,952,78),"",22,INK,true)
	action_panel=Control.new()
	action_panel.position=Vector2(16,586)
	action_panel.size=Vector2(1248,63)
	action_panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hud.add_child(action_panel)
	controls.inspect=button(action_panel,Rect2(112,0,540,62),tr("action.look"),look)
	controls.panel=button(action_panel,Rect2(675,0,450,62),"ЩИТОК И ДОКУМЕНТЫ",inspect_panel)
	controls.tv=button(action_panel,Rect2(0,0,310,62),"СМОТРЕТЬ ТЕЛЕВИЗОР",watch_tv)
	controls.tv_power=button(action_panel,Rect2(319,0,298,62),"ВЫКЛЮЧИТЬ",toggle_tv)
	controls.tv_channel=button(action_panel,Rect2(626,0,304,62),"СМЕНИТЬ КАНАЛ",next_channel)
	controls.board=button(action_panel,Rect2(939,0,309,62),"ДОСКА УЛИК",show_board)
	controls.board_spot=button(hud,Rect2(838,209,167,103),"",show_board)
	controls.clock_spot=button(hud,Rect2(864,77,122,121),"",show_clock)
	for b in [controls.board_spot,controls.clock_spot]:
		for kind in ["normal","hover","pressed","focus","disabled"]: b.add_theme_stylebox_override(kind,style(Color(0,0,0,0),Color(0,0,0,0)))
	controls.phone=button(action_panel,Rect2(0,0,270,62),"СНЯТЬ ТРУБКУ",answer)
	controls.phone_q1=button(action_panel,Rect2(279,0,192,62),"КТО ЭТО?",func(): phone_query(0))
	controls.phone_q2=button(action_panel,Rect2(480,0,248,62),"ЧТО СЛУЧИЛОСЬ?",func(): phone_query(1))
	controls.dial_help=button(action_panel,Rect2(737,0,205,62),"НАБРАТЬ",show_keypad)
	controls.phone_log=button(action_panel,Rect2(951,0,297,62),"ЖУРНАЛ ЗВОНКОВ",show_phone_log)
	for key in ["phone","phone_q1","phone_q2","dial_help","phone_log"]: controls[key].add_theme_font_size_override("font_size",17)
	controls.q1=button(action_panel,Rect2(0,0,148,62),"КТО ВЫ?",func(): ask(0))
	controls.q2=button(action_panel,Rect2(156,0,217,62),"ЧТО СЛУЧИЛОСЬ?",func(): ask(1))
	controls.q3=button(action_panel,Rect2(381,0,208,62),"ПОЧЕМУ КО МНЕ?",func(): ask(2))
	controls.q4=button(action_panel,Rect2(597,0,198,62),"ЧТО ПУГАЕТ?",func(): ask(3))
	controls.reject=button(action_panel,Rect2(803,0,215,62),tr("action.reject"),func(): decide(false))
	controls.open=button(action_panel,Rect2(1026,0,222,62),tr("action.open"),func(): decide(true),true)
	controls.kitchen_light=button(action_panel,Rect2(0,0,302,62),"СВЕТ",switch_kitchen)
	controls.kitchen_cup=button(action_panel,Rect2(314,0,302,62),"КРУЖКА",func(): inspect_kitchen(0))
	controls.kitchen_sink=button(action_panel,Rect2(628,0,302,62),"РАКОВИНА",func(): inspect_kitchen(1))
	controls.kitchen_window=button(action_panel,Rect2(942,0,306,62),"ОКНО",func(): inspect_kitchen(2))
	controls.bath_mirror=button(action_panel,Rect2(0,0,300,62),"ЗЕРКАЛО",func(): inspect_bath(0))
	controls.bath_tub=button(action_panel,Rect2(310,0,295,62),"ВАННА",func(): inspect_bath(1))
	controls.bath_tap=button(action_panel,Rect2(615,0,295,62),"КРАН",func(): inspect_bath(2))
	controls.bath_action=button(action_panel,Rect2(920,0,328,62),"ДЕЙСТВИЕ",bath_action,true)
	controls.kitchen_tap=button(hud,Rect2(936,390,310,60),"ЗАКРЫТЬ КРАН",close_kitchen_tap,true)
	panel(hud,Rect2(0,654,W,66),Color(0.02,0.02,0.02,0.93))
	nav_buttons.append(button(hud,Rect2(12,660,242,52),"ПРИХОЖАЯ",func(): go(0)))
	nav_buttons.append(button(hud,Rect2(266,660,242,52),"ГОСТИНАЯ",func(): go(1)))
	nav_buttons.append(button(hud,Rect2(520,660,242,52),"ТЕЛЕФОН",func(): go(2)))
	nav_buttons.append(button(hud,Rect2(774,660,242,52),"КУХНЯ",func(): go(3)))
	nav_buttons.append(button(hud,Rect2(1028,660,240,52),"ВАННАЯ",func(): go(4)))
	for nav in nav_buttons: nav.add_theme_font_size_override("font_size",18)
	for key in ["q1","q2","q3","q4","reject","open"]: controls[key].add_theme_font_size_override("font_size",16)
	tv_body=Control.new()
	tv_body.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hud.add_child(tv_body)
	controls.tv_back=button(tv_body,Rect2(27,143,228,54),"НАЗАД",watch_tv)
	# Hit zones are placed over the actual two knobs on the photograph.
	controls.body_channel=body_knob(Rect2(975,396,98,77),next_channel)
	controls.body_power=body_knob(Rect2(978,480,92,68),toggle_tv)
	label(tv_body,Rect2(1077,398,180,74),"КАНАЛ",17,GOLD)
	controls.body_power_label=label(tv_body,Rect2(1077,477,189,73),"ПИТАНИЕ",17,GOLD)
	phone_panel=panel(hud,Rect2(340,115,600,350),Color(0.025,0.025,0.023,0.98))
	phone_panel_title=label(phone_panel,Rect2(24,8,470,40),"",23,GOLD)
	button(phone_panel,Rect2(493,8,94,44),"×",close_phone_panel)
	phone_digits_label=label(phone_panel,Rect2(22,56,556,56),"",23,INK,true)
	for i in range(10):
		var n:=str(i)
		var b:=button(phone_panel,Rect2(22+(i%5)*112,120+(i/5)*53,104,47),n,func(): add_digit(n))
		keypad_buttons.append(b)
	keypad_buttons.append(button(phone_panel,Rect2(22,226,160,48),"СТЕРЕТЬ",func(): phone_digits=""; update_digits()))
	keypad_buttons.append(button(phone_panel,Rect2(191,226,387,48),"ПОЗВОНИТЬ",call_number,true))
	keypad_buttons.append(button(phone_panel,Rect2(22,283,132,48),"02 • СЛУЖБА",func(): quick_dial("02")))
	keypad_buttons.append(button(phone_panel,Rect2(163,283,132,48),"21 • СОСЕДКА",func(): quick_dial("21")))
	keypad_buttons.append(button(phone_panel,Rect2(304,283,132,48),"47 • ЖЭК",func(): quick_dial("47")))
	keypad_buttons.append(button(phone_panel,Rect2(445,283,133,48),"00 • ???",func(): quick_dial("00")))
	for b in keypad_buttons: b.add_theme_font_size_override("font_size",16)
	phone_panel.hide()
	tv_body.hide()

func body_knob(box:Rect2,callback:Callable) -> Button:
	var b:=button(tv_body,box,"",callback)
	b.add_theme_stylebox_override("normal",style(Color(0.1,0.08,0.03,0.05),Color(0.80,0.68,0.42,0.52),30))
	b.add_theme_stylebox_override("hover",style(Color(0.8,0.67,0.4,0.13),GOLD,30))
	b.add_theme_stylebox_override("pressed",style(Color(0.8,0.67,0.4,0.23),GOLD,30))
	b.add_theme_stylebox_override("disabled",style(Color(0,0,0,0),Color(0.6,0.55,0.45,0.19),30))
	return b

func clear_overlay() -> void:
	for c in overlay.get_children():
		overlay.remove_child(c)
		c.queue_free()

func show_menu() -> void:
	state="menu"
	mirror_writing.hide()
	close_phone_panel()
	looking=false
	tv_focus=false
	tv_screen.hide()
	tv_caption.hide()
	stop_audio()
	hud.hide()
	clear_overlay()
	set_scene(0,false)
	dark_flash.color=Color(0,0,0,0)
	set_music("menu")
	rect_color(overlay,Rect2(0,0,W,H),Color(0,0,0,0.25))
	rect_color(overlay,Rect2(0,0,697,H),Color(0.011,0.013,0.012,0.87))
	label(overlay,Rect2(57,38,610,32),"L+V STUDIO   •   НОЯБРЬ 2004",18,GOLD)
	label(overlay,Rect2(53,75,620,165),"DON'T
OPEN",73,INK)
	label(overlay,Rect2(57,246,602,71),"Не каждый голос за дверью — человек.",23,MUTED)
	var c:=prefs.read_checkpoint()
	var resume_available:=not c.is_empty()
	if resume_available:
		button(overlay,Rect2(57,329,596,60),tr("menu.continue"),continue_game,true)
		button(overlay,Rect2(57,397,596,55),tr("menu.new"),start)
	else:
		button(overlay,Rect2(57,352,596,72),tr("menu.new"),start,true)
	button(overlay,Rect2(57,465,290,58),tr("menu.settings"),func(): open_settings("menu"))
	button(overlay,Rect2(363,465,290,58),tr("menu.rules"),show_rules).add_theme_font_size_override("font_size",17)
	button(overlay,Rect2(57,531,290,58),tr("menu.endings"),show_endings).add_theme_font_size_override("font_size",17)
	button(overlay,Rect2(363,531,290,58),tr("menu.about"),show_about)
	label(overlay,Rect2(57,614,596,60),"Alpha 0.9   •   Наушники рекомендуются
Содержит тревожные сцены и резкие звуки.",16,MUTED)

func summary_screen(title:String, from_menu:bool=true) -> void:
	clear_overlay()
	rect_color(overlay,Rect2(0,0,W,H),Color(0.012,0.016,0.015,0.91))
	panel(overlay,Rect2(83,36,1114,645),Color(0.027,0.031,0.028,0.98))
	label(overlay,Rect2(112,48,1056,57),title,31,INK)
	if from_menu: button(overlay,Rect2(984,603,177,52),tr("menu.back"),show_menu)

func show_rules() -> void:
	state="menu_panel"
	summary_screen(tr("menu.rules"))
	label(overlay,Rect2(125,123,1030,449),"• До утра оставайся в квартире. Стучат люди и двойники.
• Вглядись в глазок, задай как минимум два вопроса — сравни факты.
• Настоящие люди помнят своё прошлое; двойники путают детали.
• Телевизор, телефон и квартира содержат связанные улики.
• Неправильный отказ повышает страх. Спасение и новые сведения помогают успокоиться.
• Закрой вызвавший аномалию кран, сотри надпись — один раз за ночь.
• Журнал сохраняет только то, что уже удалось узнать; пауза останавливает ночь.
• На страхе 100% или при открытии двери существу ночь проиграна.",24,INK)

func show_about() -> void:
	state="menu_panel"
	summary_screen("DON'T OPEN  /  L+V STUDIO")
	label(overlay,Rect2(125,130,1025,350),"Оригинальный психологический хоррор
Липовая улица, дом №17, квартира №46.

Ноябрь 2004 года. Город погружён во тьму.
Никогда не полагайся лишь на лицо за дверью.

История, персонажи и стилизованные телепередачи вымышлены.
Alpha 0.9 • Работает офлайн.",26,INK)

func show_endings() -> void:
	state="menu_panel"
	summary_screen(tr("menu.endings"))
	for i in range(Story.ENDINGS.keys().size()):
		var key:String=Story.ENDINGS.keys()[i]
		var unlocked:=prefs.endings.has(key)
		var y:=117+(i/2)*108
		var x:=122+(i%2)*535
		panel(overlay,Rect2(x,y,510,91),Color(0.08,0.085,0.074,1))
		label(overlay,Rect2(x+17,y+5,475,45),Story.ENDINGS[key][0] if unlocked else "НЕ ОТКРЫТО",22,GOLD if unlocked else MUTED)
		label(overlay,Rect2(x+17,y+47,475,35),("Пройдено: %d"%int(prefs.endings[key])) if unlocked else "Продолжай исследовать ночь",16,MUTED)

func show_pause() -> void:
	if state!="playing" or night.phase=="panic_pending": return
	state="paused"
	hud.hide()
	suspend_audio(true)
	summary_screen(tr("menu.pause"),false)
	label(overlay,Rect2(125,127,1030,65),"Ночь остановлена  •  "+night.clock(),25,GOLD,true)
	button(overlay,Rect2(365,228,550,70),tr("pause.resume"),resume_pause,true)
	button(overlay,Rect2(365,309,550,63),tr("menu.settings"),func(): open_settings("paused"))
	button(overlay,Rect2(365,383,550,63),tr("journal.title"),show_journal)
	button(overlay,Rect2(365,457,550,63),tr("pause.save"),func(): save_checkpoint(); show_menu())
	label(overlay,Rect2(200,564,880,45),"Текущее состояние ночи сохраняется локально.",18,MUTED,true)

func resume_pause() -> void:
	clear_overlay()
	state="playing"
	hud.show()
	suspend_audio(false)
	sync_audio()
	refresh()

func open_settings(origin:String) -> void:
	settings_from=origin
	settings_tab=0
	render_settings()

func settings_back() -> void:
	prefs.save()
	if settings_from=="paused":
		state="playing"
		show_pause()
	else: show_menu()

func setting_slider(key:String, title:String, y:float, minv:float=0,maxv:float=1,step:float=.05)->void:
	label(overlay,Rect2(142,y,315,52),title,22,INK)
	var bar:=HSlider.new()
	bar.min_value=minv
	bar.max_value=maxv
	bar.step=step
	bar.value=float(prefs.values[key])
	bar.position=Vector2(462,y+10)
	bar.size=Vector2(545,36)
	overlay.add_child(bar)
	var amount:=label(overlay,Rect2(1018,y,126,52),str(int(bar.value)) if key=="text_size" else "%d%%"%roundi(bar.value*100),21,GOLD,true)
	bar.value_changed.connect(func(value:float):
		prefs.values[key]=int(value) if key=="text_size" else value
		amount.text=str(int(value)) if key=="text_size" else "%d%%"%roundi(value*100)
		apply_preferences()
		prefs.save()
	)

func setting_check(key:String,title:String,y:float)->void:
	var b:=button(overlay,Rect2(142,y,1002,57),title+"   •   "+("ВКЛ" if prefs.values[key] else "ВЫКЛ"),func():
		prefs.values[key]=not prefs.values[key]
		apply_preferences()
		prefs.save()
		render_settings()
	)
	b.add_theme_font_size_override("font_size",22)

func render_settings() -> void:
	state="settings"
	summary_screen(tr("menu.settings"),false)
	var tabs:=["settings.audio","settings.language","settings.access"]
	for i in range(3):
		var idx:=i
		button(overlay,Rect2(142+i*336,111,320,51),tr(tabs[i]),func(): settings_tab=idx; render_settings(),idx==settings_tab)
	match settings_tab:
		0:
			setting_slider("master","Общая громкость",181)
			setting_slider("music","Музыка",251)
			setting_slider("voices","Голоса",321)
			setting_slider("ambient","Окружение",391)
			setting_slider("sfx","Эффекты",461)
		1:
			label(overlay,Rect2(142,204,1000,140),"Русский  •  выбран
Другие языки появятся после готовой локализации.",26,INK,true)
		2:
			setting_check("subtitles","Субтитры озвученных реплик",177)
			setting_check("captions","Расширенные звуковые подсказки",243)
			setting_slider("text_size","Размер текста",313,18,25,1)
			setting_slider("opacity","Непрозрачность панели",372,.55,1,.05)
			setting_check("contrast","Повышенный контраст",431)
			setting_check("reduced","Меньше вспышек, движения и резких звуков",497)
	button(overlay,Rect2(963,605,181,53),tr("menu.back"),settings_back)

func show_journal() -> void:
	if state not in ["playing","paused"]: return
	journal_return=state
	state="journal"
	hud.hide()
	suspend_audio(true)
	summary_screen(tr("journal.title"),false)
	var scroll:=ScrollContainer.new()
	scroll.position=Vector2(125,125)
	scroll.size=Vector2(1030,456)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	overlay.add_child(scroll)
	var rows:=VBoxContainer.new()
	rows.custom_minimum_size.x=1008
	rows.add_theme_constant_override("separation",15)
	scroll.add_child(rows)
	if night.journal.is_empty():
		var empty:=Label.new()
		empty.text="Пока нет записей. Проверяй телевизор, телефон, записки и вопросы посетителям."
		empty.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		empty.add_theme_font_size_override("font_size",23)
		rows.add_child(empty)
	else:
		for line in night.journal:
			var row:=Label.new()
			row.text=line
			row.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			row.add_theme_font_size_override("font_size",int(prefs.values.text_size))
			row.add_theme_color_override("font_color",INK)
			rows.add_child(row)
	button(overlay,Rect2(963,605,181,53),tr("menu.back"),func():
		if journal_return=="paused":
			state="playing"
			show_pause()
		else: resume_pause()
	)

func save_checkpoint() -> void:
	sync_case()
	if state not in ["playing","paused"] or night.phase not in ["waiting","visitor","incident"]: return
	prefs.write_checkpoint({"night":night.snapshot(),"room":room,"looking":looking,"kitchen_focus":kitchen_focus,"bath_focus":bath_focus,"tv_focus":tv_focus})

func continue_game() -> void:
	var data:=prefs.read_checkpoint()
	if data.is_empty() or not night.restore(data.get("night",{})):
		prefs.clear_checkpoint()
		show_menu()
		return
	clear_overlay()
	stop_audio()
	music_target=-60.0
	state="playing"
	room=clampi(int(data.get("room",1)),0,4)
	if int(data.get("room",1))==5: room=1
	looking=bool(data.get("looking",false)) and room==0
	kitchen_focus=int(data.get("kitchen_focus",-1))
	bath_focus=int(data.get("bath_focus",-1))
	tv_focus=bool(data.get("tv_focus",false))
	close_phone_panel()
	hud.show()
	result_recorded=false
	decision_lock=0.0
	tune_left=0.0
	subtitle_hold=0.0
	event_context=false
	power_mix=1.0 if night.tv_on else 0.0
	autosave_due=20.0
	fear_seen=night.fear_revision
	if looking:
		look()
	else:
		var cell:=room
		match room:
			1: cell=34 if tv_focus else 1
			2: cell=phone_scene()
			3: cell=61 if kitchen_focus<0 else [63,77 if night.kitchen_tap else 62,window_cell()][kitchen_focus]
			4: cell=bath_scene()
		set_scene(cell,false)
		set_message("Ночь продолжается. "+night.clock())
	if not muted:
		ambient.play()
		sync_audio()
	refresh()

func start() -> void:
	sync_case()
	prefs.clear_checkpoint()
	result_recorded=false
	decision_lock=0.0
	tune_left=0.0
	subtitle_hold=0.0
	event_context=false
	power_mix=1.0
	fear_seen=0
	autosave_due=20.0
	music_target=-60.0
	var run_seed:=int(Time.get_unix_time_from_system()*1000000) ^ randi()
	if run_seed==previous_seed:
		run_seed+=1
	previous_seed=run_seed
	night.reset(run_seed,recent_people,story_history)
	story_history.merge(night.story_variants,true)
	var names:Array=[]
	for v in night.deck:
		if v.kind not in ["empty","incident"]: names.append(v.image)
	# Avoid visitors from the immediately preceding night when possible, even after a restart.
	recent_people=names
	var history:=ConfigFile.new()
	history.set_value("play","people",recent_people)
	history.set_value("play","stories",story_history)
	history.save("user://night_history.cfg")
	clear_overlay()
	state="playing"
	close_phone_panel()
	room=1
	looking=false
	tv_focus=false
	kitchen_focus=-1
	bath_focus=-1
	rustle_due=10.0
	panic_timer=0.0
	room_fade=0.0
	visual_time=0.0
	creak_due=night.rng.randf_range(13.0,29.0)
	knock_duck=0.0
	tv_audio_channel=-1
	stop_audio()
	flicker_left=0
	approach_left=0
	dark_flash.color=Color(0,0,0,0)
	hud.show()
	set_scene(room,false)
	set_message("Липовая, дом 17, квартира 46. В городе погас свет. Телевизор предупреждает: не выходите из квартиры до рассвета.")
	if not muted:
		ambient.play()
		sync_audio()
	refresh()
	save_checkpoint()

func set_message(value:String,speaker:String="") -> void:
	if event_context and subtitle_hold>0.0 and (speaker.is_empty() or speech_player.playing): return
	if speaker.is_empty() and is_instance_valid(speech_player): speech_player.stop()
	message.text=value
	sub_speaker.text=speaker
	message.position.y=7 if speaker.is_empty() else 25
	message.size.y=94 if speaker.is_empty() else 77
	message_panel.show()
	subtitle_hold=clampf(float(value.length())/18.0+1.4,2.3,12.0) if not speaker.is_empty() else 0.0
	if not speaker.is_empty():
		night.note("heard_"+str(value.hash()),speaker+": "+value)
		play_voice(value)
		if speech_player.playing and not prefs.values.subtitles:
			message_panel.hide()


func set_scene(cell_index: int, optical: bool) -> void:
	current_scene_index=cell_index
	var grid_size:=3
	var i:=cell_index
	var tex:Texture2D=ATLAS
	if cell_index==1:
		grid_size=2
		i=0
		tex=broadcast_atlas
	elif cell_index>=81:
		grid_size=2
		i=cell_index-81
		tex=phone_atlas
	elif cell_index>=77:
		grid_size=2
		i=cell_index-77
		tex=water_atlas
	elif cell_index>=73:
		grid_size=2
		i=cell_index-73
		tex=fear_atlas
	elif cell_index>=69:
		grid_size=2
		i=cell_index-69
		tex=window_atlas
	elif cell_index>=65:
		grid_size=2
		i=cell_index-65
		tex=bath_atlas
	elif cell_index>=61:
		grid_size=2
		i=cell_index-61
		tex=kitchen_atlas
	elif cell_index>=52:
		i=cell_index-52
		tex=visitors_d
	elif cell_index>=44:
		grid_size=2
		i=cell_index-44
		tex=attack_atlas
	elif cell_index>=35:
		i=cell_index-35
		tex=visitors_c
	elif cell_index>=31:
		grid_size=2
		i=cell_index-31
		tex=event_atlas
	elif cell_index>=22:
		i=cell_index-22
		tex=visitors_b
	elif cell_index>=13:
		i=cell_index-13
		tex=visitors_a
	elif cell_index>=9:
		grid_size=2
		i=cell_index-9
		tex=EXTRA_ATLAS
	var cell:=Vector2(i%grid_size,i/grid_size)
	var mat:=eye_mat if optical else room_mat
	mat.set_shader_parameter("atlas_tex",tex)
	mat.set_shader_parameter("grid_size",float(grid_size))
	if optical:
		view.material=eye_mat
		eye_mat.set_shader_parameter("cell",cell)
		eye_mat.set_shader_parameter("brightness",1.10)
		eye_mat.set_shader_parameter("approach",0.0)
	else:
		view.material=room_mat
		room_mat.set_shader_parameter("cell",cell)
		room_mat.set_shader_parameter("brightness",1.06)
		room_mat.set_shader_parameter("zoom_value",1.0)
		room_mat.set_shader_parameter("shake",0.0)
		room_mat.set_shader_parameter("living_room",cell_index==1)
		room_mat.set_shader_parameter("tv_lit",night.tv_on)
		room_mat.set_shader_parameter("kitchen_sink",cell_index in [62,77])
		room_mat.set_shader_parameter("fear_level",float(night.fear)/100.0 if state=="playing" else 0.0)
		room_mat.set_shader_parameter("floor_visible",cell_index in [0,1,2,61,65])
		room_mat.set_shader_parameter("window_view",cell_index>=69 and cell_index<=72)
		room_mat.set_shader_parameter("rain_view",1 if cell_index==1 else (2 if cell_index==61 else (3 if cell_index in [69,70,71,72] else 0)))
		room_mat.set_shader_parameter("water_view",cell_index if cell_index in [77,78,79] else 0)
		room_mat.set_shader_parameter("mirror_steam",1.0 if cell_index in [66,67] else 0.0)
		if cell_index not in [66,67]: room_mat.set_shader_parameter("wipe_alpha",0.0)
		room_mat.set_shader_parameter("kitchen_flow",cell_index==61 and night.kitchen_tap)
		room_mat.set_shader_parameter("phone_ring",cell_index==81 and night.ring_active)
		mirror_writing.visible=state=="playing" and room==4 and bath_focus==0 and night.mirror_left>0
		if cell_index in [61,62,63,64,77]:
			apply_kitchen_light()
	yard_art.visible=state=="playing" and cell_index in [69,70,71,72]
	yard_art.mode=1 if cell_index in [69,70,71,72] else 0
	wall_clock.visible=state=="playing" and cell_index==1
	board_prop.visible=wall_clock.visible
	update_crt()

func update_archive() -> void:
	if not is_instance_valid(archive_video): return
	var candidate:int=night.tv_channel if state=="playing" and room==1 and tv_focus and night.tv_on and night.tv_fault_left<=0 and night.fear<60 else -1
	if candidate==archive_channel: return
	archive_channel=candidate
	archive_video.stop()
	tv_mat.set_shader_parameter("archive_active",false)
	var names:Dictionary={1:"culture",4:"documentary"}
	if not names.has(candidate): return
	var path:String="res://assets/archives/"+names[candidate]+".ogv"
	if not ResourceLoader.exists(path): return
	archive_video.stream=load(path)
	archive_video.play()
	tv_mat.set_shader_parameter("archive_tex",archive_video.get_video_texture())
	tv_mat.set_shader_parameter("archive_active",true)

func update_crt() -> void:
	update_archive()
	var show:=state=="playing" and room==1
	tv_screen.visible=show and (tv_focus or night.tv_on or power_mix>0.01)
	tv_caption.visible=show and tv_focus and night.tv_on and night.tv_fault_left<=0
	if show:
		tv_screen.position=Vector2(362,94) if tv_focus else Vector2(1109,353)
		tv_screen.size=Vector2(550,431) if tv_focus else Vector2(114,136)
		tv_mat.set_shader_parameter("powered",night.tv_on)
		tv_mat.set_shader_parameter("bulletin",false)
		tv_mat.set_shader_parameter("channel",2 if night.tv_fault_left>0 else night.tv_channel)
		tv_mat.set_shader_parameter("news_frame",NightModel.NEWS_FRAMES[night.news_index])
		match night.tv_channel:
			0: tv_caption.text="НОВОСТИ  •  ПРЯМОЙ ЭФИР"
			1: tv_caption.text="АРХИВ  •  1978"
			2: tv_caption.text=""
			3: tv_caption.text="ЭКСТРЕННОЕ СООБЩЕНИЕ"
			4: tv_caption.text="АРХИВ • 1978"
			5: tv_caption.text="ПРОГНОЗ ПОГОДЫ"

func go(next_room:int) -> void:
	if state!="playing" or night.phase=="panic_pending" or next_room<0 or next_room>4: return
	var changed:=next_room!=room or looking or tv_focus or kitchen_focus>=0 or bath_focus>=0
	room=next_room
	if changed:
		speech_player.stop()
		subtitle_hold=0.0
	close_phone_panel()
	looking=false
	tv_focus=false
	kitchen_focus=-1
	bath_focus=-1
	flicker_left=0
	approach_left=0
	set_scene(65 if room==4 else (61 if room==3 else (phone_scene() if room==2 else room)),false)
	# The apartment is quiet: transitions must NEVER play any knock-like cue.
	if changed: room_fade=0.20
	match room:
		0:
			set_message("На площадке слышно движение. Посмотри в глазок." if night.phase in ["visitor","incident"] else "Дверь заперта. На лестничной площадке тихо.")
		1:
			set_message("Телевизор работает. Можно смотреть, менять канал или выключить его." if night.tv_on else "Телевизор выключен. В тишине слышен дождь.")
		2:
			set_message("Телефон звонит. Кто-то пытается связаться с тобой." if night.ring_active else ("Трубка снята." if night.phone_off_hook else "Старый телефон молчит. Можно позвонить."))
		3:
			set_message("На кухне пахнет сыростью. В раковине посуда, на столе кружка." if night.kitchen_light_on else "На кухне темно. Нащупай выключатель.")
		4:
			set_message("Из крана слышен шум воды. Проверь раковину." if night.bath_tap>0 else ("По стеклу будто кто-то провёл пальцем. Посмотри в зеркало." if night.mirror_left>0 else "Старая ванная. В кране капает вода. Зеркало потемнело от времени."))
	sync_audio()
	refresh()


func window_cell() -> int:
	if night.window_stage==0: return 69
	if night.window_stage==1: return 69 if sin(visual_time*3.1)>0 else 70
	if night.window_kind=="погоня": return 69+night.window_stage
	return 70 if night.window_kind in ["тьма","наблюдатель"] else 69

func switch_kitchen() -> void:
	if room!=3 or state!="playing" or night.phase=="panic_pending": return
	var lit:=night.kitchen_switch()
	play_effect("electric")
	apply_kitchen_light()
	set_message("Лампочка снова загорелась." if lit else "Свет погас. Мухи у мусора продолжают жужжать.")
	refresh()

func inspect_kitchen(place:int) -> void:
	if state!="playing" or room!=3 or night.phase=="panic_pending": return
	if kitchen_focus==place:
		kitchen_focus=-1
		set_scene(61,false)
		set_message("Ты снова осматриваешь кухню.")
	elif not night.kitchen_light_on and place!=2:
		set_message(night.kitchen_search(place))
	else:
		kitchen_focus=place
		var ids:=[63,77 if night.kitchen_tap else 62,window_cell()]
		set_scene(ids[place],false)
		if place==0: play_effect("cup")
		if place==2 and night.window_stage>=2: night.clue_window=true
		set_message(night.window_caption() if place==2 and night.window_stage>0 else (night.kitchen_search(place) if night.kitchen_light_on else "В темноте через окно видно пустой двор."))
	sync_audio()
	refresh()

func apply_kitchen_light() -> void:
	if room!=3 or state!="playing": return
	if kitchen_focus==2:
		room_mat.set_shader_parameter("brightness",1.06)
		return
	var value:=1.06 if night.kitchen_light_on else 0.18
	if night.kitchen_flicker>0.0 and not prefs.values.reduced:
		# A slow irregular dimming rather than intense full-screen flashes.
		value=0.38+0.60*absf(sin(visual_time*3.7))
	room_mat.set_shader_parameter("brightness",value)

func bath_scene() -> int:
	if bath_focus==0: return 67 if night.mirror_left>0 and night.fear_tier>=2 else 66
	if bath_focus==1: return 68
	if bath_focus==2: return 79 if night.bath_tap==2 else (78 if night.bath_tap==1 else 80)
	return 65

func inspect_bath(place:int) -> void:
	if state!="playing" or room!=4 or night.phase=="panic_pending": return
	if bath_focus==place:
		bath_focus=-1
		set_message("Ты отводишь взгляд. В ванной сыро и холодно.")
	else:
		bath_focus=place
		match place:
			0:
				if night.mirror_left>0:
					night.clue_mirror=true
					set_message("На стекле проступают слова. Их можно стереть.")
				else: set_message("В старом зеркале отражается пустая комната.")
			1: set_message("Растрескавшаяся эмаль. За шторкой тихо.")
			2: set_message("Из крана течёт тёмно-красная жидкость." if night.bath_tap==2 else ("Вода течёт, хотя ты не открывал кран." if night.bath_tap==1 else "Ржавый кран закрыт. Можно проверить воду."))
	set_scene(bath_scene(),false)
	sync_audio()
	refresh()

func bath_action() -> void:
	if room!=4 or state!="playing": return
	if bath_focus==0:
		set_message(night.wipe_mirror())
		play_effect("bath_lure")
	elif bath_focus==2:
		set_message(night.toggle_bath_tap())
		play_effect("receiver")
	set_scene(bath_scene(),false)
	sync_audio()
	refresh()

func close_kitchen_tap() -> void:
	if room!=3 or not night.kitchen_tap: return
	set_message(night.close_kitchen_tap())
	if kitchen_focus==1: set_scene(62,false)
	sync_audio()
	refresh()

func look() -> void:
	if state!="playing" or room!=0 or night.phase=="panic_pending":
		return
	looking=true
	elapsed_view=0.0
	var idx:=3
	if night.phase in ["visitor","incident"]:
		idx=night.current.image
		night.inspect()
		if night.rng.randf()<0.16:
			flicker_left=night.rng.randf_range(0.6,1.5)
		if night.phase=="visitor" and night.current.kind!="empty" and night.rng.randf()<0.14:
			approach_left=1.4
		set_message(night.current.intro+(" В чужих голосах слышится странное эхо." if night.phase=="incident" else ""),"Посетитель" if night.phase=="visitor" and night.current.kind!="empty" else "")
	else:
		set_message("Пустая лестничная площадка. Старое стекло искажает изображение.")
	set_scene(idx,true)
	refresh()

func ask(which:int) -> void:
	if state!="playing" or not looking:
		return
	var text:=night.ask(which)
	if not text.is_empty():
		set_message(text,night.current.name if night.asked[0] else "Посетитель")
		refresh()

func watch_tv() -> void:
	if state!="playing" or room!=1: return
	if tv_focus:
		tv_focus=false
		set_scene(1,false)
		set_message("Ты отвёл взгляд от телевизора.")
	else:
		tv_focus=true
		set_scene(34,false)
		set_message(night.tv_read(),"Телевизор")
	refresh()

func toggle_tv() -> void:
	if state!="playing" or room!=1: return
	var on:=night.tv_toggle()
	play_effect("tv_switch")
	set_message(night.tv_read() if on and tv_focus else ("Телевизор включён." if on else "Щелчок. Экран погас."))
	room_mat.set_shader_parameter("tv_lit",on)
	update_crt()
	sync_audio()
	refresh()

func next_channel() -> void:
	if state!="playing" or room!=1 or not night.tv_on or night.tv_fault_left>0 or tune_left>0: return
	tune_left=0.65
	play_effect("static")
	set_message(night.tv_next(),"Телевизор")
	if not tv_focus:
		tv_focus=true
		set_scene(34,false)
	update_crt()
	sync_audio()
	refresh()

func phone_scene() -> int:
	return 84 if night.phone_off_hook and night.fear_tier>=3 else (82 if night.phone_off_hook else 81)

func answer() -> void:
	if state!="playing" or room!=2: return
	close_phone_panel()
	if night.phone_off_hook:
		night.hang_up()
		play_effect("receiver")
		set_message("Трубка положена. Телефон снова может принимать звонки.")
	else:
		set_message(night.answer_phone(),night.phone_identity if not night.phone_identity.is_empty() else "Телефон")
		phone_audio.stop()
		phone_sound()
	set_scene(phone_scene(),false)
	refresh()

func phone_sound() -> void:
	play_effect("phone_anomaly" if night.phone_last_kind in ["whisper","echo"] else ("dialtone" if night.phone_last_kind in ["dialtone","busy"] else "receiver"))

func phone_query(which:int) -> void:
	if state!="playing" or room!=2 or not night.phone_off_hook: return
	close_phone_panel()
	set_message(night.phone_query(which),night.phone_identity if not night.phone_identity.is_empty() else "Телефон")
	phone_sound()
	refresh()

func dial_phone(number:String) -> void:
	if state!="playing" or room!=2 or not night.phone_off_hook: return
	close_phone_panel()
	set_message(night.dial(number),night.phone_identity if not night.phone_identity.is_empty() else "Телефон")
	set_scene(phone_scene(),false)
	phone_sound()
	refresh()

func close_phone_panel() -> void:
	if is_instance_valid(phone_panel): phone_panel.hide()
	phone_panel_mode=""
	if state=="playing" and room==2 and current_scene_index==83: set_scene(phone_scene(),false)

func show_keypad() -> void:
	if state!="playing" or room!=2 or not night.phone_off_hook: return
	phone_panel_mode="dial"
	phone_panel_title.text="НАБРАТЬ НОМЕР"
	phone_digits=""
	update_digits()
	phone_digits_label.size=Vector2(556,56)
	for b in keypad_buttons: b.show()
	phone_panel.show()
	set_scene(83,false)

func update_digits() -> void:
	phone_digits_label.text=phone_digits if not phone_digits.is_empty() else "— —"

func add_digit(digit:String) -> void:
	if phone_digits.length()>=2: return
	phone_digits+=digit
	play_effect("receiver")
	update_digits()

func call_number() -> void:
	if phone_digits.length()==2: dial_phone(phone_digits)

func quick_dial(number:String) -> void:
	phone_digits=number
	call_number()

func show_phone_log() -> void:
	if state!="playing" or room!=2: return
	if phone_panel_mode=="log":
		close_phone_panel()
		return
	phone_panel_mode="log"
	phone_panel_title.text="ЖУРНАЛ • ПРОПУЩЕНО %d"%night.missed_calls
	for b in keypad_buttons: b.hide()
	phone_digits_label.size=Vector2(556,275)
	var rows:Array=night.phone_history.slice(maxi(0,night.phone_history.size()-7))
	phone_digits_label.text="Звонков пока нет." if rows.is_empty() else "
".join(rows)
	phone_panel.show()

func decide(allow:bool) -> void:
	if state!="playing" or not looking or decision_lock>0.0:
		return
	if allow and night.phase=="visitor" and night.current.kind!="empty" and not (night.asked[0] and night.asked[1]):
		set_message("Сначала спроси, кто это, и что произошло. Сравни детали.")
		return
	decision_lock=0.45
	var result:=night.decide(allow)
	if result=="death":
		begin_attack()
		return
	if result.is_empty():
		return
	if night.phase=="panic_pending":
		update_crt()
		sync_audio()
	if allow: play_effect("door")
	looking=false
	set_scene(0,false)
	match result:
		"saved":
			set_message("Человек вошёл, с облегчением выдохнул. Ты снова запираешь дверь.")
		"closed","human_rejected":
			set_message("Ты оставил дверь запертой.")
		"empty":
			set_message("На лестнице никого. Ты снова запираешь дверь.")
	refresh()
	save_checkpoint()

func begin_attack() -> void:
	prefs.clear_checkpoint()
	state="attack"
	mirror_writing.hide()
	close_phone_panel()
	looking=false
	hud.hide()
	stop_audio()
	set_scene(44,false)
	attack_timer=0.0
	attack_frame=0
	if attack_vfx and not prefs.values.reduced:
		play_effect("attack")
	else:
		show_end()

func begin_panic() -> void:
	prefs.clear_checkpoint()
	state="panic"
	mirror_writing.hide()
	close_phone_panel()
	looking=false
	hud.hide()
	stop_audio()
	panic_timer=0.0
	panic_frame=0
	set_scene(73,false)
	dark_flash.color=Color(0,0,0,0)
	if not attack_vfx or prefs.values.reduced: show_end()

func show_end() -> void:
	sync_case()
	prefs.clear_checkpoint()
	if not result_recorded:
		prefs.unlock(night.ending)
		result_recorded=true
	show_broadcast()

func show_broadcast() -> void:
	state="broadcast"
	mirror_writing.hide()
	yard_art.hide()
	hud.hide()
	stop_audio()
	clear_overlay()
	dark_flash.color=Color(0,0,0,0)
	set_scene(34,false)
	rect_color(overlay,Rect2(0,0,W,H),Color(0.006,0.011,0.012,0.28))
	broadcast_lines=night.morning_report()
	broadcast_page=-1
	broadcast_time=0.0
	set_music("news")
	# News is displayed within photographed CRT; subtitles remain outside it for readability.
	tv_screen.show()
	tv_screen.position=Vector2(362,94)
	tv_screen.size=Vector2(550,431)
	tv_mat.set_shader_parameter("powered",true)
	tv_mat.set_shader_parameter("channel",0)
	tv_mat.set_shader_parameter("news_frame",3)
	tv_mat.set_shader_parameter("power_mix",1.0)
	tv_mat.set_shader_parameter("bulletin",true)
	broadcast_title=label(overlay,Rect2(382,100,510,42),"МЕСТНЫЕ НОВОСТИ  •  06:00",19,Color("#e2e8d7"),true)
	panel(overlay,Rect2(107,522,1066,118),Color(0.018,0.022,0.022,0.96))
	broadcast_text=label(overlay,Rect2(127,525,1026,112),"В эфире — утренний выпуск.",24,INK,true)
	broadcast_next=button(overlay,Rect2(72,650,540,58),"ПРОПУСТИТЬ ЗАСТАВКУ",next_broadcast,true)
	button(overlay,Rect2(668,650,540,58),"ИТОГИ НОЧИ",show_results)

func next_broadcast() -> void:
	if state!="broadcast": return
	speech_player.stop()
	broadcast_page+=1
	broadcast_time=0
	if broadcast_page>=broadcast_lines.size():
		show_results()
		return
	broadcast_text.text=broadcast_lines[broadcast_page]
	broadcast_next.text="СЛЕДУЮЩИЙ СЮЖЕТ"
	if broadcast_page==0:
		music_target=-60.0
		play_voice(broadcast_lines[0])
	broadcast_title.text="МЕСТНЫЕ НОВОСТИ  •  06:0"+str(int(broadcast_page==2))
	tv_mat.set_shader_parameter("news_frame",[3,0,3][broadcast_page])

func show_results() -> void:
	state="end"
	if not result_recorded:
		prefs.unlock(night.ending)
		result_recorded=true
	prefs.clear_checkpoint()
	mirror_writing.hide()
	yard_art.hide()
	close_phone_panel()
	looking=false
	hud.hide()
	stop_audio()
	set_music("dawn")
	clear_overlay()
	dark_flash.color=Color(0,0,0,0)
	set_scene(0,false)
	rect_color(overlay,Rect2(0,0,W,H),Color(0.005,0.006,0.005,0.92))
	var heading:="ТЫ НЕ ДОЖИЛ ДО УТРА"
	var detail:="Дверь открылась. Не человек."
	match night.ending:
		"secret":
			heading="РАССВЕТ • СИГНАЛ ПРЕРВАН"
			detail="Ты сопоставил архив, звонок и записку. Контрольная линия №46 остановлена."
		"panic":
			heading="ТЫ НЕ ВЫДЕРЖАЛ"
			detail="Страх поглотил тебя. Квартира погрузилась во тьму."
		"truth":
			heading="РАССВЕТ • СИГНАЛ 46"
			detail="Все семеро спасены. Улики помогли раскрыть связь двойников с подземным сигналом."
		"rescue":
			heading="РАССВЕТ • ВСЕ СПАСЕНЫ"
			detail="Ты спас всех посетителей-людей. Но источник голосов остаётся неизвестным."
		"partial_truth":
			heading="РАССВЕТ • ГОРЬКАЯ ПРАВДА"
			detail="Ты спас часть людей и помог раскрыть причину аномалии."
		"survive":
			heading="РАССВЕТ • ВЫЖИВШИЕ"
			detail="Утро наступило. Некоторые соседи выжили благодаря тебе."
		"alone":
			heading="РАССВЕТ • ОДИНОЧЕСТВО"
			detail="Ты остался один. Никто из посетителей не получил помощи."
	label(overlay,Rect2(75,45,1130,36),"DON'T OPEN  /  ALPHA 0.9",19,MUTED,true)
	label(overlay,Rect2(65,88,1150,85),heading,44,Color("#cc8d85") if night.ending in ["death","panic"] else GOLD,true)
	label(overlay,Rect2(144,176,992,96),detail,26,INK,true)
	label(overlay,Rect2(90,272,1100,50),"Спасено: %d / 7  •  Потеряно: %d  •  Улики: %d / 7" % [night.rescued,night.rejected,night.clue_count()],25,MUTED,true)
	var saved_text:="Спасены: "+(", ".join(night.rescued_names) if not night.rescued_names.is_empty() else "—")
	var lost_text:="Не спасены: "+(", ".join(night.lost_names) if not night.lost_names.is_empty() else "—")
	label(overlay,Rect2(120,326,1040,72),saved_text,21,INK,true)
	label(overlay,Rect2(120,399,1040,72),lost_text,21,MUTED,true)
	button(overlay,Rect2(380,479,520,68),"НОВАЯ НОЧЬ",start,true)
	button(overlay,Rect2(380,557,520,58),"В ГЛАВНОЕ МЕНЮ",show_menu)
	label(overlay,Rect2(240,626,800,38),"Следующая ночь изменит посетителей, роли и события.",17,MUTED,true)

func refresh() -> void:
	if state!="playing": return
	room_label.text=("ГЛАЗОК" if looking else ["ПРИХОЖАЯ","ГОСТИНАЯ","СПАЛЬНЯ","КУХНЯ","ВАННАЯ"][room])
	progress_label.text="Спасено: %d    Улики: %d/7" % [night.rescued,night.clue_count()]
	fear_label.text="СТРАХ %d%%"%night.fear
	if fear_seen!=night.fear_revision:
		fear_seen=night.fear_revision
		fear_reason_label.text=("%+d%%  "%night.fear_change)+night.fear_reason
		fear_reason_label.show()
		fear_notice_left=4.5
	fear_fill.size.x=182.0*float(night.fear)/100.0
	fear_fill.color=Color("#b94c3c") if night.fear>=75 else (Color("#b88751") if night.fear>=25 else Color("#76806a"))
	time_label.text=night.clock()
	alert_label.text="СТУК У ДВЕРИ" if night.phase=="visitor" else ("ШУМ В ПОДЪЕЗДЕ" if night.phase=="incident" else "КВАРТИРА ЗАПЕРТА")
	timer_label.text="Посетитель ждёт: %02d сек." % int(ceil(night.countdown)) if night.phase=="visitor" else ("Событие за дверью: %02d сек." % int(ceil(night.countdown)) if night.phase=="incident" else "До рассвета ещё есть время")
	anomaly_label.visible=night.hint_left>0 and not looking and night.phase!="panic_pending"
	anomaly_label.text=night.anomaly_hint
	phone_hint.visible=night.ring_active
	phone_hint.text="ТЕЛЕФОН ЗВОНИТ  %02d" % maxi(0,int(ceil(night.ring_left)))
	tv_status.visible=room==1
	tv_status.text=("ТЕЛЕВИЗОР  /  "+NightModel.CHANNELS[night.tv_channel]) if night.tv_on else "ТЕЛЕВИЗОР  /  ВЫКЛЮЧЕН"
	if night.tv_fault_left>0: tv_status.text="ТЕЛЕВИЗОР  /  СБОЙ СИГНАЛА"
	nav_buttons[0].text="НАЗАД" if looking else "ПРИХОЖАЯ"
	nav_buttons[0].disabled=room==0 and not looking
	nav_buttons[1].disabled=room==1
	nav_buttons[1].text="ГОСТИНАЯ  •  ТВ" if night.tv_on else "ГОСТИНАЯ"
	nav_buttons[2].disabled=room==2
	nav_buttons[2].text="ТЕЛЕФОН ЗВОНИТ !" if night.ring_active else "ТЕЛЕФОН"
	nav_buttons[3].disabled=room==3 and kitchen_focus<0
	nav_buttons[3].text="НАЗАД" if room==3 and kitchen_focus>=0 else "КУХНЯ"
	nav_buttons[4].disabled=room==4 and bath_focus<0
	nav_buttons[4].text="НАЗАД" if room==4 and bath_focus>=0 else ("ВАННАЯ • ШУМ" if night.bath_tap>0 or night.mirror_left>0 else "ВАННАЯ")
	controls.bath_mirror.visible=room==4
	controls.bath_tub.visible=room==4
	controls.bath_mirror.text="ОТВЕСТИ ВЗГЛЯД" if bath_focus==0 else "ЗЕРКАЛО"
	controls.bath_tub.text="НАЗАД" if bath_focus==1 else "ВАННА"
	controls.bath_tap.visible=room==4
	controls.bath_tap.text="НАЗАД" if bath_focus==2 else "КРАН"
	controls.bath_action.visible=room==4 and bath_focus in [0,2]
	controls.bath_action.text="СТЕРЕТЬ НАДПИСЬ" if bath_focus==0 else ("ЗАКРЫТЬ КРАН" if night.bath_tap>0 else "ОТКРЫТЬ КРАН")
	controls.bath_action.disabled=bath_focus==0 and night.mirror_left<=0
	controls.kitchen_tap.visible=room==3 and night.kitchen_tap
	controls.kitchen_tap.disabled=night.phase=="panic_pending"
	controls.inspect.visible=room==0 and not looking
	controls.panel.visible=room==0 and not looking
	controls.panel.text="ПАПКА У ЩИТКА • НОВОЕ" if night.clue_panel and night.index>=5 and not night.case_cards.has("history_"+str(night.history_document)) else "ЩИТОК И ДОКУМЕНТЫ"
	for key in ["kitchen_light","kitchen_cup","kitchen_sink","kitchen_window"]: controls[key].visible=room==3
	controls.kitchen_light.text="ВЫКЛЮЧИТЬ СВЕТ" if night.kitchen_light_on else "ВКЛЮЧИТЬ СВЕТ"
	controls.kitchen_cup.text="НАЗАД" if kitchen_focus==0 else "КРУЖКА"
	controls.kitchen_sink.text="НАЗАД" if kitchen_focus==1 else "РАКОВИНА"
	controls.kitchen_window.text="НАЗАД" if kitchen_focus==2 else "ОКНО"
	for key in ["tv","tv_power","tv_channel","board","board_spot","clock_spot"]: controls[key].visible=room==1 and not tv_focus
	wall_clock.visible=room==1 and not tv_focus
	board_prop.visible=wall_clock.visible
	wall_clock.minutes=night.game_minutes()
	wall_clock.face_light=.86 if night.tv_on else .70
	wall_clock.queue_redraw()
	sync_case()
	tv_body.visible=room==1 and tv_focus
	controls.body_channel.disabled=not night.tv_on or night.tv_fault_left>0 or tune_left>0
	controls.body_power_label.text="ВЫКЛЮЧИТЬ" if night.tv_on else "ВКЛЮЧИТЬ"
	var tall:=message.text.length()>170 or int(prefs.values.text_size)>24
	message_panel.size.y=141 if tall else 104
	message_panel.position.y=(649 if tv_focus else 577)-message_panel.size.y
	message.size.y=message_panel.size.y-message.position.y-7
	message.add_theme_font_size_override("font_size",mini(int(prefs.values.text_size),22) if message.text.length()>205 else (mini(int(prefs.values.text_size),24) if tv_focus else int(prefs.values.text_size)))
	controls.tv.text="НАЗАД ОТ ТЕЛЕВИЗОРА" if tv_focus else "СМОТРЕТЬ ТЕЛЕВИЗОР"
	controls.tv_power.text="ВЫКЛЮЧИТЬ" if night.tv_on else "ВКЛЮЧИТЬ"
	controls.tv_channel.disabled=not night.tv_on or night.tv_fault_left>0 or tune_left>0
	for key in ["phone","phone_q1","phone_q2","dial_help","phone_log"]: controls[key].visible=room==2
	controls.phone.text="ПОЛОЖИТЬ ТРУБКУ" if night.phone_off_hook else "СНЯТЬ ТРУБКУ"
	controls.dial_help.disabled=not night.phone_off_hook
	controls.phone_q1.disabled=not night.phone_off_hook or night.phone_q[0]==""
	controls.phone_q2.disabled=not night.phone_off_hook or night.phone_q[1]==""
	controls.phone_q1.text="КТО ЭТО? •" if night.phone_questions[0] else "КТО ЭТО?"
	controls.phone_q2.text="ЧТО СЛУЧИЛОСЬ? •" if night.phone_questions[1] else "ЧТО СЛУЧИЛОСЬ?"
	for key in ["q1","q2","q3","q4","reject","open"]: controls[key].visible=looking and night.phase=="visitor"
	# Revisiting a response is possible; it never changes what was said.
	controls.q1.text="КТО ВЫ?  •" if night.asked[0] else "КТО ВЫ?"
	controls.q2.text="ЧТО СЛУЧИЛОСЬ?  •" if night.asked[1] else "ЧТО СЛУЧИЛОСЬ?"
	controls.q3.text="ПОЧЕМУ КО МНЕ?  •" if night.asked[2] else "ПОЧЕМУ КО МНЕ?"
	controls.q4.text="ЧТО ПУГАЕТ?  •" if night.asked[3] else "ЧТО ПУГАЕТ?"
	controls.mute.text=tr("menu.pause")
	action_panel.visible=night.phase!="panic_pending"
	if night.phase=="panic_pending":
		alert_label.text="СВЕТ ПОГАС"
		timer_label.text="Страх достиг предела"
		tv_body.hide()
		close_phone_panel()
		for nav in nav_buttons: nav.disabled=true

	if controls.open.visible:
		controls.open.disabled=decision_lock>0.0 or (night.current.kind!="empty" and not (night.asked[0] and night.asked[1]))
	controls.journal.disabled=night.phase=="panic_pending"

func setup_buses() -> void:
	for bus in ["Music","Voices","Ambient","SFX"]:
		if AudioServer.get_bus_index(bus)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.get_bus_count()-1,bus)
	for voice_bus in ["DoorVoice","PhoneVoice"]:
		if AudioServer.get_bus_index(voice_bus)<0:
			AudioServer.add_bus()
			var i:=AudioServer.get_bus_count()-1
			AudioServer.set_bus_name(i,voice_bus)
			AudioServer.set_bus_send(i,"Voices")
			var low:=AudioEffectLowPassFilter.new()
			low.cutoff_hz=1750.0 if voice_bus=="DoorVoice" else 3200.0
			AudioServer.add_bus_effect(i,low)
			var high:=AudioEffectHighPassFilter.new()
			high.cutoff_hz=115.0 if voice_bus=="DoorVoice" else 275.0
			AudioServer.add_bus_effect(i,high)
	var master:=AudioServer.get_bus_index("Master")
	if AudioServer.get_bus_effect_count(master)==0:
		var limiter:=AudioEffectLimiter.new()
		limiter.ceiling_db=-1.0
		AudioServer.add_bus_effect(master,limiter)

func volume_db(value:float)->float:
	return -80.0 if value<=.001 else linear_to_db(value)

func apply_preferences() -> void:
	for pair in [["Master","master"],["Music","music"],["Voices","voices"],["Ambient","ambient"],["SFX","sfx"]]:
		var bus:=AudioServer.get_bus_index(pair[0])
		if bus>=0: AudioServer.set_bus_volume_db(bus,volume_db(float(prefs.values[pair[1]]))-(3.0 if pair[0]=="Master" else 0.0))
	if is_instance_valid(message_panel):
		message_panel.add_theme_stylebox_override("panel",style(Color(0.012,0.015,0.014,float(prefs.values.opacity)),Color("#6b695c") if prefs.values.contrast else Color(0.45,0.43,0.36,.36),7))
		message.add_theme_font_size_override("font_size",int(prefs.values.text_size))
		message.add_theme_color_override("font_color",Color.WHITE if prefs.values.contrast else INK)
	if is_instance_valid(room_mat): room_mat.set_shader_parameter("reduced_effects",float(prefs.values.reduced))
	if is_instance_valid(tv_mat): tv_mat.set_shader_parameter("reduced_effects",float(prefs.values.reduced))
	attack_vfx=not prefs.values.reduced

func suspend_audio(on:bool) -> void:
	if is_instance_valid(archive_video): archive_video.paused=on
	for p in [ambient,phone_audio,tv_audio,clock_audio,flies_audio,drip_audio,water_audio,speech_player]:
		if is_instance_valid(p): p.stream_paused=on
	for p in audio_players.values(): p.stream_paused=on

func set_music(which:String) -> void:
	if not is_instance_valid(music_player): return
	if music_mode!=which or not music_player.playing:
		music_player.stop()
		music_mode=which
		music_player.stream=stream_or("res://assets/"+which+"_08.ogg")
		if music_player.stream is AudioStreamOggVorbis: music_player.stream.loop=which=="menu"
		music_player.volume_db=-32.0
		if music_player.stream and not muted: music_player.play()
	music_target=-5.0 if which=="menu" else -7.0

func play_voice(value:String) -> void:
	if not is_instance_valid(speech_player): return
	speech_player.stop()
	var clip:String=voice_map.get(value,"")
	if clip.is_empty() or muted: return
	var stream:=stream_or("res://assets/voice09/"+clip+".ogg","res://assets/voice08/"+clip+".ogg")
	if stream==null: return
	speech_player.stream=stream
	speech_player.bus="DoorVoice" if state=="playing" and looking else ("PhoneVoice" if state=="playing" and room==2 else "Voices")
	speech_player.volume_db=-5 if speech_player.bus=="DoorVoice" else -3
	speech_player.play()
	subtitle_hold=maxf(subtitle_hold,stream.get_length()+0.20)

func stop_audio() -> void:
	suspend_audio(false)
	if is_instance_valid(speech_player): speech_player.stop()
	if is_instance_valid(ambient): ambient.stop()
	if is_instance_valid(phone_audio): phone_audio.stop()
	if is_instance_valid(tv_audio): tv_audio.stop()
	if is_instance_valid(clock_audio): clock_audio.stop()
	if is_instance_valid(flies_audio): flies_audio.stop()
	if is_instance_valid(drip_audio): drip_audio.stop()
	if is_instance_valid(water_audio): water_audio.stop()
	tv_audio_channel=-1
	for p in audio_players.values(): p.stop()

func toggle_sound() -> void:
	muted=not muted
	if muted: stop_audio()
	else:
		if state=="playing":
			ambient.play()
			sync_audio()
	refresh()

func stream_or(path:String,fallback:String="") -> AudioStream:
	if ResourceLoader.exists(path): return load(path)
	if not fallback.is_empty() and ResourceLoader.exists(fallback): return load(fallback)
	return null

func setup_audio() -> void:
	music_player=AudioStreamPlayer.new()
	music_player.bus="Music"
	add_child(music_player)
	speech_player=AudioStreamPlayer.new()
	speech_player.bus="Voices"
	add_child(speech_player)
	voice_map={Story.PHONE_INTRO:"phone_intro",Story.PHONE_ORIGIN:"phone_origin",Story.PHONE_SAFETY:"phone_safety",Story.PHONE_SECRET:"phone_secret"}
	for entry in Story.ENDINGS.values(): voice_map[entry[1]]=entry[2]
	voice_map["Свет у вас горит? Я с верхнего этажа."]="older_f_0"
	voice_map["Анна Николаевна Соколова. Сын отвёз меня домой утром и уехал в область. Мне 69, работаю: бывшая воспитательница."]="older_f_1"
	voice_map["На лестнице вдруг услышала его голос, хотя он далеко."]="older_f_2"
	voice_map["Сын только что поднялся со мной, теперь ждёт внизу."]="older_f_3"
	voice_map["Можно поговорить? Только не молчите."]="young_f_0"
	voice_map["Соня Котова. Я ехала к подруге, она в другом городе на практике. Мне 25, работаю: студентка медучилища."]="young_f_1"
	voice_map["Её голос прозвучал из незнакомой квартиры."]="young_f_2"
	voice_map["Подруга встретила меня у подъезда и ушла купить хлеб."]="young_f_3"
	voice_map["Не пугайтесь, я с соседней улицы."]="young_m_0"
	voice_map["Дмитрий Чернов. Брат увёз мою собаку на дачу ещё вчера. Мне 30, работаю: водитель."]="young_m_1"
	voice_map["Во дворе услышал её лай прямо из пустой машины."]="young_m_2"
	voice_map["Собака шла со мной, я оставил её возле подъезда."]="young_m_3"
	voice_map["Сосед, это ненормально. Слышите?"]="older_m_0"
	voice_map["Аркадий Сафонов. Дежурил у гаражей, сменщик забрал фонарь на рассвете. Мне 62, работаю: сторож."]="older_m_1"
	voice_map["В запертой будке вдруг загорелся свет и позвал меня."]="older_m_2"
	voice_map["Я сам включил тот фонарь перед уходом из будки."]="older_m_3"
	ambient=AudioStreamPlayer.new()
	ambient.stream=stream_or("res://assets/rain_02.ogg","res://assets/ambient.ogg")
	ambient.volume_db=-22
	ambient.bus="Ambient"
	add_child(ambient)
	ambient.finished.connect(func(): if state=="playing" and not muted: ambient.play())
	phone_audio=AudioStreamPlayer.new()
	phone_audio.stream=stream_or("res://assets/phone_02.ogg","res://assets/phone.ogg")
	phone_audio.volume_db=-12
	phone_audio.bus="SFX"
	add_child(phone_audio)
	phone_audio.finished.connect(func(): if night.ring_active and state=="playing" and not muted: phone_audio.play())
	tv_audio=AudioStreamPlayer.new()
	tv_audio.bus="Ambient"
	add_child(tv_audio)
	tv_audio.finished.connect(func(): if state=="playing" and not muted and night.tv_on and tv_audio.stream!=null: tv_audio.play())
	clock_audio=AudioStreamPlayer.new()
	clock_audio.stream=stream_or("res://assets/clock_03.ogg")
	clock_audio.bus="Ambient"
	add_child(clock_audio)
	clock_audio.finished.connect(func(): if state=="playing" and not muted: clock_audio.play())
	flies_audio=AudioStreamPlayer.new()
	flies_audio.stream=stream_or("res://assets/flies_04.ogg")
	flies_audio.volume_db=-17
	flies_audio.bus="Ambient"
	add_child(flies_audio)
	flies_audio.finished.connect(func(): if state=="playing" and not muted and room==3: flies_audio.play())
	drip_audio=AudioStreamPlayer.new()
	drip_audio.stream=stream_or("res://assets/drip_05.ogg")
	drip_audio.volume_db=-9
	drip_audio.bus="Ambient"
	add_child(drip_audio)
	drip_audio.finished.connect(func(): if state=="playing" and not muted and room==4: drip_audio.play())
	water_audio=AudioStreamPlayer.new()
	water_audio.stream=stream_or("res://assets/water_06.ogg","res://assets/drip_05.ogg")
	water_audio.bus="Ambient"
	add_child(water_audio)
	water_audio.finished.connect(func(): if state=="playing" and not muted and (night.bath_tap>0 or night.kitchen_tap): water_audio.play())
	music_available=ResourceLoader.exists("res://assets/tv_archive.ogg")
	var names:Dictionary={"knock":"knock_03","attack":"scream_03","creak":"creak_03","door":"door_02","static":"switch_channel","tv_switch":"tv_switch","fight":"fight","chase":"chase","shadow":"shadow","dialtone":"dialtone","breath":"breath","receiver":"receiver","cup":"cup_04","electric":"electric_04","rustle":"rustle_05","cry_male":"cry_male_05","cry_female":"cry_female_05","plea_0":"plea_0_05","plea_1":"plea_1_05","plea_2":"plea_2_05","plea_3":"breath","plea_4":"breath","plea_5":"breath","bath_lure":"bath_lure_06","phone_anomaly":"phone_anomaly_06","yard_cry":"cry_male_05"}
	var fallbacks:Dictionary={"knock":"knock","attack":"attack","door":"door","static":"static","tv_switch":"static","bath_lure":"shadow","phone_anomaly":"breath"}
	for key in names:
		var player:=AudioStreamPlayer.new()
		var fallback: String=fallbacks.get(key,"")
		player.stream=stream_or("res://assets/%s.ogg"%names[key],"res://assets/%s.ogg"%fallback if not fallback.is_empty() else "")
		player.volume_db=-12 if key!="attack" else -9
		player.bus="Voices" if key.begins_with("plea_") else "SFX"
		add_child(player)
		audio_players[key]=player

func sync_audio() -> void:
	if muted or state!="playing": return
	ambient.volume_db=(-9 if room==2 else (-14 if room==0 else -12))-(8.0 if knock_duck>0 else 0.0)
	clock_audio.volume_db=(-5 if room==1 else -18)-(8.0 if knock_duck>0 else 0.0)
	if not clock_audio.playing and clock_audio.stream!=null: clock_audio.play()
	phone_audio.volume_db=-9 if room==2 else -22
	if room==3 and not flies_audio.playing and flies_audio.stream!=null: flies_audio.play()
	elif room!=3 and flies_audio.playing: flies_audio.stop()
	flies_audio.volume_db=(-9 if kitchen_focus==1 else -20)-(10.0 if knock_duck>0 else 0.0)
	if room==4 and night.bath_tap==0 and not drip_audio.playing and drip_audio.stream!=null: drip_audio.play()
	elif (room!=4 or night.bath_tap>0) and drip_audio.playing: drip_audio.stop()
	drip_audio.volume_db=-5 if bath_focus==1 else -10
	var water_active:=night.bath_tap>0 or night.kitchen_tap
	if water_active and not water_audio.playing and water_audio.stream!=null: water_audio.play()
	elif not water_active and water_audio.playing: water_audio.stop()
	water_audio.volume_db=(-8 if (room==4 and night.bath_tap>0) or (room==3 and night.kitchen_tap) else -23)-(8 if knock_duck>0 else 0)
	if night.ring_active and not phone_audio.playing: phone_audio.play()
	elif not night.ring_active and phone_audio.playing: phone_audio.stop()
	if not night.tv_on:
		tv_audio.stop()
		tv_audio_channel=-1
	else:
		var effective_channel:=2 if night.tv_fault_left>0 else night.tv_channel
		if tv_audio_channel!=effective_channel:
			tv_audio.stop()
			tv_audio_channel=effective_channel
			tv_audio.stream=stream_or("res://assets/tv_archive.ogg") if effective_channel==1 and music_available else stream_or("res://assets/tv_noise.ogg","res://assets/static.ogg")
			if tv_audio.stream!=null: tv_audio.play()
		tv_audio.volume_db=((-9 if effective_channel==1 else -19) if room==1 else (-29 if effective_channel==1 else -35))-(10.0 if knock_duck>0 else 0.0)
		if night.tv_fault_left>0: tv_audio.volume_db=(-3 if room==1 else -22)-(10.0 if knock_duck>0 else 0.0)

func play_effect(effect:String) -> void:
	if muted or not audio_players.has(effect): return
	var player: AudioStreamPlayer=audio_players[effect]
	if player.stream==null: return
	player.pitch_scale=1.0
	if effect.begins_with("plea_") or effect.begins_with("cry_"):
		player.volume_db=-3 if room==0 else -10
		if effect.begins_with("cry_") or effect in ["plea_3","plea_4","plea_5"]: player.pitch_scale=randf_range(0.91,1.09)
		knock_duck=3.7
		sync_audio()
		player.play()
		return
	match effect:
		"knock":
			player.volume_db=(-3 if room==0 else -9)-(8.0 if prefs.values.reduced else 0.0)
			player.pitch_scale=0.94+night.rng.randf()*0.12
			knock_duck=3.0
			sync_audio()
		"attack": player.volume_db=-5 if not prefs.values.reduced else -20
		"rustle": player.volume_db=-7
		"creak": player.volume_db=-5 if room==0 else -10
		"cup": player.volume_db=-5 if room==3 else -21
		"electric": player.volume_db=-11 if room==3 else -24
		"bath_lure": player.volume_db=-7 if room==4 else -15
		"phone_anomaly": player.volume_db=-9
		"static","tv_switch": player.volume_db=-10 if room==1 else -23
		"yard_cry": player.volume_db=-14 if room==3 else -22
		"fight","chase","shadow": player.volume_db=-8 if room==0 else -16
		_: player.volume_db=-14
	player.play()

func _process(delta:float) -> void:
	if is_instance_valid(music_player) and music_player.playing:
		music_player.volume_db=move_toward(music_player.volume_db,music_target,delta*32.0)
		if music_target<=-59.0 and music_player.volume_db<=-59.0: music_player.stop()
	if state=="broadcast":
		broadcast_time+=delta
		tv_mat.set_shader_parameter("clock_time",broadcast_time)
		if broadcast_page==-1:
			if broadcast_time>=6.6: next_broadcast()
		elif broadcast_page==0:
			tv_mat.set_shader_parameter("news_frame",3 if broadcast_time<6.0 else 0)
		elif broadcast_page==1:
			tv_mat.set_shader_parameter("news_frame",0 if broadcast_time<4.0 else 2)
		if broadcast_page>=0 and broadcast_time>maxf(9.6,float(broadcast_lines[broadcast_page].length())/13.0+1.0):
			next_broadcast()
		return
	if state=="panic":
		panic_timer+=delta
		var frame:=0 if panic_timer<0.7 else (1 if panic_timer<1.4 else (0 if panic_timer<2.3 else (2 if panic_timer<3.1 else 3)))
		if frame!=panic_frame:
			panic_frame=frame
			set_scene(73+frame,false)
			if frame in [1,2]:
				play_effect("attack")
				var player: AudioStreamPlayer=audio_players["attack"]
				player.pitch_scale=0.88 if frame==2 else 1.04
		room_mat.set_shader_parameter("time_value",panic_timer)
		room_mat.set_shader_parameter("zoom_value",1.0+0.10*float(frame in [1,2]))
		room_mat.set_shader_parameter("brightness",1.2 if frame in [1,2] else 0.55)
		dark_flash.color=Color(0,0,0,clampf((panic_timer-3.2)*1.5,0.0,1.0))
		if panic_timer>=4.2: show_end()
		return
	if state=="attack":
		attack_timer+=delta
		var frame:=0 if attack_timer<0.13 else (1 if attack_timer<0.34 else (2 if attack_timer<0.93 else 3))
		if frame!=attack_frame:
			attack_frame=frame
			set_scene(44+frame,false)
		room_mat.set_shader_parameter("time_value",attack_timer)
		room_mat.set_shader_parameter("zoom_value",1.0+minf(attack_timer*0.7,0.28))
		room_mat.set_shader_parameter("shake",maxf(0.0,0.018-attack_timer*0.013))
		room_mat.set_shader_parameter("brightness",1.15 if frame<3 else 0.5)
		dark_flash.color=Color(0,0,0,clampf((attack_timer-0.91)*3.0,0.0,1.0))
		if attack_timer>=1.65:
			show_end()
		return
	if state!="playing":
		return
	visual_time+=delta
	decision_lock=maxf(0,decision_lock-delta)
	fear_notice_left=maxf(0.0,fear_notice_left-delta)
	if fear_notice_left<=0: fear_reason_label.hide()
	subtitle_hold=maxf(0,subtitle_hold-delta)
	autosave_due-=delta
	if autosave_due<=0:
		save_checkpoint()
		autosave_due=20
	power_mix=move_toward(power_mix,1.0 if night.tv_on else 0.0,delta*2.4)
	tune_left=maxf(0.0,tune_left-delta)
	if room==1 and not tv_focus: tv_screen.visible=night.tv_on or power_mix>0.01
	tv_mat.set_shader_parameter("power_mix",power_mix)
	tv_mat.set_shader_parameter("tune",clampf(tune_left/.65,0,1))
	update_archive()
	tv_mat.set_shader_parameter("fear_level",float(night.fear)/100.0)
	room_mat.set_shader_parameter("fear_level",float(night.fear)/100.0)
	if night.fear>=60 and night.phase=="waiting":
		rustle_due-=delta
		if rustle_due<=0:
			play_effect("rustle")
			rustle_due=night.rng.randf_range(8.0,18.0) if night.fear>=80 else night.rng.randf_range(13.0,30.0)

	if knock_duck>0:
		knock_duck=maxf(0.0,knock_duck-delta)
		if knock_duck==0: sync_audio()
	creak_due-=delta
	if creak_due<=0:
		# Distinct floor/hinge sound, not a room-switch cue; avoid overlapping door knocks.
		if night.phase=="waiting" and night.countdown>4.0 and knock_duck<=0:
			play_effect("creak")
			creak_due=night.rng.randf_range(19.0,44.0)
		else: creak_due=5.0
	room_mat.set_shader_parameter("time_value",visual_time)
	tv_mat.set_shader_parameter("clock_time",visual_time)
	if room_fade>0:
		room_fade=maxf(0,room_fade-delta)
		dark_flash.color=Color(0,0,0,room_fade*2.7)
	else:
		dark_flash.color=Color(0,0,0,0)
	var events:=night.advance(delta,looking,room==3,room==3 and kitchen_focus==2,room==4 and bath_focus==0,false)
	if night.phase=="panic_pending":
		update_crt()
		sync_audio()
	if room==3 and kitchen_focus==2:
		var cell:=window_cell()
		if current_scene_index!=cell: set_scene(cell,false)
	room_mat.set_shader_parameter("game_minutes",night.game_minutes())
	room_mat.set_shader_parameter("phone_ring",room==2 and current_scene_index==81 and night.ring_active)
	room_mat.set_shader_parameter("kitchen_flow",current_scene_index==61 and night.kitchen_tap)
	if room==4:
		var cell:=bath_scene()
		if current_scene_index!=cell: set_scene(cell,false)
		mirror_writing.visible=bath_focus==0 and night.mirror_left>0 and night.phase!="panic_pending"
		mirror_writing.rebuild(night.mirror_text)
		room_mat.set_shader_parameter("wipe_mask",mirror_writing.wipe_texture)
		room_mat.set_shader_parameter("wipe_progress",clampf((night.mirror_total-night.mirror_left)/6.5,0,1))
		room_mat.set_shader_parameter("wipe_alpha",night.mirror_alpha())
		mirror_writing.hide()
	else:
		mirror_writing.hide()
		room_mat.set_shader_parameter("wipe_alpha",0.0)
	if room==3 and kitchen_focus==1:
		var cell:=77 if night.kitchen_tap else 62
		if current_scene_index!=cell: set_scene(cell,false)
	if room==3: apply_kitchen_light()
	if yard_art.visible:
		yard_art.t=visual_time
		yard_art.fear=night.fear
		yard_art.event=night.window_kind
		yard_art.stage=night.window_stage
		yard_art.queue_redraw()
	event_context=true
	for event in events:
		if event.begins_with("plea_") or event.begins_with("cry_"):
			play_effect(event)
			set_message(night.loss_caption,"За дверью")
			continue
		match event:
			"panic":
				event_context=false
				begin_panic()
				return
			"mirror_shadow":
				play_effect("bath_lure")
				if room==4 and bath_focus==0: set_message("На стекле медленно проявляются слова.")
			"bath_water","bath_blood":
				play_effect("bath_lure")
				sync_audio()
				if room==4: set_message("Кран открылся сам. "+("Вода стала красной." if night.bath_tap==2 else "Ты слышишь шум воды."))
			"bath_stop","kitchen_tap_end":
				sync_audio()
			"kitchen_tap":
				sync_audio()
				if room==3: set_message("Кран на кухне открылся сам. Его можно перекрыть.")
			"tv_shift":
				play_effect("static")
				update_crt()
				sync_audio()
				if room==1: set_message("Телевизор сам переключил канал. "+(night.tv_read() if tv_focus else NightModel.CHANNELS[night.tv_channel]))
			"mirror_end":
				if room==4 and bath_focus==0: set_message("Надпись исчезла. Зеркало снова пустое.")

			"window_1","window_2","window_3","window_0":
				if event=="window_2" and night.window_kind in ["погоня","тьма"]: play_effect("yard_cry")
				if room==3 and kitchen_focus==2: set_message(night.window_caption())
			"knock":
				play_effect("knock")
				# If checking an empty landing when a new event starts, update it immediately.
				if looking and night.phase=="visitor":
					look()
				elif room==0:
					set_message("[стук в дверь] Кто-то ждёт снаружи." if prefs.values.captions else "Кто-то ждёт снаружи.")
			"ring":
				sync_audio()
				if prefs.values.captions and not looking: set_message("[телефон звонит]")
			"ring_end":
				phone_audio.stop()
			"tv_auto":
				play_effect("tv_switch")
				room_mat.set_shader_parameter("tv_lit",true)
				update_crt()
				sync_audio()
				if room==1: set_message("Телевизор включился сам. "+(night.tv_read() if tv_focus else NightModel.CHANNELS[night.tv_channel]))
			"tv_news":
				update_crt()
				if room==1 and tv_focus: set_message(night.tv_read(),"Телевизор")
			"tv_fault":
				update_crt()
				sync_audio()
				play_effect("static")
				if room==1: set_message("Телевизор внезапно зашипел. Изображение исчезло.")
			"tv_fault_off":
				room_mat.set_shader_parameter("tv_lit",false)
				update_crt()
				sync_audio()
				play_effect("tv_switch")
				if room==1: set_message("Щелчок — телевизор выключился сам.")
			"kitchen_flicker":
				play_effect("electric")
				if room==3: set_message("Лампочка на кухне начала мерцать.")
			"kitchen_dark":
				if room==3: set_message("Свет погас сам. Включи его, чтобы осмотреться.")
			"kitchen_cup":
				play_effect("cup")
				if room==3: set_message("Ложка сама звякнула о кружку.")
			"hall_fight","hall_chase","hall_shadow":
				play_effect(event.trim_prefix("hall_"))
				if looking: look()
				elif room==0: set_message("За дверью слышно что-то странное. Это не стук.")
			"hall_end":
				if looking:
					set_scene(3,true)
					set_message("Лестничная площадка снова пуста.")
			"timeout":
				if looking:
					looking=false
					set_scene(0,false)
				set_message("Ты так и не принял решение. За дверью стало тихо.")
			"finish":
				event_context=false
				show_end()
				return
	event_context=false
	if looking:
		elapsed_view+=delta
		eye_mat.set_shader_parameter("look_time",elapsed_view)
		eye_mat.set_shader_parameter("incident_motion",1.0 if night.phase=="incident" else 0.0)
		if flicker_left>0 and not prefs.values.reduced:
			flicker_left-=delta
			eye_mat.set_shader_parameter("brightness",0.67+0.43*absf(sin(elapsed_view*7.0)))
		else:
			eye_mat.set_shader_parameter("brightness",1.10)
		if approach_left>0 and not prefs.values.reduced:
			approach_left-=delta
			eye_mat.set_shader_parameter("approach",sin(clampf(approach_left/1.4,0,1)*PI)*0.55)
		else:
			eye_mat.set_shader_parameter("approach",0.0)
	refresh()

func sync_case()->void:
	if night.case_cards.is_empty(): return
	case_board.merge(night.case_cards)
	case_board.save()

func inspect_panel()->void:
	if state!="playing" or room!=0 or looking: return
	set_message(night.inspect_panel())
	sync_case()
	refresh()

func show_clock()->void:
	if state!="playing" or room!=1 or tv_focus: return
	state="clock"
	hud.hide()
	suspend_audio(true)
	summary_screen("НАСТЕННЫЕ ЧАСЫ",false)
	var face:=ClockFace.new()
	face.position=Vector2(420,108)
	face.size=Vector2(440,440)
	face.minutes=night.game_minutes()
	overlay.add_child(face)
	label(overlay,Rect2(474,555,332,67),night.clock(),44,INK,true)
	button(overlay,Rect2(976,601,186,55),"НАЗАД",resume_pause)

func show_board()->void:
	if state!="playing" or room!=1 or tv_focus or night.phase=="panic_pending": return
	sync_case()
	state="investigation"
	hud.hide()
	suspend_audio(true)
	board_mode=0
	board_page=0
	board_selected.clear()
	board_notice=""
	render_board()

func portrait_texture(index:int)->Texture2D:
	var tex:Texture2D=ATLAS
	var cell:=index
	var grid:=3
	if index>=52: tex=visitors_d; cell=index-52
	elif index>=35: tex=visitors_c; cell=index-35
	elif index>=22: tex=visitors_b; cell=index-22
	elif index>=13: tex=visitors_a; cell=index-13
	elif index>=9: tex=EXTRA_ATLAS; cell=index-9; grid=2
	var art:=AtlasTexture.new()
	art.atlas=tex
	var cell_size:=tex.get_size()/float(grid)
	art.region=Rect2(Vector2(cell%grid,cell/grid)*cell_size,cell_size)
	return art

func board_select(id:String)->void:
	if id in board_selected: board_selected.erase(id)
	else:
		if board_selected.size()>=2: board_selected.pop_front()
		board_selected.append(id)
	board_notice=""
	render_board()

func board_connect()->void:
	if board_selected.size()!=2: return
	board_notice=case_board.connect_cards(board_selected[0],board_selected[1])
	case_board.save()
	render_board()

func board_unlink()->void:
	if board_selected.size()!=2: return
	case_board.remove_link(board_selected[0],board_selected[1])
	case_board.save()
	board_notice="Связь снята."
	render_board()

func render_board()->void:
	if state!="investigation": return
	clear_overlay()
	var photo:=TextureRect.new()
	photo.texture=CORK
	photo.position=Vector2(0,0)
	photo.size=Vector2(W,H)
	photo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode=TextureRect.STRETCH_SCALE
	photo.mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay.add_child(photo)
	rect_color(overlay,Rect2(0,0,W,H),Color(0.035,0.019,0.01,.26))
	panel(overlay,Rect2(32,26,1216,72),Color(.07,.052,.037,.92))
	label(overlay,Rect2(52,32,558,52),"ДОСКА РАССЛЕДОВАНИЯ",29,INK)
	label(overlay,Rect2(635,37,385,42),"Ночь остановлена • "+night.clock(),19,GOLD,true)
	button(overlay,Rect2(1060,35,156,51),"НАЗАД",resume_pause)
	var filters:=["ЭТА НОЧЬ","ДОКУМЕНТЫ","ПОКАЗАНИЯ"]
	for i in range(3):
		var v:=i
		button(overlay,Rect2(52+i*245,106,235,46),filters[i],func(): board_mode=v; board_page=0; render_board(),board_mode==i)
	var ids:=case_board.visible_ids(night.seed_value,board_mode)
	var pages:=maxi(1,ceili(float(ids.size())/6.0))
	board_page=clampi(board_page,0,pages-1)
	var shown:=ids.slice(board_page*6,min((board_page+1)*6,ids.size()))
	var threads:=ThreadArt.new()
	threads.mouse_filter=Control.MOUSE_FILTER_IGNORE
	threads.size=Vector2(W,H)
	threads.links=case_board.links
	overlay.add_child(threads)
	for i in range(shown.size()):
		var id:String=shown[i]
		var c:Dictionary=case_board.cards[id]
		var x:=55+(i%3)*252
		var y:=180+(i/3)*204
		var box:=Rect2(x,y,228,184)
		threads.anchors[id]=Vector2(x+114,y+9)
		rect_color(overlay,Rect2(x+5,y+7,228,184),Color(.10,.06,.025,.48))
		var card_button:=button(overlay,box,"",func(): board_select(id),id in board_selected)
		var paper:=Color("#b6b29d") if c.type=="показание" else Color("#e0cfaa")
		var outline:=Color("#8f2324") if id in board_selected else Color("#7e6545")
		for mode in ["normal","hover","pressed","focus"]: card_button.add_theme_stylebox_override(mode,style(paper,outline,2))
		var pin:=rect_color(card_button,Rect2(106,4,15,15),Color("#9d2827"))
		pin.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var pic:int=int(c.get("image",-1))
		if pic>=0:
			var pic_node:=TextureRect.new()
			pic_node.texture=portrait_texture(pic)
			pic_node.position=Vector2(10,22)
			pic_node.size=Vector2(206,83)
			pic_node.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			pic_node.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
			pic_node.mouse_filter=Control.MOUSE_FILTER_IGNORE
			card_button.add_child(pic_node)
		var t:=label(card_button,Rect2(11,109 if pic>=0 else 28,206,54),str(c.title),19,Color("#30271f"),true)
		t.add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
		if pic<0:
			var excerpt:=label(card_button,Rect2(12,83,204,67),str(c.body).left(86)+"…",14,Color("#493b2e"))
			excerpt.add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
		var kind:=label(card_button,Rect2(10,160,208,21),str(c.type).to_upper()+" • "+str(c.time),12,Color("#684a35"),true)
		kind.add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
	threads.queue_redraw()
	if shown.is_empty():
		panel(overlay,Rect2(70,240,692,222),Color(.11,.075,.04,.85))
		label(overlay,Rect2(96,256,641,190),"Пока здесь пусто. Осмотри щиток в прихожей, посмотри новости или расспроси посетителя. Сведения появятся только после обнаружения.",23,INK,true)
	button(overlay,Rect2(55,606,155,55),"◀",func(): board_page-=1; render_board()).disabled=board_page<=0
	label(overlay,Rect2(225,608,365,51),"%d / %d • %d карточек"%[board_page+1,pages,ids.size()],20,INK,true)
	button(overlay,Rect2(609,606,155,55),"▶",func(): board_page+=1; render_board()).disabled=board_page>=pages-1
	panel(overlay,Rect2(826,106,402,556),Color(.06,.05,.034,.96))
	var c:Dictionary={}
	if not board_selected.is_empty(): c=case_board.cards[board_selected[-1]]
	var title_text:="Сопоставь сведения" if c.is_empty() else str(c.title)
	label(overlay,Rect2(846,116,356,49),title_text,23,GOLD)
	var detail:=RichTextLabel.new()
	detail.position=Vector2(848,176)
	detail.size=Vector2(352,285)
	detail.scroll_active=true
	detail.bbcode_enabled=false
	detail.add_theme_font_size_override("normal_font_size",20)
	detail.add_theme_color_override("default_color",INK)
	var body:="Нажми карточку, чтобы прочитать источник. Выбери вторую, затем проверь связь. Красная нить — подтверждённое совпадение; бледная — гипотеза. Показания не подтверждают личность."
	if not c.is_empty():
		body=str(c.type).to_upper()+"\n"+str(c.source)+" • "+str(c.time)+"\n\n"+str(c.body)
		for l in case_board.links.values():
			if l.a==board_selected[-1] or l.b==board_selected[-1]:
				var other:String=l.b if l.a==board_selected[-1] else l.a
				if case_board.cards.has(other): body+="\n\n"+("СВЯЗЬ: " if l.confirmed else "ГИПОТЕЗА: ")+str(case_board.cards[other].title)+"\n"+str(l.text)
	detail.text=(board_notice+"\n\n" if not board_notice.is_empty() else "")+body
	overlay.add_child(detail)
	var selected_text:="Выбрано: "+str(board_selected.size())+"/2"
	if board_selected.size()==2: selected_text=str(case_board.cards[board_selected[0]].title)+" + "+str(case_board.cards[board_selected[1]].title)
	label(overlay,Rect2(846,468,359,49),selected_text,16,GOLD,true)
	var connect_button:=button(overlay,Rect2(844,520,365,52),"ПРОВЕРИТЬ СВЯЗЬ",board_connect,true)
	connect_button.disabled=board_selected.size()!=2
	var unlink_button:=button(overlay,Rect2(844,578,174,46),"СНЯТЬ НИТЬ",board_unlink)
	unlink_button.disabled=board_selected.size()!=2
	button(overlay,Rect2(1029,578,180,46),"СБРОС ВЫБОРА",func(): board_selected.clear(); board_notice=""; render_board()).add_theme_font_size_override("font_size",15)
