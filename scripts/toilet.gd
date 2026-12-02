extends Node3D

var prompt_text = "Press E to Flush"
var is_flushing = false

func interact() -> void:
	if is_flushing:
		return
	is_flushing = true
	$AudioStreamPlayer3D.play()
	await $AudioStreamPlayer3D.finished
	is_flushing = false
