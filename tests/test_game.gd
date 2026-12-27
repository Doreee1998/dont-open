extends SceneTree
const Main=preload("res://main.tscn")
const Model=preload("res://scripts/night.gd")
var failures:=0
func check(value:bool, message:String) -> void:
	if not value:
		failures+=1
		push_error(message)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var g=Main.instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	check(g.state=="menu","Initial menu")
	g.muted=true
	g.start()
	check(g.state=="playing" and g.room==1,"Start in living room")
	g.watch_tv()
	check(g.night.clue_tv and g.tv_focus and g.tv_screen.visible,"TV clue and view")
	g.toggle_tv()
	check(not g.night.tv_on,"TV off")
	g.night.tv_due=0.1
	g._process(0.2)
	check(g.night.tv_on and g.night.tv_auto_count==1,"TV auto on")
	var old:int=g.night.tv_channel
	g.next_channel()
	check(g.night.tv_channel!=old,"TV channel change")
	g.night.next_visitor()
	g.night.phase="visitor"
	g.night.current=Model.VISITORS[0].duplicate()
	g.go(0)
	check(not g.audio_players.knock.playing and not g.audio_players.has("step"),"Navigation triggered sound")
	g.look()
	check(g.looking and g.controls.open.visible,"Peephole decision buttons")
	g.ask(0)
	check(g.night.asked[0],"Dialogue question")
	g.night.ring_due=0.2
	g._process(0.4)
	check(g.night.ring_active and g.phone_hint.visible,"Ring during peephole")
	g.go(2)
	g.answer()
	check(not g.night.ring_active and g.night.clue_call and g.night.phone_off_hook,"Answer ring")
	g.dial_phone("02")
	check(g.night.clue_call,"Dial emergency")
	g.answer()
	check(not g.night.phone_off_hook,"Hang up")
	g.go(0)
	g.look()
	g.decide(true)
	check(g.night.rescued==1 and not g.looking,"Save human")
	g.night.next_visitor()
	g.night.phase="incident"
	g.night.current=Model.INCIDENTS[0].duplicate()
	g.night.countdown=1.5
	g.look()
	check(g.night.incident_seen==1 and not g.controls.open.visible,"Incident in peephole")
	g._process(2.0)
	check(g.night.phase=="waiting" and g.looking,"Hall event ends")
	g.night.next_visitor()
	g.night.phase="visitor"
	g.night.current=Model.EMPTY.duplicate()
	g.look()
	check(g.night.current.kind=="empty","Empty knock")
	g.decide(false)
	g.night.next_visitor()
	g.night.phase="visitor"
	g.night.current=Model.VISITORS[3].duplicate()
	g.look()
	g.decide(true)
	check(g.state=="attack","Monster attack")
	g._process(1.2)
	check(g.state=="end" and g.night.ending=="death","Attack leads to ending")
	var first_seed:int=g.previous_seed
	g.start()
	check(g.night.rescued==0 and g.previous_seed!=first_seed,"Restart regenerates")
	check(g.music_available,"Music resource missing")
	check(g.audio_players.fight.stream!=null and g.ambient.stream!=null,"New audio not loaded")
	g.queue_free()
	await process_frame
	print("UI flow: start, quiet navigation, CRT power + channel, phone dial + hangup, hall incident, rescue, attack + retry; failures=",failures)
	quit(1 if failures>0 else 0)
