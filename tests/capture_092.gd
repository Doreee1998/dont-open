extends SceneTree
const Main=preload("res://main.tscn")
const Locale=preload("res://scripts/locale_08.gd")
var out:="res://build/press"
func _initialize()->void:
	call_deferred("run")
func capture(name:String)->void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	if img==null or img.is_empty():
		push_error("No rendered frame: "+name)
		return
	var error:=img.save_png(out+"/"+name+".png")
	if error!=OK: push_error("Capture failed: "+name)
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1280,720)
	var g=Main.instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.muted=true
	if is_instance_valid(g.intro_scene):
		g.intro_scene.finish()
		await process_frame
	g.prefs.values.language="en"
	Locale.set_language("en")
	g.relocalize(g)
	g.show_menu()
	g.start()
	g.go(1)
	g.room_fade=0
	g._process(0.1)
	await capture("01-living-room")
	g.go(0)
	while g.night.index<g.night.deck.size()-1:
		g.night.next_visitor()
		if g.night.phase=="visitor" and g.night.current.kind not in ["empty","incident"]: break
	g.look()
	g.subtitle_hold=0
	g.ask(0)
	g._process(0.1)
	await capture("02-peephole-dialogue")
	g.go(1)
	g.watch_tv()
	if not g.night.tv_on: g.toggle_tv()
	g._process(0.1)
	await capture("03-television")
	g.go(3)
	g.inspect_kitchen(2)
	g._process(0.1)
	await capture("04-kitchen-window")
	g.go(4)
	g.night.fear=65
	g.night._sync_fear()
	g.night.mirror_text="НЕ ОБОРАЧИВАЙСЯ"
	g.night.mirror_left=25.0
	g.inspect_bath(0)
	g._process(0.1)
	g.mirror_writing.rebuild(Locale.t(g.night.mirror_text))
	g.mirror_writing.ratio=1.0
	await capture("05-bathroom-mirror")
	# Real in-engine capture at a narrow 16:9 phone-sized viewport for QA.
	root.size=Vector2i(720,405)
	g.show_menu()
	g.open_settings("menu")
	g.settings_tab=1
	g.render_settings()
	await capture("qa-language-720")
	root.size=Vector2i(1280,720)
	g.prefs.clear_checkpoint()
	g.queue_free()
	await process_frame
	# Promotional cover: uses the project's actual original icon art and text rather than a fake screenshot.
	root.size=Vector2i(630,500)
	var viewport:=SubViewport.new()
	viewport.size=Vector2i(630,500)
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var bg:=TextureRect.new()
	bg.texture=load("res://assets/brand/icon_source.webp")
	bg.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	bg.size=Vector2(630,500)
	bg.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	viewport.add_child(bg)
	var shade:=ColorRect.new()
	shade.position=Vector2(0,355)
	shade.size=Vector2(630,145)
	shade.color=Color(0.01,0.015,0.014,0.91)
	viewport.add_child(shade)
	var title:=Label.new()
	title.text="DON'T OPEN"
	title.position=Vector2(27,352)
	title.size=Vector2(576,85)
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",60)
	title.add_theme_color_override("font_color",Color("#e7dcc7"))
	viewport.add_child(title)
	var sub:=Label.new()
	sub.text="L+V STUDIO  •  INTERNATIONAL ALPHA"
	sub.position=Vector2(28,448)
	sub.size=Vector2(574,25)
	sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size",19)
	sub.add_theme_color_override("font_color",Color("#c1a67f"))
	viewport.add_child(sub)
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=viewport.get_texture().get_image()
	if img!=null and not img.is_empty(): img.save_png(out+"/cover.png")
	print("Gameplay press images rendered to ",out)
	quit()
