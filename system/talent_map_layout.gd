extends RefCounted

const POSITIONS := {
	"power": Vector2(0, 0),
	"damage_edge": Vector2(-145, -8),
	"vitality": Vector2(0, -145),
	"mobility": Vector2(145, -8),
	"volley": Vector2(0, 145),
	"power_mastery": Vector2(-275, -75),
	"precision": Vector2(-275, 75),
	"vitality_2": Vector2(-70, -275),
	"essence_armor": Vector2(70, -275),
	"mobility_2": Vector2(275, -75),
	"scavenger": Vector2(275, 75),
	"volley_2": Vector2(-70, 275),
	"volley_damage": Vector2(70, 275),
	"power_endurance": Vector2(-420, -140),
	"precision_endurance": Vector2(-420, 145),
	"vitality_endurance": Vector2(-145, -420),
	"essence_stride": Vector2(145, -420),
	"mobility_endurance": Vector2(420, -140),
	"scavenger_endurance": Vector2(420, 145),
	"volley_endurance": Vector2(-145, 420),
	"volley_power": Vector2(145, 420),
	"bullet_velocity": Vector2(-570, -105),
	"range_memory": Vector2(-570, 145),
	"lucky_pupil": Vector2(-700, 255),
	"piercing_gaze": Vector2(-720, -150),
	"critical_eye": Vector2(-835, 340),
	"heart_reserve": Vector2(-215, -565),
	"growth_spurt": Vector2(-100, -700),
	"shopkeeper_instinct": Vector2(560, 255),
	"contagion_spread": Vector2(420, -300),
	"sticky_tear": Vector2(125, 565),
	"sacred_target": Vector2(125, 675),
	"shattershot": Vector2(-125, 565),
	"volatile_tear": Vector2(-270, 675),
	"proptosis_core": Vector2(270, 565),
	"essence_double_vision": Vector2(270, 750),
	"essence_hive_mind": Vector2(-410, 750),
	"essence_dead_eye": Vector2(-835, 455),
	"essence_angel_heart": Vector2(-100, -760),
	"essence_crown": Vector2(-450, 760)
}

const HYBRID_REQUIREMENTS := {
	"power_endurance": ["power_mastery", "volley_damage"],
	"vitality_endurance": ["vitality_2", "scavenger"],
	"mobility_endurance": ["mobility_2", "vitality_2"],
	"volley_power": ["volley_damage", "power_mastery"],
	"piercing_gaze": ["power_mastery", "volley_damage"],
	"growth_spurt": ["vitality_2", "mobility_2"],
	"critical_eye": ["lucky_pupil", "precision"],
	"shattershot": ["volley_damage", "power_mastery"],
	"volatile_tear": ["shattershot", "power_mastery"],
	"proptosis_core": ["volley_damage", "damage_edge"],
	"essence_double_vision": ["volley_2", "precision", "power_mastery"],
	"essence_hive_mind": ["shattershot", "volley_2"],
	"essence_dead_eye": ["critical_eye", "precision"],
	"essence_angel_heart": ["growth_spurt", "essence_armor"],
	"essence_crown": ["volatile_tear", "essence_double_vision"]
}

const REVEALED_BY := {
	"power_endurance": "power_mastery",
	"precision_endurance": "precision",
	"vitality_endurance": "vitality_2",
	"essence_stride": "essence_armor",
	"mobility_endurance": "mobility_2",
	"scavenger_endurance": "scavenger",
	"volley_endurance": "volley_2",
	"volley_power": "volley_damage",
	"piercing_gaze": "power_mastery",
	"growth_spurt": "vitality_2",
	"critical_eye": "lucky_pupil",
	"shattershot": "volley_damage",
	"volatile_tear": "shattershot",
	"proptosis_core": "volley_damage",
	"essence_double_vision": "volley_2",
	"essence_hive_mind": "shattershot",
	"essence_dead_eye": "critical_eye",
	"essence_angel_heart": "growth_spurt",
	"essence_crown": "volatile_tear"
}

static func position_for(talent_id: String) -> Vector2:
	return POSITIONS.get(talent_id, Vector2.ZERO)

static func requirements_for(talent_id: String, definition: Dictionary) -> Array[String]:
	var result: Array[String] = []
	if HYBRID_REQUIREMENTS.has(talent_id):
		for required_id: String in HYBRID_REQUIREMENTS[talent_id]:
			result.append(required_id)
		return result
	var parent_id := str(definition.get("parent", ""))
	if not parent_id.is_empty():
		result.append(parent_id)
	return result

static func reveal_requirements_for(talent_id: String, definition: Dictionary) -> Array[String]:
	if REVEALED_BY.has(talent_id):
		return [str(REVEALED_BY[talent_id])]
	return requirements_for(talent_id, definition)

static func all_positions() -> Array[Vector2]:
	var result: Array[Vector2] = []
	for value: Vector2 in POSITIONS.values():
		result.append(value)
	return result
