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
const Dialogues = preload("res://scripts/dialogues_05.gd")
const NewPeople = preload("res://scripts/dialogues_07.gd")
const ADDRESS = "Липовая улица, дом 17, квартира 46"
const PEOPLE_COUNT = 7
const Story=preload("res://scripts/story_08.gd")
const BASE_WAIT=Vector2(32.0,42.0)
const PLEAS = [
	"«Помогите! Пожалуйста, откройте!»",
	"«Не оставляйте меня здесь!»",
	"«Прошу вас, впустите меня!»",
	"«Откройте, пожалуйста! Мне страшно!»",
	"«Помогите! Я не могу здесь остаться!»",
	"«Пожалуйста, не уходите!»"
]
const INCIDENTS = [
	{"name":"Ссора на лестнице","image":31,"kind":"incident","intro":"Двое кричат на площадке. Один толкает другого. Они не стучат в твою дверь.","cue":"fight","duration":12.0},
	{"name":"Погоня","image":32,"kind":"incident","intro":"Кто-то в панике бежит по лестнице. В темноте мелькает неестественно высокая фигура.","cue":"chase","duration":10.0},
	{"name":"Тень","image":33,"kind":"incident","intro":"Лампочка гаснет. На стене появляется длинная тень — но на площадке никого.","cue":"shadow","duration":11.0}
]
const COUNT = 18
const DEADLINE = 72.0
const MAX_RINGS = 6
const MORE = preload("res://scripts/people_04.gd").PEOPLE
const EMPTY_SECOND = {"name":"Повторный пустой стук","image":3,"kind":"empty","intro":"Три глухих удара. На площадке ни души.","q1":"Никто не отвечает.","q2":"Из-за перил доносится тихий вздох.","hint":"Пустая лестничная площадка."}
const KITCHEN_NOTES = Story.NOTES
const FIRST_DELAY = 22.0
const CHANNELS = ["НОВОСТИ", "КУЛЬТУРА", "НЕТ СИГНАЛА", "ЭКСТРЕННЫЙ ЭФИР", "МУЛЬТФИЛЬМ", "ДОКУМЕНТАЛЬНЫЙ", "ПОГОДА"]
const NEWS = [
	"МЕСТНЫЕ НОВОСТИ: из-под стражи сбежал опасный преступник. Жителей просят оставаться дома.",
	"СВОДКА: горожане сообщают о длинных тенях на стенах. Источник света не найден.",
	"КАДРЫ НАБЛЮДЕНИЯ: камера записала двух одинаковых людей у одного подъезда.",
	"ПРЯМОЙ ЭФИР: исчезли несколько жильцов. Родственники слышат их голоса за запертыми дверями.",
	"СРОЧНО: дома на Липовой улице обесточены. На частоте 46 слышны неизвестные голоса.",
	"СВИДЕТЕЛИ: на улице кто-то повторяет имена прохожих. Никто не видел лица.",
	"ВОЗМОЖНАЯ АНОМАЛИЯ: тени движутся без людей, записи переданы службе оповещения.",
	"ПРЕДУПРЕЖДЕНИЕ: двойники повторяют слова, но путают детали. Проверьте их воспоминания."
]
const NEWS_FRAMES = [0,1,2,3,0,1,1,3]
const EMERGENCY = [
	"ЭКСТРЕННОЕ СООБЩЕНИЕ: существа повторяют слова, но не помнят прошлого. Спросите обо всём дважды и сравните детали.",
	"ПРЕДУПРЕЖДЕНИЕ: не узнавайте человека только по голосу. Сравнивайте детали в двух ответах.",
	"СВОДКА: держите дверь запертой, если ответы противоречат друг другу. Дождитесь рассвета."
]
# Each incoming caller has a unique conversation; harder calls unlock with fear.
const CALLS = [
	{"name":"Диспетчер","kind":"dispatcher","min":0,"text":"Квартира сорок шесть? Это диспетчер. Слушайте внимательно.","q1":"Станция в подвале передаёт чужие голоса. Запомните номер сигнала: сорок шесть.","q2":"Спросите о прошлой встрече. Они повторяют слова, но путают детали."},
	{"name":"Соседка, кв. 21","kind":"neighbor","min":0,"text":"«Это Вера из двадцать первой. В подъезде кто-то ходит. Я заперлась».","q1":"«Вчера ты помог мне донести продукты. Помнишь?»","q2":"«Я слышала голос человека, которого давно здесь нет». "},
	{"name":"Неизвестный","kind":"whisper","min":40,"text":"В трубке — неровное дыхание. Кто-то очень тихо шепчет: «Ты слышишь?»","q1":"«Я не помню. Зато помню тебя».","q2":"«Посмотри в зеркало. Только не оборачивайся»."},
	{"name":"Эхо","kind":"echo","min":60,"text":"Из трубки доносится твой голос: «Алло? Алло?» Слова звучат чуть раньше, чем ты их произносишь.","q1":"«Кто это? Кто это?» — голос повторяет вопрос.","q2":"«Не клади трубку. Не клади…»"},
	{"name":"Незнакомый номер","kind":"wrong","min":0,"text":"«Алло? Это квартира 45? Простите… Вы тоже слышите шум на лестнице?»","q1":"«Меня зовут Андрей. Я набирал брата, наверное, ошибся».","q2":"«Я слышу шаги этажом выше. Хотя живу на последнем этаже». "},
	{"name":"Служба оповещения","kind":"dispatcher","min":0,"text":"«Служба оповещения. Иногда двойники полностью похожи на соседей».","q1":"«Соединение нестабильно. Город частично обесточен».","q2":"«Если человек помнит прошлое, попросите уточнить деталь». "},
	{"name":"Жильцы снизу","kind":"neighbor","min":0,"text":"«Мы в квартире на первом этаже. В подъезде стало тихо, но мы никому не открываем».","q1":"«Я Наталья, здесь с братом».","q2":"«Видели силуэт у подвального окна. Не выходи». "},
	{"name":"Старый знакомый","kind":"neighbor","min":0,"text":"«Привет. Ты не спишь? В нашем дворе всё погасло».","q1":"«Миша. Мы раньше вместе учились».","q2":"«Не знаю, как объяснить: на улице кто-то зовёт меня моим именем». "},
	{"name":"Аварийная служба","kind":"dispatcher","min":40,"text":"«В подвале давление в трубах скачет. Не оставляйте воду включённой».","q1":"«Слесарь дежурной бригады. До дома добраться не можем».","q2":"«Если вода пошла сама, перекройте кран. Мы разберёмся утром». "},
	{"name":"Голос из подъезда","kind":"whisper","min":40,"text":"«Ты ведь слышал, как стучали? Почему не ответил?»","q1":"В ответ — протяжный шорох, будто по стеклу.","q2":"«Мы ждём. Открой». "},
	{"name":"Последний звонок","kind":"echo","min":60,"text":"«Я вижу свет в твоей квартире. Скоро он погаснет».","q1":"«Ты меня уже видел».","q2":"«Смотри на часы. Времени всё меньше». "},
	{"name":"Чужой голос","kind":"whisper","min":80,"text":"«Не трогай воду. Она уже не вода». В трубке бульканье.","q1":"«Тебе не нужно знать, кто я».","q2":"«Зеркало запомнило твоё лицо». "},
	{"name":"Снятая трубка","kind":"echo","min":80,"text":"Раздаётся скрип. Из трубки слышно то же тиканье, что в твоей гостиной.","q1":"«Я рядом».","q2":"«Тебе осталось совсем немного». "},
	{"name":"Женщина во дворе","kind":"neighbor","min":60,"text":"«Я видела, как кто-то бежал во дворе. Потом фонари погасли».","q1":"«Я из дома напротив. Не подходила к подъезду».","q2":"«Пожалуйста, проверь окно. Я боюсь смотреть». "}
]
const MIRROR_TEXTS = [
	["СЛЫШИШЬ МЕНЯ?", "НЕ ОБОРАЧИВАЙСЯ", "Я ВИЖУ ТЕБЯ"],
	["ТЫ СЛЕДУЮЩИЙ", "ТЫ ИХ НЕ ПУСТИЛ", "ОНО В КВАРТИРЕ"],
	["Я УЖЕ ЗДЕСЬ", "ТЕБЕ НЕ СПРЯТАТЬСЯ", "ПОСМОТРИ НАЗАД"]
]
const YARD_EVENTS = ["качели","фары","двойник","погоня","тень над качелями","тишина"]
const WINDOW_EVENTS = ["фары","фонарь","погоня","двойник","тьма","наблюдатель"]
var rescued_names: Array[String] = []
var lost_names: Array[String] = []
var balcony_open := false
var balcony_due := 65.0
var yard_due := 999.0
var yard_left := 0.0
var yard_event := ""
var last_yard := ""
var window_kind := "погоня"
var last_window := ""
var clue_balcony := false
var fear_tier := 0
var fear_reason := ""
var fear_change := 0
var fear_revision := 0
var archive_clue := false
var secret_trace := false
var journal: Array[String] = []
var evidence_seen: Dictionary = {}
var calm_credit: Dictionary = {}
var calm_actions := 0
var bath_anomaly := false
var director_enabled := true
var director_gap := 0.0
var phone_identity := ""
var answers_seen: Dictionary = {}
var supplemental_due:=0.0
var connection_closed:=false
var mirror_text := ""
var mirror_total := 0.0
var last_mirror_text := ""
var bath_tap := 0 # 0 closed, 1 water, 2 red
var bath_due := 999.0
var bath_left := 0.0
var kitchen_tap := false
var tap_due := 999.0
var tap_left := 0.0
var anomaly_hint := ""
var hint_left := 0.0
var tv_shift_due := 999.0
var active_caller := -1
var phone_questions := [false,false]
var phone_q := ["",""]
var phone_history: Array[String] = []
var dial_counts: Dictionary = {}
var rng := RandomNumberGenerator.new()
var seed_value: int
var deck: Array[Dictionary] = []
var index := -1
var rescued := 0
var rejected := 0
var clue_tv := false
var clue_call := false
var clue_kitchen := false
var clue_hall := false
var clue_mirror := false
var clue_window := false
var fear := 0
var story_variants: Dictionary = {}
var loss_stage := 0
var loss_due := -1.0
var loss_voice := 0
var loss_caption := ""
var loss_count := 0
var male_pleas: Array = []
var female_pleas: Array = []
var mirror_due := 7.0
var mirror_left := 0.0
var mirror_count := 0
var window_due := 8.0
var window_stage := 0
var window_left := 0.0
var window_count := 0
var kitchen_secret := 0
var kitchen_light_on := true
var kitchen_light_due := 25.0
var kitchen_flicker := 0.0
var kitchen_cup_due := 45.0
var ring_cooldown := 0.0
var peek_ring_done := false
var call_order: Array = []
var news_order: Array = []
var news_pos := 0
var news_index := 0
var emergency_order: Array = []
var emergency_pos := 0
var tv_fault_due := 75.0
var tv_fault_left := 0.0
var tv_fault_count := 0
var dial_help_count := 0
var dial_neighbor_count := 0
var phase := "waiting"
var countdown := FIRST_DELAY
var elapsed := 0.0
var wait_duration := FIRST_DELAY
var wait_start_fraction := 0.0
var ending := ""
var current: Dictionary = {}
var ring_due := -1.0
var ring_left := 0.0
var ring_active := false
var ring_checked := false
var ring_count := 0
var repeat_due := -1.0
var asked := [false,false,false,false]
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
	var recent_faces: Array = recent.duplicate()
	for v in pool:
		if v.name in recent: recent_faces.append(v.image)
		if NewPeople.PEOPLE[v.image][0] in recent: recent_faces.append(v.image)
		if v.image in recent_faces: repeated.append(v)
		else: fresh.append(v)
	# Recheck after resolving names from old saved versions.
	for v in fresh.duplicate():
		if v.image in recent_faces:
			fresh.erase(v)
			repeated.append(v)
	_shuffle(fresh)
	_shuffle(repeated)
	fresh.append_array(repeated)
	return fresh.slice(0,amount)

