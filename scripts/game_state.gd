extends Node
var has_read_sticky_note = false
var typewriter_flashback_done = false
var telephone_packed = false
var sensitivity = 1.0
var brightness = 1.0
var master_volume = 1.0
var sfx_volume = 1.0
var voice_volume = 1.0
var music_volume = 1.0
var view_bob_enabled: bool = true
var view_bob_strength: float = 1.0
var player_name: String = ""
var run_time: float = 0.0
var run_active: bool = false
var clock_solved = false
var clock_packed = false
var easel_finished = false       # true once the player pressed Finish (painting locked)
var easel_drawing: Image = null   # painting from the easel minigame; kept here because the house scene reloads after flashbacks

# ---- Ending system ----
# Every collectible. Add new item IDs here.
const ALL_ITEMS = ["telephone", "typewriter", "clock", "easel", "music_box"]
# Pool the required item is randomly picked from. Add future items here.
const REQUIRED_POOL = ["music_box", "typewriter"]
const SPEEDRUN_TIME = 60.0
const LAZY_MAX = 2

var collected_items: Array = []
var required_item: String = ""

func pick_required_item():
	required_item = REQUIRED_POOL[randi() % REQUIRED_POOL.size()]
	print("Required item this run: ", required_item)

func get_required_item() -> String:
	if required_item == "":
		pick_required_item()
	return required_item

func collect(item_id: String):
	if not collected_items.has(item_id):
		collected_items.append(item_id)

func has_required_item() -> bool:
	return collected_items.has(get_required_item())

func get_ending() -> String:
	if not has_required_item():
		return ""
	if run_time < SPEEDRUN_TIME:
		return "speedrunner"
	if collected_items.size() >= ALL_ITEMS.size():
		return "good"
	var extras = 0
	for item in collected_items:
		if item != required_item:
			extras += 1
	if extras <= LAZY_MAX:
		return "lazy"
	return "default"

func _process(delta):
	if get_tree().paused:
		return
	if run_active:
		run_time += delta

func start_run(name_text: String):
	player_name = name_text
	run_time = 0.0
	run_active = true
	collected_items.clear()
	pick_required_item()

func finish_run() -> float:
	run_active = false
	return run_time

func reset():
	has_read_sticky_note = false
	typewriter_flashback_done = false
	telephone_packed = false
	clock_solved = false
	clock_packed = false
	collected_items.clear()
	required_item = ""
	easel_drawing = null
	easel_finished = false
	player_name = ""
	run_time = 0.0
	run_active = false
	get_tree().paused = false
