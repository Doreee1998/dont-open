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
const ADDED = preload("res://scripts/people_02.gd").PEOPLE
const ORDINARY = preload("res://scripts/people_03.gd").PEOPLE
# Paired recollections: a copy mixes up a concrete fact. Not a visual tell.
const MEMORY = [
	[["У входа горела лампа.", "У входа было совершенно темно."], ["Хорошо, у входа ещё есть свет.", "У входа света не было совсем."]],
	[["На улице у подъезда стояла белая машина.", "На улице у подъезда стояла чёрная машина."], ["У белой машины мигнули фары.", "У чёрной машины мигнули фары."]],
	[["У домофона было двое жильцов.", "У домофона никого не было."], ["Те двое у домофона стояли молча.", "У домофона ни души, даже спросить не у кого."]],
	[["В подъезде открыто окно.", "Окно в подъезде закрыто."], ["Из открытого окна сильно дует.", "Стекло целое, окно заперто изнутри."]],
	[["Возле входа лежал красный пакет.", "Возле входа лежал синий пакет."], ["Красный пакет шевельнулся от ветра.", "Синий пакет шевельнулся от ветра."]],
	[["На двери подъезда висит объявление.", "На двери подъезда ничего не висит."], ["То объявление на двери треплет ветром.", "На двери пусто, даже объявления нет."]],
	[["Лифт остался на первом этаже.", "Лифт остался наверху."], ["На первом его двери были открыты.", "Наверху его двери так и не закрылись."]],
	[["Перед дверью снаружи лежал коврик.", "Перед дверью снаружи нет коврика."], ["Коврик у входа насквозь промок.", "Голый пол у входа был в лужах."]]
]
const INCIDENTS = [
	{"name":"Ссора на лестнице","image":31,"kind":"incident","intro":"Двое кричат на площадке. Один толкает другого. Они не стучат в твою дверь.","cue":"fight","duration":12.0},
	{"name":"Погоня","image":32,"kind":"incident","intro":"Кто-то в панике бежит по лестнице. В темноте мелькает неестественно высокая фигура.","cue":"chase","duration":10.0},
	{"name":"Тень","image":33,"kind":"incident","intro":"Лампочка гаснет. На стене появляется длинная тень — но на площадке никого.","cue":"shadow","duration":11.0}
]
const COUNT = 11
const DEADLINE = 36.0
const FIRST_DELAY = 12.0
const CHANNELS = ["НОВОСТИ", "АРХИВ • 1978", "НЕТ СИГНАЛА", "ЭКСТРЕННЫЙ ЭФИР"]
const NEWS = [
	"СРОЧНО: диспетчеры просят не открывать двери незнакомцам. Сообщают о голосах пропавших людей.",
	"НОВОСТИ: в нескольких домах жильцы исчезли. Свидетели говорят, что за дверью стояли их двойники.",
	"СПЕЦВЫПУСК: камеры записали людей, которые неподвижно смотрели в стену несколько часов.",
	"ЭФИР ПРЕРВАН: неизвестный голос повторяет имена жильцов. Сотрудники студии покинули здание."
]
const EMERGENCY = [
	"ЭКСТРЕННОЕ СООБЩЕНИЕ: существа повторяют слова, но не помнят прошлого. Спросите обо всём дважды и сравните детали.",
	"ПРЕДУПРЕЖДЕНИЕ: не узнавайте человека только по голосу. Сравнивайте детали в двух ответах.",
	"СВОДКА: держите дверь запертой, если ответы противоречат друг другу. Дождитесь рассвета."
]
const CALLS = [
	{"kind":"dispatcher","text":"«Диспетчер. Они повторяют чужие слова, но не помнят прошлого. Не верьте голосу»."},
	{"kind":"neighbor","text":"«Это соседка с четвёртого. Я видела, как кто-то пробежал вниз. Квартира 21 пока в безопасности»."},
	{"kind":"whisper","text":"В трубке слышен тяжёлый вдох. Затем тихое шипение. Связь обрывается."},
	{"kind":"echo","text":"В трубке повторяются твои собственные слова. Никто не отвечает на вопрос."},
	{"kind":"wrong","text":"«Алло? Это квартира 45?» После долгой паузы незнакомец кладёт трубку."},
	{"kind":"dispatcher","text":"«Служба оповещения. Если в двух ответах расходятся детали, дверь лучше не открывать»."}
]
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
var phone_off_hook := false
var phone_last := ""
var phone_last_kind := ""
var phone_dials := 0
var missed_calls := 0
var independent_ring_due := 35.0
var tv_on := true
var tv_channel := 0
var tv_due := -1.0
var tv_news_due := 0.0
var tv_text := ""
var tv_auto_count := 0
var incident_seen := 0
var incident_observed := false

func _shuffle(array: Array) -> void:
	for i in range(array.size()-1,0,-1):
		var j := rng.randi_range(0,i)
		var tmp: Variant = array[i]
		array[i] = array[j]
		array[j] = tmp

