extends SceneTree
const Night=preload("res://scripts/night.gd")
const Locale=preload("res://scripts/locale_08.gd")
const Main=preload("res://main.tscn")
const Prefs=preload("res://scripts/preferences_08.gd")
const Story=preload("res://scripts/story_08.gd")
var failures:=0
var checked:=0
var cyr:=RegEx.create_from_string("[А-Яа-яЁё]")
func check(ok:bool,why:String)->void:
	if not ok:
		failures+=1
		if failures<=25: push_error(why)
func english(raw:String)->void:
	checked+=1
	var t:=Locale.t(raw)
	check(cyr.search(t)==null,"Untranslated: "+raw+" -> "+t)
func _initialize()->void:
	call_deferred("run")
func run()->void:
	Locale.install("en")
	var n:=Night.new()
	for seed in range(300):
		n.reset(1000+seed)
		for v in n.deck:
			for k in ["name","intro","q1","q2","q3","q4","bio","manner"]:
				english(str(v.get(k,"")))
		for key in Story.ENDINGS:
			n.ending=key
			for line in n.morning_report(): english(line)
		for c in n.CALLS:
			for k in ["name","text","q1","q2"]: english(c[k])
		for ch in n.CHANNELS: english(ch)
		for tier in n.MIRROR_TEXTS:
			for txt in tier: english(txt)
	check(Locale.t("СТРАХ 47%")=="FEAR 47%","Percent format")
	check(Locale.t("Посетитель ждёт: 02 сек.")=="Visitor waits: 02 sec.","Timer format")
	var run_snapshot:=n.snapshot()
	Locale.set_language("ru")
	check(Locale.t("СТРАХ 47%")=="СТРАХ 47%","RU preserved")
	check(n.snapshot()==run_snapshot,"Language must not modify gameplay")
	var g=Main.instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.muted=true
	g.show_menu()
	g.open_settings("menu")
	g.settings_tab=1
	g.render_settings()
	g.choose_language("en")
	check(g.prefs.values.language=="en" and Locale.language=="en","Language switch failed")
	var p:=Prefs.new()
	p.load_all()
	check(p.values.language=="en","Language does not persist")
	g.show_menu()
	g.start()
	g.night.next_visitor()
	g.look()
	for q in range(4):
		g.subtitle_hold=0
		g.ask(q)
		check(cyr.search(g.message.text)==null,"English UI subtitle")
	g.show_pause()
	g.save_checkpoint()
	var saved:Dictionary=g.prefs.read_checkpoint()
	check(not saved.is_empty(),"Save missing")
	g.show_menu()
	g.continue_game()
	check(g.state=="playing" and Locale.language=="en","Continue failed")
	g.show_pause()
	g.open_settings("paused")
	g.settings_tab=1
	g.choose_language("ru")
	check(Locale.language=="ru","Could not return to Russian")
	g.prefs.clear_checkpoint()
	g.queue_free()
	await process_frame
	print("INTERNATIONAL 0.9.2: ",checked," text checks; language switch, persistence, continue; failures=",failures)
	quit(1 if failures else 0)
