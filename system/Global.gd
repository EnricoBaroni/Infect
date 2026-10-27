extends Node

var recently_moved := false
var run_state_generation := 0
const STARTING_DROPS := 8
var drops := STARTING_DROPS
var difficulty_level := 1
<<<<<<< Updated upstream
=======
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

# Reset all transient per-run state. Called by DeathScreen before scene reload.
# Inventory/items are destroyed by the scene reload itself.
func reset_run_state() -> void:
	run_state_generation += 1
	recently_moved = false
	drops = STARTING_DROPS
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
	var adjusted := int(ceil(float(max(0, base_cost)) * maxf(0.05, shop_price_multiplier)))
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
>>>>>>> Stashed changes
