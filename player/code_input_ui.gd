extends CanvasLayer
signal correct_code
signal closed
@onready var background = $Background
@onready var container = $Background/Container
@onready var title_label = $Background/Container/TitleLabel
@onready var input_field = $Background/Container/InputField
const CORRECT_CODE = "1976"
func _ready():
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	title_label.process_mode = Node.PROCESS_MODE_ALWAYS
	input_field.process_mode = Node.PROCESS_MODE_ALWAYS
	title_label.add_theme_font_size_override("font_size", 24)
	title_label.add_theme_color_override("font_color", Color(1, 1, 1))
	input_field.add_theme_font_size_override("font_size", 24)
	input_field.text_submitted.connect(_on_text_submitted)
func _input(event):
	if visible:
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			_close()
		elif event.is_action_pressed("pause"):
			get_viewport().set_input_as_handled()
func open():
	visible = true
	input_field.text = ""
	input_field.grab_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	InputMap.action_erase_events("pause")
	var prompt = get_tree().get_first_node_in_group("interact_prompt")
	prompt.hide_prompt()
func _on_text_submitted(typed: String):
	if typed.strip_edges() == CORRECT_CODE:
		_close()
		correct_code.emit()
	else:
		input_field.text = ""
		title_label.add_theme_color_override("font_color", Color(1, 0, 0))
		await get_tree().create_timer(0.3).timeout
		title_label.add_theme_color_override("font_color", Color(1, 1, 1))
func _close():
	visible = false
	get_tree().paused = false
	var escape_event = InputEventKey.new()
	escape_event.keycode = KEY_ESCAPE
	InputMap.action_add_event("pause", escape_event)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	closed.emit()
