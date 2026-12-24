class_name Player extends CharacterBody2D

const SPEED = 100
const INVULNERABILITY_DURATION := 0.8
const ROOM_TRANSITION_INVULNERABILITY_DURATION := 0.5
const EFFECT_RUNTIME_SYSTEM_SCRIPT = preload("res://player/systems/effect_runtime_system.gd")
const ATTACK_EVALUATION_SYSTEM_SCRIPT = preload("res://player/systems/attack_evaluation_system.gd")
const PROJECTILE_SYSTEM_SCRIPT = preload("res://player/systems/projectile_system.gd")
const WEAPON_SYSTEM_SCRIPT = preload("res://player/systems/weapon_system.gd")
@export var BULLET: PackedScene
@export var stats: Stats

var input_vector: = Vector2.ZERO
var attack_vector: = Vector2.ZERO
var infection_mode := false
var _invulnerable_until_msec := 0
var _death_started := false

@onready var body_animation_tree: AnimationTree = $Body/BodyAnimationTree
@onready var head_animation_tree: AnimationTree = $Head/HeadAnimationTree
@onready var fire_rate: Timer = $FireRate
@onready var shoot_marker: Marker2D = $ShootMarker
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var blink_animation_player: AnimationPlayer = $BlinkAnimationPlayer
@onready var hurt_audio_stream_player: AudioStreamPlayer2D = $HurtAudioStreamPlayer
@onready var inventory: InventorySystem = get_node_or_null("InventorySystem") as InventorySystem
@onready var stat_evaluation: StatEvaluationSystem = get_node_or_null("StatEvaluationSystem") as StatEvaluationSystem
@onready var weapon_system: WeaponSystem = get_node_or_null("WeaponSystem")
@onready var shadow_sprite: Sprite2D = $ShadowSprite2D


@onready var body_playback = body_animation_tree.get("parameters/StateMachine/playback") as AnimationNodeStateMachinePlayback
@onready var head_playback = head_animation_tree.get("parameters/StateMachine/playback") as AnimationNodeStateMachinePlayback

var _lord_of_the_pit_sources := 0
var _lord_original_collision_mask := 0
var _lord_original_shadow_modulate := Color.WHITE
var _lord_original_shadow_scale := Vector2.ONE
var _lord_aura: Node2D

func _ready() -> void:
	_ensure_stat_evaluation_system()
	_ensure_inventory_system()
	_ensure_effect_runtime_system()
	_ensure_attack_evaluation_system()
	_ensure_projectile_system()
	_ensure_weapon_system()
	stat_evaluation.inventory = inventory
	_apply_permanent_progression()
	if stat_evaluation.current_stats != null:
		stats = stat_evaluation.current_stats
	stat_evaluation.recalculate()
	hurtbox.hurt.connect(take_hit.call_deferred)
	stats.no_health.connect(die)

func _apply_permanent_progression() -> void:
	if stat_evaluation == null or stat_evaluation.base_stats == null or has_meta("permanent_progression_applied"):
		return
	var bonuses := Global.get_permanent_stat_bonuses()
	stat_evaluation.base_stats.damage += float(bonuses.get("damage", 0.0))
	stat_evaluation.base_stats.max_health += float(bonuses.get("max_health", 0.0))
	stat_evaluation.base_stats.health = stat_evaluation.base_stats.max_health
	if stat_evaluation.current_stats != null:
		stat_evaluation.current_stats.health = stat_evaluation.base_stats.max_health
	stat_evaluation.base_stats.move_speed *= 1.0 + float(bonuses.get("move_speed_multiplier", 0.0))
	stat_evaluation.base_stats.fire_rate *= maxf(0.25, 1.0 - float(bonuses.get("fire_rate_multiplier", 0.0)))
	stat_evaluation.base_stats.bullet_speed += float(bonuses.get("bullet_speed", 0.0))
	stat_evaluation.base_stats.range += float(bonuses.get("range", 0.0))
	stat_evaluation.base_stats.luck += float(bonuses.get("luck", 0.0))
	set_meta("permanent_progression_applied", true)

func _physics_process(delta: float) -> void:
	var bodyState = body_playback.get_current_node()
	match bodyState:
		"MoveState": move_state(delta)
	var headState = head_playback.get_current_node()
	match headState:
		"AttackState": attack_state(delta)
	
	infection_mode = Input.is_action_pressed("infection_mode")
	velocity = input_vector * stats.move_speed
	move_and_slide()

func die() -> void:
	if _death_started:
		return
	_death_started = true
	if inventory != null:
		for item: ItemData in inventory.passive_items.duplicate():
			inventory.remove_passive_item(item)
	hide()
	remove_from_group("player")
	EventBus.emit_player_died({"player": self, "floor_number": Global.floor_number, "position": global_position})
	process_mode = Node.PROCESS_MODE_DISABLED

func _ensure_stat_evaluation_system() -> void:
	if stat_evaluation != null:
		return
	stat_evaluation = StatEvaluationSystem.new()
	stat_evaluation.name = "StatEvaluationSystem"
	stat_evaluation.base_stats = stats.duplicate(true) as Stats
	stat_evaluation.current_stats = stats.duplicate(true) as Stats
	add_child(stat_evaluation)

