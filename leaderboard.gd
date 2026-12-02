extends Node

const SAVE_PATH := "user://leaderboard.json"
var entries: Array = []

func _ready():
	_load()

func add_entry(player_name: String, time_sec: float, ending: String = "default"):
	entries.append({
		"name": player_name,
		"time": time_sec,
		"ending": ending,
		"date": Time.get_datetime_string_from_system()
	})
	_save()

func get_sorted(ending_filter: String = "", sort_mode: String = "fastest") -> Array:
	var result = entries.filter(func(e): return ending_filter == "" or e.get("ending", "default") == ending_filter)
	if sort_mode == "fastest":
		result.sort_custom(func(a, b): return a["time"] < b["time"])
	else:
		result.sort_custom(func(a, b): return a["time"] > b["time"])
	return result

func get_endings() -> Array:
	var endings = []
	for e in entries:
		var end = e.get("ending", "default")
		if not endings.has(end):
			endings.append(end)
	return endings

func format_time(t: float) -> String:
	var minutes := floori(t / 60.0)
	var seconds := int(t) % 60
	var hundredths := int((t - floorf(t)) * 100.0)
	return "%02d:%02d.%02d" % [minutes, seconds, hundredths]

func _save():
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(entries))
func clear():
	entries.clear()
	_save()
	
func _load():
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Array:
		entries = parsed
