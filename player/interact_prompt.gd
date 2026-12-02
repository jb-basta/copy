extends CanvasLayer

@onready var label = $InteractLabel

func _ready():
	label.visible = false
	layer = -1

func show_prompt(text: String = "Press E to Pack"):
	label.text = text
	label.visible = true

func hide_prompt():
	label.visible = false
