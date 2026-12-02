extends Node3D
var has_been_used = false
var ringtone_player: AudioStreamPlayer3D
var pickup_player: AudioStreamPlayer3D
const RINGTONE_VOLUME = -30.0
func _ready():
	if GameState.telephone_packed:
		queue_free()
		return
	ringtone_player = AudioStreamPlayer3D.new()
	ringtone_player.stream = load("res://soundbites/ringtone.mp3")
	ringtone_player.volume_db = RINGTONE_VOLUME
	ringtone_player.max_distance = 20.0
	ringtone_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	ringtone_player.autoplay = true
	ringtone_player.bus = "SFX"
	ringtone_player.finished.connect(func(): ringtone_player.play())
	add_child(ringtone_player)
	pickup_player = AudioStreamPlayer3D.new()
	pickup_player.stream = load("res://soundbites/pickup.mp3")
	pickup_player.max_distance = 15.0
	pickup_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	pickup_player.bus = "SFX"
	add_child(pickup_player)
func interact() -> void:
	if has_been_used:
		return
	has_been_used = true
	GameState.telephone_packed = true
	GameState.collect("telephone")
	ringtone_player.stop()
	pickup_player.play()
	await pickup_player.finished
	var ui = get_tree().get_first_node_in_group("telephone_ui")
	ui.open([], [], [0.11, 0.09, 0.08, 0.09], [-10.0, -10.0, 0.0, 0.0], [1.0, -1.0, 1.0, 0.0])
	await ui.closed
	pickup_player.play()
	await pickup_player.finished
	queue_free()
