extends AttackEffectData
class_name ContagiousShotEffect

@export var extra_infection_targets: int = 1

func apply_to_attack_data(attack_data: AttackData) -> void:
	attack_data.infection_pierce_count += max(0, extra_infection_targets)