func _pick(pool: Array, amount: int, recent: Array) -> Array:
	var fresh: Array = []
	var repeated: Array = []
	for v in pool:
		if v.name in recent: repeated.append(v)
		else: fresh.append(v)
	_shuffle(fresh)
	_shuffle(repeated)
	fresh.append_array(repeated)
	return fresh.slice(0,amount)

func reset(new_seed: int, recent: Array = []) -> void:
	seed_value = new_seed
	rng.seed = new_seed
	deck.clear()
	var ordinary: Array = []
	for v in VISITORS + EXTRA + ADDED + ORDINARY:
		if v.kind=="human": ordinary.append(v)
	var selected := _pick(ordinary,8,recent)
	var roles := ["human","human","human","human","human","mimic","mimic","monster"]
	_shuffle(roles)
	for i in range(selected.size()):
		var person: Dictionary=selected[i].duplicate()
		person.kind=roles[i]
		var theme: Array=MEMORY[rng.randi_range(0,MEMORY.size()-1)]
		var remembered:=rng.randi_range(0,1)
		var recalled:=remembered if person.kind=="human" else 1-remembered
		person.q1+=" "+theme[0][remembered]
		person.q2+=" "+theme[1][recalled]
		person.memory_first=remembered
		person.memory_second=recalled
		deck.append(person)
	deck.append(EMPTY.duplicate())
	var incidents: Array = INCIDENTS.duplicate()
	_shuffle(incidents)
	for i in range(2): deck.append(incidents[i].duplicate())
	_shuffle(deck)
	# Guarantee that one actual visitor may trigger a phone distraction.
	var candidates: Array[int] = []
	for i in range(deck.size()):
		if deck[i].kind not in ["incident","empty"]: candidates.append(i)
	ring_guarantee_index = candidates[rng.randi_range(0,candidates.size()-1)]
	index=-1
	rescued=0
	rejected=0
	clue_tv=false
	clue_call=false
	phase="waiting"
	countdown=FIRST_DELAY
	elapsed=0
	ending=""
	current={}
	ring_due=-1
	ring_left=0
	ring_active=false
	ring_checked=false
	ring_count=0
	repeat_due=-1
	asked=[false,false]
	event_elapsed=0
	last_kind=""
	opened=false
	phone_off_hook=false
	phone_last=""
	phone_last_kind=""
	phone_dials=0
	missed_calls=0
	independent_ring_due=rng.randf_range(28.0,46.0)
	tv_on=true
	tv_channel=0
	tv_due=-1.0
	tv_news_due=rng.randf_range(15.0,24.0)
	tv_text=NEWS[rng.randi_range(0,NEWS.size()-1)]
	tv_auto_count=0
	incident_seen=0
	incident_observed=false

func next_visitor() -> void:
	index += 1
	if index >= deck.size():
		finish()
		return
	current=deck[index]
	phase="incident" if current.kind=="incident" else "visitor"
	countdown=float(current.duration) if phase=="incident" else DEADLINE
	event_elapsed=0
	ring_checked=false
	asked=[false,false]
	incident_observed=false
	repeat_due=rng.randf_range(2.5,6.0) if current.kind=="empty" and rng.randf()<0.30 else -1.0

func inspect() -> void:
	if phase=="incident":
		if not incident_observed:
			incident_seen+=1
			incident_observed=true
		return
	if phase!="visitor" or ring_checked: return
	ring_checked=true
	if not ring_active and not phone_off_hook and ring_due<0 and (index==ring_guarantee_index or rng.randf()<0.22):
		ring_due=rng.randf_range(1.5,3.8)

func _start_ring() -> bool:
	if ring_active: return false
	if phone_off_hook:
		missed_calls+=1
		return false
	ring_active=true
	ring_left=15.0
	ring_count+=1
	return true

func _shift_channel() -> void:
	var old := tv_channel
	tv_channel=(tv_channel+rng.randi_range(1,CHANNELS.size()-1))%CHANNELS.size()
	assert(tv_channel!=old)
	_update_tv_text()

func _update_tv_text() -> void:
	match tv_channel:
		0: tv_text=NEWS[rng.randi_range(0,NEWS.size()-1)]
		1: tv_text="Архивная музыкальная программа. Запись неизвестного года. Из динамика звучит искажённая мелодия."
		2: tv_text="Нет сигнала. По стеклу бегут помехи. На секунду проступает силуэт."
		3: tv_text=EMERGENCY[rng.randi_range(0,EMERGENCY.size()-1)]

func tv_toggle() -> bool:
	if phase not in ["waiting","visitor","incident"]: return tv_on
	tv_on=not tv_on
	if tv_on:
		tv_due=-1
		_update_tv_text()
	else:
		# It is never guaranteed immediately: silence before a later unexpected return.
		tv_due=rng.randf_range(10.0,30.0)
	return tv_on

func tv_next() -> String:
	if not tv_on: return "Телевизор выключен."
	tv_channel=(tv_channel+1)%CHANNELS.size()
	_update_tv_text()
	return tv_read()

