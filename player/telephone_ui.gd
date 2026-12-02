extends CanvasLayer
signal closed
@onready var background = $Background
@onready var dialogue_label = $Background/DialogueLabel
@onready var voice_player = $VoicePlayer
var lines = []
var audio_files = []
var speeds = []
var volumes = []
var delays = []
var current_line = 0
var is_typing = false
var is_skipping = false
var is_waiting = false
func _ready():
	get_parent().call_deferred("remove_child", self)
	Engine.get_main_loop().root.call_deferred("add_child", self)
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	voice_player.process_mode = Node.PROCESS_MODE_ALWAYS
func _input(event):
	if visible and event is InputEventKey and event.pressed:
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			get_viewport().set_input_as_handled()
			if is_typing:
				is_skipping = true
			elif is_waiting:
				is_waiting = false
				voice_player.stop()
func open(custom_lines: Array = [], custom_audio: Array = [], custom_speed = 0.05, custom_volumes: Array = [], custom_delays: Array = []):
	if custom_lines.size() > 0:
		lines = custom_lines
	else:
		lines = [
			"Telephone: 47 missed calls.",
			"The last one was from three weeks ago.",
			"You: I kept meaning to call back.",
			"I just never did."
		]
	if custom_audio.size() > 0:
		audio_files = custom_audio
	else:
		audio_files = [
			"res://voice_lines/telephone_line_1.mp3",
			"res://voice_lines/telephone_line_2.mp3",
			"res://voice_lines/player_line_1.mp3",
			"res://voice_lines/player_line_2.mp3"
		]
	if custom_speed is Array:
		speeds = custom_speed
	else:
		speeds = []
		for i in range(lines.size()):
			speeds.append(custom_speed)
	volumes = custom_volumes
	delays = custom_delays
	visible = true
	current_line = 0
	dialogue_label.text = ""
	_show_next_line()
func _show_next_line():
	if current_line >= lines.size():
		is_waiting = true
		await get_tree().create_timer(2.0).timeout
		if not is_waiting:
			_close()
			return
		is_waiting = false
		_close()
		return
	is_typing = true
	is_skipping = false
	var full_text = lines[current_line]
	var typing_speed = speeds[current_line] if current_line < speeds.size() else 0.05
	var delay = delays[current_line] if current_line < delays.size() else 0.0
	var audio_triggered = false
	var elapsed = 0.0
	dialogue_label.text = ""
	for i in range(full_text.length()):
		if is_skipping:
			dialogue_label.text = full_text
			break
		dialogue_label.text += full_text[i]
		elapsed += typing_speed
		await get_tree().create_timer(typing_speed).timeout
		if not audio_triggered and elapsed >= delay:
			audio_triggered = true
			if current_line < audio_files.size() and audio_files[current_line] != "":
				var stream = load(audio_files[current_line])
				if stream:
					voice_player.stream = stream
					if current_line < volumes.size():
						voice_player.volume_db = volumes[current_line]
					else:
						voice_player.volume_db = 0.0
					voice_player.play()
	if not audio_triggered:
		if current_line < audio_files.size() and audio_files[current_line] != "":
			var stream = load(audio_files[current_line])
			if stream:
				voice_player.stream = stream
				if current_line < volumes.size():
					voice_player.volume_db = volumes[current_line]
				else:
					voice_player.volume_db = 0.0
				voice_player.play()
	is_typing = false
	is_skipping = false
	current_line += 1
	is_waiting = true
	while is_waiting:
		if voice_player.playing:
			await get_tree().process_frame
		else:
			await get_tree().create_timer(1.0).timeout
			is_waiting = false
	_show_next_line()
func _close():
	visible = false
	closed.emit()