func reset(new_seed: int, recent: Array = [], previous_stories: Dictionary = {}) -> void:
	seed_value = new_seed
	rng.seed = new_seed
	deck.clear()
	story_variants={ }
	var ordinary: Array = []
	for v in VISITORS + EXTRA + ADDED + ORDINARY + MORE:
		if v.kind=="human": ordinary.append(v)
	ordinary.append({"name":"Надежда","image":11,"kind":"human"})
	ordinary.append({"name":"Кирилл","image":29,"kind":"human"})
	var selected := _pick(ordinary,13,recent)
	var roles := ["human","human","human","human","human","human","human","mimic","mimic","mimic","mimic","monster","monster"]
	_shuffle(roles)
	for i in range(selected.size()):
		var person: Dictionary=selected[i].duplicate()
		person.kind=roles[i]
		var alt: Array=NewPeople.PEOPLE[person.image]
		var force_alt:=not Dialogues.STORIES.has(person.image)
		var use_alt:=force_alt or rng.randf()<0.52
		if not force_alt and previous_stories.has(alt[0]) and not previous_stories.has(person.name): use_alt=false
		var choice:=0
		if use_alt:
			person.name=alt[0]
			choice=2
			person.intro=alt[1]
			person.q1=person.name+". "+str(alt[2])
			person.q2=alt[3] if person.kind=="human" else alt[4]
			person.q3=alt[5]
			person.q4=alt[6]
		else:
			var stories: Array=Dialogues.STORIES[person.image]
			choice=rng.randi_range(0,stories.size()-1)
			if previous_stories.has(person.name):
				choice=(int(previous_stories[person.name])+1)%stories.size()
			var story:Array=stories[choice]
			person.intro=story[0]
			person.q1=person.name+". "+str(story[1])
			person.q2=story[2] if person.kind=="human" else story[3]
			person.q3=story[4]
			person.q4=Dialogues.FRIGHTS[person.image][choice]
		# Alternate profiles have one authored history; profile change is preferred on repeat.
		story_variants[person.name]=choice
		person.story_index=choice
		person.memory_first=choice
		person.memory_second=choice if person.kind=="human" else (choice+1)%3
		person.female=person.image in Dialogues.WOMEN or person.image==11
		var bio:Array=Story.BIOS[person.image]
		person.age=int(bio[0])+(3 if use_alt else 0)
		person.profession=bio[1]
		person.manner=bio[2]
		person.q1=str(person.q1)+" Мне %d, работаю: %s." % [person.age,person.profession]
		person.bio="%s, %d лет. %s." % [person.name,person.age,person.profession]
		deck.append(person)
	# Relationships are authored from shared neighbourhood context, not mutable roles.
	for i in range(selected.size()):
		var partner:Dictionary=deck[(i+1)%selected.size()]
		deck[i].related_name=partner.name
		deck[i].q3=str(deck[i].q3)+" Знаю "+str(partner.name)+" по двору — мы видели объявление о ремонте оповещения у подъезда."
		deck[i].q4=str(deck[i].q4)+" ("+str(deck[i].manner)+".)"

	deck.append(EMPTY.duplicate())
	deck.append(EMPTY_SECOND.duplicate())
	var incidents: Array = INCIDENTS.duplicate()
	_shuffle(incidents)
	for i in range(3): deck.append(incidents[i].duplicate())
	_shuffle(deck)
	# Guarantee that one actual visitor may trigger a phone distraction.
	var candidates: Array[int] = []
	for i in range(deck.size()):
		if deck[i].kind not in ["incident","empty"]: candidates.append(i)
	ring_guarantee_index = candidates[rng.randi_range(4,8)]
	index=-1
	rescued=0
	rejected=0
	rescued_names.clear()
	lost_names.clear()
	balcony_open=false
	balcony_due=rng.randf_range(52.0,95.0)
	yard_due=999.0
	yard_left=0.0
	yard_event=""
	last_yard=""
	window_kind="погоня"
	last_window=""
	clue_balcony=false
	clue_tv=false
	clue_call=false
	clue_kitchen=false
	clue_hall=false
	clue_mirror=false
	clue_window=false
	fear=0
	fear_reason=""
	fear_change=0
	fear_revision=0
	archive_clue=false
	secret_trace=false
	journal.clear()
	evidence_seen.clear()
	calm_credit.clear()
	calm_actions=0
	bath_anomaly=false
	director_gap=0.0
	phone_identity=""
	answers_seen.clear()
	connection_closed=false
	loss_stage=0
	loss_due=-1.0
	loss_voice=0
	loss_caption=""
	loss_count=0
	male_pleas=[0,1,2]
	female_pleas=[3,4,5]
	_shuffle(male_pleas)
	_shuffle(female_pleas)
	mirror_due=999.0
	mirror_left=0.0
	mirror_count=0
	window_due=999.0
	window_stage=0
	window_left=0.0
	window_count=0
	kitchen_secret=rng.randi_range(0,2)
	kitchen_light_on=true
	kitchen_light_due=999.0
	kitchen_flicker=0.0
	kitchen_cup_due=rng.randf_range(25.0,55.0)
	ring_cooldown=0.0
	peek_ring_done=false
	call_order=range(CALLS.size())
	var rest:Array=call_order.slice(1)
	_shuffle(rest)
	call_order=[0]+rest
	news_order=range(NEWS.size())
	_shuffle(news_order)
	news_pos=0
	emergency_order=range(EMERGENCY.size())
	_shuffle(emergency_order)
	emergency_pos=0
	tv_fault_left=0.0
	tv_fault_due=999.0 if fear_tier==0 else _interval(35.0,65.0)
	tv_fault_count=0
	dial_help_count=0
	dial_neighbor_count=0
	phase="waiting"
	countdown=FIRST_DELAY
	wait_duration=FIRST_DELAY
	wait_start_fraction=0.0
	elapsed=0
	ending=""
	current={}
	ring_due=-1
	ring_left=0
	ring_active=false
	ring_checked=false
	ring_count=0
	repeat_due=-1
	asked=[false,false,false,false]
	event_elapsed=0
	last_kind=""
	opened=false
	phone_off_hook=false
	phone_last=""
	phone_last_kind=""
	phone_dials=0
	fear_tier=0
	mirror_text=""
	mirror_total=0
	last_mirror_text=""
	bath_tap=0
	bath_due=999.0
	bath_left=0
	kitchen_tap=false
	tap_due=999.0
	tap_left=0
	anomaly_hint=""
	hint_left=0
	tv_shift_due=999.0
	tv_fault_due=999.0
	active_caller=-1
	phone_questions=[false,false]
	phone_q=["",""]
	phone_history.clear()
	dial_counts.clear()
	missed_calls=0
	independent_ring_due=rng.randf_range(65.0,100.0)
	tv_on=true
	tv_channel=0
	tv_due=-1.0
	tv_news_due=rng.randf_range(24.0,39.0)
	_update_tv_text()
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
	countdown=float(current.duration) if phase=="incident" else (14.0 if current.kind=="empty" else DEADLINE)
	event_elapsed=0
	ring_checked=false
	asked=[false,false,false,false]
	incident_observed=false
	repeat_due=rng.randf_range(2.5,6.0) if current.kind=="empty" and rng.randf()<0.30 else -1.0

