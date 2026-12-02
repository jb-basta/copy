extends CanvasLayer

@onready var crosshair_layer = get_parent().get_node("CanvasLayer")

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	$ColorRect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$ColorRect2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$settings.pressed.connect(_on_settings_pressed)

func _process(_delta):
	crosshair_layer.visible = not get_tree().paused

func _on_settings_pressed():
	visible = false
	var layer = CanvasLayer.new()
	layer.layer = 100
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	var settings = load("res://ui/settings.tscn").instantiate()
	settings.process_mode = Node.PROCESS_MODE_ALWAYS
	settings.back_callback = func():
		visible = true
		layer.queue_free()
	layer.add_child(settings)
	get_tree().root.add_child(layer)
