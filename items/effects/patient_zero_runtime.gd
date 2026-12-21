extends ReactiveEffectInstance
class_name PatientZeroRuntime

var _player: Player
var _radius := 120.0
var _chance := 0.25
var _luck_to_full := 10.0
var _max_chance := 0.75

func configure(player: Player, radius: float, chance: float, luck_to_full: float, max_chance: float) -> void:
	_player = player
	_radius = maxf(0.0, radius)
	_chance = clampf(chance, 0.0, 1.0)
	_luck_to_full = maxf(0.0, luck_to_full)
	_max_chance = clampf(max_chance, 0.0, 1.0)

func activate() -> void:
	if not EventBus.enemy_killed.is_connected(_on_enemy_killed):
		EventBus.enemy_killed.connect(_on_enemy_killed)

func deactivate() -> void:
	if EventBus.enemy_killed.is_connected(_on_enemy_killed):
		EventBus.enemy_killed.disconnect(_on_enemy_killed)

func _on_enemy_killed(payload: Dictionary) -> void:
	if not bool(payload.get("infected", false)) or _player == null or not is_instance_valid(_player):
		return
	if not evaluate_proc(_chance, _player, _luck_to_full, _max_chance):
		return
	var source_position: Vector2 = payload.get("position", Vector2.ZERO)
	var source_room := payload.get("room") as Room
	var nearest: EnemyBase = null
	var nearest_distance := _radius
	var candidates: Array[Node] = []
	if source_room != null:
		if not source_room.active or source_room.enemies == null:
			return
		candidates = source_room.enemies.get_children()
	else:
		var root := _player.get_tree().current_scene
		if root == null:
			return
		candidates = root.find_children("*", "EnemyBase", true, false)
	for node: Node in candidates:
		if node is not EnemyBase:
			continue
		var enemy := node as EnemyBase
		if not is_instance_valid(enemy) or enemy.infected or enemy.stats == null or enemy.stats.health <= 0.0:
			continue
		var distance := enemy.global_position.distance_to(source_position)
		if distance < nearest_distance:
			nearest = enemy
			nearest_distance = distance
	if nearest != null:
		nearest.infect()
