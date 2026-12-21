extends EnemyBase
class_name ArtilleryBoss

@export var health_multiplier := 1.0
@export var speed_multiplier := 1.0
@export var BULLET: PackedScene
@export var projectile_damage := 1.25
@export var projectile_speed := 175.0
@export var attack_interval := 2.25
@export var telegraph_duration := 0.48
@export var preferred_distance := 116.0

@onready var sprite_2d: Sprite2D = $Sprite2D

var _attack_cooldown := 0.8
var _telegraph_remaining := 0.0
var _is_telegraphing := false
var _next_pattern_is_spread := false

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
	sprite_2d.frame = int(Time.get_ticks_msec() / 150) % 8
	var room := get_room()
	if room == null or not room.active or _dead:
		return
	var player := get_player()
	if player == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	_reposition(player, room)
	if _is_telegraphing:
		_telegraph_remaining -= delta
		sprite_2d.modulate = Color(1.0, 0.7, 0.16, 1.0)
		if _telegraph_remaining <= 0.0:
			_is_telegraphing = false
			sprite_2d.modulate = Color.WHITE
			_fire_attack_pattern(player)
	else:
		_attack_cooldown -= delta
		if _attack_cooldown <= 0.0:
			_is_telegraphing = true
			_telegraph_remaining = maxf(0.05, telegraph_duration)
			_attack_cooldown = maxf(0.5, attack_interval)

func _reposition(player: Player, room: Room) -> void:
	var offset := player.global_position - global_position
	var distance := offset.length()
	var direction := offset.normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.UP
	if distance < preferred_distance - 18.0:
		velocity = -direction * maxf(1.0, speed)
	elif distance > preferred_distance + 38.0:
		velocity = direction * maxf(1.0, speed) * 0.35
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	global_position = room.clamp_world_position_to_safe_interior(global_position)

func get_pattern_directions(base_direction: Vector2, spread_pattern: bool) -> Array[Vector2]:
	var base := base_direction.normalized()
	if base == Vector2.ZERO:
		base = Vector2.RIGHT
	var fan_angle := 16.0 if spread_pattern else 4.0
	return [base.rotated(deg_to_rad(-fan_angle)), base, base.rotated(deg_to_rad(fan_angle))]

func _fire_attack_pattern(player: Player) -> void:
	var base_direction := global_position.direction_to(player.global_position)
	var directions := get_pattern_directions(base_direction, _next_pattern_is_spread)
	for direction in directions:
		spawn_enemy_bullet(direction, get_bullet_scene(), get_bullet_color(), projectile_damage, projectile_speed)
	_next_pattern_is_spread = not _next_pattern_is_spread

func die() -> void:
	if _dead:
		return
	var room := get_room()
	if room != null:
		room.clear_enemy_projectiles()
	super.die()

func get_bullet_scene() -> PackedScene:
	return BULLET

func get_bullet_color() -> Color:
	return Color(0.95, 0.38, 0.34, 1.0)

