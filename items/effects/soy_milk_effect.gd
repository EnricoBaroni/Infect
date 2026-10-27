extends EffectData
class_name SoyMilkEffect

@export_range(0.01, 1.0) var fire_rate_multiplier: float = 0.2
@export_range(0.01, 1.0) var damage_multiplier: float = 0.2

func apply_to_stats(stats: Stats) -> void:
	stats.fire_rate = maxf(0.01, stats.fire_rate * fire_rate_multiplier)
	stats.damage = maxf(0.01, stats.damage * damage_multiplier)