func tv_read() -> String:
	if not tv_on: return "Экран погас. В комнате слышен только дождь."
	if tv_channel in [0,3]: clue_tv=true
	return tv_text

func advance(dt: float, looking: bool) -> Array[String]:
	var events: Array[String]=[]
	if phase not in ["waiting","visitor","incident"]: return events
	elapsed+=dt
	if ring_active:
		ring_left-=dt
		if ring_left<=0:
			ring_active=false
			missed_calls+=1
			events.append("ring_end")
	independent_ring_due-=dt
	if independent_ring_due<=0:
		independent_ring_due=rng.randf_range(42.0,78.0)
		if _start_ring(): events.append("ring")
	if tv_on:
		tv_news_due-=dt
		if tv_news_due<=0:
			tv_news_due=rng.randf_range(18.0,34.0)
			if tv_channel in [0,3]:
				_update_tv_text()
				events.append("tv_news")
	elif tv_due>=0:
		tv_due-=dt
		if tv_due<=0:
			tv_due=-1
			tv_on=true
			tv_auto_count+=1
			_shift_channel()
			events.append("tv_auto")
	if phase in ["visitor","incident"]:
		event_elapsed+=dt
		if ring_due>=0:
			if looking and phase=="visitor":
				ring_due-=dt
				if ring_due<=0:
					ring_due=-1
					if _start_ring(): events.append("ring")
			else: ring_due=-1
		if repeat_due>=0:
			repeat_due-=dt
			if repeat_due<=0:
				repeat_due=-1
				events.append("knock")
	countdown-=dt
	if countdown<=0:
		if phase=="waiting":
			next_visitor()
			if phase=="finished": events.append("finish")
			elif phase=="incident": events.append("hall_"+str(current.cue))
			else: events.append("knock")
		elif phase=="incident":
			phase="waiting"
			countdown=rng.randf_range(7.0,12.0)
			events.append("hall_end")
		else:
			decide(false)
			events.append("timeout")
	return events

func ask(which: int) -> String:
	if phase!="visitor" or which<0 or which>1: return ""
	asked[which]=true
	return current.q1 if which==0 else current.q2

func answer_phone() -> String:
	if phone_off_hook: return phone_last if not phone_last.is_empty() else "Трубка снята."
	phone_off_hook=true
	if not ring_active:
		phone_last="В трубке длинный гудок. Можно набрать номер."
		phone_last_kind="dialtone"
		return phone_last
	ring_active=false
	ring_left=0
	var caller: Dictionary=CALLS[0] if ring_count==1 else CALLS[rng.randi_range(0,CALLS.size()-1)]
	phone_last_kind=caller.kind
	phone_last=caller.text
	if caller.kind=="dispatcher": clue_call=true
	return phone_last

func dial(number: String) -> String:
	if not phone_off_hook: return "Сначала сними трубку."
	phone_dials+=1
	if number=="02":
		phone_last="«Дежурный. Не открывайте дверь тем, кто не может назвать знакомые детали. Оставайтесь дома»."
		phone_last_kind="dispatcher"
		clue_call=true
	else:
		match phone_dials%3:
			0:
				phone_last="«Не могу говорить. Они на лестнице. Не подходи к глазку слишком близко!» — щелчок."
				phone_last_kind="neighbor"
			1:
				phone_last="Короткие гудки. Линия занята. Попробуй позже."
				phone_last_kind="busy"
			2:
				phone_last="Вместо соседки отвечает чужое дыхание."
				phone_last_kind="whisper"
	return phone_last

func hang_up() -> void:
	phone_off_hook=false
	phone_last_kind=""
	phone_last="Трубка на рычаге."

func decide(allow: bool) -> String:
	if phase!="visitor": return ""
	last_kind=current.kind
	opened=allow
	ring_due=-1
	repeat_due=-1
	if allow and last_kind in ["monster","mimic"]:
		ring_active=false
		phase="dead"
		ending="death"
		return "death"
	if allow and last_kind=="human": rescued+=1
	elif not allow and last_kind=="human": rejected+=1
	phase="waiting"
	countdown=rng.randf_range(7.0,12.0)
	return "empty" if last_kind=="empty" else ("saved" if allow else "closed")

func finish() -> void:
	phase="finished"
	ring_active=false
	ring_due=-1
	tv_on=false
	if rescued>=3 and clue_tv and clue_call: ending="truth"
	elif rescued>=3: ending="rescue"
	elif rescued>0: ending="survive"
	else: ending="alone"

func clock() -> String:
	var duration:=float(current.get("duration",DEADLINE)) if phase=="incident" else DEADLINE
	var fraction:=clampf(event_elapsed/duration,0.0,1.0) if phase in ["visitor","incident"] else 1.0
	var ratio:=0.0 if index<0 else clampf((float(index)+fraction)/float(COUNT),0,1)
	var m:=(23*60+int(ratio*420))%1440
	if phase=="finished": m=360
	return "%02d:%02d" % [m/60,m%60]
