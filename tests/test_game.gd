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
	g.night.director_enabled=false
	check(g.state=="playing" and g.room==1,"Start in living room")
	g.watch_tv()
	check(g.tv_focus and g.tv_screen.visible,"TV view")
	g.night.tv_channel=3
	g.night.tv_read()
	check(g.night.clue_tv,"TV clue")
	check(g.tv_body.visible and g.controls.body_power.visible and g.controls.body_channel.visible,"Physical TV controls")
	g.night.fear=40
	g.night._sync_fear()
	g.controls.body_power.pressed.emit()
	check(not g.night.tv_on,"TV off")
	g.night.tv_due=0.1
	g._process(0.2)
	check(g.night.tv_on and g.night.tv_auto_count==1,"TV auto on")
	var old:int=g.night.tv_channel
	g.controls.body_channel.pressed.emit()
	check(g.night.tv_channel!=old,"TV channel change")
	g.night.tv_fault_due=0.1
	g._process(0.2)
	check(g.night.tv_fault_left>0 and g.controls.body_channel.disabled,"TV fault hiss")
	g._process(2.0)
	check(not g.night.tv_on,"TV auto off")
	g.go(3)
	check(g.room==3 and g.controls.kitchen_light.visible,"Kitchen navigation")
	g.night.kitchen_light_due=0.1
	g._process(0.2)
	check(g.night.kitchen_flicker>0,"Kitchen flicker")
	g._process(2.5)
	check(not g.night.kitchen_light_on,"Kitchen darkness")
	g.controls.kitchen_light.pressed.emit()
	check(g.night.kitchen_light_on,"Kitchen switch")
	g.inspect_kitchen(g.night.kitchen_secret)
	check(g.night.clue_kitchen,"Kitchen clue")
	check(g.kitchen_focus==g.night.kitchen_secret,"Kitchen close-up")
	g.go(4)
	check(g.room==4 and g.controls.bath_mirror.visible and g.current_scene_index==65,"Bathroom wide scene")
	g.controls.bath_mirror.pressed.emit()
	check(g.bath_focus==0 and g.current_scene_index==66,"Mirror closeup")
	g.night.fear=64
	g.night._sync_fear()
	g.night.mirror_due=0.1
	g._process(0.2)
	check(g.current_scene_index==67 and g.night.clue_mirror and g.mirror_writing.wipe_texture!=null and not g.mirror_writing.visible,"Mirror shadow + writing")
	g.controls.bath_action.pressed.emit()
	check(g.current_scene_index==66 and g.night.mirror_left==0,"Mirror wipe")
	g.night.fear=80
	g.night._sync_fear()
	g.night.bath_due=0.1
	g._process(0.2)
	g.inspect_bath(2)
	check(g.current_scene_index==79 and g.night.bath_tap==2,"Blood faucet visual")
	g.controls.bath_action.pressed.emit()
	check(g.current_scene_index==80 and g.night.bath_tap==0,"Blood faucet shut off")
	g.go(3)
	g.night.kitchen_light_on=true
	g.inspect_kitchen(2)
	g.night.window_stage=0
	g.night.window_due=0.1
	g._process(0.2)
	check(g.night.window_stage==1,"Window flicker")
	g.night.window_kind="погоня"
	g._process(5.1)
	check(g.current_scene_index==71 and g.night.clue_window,"Window chase frame")
	g._process(3.6)
	check(g.current_scene_index==72,"Window running follow-through")
	g.go(1)
	check(g.controls.board.visible and g.wall_clock.visible,"Board and clock are available in living room")
	g.go(5)
	check(g.room==1,"Removed balcony inaccessible")
	g.go(0)
	g.inspect_panel()
	check(g.night.clue_panel,"Panel replacement clue")
	g.go(1)
	g.show_board()
	check(g.state=="investigation" and g.case_board.cards.has("panel"),"Investigation opened")
	g.resume_pause()
	g.night.next_visitor()
	g.night.phase="visitor"
	g.night.current=Model.VISITORS[0].duplicate()
	g.go(0)
	check(not g.audio_players.knock.playing and not g.audio_players.has("step"),"Navigation triggered sound")
	g.look()
	check(g.looking and g.controls.open.visible,"Peephole decision buttons")
	g.ask(0)
	g.ask(1)
	check(g.night.asked[0],"Dialogue question")
	g.ask(2)
	check(g.night.asked[2],"Third question")
	g.ask(3)
	check(g.night.asked[3] and g.controls.q4.visible,"Fourth question")
	g.night.ring_due=0.2
	g._process(0.4)
	check(not g.night.ring_active,"No ring during peephole")
	g.night.phase="waiting"
	g.night.ring_cooldown=0
	g.night.countdown=25.0
	g.night.independent_ring_due=0.1
	g.go(2)
	g._process(0.4)
	check(g.night.ring_active and g.phone_hint.visible,"Ring in safe interval")
	g.go(2)
	g.answer()
	check(not g.night.ring_active and g.night.clue_call and g.night.phone_off_hook,"Answer ring")
	g.phone_query(0)
	check(g.night.phone_questions[0],"Phone question")
	g.show_keypad()
	check(g.phone_panel.visible and g.current_scene_index==83,"Phone keypad")
	g.add_digit("0")
	g.add_digit("2")
	g.call_number()
	check(g.night.clue_call and not g.phone_panel.visible,"Dial emergency")
	g.show_phone_log()
	check(g.phone_panel.visible and g.phone_digits_label.text.contains("входящий"),"Phone history")
	g.close_phone_panel()
	g.answer()
	check(not g.night.phone_off_hook,"Hang up")
	g.night.phase="visitor"
	g.go(0)
	g.look()
	g.decide(true)
	check(g.night.rescued==1 and not g.looking,"Save human")
	g.night.next_visitor()
	g.night.phase="incident"
	g.night.current=Model.INCIDENTS[0].duplicate()
	g.night.countdown=1.5
	g.look()
	check(g.night.incident_seen==1 and g.night.clue_hall and not g.controls.open.visible,"Incident in peephole")
	g._process(2.0)
	check(g.night.phase=="waiting" and g.looking,"Hall event ends")
	g.night.next_visitor()
	g.night.phase="visitor"
	g.night.current=Model.EMPTY.duplicate()
	g.decision_lock=0
	g.look()
	check(g.night.current.kind=="empty","Empty knock")
	g.decide(false)
	g.night.next_visitor()
	g.night.phase="visitor"
	g.night.current=Model.VISITORS[3].duplicate()
	g.look()
	g.ask(0)
	g.ask(1)
	g.decision_lock=0
	g.decide(true)
	check(g.state=="attack","Monster attack")
	g._process(0.5)
	check(g.attack_frame==2,"Attack scream close-up frame")
	g._process(1.2)
	check(g.state=="broadcast" and g.night.ending=="death","Attack leads to ending")
	var first_seed:int=g.previous_seed
	g.start()
	g.night.director_enabled=false
	check(g.night.rescued==0 and g.previous_seed!=first_seed,"Restart regenerates")
	check(g.music_available,"Music resource missing")
	check(g.audio_players.fight.stream!=null and g.ambient.stream!=null,"New audio not loaded")
	check(g.audio_players.attack.stream!=null and g.audio_players.creak.stream!=null and g.clock_audio.stream!=null,"Alpha 0.3 sound assets missing")
	check(g.audio_players.cup.stream!=null and g.audio_players.electric.stream!=null and g.flies_audio.stream!=null,"Kitchen audio missing")
	check(g.water_audio.stream!=null and g.audio_players.phone_anomaly.stream!=null and g.audio_players.bath_lure.stream!=null,"New water and phone effects missing")
	check(g.audio_players.cry_male.stream!=null and g.audio_players.cry_female.stream!=null and g.audio_players.plea_0.stream!=null and g.drip_audio.stream!=null and g.audio_players.rustle.stream!=null,"Alpha 0.5 audio missing")
	g.night.phase="visitor"
	g.night.current=Model.VISITORS[0].duplicate()
	g.night.fear=84
	g.go(0)
	g.look()
	g.decide(false)
	check(g.night.fear==100 and g.night.phase=="panic_pending" and g.fear_fill.size.x>180.0,"Fear UI not full")
	for i in range(60):
		g._process(0.2)
		if g.state=="panic": break
	check(g.state=="panic","Panic sequence not started")
	g._process(0.8)
	check(g.current_scene_index==74,"First panic face")
	g._process(1.7)
	check(g.current_scene_index==75,"Second panic face")
	g._process(2.1)
	check(g.state=="broadcast" and g.night.ending=="panic","Panic sequence not ending")
	g.start()
	g.night.director_enabled=false
	g.night.rescued=7
	g.night.finish()
	g.show_end()
	g.next_broadcast()
	check(g.state=="broadcast" and g.tv_screen.visible and g.broadcast_text.text.contains("семь"),"Morning TV")
	g.next_broadcast()
	check(g.broadcast_page==1 and g.broadcast_text.text.contains("7 из семерых"),"Morning second report")
	g.next_broadcast()
	g.next_broadcast()
	check(g.state=="end","Broadcast completion")
	g.queue_free()
	await process_frame
	print("UI flow: start, quiet navigation, CRT power + channel, phone dial + hangup, hall incident, rescue, attack + retry; failures=",failures)
	quit(1 if failures>0 else 0)
