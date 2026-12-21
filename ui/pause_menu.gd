extends CanvasLayer
class_name PauseMenu

signal resume_requested
signal restart_requested
signal main_menu_requested

@onready var master_volume: HSlider = $CenterContainer/Panel/Margin/VBox/MasterVolume
@onready var title_label: Label = $CenterContainer/Panel/Margin/VBox/Title

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	$CenterContainer/Panel/Margin/VBox/ContinueButton.pressed.connect(func() -> void: resume_requested.emit())
	$CenterContainer/Panel/Margin/VBox/RestartButton.pressed.connect(func() -> void: restart_requested.emit())
	$CenterContainer/Panel/Margin/VBox/MainMenuButton.pressed.connect(func() -> void: main_menu_requested.emit())
	master_volume.value = _get_master_volume()
	master_volume.value_changed.connect(_set_master_volume)

func _get_master_volume() -> float:
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus < 0:
		return 1.0
	AudioServer.set_bus_mute(master_bus, false)
	return db_to_linear(AudioServer.get_bus_volume_db(master_bus))

func _set_master_volume(value: float) -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus < 0:
		return
	AudioServer.set_bus_mute(master_bus, value <= 0.001)
	AudioServer.set_bus_volume_db(master_bus, linear_to_db(maxf(value, 0.001)))

func set_floor_number(floor_number: int) -> void:
	title_label.text = "PAUSED · FLOOR %d" % floor_number
