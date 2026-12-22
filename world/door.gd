extends Node2D
class_name Door

enum ConnectionRole { NONE, FORWARD, BACKWARD }

@onready var area_2d: Area2D = $Area2D
@onready var marker_2d: Marker2D = $Marker2D
@export var tp_position: String
@export var enabled: bool = false
@export var connection_role: ConnectionRole = ConnectionRole.NONE

var _pending_player: Node2D

func _ready() -> void:
	area_2d.body_exited.connect(_on_area_2d_body_exited)

func _physics_process(_delta: float) -> void:
	if not enabled or Global.recently_moved or not has_destination():
		return
	if is_instance_valid(_pending_player):
		if _is_moving_toward_exit(_pending_player):
			var pending := _pending_player
			_pending_player = null
			_try_transition(pending, true)
			return
	for body in area_2d.get_overlapping_bodies():
		if body.is_in_group("player") and _is_moving_toward_exit(body):
			_try_transition(body, true)
			return

func _on_area_2d_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or not enabled or not has_destination():
		return
	if Global.recently_moved:
		_pending_player = body
		return
	_try_transition(body, false)

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == _pending_player:
		_pending_player = null

func _try_transition(body: Node2D, require_outward_movement: bool) -> void:
	if not enabled or Global.recently_moved or not body.is_in_group("player") or not has_destination():
		return
	if require_outward_movement and not _is_moving_toward_exit(body):
		return
	var current_room := get_parent() as Room
	if current_room == null:
		return
	var room_container := current_room.get_parent()
	var destination_room := room_container.get_node_or_null(tp_position) as Room if room_container != null else null
	if destination_room == null:
		push_warning("Door %s has no valid room destination '%s'." % [get_path(), tp_position])
		return
	_pending_player = null
	Global.recently_moved = true
	current_room.deactivate()
	destination_room.activate()
	move_body_to(body, marker_2d.global_position)
	if body is Player:
		(body as Player).grant_room_transition_invulnerability()
	move_camera_to(destination_room.get_room_center_position())
	await get_tree().create_timer(0.45).timeout
	Global.recently_moved = false

func _is_moving_toward_exit(body: Node2D) -> bool:
	if not body is CharacterBody2D:
		return false
	var outward_direction := Vector2.UP.rotated(global_rotation)
	return (body as CharacterBody2D).velocity.dot(outward_direction) > 8.0

func has_destination() -> bool:
	return tp_position != ""

func move_body_to(body: Node2D, pos:Vector2):
	body.global_position = pos

func move_camera_to(pos: Vector2):
	var camera := get_parent().get_parent().get_node_or_null("Camera2D") as Camera2D
	if camera:
		var tween := get_tree().create_tween()
		tween.tween_property(camera, "position", pos, 0.3).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN_OUT)
	else:
		print("❌ Cámara no encontrada.")

func open():
	enabled = true
	modulate = Color.WHITE

func close():
	_pending_player = null
	enabled = false
	modulate = Color.BLACK
