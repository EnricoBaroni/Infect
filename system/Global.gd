extends Node

const TALENT_MAP_LAYOUT := preload("res://system/talent_map_layout.gd")

var recently_moved := false
var run_state_generation := 0
const STARTING_DROPS := 8
var drops := STARTING_DROPS
var difficulty_level := 1
var floor_number := 1
var is_dead := false

var reveal_map_level := 0
var reveal_room_types_level := 0
var reveal_secret_walls_level := 0
var reveal_secret_rooms_level := 0
var reveal_treasure_rooms_level := 0
var reveal_boss_rooms_level := 0

var shop_price_multiplier := 1.0
var shop_flat_discount := 0
var shop_infinite_restock_sources := 0
var lab_coupon_sources := 0
var lab_coupon_uses_remaining := 0
var shop_prices: Array[int] = [3, 5, 8]
var shop_offer_ids: Array[String] = ["", "", ""]
var start_with_mutant_spider := false

const SAVE_PATH := "user://infect_progression.cfg"
const TALENT_DEFINITIONS: Array[Dictionary] = [
	{"id": "power", "name": "Mutagenic force", "short": "DMG", "description": "+1 damage", "cost": 6, "max_level": 1, "stat": "damage", "amount": 1.0, "parent": "", "column": 0.5, "depth": 0},
	{"id": "damage_edge", "name": "Heavy impact", "short": "+DMG", "description": "+1 damage", "cost": 10, "max_level": 1, "stat": "damage", "amount": 1.0, "parent": "power", "column": 0.125, "depth": 1},
	{"id": "vitality", "name": "Vitality", "short": "HP", "description": "+1 maximum health", "cost": 11, "max_level": 1, "stat": "max_health", "amount": 1.0, "parent": "power", "column": 0.375, "depth": 1},
	{"id": "mobility", "name": "Rapid metabolism", "short": "SPD", "description": "+10% movement speed", "cost": 9, "max_level": 1, "stat": "move_speed_multiplier", "amount": 0.1, "parent": "power", "column": 0.625, "depth": 1},
	{"id": "volley", "name": "Split volley", "short": "SHOT", "description": "+1 projectile", "cost": 20, "max_level": 1, "stat": "extra_projectile", "amount": 1.0, "parent": "power", "column": 0.875, "depth": 1},
	{"id": "power_mastery", "name": "Overpressure", "caption": "Damage", "short": "+DMG", "description": "+0.5 damage per level", "cost": 18, "max_level": 3, "stat": "damage", "amount": 0.5, "parent": "damage_edge", "column": 0.0625, "depth": 2},
	{"id": "precision", "name": "Precision", "caption": "Fire rate", "short": "RATE", "description": "+10% firing rate per level", "cost": 15, "max_level": 2, "stat": "fire_rate_multiplier", "amount": 0.1, "parent": "damage_edge", "column": 0.1875, "depth": 2},
	{"id": "vitality_2", "name": "Dense tissue", "caption": "Health", "short": "+HP", "description": "+1 maximum health per level", "cost": 18, "max_level": 2, "stat": "max_health", "amount": 1.0, "parent": "vitality", "column": 0.3125, "depth": 2},
	{"id": "essence_armor", "name": "Essence armor", "caption": "Essence", "short": "ESS", "description": "Boss Essence: +1 maximum health", "cost": 1, "max_level": 1, "stat": "max_health", "amount": 1.0, "essence": true, "parent": "vitality", "column": 0.4375, "depth": 2},
	{"id": "mobility_2", "name": "Flow state", "caption": "Speed", "short": "+SPD", "description": "+10% movement speed per level", "cost": 15, "max_level": 2, "stat": "move_speed_multiplier", "amount": 0.1, "parent": "mobility", "column": 0.5625, "depth": 2},
	{"id": "scavenger", "name": "Scavenger", "caption": "Coins", "short": "+COIN", "description": "+1 coin from every enemy pickup per level", "cost": 15, "max_level": 3, "stat": "coin_bonus", "amount": 1.0, "parent": "mobility", "column": 0.6875, "depth": 2},
	{"id": "volley_2", "name": "Twin mutation", "caption": "Shots", "short": "+SHOT", "description": "+1 projectile", "cost": 32, "max_level": 1, "stat": "extra_projectile", "amount": 1.0, "parent": "volley", "column": 0.8125, "depth": 2},
	{"id": "volley_damage", "name": "Loaded tears", "caption": "Damage", "short": "+DMG", "description": "+0.5 damage per level", "cost": 20, "max_level": 2, "stat": "damage", "amount": 0.5, "parent": "volley", "column": 0.9375, "depth": 2},
	{"id": "power_endurance", "name": "Bloodline", "short": "+DMG", "description": "+0.5 damage per level", "cost": 24, "max_level": 2, "stat": "damage", "amount": 0.5, "parent": "power_mastery", "column": 0.0625, "depth": 3},
	{"id": "precision_endurance", "name": "Deadeye", "short": "RATE", "description": "+10% firing rate per level", "cost": 20, "max_level": 2, "stat": "fire_rate_multiplier", "amount": 0.1, "parent": "precision", "column": 0.1875, "depth": 3},
	{"id": "vitality_endurance", "name": "Thick blood", "short": "+HP", "description": "+1 maximum health per level", "cost": 24, "max_level": 2, "stat": "max_health", "amount": 1.0, "parent": "vitality_2", "column": 0.3125, "depth": 3},
	{"id": "essence_stride", "name": "Essence stride", "short": "ESS", "description": "Boss Essence: +10% movement speed", "cost": 1, "max_level": 1, "stat": "move_speed_multiplier", "amount": 0.1, "essence": true, "parent": "essence_armor", "column": 0.4375, "depth": 3},
	{"id": "mobility_endurance", "name": "Momentum", "short": "+SPD", "description": "+10% movement speed per level", "cost": 21, "max_level": 2, "stat": "move_speed_multiplier", "amount": 0.1, "parent": "mobility_2", "column": 0.5625, "depth": 3},
	{"id": "scavenger_endurance", "name": "Deep pockets", "short": "+COIN", "description": "+1 coin from every enemy pickup per level", "cost": 20, "max_level": 3, "stat": "coin_bonus", "amount": 1.0, "parent": "scavenger", "column": 0.6875, "depth": 3},
	{"id": "volley_endurance", "name": "Third mutation", "short": "+SHOT", "description": "+1 projectile", "cost": 50, "max_level": 1, "stat": "extra_projectile", "amount": 1.0, "parent": "volley_2", "column": 0.8125, "depth": 3},
	{"id": "volley_power", "name": "Overcharged tears", "short": "+DMG", "description": "+0.5 damage per level", "cost": 24, "max_level": 2, "stat": "damage", "amount": 0.5, "parent": "volley_damage", "column": 0.9375, "depth": 3},
	{"id": "bullet_velocity", "name": "Hot propellant", "short": "+SHOT SPD", "description": "+20 projectile speed", "cost": 18, "max_level": 2, "stat": "bullet_speed", "amount": 20.0, "parent": "power_mastery", "column": 0.0, "depth": 4},
	{"id": "range_memory", "name": "Long sight", "short": "+RANGE", "description": "+20 attack range", "cost": 15, "max_level": 2, "stat": "range", "amount": 20.0, "parent": "precision", "column": 0.0, "depth": 4},
	{"id": "lucky_pupil", "name": "Lucky pupil", "short": "+LUCK", "description": "+1 luck", "cost": 20, "max_level": 2, "stat": "luck", "amount": 1.0, "parent": "range_memory", "column": 0.0, "depth": 5},
	{"id": "piercing_gaze", "name": "Piercing gaze", "short": "PIERCE", "description": "Projectiles pass through +1 enemy", "cost": 28, "max_level": 1, "stat": "attack_pierce", "amount": 1.0, "parent": "power_mastery", "column": 0.0, "depth": 5},
	{"id": "critical_eye", "name": "Critical eye", "short": "CRIT", "description": "+10% chance to deal 1.7x damage", "cost": 30, "max_level": 2, "stat": "attack_crit_chance", "amount": 0.1, "parent": "lucky_pupil", "column": 0.0, "depth": 6},
	{"id": "heart_reserve", "name": "Heart reserve", "short": "+HP", "description": "+1 maximum health", "cost": 20, "max_level": 2, "stat": "max_health", "amount": 1.0, "parent": "vitality_2", "column": 0.0, "depth": 4},
	{"id": "growth_spurt", "name": "Growth spurt", "short": "HP + SPD", "description": "+1 maximum health and +5% movement speed", "cost": 32, "max_level": 1, "stats": {"max_health": 1.0, "move_speed_multiplier": 0.05}, "parent": "vitality_2", "column": 0.0, "depth": 5},
	{"id": "shopkeeper_instinct", "name": "Shopkeeper instinct", "short": "SALE", "description": "Shop prices -10% per level", "cost": 25, "max_level": 3, "stat": "shop_discount", "amount": 0.1, "parent": "scavenger", "column": 0.0, "depth": 4},
	{"id": "contagion_spread", "name": "Contagion strain", "short": "+INFECT", "description": "+5% infection chance per level", "cost": 22, "max_level": 3, "stat": "attack_infection_chance", "amount": 0.05, "parent": "mobility", "column": 0.0, "depth": 4},
	{"id": "sticky_tear", "name": "Sticky tears", "short": "BOUNCE", "description": "Projectiles bounce once off a wall", "cost": 24, "max_level": 1, "stat": "attack_bounce", "amount": 1.0, "parent": "volley_damage", "column": 0.0, "depth": 4},
	{"id": "sacred_target", "name": "Guided mutation", "short": "HOMING", "description": "Projectiles curve toward nearby enemies", "cost": 28, "max_level": 1, "stat": "attack_homing_strength", "amount": 2.5, "parent": "volley_2", "column": 0.0, "depth": 4},
	{"id": "shattershot", "name": "Shattershot", "short": "SHARDS", "description": "Hits break into 2 weaker fragments", "cost": 32, "max_level": 1, "stat": "attack_fracture", "amount": 2.0, "parent": "volley_damage", "column": 0.0, "depth": 5},
	{"id": "volatile_tear", "name": "Volatile tears", "short": "BLAST", "description": "Projectiles burst in a small damaging blast", "cost": 38, "max_level": 1, "stat": "attack_explosion_radius", "amount": 22.0, "parent": "shattershot", "column": 0.0, "depth": 6},
	{"id": "proptosis_core", "name": "Heavy first tear", "short": "PROPTOSIS", "description": "Tears start larger and stronger, then fade with distance", "cost": 36, "max_level": 1, "stat": "attack_proptosis", "amount": 1.0, "parent": "volley_damage", "column": 0.0, "depth": 5},
	{"id": "essence_double_vision", "name": "Double vision", "short": "8 ESS · 2X", "description": "Adds a partner projectile to every shot path", "cost": 8, "max_level": 1, "stat": "attack_double_shot", "amount": 1.0, "essence": true, "parent": "volley_2", "column": 0.0, "depth": 6},
	{"id": "essence_hive_mind", "name": "Hive mind", "short": "5 ESS · +2", "description": "Each projectile creates two shards on hit", "cost": 5, "max_level": 1, "stat": "attack_fracture", "amount": 2.0, "essence": true, "parent": "shattershot", "column": 0.0, "depth": 7},
	{"id": "essence_dead_eye", "name": "Dead eye", "short": "4 ESS · CRIT", "description": "+25% critical chance", "cost": 4, "max_level": 1, "stat": "attack_crit_chance", "amount": 0.25, "essence": true, "parent": "critical_eye", "column": 0.0, "depth": 7},
	{"id": "essence_angel_heart", "name": "Angel heart", "short": "8 ESS · HP", "description": "+2 maximum health and +10% firing rate", "cost": 8, "max_level": 1, "stats": {"max_health": 2.0, "fire_rate_multiplier": 0.1}, "essence": true, "parent": "growth_spurt", "column": 0.0, "depth": 6},
	{"id": "essence_crown", "name": "Crown of spores", "short": "6 ESS · +DMG", "description": "+1 damage and +1 projectile", "cost": 6, "max_level": 1, "stats": {"damage": 1.0, "extra_projectile": 1.0}, "essence": true, "parent": "volatile_tear", "column": 0.0, "depth": 7}
]

