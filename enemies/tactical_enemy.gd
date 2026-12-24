extends EnemyBase
class_name TacticalEnemy

enum Pattern { POUNCER, SPITTER, STRAFER, LEAPER, BURROWER, NESTER, BOMBER, RETALIATOR, SWARMER, SHIELDER, MIMIC, HEALER, TELEPORTER, GHOST, FLANKER, VOLLEYER, BOUNCER, LEECH, MINE_LAYER, EXPLODER, CASTER, BERSERKER }

@export var pattern: Pattern = Pattern.POUNCER
@export var health_scale := 1.0
@export var speed_scale := 1.0
@export var bullet_damage := 1.0
@export var bullet_speed := 145.0
@export var minion_scene: PackedScene = preload("res://enemies/pooter_enemy.tscn")
@export var tint := Color("#d979cf")

var _clock := 0.0
var _attack_clock := 1.0
var _phase := 0
var _phase_clock := 0.0
var _dash_direction := Vector2.RIGHT
var _minions: Array[EnemyBase] = []

func _ready() -> void:
	super()
	stats.health *= health_scale
	stats.max_health *= health_scale
	speed = stats.move_speed * speed_scale
	_attack_clock = randf_range(0.7, 1.5)
	modulate = tint
	if has_node("AnimationTree"):
		$AnimationTree.active = false
	if has_node("AttackTimer"):
		$AttackTimer.stop()

