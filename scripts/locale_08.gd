extends RefCounted
# Stable menu/accessibility and navigation keys for additional locale packs.
const RU={
"menu.new":"НОВАЯ ИГРА","menu.continue":"ПРОДОЛЖИТЬ","menu.settings":"НАСТРОЙКИ",
"menu.rules":"УПРАВЛЕНИЕ И ПРАВИЛА","menu.endings":"ОТКРЫТЫЕ КОНЦОВКИ","menu.about":"ОБ ИГРЕ",
"menu.back":"НАЗАД","menu.pause":"ПАУЗА","pause.resume":"ПРОДОЛЖИТЬ",
"pause.save":"СОХРАНИТЬ И В МЕНЮ","journal.title":"ЖУРНАЛ УЛИК","settings.audio":"ЗВУК",
"settings.language":"ЯЗЫК","settings.access":"ДОСТУПНОСТЬ","room.hall":"ПРИХОЖАЯ","room.living":"ГОСТИНАЯ",
"room.phone":"СПАЛЬНЯ","room.kitchen":"КУХНЯ","room.bath":"ВАННАЯ","room.balcony":"БАЛКОН",
"action.look":"ПОСМОТРЕТЬ В ГЛАЗОК","action.open":"ОТКРЫТЬ ДВЕРЬ","action.reject":"НЕ ОТКРЫВАТЬ"
}
static func install()->void:
	var ru:=Translation.new()
	ru.locale="ru"
	for key in RU: ru.add_message(key,RU[key])
	TranslationServer.add_translation(ru)
	TranslationServer.set_locale("ru")
