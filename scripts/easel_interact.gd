extends Node3D
## Root script of easel.tscn (the instanced easel_standee.glb).
## Same contract as your other interactables: player_interact.gd calls interact(),
## reads prompt_text and hides the prompt when has_been_used is true.
##
## Flow: E -> fade to black -> 2D drawing mini-game -> Finish -> fade back in
## -> the drawing is now on the canvas. No dialogue.
##
## Two ways out of the drawing screen:
##   "Save for later" -> the painting is kept and shown on the canvas; E again continues painting it.
##   "Finish"         -> same, but the painting is locked: no more painting.

const MINIGAME_SCRIPT := preload("res://player/drawing_minigame.gd")

# ---- Canvas front face, measured from easel_standee.glb (model units, relative to this node) ----
const CANVAS_CENTER := Vector3(0.0839, 7.9622, 1.7511)
const CANVAS_SIZE := Vector2(3.9914, 5.1166)   # portrait, aspect 0.78
const CANVAS_TILT_DEG := -8.937                # the board leans backwards around X
const SURFACE_OFFSET := 0.03                   # float the drawing slightly above the board (no z-fighting)

@export var use_fade := true
## 0 = painting is lit only by the room. Raise (e.g. 0.2) if the art still looks too dark.
@export_range(0.0, 1.0) var self_glow := 0.0
## house_interior uses a LightmapGI, which only lights *baked* meshes. Objects added at runtime
## (like this painting) get no baked light, so - exactly like your typewriter and picture frame -
## the easel carries its own small warm OmniLight3D.
@export var add_light := true
@export var light_energy := 1.5

var prompt_text := "Press E to Paint"
var has_been_used := false
var is_busy := false

var _surface: MeshInstance3D
var _material: StandardMaterial3D
var _saved_pause_events: Array[InputEvent] = []


func _ready() -> void:
	_build_surface()
	if add_light:
		_build_light()
	# The house scene is reloaded after every flashback (change_scene_to_file),
	# so the painting lives in GameState and is re-applied here.
	if GameState.easel_drawing != null:
		_apply_drawing(GameState.easel_drawing)
	_refresh_state()


func interact() -> void:
	if is_busy or has_been_used:
		return
	is_busy = true

	var fade = get_tree().get_first_node_in_group("fade_screen") if use_fade else null

	_enter_modal()
	if fade:
		await fade.fade_to_black(0.5)

	var ui = MINIGAME_SCRIPT.new()
	get_tree().root.add_child(ui)
	ui.open(GameState.easel_drawing)          # null on the first visit = blank paper
	var result = await ui.finished            # Image to keep, or null if nothing was drawn
	var is_final: bool = ui.is_final          # true = player pressed Finish
	ui.queue_free()                           # fade overlay is still black here -> seamless

	if result != null:
		GameState.easel_drawing = result
		_apply_drawing(result)
		if is_final:
			GameState.easel_finished = true
			GameState.collect("easel")
	_refresh_state()

	_exit_modal()
	if fade:
		await fade.fade_from_black(1.0)       # "return to the present"
	is_busy = false


## Prompt text / locked state follow what GameState says (also restores them after a scene reload).
func _refresh_state() -> void:
	has_been_used = GameState.easel_finished
	if GameState.easel_drawing == null:
		prompt_text = "Press E to Paint"
	else:
		prompt_text = "Press E to Continue Painting"


# ---------------------------------------------------------------- 3D canvas

func _build_surface() -> void:
	_surface = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = CANVAS_SIZE
	_surface.mesh = quad

	_material = StandardMaterial3D.new()
	_material.roughness = 0.95
	_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_surface.material_override = _material

	var tilt := Basis(Vector3.RIGHT, deg_to_rad(CANVAS_TILT_DEG))
	_surface.transform = Transform3D(tilt, CANVAS_CENTER + tilt * Vector3(0, 0, SURFACE_OFFSET))
	_surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_surface.visible = false                  # blank canvas = the model's own white board
	add_child(_surface)


func _build_light() -> void:
	var light := OmniLight3D.new()
	light.light_color = Color(1, 1, 0.6)          # same warm tint as your typewriter light
	light.light_energy = light_energy
	light.omni_range = 2.5                        # in WORLD units (see scale compensation below)
	# The easel instance is scaled down (~0.12). Cancel that on the light so its range and
	# distance stay in world units no matter how you scale the easel.
	var s := maxf(global_transform.basis.get_scale().x, 0.0001)
	light.scale = Vector3.ONE / s
	var front: Vector3 = _surface.transform.basis.z   # canvas front normal, local space
	light.position = CANVAS_CENTER + front * (0.7 / s)
	add_child(light)


func _apply_drawing(img: Image) -> void:
	var tex_img := Image.new()
	tex_img.copy_from(img)
	tex_img.generate_mipmaps()                # keeps the art clean when seen from far away
	var tex := ImageTexture.create_from_image(tex_img)
	_material.albedo_texture = tex
	if self_glow > 0.0:
		_material.emission_enabled = true
		_material.emission_texture = tex
		_material.emission_energy_multiplier = self_glow
	_surface.visible = true


# ---------------------------------------------------------------- pause / mouse
# Same idea as your typewriter minigame (pause tree, free the mouse, erase the
# "pause" action so Esc doesn't open the pause menu), but the original events
# are saved and restored exactly.

func _enter_modal() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_saved_pause_events = InputMap.action_get_events("pause")
	InputMap.action_erase_events("pause")


func _exit_modal() -> void:
	InputMap.action_erase_events("pause")
	if _saved_pause_events.is_empty():
		var esc := InputEventKey.new()
		esc.physical_keycode = KEY_ESCAPE
		InputMap.action_add_event("pause", esc)
	else:
		for e in _saved_pause_events:
			InputMap.action_add_event("pause", e)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false
