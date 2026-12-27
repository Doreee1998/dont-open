extends SceneTree
const Model=preload("res://scripts/night.gd")
var failures:=0
func check(ok:bool, why:String) -> void:
	if not ok:
		failures+=1
		push_error(why)
func _initialize() -> void:
	var n:=Model.new()
	var distributions:Dictionary={"human":0,"mimic":0,"monster":0,"empty":0,"incident":0}
	var keys:Dictionary={}
	var all_people:Dictionary={}
	var roles_by_face:Dictionary={}
	var prior:Array=[]
	var total_repeats:=0
	for s in range(1,3001):
		n.reset(s,prior)
		check(n.deck.size()==Model.COUNT,"Incorrect encounter count")
		var names:Dictionary={}
		var humans:=0
		var monsters:=0
		var incidents:=0
		var unique:=PackedStringArray()
		for v in n.deck:
			check(not names.has(v.name),"Repeated encounter")
			names[v.name]=true
			distributions[v.kind]+=1
			unique.append(v.name)
			if v.kind=="human": humans+=1
			if v.kind in ["mimic","monster"]: monsters+=1
			if v.kind=="incident": incidents+=1
			if v.kind not in ["empty","incident"]:
				all_people[v.name]=true
				check(v.image in [4,5,6,9,10,13,14,15,16,17,18,22,23,24,25,26,27,35,36,37,38,39,40,41,42,43],"Visibly supernatural visitor image")
				check((v.memory_first==v.memory_second)==(v.kind=="human"),"Unfair clue")
				if not roles_by_face.has(v.image): roles_by_face[v.image]={}
				roles_by_face[v.image][v.kind]=true
				if v.name in prior: total_repeats+=1
		check(humans==5 and monsters==3 and incidents==2,"Bad deck composition")
		keys["|".join(unique)]=true
		prior=[]
		for v in n.deck:
			if v.kind not in ["empty","incident"]: prior.append(v.name)
		n.clue_tv=true
		n.clue_call=true
		for i in range(Model.COUNT):
			n.next_visitor()
			n.inspect()
			if n.phase=="incident":
				check(n.decide(true)=="","Incident must not open door")
				n.advance(float(n.current.duration)+0.1,true)
				check(n.phase=="waiting","Incident not cleared")
			else:
				if n.advance(4.0,true).has("ring"):
					n.answer_phone()
					n.hang_up()
				if n.current.kind=="human":
					check(n.decide(true)=="saved","Human rescue")
				else:
					check(n.decide(false)!="death","Safe refusal")
		n.next_visitor()
		check(n.phase=="finished" and n.ending=="truth","Perfect run not ending with truth")
	check(keys.size()>2900,"Generation does not vary enough")
	check(all_people.size()==26,"Pool did not include all 26")
	for roles in roles_by_face.values():
		check(roles.size()==3,"Visitor appearance reveals role")
	check(total_repeats==0,"Prior-night identity exclusion failed")
	n.reset(78)
	n.next_visitor()
	n.phase="visitor"
	n.current=Model.VISITORS[3].duplicate()
	check(n.decide(true)=="death" and n.phase=="dead","Mimic opening must kill")
	n.reset(79)
	check(n.phase=="waiting" and n.rescued==0 and not n.clue_call and n.ending=="","Restart didn't reset state")
	check(n.tv_on and not n.phone_off_hook,"Restart didn't reset media")
	n.next_visitor()
	n.phase="visitor"
	n.current=Model.EMPTY.duplicate()
	check(n.decide(true)=="empty" and n.rescued==0,"Empty door")
	n.reset(80)
	n.next_visitor()
	n.phase="visitor"
	n.current=Model.VISITORS[0].duplicate()
	n.countdown=Model.DEADLINE
	check("timeout" in n.advance(Model.DEADLINE+1,false),"No timeout")
	check(n.phase=="waiting","Timeout doesn't dismiss")
	n.reset(1234)
	var channel:=n.tv_channel
	check(not n.tv_toggle(),"TV off")
	n.tv_due=0.25
	check("tv_auto" in n.advance(0.5,false),"TV doesn't auto-start")
	check(n.tv_on and n.tv_channel!=channel,"TV auto-start didn't change channel")
	n.tv_channel=0
	n.tv_read()
	check(n.clue_tv,"News clue")
	n.independent_ring_due=0.1
	check("ring" in n.advance(0.2,false),"Independent phone call")
	n.answer_phone()
	check(n.phone_off_hook and not n.ring_active and n.clue_call,"Ring answer")
	n.hang_up()
	check(not n.phone_off_hook,"Hang up")
	n.answer_phone()
	check(n.dial("02").length()>0 and n.clue_call,"Dial emergency")
	n.hang_up()
	n.independent_ring_due=0.1
	n.advance(0.2,false)
	n.advance(16.0,false)
	check(n.missed_calls>=1,"Missed calls not recorded")
	print("TESTS: 3000 nights; distinct orders=",keys.size(),"; visitor pool=",all_people.size(),"; repeats from previous night=",total_repeats,"; encounters=",distributions,"; failures=",failures)
	quit(1 if failures>0 else 0)
