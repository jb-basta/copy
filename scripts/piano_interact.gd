extends Node3D
# Attach to the root of piano.tscn.
# player_interact.gd (the RayCast3D) walks up from whatever it hits until it finds
# a node with an interact() method, so this script must sit on the piano's ROOT node.

# Stays false on purpose: player_interact.gd hides the prompt when this is true,
# and the piano should be playable as many times as the player wants.
var has_been_used = false
var prompt_text = "Press E to Play Piano"
var is_busy = false

func interact() -> void:
	if is_busy:
		return
	var minigame = get_tree().get_first_node_in_group("piano_minigame")
	if minigame == null:
		push_warning("Piano: no PianoMinigame found in group 'piano_minigame'. Did you add it to player.tscn?")
		return
	is_busy = true
	minigame.open()
	await minigame.closed
	is_busy = false
