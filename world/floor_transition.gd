extends Area2D
class_name FloorTransition

var _world_dungeon: Node = null
var _used := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func set_world_dungeon(world_dungeon: Node) -> void:
	_world_dungeon = world_dungeon

func _on_body_entered(body: Node2D) -> void:
	if _used or not body.is_in_group("player"):
		return
	if _world_dungeon == null:
		var parent_room := get_parent()
		if parent_room != null:
			var candidate := parent_room.get_parent()
			if candidate != null and candidate.has_method("advance_to_next_floor"):
				_world_dungeon = candidate
	if _world_dungeon == null or not _world_dungeon.has_method("advance_to_next_floor"):
		return
	_used = true
	var collision_shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collision_shape != null:
		collision_shape.set_deferred("disabled", true)
	var result = _world_dungeon.advance_to_next_floor()
	if result is bool and not result:
		_used = false
		if collision_shape != null:
			collision_shape.set_deferred("disabled", false)
		return
	queue_free()
