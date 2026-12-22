extends Node2D
class_name Room

enum RoomType { GACHA, COMBAT, BOSS }

@onready var enemies: Node2D = $Enemies
@onready var doors: Array[Door] = [$Door, $Door2, $Door3, $Door4]
@onready var marker_2d: Marker2D = $Marker2D
@onready var spawn_points_root: Node2D = get_node_or_null("SpawnPoints") as Node2D

@export var combat_room := true
@export var room_type: RoomType = RoomType.COMBAT
@export var enemy_spawn_count := 0
@export var enemy_spawn_min_count := 0
@export var enemy_spawn_max_count := 0
@export var enemy_pool: Array[PackedScene] = []

var active := false
var enemy_templates: Array[Dictionary] = []
var _room_cleared_emitted := false
var _spawn_rng := RandomNumberGenerator.new()

static func find_active_room(scene_root: Node) -> Room:
	if scene_root == null or not scene_root.is_inside_tree():
		return null
	for node: Node in scene_root.get_tree().get_nodes_in_group("rooms"):
		if node != scene_root and not scene_root.is_ancestor_of(node):
			continue
		var room := node as Room
		if room != null and room.active:
			return room
	return null

func _ready() -> void:
	_spawn_rng.randomize()
	add_to_group("rooms")
	for index in doors.size():
		if doors[index] == null or doors[index].connection_role != Door.ConnectionRole.NONE:
			continue
		if index == 0:
			doors[index].connection_role = Door.ConnectionRole.FORWARD
		elif index == 2:
			doors[index].connection_role = Door.ConnectionRole.BACKWARD
	for enemy: Node in enemies.get_children():
		if enemy.scene_file_path.is_empty():
			continue
		var enemy_scene := load(enemy.scene_file_path) as PackedScene
		if enemy_scene == null:
			continue
		var enemy_position := (enemy as Node2D).position if enemy is Node2D else Vector2.ZERO
		enemy_templates.append({"scene": enemy_scene, "position": enemy_position, "name": enemy.name})

func _process(_delta: float) -> void:
	if not active:
		return
	if not combat_room:
		open_doors()
		return
	if has_enemies():
		_room_cleared_emitted = false
		close_doors()
	else:
		if active and not _room_cleared_emitted:
			_room_cleared_emitted = true
			EventBus.emit_room_cleared({"room": self, "room_name": name, "combat_room": combat_room, "room_type": room_type})
			if is_boss_room():
				var dungeon := get_parent()
				if dungeon != null and dungeon.has_method("notify_boss_room_cleared"):
					dungeon.notify_boss_room_cleared(self)
		open_doors()

func activate() -> void:
	active = true
	_room_cleared_emitted = false
	EventBus.emit_room_entered({"room": self, "room_name": name, "combat_room": combat_room, "room_type": room_type})

func deactivate() -> void:
	if active:
		EventBus.emit_room_exited({"room": self, "room_name": name, "combat_room": combat_room, "room_type": room_type})
	active = false
	close_doors()
	_clear_room_projectiles()

func is_boss_room() -> bool:
	return room_type == RoomType.BOSS

func get_room_center_position() -> Vector2:
	return marker_2d.global_position

func get_door_by_connection_role(role: Door.ConnectionRole) -> Door:
	for door: Door in doors:
		if door.connection_role == role:
			return door
	return null

func get_forward_door() -> Door:
	return get_door_by_connection_role(Door.ConnectionRole.FORWARD)

func get_backward_door() -> Door:
	return get_door_by_connection_role(Door.ConnectionRole.BACKWARD)

func get_door_in_direction(direction: Vector2i) -> Door:
	if direction == Vector2i.UP:
		return doors[0]
	if direction == Vector2i.RIGHT:
		return doors[1]
	if direction == Vector2i.DOWN:
		return doors[2]
	if direction == Vector2i.LEFT:
		return doors[3]
	return null

func has_spawn_points() -> bool:
	return not get_spawn_point_positions().is_empty()

func get_spawn_point_positions() -> Array[Vector2]:
	var positions: Array[Vector2] = []
	if spawn_points_root == null:
		return positions
	for child: Node in spawn_points_root.get_children():
		if child is Marker2D:
			positions.append((child as Marker2D).position)
	return positions

func set_enemy_pool(pool: Array[PackedScene]) -> void:
	enemy_pool = pool.duplicate()

func set_boss_scene(boss_scene: PackedScene) -> void:
	if boss_scene == null:
		return
	var spawn_position := marker_2d.position
	if not enemy_templates.is_empty():
		spawn_position = enemy_templates[0].get("position", spawn_position)
	enemy_templates = [{"scene": boss_scene, "position": spawn_position, "name": "FloorBoss"}]

