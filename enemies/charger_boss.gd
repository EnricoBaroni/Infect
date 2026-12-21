extends EnemyBase
class_name ChargerBoss

enum Phase { ROAMING, TELEGRAPHING, CHARGING, RECOVERING }

@export var health_multiplier := 1.0
@export var speed_multiplier := 1.0
@export var BULLET: PackedScene
@export var charge_speed := 340.0
@export var charge_damage := 2.0
@export var roam_duration_min := 4.0
@export var roam_duration_max := 6.5
@export var telegraph_duration := 0.75
@export var charge_duration := 0.55
@export var recovery_duration := 1.1

@onready var sprite_2d: Sprite2D = $Sprite2D

var _phase := Phase.ROAMING
var _phase_elapsed := 0.0
var _roam_duration := 6.0
var _charge_direction := Vector2.RIGHT

func _ready() -> void:
	super()
	stats.health *= health_multiplier
	stats.max_health *= health_multiplier
	speed = stats.move_speed * speed_multiplier
	if has_node("AnimationTree"):
		$AnimationTree.active = false
	if has_node("AttackTimer"):
		$AttackTimer.stop()
	var contact_hitbox := get_node_or_null("Hitbox") as Hitbox
	if contact_hitbox != null:
		contact_hitbox.damage = charge_damage
		contact_hitbox.source_faction = "enemy"
	_enter_phase(Phase.ROAMING)

func _physics_process(delta: float) -> void:
	sprite_2d.frame = int(Time.get_ticks_msec() / 120) % 8
	var room := get_room()
	if room == null or not room.active or _dead:
		return
	var player := get_player()
	if player == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	_phase_elapsed += delta
	match _phase:
		Phase.ROAMING:
			_roam_until_charge(delta, room)
		Phase.TELEGRAPHING:
			velocity = Vector2.ZERO
			move_and_slide()
			if _phase_elapsed >= telegraph_duration:
				_charge_direction = global_position.direction_to(player.global_position)
				if _charge_direction == Vector2.ZERO:
					_charge_direction = Vector2.RIGHT
				_enter_phase(Phase.CHARGING)
		Phase.CHARGING:
			velocity = _charge_direction * maxf(1.0, charge_speed)
			move_and_slide()
			var previous_position := global_position
			global_position = room.clamp_world_position_to_safe_interior(global_position)
			if get_slide_collision_count() > 0 or not global_position.is_equal_approx(previous_position) or _phase_elapsed >= charge_duration:
				_enter_phase(Phase.RECOVERING)
		Phase.RECOVERING:
			velocity = Vector2.ZERO
			move_and_slide()
			if _phase_elapsed >= recovery_duration:
				_enter_phase(Phase.ROAMING)

func _roam_until_charge(delta: float, room: Room) -> void:
	sprite_2d.modulate = Color.WHITE
	wander(delta)
	move_and_slide()
	global_position = room.clamp_world_position_to_safe_interior(global_position)
	if get_slide_collision_count() > 0:
		move_direction = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()
	if _phase_elapsed >= _roam_duration:
		velocity = Vector2.ZERO
		_enter_phase(Phase.TELEGRAPHING)

func _enter_phase(next_phase: Phase) -> void:
	_phase = next_phase
	_phase_elapsed = 0.0
	match _phase:
		Phase.ROAMING:
			sprite_2d.modulate = Color.WHITE
			_roam_duration = randf_range(maxf(0.1, roam_duration_min), maxf(roam_duration_min, roam_duration_max))
		Phase.TELEGRAPHING:
			sprite_2d.modulate = Color(1.0, 0.28, 0.12, 1.0)
		Phase.CHARGING:
			sprite_2d.modulate = Color(1.0, 0.72, 0.18, 1.0)
		Phase.RECOVERING:
			sprite_2d.modulate = Color(0.55, 0.8, 1.0, 1.0)

func get_phase_name() -> StringName:
	return [&"roaming", &"telegraphing", &"charging", &"recovering"][_phase]

