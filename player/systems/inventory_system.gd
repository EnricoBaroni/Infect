extends Node
class_name InventorySystem

signal passive_item_added(item: ItemData)
signal passive_item_removed(item: ItemData)

var passive_items: Array[ItemData] = []
var active_item: ItemData
var trinkets: Array[ItemData] = []

@onready var stat_evaluation: StatEvaluationSystem = get_node_or_null("../StatEvaluationSystem") as StatEvaluationSystem

func add_passive_item(item: ItemData) -> void:
	if item == null:
		return
	passive_items.append(item)
	passive_item_added.emit(item)
	if stat_evaluation != null:
		stat_evaluation.recalculate()

func remove_passive_item(item: ItemData) -> void:
	if item == null or not passive_items.has(item):
		return
	passive_items.erase(item)
	passive_item_removed.emit(item)
	if stat_evaluation != null:
		stat_evaluation.recalculate()

func has_passive_item(item: ItemData) -> bool:
	return item != null and passive_items.has(item)

func get_last_passive_item() -> ItemData:
	return passive_items.back() if not passive_items.is_empty() else null
