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
const DEADLINE = 44.0
const MAX_RINGS = 3
const MORE = preload("res://scripts/people_04.gd").PEOPLE
const EMPTY_SECOND = {"name":"Повторный пустой стук","image":3,"kind":"empty","intro":"Три глухих удара. На площадке ни души.","q1":"Никто не отвечает.","q2":"Из-за перил доносится тихий вздох.","hint":"Пустая лестничная площадка."}
const KITCHEN_NOTES = [
	"На столе лежит записка: «Они не помнят вчерашнего дня. Если кто-то врёт, сравни детали».",
	"За стопкой тарелок лежит мокрый лист: «Не верьте отражениям. Двойники приходят после тьмы».",
	"В оконной раме зажата выцветшая записка: «Сигнал из подъезда слышен до рассвета. Это не люди»."
]
const FIRST_DELAY = 12.0
const CHANNELS = ["НОВОСТИ", "АРХИВ • 1978", "НЕТ СИГНАЛА", "ЭКСТРЕННЫЙ ЭФИР"]
const NEWS = [
	"МЕСТНЫЕ НОВОСТИ: из-под стражи сбежал опасный преступник. Жителей просят оставаться дома.",
	"СВОДКА: горожане сообщают о длинных тенях на стенах. Источник света не найден.",
	"КАДРЫ НАБЛЮДЕНИЯ: камера записала двух одинаковых людей у одного подъезда.",
	"ПРЯМОЙ ЭФИР: исчезли несколько жильцов. Родственники слышат их голоса за запертыми дверями.",
	"СРОЧНО: в трёх районах пропал свет. Диспетчеры не отвечают на звонки.",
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
	for v in pool:
		if v.name in recent: repeated.append(v)
		else: fresh.append(v)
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
	var selected := _pick(ordinary,13,recent)
	var roles := ["human","human","human","human","human","human","human","mimic","mimic","mimic","mimic","monster","monster"]
	_shuffle(roles)
	for i in range(selected.size()):
		var person: Dictionary=selected[i].duplicate()
		person.kind=roles[i]
		var stories: Array=Dialogues.STORIES[person.image]
		var choice:=rng.randi_range(0,stories.size()-1)
		if previous_stories.has(person.name):
			choice=(int(previous_stories[person.name])+1)%stories.size()
		story_variants[person.name]=choice
		var story:Array=stories[choice]
		person.intro=story[0]
		person.q1=person.name+". "+str(story[1])
		person.q2=story[2] if person.kind=="human" else story[3]
		person.q3=story[4]
		person.q4=Dialogues.FRIGHTS[person.image][choice]
		person.story_index=choice
		person.memory_first=choice
		person.memory_second=choice if person.kind=="human" else 1-choice
		person.female=person.image in Dialogues.WOMEN
		deck.append(person)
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
	clue_tv=false
	clue_call=false
	clue_kitchen=false
	clue_hall=false
	clue_mirror=false
	clue_window=false
	fear=0
	loss_stage=0
	loss_due=-1.0
	loss_voice=0
	loss_caption=""
	loss_count=0
	male_pleas=[0,1,2]
	female_pleas=[3,4,5]
	_shuffle(male_pleas)
	_shuffle(female_pleas)
	mirror_due=rng.randf_range(4.0,9.0)
	mirror_left=0.0
	mirror_count=0
	window_due=rng.randf_range(3.0,8.0)
	window_stage=0
	window_left=0.0
	window_count=0
	kitchen_secret=rng.randi_range(0,2)
	kitchen_light_on=true
	kitchen_light_due=rng.randf_range(7.0,15.0)
	kitchen_flicker=0.0
	kitchen_cup_due=rng.randf_range(25.0,55.0)
	ring_cooldown=0.0
	peek_ring_done=false
	call_order=[0,1,2,3,4,5]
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
	tv_fault_due=rng.randf_range(65.0,105.0)
	tv_fault_count=0
	dial_help_count=0
	dial_neighbor_count=0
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
	asked=[false,false,false,false]
	event_elapsed=0
	last_kind=""
	opened=false
	phone_off_hook=false
	phone_last=""
	phone_last_kind=""
	phone_dials=0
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
	if not ring_active and not phone_off_hook and ring_due<0 and ring_cooldown<=0 and ring_count<MAX_RINGS and not peek_ring_done and index>=ring_guarantee_index and current.kind!="empty":
		ring_due=rng.randf_range(1.5,3.8)

func _start_ring() -> bool:
	if ring_active or phone_off_hook or ring_cooldown>0 or ring_count>=MAX_RINGS: return false
	ring_active=true
	ring_left=8.0
	ring_count+=1
	ring_cooldown=115.0
	return true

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

func tv_toggle() -> bool:
	if phase not in ["waiting","visitor","incident"]: return tv_on
	tv_on=not tv_on
	tv_fault_left=0.0
	if tv_on:
		tv_due=-1
		tv_fault_due=rng.randf_range(65.0,105.0)
		_update_tv_text()
	else:
		# It is never guaranteed immediately: silence before a later unexpected return.
		tv_due=rng.randf_range(28.0,58.0)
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
	if tv_channel==3 or (tv_channel==0 and news_index in [2,3,7]): clue_tv=true
	return tv_text

func clue_count() -> int:
	return int(clue_tv)+int(clue_call)+int(clue_kitchen)+int(clue_hall)+int(clue_mirror)+int(clue_window)

func kitchen_switch() -> bool:
	if phase not in ["waiting","visitor","incident"]: return kitchen_light_on
	kitchen_light_on=not kitchen_light_on
	kitchen_flicker=0.0
	kitchen_light_due=rng.randf_range(23.0,48.0)
	return kitchen_light_on

func kitchen_search(place:int) -> String:
	if not kitchen_light_on: return "В темноте ничего не разобрать. Включи свет."
	if place==kitchen_secret:
		clue_kitchen=true
		return KITCHEN_NOTES[kitchen_secret]
	match place:
		0: return "Кружка ещё тёплая. Рядом — выцветшая квитанция. Ты не наливал чай."
		1: return "В раковине немытые тарелки; над мусором кружат мухи."
		_: return "За окном пустой двор. На стекле бесшумно стекает дождь."

func advance(dt: float, looking: bool, in_kitchen: bool=false, window_watch: bool=false, mirror_watch: bool=false) -> Array[String]:
	var events: Array[String]=[]
	if phase not in ["waiting","visitor","incident","panic_pending"]: return events
	elapsed+=dt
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
	if mirror_left>0:
		mirror_left=maxf(0.0,mirror_left-dt)
		if mirror_left==0:
			events.append("mirror_end")
	elif mirror_watch:
		mirror_due-=dt
		if mirror_due<=0:
			mirror_left=rng.randf_range(2.3,3.5)
			mirror_due=rng.randf_range(30.0,60.0)
			mirror_count+=1
			clue_mirror=true
			events.append("mirror_shadow")
	if window_stage>0:
		window_left-=dt
		if window_left<=0:
			window_stage=(window_stage+1)%4
			window_left=2.0 if window_stage==2 else 2.4
			if window_stage==2 and window_watch: clue_window=true
			if window_stage==3 and window_watch: clue_window=true
			events.append("window_"+str(window_stage))
			if window_stage==0: window_due=rng.randf_range(42.0,80.0)
	elif window_watch:
		window_due-=dt
		if window_due<=0:
			window_stage=1
			window_left=2.8
			window_count+=1
			events.append("window_1")
	if ring_active:
		ring_left-=dt
		if ring_left<=0:
			ring_active=false
			missed_calls+=1
			events.append("ring_end")
	ring_cooldown=maxf(0.0,ring_cooldown-dt)
	independent_ring_due-=dt
	if independent_ring_due<=0:
		if phase=="waiting" and not looking and _start_ring():
			events.append("ring")
			independent_ring_due=rng.randf_range(155.0,215.0)
		else: independent_ring_due=rng.randf_range(18.0,35.0)
	if tv_on:
		if tv_fault_left>0:
			tv_fault_left-=dt
			if tv_fault_left<=0:
				tv_fault_left=0
				tv_on=false
				tv_fault_count+=1
				tv_due=rng.randf_range(30.0,65.0)
				events.append("tv_fault_off")
		else:
			tv_fault_due-=dt
			if tv_fault_due<=0:
				tv_fault_left=1.8
				events.append("tv_fault")
			tv_news_due-=dt
			if tv_news_due<=0:
				tv_news_due=rng.randf_range(24.0,40.0)
				if tv_channel in [0,3]:
					_update_tv_text()
					events.append("tv_news")
	elif tv_due>=0:
		tv_due-=dt
		if tv_due<=0:
			tv_due=-1
			tv_on=true
			tv_fault_due=rng.randf_range(70.0,115.0)
			tv_auto_count+=1
			_shift_channel()
			events.append("tv_auto")
	if in_kitchen:
		if kitchen_flicker>0:
			kitchen_flicker=maxf(0.0,kitchen_flicker-dt)
			if kitchen_flicker==0:
				kitchen_light_on=false
				events.append("kitchen_dark")
		elif kitchen_light_on:
			kitchen_light_due-=dt
			if kitchen_light_due<=0:
				kitchen_flicker=2.4
				events.append("kitchen_flicker")
	kitchen_cup_due-=dt
	if kitchen_cup_due<=0:
		if phase=="waiting" and countdown>4.0:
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
			countdown=rng.randf_range(9.0,15.0)
			events.append("hall_end")
		else:
			decide(false,true)
			events.append("timeout")
	return events

func ask(which: int) -> String:
	if phase!="visitor" or which<0 or which>3: return ""
	asked[which]=true
	if which==0: return current.q1
	if which==1: return current.q2
	if which==2: return str(current.get("q3","В ответ — тишина."))
	return str(current.get("q4","В ответ — тишина."))

func answer_phone() -> String:
	if phone_off_hook: return phone_last if not phone_last.is_empty() else "Трубка снята."
	phone_off_hook=true
	if not ring_active:
		phone_last="В трубке длинный гудок. Можно набрать номер."
		phone_last_kind="dialtone"
		return phone_last
	ring_active=false
	ring_left=0
	var caller: Dictionary=CALLS[call_order[clampi(ring_count-1,0,call_order.size()-1)]]
	phone_last_kind=caller.kind
	phone_last=caller.text
	if caller.kind=="dispatcher": clue_call=true
	return phone_last

func dial(number: String) -> String:
	if not phone_off_hook: return "Сначала сними трубку."
	phone_dials+=1
	if number=="02":
		dial_help_count+=1
		if dial_help_count==1:
			phone_last="«Дежурный. Двойники не помнят знакомых деталей. Сравнивайте ответы»."
			phone_last_kind="dispatcher"
			clue_call=true
		elif dial_help_count==2:
			phone_last="«Перекрыты несколько кварталов. До утра оставайтесь дома»."
			phone_last_kind="dispatcher"
		else:
			phone_last="Линия оповещения больше не отвечает."
			phone_last_kind="busy"
	else:
		dial_neighbor_count+=1
		match dial_neighbor_count:
			1:
				phone_last="«Не могу говорить. Они на лестнице. Не подходи к глазку слишком близко!» — щелчок."
				phone_last_kind="neighbor"
			2:
				phone_last="Вместо соседки отвечает чужое дыхание."
				phone_last_kind="whisper"
			_:
				phone_last="Короткие гудки. Линия занята."
				phone_last_kind="busy"
	return phone_last

func hang_up() -> void:
	phone_off_hook=false
	phone_last_kind=""
	phone_last="Трубка на рычаге."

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
	elif not allow and last_kind=="human":
		rejected+=1
		fear=mini(100,fear+(26 if timed_out else 20))
		_schedule_loss()
	elif timed_out and last_kind in ["mimic","monster"]:
		fear=mini(100,fear+7)
	phase="waiting"
	countdown=rng.randf_range(10.0,15.0)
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
	phase="finished"
	ring_active=false
	ring_due=-1
	tv_on=false
	if rescued>=4 and clue_count()>=4: ending="truth"
	elif rescued>=4: ending="rescue"
	elif rescued>0: ending="survive"
	else: ending="alone"

func clock() -> String:
	var duration:=float(current.get("duration",DEADLINE)) if phase=="incident" else (14.0 if current.get("kind","")=="empty" else DEADLINE)
	var fraction:=clampf(event_elapsed/duration,0.0,1.0) if phase in ["visitor","incident"] else 1.0
	var ratio:=0.0 if index<0 else clampf((float(index)+fraction)/float(COUNT),0,1)
	var m:=(23*60+int(ratio*420))%1440
	if phase=="finished": m=360
	return "%02d:%02d" % [m/60,m%60]
