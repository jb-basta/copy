extends CanvasLayer
signal closed
@onready var background = $Background
@onready var container = $Background/Container
@onready var story_label = $Background/Container/StoryLabel
@onready var prompt_label = $Background/Container/PromptLabel
@onready var input_field = $Background/Container/InputField
@onready var close_button = $Background/Container/CloseButton
const LINES = [
	"Thank you, grandma",
	"For teaching me how to type for the first time",
	"I'll miss you"
]
var current_line = 0
var revealed_text = ""
var normal_color = Color(0.3, 0.15, 0.05)
var is_open = false
var last_key_sound = -1
var key_sounds = []
var bell_sound: AudioStreamPlayer
func _ready():
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	prompt_label.process_mode = Node.PROCESS_MODE_ALWAYS
	input_field.process_mode = Node.PROCESS_MODE_ALWAYS
	close_button.process_mode = Node.PROCESS_MODE_ALWAYS
	close_button.visible = false
	close_button.text = "Close"
	close_button.pressed.connect(_on_close)
	input_field.text_submitted.connect(_on_text_submitted)
	for i in range(1, 11):
		key_sounds.append(load("res://soundbites/type%d.mp3" % i))
	bell_sound = AudioStreamPlayer.new()
	bell_sound.stream = load("res://soundbites/bell.mp3")
	bell_sound.process_mode = Node.PROCESS_MODE_ALWAYS
	bell_sound.bus = "SFX"
	add_child(bell_sound)
	input_field.gui_input.connect(_on_input_field_gui_input)
func _on_input_field_gui_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			bell_sound.play()
		else:
			_play_random_key_sound()
func _play_random_key_sound():
	var next = last_key_sound
	while next == last_key_sound:
		next = randi() % key_sounds.size()
	last_key_sound = next
	var player = AudioStreamPlayer.new()
	player.stream = key_sounds[next]
	player.pitch_scale = randf_range(0.9, 1.1)
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.bus = "SFX"
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)
func _input(event):
	if not is_open:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		input_field.grab_focus()
func open():
	is_open = true
	visible = true
	current_line = 0
	revealed_text = ""
	story_label.text = ""
	input_field.text = ""
	input_field.editable = true
	close_button.visible = false
	prompt_label.text = LINES[current_line]
	prompt_label.add_theme_color_override("font_color", normal_color)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	InputMap.action_erase_events("pause")
	await get_tree().process_frame
	input_field.grab_focus()
func is_completed() -> bool:
	return current_line >= LINES.size()
func _on_text_submitted(typed: String):
	if current_line >= LINES.size():
		return
	if typed.strip_edges().to_lower() == LINES[current_line].to_lower():
		revealed_text += LINES[current_line] + "\n"
		story_label.text = revealed_text
		current_line += 1
		input_field.text = ""
		if current_line >= LINES.size():
			prompt_label.text = "..."
			input_field.editable = false
			close_button.visible = true
		else:
			prompt_label.text = LINES[current_line]
			prompt_label.add_theme_color_override("font_color", normal_color)
			input_field.grab_focus()
	else:
		input_field.text = ""
		prompt_label.add_theme_color_override("font_color", Color(1, 0, 0))
		_reset_color_after_delay()
		input_field.grab_focus()
func _reset_color_after_delay():
	var tween = create_tween()
	tween.tween_interval(0.5)
	tween.tween_callback(func():
		prompt_label.add_theme_color_override("font_color", normal_color)
	)
func _on_close():
	if is_completed():
		GameState.collect("typewriter")
	is_open = false
	visible = false
	input_field.editable = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false
	var escape_event = InputEventKey.new()
	escape_event.keycode = KEY_ESCAPE
	InputMap.action_add_event("pause", escape_event)
	closed.emit()
