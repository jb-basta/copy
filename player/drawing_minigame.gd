extends CanvasLayer
## 2D drawing mini-game. Builds its own UI in code, so there is no .tscn to set up:
##     var ui = preload("res://player/drawing_minigame.gd").new()
##     get_tree().root.add_child(ui)
##     ui.open(existing_image_or_null)
##     var result = await ui.finished     # Image to keep, or null if there is nothing to save
##     var is_final = ui.is_final         # true = "Finish" (locked), false = "Save for later"
##
## It does NOT pause the game or touch the mouse mode - the caller (easel_interact.gd) owns that.
## The painting is an Image we stamp a soft round brush into. That is fast (native blend_rect)
## and the same Image can be handed straight to the 3D canvas afterwards.

signal finished(image: Image)

## Set right before `finished` is emitted. true = the player pressed Finish (painting is done for good).
var is_final := false

const CANVAS_PX := Vector2i(780, 1000)         # same aspect as the 3D canvas (3.99 : 5.12)
const PAPER_COLOR := Color(0.96, 0.94, 0.88)
const MAX_UNDO := 10
const COLORS := [
	Color(0.12, 0.12, 0.12), Color(0.80, 0.15, 0.15), Color(0.95, 0.55, 0.10), Color(0.96, 0.85, 0.20),
	Color(0.20, 0.60, 0.25), Color(0.15, 0.40, 0.80), Color(0.55, 0.30, 0.65), Color(0.45, 0.28, 0.15),
]

var _image: Image
var _texture: ImageTexture
var _brush: Image
var _color: Color = COLORS[0]
var _radius := 8
var _erasing := false

var _is_open := false
var _closing := false
var _drawing := false
var _dirty := false
var _started_with_image := false
var _history_truncated := false               # true once the undo stack dropped its oldest snapshot
var _finish_armed := false
var _last_pos := Vector2.ZERO
var _undo_stack: Array[Image] = []

var _canvas_rect: TextureRect
var _finish_button: Button
var _back_button: Button
var _eraser_button: Button
var _curtain: ColorRect


func _ready() -> void:
	layer = 2                                   # above the HUD / crosshair / dialogue UIs (all layer 1)
	process_mode = Node.PROCESS_MODE_ALWAYS     # keep working while the tree is paused
	_build_ui()


func open(start_image: Image = null) -> void:
	var vp := get_viewport().get_visible_rect().size
	var h := vp.y * 0.86
	_canvas_rect.custom_minimum_size = Vector2(h * float(CANVAS_PX.x) / float(CANVAS_PX.y), h)

	_started_with_image = start_image != null
	if _started_with_image:
		_image = _copy_image(start_image)
		_image.convert(Image.FORMAT_RGBA8)
	else:
		_image = Image.create_empty(CANVAS_PX.x, CANVAS_PX.y, false, Image.FORMAT_RGBA8)
		_image.fill(PAPER_COLOR)
	_texture = ImageTexture.create_from_image(_image)
	_canvas_rect.texture = _texture

	_undo_stack.clear()
	_history_truncated = false
	_update_buttons()
	_rebuild_brush()
	_is_open = true

	var tw := create_tween()
	tw.tween_property(_curtain, "color:a", 0.0, 0.6)
	tw.tween_callback(func(): _curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE)


# ---------------------------------------------------------------- input

func _input(event: InputEvent) -> void:
	if not _is_open or _closing:
		return
	# Esc must not open the pause menu or do anything else while painting.
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if _canvas_rect.get_global_rect().has_point(event.position):
				_begin_stroke(_to_image_pos(event.position))
		elif _drawing:
			_drawing = false
	elif event is InputEventMouseMotion and _drawing:
		_stroke_to(_to_image_pos(event.position))


func _process(_delta: float) -> void:
	if _dirty:
		_texture.update(_image)                 # at most once per frame, however many stamps
		_dirty = false


# ---------------------------------------------------------------- painting

func _to_image_pos(mouse: Vector2) -> Vector2:
	var r := _canvas_rect.get_global_rect()
	return (mouse - r.position) / r.size * Vector2(CANVAS_PX)


func _begin_stroke(p: Vector2) -> void:
	_push_undo()
	_drawing = true
	_last_pos = p
	_stamp(p)
	_update_buttons()
	_dirty = true


func _stroke_to(p: Vector2) -> void:
	var dist := _last_pos.distance_to(p)
	if dist < 0.5:
		return
	var step := maxf(1.0, _radius * 0.3)
	var dir := (p - _last_pos) / dist
	var n := int(dist / step)
	for i in range(1, n + 1):
		_stamp(_last_pos + dir * step * i)
	_stamp(p)
	_last_pos = p
	_dirty = true


func _stamp(p: Vector2) -> void:
	var top_left := Vector2i(p) - _brush.get_size() / 2
	_image.blend_rect(_brush, Rect2i(Vector2i.ZERO, _brush.get_size()), top_left)


func _rebuild_brush() -> void:
	var col: Color = PAPER_COLOR if _erasing else _color
	var d := _radius * 2 + 2
	_brush = Image.create_empty(d, d, false, Image.FORMAT_RGBA8)
	var centre := Vector2(d, d) * 0.5
	for y in d:
		for x in d:
			var dist := Vector2(x + 0.5, y + 0.5).distance_to(centre)
			var a := clampf(_radius - dist + 0.5, 0.0, 1.0)   # soft, anti-aliased edge
			if a > 0.0:
				_brush.set_pixel(x, y, Color(col.r, col.g, col.b, a))


