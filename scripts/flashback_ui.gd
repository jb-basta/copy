extends CanvasLayer
signal flashback_ended
@onready var input_field = $InputBox/InputField
@onready var input_box = $InputBox
var waiting_for_input = false
var _any_input_received = false
var last_key_sound = -1
var key_sounds = []
var bell_sound: AudioStreamPlayer
func _ready():
	get_parent().call_deferred("remove_child", self)
	Engine.get_main_loop().root.call_deferred("add_child", self)
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	input_box.color = Color(0, 0, 0, 0.7)
	input_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	input_box.offset_left = 100
	input_box.offset_right = -100
	input_box.offset_top = -80
	input_box.offset_bottom = -20
	input_field.set_anchors_preset(Control.PRESET_FULL_RECT)
	input_field.add_theme_font_size_override("font_size", 22)
	input_field.text_submitted.connect(_on_input_submitted)
	input_box.visible = false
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
func open():
	visible = true
	input_box.visible = false
	get_tree().paused = true
	InputMap.action_erase_events("pause")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_run_sequence()
func _close():
	visible = false
	get_tree().paused = false
	var escape_event = InputEventKey.new()
	escape_event.keycode = KEY_ESCAPE
	InputMap.action_add_event("pause", escape_event)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	flashback_ended.emit()
func _wait_for_any_input(prompt: String):
	var telephone_ui = get_tree().get_first_node_in_group("telephone_ui")
	telephone_ui.open([prompt], [""], 0.04)
	await telephone_ui.closed
	input_box.visible = true
	input_field.text = ""
	input_field.grab_focus()
	waiting_for_input = true
	await _input_received_any()
	input_box.visible = false
func _on_input_submitted(_text: String):
	if waiting_for_input:
		_any_input_received = true
func _input_received_any():
	_any_input_received = false
	while not _any_input_received:
		await get_tree().process_frame
	waiting_for_input = false
func _run_sequence():
	var telephone_ui = get_tree().get_first_node_in_group("telephone_ui")
	telephone_ui.open([
		"Grandma: \"Come here sweetheart, let me teach you how to type your name.\""
	], ["res://voice_lines/grandma_line_1.mp3"], 0.06)
	await telephone_ui.closed
	await _wait_for_any_input("Type your name...")
	telephone_ui.open([
		"Grandma: \"That's it! Good job!\""
	], ["res://voice_lines/grandma_line_2.mp3"], 0.06)
	await telephone_ui.closed
	telephone_ui.open([
		"Grandma: \"Now try to write anything you want.\""
	], ["res://voice_lines/grandma_line_3.mp3"], 0.06)
	await telephone_ui.closed
	await _wait_for_any_input("Type something sweet...")
	telephone_ui.open([
		"Grandma: \"Aw, aren't you a sweet one!\""
	], ["res://voice_lines/grandma_line_4.mp3"], 0.06)
	await telephone_ui.closed
	await get_tree().create_timer(1.0).timeout
	_close()
func _input(event):
	if visible:
		if event.is_action_pressed("pause"):
			get_viewport().set_input_as_handled()
