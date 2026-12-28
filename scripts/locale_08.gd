extends RefCounted
# Stable menu/accessibility and navigation keys for additional locale packs.
const RU={
"menu.new":"НОВАЯ ИГРА","menu.continue":"ПРОДОЛЖИТЬ","menu.settings":"НАСТРОЙКИ",
"menu.rules":"УПРАВЛЕНИЕ И ПРАВИЛА","menu.endings":"ОТКРЫТЫЕ КОНЦОВКИ","menu.about":"ОБ ИГРЕ",
"menu.back":"НАЗАД","menu.pause":"ПАУЗА","pause.resume":"ПРОДОЛЖИТЬ",
"pause.save":"СОХРАНИТЬ И В МЕНЮ","settings.audio":"ЗВУК",
"settings.language":"ЯЗЫК","settings.access":"ДОСТУПНОСТЬ","room.hall":"ПРИХОЖАЯ","room.living":"ГОСТИНАЯ",
"room.phone":"СПАЛЬНЯ","room.kitchen":"КУХНЯ","room.bath":"ВАННАЯ",
"action.look":"ПОСМОТРЕТЬ В ГЛАЗОК","action.open":"ОТКРЫТЬ ДВЕРЬ","action.reject":"НЕ ОТКРЫВАТЬ"
}
static func install(value:String="ru")->void:
	var ru:=Translation.new()
	ru.locale="ru"
	for key in RU: ru.add_message(key,RU[key])
	TranslationServer.add_translation(ru)
	load_catalog()
	set_language(value)

static var language:String="ru"
static var translations:Dictionary={}
static var phrases:Array=[]
static var templates:Array=[]
static var cache:Dictionary={}

static func source(key:String)->String:
	return RU.get(key,key)

static func set_language(value:String)->void:
	language=value if value in ["ru","en"] else "ru"
	TranslationServer.set_locale(language)
	cache.clear()

static func load_catalog()->void:
	if not translations.is_empty(): return
	var parsed=JSON.parse_string(FileAccess.get_file_as_string("res://localization/en.json"))
	if not parsed is Dictionary:
		push_error("English catalog unavailable")
		return
	translations=parsed
	var token:=RegEx.create_from_string("%(?:02|\\+)?[ds%]")
	for key in translations:
		var hits:=token.search_all(key)
		if hits.is_empty():
			phrases.append(key)
			continue
		var pattern:=""
		var types:Array=[]
		var cursor:=0
		for hit in hits:
			pattern+=escape_regex(key.substr(cursor,hit.get_start()-cursor))
			var code:=hit.get_string()
			if code=="%%": pattern+="%"
			elif code.ends_with("d"):
				pattern+="([+-]?\\d+)"
				types.append("d")
			else:
				pattern+="(.+?)"
				types.append("s")
			cursor=hit.get_end()
		pattern+=escape_regex(key.substr(cursor))
		if cursor==key.length() and types.size()>0 and types[-1]=="s": pattern+="$"
		var regex:=RegEx.create_from_string(pattern)
		templates.append({"regex":regex,"types":types,"value":translations[key],"key":key})
	phrases.sort_custom(func(a,b): return a.length()>b.length())
	templates.sort_custom(func(a,b): return a.key.length()>b.key.length())

static func escape_regex(value:String)->String:
	var out:=""
	for c in value:
		if c in "\\.^$|?*+()[]{}": out+="\\"
		out+=c
	return out

static func t(value:String)->String:
	if language!="en" or value.is_empty(): return value
	if translations.is_empty(): load_catalog()
	if translations.has(value): return translations[value]
	if cache.has(value): return cache[value]
	var out:=value
	for entry in templates:
		var hit:RegExMatch=entry.regex.search(value)
		if hit==null: continue
		var args:Array=[]
		for i in range(entry.types.size()):
			var part:=hit.get_string(i+1)
			args.append(int(part) if entry.types[i]=="d" else t(part))
		var prefix:=value.substr(0,hit.get_start())
		var suffix:=value.substr(hit.get_end())
		out=t(prefix)+(entry.value % args)+t(suffix)
		break
	if out==value:
		for key in phrases:
			if key in out: out=out.replace(key,translations[key])
	if cache.size()>2500: cache.clear()
	cache[value]=out
	return out
