extends Resource
class_name FloorConfiguration

@export_range(1, 4) var floor_number: int = 1
@export var room_family_id: StringName = &"family_one"
@export var gacha_room_template: PackedScene
@export var combat_room_templates: Array[PackedScene] = []
@export var boss_room_template: PackedScene
@export var boss_scene: PackedScene
@export var enemy_pool: Array[PackedScene] = []
@export var boss_pool: Array[PackedScene] = []
@export var enemy_pool_paths: PackedStringArray = []
@export var boss_pool_paths: PackedStringArray = []

func get_enemy_pool() -> Array[PackedScene]:
	if not enemy_pool.is_empty():
		return enemy_pool.duplicate()
	var result: Array[PackedScene] = []
	for scene_path: String in enemy_pool_paths:
		var scene := load(scene_path) as PackedScene
		if scene != null:
			result.append(scene)
	return result

func get_boss_pool() -> Array[PackedScene]:
	if not boss_pool.is_empty():
		return boss_pool.duplicate()
	var result: Array[PackedScene] = []
	for scene_path: String in boss_pool_paths:
		var scene := load(scene_path) as PackedScene
		if scene != null:
			result.append(scene)
	if not result.is_empty():
		return result
	return [boss_scene] if boss_scene != null else []

func has_content(combat_room_count: int) -> bool:
	if combat_room_count <= 0 or gacha_room_template == null or boss_room_template == null or get_boss_pool().is_empty() or combat_room_templates.is_empty():
		return false
	for template in combat_room_templates:
		if template == null:
			return false
	return true