func inspect() -> void:
	if phase=="incident":
		if not incident_observed:
			incident_seen+=1
			incident_observed=true
			clue_hall=true
		return
	if phase!="visitor" or ring_checked: return
	ring_checked=true
	if not ring_active and not phone_off_hook and ring_due<0 and ring_cooldown<=0 and ring_count<_ring_limit() and (not peek_ring_done or fear_tier>=2) and index>=ring_guarantee_index and current.kind!="empty":
		ring_due=rng.randf_range(1.5,3.8)

func _ring_limit() -> int:
	return 3+fear_tier

func _interval(lo:float,hi:float) -> float:
	return rng.randf_range(lo,hi)*[1.0,1.0,0.72,0.48][fear_tier]

func _hint(value:String, duration:float=9.0) -> void:
	anomaly_hint=value
	hint_left=duration

func change_fear(amount:int, reason:String) -> void:
	var old:=fear
	fear=clampi(fear+amount,0,100)
	if old!=fear:
		fear_change=fear-old
		fear_reason=reason
		fear_revision+=1
		_sync_fear()

func note(key:String, value:String) -> void:
	if evidence_seen.has(key): return
	evidence_seen[key]=true
	journal.append(clock()+"  •  "+value)
	if journal.size()>100: journal.pop_front()