var boss_essences := 0
var purchased_talents: Dictionary = {}
var unlocked_content: Dictionary = {"advanced_items": false}
var achievements: Dictionary = {}
var ascension_count := 0
var ascension_points := 0
var ascension_upgrades: Dictionary = {"damage": 0}
var run_stats: Dictionary = {}
var lifetime_stats: Dictionary = {"highest_floor": 1, "enemies_defeated": 0, "bosses_defeated": 0, "coins_collected": 0}
var _loaded_save := false
var _ascended_this_run := false

func _ready() -> void:
	_load_progression()
	_reset_run_statistics()
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.drop_collected.connect(_on_drop_collected)
	EventBus.shop_purchase.connect(_on_shop_purchase)
	EventBus.boss_killed.connect(_on_boss_killed)

# Reset all transient per-run state. Called by DeathScreen before scene reload.
# Inventory/items are destroyed by the scene reload itself.
func reset_run_state() -> void:
	run_state_generation += 1
	recently_moved = false
	drops = STARTING_DROPS if not _loaded_save else drops
	difficulty_level = 1
	floor_number = 1
	is_dead = false
	reveal_map_level = 0
	reveal_room_types_level = 0
	reveal_secret_walls_level = 0
	reveal_secret_rooms_level = 0
	reveal_treasure_rooms_level = 0
	reveal_boss_rooms_level = 0
	shop_price_multiplier = 1.0
	shop_flat_discount = 0
	shop_infinite_restock_sources = 0
	lab_coupon_sources = 0
	lab_coupon_uses_remaining = 0
	shop_prices = [3, 5, 8]
	shop_offer_ids = ["", "", ""]
	EventBus.emit_shop_restocked({"floor_reset": true, "floor_number": floor_number})
	start_with_mutant_spider = false
	_reset_run_statistics()
	_ascended_this_run = false
	_save_progression()

