extends Node3D

var prompt_text = "Press E to Pack"
var has_been_used = false
var is_busy = false

func _ready() -> void:
	if GameState.clock_packed:
		has_been_used = true
		pack_clock()
	elif GameState.clock_solved:
		has_been_used = true
		await get_tree().create_timer(3.5).timeout
		GameState.clock_packed = true
		pack_clock()

func interact() -> void:
	if is_busy or has_been_used:
		return
	is_busy = true

	var fade = get_tree().get_first_node_in_group("fade_screen")
	var telephone_ui = get_tree().get_first_node_in_group("telephone_ui")
	get_tree().paused = true

	telephone_ui.open([
		"The old wall clock. It's still ticking after all this time.",
		"I remember Grandma sitting me down right here, teaching me to read it.",
		"\"So you'll always know when to visit,\" she used to say.",
		"...I should've listened closer."
	], [
		"",
		"",
		"",
		""
	], 0.06)
	await telephone_ui.closed

	get_tree().paused = false
	await fade.transition_to_clock_flashback()

func pack_clock() -> void:
	GameState.collect("clock")
	if has_node("AudioStreamPlayer3D"):
		$AudioStreamPlayer3D.stop()
	visible = false
