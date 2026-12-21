extends Control

func _ready() -> void:
	$CenterContainer/Panel/Margin/VBox/StartButton.pressed.connect(_start_game)
	$CenterContainer/Panel/Margin/VBox/QuitButton.pressed.connect(func() -> void: get_tree().quit())

func _start_game() -> void:
	Global.reset_run_state()
	get_tree().change_scene_to_file("res://world/world_dungeon_random.tscn")