func ensure_shop_offer(category: int, allowed_ids: Array[String]) -> String:
	if category < 0 or category >= shop_offer_ids.size() or allowed_ids.is_empty():
		return ""
	if not allowed_ids.has(shop_offer_ids[category]):
		shop_offer_ids[category] = allowed_ids[randi_range(0, allowed_ids.size() - 1)]
	return shop_offer_ids[category]

func restock_shop_offer(category: int, allowed_ids: Array[String]) -> String:
	if category < 0 or category >= shop_offer_ids.size() or allowed_ids.is_empty():
		return ""
	var choices := allowed_ids.duplicate()
	if choices.size() > 1:
		choices.erase(shop_offer_ids[category])
	shop_offer_ids[category] = choices[randi_range(0, choices.size() - 1)]
	return shop_offer_ids[category]

func reset_shop_for_new_floor() -> void:
	shop_prices = [3, 5, 8]
	shop_offer_ids = ["", "", ""]
	lab_coupon_uses_remaining = lab_coupon_sources
	EventBus.emit_shop_restocked({"floor_reset": true, "floor_number": floor_number})

func adjust_lab_coupon_sources(delta: int) -> void:
	lab_coupon_sources = max(0, lab_coupon_sources + delta)
	if delta > 0:
		lab_coupon_uses_remaining += delta
	else:
		lab_coupon_uses_remaining = min(lab_coupon_uses_remaining, lab_coupon_sources)

