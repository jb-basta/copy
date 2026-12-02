extends Control

var confirm_callback: Callable
var line_edit: LineEdit

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.953)
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 24)
	add_child(vbox)
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var title = Label.new()
	title.text = "Enter your name"
	title.add_theme_font_size_override("font_size", 40)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	var center = CenterContainer.new()
	vbox.add_child(center)
	line_edit = LineEdit.new()
	line_edit.custom_minimum_size = Vector2(400, 50)
	line_edit.max_length = 16
	line_edit.placeholder_text = "Name"
	line_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	line_edit.add_theme_font_size_override("font_size", 24)
	line_edit.text_submitted.connect(func(_t): _confirm())
	center.add_child(line_edit)

	var start_button = Button.new()
	start_button.text = "Start"
	start_button.custom_minimum_size = Vector2(200, 50)
	start_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	start_button.add_theme_font_size_override("font_size", 24)
	start_button.pressed.connect(_confirm)
	vbox.add_child(start_button)

	var cancel_button = Button.new()
	cancel_button.text = "Cancel"
	cancel_button.custom_minimum_size = Vector2(200, 50)
	cancel_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cancel_button.add_theme_font_size_override("font_size", 24)
	cancel_button.pressed.connect(queue_free)
	vbox.add_child(cancel_button)

	line_edit.grab_focus()

func _confirm():
	var n = line_edit.text.strip_edges()
	if n == "":
		n = "Anonymous"
	if confirm_callback.is_valid():
		confirm_callback.call(n)
	queue_free()

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		queue_free()