func reward_evidence(key:String) -> void:
	if evidence_seen.has("clue_"+key): return
	note("clue_"+key,Story.EVIDENCE[key])
	change_fear(-mini(3,fear-40) if fear>=40 else -3,"Новая улика")

func collect_evidence() -> void:
	for pair in [["tv",clue_tv],["call",clue_call],["kitchen",clue_kitchen],["hall",clue_hall],["mirror",clue_mirror],["window",clue_window],["balcony",clue_balcony],["archive",archive_clue],["secret",secret_trace]]:
		if pair[1]: reward_evidence(pair[0])

func calm(key:String) -> void:
	if calm_actions>=4 or calm_credit.has(key): return
	calm_credit[key]=true
	calm_actions+=1
	change_fear(-3,"Аномалия устранена")

func may_direct() -> bool:
	return not director_enabled or (phase=="waiting" and countdown>12.0 and director_gap<=0.0 and not ring_active and not phone_off_hook and loss_stage==0 and tv_fault_left<=0 and mirror_left<=0 and window_stage==0 and yard_left<=0 and not bath_anomaly and not kitchen_tap)

func direct() -> void:
	if director_enabled: director_gap=[18.0,24.0,17.0,12.0][fear_tier]

func _sync_fear() -> void:
	var tier:=3 if fear>=80 else (2 if fear>=60 else (1 if fear>=40 else 0))
	if tier==fear_tier: return
	fear_tier=tier
	if tier==0:
		mirror_left=0
		mirror_text=""
		mirror_due=999
		if bath_anomaly: bath_tap=0
		bath_anomaly=false
		bath_due=999
		kitchen_tap=false
		tap_due=999
		yard_event=""
		yard_left=0
		yard_due=999
		window_stage=0
		window_due=999
		kitchen_flicker=0
		tv_fault_left=0
		tv_shift_due=999
		tv_fault_due=999
		return
	mirror_due=minf(mirror_due,_interval(5,10))
	bath_due=minf(bath_due,_interval(9,16))
	tap_due=minf(tap_due,_interval(12,22))
	window_due=minf(window_due,_interval(15,28))
	yard_due=minf(yard_due,_interval(12,24))
	balcony_due=minf(balcony_due,_interval(35,60))
	kitchen_light_due=minf(kitchen_light_due,_interval(8,15))
	tv_fault_due=minf(tv_fault_due,_interval(25,42))
	tv_shift_due=minf(tv_shift_due,_interval(12,24))
	if not tv_on: tv_due=minf(15.0,tv_due if tv_due>=0 else 15.0)
	independent_ring_due=minf(independent_ring_due,_interval(32,65))
	if tier==3 and bath_tap==1:
		bath_tap=0
		bath_due=1.0

