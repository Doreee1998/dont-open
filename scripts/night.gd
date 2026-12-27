class_name Night
extends RefCounted
## Pure state machine: no screen or sound dependencies. A fresh run gets a new seed.
const VISITORS = [
	{"name":"Вера Петровна","image":4,"kind":"human","intro":"Сынок, это я… Из квартиры двадцать первой. Пусти, пожалуйста.","q1":"Вера Петровна. С двадцать первого. Мы с тобой ещё солью менялись.","q2":"Лампочка перегорела. Я споткнулась о ступеньку, вот и трясусь.","hint":"Она ёжится и растирает руки. Дыхание сбивается от волнения."},
	{"name":"Сергей","image":5,"kind":"human","intro":"Сосед! Серёга с третьего. В подъезде кто-то ходит.","q1":"Сергей, квартира 18. Ключи потерял, когда свет погас.","q2":"Домофон не отвечает. Слышал, как кто-то зовёт из подвала.","hint":"Он отводит взгляд, прислушивается к лестнице."},
	{"name":"Лиза","image":6,"kind":"human","intro":"Пожалуйста, не уходите. Я из соседнего дома.","q1":"Лиза. Шла от остановки. Мама не берёт трубку.","q2":"Мой шарф зацепился за перила. Тут темно, я боюсь.","hint":"На шарфе видны мокрые пятна. Она моргает и дрожит."},
	{"name":"Незнакомец","image":7,"kind":"mimic","intro":"Добрый вечер. Я ваш сосед. Откройте, мне холодно.","q1":"Я ваш сосед. Я ваш сосед. Это ведь достаточно?","q2":"Я не помню, откуда пришёл. Но знаю, что вы сейчас один.","hint":"Он долго не моргает. Улыбка не меняется даже при паузе."},
	{"name":"Существо","image":8,"kind":"monster","intro":"Открой. Открой. Открой.","q1":"Твой голос… я могу говорить твоим голосом.","q2":"Я уже внутри. Просто поверни ключ.","hint":"Силуэт слишком высокий. Длинные пальцы не похожи на человеческие."},
]
const EXTRA = [
	{"name":"Виктор","image":9,"kind":"human","intro":"Я из аварийной службы. Не надо мне открывать сразу, я подожду.","q1":"Виктор. Третий подъезд, подвал заливает. Телефон у меня сел.","q2":"Соседка с первого звала на помощь. Потом вдруг замолчала.","hint":"На рабочей куртке видны потёртости. Он дышит тяжело."},
	{"name":"Ольга","image":10,"kind":"human","intro":"Я заблудилась… Можно хотя бы немного погреться?","q1":"Ольга. Живу в пятом доме на этой улице. Муж потерялся.","q2":"Я бежала под дождём, в подъезде погас свет. Не видела куда идёт лестница.","hint":"Волосы мокрые, руки дрожат."},
	{"name":"Женщина без имени","image":11,"kind":"mimic","intro":"Мне сказали, что вы откроете. Вы всегда открываете.","q1":"Я… я ваша соседка. Назовите моё имя, я его вспомню.","q2":"Дождь? Я не слышала дождя. Я не слышала ничего.","hint":"Она смотрит прямо в глазок и не моргает."}
]
const EMPTY = {"name":"Никого","image":3,"kind":"empty","intro":"За дверью никого нет.","q1":"В ответ — тишина.","q2":"Где-то внизу скрипнула ступенька.","hint":"Пустая лестничная площадка. Свет едва заметно дрожит."}
const COUNT = 8
const DEADLINE = 33.0
const FIRST_DELAY = 12.0
var rng := RandomNumberGenerator.new()
var seed_value: int
var deck: Array[Dictionary] = []
var index := -1
var rescued := 0
var rejected := 0
var clue_tv := false
var clue_call := false
var phase := "waiting"
var countdown := FIRST_DELAY
var elapsed := 0.0
var ending := ""
var current: Dictionary = {}
var ring_due := -1.0
var ring_left := 0.0
var ring_active := false
var ring_checked := false
var ring_count := 0
var repeat_due := -1.0
var asked := [false,false]
var event_elapsed := 0.0
var last_kind := ""
var ring_guarantee_index := 0
var opened := false

