extends Control

var _starting_run := false

func _ready() -> void:
	$CenterContainer/Panel/Margin/VBox/StartButton.pressed.connect(_start_game)
	$CenterContainer/Panel/Margin/VBox/QuitButton.pressed.connect(_quit_game)

func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not (event as InputEventKey).pressed or (event as InputEventKey).echo:
		return
	var key_event := event as InputEventKey
	var viewport := get_viewport()
	if viewport != null:
		viewport.set_input_as_handled()
	match _get_keyboard_action(key_event):
		&"start":
			_start_game()
		&"quit":
			_quit_game()

func _get_keyboard_action(key_event: InputEventKey) -> StringName:
	if key_event.keycode == KEY_SPACE or key_event.physical_keycode == KEY_SPACE:
		return &"start"
	if key_event.keycode == KEY_ESCAPE or key_event.physical_keycode == KEY_ESCAPE:
		return &"quit"
	return &""

func _start_game() -> void:
	if _starting_run:
		return
	_starting_run = true
	Global.reset_run_state()
	get_tree().change_scene_to_file("res://world/world_dungeon_random.tscn")

func _quit_game() -> void:
	get_tree().quit()
