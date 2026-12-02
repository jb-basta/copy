extends Node3D
var has_been_used = false
var minigame_done = false
var is_busy = false
var prompt_text = "Press E to Interact"
func interact() -> void:
	print("interact called! flashback_done:", GameState.typewriter_flashback_done)
	if is_busy:
		return
	if minigame_done:
		return
	if not GameState.typewriter_flashback_done:
		if has_been_used:
			return
		has_been_used = true
		is_busy = true
		_start_memory_sequence()
	else:
		is_busy = true
		print("opening original minigame!")
		var minigame = get_tree().get_first_node_in_group("typewriter_minigame")
		minigame.open()
		await minigame.closed
		if minigame.is_completed():
			minigame_done = true
			queue_free()
		is_busy = false
func _start_memory_sequence():
	var fade = get_tree().get_first_node_in_group("fade_screen")
	var telephone_ui = get_tree().get_first_node_in_group("telephone_ui")
	get_tree().paused = true
	telephone_ui.open([
		"Woah, what's this? Grandma's typewriter.",
		"This thing reminds me of when she taught me how to type for the first time.",
		"Might even be some of my earliest memories.",
		"How did it go again?"
	], [
		"res://voice_lines/type_writer1.mp3",
		"res://voice_lines/type_writer2.mp3",
		"res://voice_lines/type_writer3.mp3",
		"res://voice_lines/type_writer4.mp3",
		""
	], [0.10, 0.05, 0.05, 0.05])
	await telephone_ui.closed
	get_tree().paused = false
	is_busy = false
	has_been_used = false
	GameState.typewriter_flashback_done = true
	fade.transition_to_flashback()
