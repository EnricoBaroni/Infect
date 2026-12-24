extends EnemyBase

class_name SplitterEnemy

@export var health_multiplier := 1.0
@export var speed_multiplier := 1.0
@export var minion_scene: PackedScene = preload("res://enemies/nerd_enemy.tscn")
@export_range(0, 3) var split_count := 2

func _ready() -> void:
	super()
	stats.health *= health_multiplier
	stats.max_health *= health_multiplier
	speed = stats.move_speed * speed_multiplier
	modulate = Color("#d979cf")

func _physics_process(delta: float) -> void:
	var room := get_room()
	var player := get_player()
	if room == null or not room.active or player == null or _dead:
		return
	var direction := global_position.direction_to(player.global_position)
	velocity = direction * speed
	move_and_slide()
	global_position = room.clamp_world_position_to_safe_interior(global_position)

func die() -> void:
	if _dead:
		return
	var room := get_room()
	if room != null and minion_scene != null:
		for index in split_count:
			var child := minion_scene.instantiate() as EnemyBase
			if child == null:
				continue
			var angle := TAU * float(index) / maxf(1.0, float(split_count))
			child.position = position + Vector2.RIGHT.rotated(angle) * 12.0
			room.enemies.add_child(child)
			child.grant_spawn_invulnerability(0.5)
	super.die()
