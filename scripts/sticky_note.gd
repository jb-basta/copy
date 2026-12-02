extends StaticBody3D
var prompt_text = "Press E to Read"
var has_been_used = false
func interact() -> void:
	if has_been_used:
		return
	has_been_used = true
	GameState.has_read_sticky_note = true
	$OmniLight3D.visible = false
	var ui = get_tree().get_first_node_in_group("telephone_ui")
	ui.open([
		"A note scrawled in shaky handwriting.",
		"\"It's right by my rocking chair.\""
	], ["", ""], 0.06)
