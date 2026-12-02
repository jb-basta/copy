extends Node
@onready var animation_player = $drive_sequence
var skipped = false
var fade_layer: CanvasLayer
var fade_rect: ColorRect
func _ready():
	fade_layer = CanvasLayer.new()
	fade_layer.layer = 100
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 1)
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(fade_rect)
	add_child(fade_layer)
	animation_player.animation_finished.connect(_on_animation_finished)
	await get_tree().process_frame
	await get_tree().process_frame
	await _fade_from_black(10.0)
	animation_player.play("drive_sequence")
func _fade_to_black(duration: float = 1.0):
	var tween = create_tween()
	tween.tween_property(fade_rect, "color", Color(0, 0, 0, 1), duration)
	await tween.finished
func _fade_from_black(duration: float = 1.0):
	var tween = create_tween()
	tween.tween_property(fade_rect, "color", Color(0, 0, 0, 0), duration)
	await tween.finished
func _input(event):
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
		_skip()
func _skip():
	if skipped:
		return
	skipped = true
	animation_player.stop()
	await _fade_to_black(0.5)
	_go_to_game()
func _on_animation_finished(_anim_name):
	if not skipped:
		await _fade_to_black(1.0)
		_go_to_game()
func _go_to_game():
	get_tree().change_scene_to_file("res://levels/level.tscn")