func _physics_process(delta: float) -> void:
	var room := get_room()
	var player := get_player()
	if room == null or not room.active or player == null or _dead:
		return
	_clock += delta
	_attack_clock -= delta
	_phase_clock -= delta
	var to_player := global_position.direction_to(player.global_position)
	if to_player == Vector2.ZERO:
		to_player = Vector2.RIGHT
	match pattern:
		Pattern.POUNCER:
			if _phase == 0:
				velocity = velocity.move_toward(Vector2.ZERO, speed * 7.0 * delta)
				if _phase_clock <= 0.0:
					_phase = 1
					_phase_clock = 0.38
					modulate = Color(1.0, 0.45, 0.25)
			elif _phase == 1:
				velocity = Vector2.ZERO
				if _phase_clock <= 0.0:
					_dash_direction = to_player
					_phase = 2
					_phase_clock = 0.62
			else:
				velocity = _dash_direction * speed * 4.0
				if _phase_clock <= 0.0:
					_phase = 0
					_phase_clock = 1.55
					modulate = tint
			move_and_slide()
		Pattern.SPITTER:
			var distance := global_position.distance_to(player.global_position)
			velocity = (-to_player if distance < 95.0 else to_player * 0.35 if distance > 155.0 else Vector2.ZERO) * speed
			move_and_slide()
			if _attack_clock <= 0.0:
				_fire_fan(to_player, 3, 12.0)
				_attack_clock = 1.8
		Pattern.STRAFER:
			var side := to_player.rotated(PI * 0.5) * (1.0 if sin(_clock * 1.4) > 0.0 else -1.0)
			velocity = (side + to_player * 0.15) * speed * 1.25
			move_and_slide()
			if _attack_clock <= 0.0:
				_fire_fan(to_player, 2, 5.0)
				_attack_clock = 2.1
		Pattern.LEAPER:
			if _phase == 0 and _phase_clock <= 0.0:
				_phase = 1
				_phase_clock = 0.48
				_dash_direction = to_player
				modulate = Color(1.0, 0.8, 0.28)
			elif _phase == 1:
				velocity = _dash_direction * speed * 3.2
				if _phase_clock <= 0.0:
					_phase = 0
					_phase_clock = 1.65
					modulate = tint
			else:
				velocity = to_player * speed * 0.45
			move_and_slide()
		Pattern.BURROWER:
			if _phase_clock <= 0.0:
				_phase = 1 - _phase
				_phase_clock = 1.0 if _phase == 1 else 1.8
				modulate.a = 0.18 if _phase == 1 else 1.0
			if _phase == 1:
				velocity = Vector2.ZERO
			else:
				velocity = to_player * speed * (2.1 if _phase_clock > 1.2 else 0.55)
			move_and_slide()
		Pattern.NESTER:
			velocity = -to_player * speed * 0.35
			move_and_slide()
			_prune_minions()
			if _attack_clock <= 0.0 and _minions.size() < 2:
				var child := minion_scene.instantiate() as EnemyBase
				if child != null:
					child.position = position + Vector2(randf_range(-18, 18), randf_range(-18, 18))
					get_room().enemies.add_child(child)
					child.grant_spawn_invulnerability(0.5)
					_minions.append(child)
				_attack_clock = 3.4
		Pattern.BOMBER:
			velocity = to_player * speed * 0.55
			move_and_slide()
			if _attack_clock <= 0.0:
				_fire_fan(to_player.rotated(0.18), 5, 22.0)
				_attack_clock = 2.6
		Pattern.RETALIATOR:
			velocity = to_player * speed * 0.7
			move_and_slide()
		Pattern.SWARMER:
			var wobble := Vector2.RIGHT.rotated(_clock * 5.0) * 0.45
			velocity = (to_player + wobble).normalized() * speed * 1.8
			move_and_slide()
		Pattern.SHIELDER:
			var side := to_player.rotated(PI * 0.5) * signf(sin(_clock * 0.9))
			velocity = (to_player * 0.25 + side * 0.8) * speed
			move_and_slide()
		Pattern.MIMIC:
			velocity = Vector2.ZERO
			if _phase == 0 and global_position.distance_to(player.global_position) < 150.0:
				_phase = 1
				_phase_clock = 0.42
				modulate = Color(1.0, 0.34, 0.24)
			elif _phase == 1 and _phase_clock <= 0.0:
				_dash_direction = to_player
				_phase = 2
				_phase_clock = 0.58
			elif _phase == 2:
				velocity = _dash_direction * speed * 3.1
				if _phase_clock <= 0.0:
					_phase = 0
					modulate = tint
			move_and_slide()
		Pattern.HEALER:
			velocity = -to_player * speed * 0.42
			move_and_slide()
			if _attack_clock <= 0.0:
				var patient: EnemyBase
				for ally_node: Node in room.enemies.get_children():
					var ally := ally_node as EnemyBase
					if ally == null or ally == self or ally._dead or ally.stats == null or ally.stats.health >= ally.stats.max_health:
						continue
					if patient == null or ally.stats.health / ally.stats.max_health < patient.stats.health / patient.stats.max_health:
						patient = ally
				if patient != null:
					patient.stats.health = minf(patient.stats.max_health, patient.stats.health + 1.0)
					patient.modulate = Color(0.55, 1.0, 0.62)
				else:
					_fire_fan(to_player, 3, 10.0)
				_attack_clock = 3.0
		Pattern.TELEPORTER:
			velocity = to_player * speed * 0.3
			move_and_slide()
			if _attack_clock <= 0.0:
				global_position = room.clamp_world_position_to_safe_interior(player.global_position + Vector2.RIGHT.rotated(randf() * TAU) * randf_range(92.0, 132.0))
				_fire_fan(global_position.direction_to(player.global_position), 3, 16.0)
				_attack_clock = 2.8
		Pattern.GHOST:
			if _phase_clock <= 0.0:
				_phase = 1 - _phase
				_phase_clock = 1.1 if _phase == 1 else 1.5
				modulate.a = 0.12 if _phase == 1 else 1.0
			if _phase == 1:
				velocity = Vector2.ZERO
			else:
				velocity = to_player * speed * 0.85
				if _attack_clock <= 0.0:
					_fire_fan(to_player, 4, 25.0)
					_attack_clock = 2.4
			move_and_slide()
		Pattern.FLANKER:
			var orbit := Vector2.RIGHT.rotated(_clock * 1.8) * 90.0
			var flank_point := player.global_position + orbit
			velocity = global_position.direction_to(flank_point) * speed * 1.5
			move_and_slide()
			if _attack_clock <= 0.0:
				velocity = to_player * speed * 2.8
				_attack_clock = 2.0
		Pattern.VOLLEYER:
			velocity = -to_player * speed * 0.5
			move_and_slide()
			if _attack_clock <= 0.0:
				for shot in 3:
					_fire_fan(to_player.rotated(deg_to_rad(float(shot - 1) * 4.0)), 1, 0.0)
				_attack_clock = 2.5
		Pattern.BOUNCER:
			if velocity.length_squared() < 1.0:
				velocity = Vector2.RIGHT.rotated(randf() * TAU) * speed * 2.0
			move_and_slide()
			if get_slide_collision_count() > 0:
				velocity = velocity.bounce(get_slide_collision(0).get_normal()).normalized() * speed * 2.0
			if _attack_clock <= 0.0:
				_fire_fan(to_player, 2, 8.0)
				_attack_clock = 2.6
		Pattern.LEECH:
			var range := global_position.distance_to(player.global_position)
			velocity = (-to_player if range < 54.0 else to_player * 0.8) * speed
			move_and_slide()
			if _attack_clock <= 0.0:
				_fire_fan(to_player, 3, 18.0)
				_attack_clock = 2.2
		Pattern.MINE_LAYER:
			velocity = -to_player * speed * 0.28
			move_and_slide()
			if _attack_clock <= 0.0:
				_fire_fan(to_player, 1, 0.0)
				_attack_clock = 3.0
		Pattern.EXPLODER:
			var distance := global_position.distance_to(player.global_position)
			velocity = to_player * speed * (0.25 if distance < 68.0 else 0.95)
			move_and_slide()
			if distance < 68.0 and _attack_clock <= 0.0:
				modulate = Color(1.0, 0.25, 0.12)
				_fire_ring(8, randf() * TAU)
				_attack_clock = 3.2
			elif _attack_clock > 2.8:
				modulate = tint
		Pattern.CASTER:
			velocity = (-to_player if global_position.distance_to(player.global_position) < 108.0 else Vector2.ZERO) * speed
			move_and_slide()
			if _attack_clock <= 0.0:
				if int(_clock) % 2 == 0:
					_fire_fan(to_player, 6, 32.0)
				else:
					_fire_fan(to_player, 3, 6.0)
				_attack_clock = 2.4
		Pattern.BERSERKER:
			var health_ratio := stats.health / maxf(1.0, stats.max_health)
			velocity = to_player * speed * (0.8 + (1.0 - health_ratio) * 1.65)
			move_and_slide()
			if _attack_clock <= 0.0:
				_fire_fan(to_player, 4, 24.0)
				_attack_clock = 2.7
	if is_instance_valid(room):
		global_position = room.clamp_world_position_to_safe_interior(global_position)

