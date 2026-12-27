extends SceneTree
const Main=preload("res://main.tscn")
const Night=preload("res://scripts/night.gd")
const Prefs=preload("res://scripts/preferences_08.gd")
const Intro=preload("res://scenes/studio_intro.tscn")
var failures:=0
func check(ok:bool, detail:String) -> void:
	if not ok:
		failures+=1
		push_error(detail)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var n=Night.new()
	var endings:Dictionary={}
	for key in ["rescue","survive","alone","truth","partial_truth","secret","death","panic"]:
		n.reset(100)
		match key:
			"rescue": n.rescued=7
			"survive": n.rescued=3
			"truth","partial_truth","secret":
				n.rescued=7 if key=="truth" else 3
				n.tv_channel=3
				n.tv_read()
				n.answer_phone()
				n.dial("02")
				n.kitchen_search(n.kitchen_secret)
				n.clue_hall=true
				if key=="secret":
					n.dial("46") # Premature attempt must not permanently lock the secret.
					n.tv_channel=5
					n.tv_read()
					n.dial("46")
					check(n.secret_trace,"Secret phone line")
			"death":
				n.phase="visitor"
				n.current=Night.VISITORS[3].duplicate()
				n.decide(true)
			"panic":
				n.fear=94
				n.change_fear(16,"Test")
				n.phase="visitor"
				n.current=Night.VISITORS[0].duplicate()
				n.decide(false)
				for i in range(100): n.advance(0.2,false)
		if key not in ["death","panic"]: n.finish()
		check(n.ending==key,"Outcome not reached: "+key+" got "+n.ending)
		check(n.morning_report().size()==3,"Missing report")
		endings[n.ending]=true
	n.reset(111)
	n.fear=90
	n._sync_fear()
	n.clue_tv=true
	n.collect_evidence()
	var f:int=n.fear
	for i in range(100): n.collect_evidence()
	check(n.fear==f,"Repeated clue fear farming")
	n.calm("mirror")
	f=n.fear
	for i in range(100): n.calm("mirror")
	check(n.fear==f,"Repeated anomaly fear farming")
	n.reset(222)
	n.fear=94
	n._sync_fear()
	var conflicts:=0
	var directed:=0
	var triggers=["mirror_shadow","bath_water","bath_blood","kitchen_tap","window_1","yard_start","tv_auto","tv_shift","tv_fault","kitchen_flicker","balcony_wind"]
	for i in range(1800):
		var events=n.advance(0.5,false)
		var triggered:=0
		for a in triggers:
			if a in events: triggered+=1
		if triggered>1: conflicts+=1
		directed+=triggered
		if n.phase=="visitor": n.decide(n.current.kind=="human")
		if n.phase in ["finished","dead"]: break
	check(conflicts==0 and directed>0,"Director collision or no anomalies")
	var g=Main.instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.muted=true
	g.start()
	g.night.advance(0.5,false)
	var seed:int=g.night.seed_value
	var remaining:float=g.night.countdown
	g.show_pause()
	g._process(12)
	check(g.night.countdown==remaining,"Pause consumes time")
	g.open_settings("paused")
	check(g.state=="settings","Pause settings")
	g.prefs.values.music=0.37
	g.prefs.save()
	var p=Prefs.new()
	p.load_all()
	check(is_equal_approx(float(p.values.music),0.37),"Settings persistence")
	g.settings_back()
	check(g.state=="paused","Settings return")
	g.show_journal()
	check(g.state=="journal","Journal screen")
	g.state="paused"
	g.save_checkpoint()
	g.show_menu()
	g.continue_game()
	check(g.state=="playing" and g.night.seed_value==seed and is_equal_approx(g.night.countdown,remaining),"Checkpoint restore")
	var before:String=g.night.deck[0].name
	check(not before.is_empty(),"Restored deck")
	g.night.tv_channel=0
	var channels:Dictionary={}
	for i in range(7):
		channels[g.night.tv_channel]=true
		g.night.tv_next()
	check(channels.size()==7,"Seven channels")
	check(g.voice_map.size()>=27,"Voice mapping")
	check(g.prefs.read_checkpoint().has("night"),"Checkpoint exists")
	g.prefs.clear_checkpoint()
	g.queue_free()
	await process_frame
	var intro=Intro.instantiate()
	root.add_child(intro)
	var finished:Array=[false]
	intro.finished.connect(func(): finished[0]=true)
	intro.finish()
	check(finished[0],"Intro skip")
	await process_frame
	print("CINEMATIC: outcomes=",endings.size()," directed events=",directed," collisions=",conflicts," pause, options, save, journal, TV, intro; failures=",failures)
	quit(1 if failures else 0)
