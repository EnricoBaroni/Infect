extends Resource
class_name FloorConfiguration

@export_range(1, 4) var floor_number: int = 1
@export var room_family_id: StringName = &"family_one"
@export var gacha_room_template: PackedScene
@export var combat_room_templates: Array[PackedScene] = []
@export var boss_room_template: PackedScene
@export var boss_scene: PackedScene

func has_content(combat_room_count: int) -> bool:
	if combat_room_count <= 0 or gacha_room_template == null or boss_room_template == null or boss_scene == null or combat_room_templates.is_empty():
		return false
	for template in combat_room_templates:
		if template == null:
			return false
	return true
