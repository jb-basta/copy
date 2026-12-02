extends Node
var fade_layer: CanvasLayer
var fade_rect: ColorRect
func _ready():
	var ending = GameState.get_ending()
	print("ENDING: ", ending, " run_active=", GameState.run_active, " name=", GameState.player_name, " time=", GameState.run_time, " items=", GameState.collected_items)
	if GameState.run_active:
		var final_time = GameState.finish_run()
		Leaderboard.add_entry(GameState.player_name, final_time, ending if ending != "" else "default")
	fade_layer = CanvasLayer.new()
	fade_layer.layer = 100
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 1)
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(fade_rect)
	add_child(fade_layer)
	await get_tree().process_frame
	await get_tree().process_frame
	await _fade_from_black(2.0)
	await get_tree().create_timer(5.0).timeout
	await _fade_to_black(2.0)
	get_tree().change_scene_to_file("res://ui/thank_you.tscn")
func _fade_to_black(duration: float = 1.0):
	var tween = create_tween()
	tween.tween_property(fade_rect, "color", Color(0, 0, 0, 1), duration)
	await tween.finished
func _fade_from_black(duration: float = 1.0):
	var tween = create_tween()
	tween.tween_property(fade_rect, "color", Color(0, 0, 0, 0), duration)
	await tween.finished
