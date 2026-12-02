extends Control

const SHOW_CLEAR_BUTTON := true  # set to false to hide the Clear button from players
const OFFSET := Vector2(0, 0)    # nudge the whole board, e.g. Vector2(20, 20)

# Display names and colors per ending. Add new endings here later.
# Any ending not listed falls back to its capitalized id in white.
const ENDING_NAMES := {
	"good": "Good Ending",
	"lazy": "Lazy Ending",
	"speedrunner": "Speedrunner",
	"default": "Normal"
}
const ENDING_COLORS := {
	"good": Color(0.5, 1.0, 0.6),
	"lazy": Color(1.0, 0.85, 0.4),
	"speedrunner": Color(0.5, 0.8, 1.0),
	"default": Color(0.8, 0.8, 0.8)
}

var list: VBoxContainer
var clear_button: Button
var sort_button: Button
var armed := false
var sort_mode := "fastest"

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var vbox = VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 20)
	vbox.position = OFFSET
	add_child(vbox)

	var title = Label.new()
	title.text = "Leaderboard"
	title.add_theme_font_size_override("font_size", 48)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	sort_button = Button.new()
	sort_button.text = "Sort: Fastest First"
	sort_button.custom_minimum_size = Vector2(240, 50)
	sort_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sort_button.add_theme_font_size_override("font_size", 24)
	sort_button.pressed.connect(_on_sort_pressed)
	vbox.add_child(sort_button)

	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 450)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)

	list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	scroll.add_child(list)

	clear_button = Button.new()
	clear_button.text = "Clear All Records"
	clear_button.custom_minimum_size = Vector2(200, 50)
	clear_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	clear_button.add_theme_font_size_override("font_size", 24)
	clear_button.pressed.connect(_on_clear_pressed)
	clear_button.visible = SHOW_CLEAR_BUTTON
	vbox.add_child(clear_button)

	_populate()

func _populate():
	for c in list.get_children():
		c.queue_free()
	var sorted = Leaderboard.get_sorted("", sort_mode)
	clear_button.disabled = sorted.is_empty()
	sort_button.disabled = sorted.is_empty()
	if sorted.is_empty():
		var empty = Label.new()
		empty.text = "No runs recorded yet"
		empty.add_theme_font_size_override("font_size", 24)
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		list.add_child(empty)
		return
	for i in sorted.size():
		var e = sorted[i]
		# Rank 1 is always the fastest run, even when the list is flipped
		var rank = i + 1 if sort_mode == "fastest" else sorted.size() - i
		var ending_id = str(e.get("ending", "default"))
		var row = HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 30)
		list.add_child(row)
		row.add_child(_cell("%d." % rank, 60))
		row.add_child(_cell(str(e["name"]), 300))
		row.add_child(_cell(Leaderboard.format_time(e["time"]), 160))
		var ending_cell = _cell(ENDING_NAMES.get(ending_id, ending_id.capitalize()), 200)
		ending_cell.add_theme_color_override("font_color", ENDING_COLORS.get(ending_id, Color(1, 1, 1)))
		row.add_child(ending_cell)

func _on_sort_pressed():
	if sort_mode == "fastest":
		sort_mode = "slowest"
		sort_button.text = "Sort: Slowest First"
	else:
		sort_mode = "fastest"
		sort_button.text = "Sort: Fastest First"
	_populate()

func _on_clear_pressed():
	if not armed:
		armed = true
		clear_button.text = "Click again to confirm"
		get_tree().create_timer(3.0).timeout.connect(_disarm)
	else:
		Leaderboard.clear()
		_disarm()
		_populate()

func _disarm():
	if not is_instance_valid(clear_button):
		return
	armed = false
	clear_button.text = "Clear All Records"

func _cell(text: String, width: float) -> Label:
	var l = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 24)
	l.custom_minimum_size = Vector2(width, 0)
	return l