func _start_ring() -> bool:
	if ring_active or phone_off_hook or ring_cooldown>0 or ring_count>=_ring_limit(): return false
	active_caller=-1
	# At high fear favor an unlocked uncanny caller, but never repeat an incoming call.
	for candidate in call_order:
		if CALLS[candidate].min<=fear and (active_caller<0 or (ring_count>0 and fear_tier>0 and CALLS[candidate].min>CALLS[active_caller].min)):
			active_caller=candidate
	if active_caller<0: return false
	call_order.erase(active_caller)
	ring_active=true
	ring_left=10.0
	ring_count+=1
	ring_cooldown=[115.0,95.0,75.0,60.0][fear_tier]
	return true

func mirror_alpha() -> float:
	return clampf(minf((mirror_total-mirror_left)/1.6,mirror_left/2.0),0,1)

func wipe_mirror() -> String:
	if mirror_left<=0: return "Стекло мутное, но на нём нет надписей."
	clue_mirror=true
	collect_evidence()
	calm("mirror")
	mirror_left=0
	mirror_text=""
	return "Ты стёр надпись. На стекле остаётся холодный влажный след."

func toggle_bath_tap() -> String:
	if bath_tap>0:
		if bath_anomaly: calm("bath")
		bath_anomaly=false
		bath_tap=0
		bath_left=0
		bath_due=_interval(35,65) if fear_tier>0 else 999.0
		return "Ты перекрыл кран. Трубы ещё дрожат."
	bath_tap=2 if fear_tier>=3 else 1
	bath_left=25.0
	return "Из крана течёт тёмно-красная жидкость. Это похоже на кровь." if bath_tap==2 else "Из крана хлынула холодная вода."

func close_kitchen_tap() -> String:
	if kitchen_tap: calm("kitchen_tap")
	kitchen_tap=false
	tap_left=0
	tap_due=_interval(40,72)
	return "Ты закрыл кран. Вода стихла."

func _shift_channel() -> void:
	var old := tv_channel
	tv_channel=(tv_channel+rng.randi_range(1,CHANNELS.size()-1))%CHANNELS.size()
	assert(tv_channel!=old)
	_update_tv_text()

func _update_tv_text() -> void:
	match tv_channel:
		0:
			if news_pos>=news_order.size():
				var old:=news_index
				_shuffle(news_order)
				if news_order[0]==old:
					var first:Variant=news_order[0]
					news_order[0]=news_order[1]
					news_order[1]=first
				news_pos=0
			news_index=news_order[news_pos]
			news_pos+=1
			tv_text=NEWS[news_index]
		1: tv_text="Архивная музыкальная программа. Запись неизвестного года. Из динамика звучит искажённая мелодия."
		2: tv_text="Нет сигнала. По стеклу бегут помехи. На секунду проступает силуэт."
		3:
			tv_text=EMERGENCY[emergency_order[emergency_pos%emergency_order.size()]]
			emergency_pos+=1
		4: tv_text="Мультфильм «Фонарик и облако». Маленький почтальон ищет свет." if fear_tier<2 else "Мультфильм застывает. Почтальон пропал; фонарь продолжает качаться."
		5: tv_text=Story.TRACE
		6: tv_text="Прогноз: ночью дождь, порывы ветра, к утру туман." if fear_tier<2 else "Прогноз: Липовая улица, дом 17. Освещение не восстановлено. Не покидайте квартиры."

func tv_toggle() -> bool:
	if phase not in ["waiting","visitor","incident"]: return tv_on
	tv_on=not tv_on
	tv_fault_left=0.0
	if tv_on:
		tv_due=-1
		tv_fault_due=999.0 if fear_tier==0 else _interval(35.0,65.0)
		_update_tv_text()
	else:
		# It is never guaranteed immediately: silence before a later unexpected return.
		tv_due=_interval(28.0,58.0) if fear_tier>0 else -1.0
	return tv_on

func tv_next() -> String:
	if not tv_on: return "Телевизор выключен."
	if tv_fault_left>0: return "Экран шипит. Каналы не отвечают."
	tv_channel=(tv_channel+1)%CHANNELS.size()
	_update_tv_text()
	return tv_read()

func tv_read() -> String:
	if not tv_on: return "Экран погас. В комнате слышен только дождь."
	if tv_fault_left>0: return "Телевизор зашипел. Изображение сорвалось."
	if tv_channel==3 or (tv_channel==0 and news_index in [2,3,4,7]): clue_tv=true
	if tv_channel==5: archive_clue=true
	collect_evidence()
	return tv_text

func clue_count() -> int:
	return int(clue_tv)+int(clue_call)+int(clue_kitchen)+int(clue_hall)+int(clue_mirror)+int(clue_window)+int(clue_balcony)

func kitchen_switch() -> bool:
	if phase not in ["waiting","visitor","incident"]: return kitchen_light_on
	kitchen_light_on=not kitchen_light_on
	kitchen_flicker=0.0
	kitchen_light_due=_interval(23.0,48.0) if fear_tier>0 else 999.0
	return kitchen_light_on

func kitchen_search(place:int) -> String:
	if not kitchen_light_on: return "В темноте ничего не разобрать. Включи свет."
	if place==kitchen_secret:
		clue_kitchen=true
		collect_evidence()
		return KITCHEN_NOTES[kitchen_secret]
	match place:
		0: return "Кружка ещё тёплая. Рядом — выцветшая квитанция. Ты не наливал чай."
		1: return "В раковине немытые тарелки; над мусором кружат мухи."
		_: return "За окном пустой двор. На стекле бесшумно стекает дождь."

