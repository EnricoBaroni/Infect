extends EnemyBase
class_name SummonerBoss

@export var health_multiplier := 1.0
@export var speed_multiplier := 1.0
@export var BULLET: PackedScene
@export var minion_scene: PackedScene = preload("res://enemies/pooter_enemy.tscn")
@export_range(0, 3) var max_simultaneous_minions := 3
@export var preferred_distance := 92.0
@export var projectile_interval := 2.0
@export var projectile_telegraph := 0.38
@export var summon_interval := 4.5
@export var projectile_damage := 1.0
@export var projectile_speed := 145.0

@onready var sprite_2d: Sprite2D = $Sprite2D

var _minions: Array[EnemyBase] = []
var _shot_cooldown := 1.0
var _summon_cooldown := 2.0
var _telegraph_remaining := 0.0
var _is_telegraphing := false

func _ready() -> void:
	super()
	stats.health *= health_multiplier
	stats.max_health *= health_multiplier
	speed = stats.move_speed * speed_multiplier
	if has_node("AnimationTree"):
		$AnimationTree.active = false
	if has_node("AttackTimer"):
		$AttackTimer.stop()

func _physics_process(delta: float) -> void:
	var room := get_room()
	if room == null or not room.active or _dead:
		return
	var player := get_player()
	if player == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	_maintain_distance(player, room)
	_prune_minions()
	_summon_cooldown -= delta
	if _summon_cooldown <= 0.0:
		_try_summon_minion()
		_summon_cooldown = maxf(0.5, summon_interval)

	if _is_telegraphing:
		_telegraph_remaining -= delta
		sprite_2d.modulate = Color(1.0, 0.68, 0.18, 1.0)
		if _telegraph_remaining <= 0.0:
			_is_telegraphing = false
			sprite_2d.modulate = Color.WHITE
			spawn_enemy_bullet(global_position.direction_to(player.global_position), get_bullet_scene(), get_bullet_color(), projectile_damage, projectile_speed)
	else:
		_shot_cooldown -= delta
		if _shot_cooldown <= 0.0:
			_is_telegraphing = true
			_telegraph_remaining = maxf(0.05, projectile_telegraph)
			_shot_cooldown = maxf(0.5, projectile_interval)

func _maintain_distance(player: Player, room: Room) -> void:
	var offset := player.global_position - global_position
	var distance := offset.length()
	var direction := offset.normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.UP
	if distance < preferred_distance - 14.0:
		velocity = -direction * maxf(1.0, speed)
	elif distance > preferred_distance + 34.0:
		velocity = direction * maxf(1.0, speed) * 0.45
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	global_position = room.clamp_world_position_to_safe_interior(global_position)

func _try_summon_minion() -> bool:
	if _dead or minion_scene == null or max_simultaneous_minions <= 0:
		return false
	_prune_minions()
	if _minions.size() >= mini(3, max_simultaneous_minions):
		return false
	var room := get_room()
	if room == null or not room.active:
		return false

	var candidates := room.get_spawn_point_positions()
	if candidates.is_empty():
		candidates.append(room.marker_2d.position)
	var probe := CircleShape2D.new()
	probe.radius = 12.0
	var start_index := randi_range(0, candidates.size() - 1)
	for candidate_index in candidates.size():
		var local_position: Vector2 = candidates[(start_index + candidate_index) % candidates.size()]
		var world_position := room.to_global(local_position)
		if not room.clamp_world_position_to_safe_interior(world_position, 18.0).is_equal_approx(world_position):
			continue
		var query := PhysicsShapeQueryParameters2D.new()
		query.shape = probe
		query.transform = Transform2D(0.0, world_position)
		query.collision_mask = 71
		query.collide_with_areas = false
		query.collide_with_bodies = true
		if not room.get_world_2d().direct_space_state.intersect_shape(query, 8).is_empty():
			continue
		var minion := minion_scene.instantiate() as EnemyBase
		if minion == null:
			return false
		minion.position = local_position
		minion.name = "Summoned_%d" % _minions.size()
		room.enemies.add_child(minion)
		_minions.append(minion)
		return true
	return false

func _prune_minions() -> void:
	for index in range(_minions.size() - 1, -1, -1):
		var minion := _minions[index]
		if not is_instance_valid(minion) or minion.is_queued_for_deletion():
			_minions.remove_at(index)

func die() -> void:
	if _dead:
		return
	var room := get_room()
	if room != null:
		room.clear_enemy_projectiles()
	for minion in _minions:
		if is_instance_valid(minion) and not minion.is_queued_for_deletion():
			minion.queue_free()
	_minions.clear()
	super.die()

func get_bullet_scene() -> PackedScene:
	return BULLET

func get_bullet_color() -> Color:
	return Color(1.0, 0.56, 0.18, 1.0)

