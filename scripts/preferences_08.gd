extends RefCounted
const PATH="user://preferences_08.cfg"
const CHECKPOINT="user://checkpoint_08.cfg"
const DEFAULTS={"master":0.88,"music":0.72,"voices":0.90,"ambient":0.75,"sfx":0.80,"subtitles":true,"captions":true,"text_size":22,"opacity":0.90,"reduced":false,"contrast":false,"language":"ru"}
var values:Dictionary=DEFAULTS.duplicate(true)
var endings:Dictionary={}
func load_all() -> void:
	var cfg:=ConfigFile.new()
	if cfg.load(PATH)!=OK: return
	for key in DEFAULTS:
		values[key]=cfg.get_value("settings",key,DEFAULTS[key])
	endings=cfg.get_value("progress","endings",{})
	if not values.language in ["ru","en"]: values.language="ru"
func save() -> void:
	var cfg:=ConfigFile.new()
	for key in values: cfg.set_value("settings",key,values[key])
	cfg.set_value("progress","endings",endings)
	cfg.save(PATH)
func unlock(key:String) -> void:
	if key.is_empty(): return
	endings[key]=int(endings.get(key,0))+1
	save()
func read_checkpoint() -> Dictionary:
	var cfg:=ConfigFile.new()
	if cfg.load(CHECKPOINT)==OK and cfg.get_value("save","format",0) in [8,9,10]: return cfg.get_value("save","run",{})
	return {}
func write_checkpoint(data:Dictionary) -> void:
	var cfg:=ConfigFile.new()
	cfg.set_value("save","format",10)
	cfg.set_value("save","run",data)
	cfg.save(CHECKPOINT)
func clear_checkpoint() -> void:
	if FileAccess.file_exists(CHECKPOINT): DirAccess.remove_absolute(CHECKPOINT)
