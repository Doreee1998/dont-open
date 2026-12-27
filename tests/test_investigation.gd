extends SceneTree
const Main=preload("res://main.tscn")
const Night=preload("res://scripts/night.gd")
const Board=preload("res://scripts/investigation_09.gd")
var failures:=0
func check(ok:bool,why:String)->void:
	if not ok:
		failures+=1
		push_error(why)
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var n:=Night.new()
	n.reset(333)
	check(n.case_cards.is_empty(),"Undiscovered cards leaked")
	var before:float=n.game_minutes()
	n.inspect_panel()
	check(n.clue_panel and n.case_cards.has("panel"),"Replacement clue missing")
	check(n.case_cards.size()==1,"Unseen archival document leaked")
	n.index=6
	n.inspect_panel()
	var document:="history_"+str(n.history_document)
	check(n.case_cards.has(document),"Late archival clue missing")
	var board:=Board.new()
	board.merge(n.case_cards)
	check(board.cards.size()==2,"Board doesn't reflect discoveries")
	check(not board.connect_cards("absent","panel").is_empty() and board.links.is_empty(),"Unknown card link")
	board.connect_cards("panel",document)
	check(board.links[board.pair_key("panel",document)].confirmed,"Matching documents not confirmed")
	n.next_visitor()
	n.phase="visitor"
	n.current=Night.VISITORS[0].duplicate()
	n.ask(0)
	board.merge(n.case_cards)
	var witness:=""
	for id in board.cards:
		if board.cards[id].type=="показание": witness=id
	check(not witness.is_empty(),"Interview card missing")
	if not witness.is_empty():
		check(not board.cards[witness].has("role") and not board.cards[witness].has("kind"),"Role exposed")
		board.connect_cards(document,witness)
		check(not board.links[board.pair_key(document,witness)].confirmed,"Testimony confirmed as fact")
		board.remove_link(document,witness)
		check(not board.links.has(board.pair_key(document,witness)),"Wrong hypothesis cannot be removed")
	var test_path:="user://test_investigation_09.cfg"
	board.save(test_path)
	var restored:=Board.new()
	restored.load_all(test_path)
	check(restored.cards==board.cards and restored.links==board.links,"Persistent board mismatch")
	check(restored.visible_ids(334,0).is_empty() and restored.visible_ids(334,1).size()==2,"History filter")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	var old:Dictionary=n.snapshot()
	old.erase("clue_panel")
	old["clue_balcony"]=true
	old["tv_channel"]=6
	n.restore(old)
	check(n.clue_panel and n.tv_channel<6,"0.8 migration failed")
	check(n.game_minutes()>=before,"Clock rollback")
	var longest:=0
	var shortest:=10000.0
	var longest_night:=0.0
	var overlap:=0
	var total:=0.0
	for seed in range(900,1100):
		n.reset(seed)
		var gap:=0
		var time_previous:=n.game_minutes()
		while n.phase not in ["finished","dead"] and n.elapsed<1300.0:
			var events:=n.advance(1.0,n.phase=="visitor")
			if n.phase=="visitor" and n.ring_active: overlap+=1
			if n.phase=="waiting":
				gap+=1
				if not events.is_empty(): gap=0
				longest=maxi(longest,gap)
			else: gap=0
			if "ring" in events:
				n.answer_phone()
				n.hang_up()
			if n.phase=="visitor" and n.event_elapsed>=18:
				n.decide(n.current.kind=="human")
			var now:=n.game_minutes()
			check(now>=time_previous,"Clock reversed")
			time_previous=now
		check(n.phase=="finished","Night not completed")
		shortest=minf(shortest,n.elapsed)
		longest_night=maxf(longest_night,n.elapsed)
		total+=n.elapsed
	check(overlap==0,"Call and visitor overlapped")
	check(longest<=42,"Prolonged empty interval")
	var g=Main.instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.muted=true
	g.start()
	g.go(0)
	g.inspect_panel()
	g.night.index=6
	g.inspect_panel()
	g.go(1)
	g.show_board()
	var remaining:float=g.night.countdown
	g._process(18.0)
	check(g.night.countdown==remaining and g.state=="investigation","Board doesn't suspend time")
	g.board_select("panel")
	g.board_select("history_"+str(g.night.history_document))
	g.board_connect()
	check(g.case_board.links.size()>0,"UI link not saved")
	g.resume_pause()
	g.show_clock()
	check(g.state=="clock" and g.wall_clock.minutes==g.night.game_minutes(),"Clock interaction")
	g._process(12.0)
	check(g.night.countdown==remaining,"Clock consumes time")
	g.resume_pause()
	g.queue_free()
	await process_frame
	print("INVESTIGATION: 200 full nights, duration min=",shortest," avg=",total/200," max=",longest_night," longest quiet waiting=",longest," overlaps=",overlap,"; cards, hypotheses, persistence, migration, clock, board pause; failures=",failures)
	quit(1 if failures else 0)
