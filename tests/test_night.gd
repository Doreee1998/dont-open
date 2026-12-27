extends SceneTree
const Model=preload("res://scripts/night.gd")
var failures:=0
func check(ok:bool, why:String) -> void:
	if not ok:
		failures+=1
		push_error(why)
func _initialize() -> void:
	var n:=Model.new()
	var distributions: Dictionary={"human":0,"mimic":0,"monster":0,"empty":0}
	var ring_opportunities:=0
	var keys:Dictionary={}
	for s in range(1,2001):
		n.reset(s)
		check(n.deck.size()==Model.COUNT,"Incorrect encounter count")
		var shuffled:=PackedStringArray()
		var human_count:=0
		var monster_count:=0
		var empty_count:=0
		for v in n.deck:
			distributions[v.kind]+=1
			shuffled.append(v.name)
			if v.kind=="human": human_count+=1
			if v.kind in ["mimic","monster"]: monster_count+=1
			if v.kind=="empty": empty_count+=1
		check(human_count>=3 and monster_count>=2 and empty_count>=1,"Impossible run")
		keys["|".join(shuffled)]=true
		n.clue_tv=true
		for i in range(Model.COUNT):
			n.next_visitor()
			n.inspect()
			var events:=n.advance(4.0,true)
			if "ring" in events:
				ring_opportunities+=1
				n.answer_phone()
			if n.current.kind=="human":
				check(n.decide(true)=="saved","Human rescue")
			else:
				check(n.decide(false)!="death","Safe refusal")
		n.next_visitor()
		check(n.phase=="finished" and n.ending=="truth","Perfect run not ending with truth")
	check(keys.size()>100,"Generation does not vary")
	n.reset(78)
	n.next_visitor()
	n.current=Model.VISITORS[3].duplicate()
	check(n.decide(true)=="death" and n.phase=="dead","Mimic opening must kill")
	n.reset(79)
	check(n.phase=="waiting" and n.rescued==0 and not n.clue_call and n.ending=="","Restart didn't reset state")
	n.next_visitor()
	n.current=Model.EMPTY.duplicate()
	check(n.decide(true)=="empty" and n.rescued==0,"Empty door")
	n.reset(80)
	n.next_visitor()
	check("timeout" in n.advance(Model.DEADLINE+1,false),"No timeout")
	check(n.phase=="waiting","Timeout doesn't dismiss")
	print("TESTS: 2000 generated nights; distinct orders=",keys.size(),"; encounters=",distributions,"; ring triggers=",ring_opportunities,"; failures=",failures)
	quit(1 if failures>0 else 0)