func advance(dt: float, looking: bool, in_kitchen: bool=false, window_watch: bool=false, mirror_watch: bool=false, balcony_watch: bool=false) -> Array[String]:
	var events: Array[String]=[]
	if phase not in ["waiting","visitor","incident","panic_pending"]: return events
	elapsed+=dt
	director_gap=maxf(0.0,director_gap-dt)
	_sync_fear()
	hint_left=maxf(0.0,hint_left-dt)
	if loss_stage>0:
		loss_due-=dt
		if loss_due<=0:
			match loss_stage:
				1:
					events.append("plea_"+str(loss_voice))
					loss_caption=PLEAS[loss_voice]
					loss_stage=2
					loss_due=rng.randf_range(3.2,4.8)
				2:
					events.append("cry_female" if loss_voice>=3 else "cry_male")
					loss_caption="С площадки доносится крик. Затем всё стихает."
					loss_stage=3
					loss_due=2.5
				3:
					loss_stage=0
					loss_due=-1.0
	if phase=="panic_pending":
		if loss_stage==0:
			countdown-=dt
			if countdown<=0:
				phase="dead"
				ending="panic"
				events.append("panic")
		return events
	# Wind is physical even at zero fear; supernatural events unlock later.
	if not balcony_open:
		balcony_due-=dt
		if balcony_due<=0 and may_direct():
			direct()
			balcony_open=true
			_hint("В ГОСТИНОЙ: ХЛОПНУЛА БАЛКОННАЯ ДВЕРЬ",10)
			events.append("balcony_wind")
	if yard_left>0:
		yard_left=maxf(0.0,yard_left-dt)
		if balcony_watch: clue_balcony=true
		if yard_left==0:
			yard_event=""
			events.append("yard_end")
			yard_due=_interval(44,80)
	elif fear_tier>0:
		yard_due-=dt
		if yard_due<=0 and may_direct():
			direct()
			var options:Array=YARD_EVENTS.slice(0,2 if fear_tier==1 else (4 if fear_tier==2 else 6))
			options.erase(last_yard)
			yard_event=options[rng.randi_range(0,options.size()-1)]
			last_yard=yard_event
			yard_left=15.0
			_hint("ВО ДВОРЕ СЛЫШЕН СТРАННЫЙ ШУМ",12)
			events.append("yard_start")
	if fear_tier>0:
		if mirror_left>0:
			mirror_left=maxf(0.0,mirror_left-dt)
			if mirror_watch: clue_mirror=true
			if mirror_left==0:
				mirror_text=""
				events.append("mirror_end")
		else:
			mirror_due-=dt
			if mirror_due<=0 and may_direct():
				direct()
				var phrases:Array=MIRROR_TEXTS[fear_tier-1].duplicate()
				phrases.erase(last_mirror_text)
				mirror_text=phrases[rng.randi_range(0,phrases.size()-1)]
				last_mirror_text=mirror_text
				mirror_total=23.0 if fear_tier==1 else 29.0
				mirror_left=mirror_total
				mirror_due=_interval(45,80)
				mirror_count+=1
				if mirror_watch: clue_mirror=true
				_hint("ИЗ ВАННОЙ: ЦАРАПАЮЩИЙ ЗВУК",12)
				events.append("mirror_shadow")
		if bath_tap>0:
			bath_left-=dt
			if bath_left<=0:
				bath_tap=0
				bath_anomaly=false
				events.append("bath_stop")
		else:
			bath_due-=dt
			if bath_due<=0 and may_direct():
				direct()
				bath_tap=2 if fear_tier==3 else 1
				bath_anomaly=true
				bath_left=30.0
				bath_due=_interval(45,75)
				_hint("ИЗ ВАННОЙ: ШУМ ВОДЫ",15)
				events.append("bath_blood" if bath_tap==2 else "bath_water")
		if kitchen_tap:
			tap_left-=dt
			if tap_left<=0:
				kitchen_tap=false
				events.append("kitchen_tap_end")
		else:
			tap_due-=dt
			if tap_due<=0 and may_direct():
				direct()
				kitchen_tap=true
				tap_left=25.0
				tap_due=_interval(50,90)
				_hint("НА КУХНЕ ЗАШУМЕЛА ВОДА",12)
				events.append("kitchen_tap")
		if window_stage>0:
			window_left-=dt
			if window_watch and window_stage>=2: clue_window=true
			if window_left<=0:
				window_stage=(window_stage+1)%4
				window_left=3.5 if window_stage==2 else 3.0
				if window_watch and window_stage>=2: clue_window=true
				events.append("window_"+str(window_stage))
				if window_stage==0: window_due=_interval(52,88)
		else:
			window_due-=dt
			if window_due<=0 and may_direct():
				direct()
				window_stage=1
				var options:Array=WINDOW_EVENTS.slice(0,2 if fear_tier==1 else (4 if fear_tier==2 else 6))
				options.erase(last_window)
				window_kind=options[rng.randi_range(0,options.size()-1)]
				last_window=window_kind
				window_left=5.0
				window_count+=1
				_hint("ВО ДВОРЕ МЕРЦАЮТ ФОНАРИ",10)
				events.append("window_1")
	if ring_active:
		ring_left-=dt
		if ring_left<=0:
			ring_active=false
			missed_calls+=1
			phone_history.append(clock()+"  •  Пропущен звонок")
			active_caller=-1
			events.append("ring_end")
	ring_cooldown=maxf(0.0,ring_cooldown-dt)
	independent_ring_due-=dt
	if independent_ring_due<=0:
		if (may_direct() or (not director_enabled and phase=="waiting")) and not looking and _start_ring():
			direct()
			events.append("ring")
			independent_ring_due=_interval(155.0,215.0)
		else: independent_ring_due=rng.randf_range(18.0,35.0)
	if tv_on:
		if tv_fault_left>0:
			tv_fault_left-=dt
			if tv_fault_left<=0:
				tv_fault_left=0
				tv_on=false
				tv_fault_count+=1
				tv_due=_interval(30.0,65.0)
				events.append("tv_fault_off")
		else:
			tv_fault_due-=dt
			if fear_tier>0 and tv_fault_due<=0 and may_direct():
				direct()
				tv_fault_left=1.8
				events.append("tv_fault")
			if fear_tier>0:
				tv_shift_due-=dt
				if tv_shift_due<=0 and may_direct():
					direct()
					_shift_channel()
					tv_shift_due=_interval(38,65)
					events.append("tv_shift")
			tv_news_due-=dt
			if tv_news_due<=0:
				tv_news_due=rng.randf_range(24.0,40.0)
				if tv_channel in [0,3]:
					_update_tv_text()
					events.append("tv_news")
	elif tv_due>=0:
		tv_due-=dt
		if tv_due<=0 and may_direct():
			direct()
			tv_due=-1
			tv_on=true
			tv_fault_due=_interval(45.0,75.0)
			tv_auto_count+=1
			_shift_channel()
			events.append("tv_auto")
	if fear_tier>0:
		if kitchen_flicker>0:
			kitchen_flicker=maxf(0.0,kitchen_flicker-dt)
			if kitchen_flicker==0:
				kitchen_light_on=false
				events.append("kitchen_dark")
		elif kitchen_light_on:
			kitchen_light_due-=dt
			if kitchen_light_due<=0 and may_direct():
				direct()
				kitchen_flicker=2.4
				events.append("kitchen_flicker")
	kitchen_cup_due-=dt
	if kitchen_cup_due<=0:
		if fear_tier>0 and may_direct():
			direct()
			events.append("kitchen_cup")
			kitchen_cup_due=rng.randf_range(45.0,95.0)
		else: kitchen_cup_due=8.0
	if phase in ["visitor","incident"]:
		event_elapsed+=dt
		if ring_due>=0:
			if looking and phase=="visitor":
				ring_due-=dt
				if ring_due<=0:
					ring_due=-1
					if _start_ring():
						countdown=maxf(countdown,30.0)
						peek_ring_done=true
						events.append("ring")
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
			wait_start_fraction=0.85
			countdown=rng.randf_range(BASE_WAIT.x,BASE_WAIT.y)
			wait_duration=countdown
			events.append("hall_end")
		else:
			decide(false,true)
			events.append("timeout")
	collect_evidence()
	return events

