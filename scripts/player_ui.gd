extends Control

# Temporary: set to false (or delete the hint code) once the intro says which item it is.
const SHOW_ITEM_HINT = true
const ITEM_NAMES = {
	"music_box": "the music box",
	"typewriter": "grandma's typewriter",
	"telephone": "the telephone",
	"clock": "the old clock",
	"easel": "the easel"
}

func _ready() -> void:
	$pause_menu.visible = false
	set_task(null, "Enter your Grandma's House")
	$pause_menu/resume.pressed.connect(_on_resume)
	$pause_menu.get_node("quit game").pressed.connect(_on_quit)
	$pause_menu.get_node("main menu").pressed.connect(_on_main_menu)
	if SHOW_ITEM_HINT:
		_build_item_hint()

func _build_item_hint() -> void:
	var item_id = GameState.get_required_item()
	var item_name = ITEM_NAMES.get(item_id, item_id)
	var hint = Label.new()
	#hint.text = "Take " + item_name + " with you"
	hint.add_theme_font_size_override("font_size", 18)
	hint.modulate = Color(1, 1, 1, 0.7)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hint.offset_right = -30
	hint.offset_bottom = -20
	add_child(hint)

func set_task(body, task_text: String):
	if body == null || body != null and body.name == "player":
		$task_ui/task_text.text = task_text

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		if get_tree().get_first_node_in_group("settings_open"):
			return
		$pause_menu.visible = !$pause_menu.visible
		get_tree().paused = $pause_menu.visible
		if get_tree().paused:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _on_resume():
	get_tree().paused = false
	$pause_menu.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _on_quit():
	get_tree().quit()

func _on_main_menu():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenery/start_ui.tscn")
