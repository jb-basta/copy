extends RayCast3D

var interact_prompt

func _ready():
	interact_prompt = get_tree().get_first_node_in_group("interact_prompt")

func _physics_process(delta: float) -> void:
	if is_colliding():
		var hit = get_collider()

		var node = hit
		while node.get_parent() != null:
			if node.has_method("interact"):
				if node.get("has_been_used") == true:
					interact_prompt.hide_prompt()
					return
				var prompt_text = "Press E to Pack"
				if node.get("prompt_text") != null:
					prompt_text = node.prompt_text
				interact_prompt.show_prompt(prompt_text)
				if Input.is_action_just_pressed("interact"):
					node.interact()
				return
			node = node.get_parent()

		interact_prompt.hide_prompt()
	else:
		interact_prompt.hide_prompt()
