extends EnemyBase

const FRICTION = 500

var custom_color := Color.LIME_GREEN
var health_multiplier := 1.0
var speed_multiplier := 1.0

@export var min_range: = 4
@export var max_range: = 80

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback = animation_tree.get("parameters/StateMachine/playback") as AnimationNodeStateMachinePlayback
@onready var ray_cast_2d: RayCast2D = $RayCast2D
@onready var navigation_agent_2d: NavigationAgent2D = $Marker2D/NavigationAgent2D
@onready var marker_2d: Marker2D = $Marker2D
@onready var attack_timer: Timer = $AttackTimer

func _ready() -> void:
	super()
	attack_timer.timeout.connect(start_attack)
	attack_timer.start()
	modulate = custom_color
	
	stats.health *= health_multiplier
	stats.max_health *= health_multiplier

	speed = stats.move_speed * randf_range(0.9, 1.1)
	speed *= speed_multiplier

func _physics_process(delta: float) -> void:
	var room = get_room()
	if room == null or not room.active:
		return
	
	var state = playback.get_current_node()
	match state:
		"IdleState": pass
		"WanderState":
			if is_player_in_range(0, 80):
				flee_player()
			else:
				wander(delta)
		"HitState":
			velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
			move_and_slide()

func start_attack() -> void:
	pass

func die() -> void:
	if _dead:
		return
	var minion_scene := load("res://enemies/pooter_enemy.tscn") as PackedScene
	if minion_scene != null:
		var room := get_room()
		var minion := minion_scene.instantiate() as EnemyBase
		if minion != null and room != null:
			minion.position = position + Vector2(10.0, 0.0)
			room.enemies.add_child(minion)
			minion.grant_spawn_invulnerability(0.45)
	super.die()

func on_infected() -> void:
	super()
	attack_timer.wait_time *= 0.5


func get_bullet_color() -> Color:
	return custom_color