func _ensure_inventory_system() -> void:
	if inventory != null:
		return
	inventory = InventorySystem.new()
	inventory.name = "InventorySystem"
	add_child(inventory)

func _ensure_effect_runtime_system() -> void:
	if has_node("EffectRuntimeSystem"):
		return
	var system: Node = EFFECT_RUNTIME_SYSTEM_SCRIPT.new()
	system.name = "EffectRuntimeSystem"
	add_child(system)

func _ensure_attack_evaluation_system() -> void:
	if has_node("AttackEvaluationSystem"):
		return
	var system: Node = ATTACK_EVALUATION_SYSTEM_SCRIPT.new()
	system.name = "AttackEvaluationSystem"
	add_child(system)

func _ensure_projectile_system() -> void:
	if has_node("ProjectileSystem"):
		return
	var system: Node = PROJECTILE_SYSTEM_SCRIPT.new()
	system.name = "ProjectileSystem"
	add_child(system)

func _ensure_weapon_system() -> void:
	if has_node("WeaponSystem"):
		weapon_system = get_node("WeaponSystem") as WeaponSystem
		return
	weapon_system = WEAPON_SYSTEM_SCRIPT.new()
	weapon_system.name = "WeaponSystem"
	add_child(weapon_system)

func add_lord_of_the_pit() -> void:
	if _lord_of_the_pit_sources == 0:
		_lord_original_collision_mask = collision_mask
		_lord_original_shadow_modulate = shadow_sprite.modulate
		_lord_original_shadow_scale = shadow_sprite.scale
		set_collision_mask_value(7, false)
		set_collision_mask_value(3, true)
		shadow_sprite.modulate = Color(0.45, 0.68, 1.0, 0.9)
		shadow_sprite.scale = _lord_original_shadow_scale * Vector2(1.25, 0.9)
		_lord_aura = Node2D.new()
		_lord_aura.set_script(preload("res://items/effects/lord_of_the_pit_aura.gd"))
		_lord_aura.name = "LordOfThePitAura"
		_lord_aura.position = Vector2(0.0, -2.0)
		_lord_aura.z_index = -1
		add_child(_lord_aura)
	_lord_of_the_pit_sources += 1

func remove_lord_of_the_pit() -> void:
	_lord_of_the_pit_sources = maxi(0, _lord_of_the_pit_sources - 1)
	if _lord_of_the_pit_sources > 0:
		return
	collision_mask = _lord_original_collision_mask
	shadow_sprite.modulate = _lord_original_shadow_modulate
	shadow_sprite.scale = _lord_original_shadow_scale
	if is_instance_valid(_lord_aura):
		_lord_aura.queue_free()
	_lord_aura = null

func take_hit(other_hitbox: Hitbox) -> void:
	if is_invulnerable():
		return
	_invulnerable_until_msec = Time.get_ticks_msec() + int(INVULNERABILITY_DURATION * 1000.0)
	hurt_audio_stream_player.play()
	stats.health -= other_hitbox.damage
	blink_animation_player.play("blink")

func is_invulnerable() -> bool:
	return Time.get_ticks_msec() < _invulnerable_until_msec

func grant_room_transition_invulnerability() -> void:
	var transition_until := Time.get_ticks_msec() + int(ROOM_TRANSITION_INVULNERABILITY_DURATION * 1000.0)
	_invulnerable_until_msec = maxi(_invulnerable_until_msec, transition_until)

func move_state(delta: float) -> void:
	input_vector = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_vector != Vector2.ZERO:
		var move_direction_vector: = Vector2(input_vector.x, -input_vector.y)
		update_blend_positions(move_direction_vector, "Body")

func attack_state(delta: float) -> void:
	attack_vector = Input.get_vector("attack_left", "attack_right", "attack_up", "attack_down")
	if attack_vector != Vector2.ZERO:
		var attack_direction_vector: = Vector2(attack_vector.x, -attack_vector.y)
		update_blend_positions(attack_direction_vector, "Head")
	if weapon_system != null:
		weapon_system.try_fire(attack_vector, infection_mode, stats, velocity, BULLET, delta)

func shoot(direction_vector: Vector2) -> void:
	var bullet_instance = BULLET.instantiate()
	bullet_instance.global_position = shoot_marker.global_position
	bullet_instance.direction = attack_vector
	bullet_instance.DAMAGE = stats.damage
	bullet_instance.SPEED = stats.bullet_speed
	bullet_instance.MAX_DISTANCE = stats.range
	
	var perpendicular_velocity = velocity - attack_vector * velocity.dot(attack_vector)
	bullet_instance.inherited_velocity = perpendicular_velocity
	
	bullet_instance.infection_shot = infection_mode
	fire_rate.start(stats.fire_rate)
	get_tree().current_scene.add_child(bullet_instance)

func update_blend_positions(direction_vector: Vector2, type: String) -> void:
	match type:
		"Body":
			body_animation_tree.set("parameters/StateMachine/MoveState/StandState/blend_position", direction_vector)
			body_animation_tree.set("parameters/StateMachine/MoveState/RunState/blend_position", direction_vector)
		"Head":
			head_animation_tree.set("parameters/StateMachine/AttackState/StandState/blend_position", direction_vector)
			head_animation_tree.set("parameters/StateMachine/AttackState/AttackState/blend_position", direction_vector)