func _copy_image(src: Image) -> Image:
	var img := Image.new()
	img.copy_from(src)
	return img


func _push_undo() -> void:
	_undo_stack.append(_copy_image(_image))
	if _undo_stack.size() > MAX_UNDO:
		_undo_stack.pop_front()
		_history_truncated = true


# ---------------------------------------------------------------- buttons

func _on_color_pressed(c: Color) -> void:
	_color = c
	_eraser_button.button_pressed = false       # also triggers _on_eraser_toggled(false)
	_erasing = false
	_rebuild_brush()


func _on_eraser_toggled(on: bool) -> void:
	_erasing = on
	_rebuild_brush()


func _on_size_changed(v: float) -> void:
	_radius = int(v)
	_rebuild_brush()


func _on_undo() -> void:
	if _undo_stack.is_empty():
		return
	_image = _undo_stack.pop_back()
	_texture.update(_image)
	_update_buttons()


func _on_clear() -> void:
	_push_undo()
	_image.fill(PAPER_COLOR)
	_texture.update(_image)
	_update_buttons()


## True when the canvas holds anything worth keeping.
func _has_ink() -> bool:
	return _started_with_image or _history_truncated or not _undo_stack.is_empty()


func _update_buttons() -> void:
	var ink := _has_ink()
	_finish_button.disabled = not ink
	_back_button.disabled = false
	_disarm_finish()


## Finish is permanent, so it needs a second click to confirm.
func _on_finish() -> void:
	if not _finish_armed:
		_finish_armed = true
		_finish_button.text = "Click again to finish"
		var t := get_tree().create_timer(3.0, true)   # true = keep running while the game is paused
		t.timeout.connect(_disarm_finish)
		return
	_close(true, true)


func _disarm_finish() -> void:
	_finish_armed = false
	if _finish_button:
		_finish_button.text = "Finish"


## "Save for later": keeps what was drawn (if anything) and lets the player come back to it.
func _on_back() -> void:
	_close(_has_ink(), false)


func _close(save: bool, final: bool) -> void:
	if _closing:
		return
	_closing = true
	is_final = final
	_drawing = false
	_curtain.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := create_tween()
	tw.tween_property(_curtain, "color:a", 1.0, 0.5)
	await tw.finished
	finished.emit(_copy_image(_image) if save else null)


# ---------------------------------------------------------------- UI (built in code)

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.09, 0.07, 0.06, 1.0)
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centre := CenterContainer.new()
	bg.add_child(centre)
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 40)
	centre.add_child(row)

	# --- the canvas, inside a wooden frame
	var frame := PanelContainer.new()
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color(0.36, 0.25, 0.15)
	frame_style.set_content_margin_all(10)
	frame_style.set_corner_radius_all(4)
	frame.add_theme_stylebox_override("panel", frame_style)
	row.add_child(frame)

	_canvas_rect = TextureRect.new()
	_canvas_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_canvas_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_canvas_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_canvas_rect.mouse_default_cursor_shape = Control.CURSOR_CROSS
	frame.add_child(_canvas_rect)

	# --- tool column
	var tools := VBoxContainer.new()
	tools.custom_minimum_size = Vector2(240, 0)
	tools.add_theme_constant_override("separation", 14)
	row.add_child(tools)

	var title := Label.new()
	title.text = "Draw anything you like"
	title.add_theme_font_size_override("font_size", 24)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tools.add_child(title)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	tools.add_child(grid)
	for c in COLORS:
		grid.add_child(_make_color_button(c))

	var size_label := Label.new()
	size_label.text = "Brush size"
	size_label.add_theme_font_size_override("font_size", 20)
	tools.add_child(size_label)

	var slider := HSlider.new()
	slider.min_value = 2
	slider.max_value = 40
	slider.step = 1
	slider.value = _radius
	slider.custom_minimum_size = Vector2(0, 28)
	slider.value_changed.connect(_on_size_changed)
	tools.add_child(slider)

	_eraser_button = _make_button("Eraser")
	_eraser_button.toggle_mode = true
	_eraser_button.toggled.connect(_on_eraser_toggled)
	tools.add_child(_eraser_button)

	var undo_button := _make_button("Undo")
	undo_button.pressed.connect(_on_undo)
	tools.add_child(undo_button)

	var clear_button := _make_button("Clear")
	clear_button.pressed.connect(_on_clear)
	tools.add_child(clear_button)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.custom_minimum_size = Vector2(0, 30)
	tools.add_child(spacer)

	_finish_button = _make_button("Finish")
	_finish_button.disabled = true
	_finish_button.pressed.connect(_on_finish)
	tools.add_child(_finish_button)

	_back_button = _make_button("Save for later")
	_back_button.pressed.connect(_on_back)
	tools.add_child(_back_button)

	# --- black curtain on top: fades the UI in/out. Blocks clicks only while visible.
	_curtain = ColorRect.new()
	_curtain.color = Color(0, 0, 0, 1)
	_curtain.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_curtain)
	_curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _make_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 46)
	b.add_theme_font_size_override("font_size", 22)
	return b


func _make_color_button(c: Color) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(48, 48)
	for state in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = c
		sb.set_corner_radius_all(6)
		if state != "normal":
			sb.set_border_width_all(3)
			sb.border_color = Color.WHITE
		b.add_theme_stylebox_override(state, sb)
	b.pressed.connect(_on_color_pressed.bind(c))
	return b