func ask(which: int) -> String:
	if phase!="visitor" or which<0 or which>3: return ""
	asked[which]=true
	var value:String=str(current.get(["q1","q2","q3","q4"][which],"В ответ — тишина."))
	note("reply_%d_%d"%[index,which],"%s: %s"%[current.name if asked[0] else "Посетитель",value])
	return value

func _phone_record(name:String) -> void:
	phone_history.append(clock()+"  •  "+name)
	if phone_history.size()>24: phone_history.pop_front()

func answer_phone() -> String:
	if phone_off_hook: return phone_last if not phone_last.is_empty() else "Трубка снята."
	phone_off_hook=true
	phone_questions=[false,false]
	phone_q=["",""]
	if not ring_active or active_caller<0:
		phone_last="В трубке длинный гудок. Можно набрать номер."
		phone_last_kind="dialtone"
		return phone_last
	ring_active=false
	ring_left=0
	var caller:Dictionary=CALLS[active_caller]
	phone_last_kind=caller.kind
	phone_last=caller.text
	phone_q=[caller.q1,caller.q2]
	_phone_record(caller.name+" (входящий)")
	active_caller=-1
	if caller.kind=="dispatcher": clue_call=true
	phone_identity=caller.name
	collect_evidence()
	return phone_last

func phone_query(which:int) -> String:
	if not phone_off_hook or which<0 or which>1 or phone_q[which]=="": return "В трубке нет ответа. Набери номер."
	phone_questions[which]=true
	phone_last=phone_q[which]
	return phone_last

func dial(number: String) -> String:
	if not phone_off_hook: return "Сначала сними трубку."
	var key:="21" if number=="neighbor" else number
	phone_dials+=1
	phone_questions=[false,false]
	phone_q=["",""]
	var count:int=int(dial_counts.get(key,0))+1
	dial_counts[key]=count
	var person:Dictionary={}
	match key:
		"02":
			dial_help_count+=1
			if count<=2: person=CALLS[0 if count==1 else 5]
		"21":
			dial_neighbor_count+=1
			if count==1: person=CALLS[1]
			elif count==2 and fear_tier>=1: person=CALLS[2]
		"47":
			if count==1: person=CALLS[8]
			elif count==2 and fear_tier>=2: person=CALLS[10]
		"00":
			if count==1 and fear_tier>=1: person=CALLS[9 if fear_tier<3 else 11]
		_: pass
	if key=="46" and archive_clue and clue_kitchen and clue_call and clue_tv and not secret_trace:
		secret_trace=true
		collect_evidence()
		phone_identity="Контрольная линия"
		phone_last=Story.PHONE_SECRET
		phone_last_kind="dispatcher"
		phone_q=["Контрольный блок №46 подтверждён. Сохраните журнал до рассвета.","Провод обесточат утром. Сигнал нельзя воспроизводить снова."]
		_phone_record(key+" (контрольная линия)")
		return phone_last
	if not person.is_empty():
		phone_last=person.text
		phone_last_kind=person.kind
		phone_q=[person.q1,person.q2]
		if person.kind=="dispatcher": clue_call=true
		phone_identity=person.name
		collect_evidence()
	else:
		phone_last="Короткие гудки. Линия не отвечает." if count%2==1 else "Долгое шипение. Никто не снял трубку."
		phone_last_kind="busy"
	_phone_record(key+" (исходящий)")
	return phone_last

func hang_up() -> void:
	phone_off_hook=false
	phone_last_kind=""
	phone_identity=""
	phone_last="Трубка на рычаге."
	phone_q=["",""]
	phone_questions=[false,false]

func _schedule_loss() -> void:
	var female:bool=current.get("female",current.image in Dialogues.WOMEN)
	var pool:Array=female_pleas if female else male_pleas
	if pool.is_empty():
		pool.append_array([3,4,5] if female else [0,1,2])
		_shuffle(pool)
	loss_voice=pool.pop_back()
	loss_count+=1
	loss_stage=1
	loss_due=rng.randf_range(0.6,1.4)
	loss_caption=""

