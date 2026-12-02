extends WorldEnvironment

func _ready():
	add_to_group("world_environment")
	if environment:
		environment.adjustment_enabled = true
		environment.adjustment_brightness = GameState.brightness
