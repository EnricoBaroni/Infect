extends Node
class_name Pauser

@onready var pause_audio_stream_player_2d: AudioStreamPlayer2D = $PauseAudioStreamPlayer2D
@onready var unpause_audio_stream_player_2d: AudioStreamPlayer2D = $UnpauseAudioStreamPlayer2D
@onready var pause_menu: PauseMenu = $PauseMenu

func _ready() -> void:
	pause_menu.resume_requested.connect(_resume_game)
	pause_menu.restart_requested.connect(_restart_run)
	pause_menu.main_menu_requested.connect(_return_to_main_menu)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		if Global.is_dead:
			return
		if pause_menu.visible:
			_resume_game()
		else:
			pause_audio_stream_player_2d.play()
			pause_menu.set_floor_number(Global.floor_number)
			pause_menu.show()
			get_tree().paused = true

func _resume_game() -> void:
	pause_menu.hide()
	get_tree().paused = false
	unpause_audio_stream_player_2d.play()

func _restart_run() -> void:
	get_tree().paused = false
	Global.reset_run_state()
	get_tree().reload_current_scene()

func _return_to_main_menu() -> void:
	get_tree().paused = false
	Global.reset_run_state()
	get_tree().change_scene_to_file("res://ui/main_menu.tscn")
