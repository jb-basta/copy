extends Node3D

signal memory_solved

@onready var hour_hand_pivot: Node3D = %HourPivot
@onready var minute_hand_pivot: Node3D = %MinutePivot
@onready var dialogue_cam: Camera3D = %DialogueCam
@onready var clock_cam: Camera3D = %ClockCam
@onready var task_label: Label = %TaskLabel   # NEW

var current_hour: int = 12
var current_minute: int = 0
var accepting_input := false
var round_index := 0

var rounds := [
	{
		"hour": 3, "minute": 0, "step": 15,
		"intro": [
			"Grandma: \"Come here, sweetheart, stand next to me.\"",
			"Grandma: \"I'm going to teach you how to tell time, okay?\"",
			"Grandma: \"Let's start simple. Turn the hands until it says three o'clock.\""
		],
		"success": ["Grandma: \"That's it! You're a natural.\""]
	},
	{
		"hour": 7, "minute": 30, "step": 5,
		"intro": [
			"Grandma: \"Good. Now let's try something a little trickier.\"",
			"Grandma: \"Make it say half past seven. That's when your favorite show used to come on.\""
		],
		"success": ["Grandma: \"Perfect. See? It's not so hard once you get the hang of it.\""]
	},
	{
		"hour": 6, "minute": 45, "step": 1,
		"intro": [
			"Grandma: \"One more. And this one's important, alright?\"",
			"Grandma: \"Quarter to six. That's when I put dinner on the table.\"",
			"Grandma: \"Every Saturday. Just in case you ever wanted to come by.\""
		],
		"success": [
			"Grandma: \"There. Now you'll always know just when to visit.\"",
			"Grandma: \"...I hope you remember.\""
		]
	}
]

func _ready() -> void:
	update_hands()
	dialogue_cam.current = true
	task_label.visible = false   # NEW — hidden until gameplay actually starts
	_start_round()

func _start_round() -> void:
	var round_data = rounds[round_index]
	task_label.visible = false   # NEW — hide during her dialogue
	var telephone_ui = get_tree().get_first_node_in_group("telephone_ui")
	var lines: Array = round_data["intro"]
	telephone_ui.open(lines, _blank_lines(lines.size()), 0.06)
	await telephone_ui.closed

	clock_cam.current = true
	accepting_input = true

	# NEW — show the reminder once the player actually has control
	task_label.text = "Task: Turn the hands to %s" % _format_time(round_data["hour"], round_data["minute"])
	task_label.visible = true

func _format_time(hour: int, minute: int) -> String:   # NEW
	return "%d:%02d" % [hour, minute]

func _blank_lines(count: int) -> Array:
	var arr: Array = []
	for i in count:
		arr.append("")
	return arr

func _unhandled_key_input(event: InputEvent) -> void:
	if not accepting_input:
		return
	var step: int = rounds[round_index]["step"]
	if event.pressed and event.keycode == KEY_LEFT:
		adjust_time(-step)
	elif event.pressed and event.keycode == KEY_RIGHT:
		adjust_time(step)
	elif event.pressed and event.keycode == KEY_ENTER:
		check_answer()

func adjust_time(delta_minutes: int) -> void:
	current_minute += delta_minutes
	if current_minute >= 60:
		current_minute -= 60
		current_hour = (current_hour % 12) + 1
	elif current_minute < 0:
		current_minute += 60
		current_hour -= 1
		if current_hour < 1:
			current_hour = 12
	update_hands()

func update_hands() -> void:
	minute_hand_pivot.rotation.z = -deg_to_rad(current_minute * 6.0)
	hour_hand_pivot.rotation.z = -deg_to_rad((current_hour % 12) * 30.0 + current_minute * 0.5)

func check_answer() -> void:
	var round_data = rounds[round_index]
	if current_hour == round_data["hour"] and current_minute == round_data["minute"]:
		accepting_input = false
		task_label.visible = false   # NEW
		dialogue_cam.current = true

		var telephone_ui = get_tree().get_first_node_in_group("telephone_ui")
		var lines: Array = round_data["success"]
		telephone_ui.open(lines, _blank_lines(lines.size()), 0.06)
		await telephone_ui.closed

		round_index += 1
		if round_index < rounds.size():
			await get_tree().create_timer(0.5).timeout
			current_hour = 12
			current_minute = 0
			update_hands()
			_start_round()
		else:
			await get_tree().create_timer(0.5).timeout
			memory_solved.emit()
	else:
		var telephone_ui = get_tree().get_first_node_in_group("telephone_ui")
		telephone_ui.open(["Grandma: \"Not quite. Try again, sweetheart.\""], [""], 0.06)
		await telephone_ui.closed