func clamp_world_position_to_safe_interior(world_position: Vector2, margin: float = 22.0) -> Vector2:
	var local_position := to_local(world_position)
	var center := marker_2d.position
	var safe_half_extents := Vector2(160.0, 92.0) - Vector2.ONE * maxf(0.0, margin)
	local_position.x = clampf(local_position.x, center.x - safe_half_extents.x, center.x + safe_half_extents.x)
	local_position.y = clampf(local_position.y, center.y - safe_half_extents.y, center.y + safe_half_extents.y)
	return to_global(local_position)

func get_generation_rng() -> RandomNumberGenerator:
	var world_owner := get_parent()
	if world_owner != null and world_owner.has_method("get_generation_rng"):
		var shared_rng: RandomNumberGenerator = world_owner.get_generation_rng()
		if shared_rng is RandomNumberGenerator:
			return shared_rng
	return _spawn_rng

func open_doors() -> void:
	for door: Door in doors:
		if door.has_destination():
			door.open()
		else:
			door.close()

func close_doors() -> void:
	for door: Door in doors:
		door.close()

func has_enemies() -> bool:
	for child: Node in enemies.get_children():
		if child.is_queued_for_deletion():
			continue
		if child is EnemyBase and (child as EnemyBase)._dead:
			continue
		return true
	return false

func add_room_projectile(projectile: Node2D, world_position: Vector2) -> void:
	if projectile == null:
		return
	projectile.add_to_group("room_projectiles")
	projectile.set_meta("room_instance_id", get_instance_id())
	add_child(projectile)
	projectile.global_position = world_position

func _clear_room_projectiles() -> void:
	for projectile in get_tree().get_nodes_in_group("room_projectiles"):
		if is_instance_valid(projectile) and int(projectile.get_meta("room_instance_id", -1)) == get_instance_id():
			projectile.queue_free()

func clear_enemy_projectiles() -> void:
	for projectile in get_tree().get_nodes_in_group("room_projectiles"):
		if is_instance_valid(projectile) and int(projectile.get_meta("room_instance_id", -1)) == get_instance_id() and bool(projectile.get_meta("enemy_projectile", false)):
			projectile.queue_free()

func respawn_enemies() -> void:
	_room_cleared_emitted = false
	for enemy in enemies.get_children():
		enemy.queue_free()
	if not combat_room:
		return
	if is_boss_room() or enemy_pool.is_empty():
		_spawn_from_templates(enemy_templates)
		return
	var count := _resolve_enemy_spawn_count()
	var positions := _build_spawn_positions(count)
	for index in count:
		var scene := enemy_pool[get_generation_rng().randi_range(0, enemy_pool.size() - 1)]
		_spawn_from_templates([{"scene": scene, "position": positions[index], "name": "Enemy_%d" % index}])

func _spawn_from_templates(templates: Array[Dictionary]) -> void:
	for template: Dictionary in templates:
		var scene := template.get("scene", null) as PackedScene
		if scene == null:
			continue
		var enemy := scene.instantiate() as Node2D
		if enemy == null:
			continue
		enemy.set("health_multiplier", 1.0 + (Global.difficulty_level - 1) * 0.25)
		enemy.set("speed_multiplier", 1.0 + (Global.difficulty_level - 1) * 0.05)
		enemy.position = template.get("position", Vector2.ZERO)
		enemy.name = str(template.get("name", "Enemy"))
		enemies.add_child(enemy)

func _resolve_enemy_spawn_count() -> int:
	if enemy_spawn_min_count > 0 and enemy_spawn_max_count >= enemy_spawn_min_count:
		return get_generation_rng().randi_range(enemy_spawn_min_count, enemy_spawn_max_count)
	if enemy_spawn_count > 0:
		return enemy_spawn_count
	return maxi(1, maxi(enemy_templates.size(), get_spawn_point_positions().size()))

func _build_spawn_positions(count: int) -> Array[Vector2]:
	var positions := get_spawn_point_positions()
	for template: Dictionary in enemy_templates:
		positions.append(template.get("position", Vector2.ZERO))
	if positions.is_empty():
		var center := marker_2d.position
		positions = [center + Vector2(-56, -32), center + Vector2(56, -32), center + Vector2(-56, 32), center + Vector2(56, 32)]
	var base_positions := positions.duplicate()
	while positions.size() < count:
		positions.append(base_positions[(positions.size() - base_positions.size()) % base_positions.size()])
	return positions
