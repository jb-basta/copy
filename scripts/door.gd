extends Node3D
var prompt_text = "Press E to Open"
var opened = false
func interact() -> void:
	toggle_door()
	if opened:
		prompt_text = "Press E to Close"
	else:
		prompt_text = "Press E to Open"
func toggle_door():
	if $AnimationPlayer.current_animation != "open" and $AnimationPlayer.current_animation != "close":
		opened = !opened
		if !opened:
			$AnimationPlayer.play("close")
		if opened:
			$AnimationPlayer.play("open")
