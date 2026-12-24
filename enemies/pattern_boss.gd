extends EnemyBase
class_name PatternBoss

enum Pattern { MONSTRO, DINGLE, DUKE, GURDY, PIN, LOKI, GEMINI, FISTULA, WIDOW, HAUNT, GURGLINGS, WORMWOOD, RAINMAKER, BLOAT, CHUB, VIS }

@export var pattern: Pattern = Pattern.MONSTRO
@export var health_scale := 1.0
@export var speed_scale := 1.0
@export var tint := Color("#d95d62")
@export var projectile_damage := 1.25
@export var projectile_speed := 155.0
@export var minion_scene: PackedScene = preload("res://enemies/nerd_enemy.tscn")
@export_range(0, 4) var max_minions := 3

var _clock := 0.0
var _attack_clock := 1.0
var _phase := 0
var _phase_clock := 0.0
var _minions: Array[EnemyBase] = []

func _ready() -> void:
	super()
	stats.health *= health_scale
	stats.max_health *= health_scale
	speed = stats.move_speed * speed_scale
	modulate = tint
	if has_node("AnimationTree"):
		$AnimationTree.active = false
	if has_node("AttackTimer"):
		$AttackTimer.stop()
	_attack_clock = randf_range(0.65, 1.25)

func _physics_process(delta: float) -> void:
	var room := get_room()
	var player := get_player()
	if room == null or not room.active or player == null or _dead:
		return
	_clock += delta
	_attack_clock -= delta
	_phase_clock -= delta
	var aim := global_position.direction_to(player.global_position)
	if aim == Vector2.ZERO:
		aim = Vector2.RIGHT
	match pattern:
		Pattern.MONSTRO:
			velocity = aim * speed * 0.48
			move_and_slide()
			if _attack_clock <= 0.0:
				_fire_fan(aim, 7 if _phase % 2 == 0 else 3, 42.0 if _phase % 2 == 0 else 12.0)
				_phase += 1
				_attack_clock = 2.25
		Pattern.DINGLE:
			if _phase == 0:
				velocity = Vector2.ZERO
				if _phase_clock <= 0.0:
					_phase = 1
					_phase_clock = 0.6
					modulate = Color(1.0, 0.4, 0.22)
			else:
				velocity = aim * speed * 4.0
				if _phase_clock <= 0.0 or get_slide_collision_count() > 0:
					_phase = 0
					_phase_clock = 1.6
					modulate = tint
			move_and_slide()
			if _attack_clock <= 0.0:
				_fire_ring(8, 0.0)
				_attack_clock = 3.2
		Pattern.DUKE:
			velocity = -aim * speed * 0.35
			move_and_slide()
			_prune_minions()
			if _attack_clock <= 0.0 and _minions.size() < max_minions:
				var child := minion_scene.instantiate() as EnemyBase
				if child != null:
					child.position = position + Vector2.RIGHT.rotated(randf() * TAU) * 22.0
					room.enemies.add_child(child)
					child.grant_spawn_invulnerability(0.65)
					_minions.append(child)
				_attack_clock = 2.8
			if _phase_clock <= 0.0:
				_fire_ring(6, randf() * TAU)
				_phase_clock = 2.0
		Pattern.GURDY:
			velocity = velocity.move_toward(Vector2.ZERO, speed * 4.0 * delta)
			if _attack_clock <= 0.0:
				if _phase % 2 == 0:
					_fire_fan(aim, 5, 28.0)
				else:
					_fire_ring(10, randf() * TAU)
				_phase += 1
				_attack_clock = 1.9
		Pattern.PIN:
			if _phase_clock <= 0.0:
				_phase = 1 - _phase
				_phase_clock = 0.85 if _phase == 1 else 1.55
				modulate.a = 0.12 if _phase == 1 else 1.0
				if _phase == 0:
					global_position = room.clamp_world_position_to_safe_interior(player.global_position + Vector2.RIGHT.rotated(randf() * TAU) * 88.0)
			velocity = Vector2.ZERO if _phase == 1 else aim * speed * 0.8
			if _phase == 0 and _attack_clock <= 0.0:
				_fire_fan(aim, 4, 24.0)
				_attack_clock = 2.2
		Pattern.LOKI:
			var side := aim.rotated(PI * 0.5) * sin(_clock * 2.1)
			velocity = (aim * 0.55 + side * 0.55) * speed
			move_and_slide()
			if _attack_clock <= 0.0:
				_fire_ring(4, _clock * 0.7)
				_fire_fan(aim, 3, 8.0)
				_attack_clock = 2.0
		Pattern.GEMINI:
			var orbit := Vector2.RIGHT.rotated(_clock * 1.7) * 58.0
			var desired := player.global_position + orbit
			velocity = global_position.direction_to(desired) * speed * 1.15
			move_and_slide()
			if _attack_clock <= 0.0:
				_fire_fan(aim, 3, 18.0)
				_attack_clock = 1.6
		Pattern.FISTULA:
			velocity = aim * speed * 0.8
			move_and_slide()
			if _attack_clock <= 0.0:
				_fire_ring(6, randf() * TAU)
				_attack_clock = 2.1
		Pattern.WIDOW:
			velocity = -aim * speed * 0.35
			move_and_slide()
			_prune_minions()
			if _attack_clock <= 0.0:
				if _minions.size() < 4:
					var child := minion_scene.instantiate() as EnemyBase
					if child != null:
						child.position = position + Vector2.RIGHT.rotated(randf() * TAU) * 30.0
						room.enemies.add_child(child)
						child.grant_spawn_invulnerability(0.65)
						_minions.append(child)
				_fire_fan(aim, 3, 18.0)
				_attack_clock = 2.5
		Pattern.HAUNT:
			if _phase_clock <= 0.0:
				_phase = 1 - _phase
				_phase_clock = 0.85 if _phase == 1 else 1.65
				modulate.a = 0.12 if _phase == 1 else 1.0
				if _phase == 0:
					global_position = room.clamp_world_position_to_safe_interior(player.global_position + Vector2.RIGHT.rotated(randf() * TAU) * 92.0)
			velocity = Vector2.ZERO if _phase == 1 else aim * speed * 0.55
			if _phase == 0 and _attack_clock <= 0.0:
				_fire_fan(aim, 5, 28.0)
				_attack_clock = 2.0
		Pattern.GURGLINGS:
			if _phase == 0:
				velocity = aim * speed * 0.35
				if _phase_clock <= 0.0:
					_phase = 1
					_phase_clock = 0.58
					modulate = Color(1.0, 0.45, 0.3)
			else:
				velocity = aim * speed * 3.6
				if _phase_clock <= 0.0 or get_slide_collision_count() > 0:
					_phase = 0
					_phase_clock = 1.1
					modulate = tint
			move_and_slide()
			if _attack_clock <= 0.0:
				_fire_fan(aim, 4, 20.0)
				_attack_clock = 2.4
		Pattern.WORMWOOD:
			if _phase_clock <= 0.0:
				_phase = 1 - _phase
				_phase_clock = 0.9 if _phase == 1 else 1.6
				modulate.a = 0.12 if _phase == 1 else 1.0
				if _phase == 0:
					global_position = room.clamp_world_position_to_safe_interior(player.global_position + Vector2.RIGHT.rotated(randf() * TAU) * 78.0)
			velocity = Vector2.ZERO if _phase == 1 else aim * speed * 0.7
			if _phase == 0 and _attack_clock <= 0.0:
				_fire_ring(8, randf() * TAU)
				_attack_clock = 2.6
		Pattern.RAINMAKER:
			var orbit := Vector2.RIGHT.rotated(_clock * 1.1) * 76.0
			velocity = global_position.direction_to(player.global_position + orbit) * speed * 0.85
			move_and_slide()
			if _attack_clock <= 0.0:
				_fire_fan(aim.rotated(0.12), 7, 34.0)
				_attack_clock = 2.3
		Pattern.BLOAT:
			velocity = aim * speed * 0.28
			move_and_slide()
			if _attack_clock <= 0.0:
				_fire_ring(4, PI * 0.25)
				_fire_fan(aim, 3, 12.0)
				_attack_clock = 2.5
		Pattern.CHUB:
			if _phase == 0:
				velocity = aim * speed * 0.4
				if _phase_clock <= 0.0:
					_phase = 1
					_phase_clock = 0.45
					modulate = Color(1.0, 0.48, 0.2)
			else:
				velocity = aim * speed * 3.8
				if _phase_clock <= 0.0 or get_slide_collision_count() > 0:
					_phase = 0
					_phase_clock = 1.35
					modulate = tint
			move_and_slide()
			if _attack_clock <= 0.0:
				_fire_fan(aim, 3, 15.0)
				_attack_clock = 2.1
		Pattern.VIS:
			velocity = Vector2.ZERO
			if _attack_clock <= 0.0:
				_fire_fan(aim, 8, 48.0)
				_attack_clock = 2.7
	global_position = room.clamp_world_position_to_safe_interior(global_position)

