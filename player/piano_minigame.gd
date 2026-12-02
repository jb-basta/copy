extends CanvasLayer
# Piano mini game. The whole keyboard is built in code, so the .tscn is just this script
# on a CanvasLayer. Add it to player.tscn next to TypewriterMinigame / CodeInputUI.
signal closed

# ------------------------------------------------------------------ key bindings
# 11 white keys (left -> right) and 7 black keys (left -> right)
const WHITE_KEYCODES := [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0, KEY_MINUS]
const WHITE_LABELS := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-"]
const BLACK_KEYCODES := [KEY_Z, KEY_X, KEY_C, KEY_V, KEY_B, KEY_N, KEY_M]
const BLACK_LABELS := ["Z", "X", "C", "V", "B", "N", "M"]
# Black key i sits in the gap to the right of white key BLACK_AFTER_WHITE[i].
# (a real piano has no black key after E and B, i.e. white keys 2 and 6)
const BLACK_AFTER_WHITE := [0, 1, 3, 4, 5, 7, 8]

# ------------------------------------------------------------------ sounds
# One entry per key, left -> right. Change a line here to change what a key plays.
const SOUND_DIR := "res://soundbites/piano/"
const WHITE_SOUNDS := [
	"white_tiles/middle-c-piano-c4-422087.mp3", # 1
	"white_tiles/d-piano-d4-422091.mp3",        # 2
	"white_tiles/e-piano-e4-422092.mp3",        # 3
	"white_tiles/f-piano-f4-422093.mp3",        # 4
	"white_tiles/f-piano-f4-422101.mp3",        # 5
	"white_tiles/g-piano-g4-422102.mp3",        # 6
	"white_tiles/g-piano-g4-422103.mp3",        # 7
	"white_tiles/a-piano-a4-422104.mp3",        # 8
	"white_tiles/b-piano-b4-422106.mp3",        # 9
	"white_tiles/high-c-piano-c5-422108.mp3",   # 0
	"white_tiles/piano-g-6200.mp3",             # -
]
const BLACK_SOUNDS := [
	"black_tiles/do-80236.mp3",   # Z
	"black_tiles/re-78500.mp3",   # X
	"black_tiles/mi-80239.mp3",   # C
	"black_tiles/fa-78409.mp3",   # V
	"black_tiles/sol-101774.mp3", # B
	"black_tiles/la-80237.mp3",   # N
	"black_tiles/si-80238.mp3",   # M
]
const VOLUME_DB := -4.0

# ------------------------------------------------------------------ state
var is_open := false
var white_streams: Array = []
var black_streams: Array = []
var white_panels: Array = []
var black_panels: Array = []
var held := {}
var ui_root: Control

var style_white: StyleBoxFlat
var style_white_down: StyleBoxFlat
var style_black: StyleBoxFlat
var style_black_down: StyleBoxFlat

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS   # must keep working while the tree is paused
	add_to_group("piano_minigame")
	_make_styles()
	white_streams = _load_streams(WHITE_SOUNDS)
	black_streams = _load_streams(BLACK_SOUNDS)

# ------------------------------------------------------------------ open / close
func open() -> void:
	if is_open:
		return
	is_open = true
	held.clear()
	_build_keyboard()
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	InputMap.action_erase_events("pause")   # same trick the other mini games use, so ESC closes us instead of opening the pause menu
	var prompt = get_tree().get_first_node_in_group("interact_prompt")
	if prompt:
		prompt.hide_prompt()

func close() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	held.clear()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var escape_event := InputEventKey.new()
	escape_event.keycode = KEY_ESCAPE
	InputMap.action_add_event("pause", escape_event)
	closed.emit()

# ------------------------------------------------------------------ input
func _input(event: InputEvent) -> void:
	if not is_open:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
		return
	var key_event := event as InputEventKey
	if key_event == null:
		return
	var code: int = key_event.physical_keycode
	var wi := WHITE_KEYCODES.find(code)
	var bi := BLACK_KEYCODES.find(code)
	if wi == -1 and bi == -1:
		return
	get_viewport().set_input_as_handled()
	if key_event.echo:
		return
	var is_black := bi != -1
	var idx := bi if is_black else wi
	if key_event.pressed:
		_press_key(is_black, idx)
	else:
		_release_key(is_black, idx)

func _on_key_gui_input(event: InputEvent, is_black: bool, idx: int) -> void:
	# Bonus: clicking a key with the mouse also works.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_press_key(is_black, idx)
		get_tree().create_timer(0.15).timeout.connect(_release_key.bind(is_black, idx))

# ------------------------------------------------------------------ playing
func _press_key(is_black: bool, idx: int) -> void:
	var id := _key_id(is_black, idx)
	if held.has(id):
		return
	held[id] = true
	_set_visual(is_black, idx, true)
	var streams: Array = black_streams if is_black else white_streams
	_play(streams[idx])

