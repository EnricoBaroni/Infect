extends Node2D

@onready var enemies = $Enemies
@onready var doors := [
	$Door,
	$Door2,
	$Door3,
	$Door4
]

var active := false
var enemy_templates := []
@export var combat_room := true

<<<<<<< Updated upstream
func _ready():
	for enemy in enemies.get_children():
=======
static func find_active_room(scene_root: Node) -> Room:
	if scene_root == null:
		return null
	for node in scene_root.find_children("*", "", true, false):
		if node is Room and (node as Room).active:
			return node as Room
	return null

func _ready() -> void:
	_spawn_rng.randomize()
	add_to_group("rooms")
	for enemy: Node in enemies.get_children():
		if enemy.scene_file_path == "":
			continue
		var enemy_scene := load(enemy.scene_file_path) as PackedScene
		if enemy_scene == null:
			continue
		var enemy_position: Vector2 = Vector2.ZERO
		if enemy is Node2D:
			enemy_position = (enemy as Node2D).position
		var enemy_name: String = enemy.name
>>>>>>> Stashed changes
		enemy_templates.append({
			"scene": load(enemy.scene_file_path),
			"position": enemy.position,
			"name": enemy.name
		})

func _process(_delta):
	if not combat_room:
		open_doors()
		return
	if has_enemies():
		close_doors()
	else:
		open_doors()

func activate():
	active = true

func deactivate():
	active = false
	_clear_room_projectiles()

func add_room_projectile(projectile: Node2D, world_position: Vector2) -> void:
	if projectile == null:
		return
	projectile.add_to_group("room_projectiles")
	projectile.set_meta("room_instance_id", get_instance_id())
	add_child(projectile)
	projectile.global_position = world_position

func _clear_room_projectiles() -> void:
	for projectile in get_tree().get_nodes_in_group("room_projectiles"):
		if projectile != null and is_instance_valid(projectile) and int(projectile.get_meta("room_instance_id", -1)) == get_instance_id():
			projectile.queue_free()

func clear_enemy_projectiles() -> void:
	for projectile in get_tree().get_nodes_in_group("room_projectiles"):
		if projectile == null or not is_instance_valid(projectile):
			continue
		if int(projectile.get_meta("room_instance_id", -1)) != get_instance_id():
			continue
		if bool(projectile.get_meta("enemy_projectile", false)):
			projectile.queue_free()

func open_doors():
	for door in doors:
<<<<<<< Updated upstream
=======
		if door.connection_role == role:
			return door
	return null

func get_forward_door() -> Door:
	return get_door_by_connection_role(Door.ConnectionRole.FORWARD)

func get_backward_door() -> Door:
	return get_door_by_connection_role(Door.ConnectionRole.BACKWARD)

func has_spawn_points() -> bool:
	return not get_spawn_point_positions().is_empty()

func get_spawn_point_positions() -> Array[Vector2]:
	var positions: Array[Vector2] = []
	for child in spawn_points_root.get_children():
		if child is Marker2D:
			positions.append((child as Node2D).position)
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
>>>>>>> Stashed changes
		if door.has_destination():
			door.open()
		else:
			door.close()

func close_doors():
	for door in doors:
		door.close()

func has_enemies() -> bool:
	return enemies.get_child_count() > 0

func respawn_enemies():
	for enemy in enemies.get_children():
		enemy.queue_free()
		
	for template in enemy_templates:
		var enemy = template["scene"].instantiate()
		
		var health_multiplier = 1.0 + (Global.difficulty_level - 1) * 0.25
		var speed_multiplier = 1.0 + (Global.difficulty_level - 1) * 0.05

		enemy.health_multiplier = health_multiplier
		enemy.speed_multiplier = speed_multiplier
		
		enemy.position = template["position"]
		enemy.name = template["name"]
		
		enemies.add_child(enemy)