func can_take_damage() -> bool:
	return (pattern != Pattern.PIN and pattern != Pattern.HAUNT and pattern != Pattern.WORMWOOD) or _phase == 0

func die() -> void:
	if _dead:
		return
	if pattern == Pattern.FISTULA and get_room() != null:
		for index in 3:
			var child := minion_scene.instantiate() as EnemyBase
			if child == null:
				continue
			child.position = position + Vector2.RIGHT.rotated(TAU * float(index) / 3.0) * 18.0
			get_room().enemies.add_child(child)
			child.grant_spawn_invulnerability(0.55)
	if pattern == Pattern.DUKE:
		for child in _minions:
			if is_instance_valid(child):
				child.queue_free()
	if pattern == Pattern.WIDOW:
		for child in _minions:
			if is_instance_valid(child):
				child.queue_free()
	_minions.clear()
	super.die()

func _fire_fan(direction: Vector2, count: int, spread: float) -> void:
	var center := direction.normalized()
	if center == Vector2.ZERO:
		center = Vector2.RIGHT
	for index in count:
		var angle := deg_to_rad(spread) * (float(index) - float(count - 1) * 0.5)
		spawn_enemy_bullet(center.rotated(angle), get_bullet_scene(), tint, projectile_damage, projectile_speed)

func _fire_ring(count: int, rotation_offset: float) -> void:
	for index in count:
		var direction := Vector2.RIGHT.rotated(rotation_offset + TAU * float(index) / float(count))
		spawn_enemy_bullet(direction, get_bullet_scene(), tint, projectile_damage, projectile_speed)

func _prune_minions() -> void:
	for index in range(_minions.size() - 1, -1, -1):
		if not is_instance_valid(_minions[index]) or _minions[index].is_queued_for_deletion():
			_minions.remove_at(index)

func get_bullet_color() -> Color:
	return tint
