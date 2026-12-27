extends RefCounted
# Only player-discovered cards enter this notebook. Persistent information never
# changes roles, fear, or the live night's seven-clue counter.
const PATH="user://investigation_09.cfg"
const RULES={
	"call|panel":"Номер на шкафу стоит сверить с точными словами диспетчера. Телефонный разговор сам по себе не подтверждает происхождение сбоя.",
	"archive|panel":"Дата и инвентарная отметка совпадают. Работы в доме связаны с давним проектом.",
	"kitchen|panel":"Служебная записка и номер на шкафу относятся к одной линии. Это не случайный квартирный номер.",
	"archive|kitchen":"Два независимых документа обозначают один контрольный канал. Стоит уточнить его по телефону.",
	"hall|window":"Снаружи и на лестнице наблюдались сходные нарушения света. Одной неисправной лампой объяснить всё трудно.",
	"mirror|tv":"Надпись и сообщение в эфире дают разные признаки: источник может влиять на восприятие.",
	"call|tv":"Сопоставь запись разговора с предупреждением в эфире: голос сам по себе не подтверждает личность.",
	"archive|history":"Архивный выпуск и документ относятся к истории одной линии. Проверь даты и записи о последующих работах.",
	"history|panel":"На обоих документах стоит один инвентарный номер; история дома и сегодняшняя неисправность могут быть связаны.",
	"history|witness":"Свидетельские показания можно сопоставить с документом. Это не доказывает личность посетителя."
}
var cards:Dictionary={}
var links:Dictionary={}
var dirty:=false
func load_all(path:String=PATH)->void:
	var cfg:=ConfigFile.new()
	if cfg.load(path)==OK:
		cards=cfg.get_value("board","cards",{})
		links=cfg.get_value("board","links",{})
	dirty=false
func save(path:String=PATH)->void:
	if not dirty: return
	var cfg:=ConfigFile.new()
	cfg.set_value("board","cards",cards)
	cfg.set_value("board","links",links)
	if cfg.save(path)==OK: dirty=false
func merge(discovered:Dictionary)->void:
	for id in discovered:
		var card:Dictionary=discovered[id]
		if not cards.has(id) or cards[id]!=card:
			cards[id]=card.duplicate(true)
			dirty=true
func pair_key(a:String,b:String)->String:
	var ids:=[a,b]
	ids.sort()
	return "|".join(ids)
func connect_cards(a:String,b:String)->String:
	if a==b or not cards.has(a) or not cards.has(b): return "Выбери две разные обнаруженные улики."
	var pair:=pair_key(a,b)
	var kind:=pair_key(str(cards[a].tag),str(cards[b].tag))
	var verified:bool=RULES.has(kind) and cards[a].type=="документ" and cards[b].type=="документ"
	var message:String=RULES.get(kind,"Связь пока не подтверждена. Можно сохранить версию и вернуться к ней позже.")
	# A witness can support a hypothesis but is never promoted to certified fact.
	if not verified and RULES.has(kind): message=str(RULES[kind])+" Пока это гипотеза, а не установленный факт."
	links[pair]={"a":a,"b":b,"confirmed":verified,"text":message}
	dirty=true
	return message
func remove_link(a:String,b:String)->void:
	if links.erase(pair_key(a,b)): dirty=true
func visible_ids(seed:int,mode:int)->Array[String]:
	var ids:Array[String]=[]
	for id in cards:
		var c:Dictionary=cards[id]
		if mode==0 and int(c.seed)!=seed: continue
		if mode==1 and c.type=="показание": continue
		if mode==2 and c.type!="показание": continue
		ids.append(id)
	ids.reverse()
	return ids
