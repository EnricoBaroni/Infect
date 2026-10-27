extends ReactiveEffectInstance
class_name LabCouponRuntime

var _run_generation := -1

func activate() -> void:
	_run_generation = Global.run_state_generation
	Global.adjust_lab_coupon_sources(1)

func deactivate() -> void:
	if _run_generation != Global.run_state_generation:
		return
	Global.adjust_lab_coupon_sources(-1)