func get_effective_shop_cost(base_cost: int) -> int:
	var permanent_discount := clampf(float(get_permanent_stat_bonuses().get("shop_discount", 0.0)), 0.0, 0.6)
	var adjusted := int(ceil(float(max(0, base_cost)) * maxf(0.05, shop_price_multiplier) * (1.0 - permanent_discount)))
	adjusted = max(0, adjusted - max(0, shop_flat_discount))
	return adjusted

func adjust_shop_price_multiplier(multiplier: float, apply: bool) -> void:
	var safe_multiplier := maxf(0.05, multiplier)
	if apply:
		shop_price_multiplier *= safe_multiplier
	else:
		shop_price_multiplier /= safe_multiplier
	shop_price_multiplier = clampf(shop_price_multiplier, 0.05, 10.0)

func adjust_shop_flat_discount(amount: int, apply: bool) -> void:
	if apply:
		shop_flat_discount = max(0, shop_flat_discount + max(0, amount))
	else:
		shop_flat_discount = max(0, shop_flat_discount - max(0, amount))

func adjust_shop_infinite_restock_sources(delta: int) -> void:
	shop_infinite_restock_sources = max(0, shop_infinite_restock_sources + delta)

func has_shop_infinite_restock() -> bool:
	return shop_infinite_restock_sources > 0

