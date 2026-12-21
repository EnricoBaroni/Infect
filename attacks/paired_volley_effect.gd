extends AttackEffectData
class_name PairedVolleyEffect

@export_range(0.0, 30.0) var pair_angle_degrees: float = 4.0

func apply_to_attack_data(attack_data: AttackData) -> void:
	if attack_data == null:
		return
	var pair_offset := maxf(0.0, pair_angle_degrees)
	if not attack_data.appended_shot_offsets.has(pair_offset):
		attack_data.appended_shot_offsets.append(pair_offset)
