extends Node3D

var prompt_text = "Press E to Enter Code"
var is_unlocked = false
var is_open = false

func interact() -> void:
	if not is_unlocked:
		var ui = get_tree().get_first_node_in_group("code_input_ui")
		ui.open()
		ui.correct_code.connect(_on_correct_code, CONNECT_ONE_SHOT)
	else:
		var anim = find_child("AnimationPlayer", true, false)
		if anim:
			if is_open:
				anim.play("close")
				is_open = false
				prompt_text = "Press E to Open"
			else:
				anim.play("open")
				is_open = true
				prompt_text = "Press E to Close"

func _on_correct_code():
	is_unlocked = true
	is_open = true
	prompt_text = "Press E to Close"
	var anim = find_child("AnimationPlayer", true, false)
	if anim:
		anim.play("open")
