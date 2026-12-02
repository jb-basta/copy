extends Node3D
var prompt_text = "Press E to Pack"
var has_been_used = false
var music_player: AudioStreamPlayer3D
func _ready():
	music_player = AudioStreamPlayer3D.new()
	music_player.stream = load("res://sounds/Five Nights at Freddy's Soundtrack - Music Box (Freddy's Music).mp3")
	music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	music_player.max_distance = 15.0
	music_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	music_player.volume_db = -25.0
	music_player.bus = "SFX"
	add_child(music_player)
func interact() -> void:
	if has_been_used:
		return
	has_been_used = true
	GameState.collect("music_box")
	var anim = find_child("AnimationPlayer", true, false)
	if anim:
		anim.get_animation("Take 001").loop_mode = Animation.LOOP_LINEAR
		anim.play("Take 001")
	music_player.play()
	await music_player.finished
	visible = false