func can_take_damage() -> bool:
	return (pattern != Pattern.BURROWER and pattern != Pattern.GHOST) or _phase == 0

func on_hit(other_hitbox: Hitbox) -> void:
	if pattern == Pattern.SHIELDER and other_hitbox.source_faction == "player":
		var player := get_player()
		var incoming := global_position.direction_to(other_hitbox.global_position)
		var facing := global_position.direction_to(player.global_position) if player != null else Vector2.ZERO
		if incoming.dot(facing) > 0.4:
			var original_damage := other_hitbox.damage
			other_hitbox.damage *= 0.35
			super(other_hitbox)
			other_hitbox.damage = original_damage
			return
	super(other_hitbox)
	if pattern == Pattern.RETALIATOR and other_hitbox.source_faction == "player":
		_fire_fan(global_position.direction_to(other_hitbox.global_position), 5, 20.0)

func _fire_fan(direction: Vector2, count: int, spread_degrees: float) -> void:
	if count <= 0:
		return
	var center := direction.normalized()
	if center == Vector2.ZERO:
		center = Vector2.RIGHT
	for index in count:
		var offset := deg_to_rad(spread_degrees) * (float(index) - float(count - 1) * 0.5)
		spawn_enemy_bullet(center.rotated(offset), get_bullet_scene(), tint, bullet_damage, bullet_speed)

func _fire_ring(count: int, rotation_offset: float) -> void:
	for index in count:
		var direction := Vector2.RIGHT.rotated(rotation_offset + TAU * float(index) / float(count))
		spawn_enemy_bullet(direction, get_bullet_scene(), tint, bullet_damage, bullet_speed)

func _prune_minions() -> void:
	for index in range(_minions.size() - 1, -1, -1):
		if not is_instance_valid(_minions[index]) or _minions[index].is_queued_for_deletion():
			_minions.remove_at(index)

func get_bullet_color() -> Color:
	return tint
