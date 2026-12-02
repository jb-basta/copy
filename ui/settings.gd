extends Control
var back_callback: Callable

# Default values the Reset buttons return to. Change these if your real defaults differ.
const DEFAULT_SENSITIVITY = 1.0
const DEFAULT_BRIGHTNESS = 1.0
const DEFAULT_MASTER = 1.0
const DEFAULT_SFX = 1.0
const DEFAULT_VOICE = 1.0
const DEFAULT_MUSIC = 1.0
const DEFAULT_BOB_ENABLED = true
const DEFAULT_BOB_STRENGTH = 1.0

func _ready():
	add_to_group("settings_open")
	set_anchors_preset(Control.PRESET_FULL_RECT)
	anchor_right = 1.0
	anchor_bottom = 1.0
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	var overlay = ColorRect.new()
	if back_callback.is_valid():
		overlay.color = Color(0, 0, 0, 0.6)  # in game: lighter
	else:
		overlay.color = Color(0, 0, 0, 0.95)  # main menu: darker
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	var vbox = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 30)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(vbox)
	var title = Label.new()
	title.text = "Settings"
	title.add_theme_font_size_override("font_size", 48)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	_add_slider(vbox, "Sensitivity", 0.1, 2.0, 0.1, GameState.sensitivity, DEFAULT_SENSITIVITY, _on_sensitivity_changed)
	_add_slider(vbox, "Brightness", 0.0, 2.0, 0.1, GameState.brightness, DEFAULT_BRIGHTNESS, _on_brightness_changed)
	_add_slider(vbox, "Master Volume", 0.0, 1.0, 0.01, GameState.master_volume, DEFAULT_MASTER, _on_master_changed)
	_add_slider(vbox, "SFX Volume", 0.0, 1.0, 0.01, GameState.sfx_volume, DEFAULT_SFX, _on_sfx_changed)
	_add_slider(vbox, "Voice Volume", 0.0, 1.0, 0.01, GameState.voice_volume, DEFAULT_VOICE, _on_voice_changed)
	_add_slider(vbox, "Music Volume", 0.0, 1.0, 0.01, GameState.music_volume, DEFAULT_MUSIC, _on_music_changed)
	var bob_slider = _add_slider(vbox, "View Bob Strength", 0.1, 2.0, 0.1, GameState.view_bob_strength, DEFAULT_BOB_STRENGTH, _on_bob_strength_changed)
	bob_slider.editable = GameState.view_bob_enabled
	_add_toggle(vbox, "View Bobbing", GameState.view_bob_enabled, DEFAULT_BOB_ENABLED, func(on):
		GameState.view_bob_enabled = on
		bob_slider.editable = on
	)
	var back_button = Button.new()
	back_button.text = "Back"
	back_button.add_theme_font_size_override("font_size", 24)
	back_button.custom_minimum_size = Vector2(200, 50)
	back_button.pressed.connect(_on_back_pressed)
	vbox.add_child(back_button)

func _make_reset_button() -> Button:
	var btn = Button.new()
	btn.text = "Reset"
	btn.add_theme_font_size_override("font_size", 18)
	btn.custom_minimum_size = Vector2(90, 0)
	return btn

func _refresh_reset(btn: Button, is_default: bool):
	btn.disabled = is_default
	btn.modulate.a = 0.0 if is_default else 1.0

func _add_slider(parent, label_text, min_val, max_val, step, current_val, default_val, callback) -> HSlider:
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 20)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(hbox)
	var label = Label.new()
	label.text = label_text
	label.add_theme_font_size_override("font_size", 22)
	label.custom_minimum_size = Vector2(200, 0)
	hbox.add_child(label)
	var slider = HSlider.new()
	slider.min_value = min_val
	slider.max_value = max_val
	slider.step = step
	slider.value = current_val
	slider.custom_minimum_size = Vector2(400, 30)
	slider.value_changed.connect(callback)
	hbox.add_child(slider)
	var value_label = Label.new()
	value_label.text = str(snappedf(current_val, step))
	value_label.add_theme_font_size_override("font_size", 22)
	value_label.custom_minimum_size = Vector2(60, 0)
	hbox.add_child(value_label)
	var reset_btn = _make_reset_button()
	hbox.add_child(reset_btn)
	_refresh_reset(reset_btn, is_equal_approx(current_val, default_val))
	slider.value_changed.connect(func(val):
		value_label.text = str(snappedf(val, step))
		_refresh_reset(reset_btn, is_equal_approx(val, default_val))
	)
	reset_btn.pressed.connect(func(): slider.value = default_val)
	return slider

func _add_toggle(parent, label_text, current_val, default_val, callback):
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 20)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(hbox)
	var label = Label.new()
	label.text = label_text
	label.add_theme_font_size_override("font_size", 22)
	label.custom_minimum_size = Vector2(200, 0)
	hbox.add_child(label)
	var check = CheckButton.new()
	check.button_pressed = current_val
	check.custom_minimum_size = Vector2(400, 30)
	check.toggled.connect(callback)
	hbox.add_child(check)
	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(60, 0)
	hbox.add_child(spacer)
	var reset_btn = _make_reset_button()
	hbox.add_child(reset_btn)
	_refresh_reset(reset_btn, current_val == default_val)
	check.toggled.connect(func(on): _refresh_reset(reset_btn, on == default_val))
	reset_btn.pressed.connect(func(): check.button_pressed = default_val)

func _on_sensitivity_changed(value):
	GameState.sensitivity = value
func _on_brightness_changed(value):
	GameState.brightness = value
	var world_env = get_tree().get_first_node_in_group("world_environment")
	if world_env and world_env.environment:
		world_env.environment.adjustment_brightness = value
func _on_bob_strength_changed(value):
	GameState.view_bob_strength = value
func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_on_back_pressed()
func _on_master_changed(value):
	GameState.master_volume = value
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(value))
func _on_sfx_changed(value):
	GameState.sfx_volume = value
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(value))
func _on_voice_changed(value):
	GameState.voice_volume = value
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Voice"), linear_to_db(value))
func _on_music_changed(value):
	GameState.music_volume = value
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(value))
func _on_back_pressed():
	if back_callback.is_valid():
		back_callback.call()
	else:
		queue_free()