func adjust_map_intel(
	map_delta: int,
	room_types_delta: int,
	secret_walls_delta: int,
	secret_rooms_delta: int,
	treasure_delta: int,
	boss_delta: int
) -> void:
	reveal_map_level = max(0, reveal_map_level + map_delta)
	reveal_room_types_level = max(0, reveal_room_types_level + room_types_delta)
	reveal_secret_walls_level = max(0, reveal_secret_walls_level + secret_walls_delta)
	reveal_secret_rooms_level = max(0, reveal_secret_rooms_level + secret_rooms_delta)
	reveal_treasure_rooms_level = max(0, reveal_treasure_rooms_level + treasure_delta)
	reveal_boss_rooms_level = max(0, reveal_boss_rooms_level + boss_delta)

func _reset_run_statistics() -> void:
	run_stats = {
		"highest_floor": 1,
		"enemies_defeated": 0,
		"bosses_defeated": 0,
		"coins_collected": 0,
		"coins_spent": 0,
		"boss_essences_gained": 0
	}

func _load_progression() -> void:
	drops = STARTING_DROPS
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		_loaded_save = true
		_save_progression()
		return
	_loaded_save = true
	drops = maxi(0, int(config.get_value("wallet", "coins", STARTING_DROPS)))
	boss_essences = maxi(0, int(config.get_value("wallet", "boss_essences", 0)))
	purchased_talents = _dictionary_or_empty(config.get_value("talents", "purchased", {}))
	ascension_count = maxi(0, int(config.get_value("ascension", "count", 0)))
	ascension_points = maxi(0, int(config.get_value("ascension", "points", 0)))
	ascension_upgrades = _dictionary_or_empty(config.get_value("ascension", "upgrades", {"damage": 0}))
	achievements = _dictionary_or_empty(config.get_value("unlocks", "achievements", {}))
	unlocked_content = _dictionary_or_empty(config.get_value("unlocks", "content", {"advanced_items": false}))
	lifetime_stats = _dictionary_or_empty(config.get_value("history", "stats", lifetime_stats))
	if not unlocked_content.has("advanced_items"):
		unlocked_content["advanced_items"] = false

func _save_progression() -> void:
	DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir())
	var config := ConfigFile.new()
	config.set_value("wallet", "coins", maxi(0, drops))
	config.set_value("wallet", "boss_essences", maxi(0, boss_essences))
	config.set_value("talents", "purchased", purchased_talents)
	config.set_value("ascension", "count", ascension_count)
	config.set_value("ascension", "points", ascension_points)
	config.set_value("ascension", "upgrades", ascension_upgrades)
	config.set_value("unlocks", "achievements", achievements)
	config.set_value("unlocks", "content", unlocked_content)
	config.set_value("history", "stats", lifetime_stats)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Could not save Infect progression: %s" % error_string(error))

