extends ReactiveEffectData
class_name LordOfThePitEffect

func create_runtime(player: Player) -> ReactiveEffectInstance:
	var runtime := LordOfThePitRuntime.new()
	runtime.configure(player)
	return runtime