func _release_key(is_black: bool, idx: int) -> void:
	var id := _key_id(is_black, idx)
	if not held.has(id):
		return
	held.erase(id)
	_set_visual(is_black, idx, false)

func _key_id(is_black: bool, idx: int) -> String:
	return ("b" if is_black else "w") + str(idx)

func _play(stream: AudioStream) -> void:
	if stream == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.bus = "SFX"
	p.volume_db = VOLUME_DB
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)   # notes ring out fully and overlap, like a real piano

func _load_streams(paths: Array) -> Array:
	var out: Array = []
	for rel in paths:
		var full: String = SOUND_DIR + rel
		if ResourceLoader.exists(full):
			out.append(load(full))
		else:
			push_warning("Piano: missing sound file " + full)
			out.append(null)
	return out

# ------------------------------------------------------------------ visuals
func _make_styles() -> void:
	style_white = _key_style(Color(0.96, 0.93, 0.85))
	style_white_down = _key_style(Color(0.78, 0.72, 0.60))
	style_black = _key_style(Color(0.12, 0.10, 0.09))
	style_black_down = _key_style(Color(0.34, 0.28, 0.22))

func _key_style(color: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = Color(0.22, 0.15, 0.08)
	s.set_border_width_all(2)
	s.corner_radius_bottom_left = 8
	s.corner_radius_bottom_right = 8
	return s

func _set_visual(is_black: bool, idx: int, down: bool) -> void:
	var panels: Array = black_panels if is_black else white_panels
	if idx >= panels.size():
		return
	var panel: Panel = panels[idx]
	if is_black:
		panel.add_theme_stylebox_override("panel", style_black_down if down else style_black)
	else:
		panel.add_theme_stylebox_override("panel", style_white_down if down else style_white)
	panel.get_child(0).position.y += 4.0 if down else -4.0

func _build_keyboard() -> void:
	if is_instance_valid(ui_root):
		ui_root.queue_free()
	white_panels.clear()
	black_panels.clear()

	# Size the keys from the window so it looks right on any resolution.
	var vp := get_viewport().get_visible_rect().size
	var white_w := clampf(vp.x * 0.065, 56.0, 110.0)
	var white_h := white_w * 3.6
	var black_w := white_w * 0.6
	var black_h := white_h * 0.62
	var font_size := int(white_w * 0.28)

	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.05, 0.03, 0.85)
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root = dim

	var center := CenterContainer.new()
	dim.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 28)
	center.add_child(box)

	var kb := Control.new()
	kb.custom_minimum_size = Vector2(white_w * WHITE_KEYCODES.size(), white_h)
	box.add_child(kb)

	# wooden frame behind the keys
	var pad := white_w * 0.18
	var frame := Panel.new()
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color(0.30, 0.18, 0.09)
	frame_style.set_corner_radius_all(10)
	frame.add_theme_stylebox_override("panel", frame_style)
	frame.position = Vector2(-pad, -pad * 1.6)
	frame.size = kb.custom_minimum_size + Vector2(pad * 2.0, pad * 2.6)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kb.add_child(frame)

	# white keys first (underneath) ...
	for i in WHITE_KEYCODES.size():
		var key := _make_key(false, i, WHITE_LABELS[i], Vector2(i * white_w, 0.0), Vector2(white_w - 2.0, white_h), font_size)
		kb.add_child(key)
		white_panels.append(key)
	# ... then black keys on top
	for i in BLACK_KEYCODES.size():
		var gap_x: float = (BLACK_AFTER_WHITE[i] + 1) * white_w
		var key := _make_key(true, i, BLACK_LABELS[i], Vector2(gap_x - black_w * 0.5, 0.0), Vector2(black_w, black_h), font_size)
		kb.add_child(key)
		black_panels.append(key)

	var hint := Label.new()
	hint.text = "Press ESC to close"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 18)
	hint.add_theme_color_override("font_color", Color(0.85, 0.78, 0.62))
	box.add_child(hint)

func _make_key(is_black: bool, idx: int, label_text: String, pos: Vector2, sz: Vector2, font_size: int) -> Panel:
	var p := Panel.new()
	p.position = pos
	p.size = sz
	p.add_theme_stylebox_override("panel", style_black if is_black else style_white)
	p.gui_input.connect(_on_key_gui_input.bind(is_black, idx))

	var l := Label.new()
	l.text = label_text
	l.position = Vector2(0.0, sz.y - font_size * 2.0)
	l.size = Vector2(sz.x, font_size * 1.6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", Color(0.85, 0.80, 0.68) if is_black else Color(0.25, 0.16, 0.06))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	return p
