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
	check(g.night.clue_tv,"TV clue")
	g.night.next_visitor()
	g.night.current=Model.VISITORS[0].duplicate()
	g.go(0)
	g.look()
	check(g.looking and g.controls.open.visible,"Peephole decision buttons")
	g.ask(0)
	check(g.night.asked[0],"Dialogue question")
	g.night.ring_due=0.2
	g._process(0.4)
	check(g.night.ring_active and g.phone_hint.visible,"Ring during peephole")
	g.go(2)
	g.answer()
	check(not g.night.ring_active and g.night.clue_call,"Answer ring")
	g.go(0)
	g.look()
	g.decide(true)
	check(g.night.rescued==1 and not g.looking,"Save human")
	g.night.next_visitor()
	g.night.current=Model.EMPTY.duplicate()
	g.look()
	check(g.night.current.kind=="empty","Empty knock")
	g.decide(false)
	g.night.next_visitor()
	g.night.current=Model.VISITORS[3].duplicate()
	g.look()
	g.decide(true)
	check(g.state=="attack","Monster attack")
	g._process(1.2)
	check(g.state=="end" and g.night.ending=="death","Attack leads to ending")
	var first_seed:int=g.previous_seed
	g.start()
	check(g.night.rescued==0 and g.previous_seed!=first_seed,"Restart regenerates")
	g.queue_free()
	await process_frame
	print("UI flow: start, rooms, TV, peephole, phone, rescue, empty, attack and retry; failures=",failures)
	quit(1 if failures>0 else 0)