func reset(new_seed: int) -> void:
	seed_value = new_seed
	rng.seed = new_seed
	deck.clear()
	# Five original identities, one empty landing and two unique extra visitors.
	for v in VISITORS:
		deck.append(v.duplicate())
	deck.append(EMPTY.duplicate())
	var extras: Array = EXTRA.duplicate(true)
	for i in range(2):
		var pick := rng.randi_range(0,extras.size()-1)
		deck.append(extras[pick])
		extras.remove_at(pick)
	# Fisher–Yates, deterministic with seed. First event is not required to be a human.
	for i in range(deck.size()-1,0,-1):
		var j := rng.randi_range(0,i)
		var tmp := deck[i]
		deck[i] = deck[j]
		deck[j] = tmp
	# Guarantee one opportunity to see a ringing phone in the alpha; otherwise 15% per inspected visitor.
	ring_guarantee_index = rng.randi_range(1,4)
	index = -1
	rescued = 0
	rejected = 0
	clue_tv = false
	clue_call = false
	phase = "waiting"
	countdown = FIRST_DELAY
	elapsed = 0
	ending = ""
	current = {}
	ring_due = -1
	ring_left = 0
	ring_active = false
	ring_checked = false
	ring_count = 0
	repeat_due = -1
	asked = [false,false]
	event_elapsed = 0
	last_kind = ""
	opened = false

func next_visitor() -> void:
	index += 1
	if index >= deck.size():
		finish()
		return
	current = deck[index]
	phase = "visitor"
	countdown = DEADLINE
	event_elapsed = 0
	ring_checked = false
	asked = [false,false]
	repeat_due = rng.randf_range(2.5,6.0) if current.kind == "empty" and rng.randf() < 0.30 else -1.0

func inspect() -> void:
	if phase != "visitor" or ring_checked:
		return
	ring_checked = true
	if not ring_active and ring_due < 0 and (index == ring_guarantee_index or rng.randf() < 0.15):
		ring_due = rng.randf_range(1.5,3.8)

func advance(dt: float, looking: bool) -> Array[String]:
	var events: Array[String] = []
	if phase not in ["waiting","visitor"]:
		return events
	elapsed += dt
	if ring_active:
		ring_left -= dt
		if ring_left <= 0:
			ring_active = false
			events.append("ring_end")
	if phase == "visitor":
		event_elapsed += dt
		if ring_due >= 0:
			if looking:
				ring_due -= dt
				if ring_due <= 0:
					ring_due = -1
					ring_active = true
					ring_left = 12.0
					ring_count += 1
					events.append("ring")
			else:
				ring_due = -1
		if repeat_due >= 0:
			repeat_due -= dt
			if repeat_due <= 0:
				repeat_due = -1
				events.append("knock")
	countdown -= dt
	if countdown <= 0:
		if phase == "waiting":
			next_visitor()
			events.append("finish" if phase == "finished" else "knock")
		else:
			decide(false)
			events.append("timeout")
	return events

func ask(which: int) -> String:
	if phase != "visitor" or which < 0 or which > 1:
		return ""
	asked[which] = true
	return current.q1 if which == 0 else current.q2

func answer_phone() -> String:
	if not ring_active:
		return "В трубке — гудки. Никто не звонит."
	ring_active = false
	ring_left = 0
	var signal_good := ring_count == 1 or rng.randf() < 0.6
	if signal_good:
		clue_call = true
		return "«Это диспетчер. Они повторяют чужие слова, но не помнят прошлого. Не верьте голосу»."
	return "В трубке слышно тяжёлое дыхание. Затем — щелчок."

func decide(allow: bool) -> String:
	if phase != "visitor":
		return ""
	last_kind = current.kind
	opened = allow
	ring_due = -1
	repeat_due = -1
	if allow and last_kind in ["monster","mimic"]:
		ring_active = false
		phase = "dead"
		ending = "death"
		return "death"
	if allow and last_kind == "human":
		rescued += 1
	elif not allow and last_kind == "human":
		rejected += 1
	phase = "waiting"
	countdown = rng.randf_range(7.0,12.0)
	return "empty" if last_kind == "empty" else ("saved" if allow else "closed")

func finish() -> void:
	phase = "finished"
	ring_active = false
	ring_due = -1
	if rescued >= 3 and clue_tv and clue_call:
		ending = "truth"
	elif rescued >= 3:
		ending = "rescue"
	elif rescued > 0:
		ending = "survive"
	else:
		ending = "alone"

func clock() -> String:
	var fraction := clampf(event_elapsed / DEADLINE,0.0,1.0) if phase == "visitor" else 1.0
	var ratio := 0.0 if index < 0 else clampf((float(index) + fraction) / float(COUNT),0,1)
	var m := (23*60 + int(ratio*420)) % 1440
	if phase == "finished":
		m = 360
	return "%02d:%02d" % [m/60,m%60]
