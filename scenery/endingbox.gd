extends Area3D
func _ready():
	body_entered.connect(_on_body_entered)
func _on_body_entered(body):
	if body.name == "Player" and GameState.has_required_item():
		_trigger_ending()
func _trigger_ending():
	var fade_layer = CanvasLayer.new()
	fade_layer.layer = 100
	var fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(fade_rect)
	add_child(fade_layer)
	var tween = create_tween()
	tween.tween_property(fade_rect, "color", Color(0, 0, 0, 1), 2.0)
	await tween.finished
	get_tree().change_scene_to_file("res://cutscenes/ending.tscn")
