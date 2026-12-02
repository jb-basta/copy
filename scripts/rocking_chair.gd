extends Node3D
var prompt_text = "Press E to Rock"
var is_rocking = false
var rock_time = 0.0
var rock_duration = 5.0
var rock_speed = 3.0
var rock_amount = 0.15
var has_shown_code = false
var creak_player: AudioStreamPlayer3D
var last_creak_direction = 0.0
func _ready():
	creak_player = AudioStreamPlayer3D.new()
	creak_player.stream = load("res://soundbites/creeking.mp3")
	creak_player.max_distance = 15.0
	creak_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	creak_player.bus = "SFX"
	add_child(creak_player)
func interact() -> void:
	if is_rocking:
		return
	is_rocking = true
	rock_time = 0.0
func _process(delta):
	if is_rocking:
		rock_time += delta
		var progress = rock_time / rock_duration
		var fade = 1.0 - smoothstep(0.7, 1.0, progress)
		var angle = sin(rock_time * rock_speed) * rock_amount * fade
		var current_direction = sign(cos(rock_time * rock_speed))
		if current_direction != last_creak_direction and fade > 0.1:
			last_creak_direction = current_direction
			creak_player.pitch_scale = randf_range(0.9, 1.1)
			creak_player.play()
		rotation.z = angle
		if rock_time >= rock_duration:
			is_rocking = false
			rotation.z = 0.0
			creak_player.stop()
			if not has_shown_code and GameState.has_read_sticky_note:
				has_shown_code = true
				var ui = get_tree().get_first_node_in_group("telephone_ui")
				ui.open([
					"Something falls from beneath the chair...",
					"A small piece of paper with numbers on it.",
					"The code is: 1976"
				], ["", "", ""], 0.06)
