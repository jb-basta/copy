extends CharacterBody3D

const SPEED = 3.0
const JUMP_VELOCITY = 4.5
const AIR_ACCEL = 25.0
const BOB_AMP = 0.06
const BOB_SWAY = 0.06

@onready var footstep_player = $FootstepPlayer

var footstep_sounds = [
	preload("res://sounds/footstep_wood_1.mp3"),
	preload("res://sounds/footstep_wood_2.mp3"),
	preload("res://sounds/footstep_wood_3.mp3")
]

var footstep_timer = 0.0
var footstep_interval = 0.4
var last_footstep = 0
var was_moving = false

var camera: Camera3D
var camera_base_pos := Vector3.ZERO
var bob_time := 0.0

func _ready():
	footstep_player.volume_db = -25
	footstep_player.bus = "SFX"
	camera = get_viewport().get_camera_3d()
	if camera:
		camera_base_pos = camera.position

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if is_on_floor():
		# Full, instant control on the ground
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)
	elif direction:
		# Weaker, gradual steering in the air
		velocity.x = move_toward(velocity.x, direction.x * SPEED, AIR_ACCEL * delta)
		velocity.z = move_toward(velocity.z, direction.z * SPEED, AIR_ACCEL * delta)
	# In the air with no input, momentum is kept

	move_and_slide()

	var is_moving = direction.length() > 0 and is_on_floor()

	_update_bob(delta, is_moving)

	if is_moving:
		# Play immediately on first frame of movement
		if not was_moving:
			footstep_timer = footstep_interval
		
		footstep_timer += delta
		if footstep_timer >= footstep_interval:
			footstep_timer = 0.0
			_play_footstep()
	else:
		footstep_timer = 0.0
		# Stop sound immediately when player stops
		if was_moving and footstep_player.playing:
			footstep_player.stop()

	was_moving = is_moving

func _update_bob(delta: float, moving: bool):
	if camera == null:
		return
	var strength = GameState.view_bob_strength if GameState.view_bob_enabled else 0.0
	var target = camera_base_pos
	if moving and strength > 0.0:
		bob_time += delta
		var phase = bob_time * TAU / footstep_interval
		target.y += sin(phase) * BOB_AMP * strength
		target.x += cos(phase * 0.5) * BOB_SWAY * strength
	else:
		bob_time = 0.0
	camera.position = camera.position.lerp(target, clamp(delta * 12.0, 0.0, 1.0))

func _play_footstep():
	var next = last_footstep
	while next == last_footstep:
		next = randi() % footstep_sounds.size()
	last_footstep = next
	footstep_player.pitch_scale = randf_range(0.9, 1.1)
	footstep_player.stream = footstep_sounds[next]
	footstep_player.play()