func decide(allow: bool, timed_out: bool=false) -> String:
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
	if allow and last_kind=="human":
		rescued+=1
		rescued_names.append(current.name)
		change_fear(-6,"Человек в безопасности")
		note("decision_"+str(index),"Спасён: "+str(current.name))
	elif not allow and last_kind=="human":
		rejected+=1
		lost_names.append(current.name)
		change_fear(21 if timed_out else 16,"Не успел помочь" if timed_out else "Ты оставил человека за дверью")
		_schedule_loss()
	elif timed_out and last_kind in ["mimic","monster"]:
		change_fear(7,"Решение не принято")
	wait_start_fraction=0.85*clampf(event_elapsed/(14.0 if last_kind=="empty" else DEADLINE),0.0,1.0)
	phase="waiting"
	countdown=rng.randf_range(BASE_WAIT.x,BASE_WAIT.y)
	wait_duration=countdown
	if fear>=100:
		phase="panic_pending"
		countdown=1.4
		ring_active=false
		tv_on=false
		tv_fault_left=0.0
		tv_due=-1.0
	if last_kind=="empty": return "empty"
	if not allow and last_kind=="human": return "human_rejected"
	return "saved" if allow else "closed"

func finish() -> void:
	collect_evidence()
	phase="finished"
	ring_active=false
	ring_due=-1
	tv_on=false
	if secret_trace and rescued>0 and clue_count()>=4: ending="secret"
	elif rescued==PEOPLE_COUNT and clue_count()>=4: ending="truth"
	elif rescued==PEOPLE_COUNT: ending="rescue"
	elif rescued>0 and clue_count()>=4: ending="partial_truth"
	elif rescued>0: ending="survive"
	else: ending="alone"

func toggle_balcony() -> String:
	balcony_open=not balcony_open
	if not balcony_open:
		balcony_due=_interval(48,99)
		if fear_tier>0: calm("balcony")
	return "Дверь распахнулась. В лицо ударил холодный ветер." if balcony_open else "Ты прикрыл старую раму. Замок держится плохо."

func window_caption() -> String:
	if window_stage==0: return "Дождь стекает по стеклу. Двор тих."
	if window_stage==1: return "Фонарь за окном начинает мерцать."
	if window_stage==3: return "Двор затих. На мокром асфальте остались только отражения."
	match window_kind:
		"фары": return "У пустой машины вспыхнули фары. За рулём никого."
		"фонарь": return "Один фонарь продолжает гореть после отключения всей улицы."
		"погоня": return "Человек бежит через двор, за ним — длинная тень."
		"двойник": return "Два одинаковых силуэта идут навстречу друг другу."
		"тьма": return "Все фонари погасли. Из темноты слышен короткий крик."
		_: return "Под окном стоит фигура. Она не отводит взгляд."

func yard_caption() -> String:
	match yard_event:
		"качели": return "Качели раскачиваются всё сильнее, хотя площадка пуста."
		"фары": return "У припаркованной машины вспыхнули фары."
		"двойник": return "У гаража стоят две одинаковые тени."
		"погоня": return "Кто-то мчится вдоль гаражей. За ним скользит тень."
		"тень над качелями": return "Над пустыми качелями неподвижно зависла тёмная фигура. Это не похоже на человека."
		"тишина": return "Качели внезапно замерли. Даже дождь кажется тише."
		_: return "Дом напротив обесточен. Ветер раскачивает пустые качели."

func morning_report() -> Array[String]:
	var report: Array[String] = []
	var entry:Array=Story.ENDINGS.get(ending,Story.ENDINGS["survive"])
	report.append(entry[1])
	if ending in ["death","panic"]:
		report.append("Дом №17, Липовая улица. До происшествия укрылись: %d. Не получили помощи: %d." % [rescued,rejected])
		report.append("Городская служба оповещения: линия квартиры №46 больше не отвечает.")
	else:
		report.append("Дом №17 • квартира №46 • Спасены: %d из семерых. Не спасены: %d. Найдено основных улик: %d из 7." % [rescued,rejected,clue_count()])
		if ending=="secret":
			report.append("Свидетель передал контрольный номер 46. Блок 1978 года записывал не голоса, а их отражения; двойники повторяли фразы, но не могли восстановить прошлое. Контрольная линия локализована.")
		elif clue_count()>=4:
			report.append("Следствие обнаружило релейный блок №46. Сигнал воспроизводил голоса жильцов, но не их воспоминания. Записи из квартиры переданы следователям.")
		else:
			report.append("Причина отключения света и странных голосов пока не установлена. Двор оцеплен до завершения проверки.")
	return report

func snapshot() -> Dictionary:
	var result:Dictionary={}
	for prop in get_property_list():
		var key:String=prop.name
		if int(prop.usage)&PROPERTY_USAGE_SCRIPT_VARIABLE and key!="rng" and key!="director_enabled":
			result[key]=get(key)
	result["rng_state"]=rng.state
	return result

func restore(data:Dictionary) -> bool:
	if not data.has("deck") or not data.has("seed_value") or str(data.get("phase","")) not in ["waiting","visitor","incident"]: return false
	var allowed:Dictionary={}
	for prop in get_property_list():
		if int(prop.usage)&PROPERTY_USAGE_SCRIPT_VARIABLE: allowed[prop.name]=true
	for key in data:
		if key in ["rng","director_enabled","rng_state"]: continue
		if allowed.has(key): set(key,data[key])
	rng.seed=seed_value
	rng.state=int(data.rng_state)
	return true

func game_minutes() -> float:
	var duration:=float(current.get("duration",DEADLINE)) if phase=="incident" else (14.0 if current.get("kind","")=="empty" else DEADLINE)
	var fraction:=0.85*clampf(event_elapsed/duration,0.0,1.0) if phase in ["visitor","incident"] else lerpf(wait_start_fraction,1.0,1.0-clampf(countdown/maxf(wait_duration,0.01),0,1))
	var ratio:=0.0 if index<0 else clampf((float(index)+fraction)/float(COUNT),0,1)
	return 1800.0 if phase=="finished" else 1380.0+ratio*420.0

func clock() -> String:
	var m:=int(game_minutes())%1440
	return "%02d:%02d" % [m/60,m%60]
