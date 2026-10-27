extends ReactiveEffectData
class_name LabCouponEffect

func create_runtime(_player: Player) -> ReactiveEffectInstance:
	return LabCouponRuntime.new()
