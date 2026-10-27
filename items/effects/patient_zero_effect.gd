extends ReactiveEffectData
class_name PatientZeroEffect

@export var radius: float = 120.0
@export_range(0.0, 1.0) var proc_chance: float = 0.25
@export var luck_to_full: float = 10.0
@export_range(0.0, 1.0) var max_proc_chance: float = 0.75

func create_runtime(player: Player) -> ReactiveEffectInstance:
	var runtime := PatientZeroRuntime.new()
	runtime.configure(player, radius, proc_chance, luck_to_full, max_proc_chance)
	return runtime
