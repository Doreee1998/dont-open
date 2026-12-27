extends SceneTree
const Model=preload("res://scripts/night.gd")
var failures:=0
func check(ok:bool, why:String) -> void:
	if not ok:
		failures+=1
		push_error(why)
func _initialize() -> void:
	var n:=Model.new()
	n.director_enabled=false
	var distributions:Dictionary={"human":0,"mimic":0,"monster":0,"empty":0,"incident":0}
	var keys:Dictionary={}
	var all_people:Dictionary={}
	var roles_by_face:Dictionary={}
	var prior:Array=[]
	var total_repeats:=0
	var story_history:Dictionary={}
	var all_dialogues:Dictionary={}
	for s in range(1,3001):
		n.reset(s,prior,story_history)
		check(n.deck.size()==Model.COUNT,"Incorrect encounter count")
		var names:Dictionary={}
		var faces:Dictionary={}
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
				check(v.image in [4,5,6,9,10,11,13,14,15,16,17,18,22,23,24,25,26,27,29,35,36,37,38,39,40,41,42,43,52,53,54,55,56,57,58,59,60],"Visibly supernatural visitor image")
				check((v.memory_first==v.memory_second)==(v.kind=="human"),"Unfair clue")
				check(v.has("q3") and str(v.q3).length()>10 and v.has("q4") and str(v.q4).length()>10,"Additional questions missing")
				if story_history.has(v.name) and v.story_index<2: check(v.story_index!=story_history[v.name],"Same original story upon returning visitor")
				check(not faces.has(v.image),"Duplicated portrait within night")
				faces[v.image]=true
				all_dialogues[str(v.image)+"/"+str(v.story_index)]=true
				if not roles_by_face.has(v.image): roles_by_face[v.image]={}
				roles_by_face[v.image][v.kind]=true
				if v.image in prior: total_repeats+=1
		check(humans==7 and monsters==6 and incidents==3,"Bad deck composition")
		keys["|".join(unique)]=true
		story_history.merge(n.story_variants,true)
		prior=[]
		for v in n.deck:
			if v.kind not in ["empty","incident"]: prior.append(v.image)
		n.clue_tv=true
		n.clue_call=true
		check(n.kitchen_search(n.kitchen_secret).length()>0 and n.clue_kitchen,"Kitchen secret missing")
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
	check(all_people.size()==72,"Pool did not include all 72")
	check(all_dialogues.size()==107,"Dialogue variants not all used")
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
	n.fear=40
	n._sync_fear()
	var channel:=n.tv_channel
	check(not n.tv_toggle(),"TV off")
	n.tv_due=0.25
	check("tv_auto" in n.advance(0.5,false),"TV doesn't auto-start")
	check(n.tv_on and n.tv_channel!=channel,"TV auto-start didn't change channel")
	n.tv_channel=3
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
	n.ring_cooldown=0
	n.phase="waiting"
	n.countdown=30.0
	n.independent_ring_due=0.1
	n.advance(0.2,false)
	n.advance(11.0,false)
	check(n.missed_calls>=1,"Missed calls not recorded")
	# Every news item is unique within the first news cycle.
	n.reset(3333)
	var headlines:Dictionary={}
	for i in range(Model.NEWS.size()):
		check(not headlines.has(n.tv_text),"Repeated news before exhaustion")
		headlines[n.tv_text]=true
		if i<Model.NEWS.size()-1: n._update_tv_text()
	# An autonomous failure starts and then shuts down the TV.
	n.fear=40
	n._sync_fear()
	n.tv_fault_due=0.1
	check("tv_fault" in n.advance(0.2,false),"TV hiss not scheduled")
	check(n.tv_fault_left>0 and n.tv_on,"TV fault wrong state")
	check("tv_fault_off" in n.advance(2.0,false) and not n.tv_on,"TV didn't shut off")
	n.kitchen_light_due=0.1
	check("kitchen_flicker" in n.advance(0.2,false,true),"No kitchen flicker")
	check("kitchen_dark" in n.advance(2.5,false,true) and not n.kitchen_light_on,"Light didn't go out")
	check(not n.clue_kitchen and n.kitchen_search(n.kitchen_secret).begins_with("В темноте"),"Dark secret readable")
	check(n.kitchen_switch(),"Light switch didn't restore")
	n.kitchen_search(n.kitchen_secret)
	check(n.clue_kitchen,"Secret not collected")
	# Simulate ordinary full-length nights at one-second intervals.
	var max_calls:=0
	var min_gap:=9999.0
	var total_calls:=0
	var total_seconds:=0.0
	n.director_enabled=true
	for seed in range(1001,1151):
		n.reset(seed)
		var last_call:=-9999.0
		var texts:Dictionary={}
		var loops:=0
		while n.phase not in ["finished","dead"] and loops<1300:
			loops+=1
			var looking:=n.phase=="visitor" and n.event_elapsed>3.0
			if looking: n.inspect()
			var events:=n.advance(1.0,looking,loops%37<10)
			if "ring" in events:
				if last_call>=0: min_gap=minf(min_gap,n.elapsed-last_call)
				last_call=n.elapsed
				var response:=n.answer_phone()
				check(not texts.has(response),"Repeated phone dialogue within night")
				texts[response]=true
				n.hang_up()
			if n.phase=="visitor" and n.event_elapsed>18.0:
				n.decide(n.current.kind=="human")
		check(n.phase=="finished","Timed simulation did not finish")
		check(n.ring_count<=3,"Too many calls")
		max_calls=maxi(max_calls,n.ring_count)
		total_calls+=n.ring_count
		total_seconds+=n.elapsed
	check(min_gap>=115.0,"Phone cooldown too short")
	print("Phone pacing: max=",max_calls," min gap=",min_gap," average=",float(total_calls)/150.0," night average seconds=",total_seconds/150.0)
	check(total_seconds/150.0>=900 and total_seconds/150.0<=1200,"Average night not within target")
	n.director_enabled=false
	# Fear and consequences are based on choices, not monster appearance.
	n.reset(44)
	var person:Dictionary=Model.VISITORS[0].duplicate()
	n.phase="visitor"
	n.current=person
	check(n.decide(false)=="human_rejected" and n.fear==16 and n.loss_stage==1,"Wrong refusal fear")
	var order:Array[String]=[]
	for i in range(45):
		for event in n.advance(0.2,false):
			if event.begins_with("plea_") or event.begins_with("cry_"): order.append(event)
	check(order.size()==2 and order[0].begins_with("plea_") and order[1].begins_with("cry_"),"Plea not before scream")
	n.reset(45)
	n.phase="visitor"
	n.current=person
	n.countdown=0.1
	n.advance(0.2,false)
	check(n.fear==21 and n.rejected==1,"Human timeout fear")
	n.reset(46)
	n.phase="visitor"
	n.current=Model.VISITORS[3].duplicate()
	n.decide(false)
	check(n.fear==0,"Correct refusal penalized")
	n.phase="visitor"
	n.current=Model.VISITORS[3].duplicate()
	n.decide(false,true)
	check(n.fear==7,"Ignored threat fear")
	n.phase="visitor"
	n.current=Model.EMPTY.duplicate()
	n.decide(false,true)
	check(n.fear==7,"Empty knock timeout penalized")
	n.reset(47)
	n.fear=84
	n.phase="visitor"
	n.current=person
	n.decide(false)
	check(n.fear==100 and n.phase=="panic_pending" and not n.tv_on,"Fear maximum did not darken apartment")
	order=[]
	for i in range(60):
		for event in n.advance(0.2,false):
			if event.begins_with("plea_") or event.begins_with("cry_") or event=="panic": order.append(event)
	check(order.size()==3 and order[0].begins_with("plea_") and order[1].begins_with("cry_") and order[2]=="panic","Panic interrupts loss sequence")
	check(n.phase=="dead" and n.ending=="panic","Panic ending")
	n.reset(48)
	for k in ["mirror_due","window_due","bath_due","tap_due","kitchen_light_due","tv_fault_due","tv_shift_due"]: n.set(k,0.1)
	var none:=n.advance(0.2,false,true,true,true)
	check(not none.has("mirror_shadow") and not none.has("window_1") and not none.has("bath_water") and not none.has("kitchen_tap") and not none.has("tv_fault") and not none.has("kitchen_flicker"),"Anomalies at fear zero")
	n.reset(48)
	n.fear=40
	n._sync_fear()
	n.mirror_due=0.1
	check("mirror_shadow" in n.advance(0.2,false,false,false,true) and n.clue_mirror and not n.mirror_text.is_empty(),"Mirror writing missing")
	check(n.wipe_mirror().length()>0 and n.mirror_left==0,"Cannot wipe writing")
	n.fear=40
	n._sync_fear()
	n.mirror_due=0.1
	n.advance(0.2,false)
	check(n.mirror_left>0 and n.hint_left>0,"Bathroom lure not independent of room")
	n.mirror_left=0.1
	check("mirror_end" in n.advance(0.2,false),"Mirror writing never ended")
	n.bath_tap=0
	n.bath_due=0.1
	check("bath_water" in n.advance(0.2,false) and n.bath_tap==1,"Bathroom water at 40")
	n.toggle_bath_tap()
	check(n.bath_tap==0,"Can't stop bath water")
	n.fear=40
	n._sync_fear()
	n.kitchen_tap=false
	n.tap_due=0.1
	check("kitchen_tap" in n.advance(0.2,false) and n.kitchen_tap,"Water at kitchen")
	n.close_kitchen_tap()
	check(not n.kitchen_tap,"Kitchen tap closing")
	n.fear=60
	n._sync_fear()
	n.window_stage=0
	n.window_due=0.1
	check("window_1" in n.advance(0.2,false,true,true,false),"Lamp flicker missing")
	check("window_2" in n.advance(5.1,false,true,true,false) and n.clue_window,"Window chase missing")
	check("window_3" in n.advance(3.6,false,true,true,false),"Window chase follow-up missing")
	check("window_0" in n.advance(3.1,false,true,true,false),"Window never clears")
	n.tv_on=true
	n.tv_fault_left=0
	n.tv_fault_due=999
	n.tv_shift_due=0.1
	check("tv_shift" in n.advance(0.2,false),"TV channel anomaly")
	n.fear=80
	n._sync_fear()
	n.bath_tap=0
	n.bath_due=0.1
	check("bath_blood" in n.advance(0.2,false) and n.bath_tap==2,"Red water at 80")
	n.toggle_bath_tap()
	check(n.bath_tap==0,"Can't stop red water")
	n.toggle_bath_tap()
	check(n.bath_tap==2,"High fear tap manually opened as red")
	n.reset(99)
	check(n.clock()=="23:00" and n.fear_tier==0 and n.mirror_text=="" and n.bath_tap==0,"Night state reset")
	n.fear=95
	n._sync_fear()
	var callers:Dictionary={}
	for i in range(6):
		n.ring_cooldown=0
		check(n._start_ring(),"High fear missed call")
		var first:=n.answer_phone()
		check(not callers.has(first),"Duplicate high fear incoming")
		callers[first]=true
		check(n.phone_query(0)!=first and n.phone_questions[0],"Phone follow-up missing")
		check(n.phone_query(1)!=first and n.phone_questions[1],"Second phone follow-up missing")
		n.hang_up()
	check(not n._start_ring(),"Fear tier call limit")
	n.answer_phone()
	check(n.dial("47").contains("трубах") and n.phone_query(1).length()>10,"47 number")
	check(n.dial("00").contains("воду"),"Secret number")
	check(n.phone_history.size()==8,"Call history")
	n.finish()
	check(n.ending=="alone" and n.morning_report().size()==3,"Alone report")
	n.reset(117)
	n.rescued=7
	n.finish()
	check(n.ending=="rescue" and n.morning_report()[1].contains("7 из семерых"),"Full rescue report")
	n.reset(118)
	n.rescued=4
	n.rejected=3
	n.finish()
	check(n.ending=="survive" and n.morning_report()[1].contains("3") and n.morning_report()[1].contains("4"),"Partial report")
	n.clue_tv=true
	n.clue_call=true
	n.clue_hall=true
	n.clue_balcony=true
	n.finish()
	check(n.ending=="partial_truth","Partial truth")
	n.reset(119)
	n.balcony_due=0.1
	check("balcony_wind" in n.advance(0.2,false) and n.balcony_open,"Wind opens balcony")
	n.toggle_balcony()
	check(not n.balcony_open and n.balcony_due>30,"Close balcony")
	n.fear=95
	n._sync_fear()
	var seen_yard:Dictionary={}
	var seen_window:Dictionary={}
	for i in range(35):
		n.phase="waiting"
		n.countdown=9999
		n.yard_left=0
		n.yard_due=0.1
		n.window_stage=0
		n.window_due=0.1
		n.advance(0.2,false,false,false,false,true)
		seen_yard[n.yard_event]=true
		seen_window[n.window_kind]=true
		n.advance(0.2,false,false,false,false,true)
	check(seen_yard.size()==6 and seen_window.size()==6 and n.clue_balcony,"High fear event variety")
	n.finish()
	check(n.clock()=="06:00" and n.game_minutes()==1800.0,"Dawn clock")
	print("Fear and anomalies: wrong decision, timeout, safe refusal, dialogue order, mirror and window, panic all tested")
	print("TESTS: 3000 nights; distinct orders=",keys.size(),"; visitor pool=",all_people.size(),"; repeats from previous night=",total_repeats,"; encounters=",distributions,"; failures=",failures)
	quit(1 if failures>0 else 0)
