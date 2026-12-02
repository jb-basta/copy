extends Node3D

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		get_parent().rotate_y(deg_to_rad(-event.relative.x * GameState.sensitivity * 0.1))
		rotate_x(deg_to_rad(-event.relative.y * GameState.sensitivity * 0.1))
		rotation.x = clamp(rotation.x, deg_to_rad(-90), deg_to_rad(90))