func _dictionary_or_empty(value: Variant) -> Dictionary:
	return value.duplicate(true) if value is Dictionary else {}

func get_talent_definitions() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for definition in TALENT_DEFINITIONS:
		result.append(definition.duplicate(true))
	return result

func get_talent_level(talent_id: String) -> int:
	var level := maxi(0, int(purchased_talents.get(talent_id, 0)))
	for definition in TALENT_DEFINITIONS:
		if str(definition["id"]) == talent_id:
			return mini(level, int(definition["max_level"]))
	return 0

func get_talent_definition(talent_id: String) -> Dictionary:
	for definition: Dictionary in TALENT_DEFINITIONS:
		if str(definition["id"]) == talent_id:
			return definition.duplicate(true)
	return {}

func get_talent_requirements(talent_id: String) -> Array[String]:
	var definition := get_talent_definition(talent_id)
	if definition.is_empty():
		return []
	return TALENT_MAP_LAYOUT.requirements_for(talent_id, definition)

func is_talent_revealed(talent_id: String) -> bool:
	var definition := get_talent_definition(talent_id)
	if definition.is_empty():
		return false
	for required_id: String in TALENT_MAP_LAYOUT.reveal_requirements_for(talent_id, definition):
		if get_talent_level(required_id) <= 0:
			return false
	return true

func get_talent_cost(talent_id: String) -> int:
	for definition in TALENT_DEFINITIONS:
		if str(definition["id"]) != talent_id:
			continue
		var level := get_talent_level(talent_id)
		return int(definition["cost"]) * (level + 1)
	return -1

func can_purchase_talent(talent_id: String) -> bool:
	for definition in TALENT_DEFINITIONS:
		if str(definition["id"]) != talent_id:
			continue
		if not is_talent_revealed(talent_id):
			return false
		for required_id: String in TALENT_MAP_LAYOUT.requirements_for(talent_id, definition):
			if get_talent_level(required_id) <= 0:
				return false
		if bool(definition.get("essence", false)) and not bool(unlocked_content.get("advanced_items", false)):
			return false
		var level := get_talent_level(talent_id)
		if level >= int(definition["max_level"]):
			return false
		if bool(definition.get("essence", false)):
			return boss_essences >= get_talent_cost(talent_id)
		return drops >= get_talent_cost(talent_id)
	return false

func purchase_talent(talent_id: String) -> bool:
	if not can_purchase_talent(talent_id):
		return false
	var cost := get_talent_cost(talent_id)
	var uses_essence := false
	for definition in TALENT_DEFINITIONS:
		if str(definition["id"]) == talent_id:
			uses_essence = bool(definition.get("essence", false))
	if uses_essence:
		boss_essences -= cost
	else:
		drops -= cost
		lifetime_stats["coins_spent"] = int(lifetime_stats.get("coins_spent", 0)) + cost
	purchased_talents[talent_id] = get_talent_level(talent_id) + 1
	_save_progression()
	return true

func get_permanent_stat_bonuses() -> Dictionary:
	var result := {
		"damage": 0.0, "max_health": 0.0, "move_speed_multiplier": 0.0,
		"extra_projectile": 0.0, "fire_rate_multiplier": 0.0, "coin_bonus": 0.0,
		"bullet_speed": 0.0, "range": 0.0, "luck": 0.0, "shop_discount": 0.0,
		"attack_infection_chance": 0.0, "attack_bounce": 0.0, "attack_pierce": 0.0,
		"attack_homing_strength": 0.0, "attack_fracture": 0.0, "attack_crit_chance": 0.0,
		"attack_explosion_radius": 0.0, "attack_proptosis": 0.0, "attack_double_shot": 0.0
	}
	for definition in TALENT_DEFINITIONS:
		var level := get_talent_level(str(definition["id"]))
		var stat_key := str(definition.get("stat", ""))
		if result.has(stat_key):
			result[stat_key] = float(result[stat_key]) + float(definition.get("amount", 0.0)) * level
		var compound_stats: Dictionary = definition.get("stats", {})
		for compound_key: String in compound_stats:
			if result.has(compound_key):
				result[compound_key] = float(result[compound_key]) + float(compound_stats[compound_key]) * level
	result["damage"] = float(result["damage"]) + float(ascension_upgrades.get("damage", 0)) * 0.1
	return result

