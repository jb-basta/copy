extends Control
@onready var label = $Label
var fade_rect: ColorRect

const ENDING_DATA := {
	"good": {"title": "Good Ending"},
	"lazy": {"title": "Lazy Ending"},
	"speedrunner": {"title": "Speedrunner"},
	"default": {"title": "Ending"}
}

func _ready():
	print("THANK YOU SCREEN SCRIPT RUNNING")
	get_tree().paused = false
	var ending = GameState.get_ending()
	if ending == "":
		ending = "default"
	var data = ENDING_DATA.get(ending, {"title": ending.capitalize()})
	label.text = data["title"]
	print("THANK YOU SCREEN: ending=", ending)
	label.modulate = Color(1, 1, 1, 0)
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade_rect)
	await get_tree().process_frame
	var tween = create_tween()
	tween.tween_property(label, "modulate", Color(1, 1, 1, 1), 2.0)
	await tween.finished
	await get_tree().create_timer(3.0).timeout
	tween = create_tween()
	tween.tween_property(fade_rect, "color", Color(0, 0, 0, 1), 2.0)
	await tween.finished
	GameState.reset()
	get_tree().change_scene_to_file("res://scenery/start_ui.tscn")
