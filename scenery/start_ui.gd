extends Control

var fade_layer: CanvasLayer
var fade_rect: ColorRect
var leaderboard_node: Control

func _ready() -> void:
	# Always start the menu in a clean, clickable state
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	fade_layer = CanvasLayer.new()
	fade_layer.layer = 100
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(fade_rect)
	add_child(fade_layer)

	# Leaderboard is visible by default
	leaderboard_node = preload("res://ui/leaderboard_ui.gd").new()
	add_child(leaderboard_node)

func _process(_delta: float) -> void:
	pass

func _fade_to_black(duration: float = 1.0):
	var tween = create_tween()
	tween.tween_property(fade_rect, "color", Color(0, 0, 0, 1), duration)
	await tween.finished

func _on_start_pressed() -> void:
	var prompt = preload("res://ui/name_entry.gd").new()
	prompt.confirm_callback = func(player_name):
		GameState.start_run(player_name)
		await _fade_to_black(1.0)
		get_tree().change_scene_to_file("res://cutscenes/intro.tscn")
	add_child(prompt)

func _on_settings_pressed() -> void:
	var settings = load("res://ui/settings.tscn").instantiate()
	settings.back_callback = Callable()
	add_child(settings)

func _on_leaderboard_pressed() -> void:
	leaderboard_node.visible = not leaderboard_node.visible

func _on_exit_pressed() -> void:
	get_tree().quit()
