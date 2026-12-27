# Run only after producing a real 0.9 checkpoint with the archived source.
extends SceneTree
const Main=preload("res://main.tscn")
const Prefs=preload("res://scripts/preferences_08.gd")
var failures:=0
func check(ok:bool,why:String)->void:
	if not ok:
		failures+=1
		push_error(why)
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var p:=Prefs.new()
	p.load_all()
	var old:=p.read_checkpoint()
	check(old.has("night") and old.night.has("case_cards"),"Real 0.9 fixture missing")
	if failures: quit(1); return
	check(is_equal_approx(float(p.values.music),0.41) and p.endings.get("truth")==2 and p.endings.get("rescue")==1,"Previous settings/ending unlocks not read")
	var old_model:Dictionary=old.night
	var g=Main.instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.muted=true
	g.continue_game()
	check(g.state=="playing" and g.looking,"Continue did not return to the peephole")
	check(g.night.seed_value==old_model.seed_value and g.night.deck==old_model.deck and g.night.index==old_model.index,"Saved identity/order not preserved")
	check(g.night.current==old_model.current and g.night.rescued==old_model.rescued and g.night.fear==old_model.fear and g.night.tv_channel==old_model.tv_channel,"Saved visitor/stats/channel not preserved")
	check(is_equal_approx(g.night.countdown,float(old_model.countdown)),"Decision time changed")
	check(not g.controls.has("board") and not g.controls.has("journal") and not g.controls.has("panel"),"Obsolete board remains")
	g.show_pause()
	g.save_checkpoint()
	var next:=p.read_checkpoint()
	check(next.night.has("threats_refused") and not next.night.has("case_cards") and not next.night.has("journal"),"Checkpoint not migrated")
	g.queue_free()
	await process_frame
	print("ACTUAL 0.9 -> 0.9.1: seed, order, current visitor, room, timer, rescue, fear, TV, options, unlocked endings and migrated save; failures=",failures)
	quit(1 if failures else 0)
