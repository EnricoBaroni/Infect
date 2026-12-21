extends CanvasLayer

# DeathScreen — shown when the player dies.
# Freezes gameplay via get_tree().paused. Stays usable because process_mode = ALWAYS.
# Restarting resets all Global run state then reloads the current scene.
#
# Extension points for future Isaac-like death summary:
#   - Add exported fields to the _payload dict emitted by EventBus.player_died
#     (floor_number, items collected, killer, etc.) — these arrive here as _last_death_payload.
#   - Add Label nodes for floor, build, killer and populate them in _on_player_died().
#   - No structural changes to the freeze/restart flow are required.

var _last_death_payload: Dictionary = {}

func _ready() -> void:
	hide()
	EventBus.player_died.connect(_on_player_died)
	$CenterContainer/VBoxContainer/RestartButton.pressed.connect(_on_restart_pressed)
	$CenterContainer/VBoxContainer/MainMenuButton.pressed.connect(_on_main_menu_pressed)

func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if key_event.pressed and not key_event.echo and (key_event.physical_keycode == KEY_SPACE or key_event.keycode == KEY_SPACE):
		get_viewport().set_input_as_handled()
		_on_restart_pressed()

func _on_player_died(payload: Dictionary) -> void:
	_last_death_payload = payload
	Global.is_dead = true
	show()
	get_tree().paused = true

func _on_restart_pressed() -> void:
	get_tree().paused = false
	Global.reset_run_state()
	get_tree().reload_current_scene()

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	Global.reset_run_state()
	get_tree().change_scene_to_file("res://ui/main_menu.tscn")
