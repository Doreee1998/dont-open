extends SceneTree
const Night=preload("res://scripts/night.gd")
const Main=preload("res://main.tscn")
const Prefs=preload("res://scripts/preferences_08.gd")
var failures:=0
func check(ok:bool,why:String)->void:
	if not ok:
		failures+=1
		push_error(why)
func _initialize()->void:
	call_deferred("run")
func full_run(n:Night,mode:String,seed:int)->String:
	n.reset(seed)
	var used_call:=false
	var step_count:=0
	while n.phase not in ["dead","finished"] and step_count<2500:
		step_count+=1
		n.advance(1.0,n.phase=="visitor")
		if n.phase=="visitor":
			var kind:String=n.current.kind
			if n.event_elapsed<2: continue
			if mode=="death" and kind in ["mimic","monster"]:
				n.decide(true)
			elif kind=="human":
				if mode=="panic": n.decide(false,true)
				elif mode=="alone": n.decide(false)
				elif mode=="survive": n.decide(n.rescued<2)
				elif mode=="partial_truth": n.decide(n.rescued<5)
				else: n.decide(true)
			elif mode=="rescue" and kind in ["mimic","monster"] and n.threats_refused==0:
				n.decide(false,true)
			else: n.decide(false)
		if mode=="secret" and n.phase=="waiting" and n.index>=5 and not used_call:
			n.answer_phone()
			n.dial("46")
			n.hang_up()
			used_call=true
	check(step_count<2500,"Full run stalled")
	return n.ending
func run()->void:
	var n:=Night.new()
	for ending in ["rescue","survive","alone","truth","partial_truth","secret","death","panic"]:
		var actual:=full_run(n,ending,712)
		check(actual==ending,"Real decision path "+ending+" got "+actual)
	# Check a direct perfect path needs no phone, television, room inspection or questions.
	n.reset(100)
	var stats:Dictionary={"steps":0,"creaks":0,"knocks":0,"calls":0,"overlap":0,"shortest":9999.0,"longest":0.0,"seconds":0.0}
	for seed in range(100,300):
		n.reset(seed)
		var last_wait:=-1.0
		var ticks:=0
		while n.phase not in ["dead","finished"] and ticks<1500:
			ticks+=1
			var phase_before:=n.phase
			var events:=n.advance(1.0,n.phase=="visitor")
			if n.phase=="visitor" and n.ring_active: stats.overlap+=1
			if "ring" in events: stats.calls+=1
			if "knock" in events: stats.knocks+=1
			for e in ["hall_steps","hall_creak"]:
				if e in events:
					stats["steps" if e=="hall_steps" else "creaks"]+=1
					check(phase_before=="waiting" and n.phase=="waiting" and not n.ring_active,"Corridor cue conflict")
			if n.phase=="visitor" and n.event_elapsed>=18:
				n.decide(n.current.kind=="human")
			if n.phase=="waiting" and phase_before!="waiting":
				last_wait=n.countdown
				stats.shortest=minf(stats.shortest,last_wait)
				stats.longest=maxf(stats.longest,last_wait)
		check(n.ending=="truth","Door-only survival cannot reach best non-secret outcome")
		stats.seconds+=n.elapsed
	check(stats.overlap==0,"Ring and visitor overlap")
	check(stats.steps>0 and stats.creaks>0,"No corridor audio variation")
	check(stats.shortest<=13 and stats.longest>=37,"Waiting variation lost")
	# Model migration: a real old deck/state structure, historical fields ignored.
	n.reset(515)
	n.next_visitor()
	var old:=n.snapshot()
	for k in ["threats_refused","hall_cue_done","hall_cue_at","hall_cue_kind","knock_kind"]: old.erase(k)
	old["case_cards"]={"panel":{"title":"old"}}
	old["journal"]=["old"]
	old["clue_panel"]=true
	old["clue_kitchen"]=true
	old["history_document"]=3
	old["tv_channel"]=5
	var resumed:=Night.new()
	check(resumed.restore(old),"0.9 restore rejected")
	check(resumed.deck==n.deck and resumed.current==n.current and resumed.countdown==n.countdown and resumed.tv_channel==5,"0.9 gameplay state not preserved")
	var fresh:=resumed.snapshot()
	check(not fresh.has("case_cards") and not fresh.has("journal") and not fresh.has("clue_panel"),"Legacy evidence appears in new save")
	# Settings, achievements and old-format checkpoint loaded through actual API.
	var cfg:=ConfigFile.new()
	cfg.set_value("save","format",9)
	cfg.set_value("save","run",{"night":old,"room":0,"looking":true})
	var g=Main.instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.muted=true
	check(cfg.save(Prefs.CHECKPOINT)==OK,"Write old fixture")
	g.continue_game()
	check(g.state=="playing" and g.looking and g.night.seed_value==n.seed_value,"In-game 0.9 continuation")
	check(not g.controls.has("board") and not g.controls.has("journal") and not g.controls.has("panel"),"Investigation still accessible")
	if g.night.phase=="visitor":
		check(not g.controls.open.disabled,"Forced dialogue still blocks door")
	g.show_pause()
	g.save_checkpoint()
	var rewritten:=ConfigFile.new()
	rewritten.load(Prefs.CHECKPOINT)
	check(rewritten.get_value("save","format",0)==10,"New save format")
	g.prefs.clear_checkpoint()
	g.queue_free()
	await process_frame
	print("RETURN 0.9.1: eight endings via actual decisions; 200 door-only nights; ",stats," avg=",float(stats.seconds)/200,"; 0.9 migration; failures=",failures)
	quit(1 if failures else 0)
