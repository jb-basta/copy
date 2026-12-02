extends CanvasLayer
signal scene_transition_done
@onready var fade = $Fade
var saved_player_position: Vector3
var saved_player_rotation: Vector3
func _ready():
	get_parent().call_deferred("remove_child", self)
	Engine.get_main_loop().root.call_deferred("add_child", self)
	fade.color = Color(0, 0, 0, 0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
func fade_to_black(duration: float = 1.0):
	var tween = create_tween()
	tween.tween_property(fade, "color", Color(0, 0, 0, 1), duration)
	await tween.finished
func fade_from_black(duration: float = 1.0):
	var tween = create_tween()
	tween.tween_property(fade, "color", Color(0, 0, 0, 0), duration)
	await tween.finished
func transition_to_flashback():
	var player = get_tree().get_first_node_in_group("player")
	if player:
		saved_player_position = player.global_position
		saved_player_rotation = player.rotation
	await fade_to_black(1.5)
	get_tree().change_scene_to_file("res://home.tscn")
	await get_tree().process_frame
	await get_tree().process_frame
	await fade_from_black(1.0)
	var flashback_ui = get_tree().get_first_node_in_group("flashback_ui")
	flashback_ui.open()
	await flashback_ui.flashback_ended
	await fade_to_black(1.5)
	get_tree().change_scene_to_file("res://levels/level.tscn")
	await get_tree().process_frame
	await get_tree().process_frame
	var restored_player = get_tree().get_first_node_in_group("player")
	if restored_player:
		restored_player.global_position = saved_player_position
		restored_player.rotation = saved_player_rotation
	await fade_from_black(1.5)
	scene_transition_done.emit()
	
func transition_to_clock_flashback() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player:
		saved_player_position = player.global_position
		saved_player_rotation = player.rotation

	await fade_to_black(1.5)
	get_tree().change_scene_to_file("res://ClockFlashback.tscn")
	await get_tree().process_frame
	await get_tree().process_frame
	await fade_from_black(1.0)

	var controller = get_tree().get_first_node_in_group("clock_flashback_controller")
	await controller.memory_solved

	GameState.clock_solved = true

	await fade_to_black(1.5)
	get_tree().change_scene_to_file("res://levels/level.tscn")
	await get_tree().process_frame
	await get_tree().process_frame

	var restored_player = get_tree().get_first_node_in_group("player")
	if restored_player:
		restored_player.global_position = saved_player_position
		restored_player.rotation = saved_player_rotation

	await fade_from_black(1.5)