func can_ascend() -> bool:
	return not _ascended_this_run and int(run_stats.get("highest_floor", 1)) >= 4 and int(run_stats.get("bosses_defeated", 0)) > 0

func ascend() -> bool:
	if not can_ascend():
		return false
	var reward := maxi(1, floori(float(run_stats.get("highest_floor", 1)) / 4.0))
	ascension_points += reward
	ascension_count += 1
	purchased_talents.clear()
	_ascended_this_run = true
	_save_progression()
	return true

func purchase_ascension_damage() -> bool:
	if ascension_points < 1:
		return false
	ascension_points -= 1
	ascension_upgrades["damage"] = int(ascension_upgrades.get("damage", 0)) + 1
	_save_progression()
	return true

func _on_enemy_killed(_payload: Dictionary) -> void:
	run_stats["enemies_defeated"] = int(run_stats.get("enemies_defeated", 0)) + 1
	lifetime_stats["enemies_defeated"] = int(lifetime_stats.get("enemies_defeated", 0)) + 1
	_check_achievements()
	_save_progression()

func _on_drop_collected(payload: Dictionary) -> void:
	var value := maxi(0, int(payload.get("value", payload.get("money_value", 0))))
	run_stats["coins_collected"] = int(run_stats.get("coins_collected", 0)) + value
	lifetime_stats["coins_collected"] = int(lifetime_stats.get("coins_collected", 0)) + value
	_save_progression()
	_check_achievements()

func _on_shop_purchase(payload: Dictionary) -> void:
	var cost := maxi(0, int(payload.get("cost", 0)))
	run_stats["coins_spent"] = int(run_stats.get("coins_spent", 0)) + cost
	lifetime_stats["coins_spent"] = int(lifetime_stats.get("coins_spent", 0)) + cost
	_save_progression()

func _on_boss_killed(_payload: Dictionary) -> void:
	run_stats["bosses_defeated"] = int(run_stats.get("bosses_defeated", 0)) + 1
	run_stats["boss_essences_gained"] = int(run_stats.get("boss_essences_gained", 0)) + 1
	lifetime_stats["bosses_defeated"] = int(lifetime_stats.get("bosses_defeated", 0)) + 1
	boss_essences += 1
	unlocked_content["advanced_items"] = true
	_save_progression()
	_check_achievements()

func record_floor_reached(floor_depth: int) -> void:
	run_stats["highest_floor"] = maxi(int(run_stats.get("highest_floor", 1)), floor_depth)
	lifetime_stats["highest_floor"] = maxi(int(lifetime_stats.get("highest_floor", 1)), floor_depth)
	_save_progression()
	_check_achievements()

func _check_achievements() -> void:
	var candidates := {
		"first_boss": int(lifetime_stats.get("bosses_defeated", 0)) >= 1,
		"slayer": int(lifetime_stats.get("enemies_defeated", 0)) >= 100,
		"treasure": int(lifetime_stats.get("coins_collected", 0)) >= 100,
		"deep_run": int(lifetime_stats.get("highest_floor", 1)) >= 4
	}
	var changed := false
	for achievement_id in candidates:
		if bool(candidates[achievement_id]) and not bool(achievements.get(achievement_id, false)):
			achievements[achievement_id] = true
			changed = true
	if changed:
		_save_progression()
