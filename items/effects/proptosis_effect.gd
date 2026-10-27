extends AttackEffectData
class_name ProptosisEffect

@export var initial_size_scale: float = 2.0
@export var minimum_size_scale: float = 0.55
@export var initial_damage_multiplier: float = 2.5
@export var minimum_damage_multiplier: float = 0.35
@export var transition_distance: float = 120.0

func apply_to_attack_data(attack_data: AttackData) -> void:
	attack_data.proptosis_enabled = true
	attack_data.proptosis_initial_size_scale = maxf(0.01, initial_size_scale)
	attack_data.proptosis_minimum_size_scale = maxf(0.01, minimum_size_scale)
	attack_data.proptosis_initial_damage_multiplier = maxf(0.0, initial_damage_multiplier)
	attack_data.proptosis_minimum_damage_multiplier = maxf(0.0, minimum_damage_multiplier)
	attack_data.proptosis_transition_distance = maxf(1.0, transition_distance)
