extends Node2D

@export var GRASS_EFFECT: PackedScene

@onready var hurtbox: Hurtbox = $Hurtbox

func _ready() -> void:
	hurtbox.hurt.connect(_on_hurt)

func _on_hurt(other_hitbox: Hitbox) -> void:
	if other_hitbox == null or other_hitbox.source_faction != "player":
		return
	var grass_effect_instance = GRASS_EFFECT.instantiate()
	var room := get_parent().get_parent() as Room
	if room != null:
		room.add_child(grass_effect_instance)
	else:
		get_tree().current_scene.add_child(grass_effect_instance)
	grass_effect_instance.global_position = global_position
	queue_free()
